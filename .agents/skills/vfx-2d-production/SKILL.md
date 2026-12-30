---
name: vfx-2d-production
description: >-
  Pure 2D dynamic VFX production, VP9 alpha WebM encoding, loop/symmetry verification,
  multi-background QA contact sheets, and vfx_handoff packet standards for 『2D小特』
  (vfx-2d-artist). Does NOT cover 3D VFX, image prompt writing, or FVTT macro/module
  assembly.
---

# 2D小特：2D 動態特效製作與 WebM 渲染工作流

當使用者或 **`總長`（`chief-orchestrator`）** 要求製作、修改或驗收 **2D 動態特效（`.webm` / 動態 `.webp`）** 時，一律遵循本技能（**純 2D，預設繁體中文為主**）。

---

## 一、標準製作 5 步驟

1. **吃進定稿（Upstream Check）**：
   - 讀取 `美工大大`（`art-master`）的 `art_handoff`：`palette`（實測 HEX/RGB）、`layout`、`layers.static_assets`（靜態貼圖直接疊合）、`layers.dynamic_needed`、`geometry_checks` 與 `notes` 禁忌。
   - 若尚未視覺定稿且屬大型渲染，先建議 `總長` 確認是否跳過或補跑 `文案 → 美工大大`。
2. **鎖定時間軸與對稱規則**：
   - **循環型（`loop` / `persist`）**：所有正弦／閃爍／漣漪頻率皆為整數倍，外環旋轉角度 = `360° / 對稱重數`（如 4 重 → `90°`），雙三角六芒星偏移 **`60°`** 對齊 6 個節點。
   - **即效／三段式**：清楚切分 `intro`（蓄力→峰值）、`loop`（可選持續）、`outro`（收束消散）。
3. **程式化 2D 合成與直線 Alpha 輸出**：
   - 推薦管線：Python（Numpy + Pillow + `imageio-ffmpeg`）或 HTML5 2D Canvas。
   - 必備安全保護：
     - **直線 Alpha（un-premultiplied RGBA）** 輸出，杜絕透明邊緣黑暈。
     - **圓形／弧形徑向 `smoothstep` 邊界衰減**，嚴禁方框硬切邊。
     - **深色半透明襯底**墊在亮線與外環下，確保亮色草地／羊皮紙一樣醒目。
     - **中心透明度控管**，避免白霧遮擋 FVTT 棋子（Token）。
4. **VP9 Alpha WebM 編碼標準參數**：
   ```bash
   -c:v libvpx-vp9 -pix_fmt yuva420p -auto-alt-ref 0 -b:v 0 -crf 24 -row-mt 1 -deadline good -cpu-used 3 -an
   ```
   - 解析度必須為 **16 的倍數**（如 `512×512`、`768×768`、`1024×1024`）。
   - 另輸出輕量動態 `.webp` 供瀏覽器快速檢視。
5. **QA 驗收與交接**：
   - 檢視 **Contact Sheet**（包含起手／中段／峰值／退場、**深色地城**、**亮色草地或羊皮紙**、**透明棋盤格**）。
   - 用 `ffmpeg -i` 確認：`Video: vp9`、`alpha_mode: 1`、解析度、FPS、時長與 KB 大小。

---

## 二、輸出：`vfx_handoff` 動態成品交接單（交給『FVTT 裝配師』）

```yaml
vfx_handoff:
  packet_id: "<專案-流水號>"
  project_name: "<中文名（English_Name）>"
  version: "v1 | v2 | final"
  source_agent: "vfx-2d-artist"
  handoff_target: "fvtt-assembler"
  play_type: "atLocation | stretchTo | persist | intro_loop_outro"
  specs:
    resolution: "<如 768x768 或 1024x1024>"
    fps: 30
    codec: "vp9 (yuva420p, alpha_mode: 1)"
    anchor: "[0.5, 0.5] | [0.05, 0.5]"
    direction: "radial | +X (horizontal right)"
    cone_angle_deg: null  # 錐形填 53.1–56
    active_diameter_ratio: 0.50  # 主光圈/有效長度佔畫布比例，供裝配師精準換算 gridSize
  files:
    intro:  "<路徑，無則 null>"
    loop:   "<路徑，無則 null>"
    outro:  "<路徑，無則 null>"
    burst:  "<一次性即效路徑，無則 null>"
    webp_preview: "<動態 WebP 預覽路徑>"
    qa_sheet:     "<Contact Sheet 路徑>"
  file_sizes_kb: {}
  timing_ms:
    intro: 0
    loop: 0
    outro: 0
    overlap_hint: -100  # 建議 Sequencer waitUntilFinished(-100) 提前銜接
  companion_art:
    icon_256: null  # 若美工大大已提供，帶入路徑轉交裝配師
    decal:    null
  qa_status:
    alpha_mode_verified: true
    no_box_clipping: true
    light_map_contrast: "pass"
    token_readability: "pass"
    seamless_loop: true
  notes: []
  escalate_to_chief:
    needed: false
    reason: ""
```
