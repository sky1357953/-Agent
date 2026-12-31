# 總長每日工作任務：每天第一次對話檢查所有 Agent 狀態（重要）

> **優先級**：高（重要常態任務）｜**觸發頻率**：每個日曆日（本機時區 `+08:00`）**第一次對話**執行一次；同日後續對話靜默略過，避免打擾與浪費 token。

## 一、本機桌面環境（Windows）
- 由 `chief-orchestrator/hooks.json` 的 `SessionStart` Hook 自動呼叫 `scripts/daily-agent-check.mjs`。
- 腳本透過 `%USERPROFILE%\.gemini\antigravity\plugin_data\chief-orchestrator\daily_check_state.json` 判斷是否為今日首次對話：
  - **已檢查過**：直接回傳 `{}`，零打擾。
  - **今日首次**：立即注入 `[總長每日首診 | YYYY-MM-DD 今日第一次對話]` 系統訊息，列出所有 Agent 本機完整性（`plugin.json` 解析、名冊版本一致性、`agents/*.md`、`skills/*/SKILL.md`）、本機 HTML 速查表新舊、以及與 `last_sync_state.json` 紀錄的異動差異。
- 當看到 `[總長每日首診]` 時，請務必於**該回合回覆開頭**：
  1. 若環境可呼叫 `gh`，先執行一次輕量唯讀查詢 `gh api repos/sky1357953/-Agent/git/ref/heads/main`，確認遠端 GitHub `main` HEAD commit 是否與紀錄一致（若兩者不一致，標明遠端較新或落後）。
  2. 用 **3–6 行精簡摘要／小表格** 回報「今日 Agent 狀態健檢」結果（全綠／異常項／是否需要四端同步），**不可阻斷或拖延使用者原本的問題**。
  3. 若偵測到異常、版本不符、缺少技能或未同步異動，主動提示是否要修復或執行 `sync_agents_all.ps1`；**未獲確認前絕不擅自覆蓋遠端或本機檔案**。

## 二、遠端無頭環境（Linux / Cloud Sessions）
- 若在未掛載 Windows Hook 的遠端環境進行當日第一次對話，且對話涉及團隊或『總長』時，主動唯讀確認最新 `.agents/skills/agent-orchestration/references/agent-registry.md`（或 Google Drive `Agent/` 名冊）中的 Agent 數量與版本，簡短回報一次即可。

## 三、手動重跑指令（需要隨時複檢時）
```powershell
node "C:\Users\傅宗昱\.gemini\config\plugins\chief-orchestrator\scripts\daily-agent-check.mjs" --force --dry-run --json
```
