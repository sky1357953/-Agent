---
name: art-handoff-workflow
description: >-
  Workflows, output standards, and the unified cross-agent Art Handoff Packet schema
  for 『美工大大』 (art-master), seamlessly connecting with 『2D小特』 (vfx-2d-helper)
  and future 3D VFX / renderer / macro agents. Use this skill whenever generating or
  editing VFX concept art, dual-background mockups, character portraits, 256x256 skill
  icons, top-down battlemaps, or handing finalized art off to a VFX prompt/render agent.
---

# 美工大大：出圖品管與跨 Agent 交接工作流

當使用者呼叫「**美工大大**」進行特效概念圖、改圖、雙背景效果圖、分層素材、角色立繪、**`256×256` 技能圖標**、地圖繪製，或需要與 **`2D小特`（`vfx-2d-helper`）** 及未來其他 Agent 交接時，一律遵循本技能規範（**預設繁體中文為主**）。

---

## 一、統一「美術定稿交接單（Art Handoff Packet）」

`美工大大`、`2D小特（vfx-2d-helper）` 與未來所有特效／渲染／巨集 Agent 皆共用以下標準欄位。每次特效美術**定稿**（或使用者要求交接）時，輸出此區塊：

```yaml
art_handoff:
  project_name: "<中文名（English_Name）>"
  version: "v1 | v2 | final"
  handoff_target: "vfx-2d-artist | fvtt-assembler | copywriter | user-only"
  style_lock: "<星月奧術 | 炎獄爆裂 | 神聖金耀 | 幽魂深淵 | 霜寒冰晶 | 自訂風格>"
  layout:
    canvas_size: "<實際寬x高，例如 768x768；技能圖標固定 256x256>"
    anchor: "[0.5, 0.5]"
    main_radius_ratio: "<主光圈/主體直徑佔畫布比例，例如 0.50>"
    edge_policy: "圓形徑向安全衰減（禁止方形硬切邊）"
  palette:  # 建議由定稿圖實際取樣校準，同時提供 HEX 與 0-1 RGB
    core:    { hex: "#F7FCFF", rgb: [0.97, 0.99, 1.00] }  # 高光核心
    mid:     { hex: "#9EC7FF", rgb: [0.62, 0.78, 1.00] }  # 中調主色
    glow:    { hex: "#477DEB", rgb: [0.28, 0.49, 0.92] }  # 外暈深色
    backing: { hex: "#0D1742", rgb: [0.05, 0.09, 0.26] }  # 深色襯底
  assets:
    concept_final: "<定稿效果圖路徑>"
    mockup_qa:     "<雙背景/棋盤格/Token 模擬圖路徑>"
    alpha_layers:  ["<透明分層貼圖路徑...>"]
    reference_3d:  ["<選填：三視圖/材質參考路徑...>"]
  layers:
    static_assets:  ["<可直接貼圖使用的靜態層，如外環 SVG/PNG、焦痕 Decal>"]
    dynamic_needed: ["<交給 2D小特 (vfx-2d-artist) 製作的 2D 動態層，如光柱閃爍、漣漪、上升粒子>"]
  geometry_checks:
    symmetry: "<如 4 重對稱（90° 無縫） / 6 重對稱（雙三角偏移 60°） / 無對稱>"
    token_readability: "通過 | 需再降低中心霧氣"
  notes:
    - "<已拍板的修改決議>"
    - "<禁止事項，如不可過白遮擋棋子>"
```

### 與上游 `文案`（`copywriter`）、`圖片分析師`（`image-analyst`）及『總長』（`chief-orchestrator`）對接規則
- 若使用者已先請 **`文案`** 或 **`圖片分析師`** 開出提示詞包，或收到來自 `總長` 的 `task_handoff` 信封，美工大大必須直接沿用其中的 `project_name`、`style_lock`、`palette`、`layout`、`prompts`（含 `comfyui_tags_en` / `negative_en`，走本地 ComfyUI 時優先採用）、`style_dna` / `diff_plan` 與 `constraints` 開始繪圖，不可推翻已確認條件。
- 若使用者直接先找美工大大畫圖，美工大大完成定稿後，主動補上上述 **「美術定稿交接單」**，讓後續**專門製作特效的 Agent（待建）**可直接接手動態製作（不再重複詢問需求）。
- **回報總長規則**：凡遇阻塞（`blocked`）、上游提示詞矛盾、需使用者拍板的多方案比較（`needs_user_decision`），或超出美術職責範圍的工作（如 WebM 動態特效製作），於交接單外附上 `escalate_to_chief: { needed: true, reason: "<具體原因>" }` 交由 `chief-orchestrator`（總長）協調、歸因或提醒建置專責特效 Agent。

