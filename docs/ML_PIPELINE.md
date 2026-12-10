# ML 流程：疾病模組、證據表與評測集

## 1. 證據表（Phase 0 就要做）

目的：讓所有規則、事前機率、文案都能追溯到文獻。

- agent 依 `docs/research_manifest.yaml` 下載 `access: open` 的 PDF 到 `D:\TanCare_app\research\papers\{id}.pdf`（不進 Git）。
- 從每篇擷取關鍵數字，寫成 `clinical/evidence/{id}.yaml`：

```yaml
source_id: oneill2020_rabbit
citation: "O'Neill DG et al. Vet Rec 2020"
url: https://pmc.ncbi.nlm.nih.gov/articles/PMC7279133
population: "England primary care, n=6349 (2506 reviewed)"
facts:
  - id: rabbit.prev.overgrown_molars
    statement: "Overgrown molar teeth prevalence"
    value: 7.6
    unit: percent
    location: "Table 2"
    extracted_by: agent
    checked_by: null   # 人工抽查後填
```

- 每個數字都要標明出自哪個表或哪一頁。擷取完成後，隨機抽 10% 由人工核對（HUMAN_TASKS）。
- 有著作權的原文不得放進 repo；evidence 檔只放數字與自己寫的簡短描述。

## 2. 疾病模組的開發循環

| 步驟 | 產出 | 位置 |
| --- | --- | --- |
| 1. 定義 | 物種、問題、輸入、類別、「照片不合格」定義 | `ml/modules/{module_id}/SPEC.md` |
| 2. 標註手冊 | 由獸醫撰寫或審核，附標準圖例 | `ml/modules/{module_id}/LABELING.md` |
| 3. 收集 | 每類先收 300–500 張，來源至少 3 家醫院加飼主 | `D:\TanCare_app\data\{module_id}\raw\` |
| 4. 標註 | 雙人獨立標註，不一致時仲裁；記錄標註者一致性（Cohen's κ） | Label Studio 匯出到 `data\{module_id}\labels\` |
| 5. 切分 | 依**來源**切分：外部測試集來自完全沒參與訓練的醫院；同一隻寵物的照片不跨集合 | `data\{module_id}\splits\`（JSON 清單可進 Git，不含影像） |
| 6. 訓練 | 共用輕量主幹（MobileNet、EfficientNet-Lite 類）＋疾病分類頭；固定亂數種子；記錄實驗 | `ml/train.py`，結果在 `D:\TanCare_app\models\` |
| 7. 校準 | 溫度縮放（temperature scaling）；在驗證集上依敏感度目標設定門檻 | |
| 8. 外部驗證 | 敏感度、特異度、照片不合格率、混淆矩陣、95% 信賴區間 | `ml/reports/{module_id}/{version}.md` |
| 9. 匯出 | INT8 量化 LiteRT；比對量化前後的指標，差異超過容許值就不得發布 | |
| 10. 上線關卡 | 走 AI_WORKFLOWS 的 W7 與 SAFETY 第 5 節 | `modules/registry.json` |

照片品質檢查（Q1）是所有影像模組共用的獨立模型，最先開發。

## 3. 模組優先順序（依規劃書）

| 優先 | 模組 ID | 類型 |
| --- | --- | --- |
| P1 | `rabbit_gi_stasis_alert` | 規則＋基準線（非影像） |
| P1 | `rabbit_feces_form` | 影像 |
| P1 | `rabbit_incisor_malocclusion` | 影像 |
| P1 | `hamster_wet_tail` | 影像 |
| P2 | `rabbit_pain_video`、`rabbit_perineal_soiling`、`guinea_pig_eye`、`hamster_eye`、`guinea_pig_skin`、`rabbit_head_tilt_video` | 影像或影片 |
| P3 | `tortoise_shell_beak`、`parrot_feather_damage`、`rabbit_xray_gastric_dilation`（獸醫端） | — |

## 4. 預訓練資料集

| 資料集 | 用途 | 授權狀態 |
| --- | --- | --- |
| PetFace（ECCV 2024） | 兔、鼠臉部特徵預訓練；毛色萃取 | 僅限研究用途，需填表申請（HUMAN_TASKS）；商用前需另取得同意 |
| AP-10K（NeurIPS 2021） | 姿勢估計預訓練（歪頭、弓背） | agent 下載前先確認授權 |
| ImageNet 預訓練權重（timm） | 一般主幹 | 依各權重授權 |

## 5. 特寵分級評測集（benchmark/）

這是本專案最重要的公開成果之一。

- **內容**：情境題（vignette）。每題包含物種、年齡、性別、症狀描述（模擬一般飼主的口吻）、可選的參考圖代碼，以及**正確分級**與可接受的分級範圍。
- **來源**：agent 依 VetCompass 等文獻的常見疾病起草題目；**正確答案必須由至少 2 位獸醫獨立標註並仲裁**，在此之前只能當開發用測試，不能公開宣稱成績。
- **執行器**：`benchmark/run.py` 可對以下對象評測：
  - 炭護的 `triage_engine`（透過 CLI 匯出的 Dart 執行檔或等價的測試介面）；
  - 通用 LLM（OpenAI、Anthropic、Google API；需要使用者提供 API key，存在環境變數，不進 Git），用統一提示詞要求輸出分級。
- **指標**：漏判率（正確為 emergency 或 urgent、卻答 monitor）為主；另報過度分級率、完全一致率、各物種分組結果。
- **公開**：題目與答案以 CC BY 4.0 公開；結果附模型名稱、版本與測試日期。

## 6. 實驗與資料版本

- 每次訓練記錄：資料集版本（splits 清單的 hash）、程式 commit、超參數、亂數種子、指標。用本機 MLflow 或簡單的 JSON 紀錄即可，存放在 `D:\TanCare_app\models\runs\`。
- 公開資料集發布到 Hugging Face Datasets，附 datasheet：來源、同意範圍、去識別方式、已知偏差。
