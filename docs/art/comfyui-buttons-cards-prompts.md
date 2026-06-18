# 一世仙 · Flux 模型按钮 & 卡牌提示词

> **模型**：Flux.1-schnell-fp8（本地 ComfyUI，4步蒸馏版）
> **核心原则**：Flux 使用自然语言描述，不是逗号标签堆砌。描述越像"讲故事"效果越好。
> **不要加**：quality boosters（masterpiece, 8k, best quality 等对 Flux 无效且降低质量）
> **不要用**：hex 色值（#C8A96E 这种在文本中无意义），改用颜色名称描述
> **尺寸**：Flux 中通过 Empty Latent Image 节点设置宽高，不要在提示词里写尺寸

---

## 通用设置

### Flux schnell 采样参数

| 参数 | 推荐值 | 说明 |
|------|--------|------|
| 采样器 | euler | schnell 专用 |
| 调度器 | simple | schnell 专用 |
| Steps | **4** | schnell 是4步蒸馏模型，不要超过8步 |
| CFG | **1.0** | Flux 必须为 1.0 |
| 降噪 | 1.0 | 纯文生图 |

### 关于负向提示词

Flux.1-dev **不需要**负向提示词。如果使用 Flux 的引导蒸馏版本（schnell），更不需要。
如果 ComfyUI 工作流中有负向提示词节点，留空即可。

---

## 一、按钮素材提示词

> **重要提示**：AI 直接生成完整 UI 按钮效果通常不理想。推荐方案是**生成按钮底纹/装饰素材**，然后在 Photoshop 或 Godot 中合成最终按钮（叠加文字、圆角裁剪）。
>
> 下面提供两种方案：方案 A 直接生成完整按钮，方案 B 生成纹理素材（推荐）。

### 方案 A：直接生成完整按钮（可尝试）

#### A1. 主按钮 — 金色主调

**英文提示词**：
```
A rectangular game UI button in Chinese xianxia fantasy style. The button has a warm golden-bronze gradient surface, with subtle antique brass tones at the edges transitioning to brighter gold in the center. The surface has a faint rice paper texture. Small ornamental cloud motifs are engraved in the four corners, drawn in thin gold lines. A delicate golden border outlines the button with a soft inner glow. The overall mood is elegant and premium, like an ancient scroll button. Dark purple-black shadow underneath. The center of the button is left blank and clean, ready for text to be overlaid later. No text, no letters, no characters on the button. Top-down flat view, centered composition, isolated on transparent dark background.
```

**中文提示词**：
```
一个中国仙侠风格的矩形游戏界面按钮。按钮表面呈温暖的古铜金色渐变，边缘为暗古铜色向中心过渡为亮金色。表面有淡淡的宣纸纹理。四角刻有小型云纹装饰，以细金线勾勒。按钮外缘有精致的金色边框，带柔和的内部光晕。整体气质优雅而高级，如同古代卷轴上的按钮。底部有暗紫黑色阴影。按钮中心留白干净，便于后续叠加文字。按钮上没有文字、没有字母、没有字符。俯视平铺视角，居中构图，孤立在透明深色背景上。
```

#### A2. 次按钮 — 墨色主调

**英文提示词**：
```
A rectangular game UI button in Chinese xianxia fantasy style. The button has a deep dark purple-blue surface, like ink mixed with midnight blue. A thin golden border line traces the edge. The four corners have minimal cloud scroll decorations in faint gold. The surface has a subtle rice paper grain texture. The center area is slightly lighter, creating a subtle text panel effect. The overall mood is calm and mysterious. No text, no letters, no characters on the button. Top-down flat view, centered, isolated on transparent dark background.
```

**中文提示词**：
```
一个中国仙侠风格的矩形游戏界面按钮。按钮表面呈深邃的暗紫蓝色，如同墨与午夜蓝混合。边缘有细金色边框线。四角有极简的云纹卷草装饰，呈淡金色。表面有淡淡的宣纸颗粒纹理。中心区域略微偏亮，形成含蓄的文字面板效果。整体气质沉静而神秘。按钮上没有文字、没有字母、没有字符。俯视平铺视角，居中，孤立在透明深色背景上。
```

#### A3. 危险按钮 — 红色主调

**英文提示词**：
```
A rectangular game UI button in Chinese xianxia fantasy style. The button has a deep crimson red gradient surface, darker red at edges transitioning to brighter red in center. A dark red border outlines the button. The surface has a subtle texture like scorched paper. Minimal corner decorations in dark gold. The center is clean and blank, ready for warning text. The mood is urgent and dangerous. No text, no letters, no characters. Top-down flat view, centered, isolated on transparent dark background.
```

**中文提示词**：
```
一个中国仙侠风格的矩形游戏界面按钮。按钮表面呈深红色渐变，边缘暗红向中心亮红过渡。暗红色边框勾边。表面有微妙的焦纸纹理。四角有极简的暗金色装饰。中心干净留白，便于后续叠加警告文字。气质紧迫而危险。按钮上没有文字、没有字母、没有字符。俯视平铺视角，居中，孤立在透明深色背景上。
```

### 方案 B：生成按钮纹理素材（推荐）

> 生成一张大的纹理图（如 1024x1024），然后在 Photoshop/Godot 中裁剪为按钮大小，叠加文字和边框。效果远优于直接生成按钮。

#### B1. 金色按钮纹理底纹

