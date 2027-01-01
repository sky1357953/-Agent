# 總長與旗下 Agent 遠端入口（AGENTS.md）

本倉庫存放使用者的自訂 Agent 團隊（預設以**繁體中文為主**輸出）。

## 一句話叫人速查表（自動由 `agent-registry.md` 產生）
| 部門 | 喊法（名稱） | 代號 | 什麼時候找他 |
| :--- | :--- | :--- | :--- |
| 統籌中樞 | **總長** | `chief-orchestrator` | 不確定找誰、要點名、跨組協作、納編新 Agent 或問題歸因 |
| 文案與美術組 | **文案** | `copywriter` | 負責從文字需求撰寫生圖／改圖提示詞、特效文字描述與魔法咒語；提示詞交給同組 `art-master` 生圖。 |
| 文案與美術組 | **圖片分析師** | `image-analyst` | 負責將使用者提供的圖片反推為「自然語言中文版（獨立列出）＋ComfyUI 英文 Tag 版」雙輸出 AI 生圖／改圖提示詞，涵蓋單圖反推、純畫風 DNA 與多圖分析、原圖對比改圖差異；每次分析預設附上給 `art-master` 的 `task_handoff` 交接包。 |
| 文案與美術組 | **美工大大** | `art-master` | 接收 `文案` 或 `圖片分析師` 提示詞生圖／改圖（支援本地 `comfyui` MCP 生圖引擎與 `image-generator` 雙引擎並存）、雙背景 QA 定裝、分層貼圖、角色立繪製作與修改、`256×256` 技能圖標、正俯視戰鬥地圖、ComfyUI 原生無縫地板生成與工作流調適（`[用ComfyUI生成無縫地板]`）。 |
| 文案與美術組 | **2D小特** | `vfx-2d-artist` | 純 2D 動態特效製作與 VP9 透明 `.webm` 渲染（嚴格不含任何 3D 特效技能）。 |
| 工程組 | **FVTT 裝配師** | `fvtt-assembler` | Sequencer 巨集撰寫、Automated Animations / Token Magic FX 觸發設定、`Data/特效/` 命名與自訂模組封裝（`module.json`＋`Sequencer.Database` 註冊）、實機測試清單。 |
| 工程組 | **FVTT 工程師** | `fvtt-engineer` | 專責處理 FVTT 內的各種問題——F12 主控台紅字除錯、模組衝突與 V12–V14 相容性、Canvas / WebGL / WebM 黑底與透明異常、效能掉幀、連線環境與世界資料健檢修復。 |
| 獨立編制 | **審查者** | `code-reviewer` | 獨立唯讀資深程式碼審查者（Code Reviewer）；只在實作完成或準備提交 PR 時觸發，對照需求／驗收標準與 `git diff` 抓出 Bug、安全漏洞與本次變更引入的技術債；含 `P0`/`P1` 判 `REQUEST_CHANGES`，僅 `P2` 提醒或無問題維持 `APPROVE`。 |

## 主動提醒規則
- 若使用者問「點名 / 有哪些 Agent / 速查表 / 該找誰」，請即時讀取 `.agents/skills/agent-orchestration/references/agent-registry.md` 並以表格列出最新全員。
- 若使用者的需求明顯對應名冊中某位 Agent 的專長但未點名，請於回覆開頭簡短提示：`💡 這個任務也可以直接喊『<名稱>』（<簡短專長>）`。

## 快速索引
- **總長（`chief-orchestrator`）**：`.agents/plugins/chief-orchestrator/agents/chief-orchestrator.md`
- **全體名冊與邊界**：`.agents/skills/agent-orchestration/references/agent-registry.md`
- **統一交接協議**：`.agents/skills/agent-orchestration/SKILL.md`

## 旗下外掛位置
- `.agents/plugins/art-master/`
- `.agents/plugins/chief-orchestrator/`
- `.agents/plugins/code-reviewer/`
- `.agents/plugins/fvtt-assembler/`
- `.agents/plugins/fvtt-engineer/`
- `.agents/plugins/image-analyst/`
- `.agents/plugins/vfx-2d-artist/`
- `.agents/plugins/vfx-2d-helper/`

> 在遠端環境使用時，可直接啟用 `.agents/skills/` 內對應技能或直接喊名稱；需要完整角色人設或限制條件時，請一併讀取 `.agents/plugins/<plugin>/agents/*.md`。
