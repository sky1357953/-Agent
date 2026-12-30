# -Agent

私人用 Agent 雲端同步倉庫（由本機『總長』`chief-orchestrator` 自動同步維護）。

## 目錄結構
- `.agents/skills/`：展開自全部 Agent 的技能（共 **8** 項），供 Antigravity 遠端環境自動載入。
- `.agents/plugins/`：完整 Agent 外掛鏡像（共 **6** 個外掛，含 `agents/*.md`、`plugin.json`、`assets/logo.svg`、`scripts/`）。
- `AGENTS.md`：遠端工作階段入口規則，總覽『總長』與各部門 Agent 分工。

## 已納管外掛
- `art-master`
- `chief-orchestrator`
- `fvtt-assembler`
- `fvtt-engineer`
- `vfx-2d-artist`
- `vfx-2d-helper`

## 已展開技能（`.agents/skills/`）
- `agent-orchestration (chief-orchestrator)`
- `art-handoff-workflow (art-master)`
- `fvtt-assembly (fvtt-assembler)`
- `fvtt-troubleshooting (fvtt-engineer)`
- `spell-incantation (vfx-2d-helper)`
- `vfx-2d-production (vfx-2d-artist)`
- `vfx-2d-prompt (vfx-2d-helper)`
- `vfx-description (vfx-2d-helper)`

## 同步方式
本機新增 Agent 或增修 SKILL 後執行：
```powershell
pwsh -ExecutionPolicy Bypass -File "C:\Users\傅宗昱\.gemini\config\plugins\chief-orchestrator\scripts\sync_agents_all.ps1"
```
（同時同步至 GitHub `sky1357953/-Agent` 與 Google Drive `Agent/` 資料夾）
