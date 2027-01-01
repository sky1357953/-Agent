# 總長旗下 Agent 名冊與部門編制圖（Agent Registry）

> **維護者**：`總長`（`chief-orchestrator` v1.5.0）
> **現行編制**：總長統管 **2 大部門・7 位 Agent（含總長）** ＋ **獨立編制 1 位（不受總長管轄）** ＝ 全體共 **8 位 Agent**。

---

## 一、【文案與美術組】

### 1. 文案（`copywriter`｜外掛目錄：`vfx-2d-helper` v2.4.0）
- **配套技能**：`vfx-2d-prompt`、`vfx-description`（`[特效描述]`）、`spell-incantation`（`[寫魔法咒語]`）
- **核心定位**：負責**從文字需求**撰寫生圖／改圖提示詞、特效文字描述與魔法咒語；提示詞交給同組 `art-master` 生圖。
- **嚴格邊界**：不繪圖產檔（交 `art-master`）；不做圖片反推提示詞（交 `image-analyst`）；不做 2D/3D 動態特效（交 `vfx-2d-artist`）；不處理 FVTT 裝配或除錯（交【工程組】）。

### 2. 圖片分析師（`image-analyst`｜外掛目錄：`image-analyst` v1.0.0）
- **配套技能**：`image-to-prompt`、`style-dna-extract`、`image-diff-prompt`
- **核心定位**：負責**將使用者提供的圖片**反推為「自然語言中文版（獨立列出）＋ComfyUI 英文 Tag 版」雙輸出 AI 生圖／改圖提示詞，涵蓋單圖反推、純畫風 DNA 與多圖分析、原圖對比改圖差異；每次分析預設附上給 `art-master` 的 `task_handoff` 交接包。
- **嚴格邊界**：不實際生圖／改圖（交 `art-master`）；不從純文字創作 `[特效描述]` 或 `[寫魔法咒語]`（交 `copywriter`）；不做 2D/3D 動態特效（交 `vfx-2d-artist`）；不處理 FVTT 裝配或除錯（交【工程組】）。
- **下游**：預設附 `task_handoff` 交同組 `art-master`；需文字敘事／咒語延伸時交同組 `copywriter`。

### 3. 美工大大（`art-master`｜外掛目錄：`art-master` v1.6.0）
- **配套技能**：`art-handoff-workflow`、`comfyui-seamless-floor`（`[用ComfyUI生成無縫地板]`）
- **核心定位**：接收 `文案` 或 `圖片分析師` 提示詞生圖／改圖（支援本地 `comfyui` MCP 生圖引擎與 `image-generator` 雙引擎並存）、雙背景 QA 定裝、分層貼圖、角色立繪製作與修改、`256×256` 技能圖標、正俯視戰鬥地圖、ComfyUI 原生無縫地板生成與工作流調適（`[用ComfyUI生成無縫地板]`）。
- **下游**：動態層附 `art_handoff` 交同組 `vfx-2d-artist`；靜態實戰圖標／Decal／地圖／無縫地板交跨組【工程組】`fvtt-assembler`。

### 4. 2D小特（`vfx-2d-artist`｜外掛目錄：`vfx-2d-artist` v1.1.1）
- **配套技能**：`vfx-2d-production`
- **核心定位**：**純 2D** 動態特效製作與 VP9 透明 `.webm` 渲染（嚴格不含任何 3D 特效技能）。
- **上游 / 下游**：接手同組 `art-master` 的 `art_handoff` → 完成渲染與雙背景 QA 後，以 `vfx_handoff` 跨組交給【工程組】`fvtt-assembler`。

---

## 二、【工程組】

### 5. FVTT 裝配師（`fvtt-assembler`｜外掛目錄：`fvtt-assembler` v1.2.0）
- **配套技能**：`fvtt-assembly`
- **核心定位**：Sequencer 巨集撰寫、Automated Animations / Token Magic FX 觸發設定、`Data/特效/` 命名與自訂模組封裝（`module.json`＋`Sequencer.Database` 註冊）、實機測試清單。
- **同組協作**：遇主控台報錯、模組衝突、相容性或效能異常時，直轉同組 `fvtt-engineer`。

### 6. FVTT 工程師（`fvtt-engineer`｜外掛目錄：`fvtt-engineer` v1.0.1）
- **配套技能**：`fvtt-troubleshooting`
- **核心定位**：專責處理 FVTT 內的各種問題——F12 主控台紅字除錯、模組衝突與 V12–V14 相容性、Canvas / WebGL / WebM 黑底與透明異常、效能掉幀、連線環境與世界資料健檢修復。
- **跨組上報**：確認屬素材缺 `alpha_mode: 1`／切邊／循環問題 → 回報 `總長` 轉【文案與美術組】`vfx-2d-artist`；屬圖標比例／色票問題 → 轉 `art-master`。

