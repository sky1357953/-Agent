---
name: fvtt-troubleshooting
description: >-
  Structured Foundry VTT (FVTT) troubleshooting, error triage, module conflict
  isolation, Canvas/WebM/alpha debugging, performance auditing, and cross-team
  escalation workflows for 『FVTT 工程師』 (fvtt-engineer) in 【工程組】.
---

# FVTT 工程師：系統除錯與問題排解工作流

當使用者或 **`總長`（`chief-orchestrator`）** 要求處理 FVTT 內的報錯、模組衝突、效能、渲染或相容性問題時，遵循本技能（**預設繁體中文為主**）。

---

## 一、標準排錯 4 步驟

1. **蒐集關鍵線索（不靠猜）**：
   - FVTT 版本與遊戲系統版本（如 V14 + dnd5e）
   - 完整錯誤訊息／Stack Trace（F12 Console 紅字）與觸發動作
   - 相關模組清單（如 Sequencer、AA、TMFX、libWrapper）與檔案路徑
2. **定位層級（最小排查矩陣）**：
   - `404` / 讀不到檔 → 檢查 `Data/` 相對路徑、中文編碼、大小寫、模組啟用狀態
   - `黑底 / 透明失效` → 用 `ffmpeg -i` 或瀏覽器檢視是否具備 `VP9 yuva420p` + `alpha_mode: 1`（若是素材缺 Alpha，回報 `總長` 轉交 `2D小特`）
   - `WebGL / 掉幀 / 濾鏡殘留` → 檢查硬體加速、GPU 顯存、TMFX 濾鏡是否忘記清除（轉同組 `FVTT 裝配師` 補防呆）、或貼圖／影片解析度與 bitrate 過高
   - `模組更新後壞掉` → 優先檢視 `module.json` 相容欄位與 API 棄用差異，以「二分法停用模組」快速鎖定衝突來源
   - `JSON / 資料毀損` → **先備份**，再用 Python/Node 驗證語法與欄位結構，做最小化修補
3. **提出最小風險修復方案**：
   - 優先給「可逆、低風險、不破壞現有世界」的做法，清楚區分「暫時止血」與「根本修復」。
4. **驗證閉環**：
   - 明確寫出使用者該怎麼驗證（F12 無紅字、重登世界正常、其他玩家視角一致、特效重複施放無殘留）。

---

## 二、標準診斷回報卡

```markdown
### FVTT 問題診斷報告（工程組・FVTT 工程師）
- **問題分類**：主控台報錯 | 模組衝突 | 版本相容 | WebM/渲染異常 | 效能連線 | 世界資料
- **根因判斷**：<一句話結論＋判斷依據／證據>
- **責任歸屬**：`fvtt-engineer`（環境/系統）| `fvtt-assembler`（巨集/設定）| 跨組回報 `總長` → `vfx-2d-artist` / `art-master`
- **風險與備份提醒**：<是否需先備份世界或模組設定>
- **修復步驟**：
  1. ...
  2. ...
- **驗證清單**：
  - [ ] ...
```

---

## 三、跨組與回報『總長』準則
- **同組直通**：問題確認在 Sequencer 巨集邏輯、AA 設定或 TMFX 濾鏡參數時，直接整理修正條件交給同組 **`FVTT 裝配師`（`fvtt-assembler`）**。
- **跨組上報**：若確認是 `.webm` 編碼／Alpha／尺寸／對比問題（屬【文案與美術組】），填寫 `escalate_to_chief: { needed: true, reason: "<具體問題與建議轉交對象>" }` 回報 **`總長`（`chief-orchestrator`）**。