**英文提示词**：
```
A seamless ornamental texture panel in Chinese xianxia style. Warm antique gold background with a subtle gradient from darker brass gold at edges to brighter champagne gold in center. The surface has a faint rice paper grain. Delicate cloud scroll patterns are faintly embossed in the gold surface, visible only as subtle highlights. Thin darker gold border lines frame the panel. The texture is elegant, luxurious but not gaudy. Soft warm lighting from above. Suitable as a game UI button background texture.
```

**中文提示词**：
```
一块中国仙侠风格的无缝装饰纹理面板。温暖的古金色背景，从边缘较暗的铜金色向中心较亮的香槟金渐变。表面有淡淡的宣纸颗粒。精美的云纹卷草图案浅浮雕刻在金色表面，仅以微妙的反光可见。细暗金色线条勾边框。纹理优雅、奢华但不俗艳。上方柔和暖光。适合作为游戏 UI 按钮背景纹理。
```

#### B2. 墨色按钮纹理底纹

**英文提示词**：
```
A seamless ornamental texture panel in Chinese xianxia style. Deep ink-purple background, the color of dark night sky mixed with deep purple ink. A very thin pale gold border line frames the panel. Faint cloud scroll decorations appear as barely visible lighter lines in the corners. The surface has a subtle rice paper grain texture. The overall look is calm, dark, and mysterious, like an ancient scholar's ink stone surface. Soft cool lighting. Suitable as a game UI button background texture.
```

**中文提示词**：
```
一块中国仙侠风格的无缝装饰纹理面板。深邃的墨紫色背景，如同暗夜天空与深紫墨汁混合。极细淡金色线条勾边框。四角有极淡的云纹装饰，仅以隐约可见的浅色线条呈现。表面有微妙的宣纸颗粒纹理。整体气质沉静、幽暗而神秘，如同古代文人的砚台表面。柔和冷光。适合作为游戏 UI 按钮背景纹理。
```

#### B3. 红色按钮纹理底纹

**英文提示词**：
```
A seamless ornamental texture panel in Chinese xianxia style. Deep crimson red background with a subtle gradient from dark blood red at edges to brighter red in center. The surface has a faint scorched paper texture. Minimal dark gold cloud scroll decorations in corners. Thin dark red border line. The mood is dark and foreboding, suitable for a danger or warning button. Soft dramatic lighting. Suitable as a game UI button background texture.
```

**中文提示词**：
```
一块中国仙侠风格的无缝装饰纹理面板。深红色背景，从边缘暗血红向中心亮红微妙渐变。表面有淡淡的焦纸纹理。四角有极简暗金云纹装饰。细暗红边框线。气质阴暗而不祥，适合危险或警告按钮。柔和戏剧性光照。适合作为游戏 UI 按钮背景纹理。
```

#### B4. 按钮边角云纹装饰元素（透明素材）

**英文提示词**：
```
A single decorative golden cloud scroll ornament, Chinese traditional auspicious cloud pattern, drawn in fine golden lines on pure black background. The ornament is small and elegant, suitable as a corner decoration for a game UI button. Intricate but not busy. The gold lines have a slight metallic sheen. Isolated, centered, high contrast against black background for easy masking.
```

**中文提示词**：
```
单个装饰性金色云纹卷草，中国传统祥云纹样，以精细金色线条绘制在纯黑背景上。装饰小巧优雅，适合作为游戏 UI 按钮的边角装饰。精致但不繁杂。金线带有轻微金属光泽。孤立、居中、与黑色背景高对比，便于抠图。
```

### 按钮生成尺寸设置

| 按钮 | 生成尺寸 | 最终裁剪 |
|------|---------|---------|
| 主/次/危险 | 512x256 或 1024x512 | 裁剪为 280x70 |
| 大型 | 768x192 | 裁剪为 400x80 |
| 小型 | 320x128 | 裁剪为 160x50 |
| 纹理底纹 | 1024x1024 | 裁剪使用 |
| 云纹装饰 | 512x512 | 抠图后缩放使用 |

---

## 二、卡牌插画提示词（600x850 竖版）

> 生成尺寸建议设为 768x1024 或 832x1216（Flux 对 2:3 比例效果好），生成后裁剪为 600x850。
>
> 提示词只描述**卡面上半部分的插图区域**，下半部分信息区留暗色底即可，后续用 Godot 叠加文字/边框/费用图标。

### 通用构图说明（每张卡牌都适用）

Flux 提示词结构：`[主体描述] + [动作/状态] + [环境背景] + [色调氛围] + [构图说明]`

构图说明统一加入：
> The illustration occupies the upper two-thirds of a vertical card. The lower third fades into dark, empty space. The overall style is a blend of traditional Chinese ink wash painting and modern fantasy game card art. Rich textures, atmospheric depth, dramatic lighting. The image has a painted illustration quality, not photographic.

中文版本统一加入：
> 插画占据竖版卡面的上三分之二。下三分之一渐变为暗色空白。整体风格是传统中国水墨画与现代幻想游戏卡牌插画的融合。丰富的纹理，大气纵深，戏剧性光照。画面具有绘画插画的质感，而非照片。

---

### 2.1 火球术 fireball — ATTACK/COMMON/火

**英文**：
```
A blazing crimson fireball hovering in darkness, its core white-hot and fading outward through orange to deep dark red flames. Golden runic talisman characters float and orbit slowly around the fireball, glowing faintly. The background is a dark, charred void with faint ash particles drifting. The illustration occupies the upper two-thirds of a vertical card. The lower third fades into dark, empty space. The overall style is a blend of traditional Chinese ink wash painting and modern fantasy game card art. Rich textures, atmospheric depth, dramatic lighting. The image has a painted illustration quality, not photographic.
```

