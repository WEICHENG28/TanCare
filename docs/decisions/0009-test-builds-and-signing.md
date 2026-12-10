# 0009：內部版與測試版 APK、簽署金鑰與發布方式

- 日期：2026-12-10
- 狀態：已接受
- 相關：ROADMAP M0.9；S3、S6、S8、S9；HUMAN_TASKS A2、A3、A6、B3、C5、D1、D2

## 背景

M0.9 要做出可以安裝的 Android 測試版，交給種子飼主試用 4 週（關卡 A）。限制如下：

- 所有臨床內容都還是 draft，要等獸醫審核（B3）。S6 規定 draft 內容不能進入 release build，SAFETY 第 4 節也規定在審核小組成立前，draft 只能用於 debug build 與內部測試。
- 使用者希望先用文獻整理出的規則，以「AI 推測診斷」的名義直接提供給飼主。這個做法違反三條規則：
  - S1：分級只能來自已驗證的規則。
  - S6：draft 內容不能進入 release build。
  - S9：不得使用「診斷」。

  而且目前根本沒有 AI 模型，這樣稱呼會誤導飼主。說明風險後，使用者選擇維持 S6（2026-12-10）。
- iPhone 需要 Apple 開發者帳號與 macOS 建置（A3、A4），排在 Phase 3。
- 上架 Google Play 內部測試需要開發者帳號（A2）。

## 選項

1. **只發一種 debug 版**：draft 內容會交到飼主手上，違反 S6。
2. **發 release 版，但打包所有 JSON，靠執行時過濾**：draft 內容雖然不會顯示，但仍在安裝檔裡，不符合 S6「不得進入」的字面意思。
3. **兩種版本，測試版在打包時就只放已審核內容**：符合 S6，使用者自己也能用內部版走完所有流程。
4. **「只往就醫方向」模式**：顯示待審核的紅旗清單；勾選任一項就建議立即就醫，都沒勾也不說沒事。這需要修改 S6，使用者沒有採用。

## 決定

選 3。

### 兩種 APK

都由 `scripts/build_test_apks.ps1` 產生，輸出到 `D:\TanCare_app\dist\`，不進 Git。

| | 內部版 `tancare-<版本>-internal.apk` | 測試版 `tancare-<版本>-test.apk` |
| --- | --- | --- |
| 給誰 | 只給專案擁有者 | 種子飼主 |
| 建置 | debug | release |
| 臨床內容 | 全部，包括 draft，畫面標示「待獸醫審核」 | 只有 `vet_approved`。`bundle_clinical.py --approved-only` 在打包時就移除其他內容 |
| 套件 ID | `io.github.weicheng28.tancare.internal` | `io.github.weicheng28.tancare` |
| App 名稱 | 「炭護 內部版」，首頁有內部版橫幅 | 「炭護」 |
| 簽署 | Android debug 金鑰 | 專案金鑰 |

- 兩者可以同時安裝。
- 建置腳本最後一定會還原一般的資產檔，並用 `--check` 確認工作目錄和 Git 一致。
- 測試版在 B3 完成前沒有任何紅旗規則，紅旗快篩頁會寫明「還在等獸醫審核，目前無法提供評估，覺得不對勁請直接聯絡會看此物種的獸醫」，按鈕仍會帶到「無法完成評估」結果與找醫院入口（S3）。

### 簽署

- 金鑰放在 `D:\TanCare_app\secrets\`，不在 repo 裡：
  - `tancare-release.jks`：PKCS12，RSA 4096。
  - `key.properties`：路徑與隨機密碼。
- Gradle 依序找兩個位置：`TANCARE_SIGNING_PROPERTIES` 環境變數指定的檔案，或 `PET_APP_ROOT\secrets\key.properties`。
- 找不到金鑰時，release build **直接失敗**，不會改用 debug 金鑰。否則已安裝的版本之後無法更新。
- 金鑰遺失就無法更新已安裝的 App，所以要由使用者備份（HUMAN_TASKS A6）。

### Android lint

Release 建置的 lint 在 JDK 17 上分析 `image_picker_android` 的 Java 程式時會當掉：它呼叫了 Java 21 才有的 `List.removeLast`。

- 這只影響第三方套件的檢查，所以關閉 release 的 lint（`checkReleaseBuilds = false`）。
- 我們自己的 Dart 程式仍由 `flutter analyze` 與 CI 檢查。
- 工具鏈升到 JDK 21 時再打開。

### 發布方式

- 由使用者用 LINE 或 Email 私下把測試版 APK 傳給入選的飼主。
- **暫不使用 GitHub 預先發布版**。內容和私下傳的是同一個檔案，但 repo 是公開的，任何人都能下載。這需要等以下兩件事完成後再評估：
  - 免責聲明與隱私權政策經律師審閱（D1）。
  - 確認公開發布時 release-gate 的處理方式：目前 `v*` 標籤會觸發 release-gate，而內容都還是 draft，所以會失敗。
- iPhone 暫不支援。

### App 內新增

- 「設定 → 關於炭護」：版本、版本類型（內部版或測試版）、回報問題（GitHub 表單 `test_feedback.yml`）、授權聲明。
- 授權聲明頁加入 SQLCipher（BSD-3-Clause）、OpenSSL（Apache-2.0）、Noto Sans TC（OFL）的授權原文，放在 `app/assets/licenses/` 與 `app/assets/fonts/`。這完成了 M0.4 留下的事項。

### 種子飼主的測量

- 「連續打卡 4 週」= 安裝後連續 4 週、每週至少 3 天打卡。
- 目標：20 位中至少 40%。
- App 不上傳資料（S8），所以由每週回報表自行回報（`docs/recruitment/`）。

## 影響

- 新增 `scripts/build_test_apks.ps1`、`bundle_clinical.py --approved-only` 與相關測試。
- 不新增相依套件。
- 內部版很大（約 230 MB，debug），只給使用者自己用。測試版約 83 MB，內含 3 種 CPU 架構，任何 Android 手機都能裝。
- 之後如果改用 Google Play 內部測試，同一把金鑰可以作為上傳金鑰。
