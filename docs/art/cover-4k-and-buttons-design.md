# 一世仙 · 超清4K修仙风格游戏封面 + 精美按钮美术资产设计文档

> **版本**：v2.0 | **日期**：2026-06-17 | **作者**：美术设计师
> **任务来源**：ISSUE #3
> **需求**：超清4K，修仙风格，超现实质量的封面主视觉 + 一套配套游戏按钮美术资产

---

## 一、封面主视觉 (cover_main_4k)

### 1.1 设计描述

**画面主题**：仙山云海之巅，一人持剑独立，面朝远方天门金光，衣袍猎猎。天地苍茫，仙气氤氲，传达孤寂、坚定、超脱凡尘的修仙意境。

**构图**：三分法 + 对角线引导
- 远景（上1/3）：层叠仙山、翻涌云海、天际线金光仙门
- 中景（中1/3）：蜿蜒石径、雾气缭绕、苍松剪影
- 近景（下1/3）：主角背影，深青道袍，右手持剑，衣袍随风飘动

**色调**：青墨冷色主调 + 暖金点缀
- 天空：深靛蓝 `#0d1b2a` → 淡青灰 `#a8b5c2`
- 云海：灰白 `#c8d6e5` → 淡青 `#a8d8ea` → 金光面 `#f0c75e`
- 山体：墨色 `#1a1a2e` → 青灰 `#5a6c7d`
- 主角：深青 `#1a3a4a` + 墨黑 + 剑锋淡金高光

**光影**：左上方仙门方向光源，70%暗部 / 30%亮部，大气透视

**超现实质量要素**：
- 极致细节的水墨晕染纹理
- 金箔质感的光效点缀
- 宣纸/绢帛底纹质感
- 云雾的多层景深渲染
- 仙门金光的光柱散射效果

### 1.2 技术规格
- **尺寸**：3840×2160 (4K UHD)
- **格式**：PNG
- **色彩空间**：sRGB
- **用途**：游戏封面、Steam商店页、宣传素材、高分辨率展示

### 1.3 AI生成提示词

**ComfyUI / SDXL 正向提示词**：
```
(masterpiece, best quality, ultra-detailed:1.4), epic Chinese xianxia fantasy landscape painting,
lone swordsman standing on narrow mountain path viewed from behind,
facing distant immortal gate of golden light piercing through clouds,
towering misty peaks layered in atmospheric perspective,
vast sea of clouds rolling like ocean waves,
winding stone path disappearing into mist,
ancient pine trees clinging to cliff edges,
2-3 distant white cranes flying from the gate,
dawn sky gradient from deep indigo to pale cyan,
cold cyan-gray color palette with warm golden accents,
ink wash painting blended with gongbi fine brushwork,
gold foil texture details, rice paper grain,
dramatic lighting from upper left immortal gate,
70 percent shadow 30 percent highlight,
ethereal mystical immortal atmosphere,
lonely determined vast transcendent mood,
traditional Chinese fantasy art,
hyperrealistic quality, surreal detail level,
4K ultra HD resolution, cinematic composition,
rule of thirds, masterpiece painting
```

**负向提示词**：
```
low quality, blurry, modern buildings, western fantasy, bright saturated colors,
character face visible, text, watermark, flat lighting, cartoon style, anime style,
crowded, noisy, warm color palette dominant, low resolution, jpeg artifacts,
3D render, photograph, plastic texture, oversharpened
```

**推荐生成参数**：
- 模型：SDXL Base 1.0
- 采样器：DPM++ 2M Karras
- CFG Scale：8
- 步数：40
- 初始尺寸：1344×768
- 高清放大：4x-UltraSharp / Latent upscale → 3840×2160
- Denoising strength：0.4

---

## 二、游戏按钮美术资产 (UI Button Set)

### 2.1 设计理念

按钮采用**仙侠国风**视觉语言，与封面主视觉一脉相承：
- **主色调**：墨青底 + 玄金边框
- **纹理**：宣纸/绢帛质感底纹 + 水墨晕染
- **装饰**：金色云纹/如意纹角饰
- **状态**：正常 / Hover / Pressed / Disabled 四态

### 2.2 按钮类型清单

