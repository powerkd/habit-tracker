# Habit Tracker 新版規格（討論中）

開始討論：2026-12-14

## 目標
- 乾淨的架構，且能給別人實際使用（作品級完成度）
- 舊版（powerkd/habit_tracker v1.6.1）作者對程式碼結構、UI/UX、功能都不滿意，覺得是湊出來的；新版重新規劃，舊版只當參考

## 平台
- Android + iOS（舊版以 Android 為主）
- 作者有 iPhone、沒有 Mac：程式碼從一開始寫到 iOS 相容，平台差異（通知、小工具、檔案）隔離；用 GitHub Actions macOS runner 驗證 iOS 編譯（不簽署）；實際安裝/發布（側載、TestFlight、開發者帳號）等核心完成再決定

## 第一版功能（作者挑選，2026-12-14）
保留：
1. 新增／編輯／刪除習慣
2. 每日打卡
3. 每日目標次數
4. 每週排程
6. 提醒通知
8. 統計／詳情頁（日曆檢視、完成率）
9. 備份與還原（JSON）
12. 深色模式＋主題色
13. 繁中／英文雙語

不做（之後再評估）：
5. 連續天數＋火焰徽章
7. 日曆補打卡
10. 封存
11. Android 桌面小工具
14. 完成慶祝動畫

## UI 風格
- iOS 原生感，兩平台一致（不用 Liquid Glass、不用 Material 3 外觀）
- 含意：分組列表、大標題、iOS 式導覽與開關；字體用系統字型為主，避免舊版 Inter（英文）與系統中文粗度不一致的問題

## 技術棧（布丁建議，作者同意聽建議，2026-12-14）
- Flutter：保留。跨平台需求明確，作者已有經驗，換框架只會把學習成本花在工具而非架構
- Riverpod：保留。舊版的問題不在工具，在於 provider 與頁面耦合、檔案過大；新版用 Notifier 分工、provider 只管狀態
- 資料庫：sqflite → Drift。型別安全查詢、schema migration 有正式機制、stream 自動更新 UI、in-memory 資料庫方便測試；代價是要學 code generation
- 雙語：手寫 strings.dart → 官方 gen-l10n（ARB 檔），字串與程式碼分離
- 架構原則：
  - feature-first 分層：每個功能 presentation / application / domain / data，settings 與 habits 用同一套標準
  - core 只放真正共用的東西；設計系統（主題、元件）獨立成 design_system
  - 平台差異（通知、檔案）包在 service 介面後面
  - 檔案大小規範：目標 300 行以內，一個檔案一個主要 widget/class，超過就拆
  - domain 邏輯必有單元測試；repository 用 in-memory Drift 測試

## 資料
- 不與舊版備份相容，新版全新開始（作者決定，2026-12-14）；備份格式從第一版就帶版本號，之後升級有 migration 路徑

## 資料模型（作者核准，2026-12-14）
- `habits`：id（UUID 文字 PK）、name、note（可空）、colorValue、targetCount（預設 1）、scheduleMask（週一至週日各一 bit）、reminderMinutes（午夜後分鐘數，空值＝不提醒，一個習慣一個提醒）、sortOrder、createdAt、updatedAt；不做習慣圖示，只有顏色
- `check_ins`：主鍵 (habitId, date)；date 為本地日期字串 YYYY-MM-DD；count 記當日次數，歸零刪列；targetSnapshot 存打卡當下目標，目標日後變更不影響過去完成判定；habit 刪除時 cascade 硬刪（UI 先確認，不做封存／回收桶）
- `settings`：key-value（深色模式、主題色、語言），加設定不需改 schema
- 排程變更後，過去統計以新排程計算（第一版不存歷史排程快照）
- 備份 JSON 版本 1：{version, exportedAt, habits, checkIns, settings}；還原整包取代（先確認），不做合併

## Repo
- 開新的 repo，不用既有的空 repo powerkd/v2（作者決定，2026-12-14）；powerkd/habit-tracker 已由作者建立（公開、main 分支），Muse 可讀寫（workflow 檔案除外，見骨架狀態）

