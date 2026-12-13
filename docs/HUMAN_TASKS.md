# 需要人來做的事

規則：agent 能做的都自己做。只有需要使用者本人的帳號、付款、簽名、法律判斷，或需要獸醫專業判斷時，才列在這裡。每一項都寫明 agent 要先準備好什麼，讓使用者只需要「確認」或「簽名」。

狀態：`待辦`、`agent 已備妥`、`進行中`、`完成`。agent 每次更新本檔時，同步在回報中說明。

## A. 帳號與基礎設施

| # | 事項 | 為什麼需要人 | agent 先準備 | 狀態 |
| --- | --- | --- | --- | --- |
| A1 | GitHub repo `WEICHENG28/TanCare` 與 `gh auth login` | 需要本人帳號 | 已推送；`main` 分支保護（必須走 PR、CI 必須通過、禁止 force push）；標籤 `clinical`、`dependencies`、`safety`。commit 使用 GitHub noreply email（`git config --local`） | 完成 |
| A2 | Google Play 開發者帳號（一次性費用） | 付款與身分驗證 | 上架檢查清單、商店文案草稿、截圖 | 待辦（Phase 3 前） |
| A3 | Apple Developer Program（年費） | 付款與身分驗證 | 同上；GitHub Actions macOS 建置流程 | 待辦（Phase 3 前） |
| A4 | iOS 簽署憑證與描述檔放進 GitHub Secrets | 憑證屬於本人帳號 | 逐步操作說明 | 待辦（Phase 3 前） |
| A5 | 雲端 LLM 的 API key（評測集比較用） | 付款 | 評測執行器；預估費用 | 待辦（Phase 2） |
| A6 | 備份 Android 簽署金鑰 | 金鑰遺失就無法更新已安裝的 App；備份位置要由本人決定 | 金鑰已產生在 `D:\TanCare_app\secrets\`（不在 Git），步驟見該資料夾的 `README.txt`：複製 `tancare-release.jks` 到安全處，並把 `key.properties` 裡的密碼存進密碼管理器 | 待辦（傳 APK 給飼主前） |

## B. 獸醫與臨床

| # | 事項 | 為什麼需要人 | agent 先準備 | 狀態 |
| --- | --- | --- | --- | --- |
| B1 | 找到第一位特寵獸醫顧問 | 人際關係與專業 | 邀請信草稿（中英）、專案一頁簡介、合作內容與回饋說明（共同作者、曝光） | 待辦 |
| B2 | 成立獸醫審核小組（目標 ≥ 2 位） | 同上 | 審核流程說明、審核表單、GitHub 帳號加入 CODEOWNERS 的步驟 | 待辦 |
| B3 | 審核所有 draft 臨床內容（紅旗規則、閾值、生命階段表、參考圖） | 需要獸醫判斷 | 每條規則都已附文獻依據；紅旗規則的測試情境在 `clinical/vignettes/`；`uv run python scripts/check_clinical.py` 會列出還沒定案的數值。另外要決定：紅旗快篩全部不成立時，多久後提醒飼主再檢查一次（填在 `clinical/rules/rabbit.red_flags.json` 與 `hamster.red_flags.json` 的 `follow_up.hours`；App 目前暫定 24 小時，只用於 debug build）；並確認 ADR 0005 對異常規則條件的解讀（「N 小時內記錄到的值全為 0」「最新幾筆都低於基準的某比例」「比之前 N 天內最高體重少某比例」）是否符合臨床用意 | 待辦 |
| B4 | 撰寫或審核各模組的標註手冊 | 同上 | 手冊草稿與待標圖例 | Phase 1 |
| B5 | 評測集正確答案的獨立標註（≥ 2 位獸醫） | 同上 | 題目草稿、標註介面 | Phase 1–2 |
| B6 | 抽查 10% 的證據表數字 | 確保擷取正確 | 已備妥 `clinical/evidence/SPOT_CHECK.md`：從 156 個數字中抽出 16 個，附原文位置與 PDF 頁碼（PDF 在 `D:\TanCare_app\research\papers\`）。使用者或獸醫都可以核對；核對後在該事實的 `checked_by` 填上代號 | 進行中（3/16 + 補充清單 0/3） |

## C. 合作與資料

| # | 事項 | 為什麼需要人 | agent 先準備 | 狀態 |
| --- | --- | --- | --- | --- |
| C1 | 洽談 2–3 家合作醫院提供去識別照片 | 需要簽約 | 合作提案、資料使用協議草稿、去識別流程說明 | 待辦 |
| C2 | 申請 PetFace 資料集（表單需本人填寫並同意研究用途） | 本人同意條款 | 填表內容草稿 | Phase 1 |
| C3 | 寄信向 Feighelstein 等研究團隊申請兔子疼痛資料 | 以本人名義聯絡 | 英文信件草稿已備妥：`docs/outreach/c3-rabbit-pain-data-request.md`（收件人請照論文的通訊作者填） | 可寄（不急，疼痛模組在 Phase 2） |
| C4 | 聯絡蘇黎世大學兔子 X 光團隊洽談合作 | 同上 | 信件草稿 | Phase 3 |
| C5 | 招募種子飼主（PTT 兔板、鼠板、FB 社團等） | 以本人身分發文、建表單、聯絡飼主 | 已備妥 `docs/recruitment/`：招募文（PTT、FB、私訊）、報名表題目、測試說明、同意書草稿、每週回報與結束問卷。測試版 APK 用 `scripts/build_test_apks.ps1` 產生在 `D:\TanCare_app\dist\`（只傳 `-test.apk`）。目標 20 位、4 週後 ≥ 40% 每週打卡 ≥ 3 天 | 素材完成，等你發文 |
| C6 | 用瀏覽器手動取得 3 份開放資料 | 網站有防機器人驗證，或需要台灣網路 | ①② 已由 agent 用 Claude in Chrome 完成並建立證據檔；③ 農業部兔子飼養指南已從官網下架（使用者 2026-12-10 確認），從 manifest 移除 | 完成 |
| C7 | 決定是否取得 4 篇付費文獻的全文：`oparil2019_rabbit_gi`（JAVMA）、`minarikova2015_guinea_pig`（Vet Rec）、`kondo2008_hamster_tumors`（Vet Pathol）、`bsfs2016_reliability`（Neurogastroenterol Motil） | 需要付費、機構帳號，或以本人名義寫信向作者索取 | 4 篇都已建立摘要層級的證據檔（標示 `access: paywalled`）。最需要全文的是 oparil2019，兔子腸胃停滯模組（M1.2）需要其中表格的數字 | 待決定（M1.2 前） |
| C8 | 補齊醫院清單：桃園、新竹、苗栗、宜蘭、花蓮、台東、嘉義、屏東等縣市目前沒有收錄；也請醫院確認自己的資料（`clinic_confirmed`） | 這些醫院多半只有 Facebook 或 LINE、或官網打不開，需要打電話或由醫院本人確認；種子飼主也可以推薦 | `clinics/tw.clinics.json` 已有 11 間（每筆附官網來源）與 schema；App 的「回報資料錯誤」會開 GitHub issue 表單（`clinic_correction.yml`），新增一間只要填一筆資料並通過 `scripts/check_clinics.py` | 進行中（11 間） |
| C9 | 申請 RatsPain 資料集（大鼠疼痛表情照片） | 必須用本人的學校或研究機構 Email 寄出，並同意只用於研究、不轉給第三方、不營利 | 英文申請信草稿：`docs/outreach/c9-ratspain-application.md`。拿到資料後只用來驗證疼痛表情模型的方法，不訓練要放進 App 的模型（ADR 0010） | 選做（沒有機構 Email 就跳過） |
| C10 | 補充寵物定位資料：註冊 Roboflow 並挑選資料集 | 下載需要帳號，網站也擋自動讀取 | 只挑標示 CC BY 4.0 的兔、倉鼠、天竺鼠資料集，下載 zip 放到 `D:\TanCare_app\dataoboflow\`，告訴我資料集網址，我會記錄來源與授權。API key 不要貼在對話裡 | 選做（目前先用 Open Images） |

## D. 法律

| # | 事項 | 為什麼需要人 | agent 先準備 | 狀態 |
| --- | --- | --- | --- | --- |
| D1 | 律師審閱：免責聲明、對外用語（非診斷）、隱私權政策、使用條款 | 法律判斷 | 全部初稿與疑問清單 | Phase 1 末 |
| D2 | 資料提供同意書（飼主、醫院）審閱 | 同上 | 初稿；種子飼主測試同意書草稿在 `docs/recruitment/04-consent-draft.md`，已加入照片貢獻條款（M0.10）。App 內的照片貢獻說明（隱私文字 `0.2.0-draft`）也要一起審 | Phase 1 前 |
| D3 | 決定授權：程式碼 Apache-2.0、資料集 CC BY-NC 4.0、評測集 CC BY 4.0 | 所有權人決定 | 各授權差異說明 | Phase 0 |

## E. 設計

| # | 事項 | 為什麼需要人 | agent 先準備 | 狀態 |
| --- | --- | --- | --- | --- |
| E1 | 化身原創角色的最終美術（可外包） | 美感與品牌決定 | v0 佔位版本已完成（M0.8）：6 種物種底模、毛色與斑紋、立耳／垂耳、幼年與老年外觀、5 種狀態。參數與狀態表在 ADR 0008，目前外觀見 `app/test/features/goldens/avatar_*.png`。最終美術只要替換 `AvatarPainter`（或改用 Rive），狀態判斷不用改 | v0 完成，等美術決定 |
| E2 | 參考圖的繪製或實拍（便便、門牙、尾部等） | 需要真實素材或插畫 | 每組參考圖的清單與說明文字 | Phase 0 |