| 按钮ID | 用途 | 尺寸 | 文字示例 | 优先级 |
|--------|------|------|---------|--------|
| btn_primary | 主按钮（金色） | 280×70 | 开始修仙 / 进入 | P0 |
| btn_secondary | 次按钮（墨色） | 280×70 | 返回 / 取消 | P0 |
| btn_danger | 危险按钮（红色） | 280×70 | 退出 / 放弃 | P1 |
| btn_small | 小型按钮 | 160×50 | 继续 / 确认 | P0 |
| btn_large | 大型按钮 | 400×80 | 结束回合 / 冲击瓶颈 | P0 |
| btn_icon | 图标按钮 | 60×60 | (无文字) | P1 |

### 2.3 按钮视觉规范

#### 主按钮 (btn_primary) — 金色主操作
- **正常态**：
  - 背景：渐变 `#C8A96E` → `#A07D3E`（金色）
  - 边框：内层金色细线 2px + 外层暗金阴影
  - 角饰：四角金色云纹
  - 文字：`#1A2832` 深墨色，楷体加粗
  - 圆角：8px
- **Hover态**：亮度+15%，外发光 `rgba(200,169,110,0.4)`
- **Pressed态**：亮度-10%，轻微下沉
- **Disabled态**：灰度+60%，透明度0.5

#### 次按钮 (btn_secondary) — 墨色辅助
- **正常态**：
  - 背景：`rgba(42,32,64,0.9)` 暗墨紫
  - 边框：金色细线 1.5px
  - 角饰：四角简化金纹
  - 文字：`#E8D5A3` 淡金色
  - 圆角：8px
- **Hover态**：背景变亮 `rgba(62,48,88,0.95)`
- **Pressed态**：亮度-10%
- **Disabled态**：灰度+50%

#### 危险按钮 (btn_danger) — 红色警告
- **正常态**：
  - 背景：渐变 `#8B2020` → `#DC3545`
  - 边框：暗红细线 2px
  - 文字：`#FFE8E8` 浅红白
  - 圆角：8px
- **Hover态**：亮度+15%，红色外发光
- **Pressed态**：亮度-10%
- **Disabled态**：灰度+50%

### 2.4 AI生成提示词

**按钮底纹（通用）**：
```
Chinese xianxia game UI button texture, dark ink-purple base color,
subtle rice paper grain texture, golden cloud pattern corners,
golden thin border line, ink wash gradient, elegant and mystical,
game interface element, seamless tileable, 8k quality
```

**主按钮（金色）**：
```
Chinese xianxia game UI primary button, golden gradient background,
dark teal text area, ornate golden cloud corner decorations,
golden border with inner glow, rice paper texture overlay,
elegant calligraphy-ready surface, dark ink-purple shadow,
premium game interface button, 8k quality, highly detailed
```

---

## 三、文件交付清单

| 文件名 | 规格 | 用途 |
|--------|------|------|
| `cover_main_4k.png` | 3840×2160 | 4K超清封面主视觉 |
| `btn_primary_normal.png` | 280×70 | 主按钮正常态 |
| `btn_primary_hover.png` | 280×70 | 主按钮悬停态 |
| `btn_primary_pressed.png` | 280×70 | 主按钮按下态 |
| `btn_primary_disabled.png` | 280×70 | 主按钮禁用态 |
| `btn_secondary_normal.png` | 280×70 | 次按钮正常态 |
| `btn_secondary_hover.png` | 280×70 | 次按钮悬停态 |
| `btn_secondary_pressed.png` | 280×70 | 次按钮按下态 |
| `btn_secondary_disabled.png` | 280×70 | 次按钮禁用态 |
| `btn_danger_normal.png` | 280×70 | 危险按钮正常态 |
| `btn_danger_hover.png` | 280×70 | 危险按钮悬停态 |
| `btn_large_normal.png` | 400×80 | 大型按钮正常态 |
| `btn_large_hover.png` | 400×80 | 大型按钮悬停态 |
| `btn_small_normal.png` | 160×50 | 小型按钮正常态 |
| `btn_small_hover.png` | 160×50 | 小型按钮悬停态 |

---

*文档版本：v2.0*
*编制：美术设计师*