**中文**：
```
一团炽热的赤红火球悬浮在黑暗中，核心呈白热色，向外渐变为橙色再到深暗红色火焰。金色符文篆字缓慢环绕火球漂浮，微微发光。背景是焦黑的虚空，隐约有灰烬粒子飘散。插画占据竖版卡面的上三分之二。下三分之一渐变为暗色空白。整体风格是传统中国水墨画与现代幻想游戏卡牌插画的融合。丰富的纹理，大气纵深，戏剧性光照。画面具有绘画插画的质感，而非照片。
```

### 2.2 金钟罩 jinzhongzhao — DEFEND/COMMON/无

**英文**：
```
A translucent golden bell made of spiritual energy, hovering protectively over a faint silhouette of a seated cultivator. The bell's surface is covered in tiny Sanskrit script runes that glow with warm golden light. Faint misty blue-gray mountains are painted in ink wash style behind the bell. A soft golden aura radiates outward. The mood is serene and protective, Buddhist and mystical. The illustration occupies the upper two-thirds of a vertical card. The lower third fades into dark, empty space. The overall style is a blend of traditional Chinese ink wash painting and modern fantasy game card art. Rich textures, atmospheric depth, dramatic lighting. The image has a painted illustration quality, not photographic.
```

**中文**：
```
一口由灵力凝聚的半透明金色钟罩，保护性地笼罩在一位盘坐修行者的模糊剪影之上。钟面布满微小的梵文符字，散发温暖金光。钟后以水墨风格描绘了朦胧的青灰色山峦。柔和的金色光晕向外辐射。气质宁静而守护，佛家而神秘。插画占据竖版卡面的上三分之二。下三分之一渐变为暗色空白。整体风格是传统中国水墨画与现代幻想游戏卡牌插画的融合。丰富的纹理，大气纵深，戏剧性光照。画面具有绘画插画的质感，而非照片。
```

### 2.3 凝神 ningshen — SPELL/COMMON/无

**英文**：
```
A cultivator sitting in meditation on a stone lotus platform, hands forming a mudra seal. A pillar of clear white-blue spiritual light rises from the crown of the head, reaching upward into darkness. Tiny spirit light particles float upward like fireflies around the meditator. The background is a serene ink wash void with faint mountain silhouettes. The atmosphere is calm, focused, and transcendent. The illustration occupies the upper two-thirds of a vertical card. The lower third fades into dark, empty space. The overall style is a blend of traditional Chinese ink wash painting and modern fantasy game card art. Rich textures, atmospheric depth, dramatic lighting. The image has a painted illustration quality, not photographic.
```

**中文**：
```
一位修行者盘坐在石质莲台上进行冥想，双手结法印。一道清澈的白蓝色灵光柱从头顶升起，直入黑暗深处。微小的灵光粒子如萤火般围绕修行者向上飘浮。背景是宁静的水墨虚空，隐约可见山的轮廓。氛围沉静、专注、超脱。插画占据竖版卡面的上三分之二。下三分之一渐变为暗色空白。整体风格是传统中国水墨画与现代幻想游戏卡牌插画的融合。丰富的纹理，大气纵深，戏剧性光照。画面具有绘画插画的质感，而非照片。
```

### 2.4 突刺 tuci — ATTACK/COMMON/无

**英文**：
```
A concentrated beam of cyan-green spirit sword energy thrusting forward at high speed, tearing through the air and creating visible wind vortex ripples around it. The sword energy is sharp and crystalline, leaving a faint trail. The background is a dark ink wash bamboo forest, with bamboo stalks blurred by motion. The composition is dynamic, conveying forward momentum and piercing force. The illustration occupies the upper two-thirds of a vertical card. The lower third fades into dark, empty space. The overall style is a blend of traditional Chinese ink wash painting and modern fantasy game card art. Rich textures, atmospheric depth, dramatic lighting. The image has a painted illustration quality, not photographic.
```

**中文**：
```
一道凝聚的青绿色灵力剑气高速前刺，撕裂空气并在周围产生可见的风旋涡波纹。剑气锋利而晶莹，留有淡淡的轨迹。背景是暗色水墨竹林，竹干因运动而模糊。构图充满动感，传达前冲之势和穿透之力。插画占据竖版卡面的上三分之二。下三分之一渐变为暗色空白。整体风格是传统中国水墨画与现代幻想游戏卡牌插画的融合。丰富的纹理，大气纵深，戏剧性光照。画面具有绘画插画的质感，而非照片。
```

### 2.5 烈焰闪 lieyanshan — ATTACK/UNCOMMON/火

**英文**：
```
A serpent-shaped dragon made entirely of roaring fire, erupting from a cultivator's open palm. The fire dragon coils and lunges forward, its body transitioning from bright orange flames at the head to deep crimson at the tail. The surrounding air is warped with heat distortion ripples. Embers and sparks scatter. The background is a dark, volcanic red ink wash with faint lava crack textures. The composition is explosive and powerful. The illustration occupies the upper two-thirds of a vertical card. The lower third fades into dark, empty space. The overall style is a blend of traditional Chinese ink wash painting and modern fantasy game card art. Rich textures, atmospheric depth, dramatic lighting. The image has a painted illustration quality, not photographic.
```