## 骨架狀態（2026-12-14）
- Flutter 專案骨架已在本機完成並驗證（~/workspace/habit-tracker/）：feature-first 四層（habits/settings）、design_system 主題（深色模式＋主題色，Riverpod Notifier、暫不持久化）、Cupertino 風格 shell、gen-l10n 繁中／英文、Drift AppDatabase（schemaVersion 1、尚無 table）、widget＋settings controller 測試、GitHub Actions CI（analyze/test、Android debug APK、iOS unsigned build）
- 預設值（發佈前可改）：package habit_tracker、org com.powerkd、版本 0.1.0+1、Android/iOS only
- 本機驗證：flutter analyze 無問題、flutter test 4 個測試全過（Flutter 3.50.3 / Dart 3.14.3，SDK 在 ~/workspace/flutter-sdk）
- 二進位資產限制：push 通道只支援 UTF-8 文字，app icons／launch images／gradle-wrapper.jar 不進 repo；tool/bootstrap_platform_assets.sh 可一鍵還原（已驗證不動 lib/），CI build 前會自動執行，README 有說明
- **已 push（2026-12-14）**：67 個文字檔已推上 main（commit c1aa74f）。先前 push 403 的真正原因是 `.github/workflows/ci.yml`：GitHub App 有 Contents read/write，但沒有 Workflows 權限，含 workflow 檔案的 push 整包被拒；排除 ci.yml 後一次成功，單獨推 ci.yml 仍 403 已驗證。ci.yml 已由作者手動經 GitHub 網頁新增（commit c42b860），第一次 CI（run 49191448603，2026-12-14）三個 job 全數成功：Analyze & test 2m 25s、Build Android (debug APK) 3m 56s、Build iOS (unsigned) 4m 26s；僅有 Node.js 20 deprecation 等 warning annotations，無錯誤

## 資料層實作狀態（2026-12-14）
- Drift tables（habits／check_ins／settings）已實作並 push（commit 109c6ad），schemaVersion 維持 1（骨架無 table、未發布）；foreign_keys 開啟，habit 刪除 cascade
- domain：Habit／CheckIn entity、WeekdaySchedule、LocalDate、完成判定（count >= targetSnapshot），皆有單元測試
- repository：watch/create/update/delete/reorder、打卡 increment/decrement（歸零刪列、snapshot 保留）、日期範圍與單一 habit 查詢；UUID 用 uuid package
- settings 持久化：theme/accent 存 key-value table，啟動前載入；尚無語言設定 state（跟系統）
- 備份：JSON v1 codec（型別化 BackupFormatException 驗證）＋整包取代 import（transaction）；round-trip／錯誤版本／格式錯誤／取代皆有測試
- 本機驗證：flutter analyze 無問題、41 個測試全過；CI run 49199747594 三個 job 全數成功（Analyze & test 1m 48s、Android 3m 53s、iOS 2m 50s）
- 下一步：習慣列表 UI 與 CRUD 畫面

## 習慣列表與新增／編輯畫面（2026-12-14）
- 習慣 tab：今日／全部 segmented control。今日只顯示當日排程習慣，色點＋名稱＋備註＋「count / target」＋圓形打卡鈕（可超過目標，完成為填滿勾選、文字轉次要色，無慶祝動畫）；左滑或長按 −1；點列進編輯。全部顯示所有習慣與排程摘要，點進編輯
- 空狀態：無習慣（提示新增）、今日無排程（休息日訊息），皆雙語
- 新增／編輯表單（modal）：名稱（必填驗證）、備註、8 色色盤、每日目標 stepper（1–20）、週一至週日排程切換（至少一天，附每天／平日 preset）、提醒開關＋時間選擇（只存 reminderMinutes，通知排程之後做）；編輯含刪除＋確認對話框（明示紀錄一併永久刪除）
- application：todayProvider（可注入固定日期、App resume 時跨日刷新）、今日打卡 stream 合併 view state、HabitActions
- 拖曳排序 UI 暫緩（repository 已支援 reorder，Cupertino inset grouped list 無原生 reorder，之後評估）
- 本機驗證：flutter analyze 無問題、47 個測試全過（新增 6 個 widget tests：空狀態、今日篩選、休息日、打卡完成／長按 −1、新增驗證儲存、編輯改名／刪除確認）
- 已 push（commit afa8713，103 個文字檔）；CI run 49205846079 三個 job 全數成功（Analyze & test 1m 42s、Android 3m 22s、iOS 3m 17s，僅 warning annotations）
- 下一步建議：統計／詳情頁（日曆檢視、完成率）先於提醒通知——資料已齊、純本地邏輯可測；通知涉及雙平台權限與排程服務介面，適合獨立一輪

