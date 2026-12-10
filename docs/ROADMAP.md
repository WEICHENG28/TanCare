# 里程碑與進度

agent 依順序執行。每完成一個里程碑：更新本表狀態、在回報中附上測試結果，然後停下來等使用者確認。時程為粗估。

## Phase 0：準備與打卡 MVP（約 0–3 個月）

| 里程碑 | 內容 | 完成條件 | 狀態 |
| --- | --- | --- | --- |
| M0.1 | 工作區、工具、repo、CI 骨架、授權、README | `flutter doctor` 通過；CI 在空專案上全綠；GitHub repo 建立（或 A1 待辦） | 完成（2026-12-10） |
| M0.2 | 文獻下載與證據表 | `research_manifest.yaml` 中所有 open 項目已下載並建立 evidence 檔；抽查清單已產生 | 完成（2026-12-10）；3 項需人工下載（HUMAN_TASKS C6） |
| M0.3 | `triage_engine` 骨架、臨床 JSON schema、內容檢查腳本、release gate | 100% 覆蓋；draft 內容在 release 檢查中會失敗 | 完成 |
| M0.4 | 資料層（drift＋SQLCipher）、F0.1 寵物檔案、F0.8 設定與資料主權 | PRD AC 全通過 | 完成 |
| M0.5 | F0.2 打卡、F0.3 基準線與異常、W4 工作流 | 同上 | 未開始 |
| M0.6 | F0.4 紅旗快篩、全螢幕警示、W3 複查排程骨架 | 同上；golden test | 未開始 |
| M0.7 | F0.5 時間軸與就診摘要 PDF、F0.6 醫院地圖 | 同上；種子醫院資料每筆都有來源 | 未開始 |
| M0.8 | F0.7 化身 v0（先寫化身技術 ADR） | 同上 | 未開始 |
| M0.9 | 內部測試版（Android APK）、種子飼主招募素材 | 可安裝、可完整走完所有 Phase 0 流程 | 未開始 |

M0.1 備註：
- CI 已有 `dart`、`licenses`、`python`、`secrets` 四項，都設為 `main` 的必要檢查。`clinical`、`copy`、`release-gate` 在 M0.3 加入（它們依賴的檢查腳本屬於 M0.3）；加入後要同步更新分支保護的必要檢查清單。`ios-build` 在 M0.9 或 Phase 3 加入。
- PyTorch 驗證（ARCHITECTURE 第 5 節第 7 步）延到 Phase 1 建立 `ml/` 時再做，避免提前引入還用不到的大型相依套件。

M0.2 備註：
- 19 篇開放文獻已用 `scripts/fetch_research.py` 下載到 `D:\TanCare_app\research\papers\`，每篇各有證據檔；另外 4 篇付費文獻建立了摘要層級的證據檔。證據檔共 23 份，含 156 個有數值的事實。CI 的 `python` 工作會用 `scripts/check_evidence.py` 檢查：schema、manifest ID、事實 ID 不重複、數值須落在信賴區間內。
- manifest 中 `access: open` 的資料集（AP-10K、Roboflow）不屬於文獻，留到 Phase 1 使用前再下載並確認授權。

M0.3 備註（細節見 ADR 0003）：
- `packages/triage_engine`：分級等級與合併、只能由引擎建構的 `TriageResult`、臨床規則載入（release 模式只留 `vet_approved`）、紅旗快篩的評估。52 個測試，行覆蓋率 100%。
- 紅旗規則的情境測試放在 `clinical/vignettes/`（兔子 10 個、倉鼠 7 個情境），由引擎測試執行，`check_clinical.py` 確認每條規則都有觸發與不觸發的情境。
- CI 新增 `clinical`、`copy`、`release-gate` 三項；前兩項已加入 `main` 的必要檢查，`release-gate` 只在 release 分支與 tag 執行。
- 異常規則（F0.3）的評估留到 M0.5；紅旗畫面與 `TriageSession` 留到 M0.6。

M0.4 備註（細節見 ADR 0004）：
- 加密資料庫：用 `package:sqlite3` 的 hooks 打包 SQLCipher（原本的 `sqlcipher_flutter_libs` 已停止維護）。開啟時確認 `cipher_version` 與金鑰，失敗就顯示錯誤畫面，不會改用未加密的資料庫。時間以 UTC 文字儲存。
- F0.1：多隻寵物、估計年齡、生命階段（目前數值都是 null，所以顯示「尚未判定」；debug build 會加上「待獸醫審核」標籤）、封存、兩次確認後刪除。
- F0.8：匯出 zip、兩次確認後刪除全部資料、語言切換（跟隨系統／繁中／英文）、字級跟隨系統、5 項同意開關。
- App 測試 54 個，覆蓋率 93.7%；每個頁面都有 200% 字級的不破版測試（中英文各一）。引擎測試 66 個，覆蓋率 100%。
- 留給 M0.9：App 內的授權頁要加上 SQLCipher 與 OpenSSL 的授權聲明。

**關卡 A**：種子飼主連續打卡 4 週的比例達到使用者設定的目標；紅旗規則經獸醫審核（B3）。

## Phase 1：首批 AI 模組（約 3–9 個月）

| 里程碑 | 內容 |
| --- | --- |
| M1.1 | 照片品質檢查模型（所有影像模組共用） |
| M1.2 | 兔腸胃停滯早期警報（F1.1） |
| M1.3 | 影像引導式問診完整流程（F1.5、W1、W2）、事前機率（F1.6） |
| M1.4 | 兔糞便形態模組 |
| M1.5 | 兔門牙咬合模組 |
| M1.6 | 倉鼠濕尾症模組 |
| M1.7 | 追蹤複查完整版（F1.7）、化身 v1（F1.8） |
| M1.8 | 評測集 v0（開發用）與執行器 |

**關卡 B**：每個上線模組的外部測試敏感度達標；評測集完成獸醫標註。

## Phase 2：開源與獸醫端（約 9–15 個月）

資料集、評測集與論文公開（arXiv）；獸醫端平台測試版；天竺鼠眼睛與皮膚模組；兔疼痛偵測；選配的端側語言模型與雲端知識問答（W6）。

**關卡 C**：論文投稿；獸醫平台有實際使用的醫院。

## Phase 3：正式上架與擴充（約 15–24 個月）

App 公開上架、Product Hunt 發表；獸醫 X 光輔助；陸龜與鸚鵡模組；社群貢獻新物種的流程。

## 待評估（想到的點子先放這裡，不直接做）

- 