**中文**：
```
一条完全由烈焰构成的蛇形火龙，从修行者张开的掌心中喷涌而出。火龙盘旋前冲，身体从龙头的亮橙色火焰过渡到龙尾的深红色。周围空气被热浪扭曲产生波纹。火星和余烬四散。背景是暗色的火山红水墨，隐约可见熔岩裂纹纹理。构图爆裂而充满力量。插画占据竖版卡面的上三分之二。下三分之一渐变为暗色空白。整体风格是传统中国水墨画与现代幻想游戏卡牌插画的融合。丰富的纹理，大气纵深，戏剧性光照。画面具有绘画插画的质感，而非照片。
```

### 2.6 寒冰刺 hanbingci — ATTACK/UNCOMMON/冰

**英文**：
```
Several sharp crystalline ice spikes shooting downward from above, their surfaces refracting cold blue-white light. Frost crystals and tiny snowflakes drift around the spikes. The ice has a translucent, glass-like quality with internal fracture lines catching the light. The background is a deep, dark glacier blue, painted in ink wash style with frost mist. The atmosphere is freezing, sharp, and crystalline. The illustration occupies the upper two-thirds of a vertical card. The lower third fades into dark, empty space. The overall style is a blend of traditional Chinese ink wash painting and modern fantasy game card art. Rich textures, atmospheric depth, dramatic lighting. The image has a painted illustration quality, not photographic.
```

**中文**：
```
数根锋利的晶透冰刺从上方射下，表面折射出寒冷的蓝白色光芒。冰晶和细小雪花在冰刺周围飘浮。冰刺呈半透明的玻璃质感，内部裂纹线折射光线。背景是深邃暗沉的冰川蓝，水墨风格描绘，伴有霜雾。氛围寒冷、锋利、晶透。插画占据竖版卡面的上三分之二。下三分之一渐变为暗色空白。整体风格是传统中国水墨画与现代幻想游戏卡牌插画的融合。丰富的纹理，大气纵深，戏剧性光照。画面具有绘画插画的质感，而非照片。
```

### 2.7 雷霆斩 leitingzhan — ATTACK/UNCOMMON/雷

**英文**：
```
A bolt of purple-white lightning striking down from storm clouds onto a longsword blade held upright. The sword glows with crackling purple electric arcs running along its edge. The scene is illuminated by the lightning flash, creating extreme contrast between the bright strike and the dark stormy sky behind. Mountain peaks emerge faintly from the dark clouds. The energy is violent and electric. The illustration occupies the upper two-thirds of a vertical card. The lower third fades into dark, empty space. The overall style is a blend of traditional Chinese ink wash painting and modern fantasy game card art. Rich textures, atmospheric depth, dramatic lighting. The image has a painted illustration quality, not photographic.
```

**中文**：
```
一道紫白色闪电从暴风云中劈下，击中一把竖直举起的长剑剑刃。剑身闪烁着沿刀刃蔓延的紫色电弧。整个场景被闪电照亮，在明亮的雷击与背后暗沉的暴风天空之间形成强烈对比。山峰从暗云中隐约浮现。能量暴烈而电光四射。插画占据竖版卡面的上三分之二。下三分之一渐变为暗色空白。整体风格是传统中国水墨画与现代幻想游戏卡牌插画的融合。丰富的纹理，大气纵深，戏剧性光照。画面具有绘画插画的质感，而非照片。
```

### 2.8 九幽毒 jiuyoudu — ATTACK/UNCOMMON/毒

**英文**：
```
A swirling mass of dark toxic green mist rising from below, with faint skull-like shapes barely visible within the vapor. An ominous purple glow emanates from deep within the mist. Droplets of dark liquid poison drip and float. The background is a pitch-black underground cave with faint mineral vein patterns. The atmosphere is eerie, poisonous, and unsettling. The illustration occupies the upper two-thirds of a vertical card. The lower third fades into dark, empty space. The overall style is a blend of traditional Chinese ink wash painting and modern fantasy game card art. Rich textures, atmospheric depth, dramatic lighting. The image has a painted illustration quality, not photographic.
```

**中文**：
```
一团翻涌的暗绿色毒雾从下方升起，雾中隐约可见模糊的骷髅形状。不祥的紫色光芒从雾深处散发。暗色液态毒珠滴落飘浮。背景是漆黑的地下洞穴，隐约有矿物纹理。氛围诡谲、剧毒、不安。插画占据竖版卡面的上三分之二。下三分之一渐变为暗色空白。整体风格是传统中国水墨画与现代幻想游戏卡牌插画的融合。丰富的纹理，大气纵深，戏剧性光照。画面具有绘画插画的质感，而非照片。
```

### 2.9 摄魂术 shehunshu — SPELL/UNCOMMON/无

**英文**：
```
A giant disembodied eye floating in a void of pure darkness. The eye's iris is deep purple, and its pupil reflects a ghostly, translucent human figure being pulled inward, as if a soul is being extracted. Thin purple ethereal threads extend outward from the eye in all directions like a web. Faint purple glow pulses around the eye. The atmosphere is hypnotic, eerie, and otherworldly. The illustration occupies the upper two-thirds of a vertical card. The lower third fades into dark, empty space. The overall style is a blend of traditional Chinese ink wash painting and modern fantasy game card art. Rich textures, atmospheric depth, dramatic lighting. The image has a painted illustration quality, not photographic.
```

**中文**：
```
一只巨大的悬浮独眼漂浮在纯黑的虚空中。眼球的虹膜呈深紫色，瞳孔中映出一个幽灵般半透明的人形被向内拉扯，仿佛灵魂正在被抽取。细紫色灵丝从眼球向四面八方延伸如蛛网。微弱的紫色光晕在眼睛周围脉动。氛围催眠、诡异、超凡脱俗。插画占据竖版卡面的上三分之二。下三分之一渐变为暗色空白。整体风格是传统中国水墨画与现代幻想游戏卡牌插画的融合。丰富的纹理，大气纵深，戏剧性光照。画面具有绘画插画的质感，而非照片。
```

