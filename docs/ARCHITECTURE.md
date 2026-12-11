# 架構

## 1. 系統組成

```
飼主 App（Flutter，離線優先）
 ├─ UI 層（features/*）
 ├─ 應用層：工作流狀態機（workflows/*）
 ├─ 領域層：packages/triage_engine（純 Dart，無 UI、無 I/O）
 ├─ 推論層：packages/vision_modules（LiteRT 模型載入與前後處理）
 ├─ 資料層：本機加密資料庫（drift + SQLCipher）
 └─ 內容：clinical/（規則、物種表、題庫、參考圖說明；打包為 assets）

獸醫端網頁平台（Phase 2）  ── backend/（FastAPI + PostgreSQL）
ML 訓練與評測（Python）     ── ml/、benchmark/
```

設計原則：

1. **判斷邏輯集中在 `triage_engine`**：純函式、可重現、100% 測試覆蓋。UI 和 LLM 都碰不到分級的產生過程。
2. **臨床內容是資料，不是程式碼**：規則、閾值、題庫都放在 `clinical/` 的 JSON 中，有 schema 驗證與審核狀態。改臨床內容不需要改程式。
3. **本機優先**：Phase 0–1 沒有後端也能完整運作。
4. **模組可插拔**：每個疾病模組是 `vision_modules` 中的一個註冊項目，未驗證的模組不會被載入。

## 2. 技術選型（已定案；變更需寫 ADR）

| 範圍 | 選擇 | 理由 |
| --- | --- | --- |
| App 框架 | Flutter（最新穩定版）、Dart 3 | 一套程式碼支援 iOS 與 Android；繪圖彈性高，適合做化身 |
| 狀態管理 | Riverpod | 可測試、編譯期安全 |
| 路由 | go_router | 官方維護 |
| 本機資料庫 | drift（SQLite）＋ SQLCipher | 型別安全的查詢、可做 migration、整庫加密 |
| 金鑰保存 | flutter_secure_storage（Keychain／Keystore） | 資料庫金鑰不落地成明文 |
| 端側推論 | LiteRT（原 TensorFlow Lite）；iOS 可選 Core ML | 跨平台、支援 INT8 量化 |
| 圖表 | fl_chart | 打卡趨勢與就診摘要 |
| PDF | pdf 套件 | 離線產生就診摘要 |
| 化身 | CustomPainter（ADR 0008） | 參數化、狀態由紀錄推導；不需要新套件，golden test 鎖住外觀 |
| 地圖 | 先用外部地圖 App 導航（url_launcher），內嵌地圖於 ADR 評估 | 降低成本與權限 |
| 在地化 | flutter_localizations ＋ ARB | zh-TW 預設 |
| ML | Python、uv、TensorFlow／Keras，直接匯出 LiteRT（INT8）。原規劃的 PyTorch → LiteRT 轉換器（litert-converter）沒有 Windows 版，見 ADR 0010 | 能在 Windows 本機訓練與量化 |
| 標註 | Label Studio（自架在本機） | 開源、支援影像分類與框選 |
| 後端（Phase 2） | FastAPI、PostgreSQL、S3 相容物件儲存 | 與 ML 共用 Python |
| CI | GitHub Actions | 與 repo 整合；macOS runner 可編譯 iOS |

所有相依套件的實際版本在初始化時鎖定，記錄在 `docs/decisions/0001-tech-stack.md`。

## 3. Repo 結構

GitHub：`https://github.com/WEICHENG28/TanCare`；本機路徑：`D:\TanCare_app\tancare`。

```
tancare/
  AGENTS.md  CLAUDE.md  README.md  LICENSE  CODEOWNERS
  .github/workflows/        CI
  app/                      Flutter App
    lib/
      core/                 主題、路由、在地化、錯誤處理
      data/                 drift 資料庫、repository
      features/
        pets/  checkin/  baseline/  red_flags/  timeline/
        visit_summary/  clinics/  avatar/  settings/  consent/
        triage/             Phase 1：影像引導式問診
      workflows/            狀態機（見 AI_WORKFLOWS）
    assets/clinical/        由 clinical/ 打包產生，不要手改
    test/  integration_test/
  packages/
    triage_engine/          純 Dart：規則、基準線、異常偵測、事前機率、分級合併
    vision_modules/         模型註冊、前後處理、照片品質檢查
  clinical/
    schema/                 JSON Schema
    species/                物種與生命階段表
    rules/                  紅旗與異常規則
    questions/              問診題庫（Phase 1）
    reference_images/       參考圖的說明 JSON（圖檔另存）
    vignettes/              規則的情境測試（固定輸入與預期分級，由 triage_engine 測試執行）
    evidence/               從文獻整理的關鍵數字，附出處
  modules/registry.json     疾病模組註冊表
  ml/                       訓練、評估、匯出
  benchmark/                特寵分級評測集與執行器
  backend/                  Phase 2
  scripts/                  env.ps1、內容檢查、下載文獻等
  docs/
```

