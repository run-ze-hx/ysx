# 应用图标设计文档：cover_icon

## 任务概述
为"一世仙"设计应用图标，作为Steam/App商店中玩家的第一视觉触点，需在小尺寸下清晰可辨、具有辨识度。

---

## 一、图标设计描述

### 1.1 基本规格
- **内容**：游戏LOGO + 封面主视觉元素裁剪组合
- **尺寸**：512×512px（主版本）+ 1024×1024px（高清版）
- **格式**：PNG
- **用途**：Steam库图标、移动端App图标、桌面快捷方式、任务栏图标等

### 1.2 设计原则
- **小尺寸可辨识**：在48×48px（Steam库缩略图）/ 64×64px（手机桌面）下仍清晰可辨
- **核心信息优先**：LOGO"一世仙"三字是绝对核心，必须完整呈现
- **风格统一**：与封面主视觉色调一致（青灰+暖金）
- **平台适配**：圆形（iOS）、圆角方形（Android/Steam）、方形（Windows）均需美观

### 1.3 构图方案

#### 核心方案：LOGO居中 + 主视觉模糊裁切背景

**层次结构（由底至顶）：**
1. **背景层**：封面主视觉的中央区域裁切，高度模糊处理（高斯模糊 radius 20-30px），保留色调氛围
   - 裁切区域建议：主视觉画面中上部（仙门光柱区域），保留金色光晕
   - 模糊后形成青灰+金色的抽象渐变背景
2. **装饰层（可选）**：极淡的云雾纹理或山体剪影，不透明度10-20%
3. **LOGO层**："一世仙"LOGO居中放置，占图标面积的50-60%
   - LOGO保持原有配色（墨黑→深青渐变 + 金色描边）
   - LOGO尺寸需适配512×512画布，字高约200-250px
4. **点缀层**：LOGO周围极淡的仙气光晕，呼应封面主视觉的仙门光辉

#### 备选方案：剑+仙门极简图标
- 纯图形化图标（无文字LOGO）
- 中心为一把竖直长剑，剑身穿透云层，剑锋处有金色光点
- 背景为深青色渐变
- 更适合极小尺寸，但品牌辨识度低于方案一

### 1.4 配色方案

| 层次 | 颜色 | 说明 |
|------|------|------|
| **背景主色** | 深青黑 `#0d1b2a` → `#1a3a4a` | 径向渐变，中心略亮 |
| **背景点缀** | 暖金 `#d4a843`，透明度20-30% | 背景层中仙门光晕的残留 |
| **LOGO主色** | 墨黑→深青渐变 | 与cover_logo一致 |
| **LOGO描边** | 暖金 `#d4a843` → `#f0c75e` | 与cover_logo一致 |
| **LOGO发光** | 暖金 `#d4a843`，透明度15-25% | LOGO背后极淡光晕 |

### 1.5 各平台尺寸适配

| 平台 | 要求尺寸 | 圆角/形状 | 注意事项 |
|------|---------|-----------|---------|
| **Steam库** | 231×87（横幅）/ 512×512（大图） | 圆角方形 | 核心信息居中偏左（横幅时） |
| **Steam胶囊** | 616×353 | 圆角 | 不使用此尺寸做图标 |
| **iOS** | 1024×1024 | 自动裁圆 | 安全区域为正中80% |
| **Android** | 512×512 | 自适应图标（圆角/圆形/方形） | 核心内容在中心70%内 |
| **Windows** | 256×256 / 48×48 | 方形 | 48px下需可辨识 |

**安全区域**：所有重要元素（LOGO文字）必须放置在图标中心的70%区域内，避免被平台圆角裁切。

### 1.6 小尺寸可读性测试要点
- **128×128**：LOGO三字可辨认，金色描边可见
- **64×64**：LOGO轮廓清晰，整体色调可辨
- **48×48**：可识别为中文文字+金色装饰的仙侠风格图标

---

## 二、AI生成提示词

### 2.1 背景层提示词

```
Blurred abstract background, deep teal to dark navy gradient, 
faint golden light glow at center, ethereal mist texture, 
Chinese xianxia fantasy atmosphere, 
soft bokeh, subtle mountain silhouette, 
no text, no characters, 
512x512 square format, dark moody, mystical
```

### 2.2 整体图标概念提示词

```
Game app icon design, square format, 
Chinese xianxia fantasy theme, 
dark teal-black gradient background with subtle golden light, 
centered Chinese calligraphy text "一世仙" with golden outline, 
faint ethereal glow behind text, 
clean, recognizable at small sizes, 
professional game icon, app store icon, 
no border, sharp contrast, 
512x512, minimalist but atmospheric
```

### 2.3 ComfyUI / LTX-auto-MV

**正向提示词：**
```
(masterpiece, best quality:1.2), game app icon, square format, 
Chinese xianxia theme, dark teal-black gradient background, 
centered golden-outlined Chinese calligraphy, 
ethereal golden glow, misty atmosphere, 
clean design, high contrast, recognizable, 
professional game icon, 512x512
```

**负向提示词：**
```
blurry, cluttered, busy, low contrast, 
western style, bright colors, multiple elements, 
border, frame, watermark, realistic photo
```

### 2.4 实际制作建议
**推荐方案**：不依赖AI生成完整图标，而是：
1. 从 `cover_main.png` 中央区域裁切 → 高斯模糊 → 作为背景
2. 将 `cover_logo.png` 居中放置于模糊背景上
3. 添加LOGO发光效果（图层样式：外发光，颜色金色，半径15-25px，透明度20%）
4. 导出512×512和1024×1024两个版本
5. 在Photoshop中创建智能对象，方便后续微调

---

## 三、切图与交付标准

### 3.1 交付文件清单

| 文件名 | 规格 | 用途 |
|--------|------|------|
| `cover_icon.png` | 512×512, PNG | 标准应用图标 |
| `cover_icon_1024.png` | 1024×1024, PNG | 高清版本（iOS/宣传用） |
| `cover_icon.psd` | 分层PSD | 可编辑源文件（背景层/LOGO层/特效层分开） |

### 3.2 技术规范
- 色彩空间：sRGB
- 不含Alpha通道（图标通常不透明）
- 文件体积建议：512版本 < 500KB，1024版本 < 1MB

### 3.3 平台导出清单（可选）

| 文件名 | 尺寸 | 平台 |
|--------|------|------|
| `icon_steam_library.png` | 231×87 | Steam库横幅 |
| `icon_ios_1024.png` | 1024×1024 | iOS App Store |
| `icon_android_512.png` | 512×512 | Google Play |
| `icon_windows_256.png` | 256×256 | Windows应用 |
| `icon_windows_48.png` | 48×48 | Windows任务栏 |

---

## 四、MVP简化方案

1. **最低可行**：直接使用 `cover_logo.png`（800×300）居中放置于纯色深青黑背景上，不做模糊背景处理
2. **一键生成**：在Godot引擎中用 `SubViewport` 实时渲染图标（背景TextureRect + LOGO TextureRect + 发光Shader），无需额外美术产出
3. **单尺寸**：只做512×512，其他尺寸由引擎或平台自动缩放

---

## 五、优先级与依赖

- **优先级**：P0
- **前置依赖**：TASK-COV-001（封面主视觉，用于背景裁切）、TASK-COV-002（LOGO，用于居中放置）
- **后续依赖**：TitleScene（窗口图标设置）、Steam发布（商店图标）

---

*文档版本：v1.0*
*编制：美术设计师*