### 2.10 玄武盾 xuanwudun — DEFEND/UNCOMMON/无

**英文**：
```
A massive spirit shield formed from the Xuanwu totem, a mythical creature that is part turtle and part snake. The turtle shell dominates the shield, its hexagonal plates glowing with deep blue-green light. A serpent coils around the shell's edge. The shell patterns are intricate and ancient. The background is a deep ocean abyss painted in dark ink wash style, with faint underwater light rays filtering down. The mood is ancient, powerful, and protective. The illustration occupies the upper two-thirds of a vertical card. The lower third fades into dark, empty space. The overall style is a blend of traditional Chinese ink wash painting and modern fantasy game card art. Rich textures, atmospheric depth, dramatic lighting. The image has a painted illustration quality, not photographic.
```

**中文**：
```
一面由玄武图腾化成的巨大灵力护盾，玄武是龟蛇合体的神兽。龟甲占据护盾主体，六边形甲片散发着深蓝绿色光芒。一条蛇缠绕在龟甲边缘。甲纹繁复而古老。背景是深渊般的水墨海底，隐约有水下光线渗透而下。气质古老、强大、守护。插画占据竖版卡面的上三分之二。下三分之一渐变为暗色空白。整体风格是传统中国水墨画与现代幻想游戏卡牌插画的融合。丰富的纹理，大气纵深，戏剧性光照。画面具有绘画插画的质感，而非照片。
```

### 2.11 太清护身 taiqinghushen — DEFEND/UNCOMMON/无

**英文**：
```
A cultivator standing in a protective stance, surrounded by a dome of pure white spirit energy. The dome's surface is covered in flowing Daoist bagua trigram patterns that slowly rotate. Gentle immortal aura radiates outward like morning mist. Behind the dome, a vast sea of clouds stretches above distant mountain peaks, painted in traditional ink wash style. The light is soft and ethereal, like dawn. The mood is pure, serene, and divine. The illustration occupies the upper two-thirds of a vertical card. The lower third fades into dark, empty space. The overall style is a blend of traditional Chinese ink wash painting and modern fantasy game card art. Rich textures, atmospheric depth, dramatic lighting. The image has a painted illustration quality, not photographic.
```

**中文**：
```
一位修行者以防御姿态站立，被一个纯白灵力穹顶包裹。穹顶表面覆盖着缓缓旋转的道家八卦图案。柔和的仙气如晨雾般向外辐射。穹顶后方，浩瀚云海铺展在远山之上，传统水墨风格。光线柔和而空灵，如晨曦。气质纯净、宁静、神圣。插画占据竖版卡面的上三分之二。下三分之一渐变为暗色空白。整体风格是传统中国水墨画与现代幻想游戏卡牌插画的融合。丰富的纹理，大气纵深，戏剧性光照。画面具有绘画插画的质感，而非照片。
```

### 2.12 灵气涌动 lingqiyongdong — SPELL/RARE/无

**英文**：
```
A powerful vortex of visible spiritual energy swirling toward a central point. The energy manifests as intertwining ribbons of cyan, gold, and deep purple light, spiraling inward. Tiny star-like particles scatter from the vortex edges. Above the vortex, a vast starry night sky is visible over a dark mountain landscape painted in ink wash. The composition draws the eye toward the glowing center. The mood is magical, majestic, and overwhelming with power. The illustration occupies the upper two-thirds of a vertical card. The lower third fades into dark, empty space. The overall style is a blend of traditional Chinese ink wash painting and modern fantasy game card art. Rich textures, atmospheric depth, dramatic lighting. The image has a painted illustration quality, not photographic.
```

**中文**：
```
一股强大的可见灵力气旋向中心点旋转汇聚。灵气呈现为青色、金色和深紫色光带交织旋入。微小的星状粒子从漩涡边缘散出。气旋上方，浩瀚星空可见于水墨风格的暗色山景之上。构图将视线引向发光的中心。气质魔法般、庄严、力量磅礴。插画占据竖版卡面的上三分之二。下三分之一渐变为暗色空白。整体风格是传统中国水墨画与现代幻想游戏卡牌插画的融合。丰富的纹理，大气纵深，戏剧性光照。画面具有绘画插画的质感，而非照片。
```

### 2.13 破障咒 pozhangzhou — SPELL/RARE/火

**英文**：
```
A golden paper talisman charm floating in air, bursting into flames. As the talisman burns, it shatters into countless tiny golden flame particles that fly outward like a swarm of fire butterflies, breaking through an invisible barrier. Cracks of golden light spread across a dark stone wall background. The talisman's original runic characters are still faintly visible in the flames. The composition is explosive yet elegant. The illustration occupies the upper two-thirds of a vertical card. The lower third fades into dark, empty space. The overall style is a blend of traditional Chinese ink wash painting and modern fantasy game card art. Rich textures, atmospheric depth, dramatic lighting. The image has a painted illustration quality, not photographic.
```

**中文**：
```
一张金色纸质符咒悬浮在空中，正在燃烧。符咒燃烧时碎裂成无数微小金色火焰粒子，如萤火虫群般向外飞散，冲破一道无形的屏障。金色光裂纹在暗色石墙背景上蔓延。符咒原有的篆字在火焰中仍隐约可见。构图爆裂而优雅。插画占据竖版卡面的上三分之二。下三分之一渐变为暗色空白。整体风格是传统中国水墨画与现代幻想游戏卡牌插画的融合。丰富的纹理，大气纵深，戏剧性光照。画面具有绘画插画的质感，而非照片。
```

