# 0001：技術選型與初始版本鎖定

- 日期：2026-12-10
- 狀態：已接受
- 相關：ARCHITECTURE 第 2、5 節；AGENTS 第 5 節；ROADMAP M0.1

## 背景

ARCHITECTURE 第 2 節的技術選型已定案，並要求在初始化時把實際版本記錄在本檔。本檔記錄 M0.1 實際安裝的版本，以及初始化過程中做的幾個小決定。

## 決定

### 工具鏈（安裝在 `D:\TanCare_app\tools\`）

| 工具 | 版本 | 來源與驗證 |
| --- | --- | --- |
| Flutter SDK | 3.50.2（stable，framework 7ba05ddf9b，2026-12-04） | `git clone --depth 1 -b stable` |
| Dart | 3.14.2（隨 Flutter） | |
| JDK | Temurin 17.0.21.1+2（zip 版） | Adoptium API，SHA-256 已驗證 |
| Android cmdline-tools | build 17093898 | Google repository manifest，SHA-1 已驗證 |
| Android SDK | platform-tools 37.0.3、platforms/android-36、build-tools 36.1.0、ndk/28.2.13676358 | 用 `android sdk install`（見下方說明） |
| uv | 0.13.13 | GitHub release，SHA-256 已驗證 |
| Python | CPython 3.13.18（由 uv 安裝） | |

Flutter 3.50 的 Android 範本要求：AGP 9.3.1、Gradle 9.5.0、Kotlin 2.4.20、compileSdk／targetSdk 36、minSdk 24、Java ≥ 17。JDK 17 符合要求，所以沿用 ARCHITECTURE 寫的版本。

**Python 鎖定 3.13，不用最新的 3.15**：PyTorch 2.15 已支援 3.15，但 ML 匯出工具鏈（ai-edge-torch／LiteRT 轉換）通常比 PyTorch 晚支援新版 Python。Phase 1 開始 `ml/` 時會再確認一次，需要升級就另寫 ADR。

**Android SDK 管理**：新版 cmdline-tools 已把 `sdkmanager` 標為過時，改用 `android sdk`（`android.exe`）。授權條款已用 `flutter doctor --android-licenses` 接受。AGP 建置時會嘗試用舊的 sdkmanager 自動安裝 NDK，但這個步驟在新版工具上會失敗，所以 NDK 也要用 `android sdk install ndk/<版本>` 手動安裝，版本對應 Flutter 的 `ndkVersion`。驗證：`flutter build apk --debug` 已成功。

### App 相依套件（`app/pubspec.lock` 為準）

| 套件 | 版本 | 授權 | 用途 |
| --- | --- | --- | --- |
| material_ui | 1.13.0 | BSD-3-Clause | Flutter 3.47 起 Material 元件從框架拆出成獨立套件 |
| cupertino_ui | 1.1.8 | BSD-3-Clause | 同上；只用到 `GlobalCupertinoLocalizations` |
| flutter_localizations | SDK | BSD-3-Clause | zh-TW／en 在地化 |
| intl | 0.20.3 | BSD-3-Clause | ARB 產生的程式碼需要 |
| very_good_analysis | 11.1.0（dev） | MIT | AGENTS 第 5 節指定的 lint |
| drift | 2.36.0 | MIT | 型別安全的本機資料庫（M0.4，ADR 0004） |
| sqlite3 | 3.9.3 | MIT | SQLite 綁定；以 hooks 打包 SQLCipher（ADR 0004） |
| flutter_riverpod | 3.5.0 | MIT | 狀態管理與相依注入 |
| go_router | 18.2.0 | BSD-3-Clause | 路由 |
| flutter_secure_storage | 11.2.0 | BSD-3-Clause | 資料庫金鑰存在 Keychain／Keystore |
| path_provider | 2.1.6 | BSD-3-Clause | App 私有資料夾路徑 |
| path | 1.9.1 | BSD-3-Clause | 路徑處理 |
| uuid | 4.7.0 | MIT | UUID v7 主鍵 |
| archive | 4.7.1 | MIT | 匯出 zip（F0.8 AC1） |
| share_plus | 13.3.1 | BSD-3-Clause | 把匯出檔交給系統分享 |
| flutter_local_notifications | 23.0.4 | BSD-3-Clause | 每日打卡提醒（M0.5，ADR 0005）；Linux 桌面版會帶入 MPL-2.0 的 `dbus`（見 ADR 0005） |
| timezone | 0.11.2 | BSD-2-Clause | 依裝置時區排定每日提醒 |
| flutter_timezone | 5.1.1 | Apache-2.0 | 取得裝置時區名稱 |
| url_launcher | 6.3.3 | BSD-3-Clause | 立即就醫畫面開啟地圖搜尋醫院（S5） |
| triage_engine | path | Apache-2.0（本 repo） | 生命階段、基準線、異常規則與分級邏輯 |
| drift_dev、build_runner | 2.36.0、2.17.1（dev） | MIT、BSD-3-Clause | 產生 drift 程式碼與 schema 快照 |

