---
name: fvtt-assembly
description: >-
  Foundry VTT (FVTT) assembly workflows for 『FVTT 裝配師』 (fvtt-assembler): Sequencer
  macros, Automated Animations and Token Magic FX trigger configs, Data/特效/ naming
  conventions, custom VFX pack module.json + Sequencer Database registration, and
  in-game test checklists.
---

# FVTT 裝配師：巨集・AA・TMFX・特效包模組工作流

當使用者或 **`總長`（`chief-orchestrator`）** 要求將特效與美術素材裝配進 **Foundry VTT（FVTT）** 時，一律遵循本技能（**預設繁體中文為主**）。

---

## 一、`Data/特效/` 標準目錄與命名規範

```text
Data/特效/
├── <SpellPascalName>/                # 例如 Moonbeam / ConeOfCold
│   ├── <slug>_intro.webm             # 進場（三段式）
│   ├── <slug>_loop.webm              # 無縫循環（persist）
│   ├── <slug>_outro.webm             # 退場消散
│   ├── <slug>_burst.webm             # 即效爆發（單段式）
│   ├── <slug>_icon_256.png           # 256×256 技能圖標（來自美工大大）
│   ├── <slug>_decal.png              # 選配：地面殘留貼花
│   ├── <slug>_macro.js               # Sequencer 測試巨集
│   └── <slug>_preview.webp / .png    # 預覽檢視檔（非必載入）
└── custom-vfx-pack/                  # 選配：打包成可獨立啟用的 FVTT 模組
    ├── module.json
    └── scripts/
        └── register-db.js
```

> **提示**：FVTT 引用相對路徑由 `Data/` 起算，例如 `特效/Moonbeam/moonbeam_loop.webm`。

---

## 二、尺寸與格數換算公式（依據 `vfx_handoff`）

- **圓形範圍（`atLocation` / `persist`）**：
  - D&D 5e 半徑 $r$ 呎 → 直徑格數 $D = (2r) / 5$（例：5 呎半徑 = `2` 格直徑）。
  - 若 `vfx_handoff.specs.active_diameter_ratio` 為 `0.50`，Sequencer `.size()` = `canvas.grid.size * (D / active_diameter_ratio)`（例：5 呎半徑 → `canvas.grid.size * 4`）。
- **錐形範圍（`stretchTo` / `MeasuredTemplate`）**：
  - 60 呎錐形 = `12` 格長；D&D 5e 張角約 `53.1°`（寬 = 長）。
  - 優先使用 `.attachTo(template)` 或 `.atLocation(origin).stretchTo(target, { cacheLocation: true })` 搭配 `vfx_handoff.specs.anchor`（例 `[0.05, 0.5]`）精準對齊施法起點。
- **三段式銜接**：
  - 使用 `.waitUntilFinished(overlap_hint)`（預設 `-100` ms），避免 `intro → loop` 之間出現閃黑斷幀。

---

## 三、Automated Animations（AA v8 / V14）與 Token Magic FX（TMFX）整合

> **AA v8 完整技術參考**：請參閱 [autoanimations-v8.md](./references/autoanimations-v8.md)（涵蓋 `theripper93/autoanimations` v8.0.10、`SCHEMA_VERSION = 5`、V14 `Region` 範本換算、`aura` 格數、`AutorecManager` JSON 匯入匯出、`tidy5e-sheet` / `Activity` 整合）。

- **AA 設定卡**：明確列出 `menu`（`melee` / `range` / `ontoken` / `templatefx` / `aura` / `aefx` / `preset`）、`label`、`primary.video`（`enableCustom: true`, `customPath`）、`scale`/`size`（`aura` 填格數半徑）、`elevation`（`< 1` 自動 `belowTokens`）、`anchor`（錐形如 `"0.05, 0.5"`）、`opacity`、`macro.playWhen`（`"0"` 同步 / `"1"` 等巨集 / `"2"` 僅巨集 / `"3"` 等動畫）與 `sound` 同步延遲；需要批量匯入時直接輸出含 **`"version": 5`** 的 AA JSON 檔。
- **TMFX 濾鏡**：撰寫可安全檢查 `if (globalThis.TokenMagic)` 的 JS 片段（含 `addFilters` 與對應的 `deleteFiltersOnSelected(filterId)`），避免未安裝模組時報錯。
- **常見範例**：寒冰錐撃殺「冰凍雕像」→ 透過 TMFX 組合 `adjustment`（降飽和＋偏冷青）＋ `outline`/`glow` 冰晶描邊＋ `electric`/`fumes` 微弱寒氣。

---

## 四、自訂 FVTT 特效包模組範本（`module.json`＋DB 註冊）

- `module.json` 必備欄位：`id`、`title`、`version`、`compatibility`（確認目標 FVTT 大版本如 v12/v13/v14，未指定時註明讓使用者確認）、`relationships.requires`（`sequencer`）、`esmodules: ["scripts/register-db.js"]`。
- `scripts/register-db.js`：於 `Hooks.once("sequencerReady", () => { Sequencer.Database.registerEntries("custom-vfx", { ... }); })` 註冊所有 `.webm` 路徑，讓巨集與 AA 都能用短鍵（如 `custom-vfx.moonbeam.loop`）呼叫。

---

## 五、必附實機測試清單（每次交付）

- [ ] 檔案路徑正確、F12 主控台無 `404` 或 JS 錯誤
- [ ] 透明背景正常（無黑底、無灰框邊、無方形裁切）
- [ ] 網格對齊與方向正確（圓心／錐尖精準落在起點，格數與規則書相符）
- [ ] 深色地城與亮色地圖上皆清楚可讀，且不遮蔽底下棋子（Token）
- [ ] 三段式 `intro → loop → outro` 銜接順暢、重複施放與解除清除無殘留
- [ ] 若含 AA / TMFX：有防呆檢查，取消／移除後棋子外觀完整復原
- [ ] 檔案體積適合多人連線（建議單支 loop < 1.5 MB）
