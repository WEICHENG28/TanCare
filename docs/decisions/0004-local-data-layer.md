# 0004：本機資料層（drift + SQLCipher）、寵物檔案與資料主權

- 日期：2026-12-10
- 狀態：已接受
- 相關：M0.4；PRD F0.1、F0.8；DATA_MODEL；PRIVACY 第 3 節；SAFETY S6、S8

## 背景

ARCHITECTURE 指定本機資料庫用 drift（SQLite）加 SQLCipher 整庫加密，金鑰由 `flutter_secure_storage` 保存。實作時發現：

1. 過去 drift 搭配 SQLCipher 用的 `sqlcipher_flutter_libs` 已停止維護（pub.dev 上標為 `0.7.0+eol`）。新版 `package:sqlite3`（3.x）改用 Dart hooks 隨 App 打包 SQLite，並可以選擇 SQLCipher 版本。
2. sqlite3 套件的文件提醒：原生函式庫載入失敗時，Dart 可能悄悄改用系統內建、沒有加密的 SQLite。
3. drift 預設用本地時區讀回時間，但 DATA_MODEL 規定時間一律以 UTC 儲存。

## 選項

**加密函式庫**

1. `sqlcipher_flutter_libs`：已停止維護，不採用。
2. `package:sqlite3` 的 hooks 選項 `source: sqlcipher`：和規格一致（SQLCipher），由 sqlite3 套件維護者以 GitHub Actions 編譯，下載時比對 sha256。**採用。**
3. `source: sqlite3mc`（SQLite3MultipleCiphers，MIT）：也可行，但和規格寫的 SQLCipher 不同，沒有更換的理由。

## 決定

- **加密**：`app/pubspec.yaml` 設定 `hooks.user_defines.sqlite3.source: sqlcipher`。
  - 每次開啟資料庫都先執行 `PRAGMA cipher_version`：沒有結果就拋出例外，不會用未加密的方式開啟（S8）。
  - 接著以 `PRAGMA key = "x'…'"` 套用 256 位元的原始金鑰，再讀一次 `sqlite_master`，確認金鑰正確。
  - 開不了時，App 顯示錯誤畫面，不會改用未加密的資料庫。
  - 測試確認了三件事：檔案開頭不是明文的 SQLite 標頭；用錯的金鑰打不開；不帶金鑰也打不開。
- **金鑰**：第一次啟動時用 `Random.secure()` 產生 32 位元組，以 hex 字串存在 Keychain／Keystore（`flutter_secure_storage`，鍵名 `tancare.db.key.v1`）。金鑰不會寫進檔案或紀錄。
- **時間**：drift 的 `store_date_time_values_as_text: true`，以 ISO-8601 文字儲存，保留 UTC。
- **ID**：UUID v7（`uuid` 套件）。
- **Schema 版本**：`schemaVersion = 1`，快照存在 `app/drift_schemas/`（`drift_dev make-migrations`）。之後每次改 schema 都要提高版本，並附上 migration 與自動產生的 migration 測試。CI 會確認產生的程式碼與快照都是最新的。
- **臨床內容打包**：`scripts/bundle_clinical.py` 把 `clinical/species` 與 `clinical/rules` 複製到 `app/assets/clinical/`。CI 會用 `--check` 確認兩邊一致。App 依建置模式決定 `ContentMode`：release build 不使用 draft 內容（S6）。
- **生命階段（F0.1 AC3）**：計算放在 `triage_engine`。表格數值是 `null` 或沒有符合的條目時，顯示「尚未判定」。debug build 遇到 draft 內容時，顯示「待獸醫審核」標籤。倉鼠的 `dwarf` 群組只對應三種 *Phodopus*（三線鼠、一線鼠、老公公鼠）。
- **刪除**：刪除寵物或刪除全部資料都要經過兩個對話框確認，而且是真的從資料庫刪除。刪除全部資料時，也會清空匯出暫存資料夾。之後新增、會指向寵物的資料表都用 `ON DELETE CASCADE`（已開啟 `PRAGMA foreign_keys`）。
- **匯出（F0.8 AC1）**：zip 檔內含 `data.json`（`format: tancare-export`、`format_version: 1`、每張資料表的所有列）與 `photos/`。檔案寫在 App 的暫存資料夾，再交給系統分享（`share_plus`），使用者自己決定要存到哪裡。
- **同意（F0.8 AC4）**：每個用途一個開關，預設關閉。每次開或關都新增一筆 `ConsentRecord`，保留歷史紀錄並記下隱私說明版本。目前沒有任何上傳功能，畫面上會清楚說明「不論怎麼選都不會傳出資料」；各功能推出時會再請使用者確認。
- **狀態管理與路由**：Riverpod 3（不使用程式碼產生）、go_router。

## 新增相依套件（版本見 ADR 0001）

drift、sqlite3（含 SQLCipher 原生函式庫）、flutter_riverpod、go_router、flutter_secure_storage、path_provider、path、uuid、archive、share_plus；開發用 drift_dev、build_runner。授權都是 MIT、BSD 或 Apache-2.0。

原生函式庫不屬於 pub 套件，授權另外列出：SQLCipher Community Edition 是 BSD 式授權；在 Android、Windows、Linux 上，它會連結 OpenSSL（Apache-2.0）。上架前要把兩者的授權聲明加進 App 的授權頁（列入 M0.9）。

## 影響

- 第一次建置時，Dart hooks 會從 sqlite3 套件的 GitHub Releases 下載 SQLCipher 的預先編譯檔，並比對 sha256。下載的檔案放在專案的 `.dart_tool` 裡（D 槽）。
- Android 的金鑰保存需要 Keystore；裝置換機或重設後，金鑰無法還原，資料也就打不開。這符合「資料只在本機」的原則；雲端備份要到 Phase 2 才做，並需要另外同意。
- 在 widget 測試的假時鐘裡等待 drift 的 stream（`.watch().first`）會一直卡住。測試裡要改用一次性查詢。