### 2.14 五行破 wuxingpo — ATTACK/RARE/全属性

**英文**：
```
Five distinct elemental energies, metal gold, wood green, water blue, fire red, and earth yellow, converging from five directions into a single blinding point of pure white destructive light at the center. The five colored energy ribbons spiral inward, each with different textures, metallic sheen for metal, bark-like for wood, liquid ripples for water, flame for fire, and rocky for earth. The background is a dark void with cracks of white light spreading outward from the center point. The composition is cosmic and ultimate in scale. The illustration occupies the upper two-thirds of a vertical card. The lower third fades into dark, empty space. The overall style is a blend of traditional Chinese ink wash painting and modern fantasy game card art. Rich textures, atmospheric depth, dramatic lighting. The image has a painted illustration quality, not photographic.
```

**中文**：
```
五种截然不同的元素能量，金色金属、绿色木、蓝色水、红色火、黄色土，从五个方向汇聚到中心一个纯白色毁灭性光点。五色能量带向内螺旋，各具不同纹理，金属光泽、树皮质感、液体波纹、火焰、岩石质感。背景是暗色虚空，白色光裂纹从中心向外蔓延。构图在宇宙尺度上终极而磅礴。插画占据竖版卡面的上三分之二。下三分之一渐变为暗色空白。整体风格是传统中国水墨画与现代幻想游戏卡牌插画的融合。丰富的纹理，大气纵深，戏剧性光照。画面具有绘画插画的质感，而非照片。
```

### 2.15 五行轮转 wuxinglunzhuan — DEFEND/RARE/无

**英文**：
```
A large circular five-element wheel rotating as a protective shield. The wheel is divided into five segments, each glowing with its elemental color: gold for metal, green for wood, blue for water, red for fire, and yellow for earth. Ancient runic symbols for each element are inscribed in their segments. Golden light emanates from the wheel's center where all five colors blend. Behind the wheel, a faint taiji yin-yang symbol is visible in dark ink wash. The mood is balanced, harmonious, and deeply protective. The illustration occupies the upper two-thirds of a vertical card. The lower third fades into dark, empty space. The overall style is a blend of traditional Chinese ink wash painting and modern fantasy game card art. Rich textures, atmospheric depth, dramatic lighting. The image has a painted illustration quality, not photographic.
```

**中文**：
```
一个巨大的圆形五行轮盘作为护盾旋转。轮盘分为五段，每段散发对应的元素色光：金色金属、绿色木、蓝色水、红色火、黄色土。每段刻有古老的元素符文。轮盘中心五色交融处散发金光。轮盘后方，水墨暗色中隐约可见太极阴阳图。气质平衡、和谐、深沉守护。插画占据竖版卡面的上三分之二。下三分之一渐变为暗色空白。整体风格是传统中国水墨画与现代幻想游戏卡牌插画的融合。丰富的纹理，大气纵深，戏剧性光照。画面具有绘画插画的质感，而非照片。
```

### 2.16 回神诀 huishenjue — SPELL/UNCOMMON/无

**英文**：
```
A cultivator's forehead glowing as a third eye opens, emitting a beam of clear white light upward. From above, a gentle stream of golden spiritual energy flows down into the cultivator's body like a waterfall of light, filling meridian paths that glow faintly beneath the skin. The cultivator is seated in meditation. The background is a tranquil post-rain mountain landscape with mist and fresh greenery, painted in soft ink wash. Small water droplets catch the light. The mood is healing, restorative, and peaceful. The illustration occupies the upper two-thirds of a vertical card. The lower third fades into dark, empty space. The overall style is a blend of traditional Chinese ink wash painting and modern fantasy game card art. Rich textures, atmospheric depth, dramatic lighting. The image has a painted illustration quality, not photographic.
```

**中文**：
```
一位修行者额头发光，天眼开启，射出一道清澈白光向上。从上方，一道柔和的金色灵能如光瀑般流入修行者体内，充盈着皮肤下微微发光的经脉路径。修行者盘坐冥想。背景是雨后宁静的山景，薄雾与清新绿意，柔和水墨。小水珠捕捉光线。气质治愈、恢复、宁静。插画占据竖版卡面的上三分之二。下三分之一渐变为暗色空白。整体风格是传统中国水墨画与现代幻想游戏卡牌插画的融合。丰富的纹理，大气纵深，戏剧性光照。画面具有绘画插画的质感，而非照片。
```

### 2.17 火星 huoxing — DERIVED/COMMON/火

**英文**：
```
A tiny, cute fire spirit sprite, no larger than a candle flame, with a small round body made of living fire. It has two simple dot eyes and a little flame tail wagging behind it. Small sparks bounce around it playfully. The spirit looks curious and energetic, like a small companion creature. The background is a dark warm red gradient. The art style is slightly more chibi and playful than the other card illustrations, but still maintains the ink wash painting texture. The illustration occupies the upper two-thirds of a vertical card. The lower third fades into dark, empty space. The overall style is a blend of traditional Chinese ink wash painting and modern fantasy game card art. Rich textures, atmospheric depth, dramatic lighting. The image has a painted illustration quality, not photographic.
```