## 提醒通知（2026-12-14）
- 作者選擇先做提醒通知（先於統計頁）。套件：flutter_local_notifications 23.0.4 + timezone 0.11.2 + flutter_timezone 5.1.1；平台差異隔離在 core/notifications 的 ReminderScheduler 介面後面
- 排程模型：next-occurrence（非 OS 週期重複）。每個有 reminderMinutes 的習慣只排下一次：排程星期、時間未過；今日已完成（count >= targetSnapshot）則跳過今日。刷新時機：App 啟動、resume、習慣新增／編輯／刪除、打卡增減。通知 ID 為 UUID 的穩定 hash（31-bit）
- 權限：只在啟用提醒儲存時請求（iOS alert/badge/sound、Android 13+ POST_NOTIFICATIONS），啟動不請求；被拒時習慣照常儲存並跳說明對話框。設定頁有通知狀態列，可請求或開啟系統設定
- Android：POST_NOTIFICATIONS + RECEIVE_BOOT_COMPLETED + scheduled/boot receivers、core library desugaring、compileSdk 37；inexactAllowWhileIdle 非精確排程（不需 exact alarm 權限，時間可能漂移數分鐘）；通知 icon 用 @mipmap/ic_launcher
- iOS：AppDelegate 設定 UNUserNotificationCenter delegate，前台顯示由 plugin 預設處理
- 通知內容：標題＝習慣名稱，內文雙語「該打卡了。/ Time to check in.」，payload＝habitId；點通知開啟 App 至習慣 tab（deep-link 之後做）
- 本機驗證：flutter analyze 無問題、62 個測試全過（新增 next-occurrence 純邏輯、coordinator 協調、權限被拒 widget 測試）；已 push（commit 64b81c2，111 個文字檔），CI run 49208896503 三個 job 全數成功（Analyze & test 2m 4s、Android 5m 3s、iOS 3m 26s，僅 warning annotations）
- 下一步：統計／詳情頁、備份還原 UI

## 待討論
- 開發節奏（配合打工排班與微積分課程）

## 統計／詳情頁（2026-12-14）
- 作者選擇接著做統計／詳情頁。導覽變更：點習慣列（今日／全部）進詳情頁，打卡鈕 +1、左滑／長按 −1 不變；編輯改為詳情頁右上 Edit 按鈕開既有表單；刪除後詳情頁自動返回列表
- 詳情頁：色點＋備註＋排程摘要（排程·目標·提醒時間）；統計區顯示完成率（全部期間＋最近 30 天）、完成天數、總打卡次數
- 完成率定義：完成排程天數 ÷ 應計排程天數（建立日起算，排程以目前排程回溯計算）；分母含今天之前的排程天，加「今天已完成」時才含今天——今天未完成不先扣分；無可計天數顯示「—」。完成判定用 check-in 的 targetSnapshot
- 月曆：週一為週首，可往前翻月、不可超過當月；狀態分完成（習慣色填滿）、進行中（色淡底＋外框）、未完成（次要色）、休息／未來／建立前（更淡）、今天外圈、選取日粗外圈；點日期顯示唯讀日詳情（日期·狀態·次數/目標），不做補打卡
- 通知 deep-link：點提醒通知切到習慣 tab 並開啟該習慣詳情頁（含冷啟動 payload）
- 本機驗證：flutter analyze 無問題、83 個測試全過（新增統計邏輯、日曆格線、詳情頁 widget 測試）；已 push（commit f04b54e，120 個文字檔），CI run 49230938244 三個 job 全數成功（Analyze & test 2m 9s、Android 3m 56s、iOS 3m 15s，僅 warning annotations）
- 下一步：備份還原 UI（第一版功能最後一塊）

## 備份還原 UI（2026-12-14）
- 作者選擇接著做備份還原 UI，第一版功能最後一塊。套件：share_plus 13.3.1（匯出分享）+ file_picker 13.6.3（匯入挑檔）；平台差異隔離在 core/backup 的 BackupFileGateway 介面後面（share sheet／file picker），application 層 BackupController 協調，測試用 fake
- 設定頁新增「備份」section（匯出備份／匯入備份＋footer 說明整包取代）。匯出：JSON v1 寫入暫存檔 habit-tracker-backup-YYYYMMDD-HHmm.json，經系統 share sheet 存到檔案／雲端或傳送（iPad 帶 sharePositionOrigin 錨點）；空資料也可匯出；取消分享不報錯
- 匯入兩段式：先挑 .json 檔並完整驗證（codec 型別化錯誤：格式錯誤 vs 不支援版本，帶版本號），不碰現有資料；確認對話框顯示匯出日期、習慣數、打卡紀錄數與整包取代警告，取消＝無變更，確認＝transaction 整包取代
- 還原後刷新：外觀設定（主題／主題色）即時套用、已不存在習慣的提醒取消、還原習慣的提醒重新排程；刷新失敗不推翻已完成的還原（重開 App／resume 會再同步）
- 錯誤處理：格式錯誤、不支援版本、檔案讀不到、匯入失敗各有雙語訊息，皆明示目前資料未被更動；操作中列停用＋spinner 防連點
- 不與舊版備份相容（全新開始，作者先前決定）；舊版 JSON 會被當格式錯誤擋下
- 本機驗證：flutter analyze 無問題、101 個測試全過（新增 controller 12、widget 6）；第一版 9 項功能至此全部完成，剩下是打磨與發布決策（拖曳排序、手動語言切換、App icon、iOS 安裝／發布方式、license）
