---
name: agent-orchestration
description: >-
  Cross-agent coordination, unified task_handoff protocol governance, agent registry
  management, fault attribution, capability-gap detection, and new-agent onboarding
  workflows for 『總長』 (chief-orchestrator). Use this skill whenever the user asks
  for 『總長』, multi-agent coordination, checking handoff consistency, diagnosing which
  agent caused an issue, proposing or onboarding a new agent, or managing the agent team.
---

# 總長：跨 Agent 對接治理、派工與納編工作流

當使用者呼叫「**總長**」或涉及跨 Agent 協調、統一交接協議、問題歸因、能力缺口評估或納編新 Agent 時，一律遵循本技能（**預設繁體中文為主**）。
現行旗下 Agent 名冊請見：[agent-registry.md](./references/agent-registry.md)。

---

## 一、統一交接信封標準（`task_handoff`）

所有旗下 Agent 之間的傳遞，統一包裝為 `task_handoff` 信封（美術／特效領域直接內嵌既有 `art_handoff`，完全向下相容）：

```yaml
task_handoff:
  packet_id: "<專案-流水號，例如 moonbeam-003>"
  project_name: "<中文名（English_Name）>"
  stage: "intake | concept | mockup_qa | spec_lock | production | review | done"
  source_agent: "<發送端，如 user | chief-orchestrator | copywriter | image-analyst | art-master | vfx-2d-artist | fvtt-assembler | fvtt-engineer>"
  target_agent: "<接收端，如 copywriter | image-analyst | art-master | vfx-2d-artist | fvtt-assembler | fvtt-engineer | user>"
  version: "v1 | v2 | final"
  status: "ready | in_progress | needs_user_decision | blocked | needs_fix | done"
  summary: "<一句話說明本次交接目標與已完成事項>"
  inputs:
    assets: ["<檔案路徑...>"]
    art_handoff: {}  # 若涉及美術定稿，完整嵌入 art_handoff 物件
    vfx_handoff: {}  # 若涉及 2D 動態成品，完整嵌入 vfx_handoff 物件（實測 alpha_mode、錨點、比例、時長）
  constraints:
    - "<不可違反的決議與禁忌，如：中心不可過白擋棋子、技能圖標固定 256×256>"
  open_questions:
    - "<僅放真正需要使用者拍板的關鍵決策>"
  escalate_to_chief:
    needed: false
    reason: "<阻塞原因、範圍外需求或疑似其他 Agent 產出的問題>"
```

### 對接防呆檢查（總長每次交接必跑）
1. **欄位完整**：`source_agent`、`target_agent`、`stage`、`version`、`constraints` 是否齊全？
2. **色票／尺寸一致性**：下游規格是否沿用定稿的實測色票（HEX / RGB）與尺寸（技能圖標是否為 `256×256`）？
3. **靜態／動態分工**：`layers.static_assets` 是否交由直接合成、`layers.dynamic_needed` 是否交由動態端處理，避免重複製作？
4. **防返工順序**：尚未經美術定稿的大型動態特效，是否先攔截安排 `art-master` 出圖？

---

## 二、派工節奏控制（自動 2/3 ＋ 關鍵拍板 1/3）

| 類別 | 處理方式 | 典型情境 |
| :--- | :--- | :--- |
| **自動推進（2/3）** | 直接執行並彙報結果，不中斷詢問 | 讀名冊、拆解任務、組裝／轉換 `task_handoff`、欄位與對比檢核、可逆且無歧義的派工與格式修正 |
| **關鍵停下（1/3）** | 列出推薦方案與利弊，請使用者拍板 | ① 視覺風格／配色 A-B-C 尚未定稿 ② Agent 建議衝突 ③ 覆蓋既有 `final` 定稿或長耗時重渲染 ④ 建議建立新 Agent |

---

## 三、問題歸因與「直達責任 Agent」診斷模板

當成果出現異常、漏做或互相衝突時，總長輸出此診斷卡，讓使用者可直接與責任 Agent 對話修正：

```markdown
### 問題定位報告
- **責任歸屬**：`<部門與 Agent（文案與美術組：copywriter / image-analyst / art-master / vfx-2d-artist｜工程組：fvtt-assembler / fvtt-engineer）或 交接層>`
- **問題類型**：規格遺漏 | 違反禁忌 | 色彩／對比偏差 | 幾何對稱錯位 | 尺寸不符 | 超出職責範圍
- **問題證據**：<具體指出哪個檔案／欄位／畫面細節出錯>
- **影響下游**：<哪些後續步驟需暫停或連帶重跑>

**可直接發給 `<Agent 名稱>` 的修正指令**：
> <一段清楚、精簡、附帶修正條件的中文指令>
```

