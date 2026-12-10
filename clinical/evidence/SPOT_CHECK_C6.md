# 證據表抽查清單（B6 補充：C6 新增的 2 份來源）

由 `scripts/make_spot_check.py` 產生：從 27 個有數值的事實中，以固定種子 20261210 抽出 3 個（10%）。

本清單只涵蓋 `vetcompass_rabbit_conformation` 與 `ucdavis_gp_skin`，原本的 `SPOT_CHECK.md` 不變。「PDF 頁碼」比對的是 RVC 圖卡 PDF；數字請以 Wiley 全文的表格為準。

核對方式：打開原文，到「位置」欄或「PDF 頁碼」欄找到數字，確認數值、單位與描述都正確。
正確就在對應的 `clinical/evidence/<source_id>.yaml`，把該事實的 `checked_by` 填上你的代號；
不正確就在 PR 或 issue 說明，由 agent 修正後重新抽查。

| # | 來源 | 事實 ID | 數值 | 描述 | 位置 | PDF 頁碼 | 已核對 |
| --- | --- | --- | --- | --- | --- | --- | --- |
| 1 | [vetcompass_rabbit_conformation](https://bvajournals.onlinelibrary.wiley.com/doi/full/10.1002/vetr.4396) | `rabbit.conformation.lop_vs_erect.tear_duct_abnormality_or` | 1.97 odds_ratio | Odds ratio for tear duct abnormality, lop-eared vs erect-eared (p=0.008) | Table 3 | 未自動找到 |  |
| 2 | [vetcompass_rabbit_conformation](https://bvajournals.onlinelibrary.wiley.com/doi/full/10.1002/vetr.4396) | `rabbit.mortality2019.median_age_at_death_years` | 5.0 years | Median age at death, all rabbits (IQR 2.34-7.74; range 0.00-14.86) | Results, Mortality | 1 |  |
| 3 | [vetcompass_rabbit_conformation](https://bvajournals.onlinelibrary.wiley.com/doi/full/10.1002/vetr.4396) | `rabbit.prev2019.tear_duct_abnormality` | 3.48 percent | Prevalence of tear duct abnormality; higher in males (4.35%) than females (2.28%), p=0.001 | Table 2 | 1 |  |
