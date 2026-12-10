# 0006：紅旗快篩、全螢幕警示與複查排程骨架

- 日期：2026-12-10
- 狀態：已接受
- 相關：M0.6；PRD F0.4；AI_WORKFLOWS W3；DATA_MODEL TriageSession；SAFETY S1、S3、S5、S6、S7、S9

## 背景

M0.6 要做三件事：紅旗快篩（F0.4）、「立即就醫」的全螢幕警示，以及 W3 複查排程的骨架。規格有幾處需要先決定：

1. 全部「沒有」時，多久後提醒飼主再檢查一次。這是臨床數值，規格沒有給，必須由獸醫決定（B3）。
2. 飼主回報「變差了」時，新的檢查要怎麼保證「至少 urgent」，又不違反 S1（等級只能由引擎產生）。
3. 每次快篩要記錄什麼，才能事後追溯（S7）。
4. 醫院清單（F0.6）在 M0.7 才做，這一版的「找醫院」要怎麼處理。

## 決定

### 快篩畫面（F0.4 AC1）

- 首頁每張寵物卡片有旗子按鈕，一次點擊進入快篩；寵物頁與非緊急的提醒卡片也有入口。
- 一頁清單，題目來自 `clinical/rules/{species}.red_flags.json`（兔子 8 題、倉鼠 5 題，都在 8 題以內）。用勾選框作答：有的才勾，沒勾就是「沒有」，所以全部沒有時只要按「完成」一次。
- 題目中還沒定案的數值（例如「超過 {hours} 小時」）顯示「（待獸醫設定）」，不自己編數字。
- 規則檔讀不到時，畫面說明「紅旗清單暫時無法載入」，按鈕仍會走完工作流程，結果是 `unable`，建議 24 小時內諮詢獸醫（S3）。

### 結果（F0.4 AC2、AC3）

- 等級一律由 `triage_engine` 的 `screenRedFlagChecklist` 產生（S1），App 只負責顯示。
- `emergency`：全螢幕文字警示（S5），沒有 AppBar，列出勾選的項目與規則附帶的說明，提供「找附近會看特殊寵物的醫院」按鈕。警示元件從 M0.5 的警報畫面抽出共用（`EmergencyWarning`）。
- `monitor`（全部沒有）：標題是「目前沒有緊急警訊」，內文說明這不代表一定沒問題；列出觀察重點（清單上的題目）與下次檢查時間。畫面上不出現「沒事」「健康」，由 widget test 檢查。
- `urgent`、`unable`：顯示「建議 24 小時內就醫」，附原因與找醫院按鈕。

### 複查間隔（B3 待定）

- 紅旗規則檔新增檔案層級的 `follow_up` 項目：`hours`、說明、`evidence`、`review_status` 與審核欄位。schema 規定紅旗檔必須有它，其他種類的檔案不能有。
- 目前 `hours` 是 null、`review_status: draft`、依據標為 `expert_opinion_required`。`check_clinical.py` 把它列為待審項目；release gate 會擋下 draft 的 `follow_up`。
- debug build 先用**暫定 24 小時**（跟每日打卡的節奏一致），結果帶有 `followUpProvisional` 旗標，畫面寫明「這個時間是暫定的，正式的間隔還在等獸醫設定」。
- release build 沒有已核可的間隔時，結果是 `unable`（往「更需要就醫」的方向，S3），不會出現沒有複查時間的 `monitor`。
- 資料庫也有約束：`monitor` 一定要有 `follow_up_at`。

### 「變差了」（W3）

- 引擎的 `screenRedFlagChecklist` 接受 `ownerReportedWorse`。為真時，等級是清單結果與 `urgent` 合併後的較高者，理由加上 `ownerReportedWorse`，不排複查。這樣「至少 urgent」由引擎保證，App 不自己改等級（S1）。

### W3 骨架

- `monitor` 結果會在 T+n 與 T+n+2 小時各排一則本地通知。通知 ID 由 session ID 雜湊得出，兩則一組，回覆後一起取消。
- 第一次排程時才請求通知權限；被拒或排程失敗時，結果頁改說「請自己記得在這個時間再檢查」，紀錄照常保存。
- 通知文字不含寵物名字（鎖定畫面隱私）：「該再做一次紅旗快篩了。」
- 到了複查時間，首頁與寵物頁會釘一張卡片，直到飼主回答或關閉：「變好了」結束追蹤；「差不多」記錄後再做一次快篩；「變差了」記錄後做一次快篩，結果至少 urgent；關閉也記錄為 `dismissed`。
- 還沒到時間的複查，在寵物頁顯示「下次檢查：時間」。
- 刪除全部資料時取消所有已排程的通知。

### 紀錄（F0.4 AC4、S7）

- 每次快篩寫一筆 `TriageSession`：工作流程版本（`w1.red_flags@0.1.0`）、引擎版本、入口、步驟（作答與理由代碼）、等級、規則 ID 與版本、複查時間與是否暫定。從提醒卡片進入時，把 session ID 寫回該警報。
- `WorkflowRun` 先不實作：Phase 0 只有單步的快篩，步驟已記在 `TriageSession.steps`。Phase 1 的影像引導問診（W1、W2）有多步與模型呼叫時再加。

### 找醫院

- 沿用 M0.5 的地圖搜尋（只送出物種名稱與「特殊寵物 動物醫院」）。M0.7 完成 F0.6 後改成 App 內的醫院清單與一鍵撥號、導航。

### 測試

- golden test：紅旗「立即就醫」警示與「目前沒有緊急警訊」結果頁（`app/test/features/goldens/`）。golden 在 Windows 產生、在 Linux CI 比對，兩邊都用 FlutterTest 字型，但反鋸齒可能有少量差異，所以比對容許 1% 的像素差（`test/flutter_test_config.dart`）。版面改變的差異遠大於此。
- 200% 字級的不破版測試涵蓋快篩頁、四種結果頁，以及釘有複查卡片的首頁與寵物頁。

## 與規格的差異

- DATA_MODEL 的 TriageSession 加上 `engine_version` 與 `follow_up_provisional` 兩個欄位。
- F0.4 AC2 的「一鍵撥號、導航」要等 M0.7 的醫院資料，這一版先用地圖搜尋。

## 後果

- 獸醫在 B3 決定 `follow_up.hours` 後，填入兩個紅旗規則檔、改為 `vet_approved`，release build 就會使用該間隔，暫定說明也會消失。
- 在那之前，release build 的快篩全部沒有時會顯示 `unable`（建議 24 小時內諮詢獸醫），不會給出沒有複查時間的「目前沒有緊急警訊」。
