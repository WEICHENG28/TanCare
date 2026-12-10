# 0007：時間軸、就診摘要 PDF、照片與醫院清單

- 日期：2026-12-10
- 狀態：已接受
- 相關：F0.5、F0.6；S2、S3、S8、S9；DATA_MODEL `Event`、`Photo`、`ClinicVisit`、`MedicationRecord`、`Clinic`

## 背景

M0.7 要做三件事：
- F0.5 時間軸與就診摘要 PDF，讓飼主就醫時能把近期紀錄交給獸醫。
- 就醫紀錄、處方與照片。
- F0.6 醫院地圖。

完成條件是「種子醫院資料每筆都有來源」。

限制：
- 照片與健康資料只能在本機加密保存（S8）。
- 處方只記錄、不建議（S2）。
- 不能出現「診斷」（S9）。
- App 沒有後端，也不能保證醫院資訊即時正確。

## 選項

1. **時間軸存成 `Event` 資料表，或從來源表即時組出。** 存成表要在每個寫入點同步維護，刪除時容易留下孤兒。即時組出則永遠一致。
2. **照片存成加密檔案，或存成 SQLCipher BLOB。** 加密檔案要另外管理金鑰與檔案生命週期。BLOB 直接沿用資料庫加密、交易與連帶刪除，代價是資料庫變大。
3. **PDF 字型。** 系統字型在 PDF 套件裡拿不到，所以要打包一個 CJK 字型。
4. **醫院呈現方式。** 可以做 App 內地圖（要地圖 SDK、金鑰、座標與定位權限），或做清單加外部導航。ARCHITECTURE 已寫明導航交給外部地圖。
5. **醫院資料的即時狀態。** 台灣沒有公開的特寵醫院即時營業或急診 API。

## 決定

### 時間軸

`Event` 不建表，`TimelineRepository` 從以下來源組出時間軸，由新到舊：
- 打卡
- 提醒
- 紅旗快篩
- 就醫
- 不屬於任何就醫的照片

監聽用 drift 的 `customSelect(...).watch()`，任一來源表變動就重新載入。處方顯示在所屬的就醫紀錄內。

### 就醫與處方

- `ClinicVisit` 的欄位都照飼主轉述填寫。「獸醫說是什麼問題」欄位名稱刻意不用「診斷」（S9）。
- 從清單選醫院會記下 `clinic_id`；之後改打醫院名稱就清除，避免連到錯的醫院。
- `MedicationRecord` 新增 `position`。drift 的時間只到秒，同一次儲存的多筆處方無法靠時間排序。
- 表單與摘要都寫明「App 不提供任何用藥資訊」（S2）。

### 照片

- 照片存成 SQLCipher 資料庫內的 BLOB，與其他健康資料一起加密（S8）。
- `image_picker` 在 Android 會保留原檔 EXIF（含 GPS），所以存入前一律用 `cleanPhoto` 處理：
  - 重新編碼為 JPEG（品質 80）
  - 套用旋轉
  - 清除全部 EXIF
  - 最長邊縮到 1600 px
- 暫存檔讀完即刪。
- 匯出格式升為 v2：照片從 JSON 移出，另存為 `photos/<id>.jpg`。

### 就診摘要 PDF

- 用 `pdf` 套件在本機產生，不經網路。
- 內容：
  - 寵物基本資料
  - 近 30 天食慾、便便數、體重的每日中位數圖
  - 提醒、快篩與就醫事件
  - 處方（照飼主輸入）
  - 最多 6 張最近的照片
- 開頭寫明「以下內容都是飼主自己的紀錄，不是獸醫的判斷」，頁尾註明資料來自飼主的紀錄。
- 字型打包 **Noto Sans TC Regular**：
  - 靜態 TTF，7.1 MB，SIL Open Font License 1.1，從 Google Fonts 取得。
  - 授權檔在 `app/assets/fonts/NotoSansTC-OFL.txt`。
  - 可變字型版本的預設字重太細，所以不用。
  - `pdf` 套件只嵌入用到的字，一份摘要約 30–40 KB。

### 醫院清單（F0.6）

- 不做 App 內地圖。改做清單，可按縣市、物種、夜間急診篩選，並提供撥號、外部地圖導航、來源連結與「回報資料錯誤」。
- 不要求定位權限：飼主選一次縣市，App 記住；緊急警示頁直接列出該縣市前 3 間可撥號的醫院。
- 資料在 `clinics/tw.clinics.json`，由 schema 與 `scripts/check_clinics.py` 檢查（CI `clinical` 工作），每筆必須有：
  - `source_urls`
  - `last_verified_at`
  - `verification_status`
- `check_copy.py` 也掃描醫院名稱、時間、備註文字。
- 來源只採醫院官網。第三方整理清單、只有 Facebook／LINE 的醫院先不收錄。
- 政府的寵物登記站名單只代表能登記，不代表看特寵，所以也不採用。
- `emergency_night` 允許 `null`，代表來源沒寫，畫面顯示「夜間急診：官網未註明」。
- **不提供即時狀態**：
  - 「現在營業中」是依公告時間以台灣時間計算，畫面一律提醒先打電話確認（S3）。
  - 錯誤回報走 GitHub issue 表單（`.github/ISSUE_TEMPLATE/clinic_correction.yml`），App 會帶入醫院代碼。
  - 修正要對照公開來源後才發布。
- 第一版收錄 11 間，都是 `public_source_checked`：雙北 3 間、台中 2 間、彰化 1 間、台南 1 間、高雄 4 間。
- 桃園、新竹、宜蘭、花東、嘉義、屏東等地目前沒有符合來源要求的資料，App 在這些縣市會寫明「目前沒有收錄」，並提供地圖搜尋。補資料列在 HUMAN_TASKS。

## 影響

- 資料庫升到 schema v4（`clinic_visits`、`medication_records`、`photos`），附 v3→v4 migration 測試。
- 新增相依套件：
  - `pdf`（Apache-2.0）
  - `image_picker`（BSD-3-Clause）
  - `image`（MIT）

  授權檢查通過。
- App 會要求相機與相簿存取，由 `image_picker` 使用系統選擇器，不需要儲存權限。
- 醫院座標目前都是 null；之後若加入定位排序，要另寫 ADR，並維持只在本機計算（PRIVACY 第 1 節）。
- 醫院資料會過期：`last_verified_at` 顯示在每張卡片上。