**中文**：
```
一个微小可爱的火灵精灵，不比烛火大，圆滚滚的身体由活火构成。有两颗简单的点状眼睛，身后拖着小尾巴般的火焰。小火星在周围弹跳嬉戏。精灵看起来好奇而活泼，像一只小型伴生灵兽。背景是暗暖红色渐变。画风比其他卡牌插画稍微 Q 萌和俏皮一些，但仍保持水墨画的纹理质感。插画占据竖版卡面的上三分之二。下三分之一渐变为暗色空白。整体风格是传统中国水墨画与现代幻想游戏卡牌插画的融合。丰富的纹理，大气纵深，戏剧性光照。画面具有绘画插画的质感，而非照片。
```

### 2.18 卡背 card_back

**英文**：
```
A card back design for a Chinese xianxia card game. Pure dark black background. In the center, a golden taiji yin-yang symbol is rendered in fine golden lines, with delicate cloud scroll ornaments surrounding it. The eight bagua trigrams are arranged in a circle around the taiji, each drawn in thin gold. The outer border has a decorative golden frame with subtle cloud patterns. The entire design is symmetrical, solemn, and elegant. Gold foil texture on the golden elements against the dark void. The image has a painted illustration quality, not photographic.
```

**中文**：
```
一款中国仙侠卡牌游戏的卡背设计。纯黑暗色背景。中央以精细金线绘制太极阴阳图案，周围环绕精致的云纹装饰。八卦的八个卦象围绕太极呈圆形排列，每个以细金线绘制。外框为装饰性金色边框，带微妙云纹。整体设计对称、庄重、优雅。金色元素呈金箔质感，映衬暗色虚空。画面具有绘画插画的质感，而非照片。
```

---

## 三、Flux 与 SDXL 提示词差异对照

| 维度 | SDXL（旧·错误） | Flux（新·正确） |
|------|-----------------|----------------|
| **格式** | 逗号分隔标签 `A, B, C, D` | 自然语言句子 `A scene where A is doing B with C in background D` |
| **质量词** | `masterpiece, best quality, 8k, ultra-detailed` | 不需要，反而降低质量 |
| **色值** | `#C8A96E` | `warm antique gold` / `温暖的古金色` |
| **负向提示词** | 必须有 | 不需要（留空） |
| **CFG** | 7-8 | 1.0 |
| **Steps** | 30-40 | **4** (schnell蒸馏) |
| **采样器** | DPM++ 2M Karras | euler + simple |
| **尺寸** | 精确如 280x70 | 用 2 的倍数近似如 512x256 |
| **描述方式** | 堆砌关键词 | 讲故事式描述场景 |

---

## 四、ComfyUI Flux 工作流建议

### 4.1 基本节点连接

```
Load Checkpoint (Flux.1-dev.safetensors)
  → CLIP Text Encode (Positive) ← 正向提示词
  → Empty Latent Image (832x1216 卡牌 / 1024x512 按钮)
  → KSampler (euler, simple, 4 steps, cfg=1.0, denoise=1.0)
  → VAE Decode
  → Save Image
```

### 4.2 批量生成

1. 使用 **Prompt From File** 或 **Primitive String** 节点
2. 将所有提示词写入 txt 文件，每条用 `---` 分隔
3. 设置 batch count 对应卡牌数量
4. 输出目录统一指向 `art/cards/` 和 `art/ui/buttons/`

### 4.3 后处理流程

1. **卡牌**：裁剪 600x850 → 叠加稀有度边框模板 → 叠加费用图标 → Godot 中用 Label 叠加文字
2. **按钮**：方案 B 生成纹理 → Photoshop 裁剪圆角 → 叠加边框线 → Godot 中用 Label 叠加文字
3. **云纹装饰**：用差值混合或色键抠图去黑背景 → 缩放放置到按钮四角

### 4.4 提升质量的技巧

- **放大**：Flux 原始 832x1216 已足够，如需更高清可用 4x-UltraSharp 放大后缩回
- **一致性**：同系列卡牌（如全部火属性）使用相同的背景描述前缀
- **微调**：如果效果不理想，尝试在提示词末尾加上 `painted in traditional Chinese ink wash style with gold accents` 或 `digital painting with ink wash texture`
- **避免**：不要在提示词中写 `8k, masterpiece, best quality, highly detailed` — Flux 会对这些产生负面反应

### 4.5 卡牌生图质量提升方案（从 schnell 到 dev）

> 当前使用 `flux1-schnell-fp8`（4步蒸馏版），速度极快但质量有限。
> 以下方案按效果从大到小排列，可叠加使用。

#### 方案 A：换用 Flux.1-dev（效果最大，推荐）

dev 版是完整模型，细节、构图一致性、质感远超 schnell。

| 参数 | schnell（当前） | dev（推荐） |
|------|----------------|-------------|
| 模型文件 | `flux1-schnell-fp8.safetensors` | `flux1-dev-fp8.safetensors` |
| Steps | 4 | **20-28** |
| CFG | 1.0 | **3.5** |
| 采样器 | euler | euler |
| 调度器 | simple | simple 或 normal |
| 负向提示词 | 不需要 | 不需要（Flux 系列均不需要） |

**ComfyUI 节点改动**：
```
Load Checkpoint → 换为 flux1-dev-fp8.safetensors
KSampler → steps: 20, cfg: 3.5, sampler: euler, scheduler: simple
```

时间：每张约 30-60 秒（schnell 约 5-10 秒），质量提升肉眼可见。

#### 方案 B：两阶段法（schnell 出稿 → dev 精修）

兼顾速度与质量。schnell 快速出图，再喂给 dev 做 img2img 精修。