### triage_engine 相依套件（`packages/triage_engine/pubspec.lock` 為準，M0.3 加入）

| 套件 | 版本 | 授權 | 用途 |
| --- | --- | --- | --- |
| meta | 1.19.0 | BSD-3-Clause | `@immutable` 標註（引擎唯一的執行期相依） |
| test | 1.34.0（dev） | BSD-3-Clause | 純 Dart 測試與覆蓋率（`--coverage-path`） |
| very_good_analysis | 11.1.0（dev） | MIT | 同 App |

ARCHITECTURE 中的其他套件（fl_chart、pdf）會在第一個用到它們的里程碑加入，加入時把版本補進本表。這樣做是為了遵守「一次只做一個里程碑」，不先引入還沒用到的相依套件。

### Python 工具（`uv.lock` 為準）

ruff 0.17.6、mypy 2.4.1、pytest 9.2.0、pytest-cov 7.1.0。`ml/` 的 PyTorch、timm 等在 Phase 1 加入。

M0.2 新增：

| 套件 | 版本 | 授權 | 用途 |
| --- | --- | --- | --- |
| pyyaml | 6.0.4 | MIT | 讀取 `research_manifest.yaml` 與證據檔 |
| jsonschema | 4.26.0 | MIT | 用 JSON Schema 驗證證據檔；M0.3 的臨床內容檢查也會用 |
| pypdf | 7.3.1（dev） | BSD-3-Clause | 抽查清單自動找出 PDF 頁碼 |
| types-pyyaml、types-jsonschema | dev | Apache-2.0 | mypy 型別 |

Python 相依套件目前不在 CI 的 `licenses` 檢查範圍內（該檢查只看 Dart 套件），新增時要人工確認授權。

### 初始化時的其他決定

1. **Application ID／Bundle ID：`io.github.weicheng28.tancare`**。用 GitHub 帳號的反向網域，不需要另外購買網域，也不會和他人衝突。**上架後就不能改**；如果之後註冊了專案網域（例如 `tancare.app`）並想改用，必須在第一次上架（M0.9 內部測試或 Phase 3 正式上架）之前決定。
2. **在地化**：ARB 範本為 `app_zh.arb`（內容是繁體中文），另有 `app_zh_TW.arb` 與 `app_en.arb`。語系解析規則：任何中文裝置與任何未支援的語系都用 zh-TW，只有英文裝置用英文（`lib/core/locales.dart`，有測試）。gen-l10n 輸出到 `lib/l10n/gen/`，不進 Git，由 `flutter pub get` 產生。
3. **CI 的 secret scanning 直接用 gitleaks CLI**（MIT，下載後驗證 SHA-256），不用 `gitleaks-action`：該 action 從 v2 起改成非開源授權，而且 repo 若轉移到 GitHub organization 就需要 license key。
4. **CI 的 GitHub Actions 一律鎖到 commit SHA**，由 Dependabot 每週更新。
5. **授權檢查**：`scripts/check_licenses.py` 讀 `.dart_tool/package_config.json`，依 LICENSE 全文判斷授權；只允許 MIT、BSD、Apache-2.0。偵測不到的 SDK 套件必須寫進 `scripts/license_exceptions.json` 並附理由。

## 影響

- 升級 Flutter 時，要同步修改 `.github/workflows/ci.yml` 的 `FLUTTER_VERSION` 與本檔。
- 新增任何相依套件時，CI 的 `licenses` 工作會自動檢查授權。