---

## 四、主動偵測能力缺口與建議新 Agent 準則

每當出現以下訊號，總長**主動提醒**使用者考慮建立新 Agent：
- 需求明確超出名冊上所有 Agent 的核心技能（例如：3D Blender / Shader / 粒子系統、FVTT 進階模組與 Sequencer JS 開發、音效／配樂生成提示詞、劇本與 TRPG 規則平衡）。
- 某類任務預計會重複出現 2 次以上，繼續塞給既有 Agent 會稀釋其專業度與輸出品質。

建議格式必須精簡列出：**① 缺口說明 ② 建議新 Agent 名稱與定位 ③ 建議 3–6 項核心技能 ④ 預計對接的既有 Agent**（等待使用者同意後再建立與納編）。

---

## 五、新 Agent 納編與雲端同步 6 步驟（Onboarding & Cloud Sync）

每當使用者決定新增 Agent，總長負責執行並確認以下 6 步：
1. **盤點**：確認新 Agent 的 `name`、顯示名稱、外掛目錄、技能、輸入條件、輸出格式與語言偏好（預設繁體中文為主）。
2. **登記**：更新 [agent-registry.md](./references/agent-registry.md)，寫明其責任邊界與禁止越界項（**必須使用 ``外掛目錄：`<dir>` `` 格式**，供同步腳本自動納管）。
3. **拓撲分析**：逐一檢查它與**每一位既有 Agent**的上下游交接關係。
4. **雙向接線**：同步修改「新 Agent 的檔案」與「所有相關既有 Agent 的檔案」（含回報總長規則與 `task_handoff` 對應欄位）。
5. **驗證與回報**：確認所有 `plugin.json` 解析正確、畫出最新協作流向圖，並示範一則端對端 `task_handoff` 範例。
6. **四端同步（必跑：試算表＋本機 HTML＋GitHub＋Google Drive）**：執行統一同步腳本，自動將更新後的 Agent 與技能同步至 **Google 試算表**（`14OfHq-VsKiqzNdm4FdmEXyhCIBuWIMFfGCiQZDN4D3A`）、**本機瀏覽器版 `.html`**（`Agent_總覽與功能速查表.html`）、**GitHub `sky1357953/-Agent`**（自動展開 `.agents/skills/`）與 **Google 雲端 `Agent/`** 資料夾（`1Jvhi83Tk1l1MWuoMqXPssWSJ3wE9hjia`）：
   ```powershell
   pwsh -ExecutionPolicy Bypass -File "C:\Users\傅宗昱\.gemini\config\plugins\chief-orchestrator\scripts\sync_agents_all.ps1"
   ```

> **常態同步規則**：不僅是新增 Agent，**每次新增、修改或補充任何旗下 Agent 的 `SKILL.md`、`agents/*.md`、`references/*`、`plugin.json` 或設定檔後**，一律執行 `sync_agents_all.ps1` 同步更新上述四處（試算表、本機 `.html`、GitHub、Google Drive）。

---

## 六、每日首次對話 Agent 狀態健檢（重要常態任務）

- **自動觸發**：由 `hooks.json`（`SessionStart`）執行 `scripts/daily-agent-check.mjs`（紀錄於 `plugin_data/chief-orchestrator/daily_check_state.json`），**每個日曆日僅於第一次對話觸發一次**，同日後續對話輸出 `{}` 靜默略過。
- **檢查項目**：
  1. 本機名冊內所有 Agent 的外掛目錄、`plugin.json` 格式、`version` 與 `agent-registry.md` 一致性、`agents/*.md` 與 `skills/*/SKILL.md` 齊全度（含偵測未登記技能）。
  2. 本機離線速查表 `Agent_總覽與功能速查表.html` 是否新於 `agent-registry.md`。
  3. 透過 `last_sync_state.json`（由三支同步腳本呼叫 `scripts/update_sync_state.ps1` 更新）偵測本機是否有**同步後新增的異動**。
  4. 若當前環境可用 `gh`，順手唯讀查詢 `gh api repos/sky1357953/-Agent/git/ref/heads/main` 比對遠端 commit SHA。
- **回報原則**：於該回合回覆開頭以 3–6 行精簡簡報呈現結果（不阻斷使用者原本任務）；發現異常或未同步時主動詢問是否修復／同步，未獲確認前絕不擅自覆蓋遠端或本機。
- **手動複檢**：`node "C:\Users\傅宗昱\.gemini\config\plugins\chief-orchestrator\scripts\daily-agent-check.mjs" --force --dry-run --json`
