# 一世仙 · 游戏封面与攻击特效 · AI生成提示词汇总

> **版本**：v1.0 | **日期**：2026-06-17 | **作者**：美术设计师
> **用途**：汇总所有可直接用于 AI 绘图工具（ComfyUI/Midjourney/Stable Diffusion）的提示词，方便批量生成高质量资产

---

## 一、封面资产 AI 提示词

### 1.1 封面主视觉 (cover_main)

#### ComfyUI / SDXL 完整提示词

**正向提示词：**
```
(masterpiece, best quality:1.2), epic Chinese xianxia fantasy landscape painting,
lone swordsman back view on narrow mountain path, facing distant immortal gate,
towering misty peaks, vast sea of clouds, winding stone path disappearing into fog,
ancient pine trees clinging to cliff edges,
2-3 distant white birds flying from the gate direction,
dawn sky gradient from deep indigo #0d1b2a to pale cyan #a8b8c2,
a vertical beam of golden light piercing through clouds at the horizon forming a gate shape,
cold cyan-gray color palette with warm golden accents,
ink wash painting style blended with gongbi fine brushwork,
atmospheric perspective, dramatic lighting from upper left,
70 percent shadow 30 percent highlight,
lonely determined vast ethereal atmosphere,
1920x1080, rule of thirds composition, cinematic
```

**负向提示词：**
```
low quality, blurry, modern buildings, western fantasy, bright saturated colors,
character face visible, text, watermark, flat lighting, cartoon style, anime style,
crowded, noisy, warm color palette dominant, low resolution, jpeg artifacts
```

**推荐参数：**
- 模型：SDXL Base 1.0 + 国风LoRA（如 ChineseInkPainting LoRA）
- 采样器：DPM++ 2M Karras
- CFG Scale：7-8
- 步数：35-50
- 尺寸：1344×768（SDXL最佳比）→ 后期放大至 1920×1080
- Hires upscale：4x-UltraSharp
- Denoising strength：0.35-0.45

#### Midjourney 提示词
```
/imagine prompt: Epic Chinese xianxia fantasy landscape painting, a lone swordsman standing on a narrow mountain path viewed from behind, facing distant immortal gates in the clouds, towering misty mountains shrouded in sea of clouds, winding stone path disappearing into fog, ancient pine trees, dawn sky gradient from deep indigo to pale cyan, a vertical beam of golden light piercing through clouds, cold cyan-gray palette with warm golden accents, ink wash + gongbi hybrid style, atmospheric perspective, 70% shadow 30% highlight, lonely yet determined, --ar 16:9 --s 750 --q 2 --v 6.1
```

#### 分层生成策略
1. **背景层**（远景+中景，无人物）→ 用 inpainting 或独立生成
2. **人物层**（主角背影，透明/中性背景）→ 独立生成
3. **合成**：Photoshop 合成，统一色调至 青灰+暖金

---

### 1.2 封面 LOGO (cover_logo)

> ⚠️ LOGO 建议使用手写书法/矢量绘制，AI 对中文字符渲染控制有限

**概念参考提示词：**
```
Chinese calligraphy logo, three characters "一世仙", 
xingkai grass script style, sharp brush strokes resembling sword energy,
golden thin outline 1.5px, faint cyan aura around text,
ink black to dark teal gradient, transparent background,
game logo design, xianxia theme, mystical immortal energy,
800x300
```

**推荐方案**：使用 SVG 矢量（已有 `art/cover/cover_logo.svg`）或委托书法师手写后扫描矢量化

---

### 1.3 封面图标 (cover_icon)

**概念提示词：**
```
Game app icon, Chinese xianxia fantasy theme,
dark teal-black gradient background with subtle golden light,
centered golden-outlined Chinese calligraphy, ethereal golden glow,
misty atmosphere, clean design, high contrast, recognizable at small sizes,
professional game icon, 512x512, square format
```

**推荐方案**：已有方案更优 — 从 cover_main 裁切模糊背景 + 叠加 cover_logo，无需 AI 生成

---

## 二、攻击特效 AI 提示词

### 2.1 火属性命中 (hit_fire)

**正向提示词：**
```
(masterpiece, best quality:1.2), fire impact explosion VFX sprite frame,
radial fire burst, white-hot center expanding to orange-red flame ring,
flying ember particles scattering outward along radial paths,
dark black transparent background, no scene details,
game visual effect, Chinese ink wash aesthetic, muted tones with vivid fire accents,
256x256, single frame
```

**负向提示词：**
```
character, face, body, text, watermark, background detail, landscape,
complex scene, modern, western fantasy, 3D render, photograph
```

### 2.2 冰属性命中 (hit_ice)

**正向提示词：**
```
(masterpiece, best quality:1.2), ice crystal impact VFX sprite frame,
blue-white frost burst, sharp ice shards shattering and scattering outward,
snowflake particles and ice mist, cold ethereal atmosphere,
dark black transparent background, no scene details,
game visual effect, Chinese ink wash aesthetic, muted tones with vivid ice accents,
256x256, single frame
```

### 2.3 雷属性命中 (hit_lightning)

**正向提示词：**
```
(masterpiece, best quality:1.2), lightning strike impact VFX sprite frame,
purple electric arcs radiating from center, branching lightning bolts,
bright white-purple flash, electric sparks and residual purple glow,
dark black transparent background, no scene details,
game visual effect, Chinese ink wash aesthetic, muted tones with vivid purple accents,
256x256, single frame
```

### 2.4 普通命中 (hit_normal)

**正向提示词：**
```
(masterpiece, best quality:1.2), sword slash impact VFX sprite frame,
diagonal white slash arc from upper-left to lower-right,
bright flash at impact point, small white light particles floating upward,
minimal and clean, dark black transparent background,
game visual effect, Chinese ink wash aesthetic, muted tones,
256x256, single frame
```

### 2.5 护盾获得 (shield_gain)

**正向提示词：**
```
(masterpiece, best quality:1.2), shield gain VFX sprite frame,
blue energy rings expanding outward from center,
three concentric blue circles radiating, soft blue glow at center,
dark black transparent background, no scene details,
game visual effect, xianxia protection magic, Chinese ink wash aesthetic,
256x256, single frame
```

---

## 三、批量生成指南

### 3.1 使用 ComfyUI 批量生成

1. 安装 SDXL + 国风LoRA
2. 配置 batch 参数生成同一特效的多帧
3. 使用 AnimateDiff 或 Frame Interpolation 生成帧序列
4. 导出为 Sprite Sheet（4列排列）

### 3.2 使用 Stable Diffusion WebUI (A1111)

1. 加载 SDXL 模型
2. 添加 LoRA 权重（如 `chineseink:0.8`）
3. 使用 `Batch` 模式批量生成
4. 后期用 Photoshop/GIMP 排列为 Sprite Sheet

### 3.3 使用 Midjourney

1. 使用上方 Midjourney 提示词
2. `--ar 16:9` 生成封面主视觉
3. 放大至最大分辨率
4. 后期裁剪/编辑

---

*文档版本：v1.0*
*编制：美术设计师*
