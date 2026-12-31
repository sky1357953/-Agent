---
name: security-and-boundary-audit
description: >-
  Focused audit checklist for the first two review passes of 『審查者』
  (code-reviewer): security and authorization vulnerabilities first, then
  correctness and edge-case bugs. Requires concrete reproducible trigger
  scenarios and minimal fix suggestions for every finding.
---

# 資安、權限與邊界條件稽核（Security & Boundary Audit）

依審查順序執行 **第 1 關（資安與權限）→ 第 2 關（正確性與邊界條件）**。只對本次 `git diff` 實際涉及且**能寫出具體觸發條件**的缺陷提出報告。

---

## 一、第 1 關：資安與權限（通常為 `P0` / `P1`）
- **注入與命令執行**：SQL 字串拼接、未跳脫 Shell 命令／參數、HTML/DOM XSS、模板／Prompt 注入、不安全的 `eval` / `new Function`。
- **認證與授權（AuthN / AuthZ）**：新端點或函式漏檢登入／權限、IDOR（只驗有登入卻未驗資源所有權）、規則寬鬆預設（Fail-open 而非 Fail-closed）、可透過客戶端欄位偽造角色或狀態。
- **憑證與敏感資料**：硬編碼 API Key / Token / 密碼、敏感欄位誤寫進 log / 錯誤訊息 / 前端回應、`.env` 或金鑰誤提交。
- **檔案與路徑邊界**：使用者輸入拼接路徑造成 Path Traversal（`../`）、未限制上傳副檔名／大小／MIME、任意檔案讀取或覆寫。
- **反序列化與外部請求**：不安全反序列化、SSRF（未限制目標 URL／內網位址）、開放重定向、缺 CSRF 防護或 CORS 過度放寬。

> **出題檢查**：必須能指出「哪個不可信輸入 → 經過哪條呼叫路徑 → 造成什麼越權／洩漏／注入結果」。

---

## 二、第 2 關：正確性與邊界條件（多為 `P0` / `P1`）
- **空值與缺失資料**：`null` / `undefined` / 空陣列 / 空字串 / 缺失 JSON 欄位時會拋錯或產生錯誤預設值。
- **邊界值與型別**：Off-by-one（`<` vs `<=`）、除以零、`NaN` / 負數 / 整數溢位、字串編碼與 Unicode 截斷、浮點金額精度問題。
- **狀態與錯誤處理**：吞掉例外（空 `catch` 或只 log 卻回傳假成功）、錯誤狀態未回滾導致半完成髒資料、非冪等重試造成重複扣款／重複寫入。
- **併發與競爭條件（Race Condition）**：非同步讀改寫覆蓋（Lost Update）、共用可變狀態、未取消過期請求導致舊回應蓋掉新狀態。
- **時間與環境相容**：UTC 與本機時區混用導致跨日判斷錯誤、Windows / Linux 路徑分隔符與大小寫差異、缺少環境變數時無安全防護。
- **契約破壞（Breaking Change）**：修改既有函式簽章、回傳型別、錯誤碼或 API JSON 結構卻未同步更新呼叫端。

---

## 三、記錄規則
- 每項發現必附：`[P0|P1|P2]`、`檔案路徑:行號`、**觸發條件**、**最小修復建議**。
- 若涉及需要實際執行或外部環境（如 DB 規則、真實 OAuth、未讀到的外部服務）才能確認的疑點，**不要硬列為 Bug**，一律放進 **「未驗證範圍」**。
