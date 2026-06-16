# 封面主视觉插画设计文档：cover_main

## 任务概述
为"一世仙"设计封面主视觉插画，仙山云海间一人持剑独行，传达孤寂苍茫而坚定的修仙意境。

---

## 一、画面设计描述

### 1.1 基本规格
- **内容**：仙山云海全景插画，含主角持剑背影
- **尺寸**：1920×1080（16:9）
- **格式**：PNG
- **用途**：游戏封面、Steam商店页、宣传素材

### 1.2 构图方案：三分法
- **水平三分**：将画面均分为上中下三等分
  - **上方1/3（远景层）**：仙山轮廓、云海翻涌、天际线处一道金光（仙门）
  - **中间1/3（中景层）**：山间蜿蜒石径、雾气缭绕、松柏剪影
  - **下方1/3（近景层）**：主角背影居中偏右，衣袍猎猎，右手持长剑，面朝远方仙门
- **垂直引导线**：主角与远方仙门形成对角线引导（从右下到左上），暗示漫长修仙路

### 1.3 视觉层次详解

#### 远景层（最远）
| 元素 | 描述 |
|------|------|
| **仙山** | 3-5座山峰错落，最高峰位于画面左侧偏上，山体用淡墨勾勒轮廓，山腹隐没于云海 |
| **云海** | 占据远景层2/3面积，厚重的云层如海浪般翻涌，用多层叠加营造纵深 |
| **仙门** | 天际线正中偏左，一道竖直的金色光柱穿透云层，隐约可见门形轮廓——代表"仙门" |
| **天色** | 从画面顶部深靛蓝 `#0d1b2a` 渐变至地平线处淡青灰 `#a8b5c2`，形成黎明天际感 |

#### 中景层
| 元素 | 描述 |
|------|------|
| **山间石径** | 从画面右下向左上蜿蜒延伸，消失于雾中，石径宽约2-3px（在1080p下），暗示路途遥远 |
| **雾气** | 多层半透明白色/淡青色雾带，在山体间流动，营造"山在虚无缥缈间"的氛围 |
| **松柏** | 石径两侧点缀3-5棵苍松，墨色剪影，形态遒劲，增加画面层次和生命力 |
| **飞鸟** | 远处2-3只飞鸟（极小，白色剪影），从仙门方向飞来，增添生气 |

#### 近景层
| 元素 | 描述 |
|------|------|
| **主角** | 背影，身形修长偏瘦。穿着深青色道袍，衣袍下摆被山风吹起向左飘动。右手持长剑，剑身斜指地面。黑发束起，发带随风飘动。 |
| **主角位置** | 画面右侧约1/3处，垂直方向在下方1/3线上方，约占画面高度15-20% |
| **主角尺寸** | 身高约占画面高度的12-15%（在1080p下约130-160px），强调渺小与苍茫的对比 |
| **脚下** | 站在石径边缘，左侧是万丈深渊（隐约可见云海深处），右侧是山体 |

### 1.4 色彩情绪板

| 区域 | 主色 | 辅色 | 点缀色 | 情绪 |
|------|------|------|--------|------|
| **天空** | 深靛蓝 `#0d1b2a` | 青灰 `#4a5568` | 淡金 `#d4a843`（仙门光） | 深邃、神秘 |
| **云海** | 灰白 `#c8d6e5` | 淡青 `#a8d8ea` | 金色 `#f0c75e`（受光面） | 空灵、飘渺 |
| **山体** | 墨色 `#1a1a2e` | 青灰 `#5a6c7d` | — | 稳重、古老 |
| **石径** | 灰褐 `#4a4038` | 暖灰 `#7a7068` | — | 朴实、漫长 |
| **主角** | 深青 `#1a3a4a` | 墨黑 `#0d0d0d` | 淡金 `#d4a843`（剑锋反光） | 孤独、坚定 |
| **松柏** | 墨色 `#1a2a1a` | 深绿 `#2d4a2d` | — | 生命、顽强 |

### 1.5 光影设计
- **光源方向**：画面左上方（仙门方向），黎明前最后一缕光
- **光影特征**：
  - 云海顶部受光面呈暖金色，底部为冷青色阴影
  - 山体左侧受光（淡金高光边），右侧为深色阴影面
  - 主角背影右肩和剑锋有微弱金色高光（从仙门方向照射而来）
  - 整体明暗对比：暗部占70%，亮部占30%，形成剪影般的大气感
- **大气透视**：越远越淡、越蓝灰，近处对比度更高

### 1.6 特效建议（引擎层可实现）
- **云海流动**：多张云层素材UV滚动，速度0.5-1px/帧，方向从右向左
- **仙门微光**：金色光柱脉动，透明度在40%-70%间正弦波动，周期3秒
- **衣袍飘动**：顶点动画或帧动画，周期2-3秒
- **飞鸟**：简单精灵动画，从仙门方向缓慢飞向画面外
- **雾气**：alpha遮罩UV偏移动画

---

## 二、AI生成提示词

### 2.1 整体画面提示词（Midjourney / DALL-E）

