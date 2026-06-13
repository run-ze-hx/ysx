# 游戏LOGO设计文档：cover_logo

## 任务概述
为"一世仙"设计游戏LOGO，中文三字古风书法体，笔画间隐含剑意与仙气。

---

## 一、LOGO设计描述

### 1.1 基本规格
- **内容**：「一世仙」三个中文字
- **尺寸**：800×300px
- **格式**：PNG透明底
- **用途**：叠加于封面主视觉（cover_main）之上，用于游戏启动画面、宣传图、Steam商店页等

### 1.2 字体风格
- **字体类型**：古风行书/草书融合体
- **笔触特征**：
  - 起笔如剑锋出鞘，凌厉而干脆
  - 行笔带飞白效果，暗示速度与力量
  - 收笔处有轻微回钩，似剑意回旋
  - 部分笔画末端渐化为云烟/仙气纹理
- **整体气质**：刚柔并济——"一"与"世"偏刚，"仙"字偏柔，形成视觉节奏

### 1.3 配色方案

| 层次 | 颜色 | 说明 |
|------|------|------|
| **主色** | 墨黑 `#1a1a2e` → 深青 `#0d1b2a` | 字体主体渐变，从左到右由墨色过渡为深青色 |
| **描边色** | 暖金 `#d4a843` → 亮金 `#f0c75e` | 笔画外轮廓细描边，1-2px，营造金光效果 |
| **点缀色** | 冰蓝 `#a8d8ea` | "仙"字"人"旁顶部和底部有极淡的冰蓝光晕，暗示仙气 |
| **环境色（背景叠加用）** | — | LOGO需支持不同背景叠加，主视觉偏暗时LOGO用金色描边+主体深色；浅色背景时反转 |

### 1.4 三个字的细节设计

| 字 | 设计要点 |
|----|----------|
| **一** | 横画极长，贯穿整个LOGO宽度的约60%，如地平线/剑横。起笔处有轻微剑格般的顿挫感。 |
| **世** | "卅"形结构，竖画笔直如剑脊，横画带弧度如云纹。"世"字整体居中，是三字中最稳的一个。 |
| **仙** | 左"人"旁飘逸，撇画如仙人衣袂飘飞；右"山"字稳重。整体左轻右重，呼应"人山合一"的修仙意象。"山"字中间一竖笔直挺拔如剑。 |

### 1.5 金光描边效果
- 描边宽度：1.5px（外描边）
- 颜色：`#d4a843` → `#f0c75e` 渐变（从左上到右下）
- 不透明度：80%（半透明叠加时效果更佳）
- 可选效果：描边边缘有极微弱的发光（glow），半径3-5px，颜色同金色但透明度降至20%

### 1.6 仙气效果
- 位置："仙"字周围，尤其是"人"旁上方和"山"字顶部
- 表现：极淡的冰蓝色/白色云雾纹理，从笔画末端自然延伸
- 不透明度：15-25%
- 效果：似有似无的仙气萦绕感

---

## 二、AI生成提示词

### 2.1 Midjourney / DALL-E 提示词（用于概念参考）

```
Chinese calligraphy logo design, three characters "一世仙" (Yi Shi Xian), 
style: traditional Chinese xingkai calligraphy mixed with grass script, 
ink brush strokes with sharp sword-like strokes, 
golden thin outline border on the characters, 
faint ice-blue mist aura around the characters, 
ink black to dark teal gradient, 
golden accent strokes, 
transparent background, 
isolated text design, 
elegant, mystical, immortal, 
traditional Chinese fantasy xianxia game logo, 
high detail, sharp edges, artistic calligraphy,
800x300 aspect ratio, centered composition
```

### 2.2 ComfyUI / LTX-auto-MV 工作流建议

**正向提示词：**
```
(masterpiece, best quality:1.2), Chinese calligraphy text logo, 
three Chinese characters "一世仙", xingkai grass script style, 
sharp brush strokes resembling sword energy, 
golden thin outline (1.5px), faint cyan aura around text, 
ink black to dark teal color gradient, 
transparent background, game logo design, xianxia theme, 
 mystical immortal energy, high contrast, clean edges
```

**负向提示词：**
```
blurry, low quality, western style, modern font, 
sans-serif, thick border, background clutter, 
watermark, signature, multiple lines of text
```

**推荐参数：**
- 模型：SDXL / 文字渲染专用模型
- 采样器：DPM++ 2M Karras
- CFG Scale：7-9
- 步数：30-40
- 尺寸：800×300

---

## 三、切图与交付标准

### 3.1 交付文件清单

| 文件名 | 规格 | 用途 |
|--------|------|------|
| `cover_logo.png` | 800×300, PNG透明底 | 主LOGO，用于封面叠加 |
| `cover_logo_2x.png` | 1600×600, PNG透明底 | 2倍图，用于高分辨率场景 |
| `cover_logo_white.png` | 800×300, PNG透明底, 白色版本 | 用于深色背景 |
| `cover_logo_dark.png` | 800×300, PNG透明底, 金色+墨黑版本 | 用于浅色背景 |

### 3.2 技术规范
- 色彩空间：sRGB
- 透明度：Alpha通道，边缘抗锯齿
- 无嵌入ICC配置文件
- 文件体积建议：< 200KB（PNG压缩）

### 3.3 叠加使用规范
- 在封面主视觉（cover_main）上叠加时，LOGO置于画面中上部，距顶部约20-25%位置
- 建议混合模式：Normal 或 Screen
- 建议不透明度：90-100%
- 如主视觉有强光影，LOGO可适当降低不透明度至70-80%

---

## 四、MVP简化方案

如果时间紧张，可采用以下简化：
1. **最低可行**：纯墨色书法体 + 金色描边，不含仙气光晕效果
2. **字体替代**：使用开源书法字体（如「思源宋体」「方正清刻本悦宋」）进行手绘微调
3. **仙气效果**：可后续通过引擎后期处理（发光/模糊shader）实现，不需要在美术阶段完成

---

## 五、优先级与依赖

- **优先级**：P0（最高）
- **前置依赖**：无
- **后续依赖**：cover_main（封面主视觉，需与LOGO协调构图）、cover_slogan（Slogan需与LOGO在画面中协调排列）

---

*文档版本：v1.0*
*编制：美术设计师*