## 4. 模組邊界

- `triage_engine` 不得相依 Flutter、資料庫或網路。輸入是不可變的資料物件，輸出是 `TriageResult`。
- `TriageResult` 只能由 engine 內部建構；它的欄位包括 `level`、`candidates`、`reasons`、`ruleRefs`（ID＋版本）、`moduleRefs`、`followUpAt`。
- LLM（Phase 2 選配）只能透過 `SymptomExtractor` 介面輸出 `SymptomSlots`，以及透過 `ExplanationRewriter` 介面輸出文字；兩者都不能接觸 `TriageResult` 的建構。
- `vision_modules` 只回傳 `ModuleOutput`（類別機率、信心、品質旗標），由 engine 決定如何影響分級。

## 5. 環境建置（全部裝在 D:\TanCare_app）

agent 依下列步驟自行完成，並把實際版本寫進 ADR 0001：

1. 確認 VS Code 終端機已套用 `D:\TanCare_app\.vscode\settings.json` 的環境變數（`echo $env:PUB_CACHE` 應為 `D:\TanCare_app\cache\pub`）。其他終端機先執行 `scripts/env.ps1`。
2. **JDK**：下載 Temurin JDK 17 zip（不要用安裝程式），解壓到 `D:\TanCare_app\tools\jdk`。版本以當時 Flutter 與 Android Gradle Plugin 的要求為準。
3. **Flutter SDK**：`git clone` 穩定版分支到 `D:\TanCare_app\tools\flutter`，執行 `flutter config --no-analytics`，再執行 `flutter doctor`。
4. **Android SDK**：下載 command-line tools zip，解壓到 `D:\TanCare_app\tools\android-sdk\cmdline-tools\latest`，用 `sdkmanager` 安裝 platform-tools、platforms 與 build-tools，並執行 `flutter config --android-sdk D:\TanCare_app\tools\android-sdk`。**不安裝 Android Studio**，避免寫入 C 槽；模擬器 AVD 放在 `D:\TanCare_app\cache\android\avd`。
5. **uv**：下載獨立執行檔到 `D:\TanCare_app\tools\uv`，Python 由 `uv python install` 裝到 `D:\TanCare_app\tools\python`。
6. **Label Studio**（Phase 1）：用 uv 建立獨立環境，資料目錄設在 `D:\TanCare_app\data\label-studio`。
7. 驗證：`flutter doctor` 中 Android 項目全綠（iOS 項目在 Windows 上本來就不可用）；`ml/` 執行 `uv sync --group train` 後，`uv run --group train python -c "import tensorflow"` 成功（ADR 0010）。Keras 下載的權重存在 `KERAS_HOME=D:\TanCare_app\cache\keras`。

**iOS**：Windows 無法編譯 iOS。上架前用 GitHub Actions 的 macOS runner 建置與簽署，簽署憑證由使用者以 GitHub Secrets 提供（見 HUMAN_TASKS）。

## 6. CI（GitHub Actions）

每個 PR 都要通過：

| 工作 | 內容 |
| --- | --- |
| `dart` | `dart format --set-exit-if-changed`、`flutter analyze`、`flutter test --coverage`；`triage_engine` 覆蓋率必須 100% |
| `clinical` | 所有 `clinical/**/*.json` 通過 JSON Schema 驗證；規則 ID 唯一；每條規則都有對應測試 |
| `copy` | ARB 禁用詞檢查（SAFETY 第 6 節） |
| `python` | `ruff`（含 `ml/`）、`mypy --strict`、`pytest`（`scripts/`） |
| `ml` | `ml/` 的 `mypy --strict`、`pytest`；不安裝 TensorFlow、不訓練（ADR 0010） |
| `secrets` | gitleaks |
| `licenses` | 相依套件授權白名單檢查 |
| `release-gate` | 只在 release 分支與 tag 執行：`scripts/check_clinical_release.py`，有 draft 就失敗（S6） |
| `ios-build` | release tag 時在 macOS runner 建置 |
