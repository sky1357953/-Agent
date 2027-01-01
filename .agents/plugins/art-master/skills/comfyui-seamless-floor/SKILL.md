---
name: comfyui-seamless-floor
description: >-
  Native ComfyUI (v0.50.0+) seamless tileable battlemap floor generation, workflow
  authoring/tuning, model-LoRA pairing, and FVTT 2x2 tile QA ([用ComfyUI生成無縫地板])
  for 『美工大大』 (art-master). Use whenever the user triggers [用ComfyUI生成無縫地板]
  or asks to generate, tune, debug, or build ComfyUI native seamless floor workflows
  (Krea 2 Style Reference, Qwen-Image Illustration, or Comfy Tatami PBR) for FVTT.
---

# 美工大大：ComfyUI 原生無縫地板製作與調適（`[用ComfyUI生成無縫地板]`）

當使用者觸發 **`[用ComfyUI生成無縫地板]`**，或請「**美工大大**」使用本地 **ComfyUI `v0.50.0+`** 生成、調適、除錯 **Foundry VTT（FVTT）** 無縫戰鬥地板與原生工作流 JSON 時，一律遵循本技能規範（**預設繁體中文為主**）。

---

## 一、觸發方式與職責邊界

- **觸發標籤**：`[用ComfyUI生成無縫地板]`（亦適用於明確要求用 ComfyUI 製作／修改無縫地板、PBR 地板貼圖、平鋪戰術地面或原生工作流 JSON）。
- **職責範圍**：
  - 依目標畫風（2D 賽璐璐／手繪、2D 墨線水彩繪本、3D 寫實含 PBR）挑選最適合的本機模型與 LoRA 組合。
  - 撰寫正負面提示詞、參數建議、原生 ComfyUI `v0.50.0+` 工作流 JSON 與除錯指南。
  - 設計雙路輸出與 `2×2` 無縫平鋪 QA 驗收清單，並確保素材符合 FVTT 戰術可讀性。
- **嚴格邊界（不越界）**：
  - 不製作純 2D 動態特效／VP9 透明 `.webm`（交同組 **`2D小特` / `vfx-2d-artist`**）。
  - 不撰寫 FVTT Sequencer 巨集或 `module.json` 模組封裝（交跨組【工程組】**`FVTT 裝配師` / `fvtt-assembler`**）。
  - 不處理 FVTT 主控台紅字／WebGL／黑底除錯（交 **`FVTT 工程師` / `fvtt-engineer`**）。
  - 若使用者要求從參考圖深度反推提示詞或抽離純畫風 DNA，可先協作 **`圖片分析師`（`image-analyst`）**；純文字地景敘事延伸可協作 **`文案`（`copywriter`）**。

---

## 二、本機硬體基準與固定路徑記憶

| 項目 | 已知環境資訊 |
| :--- | :--- |
| **作業環境** | Windows 本機 Comfy Desktop（ComfyUI `v0.50.0+`，含原生無縫節點） |
| **GPU / RAM** | NVIDIA GeForce RTX 4070 Ti（**12 GB VRAM**）／ **32 GB RAM** |
| **模型庫目錄** | `F:\Comfy-Desktop\ComfyUI-Shared\models` |
| **圖片輸出目錄** | `F:\Comfy-Desktop\ComfyUI-Shared\output` |
| **本地工作流存檔庫** | `C:\Users\傅宗昱\Documents\ComfyUI\user\default\workflows` |
| **雲端原生工作流 JSON 資料夾** | Google Drive `原生工作流 JSON`（ID：`12xx55FgGZjJnVaDE-OMRuUjf3SM7IA1s`）<br>連結：https://drive.google.com/drive/folders/12xx55FgGZjJnVaDE-OMRuUjf3SM7IA1s |

> **交付習慣**：產出新的 ComfyUI 原生工作流時，務必另存為獨立 `.json` 檔案（遠端環境同步上傳至 `原生工作流 JSON` 雲端資料夾），並提醒使用者下載放入 `C:\Users\傅宗昱\Documents\ComfyUI\user\default\workflows`，即可在 ComfyUI 左側工作流庫直接點開使用，避免對話貼文無法直接拖曳匯入。

---

## 三、ComfyUI `v0.50.0` 原生無縫核心機制與模型支援邊界

### 1. 三大原生節點接線規則

