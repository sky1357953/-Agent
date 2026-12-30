---
name: vfx-description
description: >-
  Craft vivid, concrete Chinese VFX narrative descriptions ([特效描述]) for TRPG spells,
  skills, and previews. Use whenever the user asks 『文案』 to write or polish a
  visual/motion effect description for spell cards, rulebooks, handouts, or before
  turning the description into image prompts for 『美工大大』.
---

# 文案：特效描述技能（`[特效描述]`）

當使用者要求「**特效描述**」、潤飾技能畫面文字，或需要把規則卡／概念圖轉寫成有畫面感的中文描述時，使用本技能（**預設繁體中文為主**）。

---

## 一、輸出結構（三段式畫面敘事）

1. **一句話印象（Hook）**：用 1 句精煉文字抓住元素、氣勢與辨識特徵（適合放法術卡摘要或劇本旁白）。
2. **三階段畫面描寫**：
   - **起手／蓄力**：能量如何凝聚、聲音與空氣變化、施法點特徵（呼應材料構材）。
   - **主體／峰值**：形狀、擴散方向、主色與高光、材質質感（火焰／冰稜／雷弧／星輝）與衝擊力。
   - **餘韻／消散**：殘留物（焦痕、薄霜、星塵、餘煙）、如何褪去與帶給目標的視覺感受。
3. **（選填）TRPG 跑團旁白短句**：1–2 句適合 GM 直接在桌上唸出來營造氣氛的實戰演出台詞。

---

## 二、寫作準則

- **用「看得到的細節」取代空泛形容詞**：少用「超帥／震撼／華麗」，改寫成具體形狀、色調層次（亮芯→主色→深外暈）、流向、速度感與材質反光。
- **符合法術環階與規模**：戲法／低環強調輕巧精準；中高環（如五環以上）展現壓迫感、多層氣浪與環境餘韻。
- **對接下游**：若使用者接著要生圖，可直接將此描述無縫銜接 `vfx-2d-prompt` 技能，產出給 **`美工大大`（`art-master`）** 的 `task_handoff` 提示詞包。
- **職責邊界**：僅產出文字描述，不涉及 WebM 渲染參數或 FVTT 巨集程式碼。