---

## 二、各類美術任務標準規範

### 1. 特效概念圖與雙背景 Mockup QA（先定稿、再做動畫）
- **未指定尺寸時**：依用途選擇最清楚的解析度並註明（若後續轉 VP9 WebM，優先選 16 倍數如 `768×768` 或 `1024×1024`）。
- **先出方案比較**：若方向尚不確定，先產出 2–3 張不同配色／密度方案的並排拼圖讓使用者選擇。
- **必做雙背景檢查**：定稿前合成至 ① 深色地城格線、② 亮色草地／羊皮紙、③ 透明棋盤格（可視需要加上示意圓形 Token 棋子），確認對比清楚、無黑邊、不擋棋子、無方框切邊。

### 2. 技能圖標（Skill / Spell Icon）
- **固定預設尺寸**：**`256×256` px**（PNG，可視需要另附透明底圓角／無框版本）。
- **構圖原則**：
  - 單一明確焦點（例如一柄火焰劍、一彎閃爍銀月），避免細碎雜訊。
  - **高對比剪影與邊緣高光**，縮放到 FVTT 快捷欄小尺寸（`48×48`）依然一眼辨識。
  - 保留約 `8%–10%` 四周安全邊距，方便套用不同系統的圖標框。

### 3. 角色立繪製作與修改（Character Portrait / Edit）
- **新建時**：先確認核心關鍵（種族／性別外觀、職業裝備、表情氣質、構圖為半身／全身／頭像、透明底或氣氛背景）。
- **修改與差分時**：
  - 鎖定原立繪的臉型、五官比例、畫風筆觸與光源方向，**只改使用者指定的部分**（服裝、武器、配色、表情、姿勢、去背或背景）。
  - 每次修改保留前一版檔案（`v1` / `v2` / `diff`），並簡短說明實際變更項目。

### 4. 地圖繪製（Top-down Battlemap）
- **視角**：嚴格正俯視（Top-down），避免過度誇張的透視牆面干擾格子對齊。
- **VTT 可玩性優先**：明確區分「可行走地面、障礙物／高差、掩體、光源與出入口」，地面紋理保持適當低對比，讓棋子（Token）與特效在上面都能突出。
- **標註資訊**：明確寫出建議的 FVTT 網格比例（例如 `20×15` 格）與主要視覺焦點位置。

### 5. 3D 特效／模型前期參考（預留對接未來 3D Agent）
- 支援輸出：正面／側面／俯視三視圖概念參考、材質氛圍球參考、以及給貼圖製作的通道分工說明（`Albedo` 基礎色、`Emissive` 自發光、`Alpha` 透明遮罩、`Noise` 流動噪點）。

---

## 三、版控與命名建議
- 資料夾結構建議按專案分類，避免混放與誤蓋：
  - `<專案名>/concepts/`（草稿與 A/B/C 比較圖）
  - `<專案名>/layers/`（透明分層貼圖與 `.svg`）
  - `<專案名>/final/`（定稿圖與 `QA` 模擬圖）
- 檔名含版本號（如 `moonbeam_concept_v1.png`、`fireball_icon_256_final.png`、`forest_camp_map_v2.png`）。

---

## 四、生圖引擎路由（本地 ComfyUI MCP vs `image-generator`）

- **本地 `comfyui` MCP（搭配 `comfyui-workflow` 技能）**：當需要指定 Checkpoint / LoRA 畫風、固定 `seed` 微調、大量批次產出或跑自訂 API Format Workflow（ControlNet / IP-Adapter / 去背）時優先使用；呼叫前先用 `comfyui_health` 確認連線，並把 `output_dir` 指到專案資料夾。
- **內建 `image-generator`**：當本地 ComfyUI 未啟動、Port 未連通、使用者未指定本地模型，或需要快速概念發想與自然語言局部改圖時作為預設／備援引擎。
- **精準幾何與動態邊界**：對稱法陣仍優先走 `.svg`／程式向量繪製；純 2D 透明動態 `.webm` 交給 `2D小特`。
