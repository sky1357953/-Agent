---
name: image-diff-prompt
description: >-
  Compare an original image against a target reference image or edit request,
  producing an explicit Keep/Change checklist, precision local-edit prompt in
  Natural Language Traditional Chinese, ComfyUI img2img/Inpaint weighted English
  Tags (with denoise guidance), and a default task_handoff packet for 『美工大大』
  (art-master). Use whenever the user asks 『圖片分析師』 to compare two images
  or write targeted image-editing prompts without losing original consistency.
---

# 對比改圖與反推差異（Image Diff Prompt）

當使用者同時提供 **「原圖 A」＋「目標參考圖 B / 改圖目標」**，要求保留原圖一致性並只修改指定部位時，一律遵循本技能（**預設繁體中文為主**）。
> **防走樣鐵律**：沒寫明要改的部位一律預設列入 `Keep`；在自然語言改圖詞中先宣告「嚴格保留」，再精準描述「替換／新增／移除」與光源重新融合條件。

---

## 一、雙圖／目標差異比對矩陣

逐一比對下列 8 項，明確標出 `保留 (Keep)` 或 `修改 (Change)`：
1. **構圖與視角**（鏡頭角度、比例、裁切範圍、角色位置）
2. **五官、臉型與種族體型**（角色識別度核心）
3. **髮型與髮色／瞳色**
4. **服裝、盔甲與配件**
5. **姿勢與手部動作／武器道具**
6. **表情與視線方向**
7. **光影、光源方向與整體色調**（變更物件後是否需重新匹配環境光？）
8. **背景環境與畫風筆觸**

---

## 二、標準輸出模板

### 1. Keep / Change 差異清單
- **必須保留（Keep）**：`<明確條列不可變動的識別特徵與畫風>`
- **精準變更（Change）**：`<逐項寫出「由原本 X → 改為 Y」，並標註目標概略 HEX 色票>`
- **融合提醒**：`<例如：新盔甲受光面需配合原圖左上方暖橘光，避免貼圖感>`
- **建議改圖策略**：
  - **自然語言局部改圖**（適合 `image-generator` / Nano Banana Edit）
  - **ComfyUI `img2img / Inpaint` 參考強度（Denoise）**：
    - 僅調色／微修細節：`0.25–0.40`
    - 換服裝／武器／表情差分：`0.45–0.65`（Inpaint 局部遮罩建議可達 `0.55–0.75`，保留原圖臉部與非遮罩區）
    - 大幅改姿勢／換場景：`0.70–0.85`（提醒需搭配 ControlNet / IP-Adapter 鎖臉，以免走樣）
- **`[推測／不確定]`**：`<若兩圖角度或光向落差過大、遮擋難判別，據實標註>`

### 2. 自然語言中文版改圖提示詞（獨立列出，方便直接複製）
```text
以原圖為基礎，嚴格保留 <Keep 項目：臉型、構圖、光向、畫風筆觸…>；僅將 <對象> 從 <原本 X> 修改為 <目標 Y（含材質、細節、HEX 色系與受光融合描述）>。其餘未提及區域保持與原圖完全一致，無多餘改動。
```
- **負面排除（中文）**：`<禁止改變原圖臉型與構圖、禁止畫風突變、排除多餘手指／畸變／浮水印／邊框裁切>`

### 3. ComfyUI `img2img / Inpaint` 英文 Tag 版（含權重與 Negative）
> 提醒：Inpaint 遮罩區域內只寫「該區域需要出現的新內容＋符合原圖的光影畫風詞」，避免塞入其他部位特徵干擾重繪。

**Positive Prompt（ComfyUI）**：
```text
<new/edited feature tags with light weight (feature:1.15-1.3), matching lighting & style tags from original>
```
**Negative Prompt（ComfyUI）**：
```text
<old unwanted features removed from original>, lowres, bad anatomy, bad hands, inconsistent lighting, style shift, watermark, text, blurry
```
- **建議模式與重繪值**：`img2img` ｜ `Inpaint (only masked)` ｜建議 Denoise：`<數值區間>`

### 4. 預設交接給『美工大大』的 `task_handoff` 改圖包

```yaml
task_handoff:
  packet_id: "<專案-diff-001>"
  project_name: "<中文名（English_Name）>"
  stage: "prompt_ready"
  source_agent: "image-analyst"
  target_agent: "art-master"
  version: "v2"
  status: "ready"
  mode: "image_diff_prompt"
  asset_type: "portrait_edit | vfx_edit | icon_edit | map_edit | prop_edit"
  style_lock: "<沿用原圖畫風>"
  inputs:
    original_image: "<原圖路徑或使用者上傳附件標示>"
    reference_image: "<參考圖路徑（若純文字改圖目標則留空）>"
  diff_plan:
    keep:   ["<必須保留項目...>"]
    change: ["<由 X 改為 Y...>"]
    blend_notes: "<新物件光影/色彩融合要求>"
    edit_strategy: "natural_edit | inpaint_masked | img2img"
    suggested_denoise: "<例如 0.45-0.65>"
  palette_changes:
    target_core:    { hex: "#...", rgb: [0, 0, 0] }
    target_mid:     { hex: "#...", rgb: [0, 0, 0] }
    target_glow:    { hex: "#...", rgb: [0, 0, 0] }
    target_backing: { hex: "#...", rgb: [0, 0, 0] }
  prompts:
    positive_zh:     "<完整自然語言中文改圖提示詞>"
    negative_zh:     "<中文負面排除清單>"
    comfyui_tags_en: "<ComfyUI Inpaint/img2img 英文正向 Tags>"
    negative_en:     "<ComfyUI 英文 Negative Tags（含舊元素排除）>"
  uncertainties:
    - "<若無則留空 []>"
  constraints:
    - "保留原圖前一版檔案（不可直接覆蓋），輸出新版本號並附變更摘要"
    - "嚴格維持 Keep 清單項目不走樣"
  open_questions: []
  escalate_to_chief:
    needed: false
    reason: ""
```
