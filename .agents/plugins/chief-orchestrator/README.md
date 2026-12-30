# 總長（跨 Agent 協調與對接中樞）

統籌兩大部門、共 **6 位 Agent** 的可重複呼叫外掛，以**「跨組零誤差對接」**為最核心任務，預設以**繁體中文為主**輸出。

## 部門編制
- **【文案與美術組】**：`文案`（`vfx-2d-helper`）→ `美工大大`（`art-master`）→ `2D小特`（`vfx-2d-artist`，純 2D）
- **【工程組】**：`FVTT 裝配師`（`fvtt-assembler`）↔ `FVTT 工程師`（`fvtt-engineer`）

## 雙雲端同步（GitHub ＋ Google Drive）
- **GitHub Repo**：[-Agent](https://github.com/sky1357953/-Agent)（`.agents/skills/` 供遠端自動載入 ＋ `.agents/plugins/` 完整鏡像）
- **Google 雲端資料夾**：[Agent/](https://drive.google.com/drive/folders/1Jvhi83Tk1l1MWuoMqXPssWSJ3wE9hjia)（ID：`1Jvhi83Tk1l1MWuoMqXPssWSJ3wE9hjia`）
- **一鍵雙同步腳本**：`scripts/sync_agents_all.ps1`（每次新增 Agent 或新增／更新 Agent SKILL 時必跑）
