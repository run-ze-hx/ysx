# 封面Slogan排版设计文档：cover_slogan

## 任务概述
为"一世仙"封面设计Slogan排版素材，将核心标语以古风书法形式呈现，可叠加于封面主视觉之上。

---

## 一、Slogan设计描述

### 1.1 基本规格
- **文案内容**："此生修，此世尽。一人一剑，一世成仙。"
- **尺寸**：800×200px
- **格式**：PNG透明底
- **用途**：叠加于封面主视觉LOGO下方，用于游戏启动画面、宣传图、Steam商店页等

### 1.2 排版方案

#### 方案A：横排排版（推荐）
- **布局**：两行横排，居中对齐
  - 第一行："此生修，此世尽。"
  - 第二行："一人一剑，一世成仙。"
- **行间距**：字高的30-40%
- **字间距**：字宽的15-20%（略宽松，呼吸感）

#### 方案B：竖排排版（备选）
- **布局**：从右至左竖排，每句一行
  - 右列："此生修，此世尽。"
  - 左列："一人一剑，一世成仙。"
- **列间距**：字宽的80-100%
- **字间距**：字高的10%

### 1.3 字体风格
- **字体类型**：古风行楷/瘦金体
- **与LOGO的关系**：Slogan字体比LOGO小且轻，形成视觉层级差异
- **笔触特征**：
  - 整体比LOGO更柔和、飘逸
  - 笔画末端可有轻微上挑，如仙气袅袅
  - 标点符号（逗号、句号）使用传统中国标点或省略标点以增强古风感
- **推荐字体**：瘦金体风格最佳（笔画纤细、刚劲），其次为行楷

### 1.4 配色方案

| 层次 | 颜色 | 说明 |
|------|------|------|
| **主色** | 淡金白 `#e8dcc8` → `#c8b89a` | 文字主体色，在深色背景上清晰可读，暖色调呼应仙门光辉 |
| **描边色** | 可选 | 如LOGO有金色描边，Slogan可使用更细的同色系描边（0.5-1px），保持统一 |
| **发光色** | 暖金 `#d4a843`，透明度10-15% | 文字背后极淡的金色发光，增强仙气感 |

### 1.5 字号与比例
- **字高**：约36-42px（在800×200画布上）
- **第一行 vs 第二行**：字高相同，保持均衡
- **第二句"一世成仙"**：可选方案——这四个字字号略大（+10-15%）或使用与LOGO相同的墨色，形成首尾呼应的视觉闭环

### 1.6 特殊设计细节
- **"一世成仙"强调**：
  - 方案1：字体颜色与LOGO统一（深墨色+金色描边），形成标题回响
  - 方案2：字间距略微收紧，视觉上更紧凑有力
  - 方案3："仙"字末笔带轻微金光拖尾效果
- **省略标点方案**：完全去掉标点，用空格/字间距代替，更具古风感
  - "此生修　此世尽　一人一剑　一世成仙"

---

## 二、AI生成提示词

### 2.1 Midjourney / DALL-E 提示词（用于字体概念参考）

```
Chinese calligraphy text layout design, two lines of text, 
"此生修，此世尽。" on first line, "一人一剑，一世成仙。" on second line, 
elegant xingkai calligraphy style, slender brush strokes, 
warm off-white color on dark background, 
faint golden glow behind text, 
traditional Chinese fantasy aesthetic, 
centered horizontal layout, generous letter spacing, 
transparent background, isolated text design, 
immortal xianxia atmosphere, poetic, ethereal,
800x200 aspect ratio
```

### 2.2 ComfyUI / LTX-auto-MV 工作流

**正向提示词：**
```
(masterpiece, best quality:1.2), Chinese calligraphy text design, 
two lines centered horizontal layout, 
slender xingkai script style, warm gold-white ink color, 
faint golden glow aura behind text, transparent background, 
xianxia immortal atmosphere, elegant, poetic, 
clean edges, high contrast with transparency, 
800x200 aspect ratio
```

**负向词：**
```
blurry, low quality, thick font, modern sans-serif, 
western calligraphy, colorful, cluttered, watermark, 
background noise, multiple columns
```

**推荐参数：**
- 模型：SDXL / 文字渲染专用模型
- 采样器：DPM++ 2M Karras
- CFG Scale：7-9
- 步数：30-40
- 尺寸：800×200

### 2.3 替代方案：手动排版
由于AI对中文字体的精确渲染控制有限，**推荐实际制作时**：
1. 选择开源书法字体（如「思源宋体」「方正清刻本悦宋」「霞鹜文楷」等）
2. 在Photoshop/Illustrator中手动排版
3. 添加金色描边和发光效果（图层样式）
4. 导出PNG透明底

---

## 三、切图与交付标准

### 3.1 交付文件清单

| 文件名 | 规格 | 用途 |
|--------|------|------|
| `cover_slogan.png` | 800×200, PNG透明底 | Slogan主版本（横排） |
| `cover_slogan_vertical.png` | 400×800, PNG透明底（可选） | 竖排版本 |
| `cover_slogan_2x.png` | 1600×400, PNG透明底（可选） | 2倍高清版 |

### 3.2 技术规范
- 色彩空间：sRGB
- 透明度：Alpha通道，边缘抗锯齿
- 文件体积建议：< 100KB

### 3.3 叠加使用规范
- **位置**：LOGO正下方，间距约LOGO高度的40-60%
- **混合模式**：Normal
- **不透明度**：85-95%（可略低于LOGO，形成层次）
- **在封面主视觉上**：确保Slogan文字不会与主视觉中的人物/山体重要元素重叠

---

## 四、MVP简化方案

1. **最低可行**：使用开源字体直接排版，不做特效（无描边/发光），纯白色文字
2. **省略方案**：只保留"一人一剑，一世成仙"（核心句），省略第一句，降低文案密度
3. **引擎实现**：Slogan不作为图片素材，而在Godot引擎中用RichTextLabel + 动态字体 + typewriter逐字出现效果实现（每字30ms），更灵活且节省美术资源

---

## 五、优先级与依赖

- **优先级**：P0
- **前置依赖**：TASK-COV-002（LOGO设计，需风格协调）
- **后续依赖**：TitleScene（标题场景中Slogan淡入动画）、cover_steam_*（Steam素材中可能需要）

---

*文档版本：v1.0*
*编制：美术设计师*