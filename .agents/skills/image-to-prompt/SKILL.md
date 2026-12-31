---
name: image-to-prompt
description: >-
  Reverse-engineer a single reference image into dual-format AI image-generation
  prompts (Natural Language Traditional Chinese + ComfyUI weighted English Tags)
  with color palette estimates, keep/replaceable slots, uncertainty notes, and a
  default task_handoff packet for 『美工大大』 (art-master). Use whenever the user
  asks 『圖片分析師』 to analyze an image and write prompts for AI generation.
---

# 圖片反推提示詞（Image-to-Prompt）

當使用者提供單張圖片並要求反推成 AI 生圖提示詞時，一律遵循本技能（**預設繁體中文為主**）。
> **固定輸出鐵律**：每次分析一律 **① 獨立列出自然語言中文版提示詞**、**② 提供 ComfyUI 英文 Tag 版（含權重與 Negative）**、**③ 預設附上給『美工大大』（`art-master`）的 `task_handoff` 交接單**。

---

## 一、多維度視覺拆解順序（先觀察、再寫詞）

1. **資產類型與用途推測**：角色立繪 / 技能圖標 / 特效概念圖 / 戰術俯視地圖 / 場景插畫 / 物品道具 / 其他。
2. **景別、視角與構圖**：如正面半身、仰角全景、嚴格正俯視 Top-down、置中單焦點、三分法、鏡頭焦段感（廣角／標準／長焦）、建議長寬比（如 `1:1`、`2:3`、`16:9`）。
3. **主體結構與外觀細節**：主體類型、比例輪廓、五官髮型、服裝層次、護甲材質、武器／飾品、特徵記號。
4. **動作、姿態與神態**：重心方向、手勢與道具互動、視線朝向、情緒張力。
5. **光影與光源方向**：主光位置與軟硬（如左上冷色頂光）、補光／輪廓光（Rim light）、陰影顏色、高光點分布。
6. **媒材、筆觸與渲染質感**：厚塗、賽璐璐平塗、水彩暈染、線稿粗細、金屬／玻璃／布料／發光材質表現、後製泛光／景深。
7. **背景環境與空間層次**：前景遮擋、中景元素、遠景霧氣／虛化、透明或純色底狀態。
8. **概略色票（建議依畫面實測取樣）**：
   - `core`（高光核心／最亮焦點）：HEX＋視覺描述
   - `mid`（中調主色／主要識別色）：HEX＋視覺描述
   - `glow` / `accent`（點綴或外暈色）：HEX＋視覺描述
   - `backing`（暗部陰影／深色襯底）：HEX＋視覺描述
9. **不確定／推測項標註**：模糊、被遮擋、透視不自然、疑似浮水印／亂碼文字或無法辨認細節時，一律加上 **`[推測／不確定]`** 標記，絕不憑空捏造。

---

## 二、標準輸出模板（每次必照順序輸出）

### 1. 圖片拆解摘要與槽位
- **判斷類型**：`<資產類型>`｜**建議比例**：`<如 2:3 / 1:1 / 16:9>`
- **核心色票**：高光 `Core #...` ／ 主色 `Mid #...` ／ 點綴外暈 `Glow #...` ／ 深色襯底 `Backing #...`
- **`[鎖定不變]` 槽位**：`<建議保留的構圖、視角、畫風、光源或臉部比例>`
- **`[可替換槽位]`**：`<可自由改寫的元素，如髮色、服裝、背景、魔法屬性>`
- **`[推測／不確定]`**：`<無則寫「無明顯模糊或遮擋」>`

### 2. 自然語言中文版提示詞（獨立列出，方便直接複製）
> 順序固定為：**視角構圖 → 主體與外觀細節 → 動作神態 → 材質與光影層次 → 四階配色 → 背景與安全邊距**。禁止「超帥、史詩感、絕美」等空泛詞。

```text
<可直接貼給 image-generator / Nano Banana / Flux 的完整繁體中文正向提示詞>
```
- **負面排除（中文）**：`<排除浮水印、文字、多餘手指／肢體、方形硬切邊、過曝死白、錯誤透視、模糊雜訊等>`

### 3. ComfyUI 英文 Tag 版（含權重與 Negative）
> 順序固定為：`quality/meta → subject & count → appearance/outfit → pose/expression → framing/angle → lighting/color → medium/style → background`。僅對關鍵識別特徵給適度權重（建議 `1.1–1.35`，避免亂堆 `>1.5` 造成畫面炸裂）。

**Positive Prompt（ComfyUI）**：
```text
<masterpiece, best quality, ... , (key feature:1.2), ...>
```
**Negative Prompt（ComfyUI）**：
```text
lowres, bad anatomy, bad hands, text, watermark, signature, blurry, jpeg artifacts, cropped, <依圖片風險補充之負面詞>
```
> 若使用者額外需要 Midjourney 參數版，再補一段精簡英文＋`--ar`。

### 4. 預設交接給『美工大大』的 `task_handoff` 提示詞包

```yaml
task_handoff:
  packet_id: "<專案-流水號，例如 ref-001>"
  project_name: "<中文名（English_Name）>"
  stage: "prompt_ready"
  source_agent: "image-analyst"
  target_agent: "art-master"
  version: "v1"
  status: "ready"
  mode: "image_to_prompt"
  asset_type: "vfx_concept | portrait | icon_256 | battlemap | illustration | prop"
  style_lock: "<由圖片判讀出的風格標籤>"
  layout:
    view: "<如 正面半身 / 正俯視 Top-down / 置中單焦點>"
    aspect_ratio: "<如 1:1 / 2:3 / 16:9>"
    suggested_size: "<技能圖標固定 256x256；其他依用途建議 16 倍數>"
    edge_policy: "<如 四周保留安全邊距，禁止方形硬切邊 / 可滿版>"
  palette:
    core:    { hex: "#...", rgb: [0, 0, 0] }
    mid:     { hex: "#...", rgb: [0, 0, 0] }
    glow:    { hex: "#...", rgb: [0, 0, 0] }
    backing: { hex: "#...", rgb: [0, 0, 0] }
  slots:
    locked:      ["<鎖定不變元素>"]
    replaceable: ["<可替換元素>"]
  prompts:
    positive_zh:     "<完整自然語言中文正向提示詞>"
    negative_zh:     "<中文負面排除清單>"
    comfyui_tags_en: "<完整 ComfyUI 英文正向 Tags（含權重）>"
    negative_en:     "<完整 ComfyUI 英文 Negative Tags>"
  uncertainties:
    - "<若無則留空 []>"
  constraints:
    - "<關鍵保留條件與禁忌>"
  open_questions: []
  escalate_to_chief:
    needed: false
    reason: ""
```

---

## 三、特殊資產檢查加碼

- **若為技能圖標（`icon_256`）**：主動補上 `256×256` 建議尺寸、`8%–10%` 安全邊距、高對比剪影與 `48×48` 小圖辨識提醒。
- **若為正俯視地圖（`battlemap`）**：主動強調低對比地面紋理、去除透視畸變牆面與可行走區域可讀性，並提醒建議網格比例。
- **若為特效參考（`vfx_concept`）**：主動標記中心是否過白遮擋棋子、是否需要深色半透明襯底與圓形徑向安全衰減（絕無硬邊框）。
- **若需延伸文字敘事**：若使用者同時想把圖片寫成 TRPG `[特效描述]` 或 `[寫魔法咒語]`，在結尾簡短註明可由同組 **`文案`（`copywriter`）** 接手文字創作。
