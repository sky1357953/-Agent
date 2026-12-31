---
name: vfx-2d-prompt
description: >-
  Prompt-writing templates and handoff standards for 『文案』 (copywriter, inside
  plugin vfx-2d-helper, formerly 『2D小特』). Only crafts structured image/edit/concept
  prompts (VFX concepts, portraits, 256x256 icons, top-down battlemaps) and hands them
  directly to 『美工大大』 (art-master) to generate images. Does NOT produce animated
  VFX rendering specs or WebM parameters.
---

# 文案：提示詞撰寫與交接『美工大大』工作流

當使用者呼叫「**文案**」或需要撰寫／修改生圖與改圖提示詞時，一律遵循本技能（**預設繁體中文為主**）。
> **職責原則**：`文案` **只負責從文字需求寫提示詞，完成後交接給 `art-master`（美工大大）生成圖片**；若需求是「把既有圖片反推成 AI 生圖提示詞／抽離畫風 DNA」，請交由同組 **`圖片分析師`（`image-analyst`）**；動態特效製作（WebM／時間軸／渲染參數／粒子週期）請交回 `總長`（`chief-orchestrator`）轉派 `2D小特`（`vfx-2d-artist`）。

---

## 一、標準提示詞輸出架構

### 1. 任務摘要卡
- **作品名稱**：`中文名（English_Name）`
- **資產類型**：特效概念圖 ｜ 角色立繪 ｜ 立繪修改差分 ｜ 技能圖標（固定 `256×256`） ｜ 俯視戰鬥地圖
- **風格鎖定**：星月奧術 ｜ 炎獄爆裂 ｜ 神聖金耀 ｜ 幽魂深淵 ｜ 霜寒冰晶 ｜ 自訂
- **構圖與視角**：明確指定視角（如正俯視 Top-down／半身正面／置中單焦點）、方向（如錐形／彈道**由左向右**）與四周安全留白

### 2. 四階色票（供提示詞精準描述與美工對比檢查）
- **高光核心（Core）**：尖銳亮點、內芯與反光邊緣
- **中調主色（Mid）**：主體色塊與主要視覺識別
- **外暈深色（Glow）**：外圍氛圍與漸層過渡
- **深色襯底（Backing）**：壓於主線條與邊緣下方，確保亮／暗背景皆清晰不洗白

### 3. 主提示詞與負面排除
- **正向提示詞（中文為主，必要時附簡短英文關鍵詞）**：依「**視角構圖 → 主體結構 → 材質與光影層次 → 四階配色 → 背景與安全邊距**」順序寫成可直接使用的一段話。
- **負面排除（Negative）**：排除文字、浮水印、多餘人物／雙手、方形硬切邊、過曝死白霧團、錯誤透視、模糊雜訊。
- **（選填）A/B 多方案變體**：方向尚未定案時，提供 2–3 組差異明確的提示詞方向（如「元素衝擊版 vs 幾何法陣版」）。

### 4. 交接給『美工大大』的 `task_handoff` 提示詞包

```yaml
task_handoff:
  packet_id: "<專案-流水號>"
  project_name: "<中文名（English_Name）>"
  stage: "prompt_ready"
  source_agent: "copywriter"
  target_agent: "art-master"
  asset_type: "vfx_concept | portrait | portrait_edit | icon_256 | battlemap"
  style_lock: "<風格標籤>"
  layout:
    view: "<正俯視 / 半身 / 全身 / 置中單焦點>"
    direction: "<如：水平向右 +X>"
    suggested_size: "<技能圖標固定 256x256；其他依用途建議>"
    edge_policy: "四周預留安全邊距，禁止方形硬切邊"
  palette:
    core:    { hex: "#...", rgb: [...] }
    mid:     { hex: "#...", rgb: [...] }
    glow:    { hex: "#...", rgb: [...] }
    backing: { hex: "#...", rgb: [...] }
  prompts:
    positive_zh: "<完整中文正向提示詞>"
    negative_zh: "<負面排除清單>"
    variants:    []  # 選填：A / B 多方案差異句
  constraints:
    - "<必須遵守的構圖與保留條件>"
  escalate_to_chief:
    needed: false
    reason: ""
```

---

## 二、口語回饋 → 改圖提示詞速查表

| 使用者回饋 | 轉譯成給『美工大大』的精準改圖指令 |
| :--- | :--- |
| 「顏色太淡／融進背景」 | 提高主色飽和度與深色外暈佔比，於主線條／法陣下方加入深色半透明襯底，提升對比 |
| 「法陣／線條不明顯」 | 加粗主環與幾何紋樣線條、強化亮白內芯與深藍底襯反差，減少霧氣覆蓋 |
| 「中間太白／擋到東西」 | 降低中心濃霧密度，保留半透明中心讓底圖與格線清晰透出，改以細銳亮線表現能量 |
| 「邊緣被方框切掉」 | 縮小主體佔比並於四周保留充足空白，外暈採圓形／弧形柔和淡出 |
| 「只想改顏色／換裝備，別改構圖」 | 明確標記「嚴格保留原圖構圖、臉型／輪廓與光向，僅替換指定物件與配色」 |
| 「看起來太花、太雜」 | 保留 1 個主視覺焦點與最多 2 個輔助層，減少細碎刻度與過多粒子 |

---

## 三、常用風格詞庫（系列一致性鎖定）

- **星月奧術（Astral Moon）**：珍珠白高光、冰銀藍中調、寶藍外暈、深靛藍襯底；雙環、新月、幾何星紋、四芒星芒。
- **炎獄爆裂（Pyro Burst）**：熾白核心、明橙火舌、赤紅餘燼、焦褐煙霧襯底；裂隙衝擊環、飛濺火星。
- **神聖金耀（Radiant Gold）**：聖白亮芯、暖金主光、琥珀外暈、深古銅襯底；對稱聖環、羽狀光束、十字星輝。
- **幽魂深淵（Eldritch Void）**：蒼青高光、魅紫主色、暗靛煙霧、墨黑邊襯；扭曲符文帶、捲鬚霧氣。
- **霜寒冰晶（Frost Arcane）**：霜白尖鋒 `#F4FBFF`、冰青主色 `#6FD3F5`、群青外暈 `#1E5CA8`、深靛襯底 `#0B1F3A`；六角雪花幾何、銳利冰棱。
