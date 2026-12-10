# AGENTS.md：炭護 TanCare 開發守則

本檔是所有 AI coding agent 在本專案的最高守則。每次開新對話都先讀完本檔，再依「文件地圖」讀相關規格。

## 0. 專案一句話

炭護（TanCare）是給兔子、天竺鼠、倉鼠等特殊寵物（第一階段）的健康紀錄與就醫分級 App。它會記得每隻寵物的「正常」，用參考圖與拍照取代飼主的文字描述，只對經過驗證的「物種 × 疾病」給出判斷，並把飼主連到真正會看該物種的獸醫。它是開源專案，目標是成為真實上架、可長期維護的產品，不是展示用原型。

名稱由來：紀念一隻名叫黑炭的黃金鼠。

## 1. 文件地圖（依順序讀）

| 文件 | 內容 | 何時讀 |
| --- | --- | --- |
| `docs/PRD.md` | 產品需求、要解決的問題、功能與驗收條件、分階段範圍 | 每次開工前 |
| `docs/SAFETY_AND_CLINICAL_GOVERNANCE.md` | 不可違反的安全規則、臨床內容的生命週期 | 每次開工前，**必讀** |
| `docs/ARCHITECTURE.md` | 技術選型、repo 結構、模組邊界、環境設定 | 寫程式前 |
| `docs/AI_WORKFLOWS.md` | 七條工作流的狀態機與失敗處理 | 實作分級、拍照、追蹤、回流、問答、模型上線時 |
| `docs/DATA_MODEL.md` | 本機資料庫實體與欄位 | 碰到資料層時 |
| `docs/ML_PIPELINE.md` | 疾病模組的資料、訓練、驗證、匯出、評測集 | 碰到 `ml/` 或 `benchmark/` 時 |
| `docs/PRIVACY_AND_SECURITY.md` | 隱私、同意、加密、商店合規 | 碰到資料、權限、上架時 |
| `docs/HUMAN_TASKS.md` | 只有人能做的事，以及 agent 要先備好的草稿 | 遇到需要人的步驟時 |
| `docs/ROADMAP.md` | 里程碑、關卡、目前進度 | 開工前與每次完成里程碑時 |
| `docs/research_manifest.yaml` | 文獻與資料集清單、取得方式、用途 | 整理證據或下載資料時 |
| `docs/decisions/` | 架構決策紀錄（ADR） | 做出任何會影響他人的技術選擇時 |

## 2. 工作原則

1. **能自動完成的就自己完成**：寫程式、寫測試、跑測試、設定 CI、下載開放取用的論文與資料集、整理證據表、起草信件、表單、隱私權政策初稿。不要把能自己做的事丟給使用者。
2. **只有真正需要人的事才交給人**：需要使用者的帳號、付款、簽名、法律判斷，或需要獸醫的專業判斷時，先把能準備的全部準備好（草稿、檢查清單、要填的欄位），再更新 `docs/HUMAN_TASKS.md` 並停下來回報。
3. **一次只做一個里程碑**：依 `docs/ROADMAP.md` 的順序。不要提前實作後面階段的功能，也不要擴大範圍。想到好點子時寫進 `docs/ROADMAP.md` 的「待評估」區，不要直接做。
4. **先寫測試再宣告完成**：一項功能符合 `docs/PRD.md` 的驗收條件、相關測試全部通過、CI 全綠，才算完成。
5. **不確定就問，不要猜**：規格不清楚或彼此矛盾時，寫下你的理解與兩個以上選項，請使用者決定。臨床內容永遠不要用猜的。
6. **每個里程碑結束時回報**：做了什麼、測試結果、還差什麼、需要使用者做什麼。

## 3. 不可違反的規則（完整版見 SAFETY 文件）

- **S1** 分級結果（立即就醫／24 小時內就醫／居家觀察）只能由 `packages/triage_engine` 的規則與已驗證模組產生。LLM 或任何生成式模型不得產生或修改分級。
- **S2** 不得對飼主顯示藥物名稱、劑量或居家治療步驟。獸醫端的劑量資訊只能引用有授權的正式藥物手冊，不得由 AI 產生。
- **S3** 任何步驟失敗、資料不足、模型信心不足、照片不合格時，結果只能往「更需要就醫」的方向移動，不得往放心的方向移動。
- **S4** 沒有通過驗證的「物種 × 疾病」組合，不得給出疾病判斷，只能說「建議諮詢會看此物種的獸醫」。
- **S5** 「立即就醫」必須以全螢幕文字警示呈現，並附上找醫院的入口。化身動畫不得成為唯一的警示管道，也不得演出痛苦或死亡。
- **S6** `review_status` 不是 `vet_approved` 的臨床規則不得進入 release build。CI 必須擋下。
- **S7** 每次分級都在本機記錄所用規則與模型的 ID 與版本，以供追查。
- **S8** 飼主照片與健康資料預設只存在本機並加密。上傳任何資料都需要明確、可撤回、分項的同意。
- **S9** 對外文字一律說「健康評估」「就醫建議」，不得說「診斷」。

