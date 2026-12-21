#include "flutter_window.h"

#include <optional>

#include "flutter/generated_plugin_registrant.h"

namespace {
// Arbitrary id for our single RegisterHotKey registration.
constexpr int kDaymarkHotkeyId = 0xDA17;
}  // namespace

FlutterWindow::FlutterWindow(const flutter::DartProject& project)
    : project_(project) {}

FlutterWindow::~FlutterWindow() {}

bool FlutterWindow::OnCreate() {
  if (!Win32Window::OnCreate()) {
    return false;
  }

  RECT frame = GetClientArea();

  // The size here must match the window dimensions to avoid unnecessary surface
  // creation / destruction in the startup path.
  flutter_controller_ = std::make_unique<flutter::FlutterViewController>(
      frame.right - frame.left, frame.bottom - frame.top, project_);
  // Ensure that basic setup of the controller was successful.
  if (!flutter_controller_->engine() || !flutter_controller_->view()) {
    return false;
  }
  RegisterPlugins(flutter_controller_->engine());

  // Global quick-capture hotkey: Dart registers a combination via
  // this channel; WM_HOTKEY forwards back as "hotkeyPressed".
  // Registration failure (combination owned by another app) is
  // reported as false so Settings can show a conflict.
  hotkey_channel_ =
      std::make_unique<flutter::MethodChannel<flutter::EncodableValue>>(
          flutter_controller_->engine()->messenger(), "daymark/hotkey",
          &flutter::StandardMethodCodec::GetInstance());
  hotkey_channel_->SetMethodCallHandler(
      [this](const flutter::MethodCall<flutter::EncodableValue>& call,
             std::unique_ptr<flutter::MethodResult<flutter::EncodableValue>>
                 result) {
        if (call.method_name() == "register") {
          const auto* args =
              std::get_if<flutter::EncodableMap>(call.arguments());
          int modifiers = 0;
          int virtual_key = 0;
          if (args != nullptr) {
            auto mod_it = args->find(flutter::EncodableValue("modifiers"));
            if (mod_it != args->end()) {
              if (const auto* v = std::get_if<int>(&mod_it->second)) {
                modifiers = *v;
              }
            }
            auto key_it = args->find(flutter::EncodableValue("virtualKey"));
            if (key_it != args->end()) {
              if (const auto* v = std::get_if<int>(&key_it->second)) {
                virtual_key = *v;
              }
            }
          }
          if (hotkey_registered_) {
            ::UnregisterHotKey(GetHandle(), kDaymarkHotkeyId);
            hotkey_registered_ = false;
          }
          // MOD_NOREPEAT (0x4000): one event per press, no repeats.
          BOOL ok = ::RegisterHotKey(GetHandle(), kDaymarkHotkeyId,
                                     static_cast<UINT>(modifiers) | 0x4000,
                                     static_cast<UINT>(virtual_key));
          hotkey_registered_ = ok != FALSE;
          result->Success(flutter::EncodableValue(hotkey_registered_));
        } else if (call.method_name() == "unregister") {
          if (hotkey_registered_) {
            ::UnregisterHotKey(GetHandle(), kDaymarkHotkeyId);
            hotkey_registered_ = false;
          }
          result->Success();
        } else {
          result->NotImplemented();
        }
      });
  SetChildContent(flutter_controller_->view()->GetNativeWindow());

  flutter_controller_->engine()->SetNextFrameCallback([&]() {
    this->Show();
  });

  // Flutter can complete the first frame before the "show window" callback is
  // registered. The following call ensures a frame is pending to ensure the
  // window is shown. It is a no-op if the first frame hasn't completed yet.
  flutter_controller_->ForceRedraw();

  return true;
}

void FlutterWindow::OnDestroy() {
  if (hotkey_registered_) {
    ::UnregisterHotKey(GetHandle(), kDaymarkHotkeyId);
    hotkey_registered_ = false;
  }
  hotkey_channel_ = nullptr;
  if (flutter_controller_) {
    flutter_controller_ = nullptr;
  }

  Win32Window::OnDestroy();
}

LRESULT
FlutterWindow::MessageHandler(HWND hwnd, UINT const message,
                              WPARAM const wparam,
                              LPARAM const lparam) noexcept {
  // Give Flutter, including plugins, an opportunity to handle window messages.
  if (flutter_controller_) {
    std::optional<LRESULT> result =
        flutter_controller_->HandleTopLevelWindowProc(hwnd, message, wparam,
                                                      lparam);
    if (result) {
      return *result;
    }
  }

  switch (message) {
    case WM_HOTKEY:
      if (wparam == kDaymarkHotkeyId && hotkey_channel_) {
        hotkey_channel_->InvokeMethod("hotkeyPressed", nullptr);
        return 0;
      }
      break;
    case WM_FONTCHANGE:
      flutter_controller_->engine()->ReloadSystemFonts();
      break;
  }

  return Win32Window::MessageHandler(hwnd, message, wparam, lparam);
}
