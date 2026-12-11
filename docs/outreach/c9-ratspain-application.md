# C9：申請 RatsPain 資料集（信件草稿）

- 資料集：RatsPain，大鼠臉部表情照片 1,138 張，以大鼠疼痛表情量表（Rat Grimace Scale）標註。網址：https://github.com/xhzongyuan/RatsPain
- 用途限制（M0.10，使用者 2026-12-10 指定）：**只用來驗證疼痛表情模型的方法**。不用來訓練要放進 App 的模型。
- 2026-12-10 查證的申請條件（取自 README 的申請範本）：
  - 必須用**學校或研究機構的 Email** 寄出。
  - 只能用於研究。
  - 不得提供給第三方。
  - 不得販售，也不得用來營利。
- 如果你沒有機構 Email，就無法申請。這件事可以跳過，不影響其他進度。

## 寄出方式

- 收件人：README 列出的兩位聯絡人。照 README 上的 Email 填寫：https://github.com/xhzongyuan/RatsPain
- 主旨要和 README 規定的一字不差：`Application to download the RatsPain Dataset`
- 內文欄位照 README 範本：姓名、單位、系所、職稱、Email，並聲明已閱讀且同意條款。

## 英文信件

**Subject:** Application to download the RatsPain Dataset

Dear Dr. Zong and Mr. Liu,

I would like to apply for access to the RatsPain dataset.

- Name: [你的名字]
- Affiliation: [學校或機構名稱]
- Department: [系所]
- Position: [職稱，例如 student 或 researcher]
- Email: [機構 Email]

I have read and agree to the terms on the RatsPain dataset webpage. This dataset will only be used for research purposes. I will not make any part of this dataset available to a third party, and I will not sell any part of this dataset or make any profit from its use.

The intended use is to validate a facial-expression pain assessment method for small mammals in an open research project (https://github.com/WEICHENG28/TanCare). Models trained on RatsPain will not be distributed. Results will cite your work.

Best regards,
[你的名字]

## 收到資料後

- 解壓縮到 `D:\TanCare_app\data\ratspain\`，不放進 Git。
- 告訴我，我會：
  - 在 `research_manifest.yaml` 記錄取得日期與條件；
  - 寫一個只做驗證、不匯出模型的實驗腳本。