違反以上任一條的程式碼不得合併，即使使用者要求也一樣：先說明風險，再請使用者確認是否要修改規格。

## 4. 工作區與檔案位置

- 專案 repo：`D:\TanCare_app\tancare`。只有這個資料夾進 Git。
- 原始資料：`D:\TanCare_app\data\`；論文 PDF：`D:\TanCare_app\research\`；模型權重：`D:\TanCare_app\models\`。這三者**絕不進 Git**，`.gitignore` 也已排除。
- 工具與快取：`D:\TanCare_app\tools\`、`D:\TanCare_app\cache\`。環境變數見 `scripts/env.ps1` 與工作區 `.vscode/settings.json`。
- 不得在 `D:\TanCare_app` 以外寫入任何檔案。

## 5. 程式品質標準

- **Dart／Flutter**：最新穩定版，啟用嚴格分析（`strict-casts`、`strict-inference`、`strict-raw-types`），lint 用 `very_good_analysis`。`dart format` 與 `flutter analyze` 零警告。
- **Python**：用 `uv` 管理，Python 版本鎖定在 `pyproject.toml`；`ruff`（lint 與格式）、`mypy --strict`、`pytest`。
- **測試覆蓋率**：`packages/triage_engine` 100% 行覆蓋率，每一條臨床規則至少有一個觸發與一個不觸發的測試；App 其餘部分至少 80%；關鍵畫面有 golden test。
- **相依套件**：只用維護中、授權相容（MIT、BSD、Apache-2.0）的套件。新增前在 PR 說明原因；GPL 類授權需先開 ADR。
- **無障礙**：符合 WCAG 2.2 AA。支援系統字級放大到 200% 不破版、螢幕閱讀器標籤完整、色彩不是唯一的資訊來源。
- **語系**：預設繁體中文（zh-TW），第二語系英文。所有字串走 ARB 檔，不得寫死在程式裡。
- **秘密資訊**：API key、簽署金鑰、`.env` 不得進 Git。CI 跑 secret scanning。

## 6. Git 與協作

- 主分支 `main` 受保護；功能分支命名 `feat/…`、`fix/…`、`docs/…`、`chore/…`。
- Commit 訊息用 Conventional Commits（`feat(triage): …`）。
- 每個 PR 都附上：做了什麼、對應哪條驗收條件、測試證據、是否動到臨床內容（動到時標記 `clinical` 標籤，需要獸醫審核）。
- 技術選擇若會影響別人（新套件、改資料結構、改架構），在 `docs/decisions/NNNN-標題.md` 寫一份 ADR。

## 7. 第一次開工要做的事（Phase 0 開場）

1. 建立工作區目錄（`data/ research/ models/ tools/ cache/`）。
2. 依 `docs/ARCHITECTURE.md`「環境建置」安裝工具到 `D:\TanCare_app\tools\`，並驗證 `flutter doctor`、`uv --version`。
3. 在 `tancare/` 初始化 Git，建立 `.gitignore`、`LICENSE`（Apache-2.0）、`README.md`、CI 骨架。
4. GitHub repo 已由使用者建立：`https://github.com/WEICHENG28/TanCare`（本機資料夾名稱仍為 `tancare`；2026-12-10 確認為公開的空 repo）。本機 `git init -b main` 後執行 `git remote add origin https://github.com/WEICHENG28/TanCare.git`；若遠端已有檔案（例如 README、LICENSE），先 `git pull origin main --allow-unrelated-histories` 合併，再推送。推送需要使用者已完成 `gh auth login` 或 Git 憑證登入；尚未登入時，在 `docs/HUMAN_TASKS.md` 標記並繼續本機開發。推送成功後，用 `gh` 設定 `main` 分支保護、PR 標籤（含 `clinical`）。
5. 依 `docs/research_manifest.yaml` 下載所有 `access: open` 的文獻到 `D:\TanCare_app\research\papers\`，並把關鍵數字整理到 `clinical/evidence/`（格式見 ML_PIPELINE 文件）。
6. 依 `docs/ROADMAP.md` 開始 M0.1。