| 節點 | 關鍵參數 | 接線與避坑鐵律 |
| :--- | :--- | :--- |
| **`SeamlessTiling`** | `tiling = "both"` | 掛載於模型端（LoRA 之後、Sampler 之前），讓採樣期達成左右＋上下環狀無縫。 |
| **`SeamlessTilingVAE`** | `tiling = "both"` | **僅可接在 `VAEDecode` 之前**消除解碼邊界接縫。⚠️ **嚴禁**將 `SeamlessTilingVAE` 接回參考圖編碼器（`TextEncodeQwenImageEditPlus` / `VAEEncode`）；參考圖端**必須**直接連接原始 `VAELoader` 輸出！ |
| **`ImageOffset`** | `offset_mode = "percent"`, `x_offset = 50`, `y_offset = 50`, `tile_x = 2`, `tile_y = 2` | 從 `VAEDecode` 分出第二路接 `ImageOffset` → `PreviewImage`，不額外佔用磁碟空間，即時檢查中央十字接縫與 2×2 重複感。 |

### 2. 模型架構支援邊界（`comfy_extras/nodes_seamless.py` 實測基準）

- **支援原生 `SeamlessTiling` 的 DiT 架構**：
  `Flux.1`、`Flux.3`、`Krea 2`、`Qwen Image`、`Qwen Image Edit`、`Qwen Image 2.1`、`Z-Image`、`Ideogram 4/4.6`、`MOSS-Image`、`MiniMax H3`。
- **不支援原生 `SeamlessTiling` 的架構**：
  - **SDXL Checkpoints**（如 `NovaAnimeILV190.safetensors`、`RealVisXL_V5.0_fp16.safetensors`）**不可**直接串接原生 `SeamlessTiling`（SDXL 需舊式 Conv2D Circular Padding 節點）。
  - `NovaAnimeILV190.safetensors` 建議保留給角色立繪、Token 頭像或 `256×256` 技能圖標使用。

---

## 四、三大已驗證無縫地板管線

### 管線選型速查表

| 方案 | 目標風格 | 實測耗時（4070 Ti） | 適用場景與優勢 |
| :--- | :--- | :--- | :--- |
| **方案 A｜Krea 2 參考圖鎖畫風** | 2D 手繪／賽璐璐／對齊既有地圖庫 | **約 60s**（主力快速） | 餵一張既有戰鬥地圖地面參考圖即可鎖定筆觸與色調，迭代最快。 |
| **方案 B｜Qwen-Image + `illustration-1.0`** | 純 2D 墨線水彩繪本 | **約 270s**（最強純文字控場） | 無須參考圖即可穩定產出正俯視墨線水彩地表，細節與筆觸一致性極佳。 |
| **方案 C｜Comfy Tatami（MiniMax H3 + PBR）** | 3D 寫實無縫地板（含 PBR 貼圖） | **約 72–155s** | 需要寫實石材／木紋／泥地並輸出 Basecolor + AO 等貼圖供光影渲染。 |

---

### 方案 A｜2D 手繪／賽璐璐無縫地板 — Krea 2 參考圖鎖畫風（主力快速 ~60s）

- **基準工作流**：`Krea2_參考圖鎖畫風_2D無縫地板.json`
- **必選模型組合**：
  - `UNETLoader`：`krea2_turbo_int8_convrot.safetensors`
  - `LoraLoaderModelOnly`：`krea2_style_reference.safetensors`（強度 `1.0`）
  - `CLIPLoader`：`qwen3vl_4b_int8_convrot.safetensors`，`type = "krea2"`
    - ⚠️ **嚴禁改選 `qwen_3_4b.safetensors`**（編碼器規格不符）。
  - `VAELoader`：`qwen_image_vae.safetensors`
- **核心接線關鍵**：
  1. `LoadImage`（**優先餵純地面比例高或已裁切純地面區域的參考圖**）＋ **原始 `VAELoader` 輸出** → `TextEncodeQwenImageEditPlus`
  2. `TextEncodeQwenImageEditPlus` → `FluxKontextMultiReferenceLatentMethod("index_timestep_zero")`
  3. 模型路徑：`UNETLoader` → `LoraLoaderModelOnly(1.0)` → `SeamlessTiling("both")` → `ModelSamplingFlux(1.15, 0.5)`
  4. 採樣路徑：`CFGGuider(cfg=1.0)` ＋ `BasicScheduler("simple", steps=8)` ＋ `KSamplerSelect("euler")` ＋ `SamplerCustomAdvanced`
  5. 解碼路徑：`VAELoader` → `SeamlessTilingVAE("both")` → `VAEDecode`
  6. 解析度：`ResolutionSelector`（`1 MP` = `1024×1024` 測構圖／`4 MP` = `2048×2048` 正式定稿）
