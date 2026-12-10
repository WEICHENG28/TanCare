# 證據表抽查清單（B6）

由 `scripts/make_spot_check.py` 產生：從 156 個有數值的事實中，以固定種子 20261210 抽出 16 個（10%）。

核對方式：打開原文，到「位置」欄或「PDF 頁碼」欄找到數字，確認數值、單位與描述都正確。
正確就在對應的 `clinical/evidence/<source_id>.yaml`，把該事實的 `checked_by` 填上你的代號；
不正確就在 PR 或 issue 說明，由 agent 修正後重新抽查。

| # | 來源 | 事實 ID | 數值 | 描述 | 位置 | PDF 頁碼 | 已核對 |
| --- | --- | --- | --- | --- | --- | --- | --- |
| 1 | [alonsosousa2025_llm_vet_exam](https://pmc.ncbi.nlm.nih.gov/articles/PMC12418517/) | `llm.vet_exam.lowest_correct_rate` | 64.8 percent | Lowest correct response rate (Kimi 1.5) | Abstract | 1, 3 | ✓ WEICHENG28 |
| 2 | [clauss2025_rabbit_xray](https://neurips.cc/media/neurips-2025/Slides/133025.pdf) | `rabbit.xray.expert_consistency` | 79.6 percent | Board-certified radiologist consistency on 213 blinded cases (radiograph only, no history); expert-model agreement 42% | Slide, EXPERT VALIDATION panel (PDF page 1) | 1 | ✓ WEICHENG28 |
| 3 | [clauss2025_rabbit_xray](https://neurips.cc/media/neurips-2025/Slides/133025.pdf) | `rabbit.xray.laterolateral_vitb16_external_f1` | 87.26 percent | External-validation F1, ViT-B/16, laterolateral projection (test F1 91.62%) | Slide, 5-FOLD CV RESULTS table (PDF page 1) | 1 | ✓ WEICHENG28 |
| 4 | [feather_damage_japan2021](https://www.ncbi.nlm.nih.gov/pmc/articles/PMC8279392/) | `parrot.feather_damage.cockatoo_prevalence` | 30.6 percent | Prevalence in cockatoos (highest group; lovebirds 24.5%, African greys 23.7%) | Abstract | 1, 5, 6, 7 |  |
| 5 | [feather_damage_japan2021](https://www.ncbi.nlm.nih.gov/pmc/articles/PMC8279392/) | `parrot.feather_damage.separation_anxiety_or` | 1.81 odds_ratio | Adjusted odds ratio for signs of separation anxiety | Abstract | 1, 9, 10, 11 |  |
| 6 | [feighelstein2023_rabbit_pain](https://pmc.ncbi.nlm.nih.gov/articles/PMC10482887) | `rabbit.pain_ai.subjects` | 28 count | Rabbits in the video dataset | Abstract | 1, 2, 4, 8 |  |
| 7 | [oneill2020_rabbit](https://pmc.ncbi.nlm.nih.gov/articles/PMC7279133) | `rabbit.mortality.cause.anorexia_median_age_years` | 6.4 years | Median age at death among rabbits that died of anorexia | Table 2 | 3, 4 |  |
| 8 | [oneill2020_rabbit](https://pmc.ncbi.nlm.nih.gov/articles/PMC7279133) | `rabbit.mortality.median_age_at_death_female_years` | 3.7 years | Median age at death, females (IQR 2.0-5.9); difference vs males P<0.001 | Results, mortality paragraph | 1, 3, 4, 5 |  |
| 9 | [oneill2020_rabbit](https://pmc.ncbi.nlm.nih.gov/articles/PMC7279133) | `rabbit.prev.group.gastrointestinal` | 9.5 percent | Gastrointestinal/abdominal disorders (grouped) prevalence | Table 4 | 1, 3, 4, 5 |  |
| 10 | [oneill2022_hamster](https://pmc.ncbi.nlm.nih.gov/articles/PMC9796486/) | `hamster.demog.syrian_median_adult_bodyweight_g` | 133 g | Median adult bodyweight, Syrian hamster (IQR 100-160) | Table 1 | 3, 4, 5 |  |
| 11 | [oneill2022_hamster](https://pmc.ncbi.nlm.nih.gov/articles/PMC9796486/) | `hamster.mortality.cause.dyspnoea_pct` | 3.99 percent | Dyspnoea as cause of death, % of deaths with cause recorded (n=43) | Table 4 | 1, 5, 6, 7 |  |
| 12 | [oneill2022_hamster](https://pmc.ncbi.nlm.nih.gov/articles/PMC9796486/) | `hamster.prev.wet_tail` | 7.33 percent | Wet tail prevalence, all hamsters | Table 2 | 1, 4, 6 |  |
| 13 | [oneill2024_guinea_pig](https://www.ncbi.nlm.nih.gov/pmc/articles/PMC10971687/) | `guinea_pig.prev.group.dental` | 4.97 percent | Dental disorder (grouped) prevalence; male:female OR 1.97 (1.41-2.76) | Table 3 | 7, 12 |  |
| 14 | [oneill2024_guinea_pig](https://www.ncbi.nlm.nih.gov/pmc/articles/PMC10971687/) | `guinea_pig.prev.ovarian_disorder_female` | 3.75 percent | Ovarian disorder prevalence among females only; median age 4.62 years | Table 2 | 6, 13 |  |
| 15 | [pvb2023_rodent_tumors](https://www.scielo.br/j/pvb/a/ZjCM7Tzc9Fv8GTdF9YjG8Zt/?lang=en) | `rodent.neoplasia.hamster_share` | 60 percent | Hamsters as share of affected rodents (15/25) | Abstract, PDF page 1 | 1, 2, 10 |  |
| 16 | [vetcompass2025_rabbit_dental](https://pmc.ncbi.nlm.nih.gov/articles/PMC12412282) | `rabbit.dental.sign.ocular_discharge_pct` | 10.6 percent | Ocular discharge recorded within 7 days of diagnosis, % of all dental cases | Results, clinical signs paragraph; Discussion | 4, 7 |  |
