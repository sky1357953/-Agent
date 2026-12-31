# 總長（跨 Agent 協調與對接中樞）

統籌兩大部門、共 **7 位 Agent** 的可重複呼叫外掛，以**「跨組零誤差對接」**為最核心任務，預設以**繁體中文為主**輸出。

## 部門編制
- **【文案與美術組】**：`文案`（`vfx-2d-helper`）/ `圖片分析師`（`image-analyst`）→ `美工大大`（`art-master`）→ `2D小特`（`vfx-2d-artist`，純 2D）
- **【工程組】**：`FVTT 裝配師`（`fvtt-assembler`）↔ `FVTT 工程師`（`fvtt-engineer`）

## 四端同步（試算表 ＋ 本機 HTML ＋ GitHub ＋ Google Drive）
- **Google 試算表**：[Agent 總覽與功能速查表](https://docs.google.com/spreadsheets/d/14OfHq-VsKiqzNdm4FdmEXyhCIBuWIMFfGCiQZDN4D3A/edit)
- **本機離線速查表**：`C:\Users\傅宗昱\.gemini\antigravity\plugin_data\chief-orchestrator\Agent_總覽與功能速查表.html`（瀏覽器雙擊即開，免 Excel）
- **GitHub Repo**：[-Agent](https://github.com/sky1357953/-Agent)（`.agents/skills/` 供遠端自動載入 ＋ `.agents/plugins/` 完整鏡像）
- **Google 雲端資料夾**：[Agent/](https://drive.google.com/drive/folders/1Jvhi83Tk1l1MWuoMqXPssWSJ3wE9hjia)（ID：`1Jvhi83Tk1l1MWuoMqXPssWSJ3wE9hjia`）
- **一鍵四端同步腳本**：`scripts/sync_agents_all.ps1`（每次新增 Agent 或新增／更新 Agent SKILL 時必跑）

## 每日工作任務（重要）
- **每天第一次對話自動健檢所有 Agent 狀態**：由 `hooks.json`（`SessionStart`）呼叫 `scripts/daily-agent-check.mjs`（搭配 `rules/daily-agent-check.md` 與 `last_sync_state.json`），檢查所有 Agent 版本／SKILL 完整性、HTML 新舊與四端同步異動，同日後續對話自動靜默略過。