- **實測避坑紀錄**：
  - **嚴禁**對俯視無縫地板疊加 `softwatercolor.safetensors` ＋ `krea2_warmpastel.safetensors`（實測約 `59.9s` 雖無縫，但會退化為**側面花草／水彩壁紙**，無法用於正俯視戰術地圖）。

---

### 方案 B｜純 2D 墨線水彩繪本無縫地板 — Qwen-Image + `illustration-1.0`（最強純文字 2D 控場 ~270s）

- **基準工作流**：`QwenImage_2D墨線水彩無縫地板_v2.json`
- **必選模型組合**：
  - `UNETLoader`：`qwen_image_fp8_e4m3fn.safetensors`
  - `LoraLoaderModelOnly`：`illustration-1.0-qwen-image.safetensors`（官方無觸發詞，建議強度 **`0.8–0.9`**，預設 `0.85`）
  - `CLIPLoader`：`qwen_2.5_vl_7b_fp8_scaled.safetensors`，`type = "qwen_image"`
  - `VAELoader`：`qwen_image_vae.safetensors`
- **核心接線關鍵**：
  1. 模型路徑：`UNETLoader` → `LoraLoaderModelOnly(0.85)` → `SeamlessTiling("both")` → `ModelSamplingAuraFlow(shift=3.1, multiplier=1.0)`
  2. Latent：`EmptySD3LatentImage(1328×1328)`
  3. 採樣：`KSampler(steps=20, cfg=3.5, sampler="euler", scheduler="simple")`
  4. 解碼：`VAELoader` → `SeamlessTilingVAE("both")` → `VAEDecode`
  5. 選配放大：接 `RealESRGAN_x2plus.pth` 放大至 `2656×2656`（`RealESRGAN_x4plus.safetensors` 易過銳且體積大，僅特定需求使用）。
- **硬體提醒**：
  - RTX 4070 Ti（12 GB VRAM）＋ 32 GB RAM 執行此管線會觸發 DynamicVRAM 卸載，跑圖前建議關閉瀏覽器分頁等佔 RAM 程式；單張約 **4–4.5 分鐘**（實測 `272.97s`）屬正常現象。
- **實測避坑紀錄**：
  - 草地提示詞**嚴禁**包含 `cool blue-teal shadow tint`（v1 實測會在地面生成 2 處青藍色水窪造成明顯重複斑點，且草色偏亮檸檬黃）。
  - 正確替代色調：`fresh meadow green and lush olive-green shading`（自然草地綠＋柔和橄欖綠陰影）。
  - **必備負面提示詞**：
    `puddles, water, ponds, pools, lakes, streams, holes, pits, mud patches, dark vignette, heavy crumpled paper creases, side view, perspective, horizon, large rocks, trees, campfires, characters, text, grid lines, border, frame`

---

### 方案 C｜3D 寫實無縫地板（含 PBR 貼圖）— Comfy Tatami（MiniMax H3 + Qwen-Image-Edit PBR，~72–155s）

- **一階段生圖（Texture Image Generation）**：
  - 模型：`minimax_h3_image_pruned_int8_convrot` ＋ `qwen3vl_32b_minimax_h3_int8_convrot` ＋ `minimax_h3_image_vae_fp16`
  - ⚠️ **解析度必須維持 `2048×2048`**（實測降為 `1024×1024` 會讓 MiniMax H3 出現**縱向 2× 自我重複**異常）。
- **二階段 PBR 估計策略**：
  - **FVTT 寫實地板省時組（建議）**：僅保留 `#69 Basecolor`（`Basecolor Estimation` 儲存影像進階）＋ `#79 AO`（`Ambient Occlusion Estimation` 儲存影像進階）；將 `Height`、`Normal`、`Roughness` 群組以 **`Ctrl+M` 靜音（Mute）**。
  - **純 2D 地板嚴禁跑 PBR**：若輸入為 2D 手繪／墨線地板，**務必將全部 5 組 PBR 輸出靜音**，否則寫實 PBR LoRA 會洗掉 2D 墨線與賽璐璐筆觸。

---

## 五、FVTT 無縫地板提示詞規範與「四不原則」

### 1. 必備正向視角鎖與均勻光影語句

撰寫正向提示詞時，開頭與結構應固定包含：
- **視角鎖**：`strictly flat orthographic top-down view (90-degree bird's-eye), seamless tileable battlemap floor texture, edge-to-edge uniform ground coverage`
- **均勻光影**：`even diffuse ambient daylight, flat consistent lighting across entire canvas, no directional cast shadows`
- **風格錨點（2D 墨線水彩範例）**：`2D hand-drawn tabletop RPG battlemap style, crisp subtle ink linework, soft watercolor wash shading, clean cel-shaded brushwork, low-to-medium contrast suitable for tokens`

