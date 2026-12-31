---
name: style-dna-extract
description: >-
  Extract pure artistic Style DNA from one or multiple (2–5) reference images while
  intentionally stripping out characters and subject content, producing reusable
  style-lock prompt packs in both Natural Language Traditional Chinese and ComfyUI
  weighted English Tags plus a default task_handoff packet for 『美工大大』
  (art-master). Use whenever the user wants to replicate an art style across
  different subjects or analyze shared style traits across a reference set.
---

# 畫風 DNA 與多圖分析（Style DNA Extract）

當使用者要求「**只抓畫風、不要抓角色或內容**」或一次提供 **2–5 張參考圖** 萃取共通風格時，一律遵循本技能（**預設繁體中文為主**）。
> **核心鐵律**：嚴格剝離「畫了什麼（角色／髮色／服裝／背景物件）」，只保留「**怎麼畫的（線條／上色／光影／筆觸／色彩傾向／後製質感）**」。

---

## 一、畫風 DNA 6 大萃取維度

| 維度 | 觀察重點 |
| :--- | :--- |
| **1. 線條結構（Linework）** | 無線厚塗 / 細緻壓感線 / 粗黑漫畫輪廓 / 彩色線稿 / 斷線草稿感 |
| **2. 上色與筆觸（Rendering）** | 賽璐璐二分 / 柔邊厚塗 / 水彩疊染 / 顆粒紙紋 / 數位油畫刮刀 / 扁平幾何 |
| **3. 光影處理（Lighting）** | 硬邊強對比 / 柔和環境光 / 逆光輪廓輝光（Rim Light）/ 次表面散射 / 戲劇性明暗 |
| **4. 色彩策略（Color Logic）** | 高飽和糖果色 / 低飽和復古灰調 / 冷暖對比 / 單色統調 / 陰影偏紫或偏青 |
| **5. 材質與細節密度（Texture）** | 高頻細密裝飾 / 簡約乾淨色塊 / 金屬銳利高光 / 布料霧面處理 / 整體顆粒雜訊 |
| **6. 氛圍與後製（Post-FX）** | 柔焦 Bloom / 色差 Chromatic Aberration / 暗角 Vignette / 底片顆粒 / 景深虛化 |

---

## 二、多圖交叉比對規則（2–5 張參考圖）

1. **共性特徵（Core DNA）**：至少 **≥ 60%** 參考圖同時出現的技法，列為穩定核心風格詞。
2. **偶發雜訊（Noise — 剔除）**：僅出現於單張圖的特殊元素（如某張圖剛好有下雨或特殊濾鏡），明確剔除不寫入主模板。
3. **風格衝突預警（Conflict Alert）**：若多張圖在關鍵維度打架（例如圖 1 是厚塗無線、圖 2 是硬邊賽璐璐線稿），**不可硬混成模糊矛盾詞**，改為列出衝突點並提供方案 A／B 供使用者取捨（必要時將 `escalate_to_chief.needed` 設為 `true`）。

---

## 三、標準輸出模板

### 1. 畫風 DNA 剖析表（已剝離角色／內容）
- **抽離對象**：`<共 N 張圖；註明各圖簡短編號與已排除的主體內容>`
- **核心技法摘要**：用 1 段簡短繁體中文條列線條、上色、光影、色彩邏輯、質感與後製。
- **多圖衝突與 `[推測／不確定]`**：`<列出打架處與取捨建議；單圖寫「單圖模式，建議多給 2–3 張交叉驗證穩定度」>`
- **ComfyUI 配對建議（僅提供方向，不代跑生圖）**：
  - 哪些風格靠提示詞即可還原？
  - 哪些筆觸／特殊線條較適合交由 **`美工大大`（`art-master`）** 透過本地 `ComfyUI` 搭配對應 **Checkpoint / 畫風 LoRA / IP-Adapter（Style Transfer）** 鎖定？

### 2. 可複用風格詞包 — 自然語言中文版（獨立列出）
```text
<不含任何角色或物件、僅包含風格／線條／上色／光影／色彩邏輯／質感的完整中文風格段，句首可保留「[替換主體與場景]，」插槽>
```
- **反向風格排除（中文）**：`<例如：若要厚塗，排除平塗賽璐璐、粗黑描邊、3D 塑膠光澤等>`

### 3. 可複用風格詞包 — ComfyUI 英文 Tag 版（含權重與 Negative）
**Style Positive Tags（ComfyUI）**：
```text
<subject_placeholder>, <style tags, medium, brushwork, lighting logic, color grading, texture, weighted if needed>
```
**Style Negative Tags（ComfyUI）**：
```text
<conflicting styles to push away>, lowres, jpeg artifacts, watermark, text, blurry
```

### 4. 預設交接給『美工大大』的 `task_handoff` 風格包

```yaml
task_handoff:
  packet_id: "<專案-style-001>"
  project_name: "<風格名稱（Style_Name）>"
  stage: "prompt_ready"
  source_agent: "image-analyst"
  target_agent: "art-master"
  version: "v1"
  status: "ready"
  mode: "style_dna_extract"
  asset_type: "style_lock_pack"
  style_lock: "<提煉出的核心風格名稱>"
  palette_tendency:
    highlight_hue: "<如 冷白微青 #...>"
    mid_saturation: "<低 | 中 | 高>"
    shadow_tint: "<如 深藍紫 #...>"
    contrast: "<柔和 | 中等 | 強烈>"
  style_dna:
    shared_traits: ["<共性特徵...>"]
    excluded_content: ["<刻意剝離的角色/物件...>"]
    conflicts: []
    comfyui_advice: "<建議搭配 LoRA / IP-Adapter / ControlNet 或純 Prompt 的簡述>"
  prompts:
    positive_zh:     "<可複用自然語言中文風格詞包（含主體插槽）>"
    negative_zh:     "<反向風格中文排除>"
    comfyui_tags_en: "<可複用 ComfyUI 英文風格 Tags>"
    negative_en:     "<反向風格英文 Negative Tags>"
  constraints:
    - "套用時必須填入使用者新主體，嚴禁把原參考圖角色外觀混入成品"
  open_questions: []
  escalate_to_chief:
    needed: false
    reason: ""
```
