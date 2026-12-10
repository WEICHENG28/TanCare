## 做了什麼

## 對應的驗收條件

<!-- 例如：PRD F0.1 AC1、ROADMAP M0.4 -->

## 測試證據

<!-- 測試指令與結果；UI 變更請附截圖或 golden test -->

## 檢查

- [ ] 沒有動到臨床內容（`clinical/`、`modules/registry.json`）；有動到時已加上 `clinical` 標籤，需要獸醫審核
- [ ] 沒有違反 SAFETY 規則 S1–S9
- [ ] 新字串都在 ARB 檔中，沒有寫死在程式裡
- [ ] 新增相依套件時，已說明原因且授權在白名單內（MIT、BSD、Apache-2.0）