```
Epic Chinese xianxia fantasy landscape, a lone swordsman standing on a narrow mountain path, 
viewed from behind, facing distant immortal gates in the clouds, 
towering misty mountains shrouded in sea of clouds, 
winding stone path disappearing into fog, 
ancient pine trees clinging to cliffs, 
dawn sky gradient from deep indigo to pale cyan, 
a vertical beam of golden light piercing through clouds at the horizon — the immortal gate, 
2-3 distant white birds flying from the gate, 
cold cyan-gray color palette with warm golden accents, 
dramatic lighting from upper left, silhouette of swordsman in dark teal robes, 
sword reflecting faint golden light, robes billowing in mountain wind, 
ink wash painting style blended with gongbi fine brushwork, 
atmospheric perspective, deep and vast, lonely yet determined, 
traditional Chinese fantasy, masterpiece, highly detailed, 
16:9 aspect ratio, cinematic composition, rule of thirds
```

### 2.2 远景层单独提示词（用于分层生成）

```
Distant Chinese immortal mountains in sea of clouds, multiple peaks of varying heights, 
thick cloud layers like ocean waves, a vertical beam of golden light at the horizon forming a gate shape, 
dawn sky deep indigo to pale cyan gradient, 
ink wash painting, atmospheric perspective, 
mystical ethereal atmosphere, 
no characters, landscape only, 
8k detail, cinematic lighting, cold cyan gray with golden accent
```

### 2.3 主角背影提示词（用于分层生成）

```
Lone swordsman seen from behind, standing on mountain path edge, 
slender figure in dark teal daoist robes, black hair tied up with flowing ribbon, 
right hand holding a long sword pointing downward, robes billowing in wind, 
faint golden light on right shoulder and sword blade from distant light source, 
left side is a deep abyss, 
Chinese xianxia style, ink wash + gongbi hybrid, 
isolated character on transparent or neutral background, 
detailed fabric texture, atmospheric
```

### 2.4 ComfyUI / LTX-auto-MV 工作流

**正向提示词：**
```
(masterpiece, best quality:1.2), epic Chinese xianxia fantasy landscape painting, 
lone swordsman back view on narrow mountain path, facing distant immortal gate, 
towering misty peaks, vast sea of clouds, winding stone path, 
ancient pine trees, 2-3 white birds, dawn sky, 
cold cyan-gray palette, warm golden light beam, 
ink wash + gongbi style, atmospheric perspective, 
dramatic lighting from upper left, 70% shadow 30% highlight, 
lonely, determined, vast, ethereal, 
1920x1080, rule of thirds composition
```

**负向提示词：**
```
low quality, blurry, modern buildings, western fantasy, 
bright saturated colors, character face visible, text, watermark, 
flat lighting, cartoon style, anime style, 
crowded, noisy, warm color palette dominant
```

**推荐参数：**
- 模型：SDXL / 国风风景专用模型（如GhostMix、国风3）
- 采样器：DPM++ 2M Karras
- CFG Scale：7-8
- 步数：35-50
- 尺寸：1344×768（SDXL最佳比）→ 后期放大至1920×1080
- Hires upscale：4x-UltraSharp / R-ESRGAN 4x+
- Denoising strength：0.35-0.45（二阶段）

### 2.5 分层生成策略
建议将画面分为3层独立生成，后期合成：
1. **背景层**（远景+中景）：无人物的纯风景
2. **人物层**（主角背影）：透明底或中性背景
3. **特效层**（云雾流动、仙门光柱）：引擎实时渲染或视频素材

合成时注意：
- 人物层叠加模式：Normal，边缘需精细蒙版
- 色调统一：所有层需在后期调色中统一到青灰+暖金色调

---

## 三、切图与交付标准

### 3.1 交付文件清单

| 文件名 | 规格 | 用途 |
|--------|------|------|
| `cover_main.png` | 1920×1080, PNG | 封面主视觉最终合成图 |
| `cover_main_bg.psd` | 分层PSD | 可编辑源文件（远景层/中景层/人物层/特效层分开） |
| `cover_main_4k.png` | 3840×2160, PNG（可选） | 4K版本用于高分辨率宣传 |

### 3.2 技术规范
- 色彩空间：sRGB
- 位深：8bit（最终交付），创作阶段可用16bit
- 文件体积建议：< 5MB（PNG压缩）
- 如交付PSD，保留所有图层和蒙版

### 3.3 与LOGO/Slogan叠加规范
- LOGO位置：画面上部25%处，水平居中
- Slogan位置：LOGO下方，距LOGO底部约30-50px
- 确保LOGO和Slogan叠加区域的背景不会过亮或过暗，保持可读性

---

## 四、MVP简化方案

1. **最低可行**：单张AI生成全景图（不分层），直接叠加LOGO和Slogan
2. **简化构图**：减少中景细节（石径/松柏/飞鸟），聚焦"人物+仙山+云海"三要素
3. **简化特效**：云海流动和仙门光柱在引擎层实现，美术只交付静态底图
4. **AI生成策略**：使用单次生成+局部重绘（inpainting）优化人物区域，而非分层合成

---

## 五、设计参考关键词

- **氛围参考**：《鬼谷八荒》封面、《鬼刀》云海场景、《原神》璃月仙山
- **构图参考**：中国传统山水画"高远法"构图+摄影三分法
- **色彩参考**：青绿山水色调+宋代水墨的墨色层次
- **情绪参考**：孤舟蓑笠翁式的独行者意境

---

## 六、优先级与依赖

- **优先级**：P0（最高）
- **前置依赖**：无
- **后续依赖**：cover_icon（图标需裁剪主视觉）、cover_steam_*（Steam素材基于主视觉）、TitleScene（标题场景背景）

---

*文档版本：v1.0*
*编制：美术设计师*