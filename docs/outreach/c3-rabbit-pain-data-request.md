# C3：向兔子疼痛影片研究團隊申請資料（信件草稿）

- 對象：Feighelstein 等人，〈Deep learning for video-based automated pain recognition in rabbits〉，Sci Rep 2023（`research_manifest.yaml`：`feighelstein2023_rabbit_pain`）。
- 論文寫明資料「可向通訊作者申請」。**收件人請照論文首頁的通訊作者資訊填寫**（PMC 頁面：https://pmc.ncbi.nlm.nih.gov/articles/PMC10482887 ，看「Correspondence」那一行）。我沒有寫進 Email，避免寫錯人。
- 用你本人的名義寄出。寄出前請確認括號裡的內容。
- 對方回覆的授權條件，請轉給我記進 `research_manifest.yaml`，再決定能怎麼用。

## 寄出前要知道的事

- 我們只申請用來**研究與驗證方法**。如果對方只同意研究用途，模型就不會放進 App。
- 信裡誠實說明 TanCare 是開源、免費下載的 App，將來可能上架。這會影響對方是否同意，但隱瞞用途會違反他們的條件。
- 目前疼痛模組排在 Phase 2，不急。可以等關卡 A、B 有進展再寄。

## 英文信件

**Subject:** Request for access to the rabbit pain video dataset (Sci Rep 2023)

Dear Dr. [通訊作者姓氏],

I am [你的名字], the developer of TanCare, an open-source (Apache-2.0) mobile app that helps owners of rabbits, guinea pigs and hamsters keep health records and decide how urgently to see a vet: https://github.com/WEICHENG28/TanCare

I read your paper "Deep learning for video-based automated pain recognition in rabbits" (Scientific Reports, 2023) with great interest. The paper notes that the data are available from the corresponding authors on reasonable request, so I would like to ask whether we could use the video dataset.

What we would do with it:

- Reproduce your method and test whether it still works on short, hand-held phone videos, which is how owners would record their rabbits at home.
- Report the results openly, citing your paper, and share them with you before publishing.

What we would not do without your written permission:

- Redistribute any video or frame.
- Ship a model trained on your data inside the app. If you are open to that, we would be glad to discuss terms; if not, we will use the data for research and validation only.

The data would be stored encrypted on a single computer and would never be uploaded to a public repository. Any pain assessment in TanCare will only ever point owners towards a veterinarian, never away from one.

Please let me know whether this is possible and what conditions apply. Thank you for your time and for making this work available.

Best regards,
[你的名字]
[你的聯絡方式]
TanCare project, https://github.com/WEICHENG28/TanCare

## 中文說明（給你看的，不用寄）

信件內容：
- 我們是誰：開源特寵健康 App。
- 想怎麼用：重現他們的方法，測試在手機影片上是否有效。
- 不會怎麼用：不轉散布影片，沒有書面同意前不把模型放進 App。
- 怎麼保管：加密存放、不上傳公開空間。
