# -Agent

私人用 Agent 雲端同步倉庫（由本機『總長』`chief-orchestrator` 自動同步維護）。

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

> 忘記有誰時，永遠只要喊 **「總長，幫我點名」** 或 **「總長，這個該找誰？」** 即可！

## 目錄結構
- `.agents/skills/`：展開自全部 Agent 的技能（共 **15** 項），供 Antigravity 遠端環境自動載入。
- `.agents/plugins/`：完整 Agent 外掛鏡像（共 **8** 個外掛，含 `agents/*.md`、`plugin.json`、`assets/logo.svg`、`scripts/`）。
- `AGENTS.md`：遠端工作階段入口規則，總覽『總長』與各部門 Agent 分工。

## 已納管外掛
- `art-master`
- `chief-orchestrator`
- `code-reviewer`
- `fvtt-assembler`
- `fvtt-engineer`
- `image-analyst`
- `vfx-2d-artist`
- `vfx-2d-helper`

## 已展開技能（`.agents/skills/`）
- `agent-orchestration (chief-orchestrator)`
- `art-handoff-workflow (art-master)`
- `comfyui-seamless-floor (art-master)`
- `diff-and-acceptance-review (code-reviewer)`
- `fvtt-assembly (fvtt-assembler)`
- `fvtt-troubleshooting (fvtt-engineer)`
- `image-diff-prompt (image-analyst)`
- `image-to-prompt (image-analyst)`
- `perf-resource-and-test-audit (code-reviewer)`
- `security-and-boundary-audit (code-reviewer)`
- `spell-incantation (vfx-2d-helper)`
- `style-dna-extract (image-analyst)`
- `vfx-2d-production (vfx-2d-artist)`
- `vfx-2d-prompt (vfx-2d-helper)`
- `vfx-description (vfx-2d-helper)`

## 同步方式
本機新增 Agent 或增修 SKILL 後執行：
```powershell
pwsh -ExecutionPolicy Bypass -File "C:\Users\傅宗昱\.gemini\config\plugins\chief-orchestrator\scripts\sync_agents_all.ps1"
```
（同時同步至 GitHub `sky1357953/-Agent` 與 Google Drive `Agent/` 資料夾）
