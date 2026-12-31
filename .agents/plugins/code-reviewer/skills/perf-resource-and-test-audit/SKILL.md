---
name: perf-resource-and-test-audit
description: >-
  Focused audit checklist for the last two review passes of 『審查者』
  (code-reviewer): performance and resource cleanup, test coverage quality, and
  strictly change-scoped technical debt. Only flags P2 debt introduced or
  worsened by the current diff, never unrelated legacy code.
---

# 效能、資源釋放、技術債與測試覆蓋審查（Perf, Resource & Test Audit）

依審查順序執行 **第 3 關（效能與資源釋放）→ 第 4 關（測試覆蓋率與本次變更技術債）**。嚴守「只審本次變更、不翻舊帳」原則。

---

## 一、第 3 關：效能與資源釋放
- **資源洩漏（`P1` 居多）**：檔案句柄、資料庫連線、HTTP stream、事件監聽器、WebSocket、計時器（`setInterval` / `setTimeout`）、背景 Worker 或臨時檔案未在 `finally` / `dispose` / unmount 中釋放。
- **查詢與記憶體風險（`P1` 或 `P2`）**：迴圈內 N+1 DB／API 查詢、無 `LIMIT` / 分頁的一次全表讀取、無界快取／陣列持續成長、大型檔案整份讀入記憶體。
- **熱路徑與阻塞**：高頻迴圈中重複編譯正則／建立重型物件、同步阻塞主執行緒或事件迴圈（如 sync I/O 於請求處理中）、未對可並行獨立 I/O 合理批次化（或反過來無節流爆量並發）。

---

## 二、第 4 關：測試覆蓋率與測試品質
- **新增／修復必檢**：
  - 本次修掉的 Bug 是否有對應的回歸測試（證明修正前會失敗、修正後通過）？
  - 新增分支邏輯的邊界輸入與失敗路徑（例外、空輸入、無權限、超時）是否被覆蓋，還是只測了 Happy Path？
- **抓出假測試**：斷言過於寬鬆（只測不拋錯、只測 `toBeTruthy()`）、把被測函式自身也 mock 掉、測試依賴真實系統時間或外部網路導致不穩定。
- **嚴重度建議**：核心金流／權限／資料寫入缺測試且易回歸可視風險標 **`P1`**；一般低風險分支缺邊界測試標 **`P2`**（維持 `APPROVE` 並提醒補測）。

---

## 三、本次變更引入的技術債（嚴格限縮範圍）
只標記**由本次 diff 新增或明顯惡化**且會直接傷害未來維護的項目（原則上為 **`P2`**，除非已導致實際故障風險）：
- 複製貼上剛寫好的核心商業規則，造成未來修改必漏同步（雙份真理來源）。
- 將需要隨環境切換的端點、密鑰路徑或業務閾值寫死為魔法常數且無集中定義。
- 為了繞過根因加入脆弱的 `sleep` / 吞錯 fallback / 暫時 workaround，卻沒有註明移除條件或追蹤項。
- **嚴禁**拿這份清單去批評本次變更未碰觸的既有舊程式碼。
