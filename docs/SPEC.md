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

## Repo
- 開新的 repo，不用既有的空 repo powerkd/v2（作者決定，2026-12-14）；powerkd/habit-tracker 已由作者建立（公開、main 分支、目前只有 README），Muse 已驗證可讀

## 骨架狀態（2026-12-14）
- Flutter 專案骨架已在本機完成並驗證（~/workspace/habit-tracker/）：feature-first 四層（habits/settings）、design_system 主題（深色模式＋主題色，Riverpod Notifier、暫不持久化）、Cupertino 風格 shell、gen-l10n 繁中／英文、Drift AppDatabase（schemaVersion 1、尚無 table）、widget＋settings controller 測試、GitHub Actions CI（analyze/test、Android debug APK、iOS unsigned build）
- 預設值（發佈前可改）：package habit_tracker、org com.powerkd、版本 0.1.0+1、Android/iOS only
- 本機驗證：flutter analyze 無問題、flutter test 4 個測試全過（Flutter 3.50.3 / Dart 3.14.3，SDK 在 ~/workspace/flutter-sdk）
- 二進位資產限制：push 通道只支援 UTF-8 文字，app icons／launch images／gradle-wrapper.jar 不進 repo；tool/bootstrap_platform_assets.sh 可一鍵還原（已驗證不動 lib/），CI build 前會自動執行，README 有說明
- **尚未 push**：第一次 push 被 GitHub 拒絕（403 Resource not accessible by integration），代表 habit-tracker 還沒加入 Muse GitHub App 的授權 repo 清單；作者授權後即可用既有 manifest（~/workspace/habit-tracker-v2/scaffold-manifest.txt，68 個文字檔）直接 push，遠端目前仍只有 README、head 未變

## 待討論
- 開發節奏（配合打工排班與微積分課程）