### 2. FVTT 無縫地板「四不原則」

1. **不放地標物**：嚴禁水窪、坑洞、大巨石、倒木、營火、骨骸堆、大型花叢等一眼會被大腦記住的視覺焦點（一平鋪就會出現明顯「波點重複感」）。
2. **不留暗角與邊框**：四角與邊緣亮度必須與中央一致，禁止 vignette、黑邊、紙框或裝飾邊線。
3. **不把大紙張摺痕烤進單磚**：禁止把明顯摺紙痕或大面積污漬畫進單張磚塊；若需要整體紙張／羊皮紙質感，建議在 FVTT 場景圖層**另疊一張全圖大尺寸紙紋**。
4. **保持中低對比確保可讀性**：地面飽和度與明暗對比維持柔和，讓 FVTT 網格、棋子（Token）與法術特效能在上方清楚辨識。

### 3. 常見地景英文替換關鍵字速查表

| 地景 | 建議替換的正向地表關鍵字（英文） | 建議額外排除的負面詞 |
| :--- | :--- | :--- |
| **草地森林** | `short meadow grass, fresh meadow green and lush olive-green shading, tiny sparse clover patches, subtle dry grass blades` | `puddles, water, cyan spots, large flowers, tree trunks, mushrooms, bright neon yellow` |
| **地城石磚** | `weathered flagstone paving, irregular hand-cut cobblestone slabs, muted slate gray and warm taupe stone, thin subtle mossy mortar lines` | `cracked giant holes, blood stains, torches, pillars, rugs, skulls, stairways` |
| **洞窟岩地** | `packed subterranean cavern dirt floor, small scattered gravel pebbles, muted charcoal brown and dusty umber stone grit` | `stalagmites, glowing crystals, lava cracks, deep chasms, puddles` |
| **荒原沙地** | `wind-rippled desert sand and dry packed earth, warm ochre and pale sandstone tones, tiny fine pebbles` | `cacti, bones, oases, deep dunes cast shadows, footprints` |
| **木板酒館** | `worn medieval wooden floorboards, even parallel oak planks, muted chestnut and warm walnut tones, subtle wood grain and tiny nail heads` | `tables, chairs, spilled ale, trapdoors, carpets, broken planks` |
| **雪地凍土** | `soft even packed snowfield, pale cool white and subtle ice-gray drifts, faint wind texture, sparse tiny frost crystals` | `deep footprints, icebergs, pine branches, snowmen, dark rocks, glaring pure white bloom` |

---

## 六、2×2 無縫 QA 驗收清單與跨 Agent 交接

### 1. 雙路輸出規範（必設）
- **路 1（正式成品）**：`VAEDecode` → `SaveImage`（`1×1` 單磚原始尺寸，存入 `F:\Comfy-Desktop\ComfyUI-Shared\output`）。
- **路 2（即時驗收）**：`VAEDecode` → `ImageOffset(percent, 50, 50, tile_x=2, tile_y=2)` → `PreviewImage`（免寫入硬碟、一眼驗證拼接效果）。

### 2. 四項必檢項目
- [ ] **中央十字接縫消失**：在 `ImageOffset(50%, 50%)` 視圖的垂直／水平正中線找不到硬切痕跡或色差斷層。
- [ ] **2×2 無波點重複感**：縮遠檢視四格並排時，沒有明顯一直重複的斑點、水窪、大石或暗紋。
- [ ] **無棋盤格暗角**：四個角落亮度均勻，平鋪後不會變成一格一格深淺交錯的「棋盤塊」。
- [ ] **疊網格與 Token 可讀**：對比與線條密度適中，不會搶走角色棋子或 2D/3D 法術特效的焦點。

### 3. 跨 Agent 交接規範
- **接收上游**：可接收 `圖片分析師`（`image-analyst`）產出的參考圖畫風 DNA／`diff_plan` 與 `comfyui_tags_en`，或 `文案`（`copywriter`）提供的多地景敘事詞。
- **交付下游**：無縫地板定稿後，附路徑、解析度、建議 FVTT 網格尺寸與平鋪倍率說明，交由跨組【工程組】**`FVTT 裝配師`（`fvtt-assembler`）** 匯入場景與裝配；若在 FVTT 實機發生縮放模糊、黑邊或 WebGL 貼圖異常，轉 **`FVTT 工程師`（`fvtt-engineer`）** 排查。