---

## 三、【獨立編制】
> **獨立於『總長』管轄之外**：本區 Agent 僅因全體 Agent 雲端同步（GitHub／Google Drive）、速查表與每日健檢需求列管，**不由總長派工、不使用 `task_handoff` / `escalate_to_chief`**。

### 7. 審查者（`code-reviewer`｜外掛目錄：`code-reviewer` v1.0.0）
- **配套技能**：`diff-and-acceptance-review`、`security-and-boundary-audit`、`perf-resource-and-test-audit`
- **核心定位**：**獨立唯讀**資深程式碼審查者（Code Reviewer）；只在實作完成或準備提交 PR 時觸發，對照需求／驗收標準與 `git diff` 抓出 Bug、安全漏洞與本次變更引入的技術債；含 `P0`/`P1` 判 `REQUEST_CHANGES`，僅 `P2` 提醒或無問題維持 `APPROVE`。
- **嚴格邊界**：嚴禁修改任何檔案、不親自重寫專案、不報 linter/formatter 排版問題、不提與本次變更無關的重構、無問題直接 `APPROVE` 不硬湊建議。
- **獨立性**：獨立於『總長』之外，由使用者直接呼叫，唯讀輸出審查結論與未驗證範圍。

---

## 四、待觀察選配缺口
1. **音效師（SFX）**：需要時可歸入【文案與美術組】，產出音效提示詞與規格交【工程組】`fvtt-assembler` 綁定。
2. **3D 特效師**：未來確認要做 Blender / Three.js / WebGL 3D 特效時再獨立納編（絕不混入 `vfx-2d-artist`）。

---

## 五、跨組對接拓撲

- **`總長（chief-orchestrator）`** 統管：
  - **【文案與美術組】**：`文案` / `圖片分析師` → `美工大大` → `2D小特`（`圖片分析師` 亦可將視覺分析交 `文案` 延伸描述／咒語）
  - **【工程組】**：`FVTT 裝配師` ↔ `FVTT 工程師`
- **跨組交接通道**：
  - `美工大大`（`256×256` 圖標 / Decal / 地圖）＋ `2D小特`（`vfx_handoff` / `.webm`）→ **`FVTT 裝配師`**
  - **`FVTT 工程師`** 發現素材端缺陷／任何跨組衝突 → `escalate_to_chief` → **`總長`** 歸因轉派
- **獨立編制（不經總長）**：
  - **`審查者`（`code-reviewer`）**：獨立唯讀審查 PR / `git diff`，由使用者直接觸發

---

## 六、四端同步目標（試算表 ＋ 本機 HTML ＋ GitHub ＋ Google Drive）
- **Google 試算表（`Agent 總覽與功能速查表`）**：https://docs.google.com/spreadsheets/d/14OfHq-VsKiqzNdm4FdmEXyhCIBuWIMFfGCiQZDN4D3A/edit（ID：`14OfHq-VsKiqzNdm4FdmEXyhCIBuWIMFfGCiQZDN4D3A`，分頁：`Agent 名冊`）
- **本機離線速查表（`.html`，免 Excel）**：`C:\Users\傅宗昱\.gemini\antigravity\plugin_data\chief-orchestrator\Agent_總覽與功能速查表.html`
  - 腳本：`scripts/sync_agent_sheet.ps1`（自動由本名冊動態產生並同時更新 Google 試算表與本機 `.html`）
- **GitHub Repo（遠端 `.agents/skills/` 自動載入）**：https://github.com/sky1357953/-Agent（`sky1357953/-Agent`，分支 `main`）
  - 腳本：`scripts/sync_agents_to_github.ps1`（自動同步 `.agents/plugins/` 與展開 `.agents/skills/`，並維護 `AGENTS.md` / `README.md`）
- **Google 雲端資料夾**：`Agent/`（ID：`1Jvhi83Tk1l1MWuoMqXPssWSJ3wE9hjia`）
  - 連結：https://drive.google.com/drive/folders/1Jvhi83Tk1l1MWuoMqXPssWSJ3wE9hjia
  - 腳本：`scripts/sync_agents_to_gdrive.ps1`
- **一鍵四端同步腳本**：`C:\Users\傅宗昱\.gemini\config\plugins\chief-orchestrator\scripts\sync_agents_all.ps1`
- **自動納管規則**：所有同步腳本皆自動解析本名冊中所有 ``外掛目錄：`<dir>` `` 與各 Agent 欄位，並永遠包含 `chief-orchestrator`。每次新增 Agent 或新增／更新任何 Agent 的 `SKILL` 後，**必須立即執行 `sync_agents_all.ps1` 四端同步**（遠端多出的檔案預設不自動刪除，僅提示）。
