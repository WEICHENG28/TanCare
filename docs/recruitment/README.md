# 種子飼主招募素材（M0.9，HUMAN_TASKS C5）

這個資料夾是招募與陪伴種子飼主用的草稿。發文、建表單、聯絡飼主都要用你本人的身分，所以由你操作。發出前可以自由修改用字。

## 目標（關卡 A，2026-12-10 確定）

- 招募 **20 位**種子飼主。
- 4 週後，至少 **40%（8 位）** 達到「連續打卡 4 週」。
- 「連續打卡 4 週」的定義：安裝後的 4 個連續週（每 7 天算一週），**每週至少打卡 3 天**。資料來自飼主每週填的回報表。App 不會上傳任何資料（S8），所以沒有後台數字。

## 流程

1. 在 PTT、Facebook 社團發招募文：`01-recruitment-posts.md`。
2. 有興趣的人填報名表（Google 表單）。題目在 `02-signup-form.md`，由你在自己的 Google 帳號建立表單。
3. 從報名者挑 20 位：
   - 必須用 Android 手機。iPhone 目前不能安裝，原因見下方。
   - 兔子和倉鼠優先，因為這兩個物種會先開放健康評估。
4. 用 LINE 或 Email 私訊入選者，附上：
   - 測試版 APK：`D:\TanCare_app\dist\tancare-0.1.0-test.apk`，**不要傳 internal 那個**。
   - 測試說明：`03-tester-guide.md`。
   - 參與同意書：`04-consent-draft.md`，需請對方回覆同意。
5. 每週日傳每週回報表給測試者：`05-weekly-check-in.md`。
6. 第 4 週結束時傳結束問卷（`05-weekly-check-in.md` 後半），並計算達標比例，更新 ROADMAP 的關卡 A。

## 為什麼只能用 Android

iPhone 要安裝測試版，必須透過 Apple 的 TestFlight，這需要：
- Apple 開發者帳號（年費，HUMAN_TASKS A3）。
- 用 Mac 電腦建置 App（我們用 Windows，要改用 GitHub 的 macOS 雲端建置，HUMAN_TASKS A4）。

這些排在 Phase 3 上架前。

## 兩種 APK

| 檔案 | 給誰 | 內容 |
| --- | --- | --- |
| `tancare-0.1.0-test.apk` | 種子飼主 | 正式簽署，只含獸醫審核通過的內容（S6）。獸醫審核（B3）前，紅旗快篩會顯示「無法完成評估，請諮詢獸醫」 |
| `tancare-0.1.0-internal.apk` | 只有你 | 含待獸醫審核的內容，畫面有「內部版」標示。可以和測試版同時安裝 |

兩個檔案都用 `scripts/build_test_apks.ps1` 產生（ADR 0009）。

## 個資提醒

- 報名表會收集聯絡方式，請只收必要的資料（暱稱與一種聯絡方式），測試結束後刪除。
- 回報表不要問寵物的病史細節。
- 不要把報名者名單放進 Git 或公開的地方。
