# 炭護 TanCare

給兔子、倉鼠、天竺鼠等特殊寵物的開源健康紀錄與就醫建議 App。

> 這個專案紀念一隻名叫**黑炭**的黃金鼠。
> 像黑炭這樣的小動物很會隱藏病痛，會看牠們的醫生也不多，等主人發現時，往往已經錯過最好的治療時機。
> 炭護想讓每一位飼主更早發現異狀，也更快找到對的醫生。

## 它和一般 AI 聊天機器人有什麼不同

- **記得你的寵物**：每天 30 秒打卡，建立這隻寵物自己的「正常」，偏離時主動提醒。
- **不用會描述病情**：點參考圖、拍照，取代打字。
- **只說驗證過的事**：一個疾病一個模組，各自公開驗證成績與漏判率；沒驗證過的就不判斷。
- **離線、私密**：核心判斷在手機上執行，照片不必上傳。
- **找到對的醫生**：依物種篩選的特寵醫院、一鍵產生就診摘要。

炭護提供的是健康評估與就醫建議，不能取代獸醫診療。

## 專案狀態

開發中，目前在 Phase 0。進度見 [docs/ROADMAP.md](docs/ROADMAP.md)。

## 給開發者

- 開發守則：[AGENTS.md](AGENTS.md)
- 產品需求：[docs/PRD.md](docs/PRD.md)
- 安全與臨床治理：[docs/SAFETY_AND_CLINICAL_GOVERNANCE.md](docs/SAFETY_AND_CLINICAL_GOVERNANCE.md)
- 架構：[docs/ARCHITECTURE.md](docs/ARCHITECTURE.md)

### 本機開發

工具版本見 [docs/decisions/0001-tech-stack.md](docs/decisions/0001-tech-stack.md)（Flutter 3.50.2、Python 3.13，用 uv 管理）。

```powershell
# App
cd app
flutter pub get
dart format --set-exit-if-changed .
flutter analyze
flutter test --coverage

# 腳本與檢查（在 repo 根目錄）
uv sync
uv run ruff check . ; uv run mypy ; uv run pytest
uv run python scripts/check_coverage.py app/coverage/lcov.info --min 80 --exclude "lib/l10n/gen/*"
uv run python scripts/check_licenses.py app

# 測試版 APK（內部版與測試版，ADR 0009）
scripts/build_test_apks.ps1

# ML：照片品質與寵物定位模型（不判斷疾病，ADR 0010）
cd ml
uv sync                                   # 只有測試用的相依套件
uv run mypy ; uv run pytest
uv sync --group train                     # 要訓練時才裝 TensorFlow
uv run python -m tancare_ml.open_images meta ; uv run python -m tancare_ml.open_images images
uv run python -m tancare_ml.vizwiz
uv run python -m tancare_ml.prepare
uv run --group train python -m tancare_ml.train photo_quality
uv run --group train python -m tancare_ml.train pet_locator
```

下載的資料與訓練出的模型放在 repo 外的 `data/`、`models/`，不進 Git。

原始開發者的 Windows 工作區把所有工具與快取放在 `D:\TanCare_app`，做法見 [scripts/env.ps1](scripts/env.ps1) 與 [ADR 0002](docs/decisions/0002-keep-tool-state-on-d-drive.md)。其他環境照一般的 Flutter 與 uv 安裝方式即可。

## 怎麼參與

- **獸醫**：協助審核臨床規則，是本專案最需要的貢獻。
- **飼主**：在 App 中同意後，貢獻去識別的照片。
- **開發者與研究者**：歡迎 PR；資料集與評測集會以開放授權公開。

## 授權

程式碼：Apache-2.0。資料集與評測集的授權會在發布時另行說明。

App 打包的 Noto Sans TC 字型（用於就診摘要 PDF）採 SIL Open Font License 1.1，授權全文在 `app/assets/fonts/NotoSansTC-OFL.txt`。
