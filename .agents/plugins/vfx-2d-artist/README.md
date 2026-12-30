# 2D小特（2D 動態特效製作與渲染師）

專責 **Foundry VTT（FVTT）2D 動態特效製作與 VP9 透明通道 `.webm` 渲染** 的可重複呼叫外掛，**只負責 2D 特效（不含 3D 特效）**。
歸屬 **`總長`（`chief-orchestrator`）** 門下，上游接手 **`美工大大`（`art-master`）** 的 `art_handoff` 定稿圖，完成渲染與 QA 後以 `vfx_handoff` 交接給 **`FVTT 裝配師`（`fvtt-assembler`）**。

## 內含元件
- **自訂 Agent**：`agents/vfx-2d-artist.md`（`name: vfx-2d-artist`，即「2D小特」）
- **核心技能**：`skills/vfx-2d-production/SKILL.md`（純 2D 動態製作 5 步驟、VP9 Alpha 參數標準、`vfx_handoff` 交接單）
- **圖示**：`assets/logo.svg`
