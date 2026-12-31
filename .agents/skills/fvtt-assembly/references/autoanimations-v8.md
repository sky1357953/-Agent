# Automated Animations (`theripper93/autoanimations` v8 / FVTT V14) 實戰參考

> **資料來源**：`https://github.com/theripper93/autoanimations`（最新 release `8.0.10` / FVTT V14）與官方 Wiki `https://wiki.theripper93.com/free/autoanimations`。
> **使用者實機環境**：FVTT `V14`、`dnd5e`、`autoanimations 8.0.10`、`sequencer 4.3.2`、`tidy5e-sheet 15.3.0`。

---

## 一、核心架構與依賴
- **必備依賴**：`sequencer`、`socketlib`（`socket: true`），V14 限定（`compatibility: min/verified/max = 14`）。
- **旗標與 Schema 版本**：**`SCHEMA_VERSION = 5`**（存於 `flags.autoanimations`，低於 `5` 的舊版旗標會被**靜默忽略**）。
- **支援設定對象**：`Item`、`ActiveEffect`、以及 **dnd5e 的 `Activity`**（並原生整合 **`tidy5e-sheet`** 標題列按鈕）。
- **全域入口與資料層**：
  - `AutomatedAnimations.AutorecManager`（管理 7 個全域識別菜單）
  - `AutomatedAnimations.playAnimation(sourceToken, item, options = {})`
  - `AutomatedAnimations.openAnimationMenu(doc)` / `showAutorecMenu()`
  - `AutomatedAnimations.refreshDatabase()`
  - `AutomatedAnimations.DataModels`：`{ ENTRY_CLASSES, entryClass, readEntry, validateEntry }`

---

## 二、七大菜單類型（`AUTOREC_MENUS`）

| `menu` 值 | 用途 | 關鍵子選項 |
| :--- | :--- | :--- |
| **`melee`** | 近戰揮擊／武器 | `primary.options.size` |
| **`range`** | 遠程彈道／飛箭（`stretchTo`） | `animationSource`, `isReturning`, `onlyX`, `randomOffset`, `reverse` |
| **`ontoken`** | 目標／施法者原地靜態特效 | `playOn` (`source`/`target`/`default`/`both`), `anchor`, `isRadius`, `persistent` |
| **`templatefx`** | **V14 `Region` 範本特效**（圓／錐／線／方） | `persistType` (`sequencerground`/`attachtemplate`/`overheadtile`/`groundtile`), `anchor`, `scale`, `rotate`, `isMasked`, `removeTemplate`, `aboveTemplate`, `xray` |
| **`aura`** | 跟隨棋子的持續靈光 | `isRadius`（預設 `true`）, `size`（**單位：格數**）, `playOn` (`source`), `breath`, `alpha`, `addTokenWidth` |
| **`aefx`** | Active Effect 狀態觸發 | 子類 `activeEffectType`: `"ontoken"` \| `"aura"` |
| **`preset`** | 進階預設組合 | 子類 `presetType`: `"dualattach"` \| `"proToTemp"` \| `"teleportation"` \| `"thunderwave"` |

> **自訂 `.webm` 路徑格式（必用）**：在 `primary.video`（或 `source`/`secondary`/`target` 的 `video`）設定：
> ```json
> { "enableCustom": true, "customPath": "特效/ConeOfCold/cone_of_cold_burst.webm" }
> ```

---

## 三、V14 `templatefx`（`Region` 範本）關鍵行為（來自 `templateAnimation.js`）
- 讀取 `template.shapes`（支援 `circle`, `rectangle`, `ellipse`, `ring`, `polygon`, `emanation`, `cone`, `line`）。
- **`cone` / `line` 換算公式**：
  - `width = shapeDistance * canvas.dimensions.distancePixels * scale.x`
  - `height = (shapeType === "cone" ? shapeDistance : shape.width * 2 / distancePixels) * distancePixels * scale.y`
  - 預設 `anchor`：`cone`/`line` 為 `{ x: 0, y: 0.5 }`；居中形狀為 `{ x: 0.5, y: 0.5 }`。支援字串格式如 **`"0.05, 0.5"`**。
  - 實戰提醒：**若我們的錐形素材 `active_length_ratio = 0.84`**，把 AA 的 `scale` 設為 **`1.19`**（即 `1 / 0.84`），就能精準貼齊 60 呎錐形！
- **`elevation < 1`** 時會自動呼叫 `.belowTokens(true)`；否則依 `targetLevel` 設 `.onLevels(...)`。
- 若 `Region` 設為牆壁限制或屬 `polygon`/`ring`，會自動 `.mask(template)` 或 `constrainToRegionWalls`。

---

## 四、`aura` 關鍵行為（來自 `aura-attach.js`）
- **`size` 以「格數」為單位（`{ gridUnits: true }`）**：
  - 啟用 `isRadius: true` 時，填**半徑格數**（例：60 呎半徑 = **`12`** 格；若素材外環佔畫布 `0.79`，填 `12 / 0.79 ≈ 15.2`）。
- **`elevation < 1`** → 自動 `.belowTokens(true)`（大型 24×24 靈光必開！）。
- **內建動態**：可開 `breath`（`breathMin`/`breathMax`/`breathDuration`）與 `alpha`（`alphaMin`/`alphaMax`/`alphaDuration`），搭配 `.persist(true, { persistTokenPrototype: true })` 與 `tieToDocuments(handler.item)`。
- **防重複機制**：會自動檢查 `Sequencer.EffectManager.getEffects({ object, origin: handler.itemUuid })`。

---

## 五、Macro 掛載與 `playWhen` 碼（來自 `fields.js` & `Wiki`）
```js
macro: {
  enable: true,
  name: "巨集名稱",
  args: "",
  playWhen: "0" // "0" 同時播放 | "1" 等 Macro 跑完 | "2" 只跑 Macro | "3" 等動畫跑完
}
```
- 傳入參數：`args[0]` 為觸發的 workflow／ChatMessage；`args[1]` 為 AA data payload（含 `sourceToken`, `actor`, `item`, `allTargets` 等）。

---

## 六、全域菜單 JSON 匯入／匯出（`AutorecManager`）
- 頂層必備 **`"version": 5`**（否則 `parseImport` 會報 `olderVersion` / `newerVersion` 拒收！）。
- API：
  - `AutomatedAnimations.AutorecManager.exportMenu()`：匯出 JSON 備份
  - `AutomatedAnimations.AutorecManager.mergeMenus(json, { submitAll: true })`：依 `rinse(label)` 去重後合併（自動重發 16 碼 `id`）
  - `AutomatedAnimations.AutorecManager.overwriteMenus(json, { range: true, ... })`：覆寫指定分類
- 撰寫自訂 JSON 給使用者匯入前，可用 `AutomatedAnimations.DataModels.validateEntry(entry)` 在 FVTT 驗證零錯誤！

---

## 七、Motion / ScreenShake / Tint 內建效果
- **`motion.source`**：`lunge`, `recoil`, `shake`, `flash`, `spin`, `pulse`, `float`, `fade`
- **`motion.target`**：`shake`, `knockback`, `flash`, `spin`, `pulse`, `float`, `fade`（支援 `onlyOnHit: true`）
- **`screenShake`**：`strength`, `duration`, `delay`
- **色調**：`tint`, `tintColor`, `hue (-180~180)`, `contrast`, `saturation`
