# 0003：分級引擎骨架與臨床內容檢查

- 日期：2026-12-10
- 狀態：已接受
- 相關：M0.3；SAFETY S1、S2、S3、S6、S7、S9；PRD F0.3、F0.4；AI_WORKFLOWS W1

## 背景

M0.3 要建立 `packages/triage_engine` 的骨架、臨床 JSON 的 schema、內容檢查腳本，以及 release gate。規格寫了要檢查什麼，但沒寫以下幾件事要怎麼做：

1. 怎麼確保 `TriageResult` 只能由引擎產生（S1）。
2. 「每條臨床規則至少有一個觸發與一個不觸發的測試」要怎麼讓 CI 檢查。
3. 紅旗規則的閾值還是 `null`（待獸醫決定），引擎要怎麼處理。
4. 禁用詞要掃哪些文字。

## 選項

**結果的建構限制**

1. 用 `package:meta` 的 `@internal`：只是 lint 警告，擋不住。
2. 建構子設為函式庫私有（`TriageResult._`），由同一個函式庫裡的引擎函式呼叫：其他程式碼在語言層面就無法建構。**採用。**

**規則測試的形式**

1. 每條規則手寫一個 Dart 測試：測試和規則分開放，CI 很難確認每條規則都有測試。
2. 情境測試（vignette）寫成資料，放在 `clinical/vignettes/`：Dart 測試逐一執行，Python 腳本確認每條規則都有觸發與不觸發的情境。**採用。** 這樣獸醫審核規則時，也能在同一個地方看到預期結果。

## 決定

- **分級型別**：`TriageLevel` 的宣告順序就是嚴重度順序（monitor < unable < urgent < emergency），`combine` 取較嚴重者。引擎不含任何使用者看得到的文字，只輸出 `ReasonCode`，由 App 對應到 ARB 字串。
- **失敗處理（S3）**：所有引擎函式都包在 `guardedTriage` 裡，任何例外都變成 `unable`。紅旗題漏答時至少是 `unable`。題庫不存在、格式錯誤，或 release build 中沒有已核准的規則時，結果是 `unable`，不會是 `monitor`。
- **內容模式（S6 的第二道防線）**：`RuleSet.fromJson(mode: release)` 只保留 `vet_approved` 的規則；`deprecated` 的規則在任何模式下都會被丟掉。第一道防線是 CI 的 release gate。
- **紅旗全部不成立**：結果是 `monitor`，並附上呼叫端傳入的 `nextCheckAt`（DATA_MODEL 規定 `monitor` 必須有複查時間）。這個時間該設多久屬於臨床決定，列入 HUMAN_TASKS B3，在 M0.6 實作畫面時使用。
- **紀錄（S7）**：每個結果都帶有所有被評估的規則 ID 與版本（不論是否觸發），以及 `engineVersion`。
- **檢查腳本**：
  - `scripts/check_clinical.py`（CI `clinical`）：`clinical/` 下每個 JSON 都必須有對應的 schema；檢查規則 ID 唯一、前綴與物種、changelog 版本、紅旗題目的 `{佔位符}`、每個物種最多 8 題。只以 `expert_opinion_required` 為依據的 draft 不得填數值。紅旗規則一定要有情境測試；異常規則等數值定案後才要求（之前只列為待辦資訊）。
  - `scripts/check_copy.py`（CI `copy`）：掃描 ARB 訊息，以及規則中給飼主看的欄位（`question`、`rationale`、`owner_guidance`）。禁用詞、劑量樣式與藥名清單放在 `scripts/copy_rules.json`；例外必須寫明檔案、鍵、詞與理由。
  - `scripts/check_clinical_release.py`（CI `release-gate`，只在 `release/**` 分支與 `v*` 標籤執行）：任何非 `vet_approved` 的內容都會擋下；`CODEOWNERS` 仍是佔位的 `@vet-reviewers` 時也會擋下。
- **新相依**：`packages/triage_engine` 只相依 `meta`（BSD-3-Clause，Dart 團隊維護，用於 `@immutable`）；開發相依為 `test`、`very_good_analysis`。

## 影響

- 目前所有臨床內容都是 draft，所以 release gate 一定會失敗。這是預期行為，要等獸醫審核小組成立（B2、B3）才會通過。
- 新增規則時，要同時新增情境測試，否則 CI `clinical` 會失敗。
- 異常規則（F0.3）的評估與它的情境測試格式在 M0.5 加入；`vignette.schema.json` 屆時擴充。
- 藥名清單只是起點，遇到新藥名就要補進去。這份清單擋不住所有藥名，所以 LLM 輸出的過濾器（Phase 2）不能只依賴它。