**ComfyUI 工作流**：
```
阶段1 (schnell)：
  Empty Latent Image (832x1216)
  → KSampler (schnell, 4 steps, cfg=1.0)
  → VAE Decode → Save Image (作为 draft)
  → 同时输出 latent 传给阶段2

阶段2 (dev img2img)：
  Load Image (阶段1的输出)
  → VAE Encode
  → KSampler (dev, 20 steps, cfg=3.5, denoise=0.35~0.5)
  → VAE Decode → Save Image (最终结果)
```

**denoise 参数说明**：
- `0.35`：轻微精修，保留 schnell 构图，仅补细节
- `0.50`：中等精修，允许一定程度的重新生成
- `0.65+`：大幅重绘，接近全新生成

推荐 `0.40` 作为卡牌精修默认值。

#### 方案 C：超分辨率放大（配合方案 A/B 效果最佳）

```
生成 832x1216
  → Upscale Image (using 4x-UltraSharp model)
  → 得到 3328x4864
  → (可选) img2img dev, denoise=0.2~0.3, 补充细节
  → Resize 到目标尺寸 (600x850)
```

**ComfyUI 节点**：
- `Load Upscale Model` → 选 `4x-UltraSharp.pth`
- `Upscale Image (using Model)` → 放大
- 可选：接 `KSampler` (dev, denoise=0.25) 补细节

#### 方案 D：风格 LoRA

加载中国水墨/仙侠风格 LoRA，叠加在 Flux 基础模型上。

**ComfyUI 节点**：
```
Load Checkpoint (flux1-dev-fp8)
  → Load LoRA (xianxia_ink_wash.safetensors, strength=0.6~0.8)
  → CLIP Text Encode
  → KSampler
```

推荐 LoRA 类型：
- 中国水墨画风格（ink wash painting）
- 仙侠角色立绘（xianxia character art）
- 游戏卡牌插画（card game illustration）

LoRA strength 建议 0.6-0.8，过高会崩图。

#### 方案 E：提示词优化技巧

1. **更具体的光照描述**：用 `dramatic rim lighting from upper left, soft ambient glow` 代替 `dramatic lighting`
2. **加入质感词**：`visible brushstrokes, layered ink texture, gold leaf applique`
3. **指定视角**：`viewed from below, looking up at the subject` 增强气势
4. **构图引导**：`the eye is drawn to the glowing center, rule of thirds composition`
5. **添加风格参考**：`in the style of traditional Chinese gongbi painting blended with modern digital illustration`（注意：Flux 对 artist name 的响应不如 SDXL，但风格描述有效）

#### 推荐组合

| 需求 | 方案组合 | 预计每张耗时 |
|------|---------|-------------|
| 快速原型/测试 | schnell 原样 | ~8秒 |
| 正式卡牌（平衡） | **方案 A（dev 直出）** | ~45秒 |
| 最高质量卡牌 | **方案 A + C（dev + 放大精修）** | ~90秒 |
| 快速+高质量 | **方案 B（schnell→dev img2img）** | ~50秒 |

---

## 五、快速参考卡片

> **重要**：你使用的是 `flux1-schnell-fp8`（4步蒸馏版），参数与 dev 版不同！

| 素材 | 尺寸(Latent) | CFG | Steps | 采样器 | 调度器 |
|------|-------------|-----|-------|--------|--------|
| 卡牌插画 | 832x1216 | 1.0 | **4** | euler | simple |
| 按钮底纹 | 1024x512 | 1.0 | **4** | euler | simple |
| 按钮完整 | 512x256 | 1.0 | **4** | euler | simple |
| 云纹装饰 | 512x512 | 1.0 | **4** | euler | simple |
| 卡背 | 832x1216 | 1.0 | **4** | euler | simple |

**schnell 版参数说明**：
- Steps 只需 4 步（不要超过 8 步，schnell 是蒸馏模型，多步反而降质）
- CFG 必须为 1.0
- 采样器用 euler + simple 调度器
- 不需要负向提示词
- 不需要质量词（masterpiece/8k 等）

---

## 六、ComfyUI 工作流文件

已为你配置好可直接使用的工作流文件，拖入 ComfyUI 即可加载：

| 文件 | 用途 | 尺寸 |
|------|------|------|
| `flux-workflow-card.json` | 单张卡牌生成 | 832x1216 |
| `flux-workflow-button.json` | 按钮纹理生成 | 1024x512 |
| `tools/flux_batch_generate.py` | 批量生成全部18张卡牌 | API 脚本 |

### 使用方法

**方式一：ComfyUI 界面手动生成**
1. 打开 ComfyUI 界面
2. 将 `flux-workflow-card.json` 拖入浏览器
3. 双击 Positive Prompt 节点，替换为本文档中的提示词
4. 点击 Queue Prompt 生成

**方式二：Python 脚本批量生成**
1. 启动 ComfyUI
2. 运行 `python tools/flux_batch_generate.py`
3. 脚本自动生成全部18张卡牌，保存到 `project/assets/art/cards/`

### ComfyUI 模型路径对照

| 模型 | 文件 | 目录 |
|------|------|------|
| UNet | `flux1-schnell-fp8.safetensors` | `models/unet/` |
| CLIP-L | `clip_l.safetensors` | `models/text_encoders/` |
| T5-XXL | `t5xxl_fp8_e4m3fn.safetensors` | `models/text_encoders/` |
| VAE | `ae.safetensors` | `models/vae/` |

---

*文档版本：v2.1 | 日期：2026-06-18 | 模型：Flux.1-schnell-fp8 | 用途：ComfyUI 本地批量生成*
