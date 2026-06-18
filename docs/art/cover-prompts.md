# 一世仙 · 游戏封面 ComfyUI 提示词

> **模型**：Flux.1-schnell-fp8（本地 ComfyUI，4步蒸馏版）
> **核心原则**：Flux 使用自然语言描述，不是逗号标签堆砌。描述越像"讲故事"效果越好。
> **不要加**：quality boosters（masterpiece, 8k, best quality 等对 Flux 无效且降低质量）
> **不要用**：hex 色值，改用颜色名称描述

---

## 生成策略：人物与背景分开生成

**为什么分开？**
1. 人物可独立做动画（飘浮、淡入、缩放），背景可做视差滚动
2. LOGO/Slogan/UI 独立叠加，不会被 AI 糊在一起
3. 不同尺寸（图标、Steam胶囊）可灵活裁切/重组
4. Flux 对"单一主体+纯净背景"的生成质量远高于"复杂场景多元素"

**最终组装流程**：
1. ComfyUI 生成 `cover_bg.png`（仙山月夜背景）和 `cover_character.png`（修仙女子+新月）
2. Photoshop/Godot 中分层叠加：背景 → 人物 → 仙气粒子 → LOGO → Slogan
3. 导出 1920x1080 合成封面

---

## 一、封面背景 — 仙山月夜云海（1920x1080）

> 空灵场景，不含人物，作为封面底层。人物后续单独叠加。

### 英文提示词：

```
A vast ethereal xianxia landscape at night. Towering jade-green mountain peaks rise from an endless sea of swirling mist and clouds, painted in traditional Chinese ink wash style with modern fantasy lighting. A massive pale silver crescent moon hangs low in the upper sky, its gentle moonlight casting a cool blue-white glow across the cloud sea and illuminating the mountain ridges with faint golden highlights. The sky above is a deep dark indigo filled with countless stars and faint nebula streaks in purple and teal. Wisps of luminous cyan spirit energy drift upward from the valleys like slow rivers of light. Ancient stone gate pillars stand on a distant peak, barely visible through the mist, radiating a warm amber glow that contrasts with the cold moonlight. The atmosphere is lonely, vast, and mystical, like a realm beyond the mortal world where immortals dwell. The entire scene is painted with rich atmospheric depth, dramatic contrast between the dark valleys and the luminous sky, with soft volumetric fog and layered mist creating a sense of infinite vertical space. No characters, no people in the scene.
```

### 中文提示词：

```
一片浩瀚空灵的仙侠夜景。翠玉色的巍峨山峰从无尽的翻涌云海中拔起，以传统中国水墨风格融合现代幻想光影绘制。一轮巨大的淡银色弯月低悬于上方天际，柔和的月光投下冷蓝白色辉光遍及云海，并以淡金色高光点缀山脊轮廓。上方天空呈深邃暗靛蓝色，布满无数星辰和隐约可见的紫色与青色星云纹路。缕缕发光的青色灵气从山谷中如缓慢的光河般向上飘升。远处山峰上矗立着古老的石门柱，在雾气中隐约可见，散发温暖的琥珀色光芒，与冷月光形成对比。氛围孤寂、苍茫而神秘，如同凡世之外仙人栖居的秘境。整个场景以丰富的空气纵深绘制，暗色山谷与发光天空之间的戏剧性对比，柔和的体积雾和分层薄雾营造出无限垂直空间的感受。场景中没有人物。
```

### 参数设置：

| 参数 | 值 | 说明 |
|------|---|------|
| Empty Latent Image | 1920x1080 | 16:9 封面比例 |
| 采样器 | euler | schnell 专用 |
| 调度器 | simple | schnell 专用 |
| Steps | **4** | schnell 蒸馏模型 |
| CFG | **1.0** | Flux 必须为 1.0 |
| 降噪 | 1.0 | 纯文生图 |
| 负向提示词 | 空 | schnell 不需要 |

---

## 二、封面人物 — 修仙女子浮空新月（1024x1536）

> 修仙女子漂浮于巨大新月前的全身构图，暗色背景便于后期抠图叠加。
> 建议生成后用 Photoshop 手动抠图去背景，获得透明底人物 PNG。

### 英文提示词：

```
A petite celestial fairy girl floating gracefully in mid-air before a enormous pale silver crescent moon that fills the background behind her. She has long flowing hair that streams downward in waves, colored in a two-tone gradient from pale moonlight silver at the top transitioning to deep twilight indigo at the ends, with one side styled in an asymmetric braid. Her skin is luminous and pale white, almost glowing with faint inner moonlight. She wears an asymmetric dress with mismatched sleeves, one long and flowing like silk clouds, the other short and fitted, the dress colored in layered translucent white and pale moonlight blue fabric that shifts and flows as if alive. A crescent moon shaped hair ornament rests on her head, matching crescent moon earrings and star-shaped earrings hang from her ears. Multiple bracelets and an arm ring adorn her arms, and delicate anklets grace her feet. She wears sheer thigh-high stockings and elegant heeled shoes. A flowing shawl wraps around her shoulders, drifting in the ethereal wind. Her long lashes frame eyes that look upward toward the moon with serene determination. Soft makeup highlights her ethereal beauty. Her hands are covered by delicate gloves that faintly glow. She is small and slender, her entire figure radiating a gentle moonlit glow from within, surrounded by faint luminous spirit particles drifting like fireflies in the night sky. The dark star-filled sky behind her provides strong contrast, making her luminous figure stand out clearly. The style blends traditional Chinese ink wash painting textures with modern fantasy digital art, the figure has a painted illustration quality with rich textures and atmospheric lighting.
```

### 中文提示词：

```
一位娇小的仙界仙女少女，优雅地悬浮在空中，身后是一轮巨大的淡银色弯月铺满背景。她有长而飘逸的头发向下流淌成波浪状，从顶部的淡银月光色渐变到末端的深靛暮色，一侧编成不对称辫子。她的皮肤透亮而苍白，几乎从内部散发淡淡的月光。她穿着不对称连衣裙，袖子不对称——一长飘逸如丝绸云雾，另一短贴身，裙身由层叠的半透明白色和淡月光蓝色面料构成，似乎如活物般飘动流转。她的头上戴着新月形发饰，耳畔挂着新月形耳环和星形耳环。多条手镯和臂环点缀手臂，精致的脚链环绕脚踝。她穿着半透明的过膝袜和优雅的高跟鞋。一条飘逸的披肩围绕肩部，在空灵之风中飘荡。长睫毛勾勒的眼睛向上凝望月亮，神态宁静而坚定。柔和的妆容突显她超凡的美丽。双手戴着微微发光的精致手套。她娇小纤细，整个人从内部散发柔和的月光辉光，周围漂浮着微弱的发光灵气粒子如夜空中萤火。她身后暗色星空提供强烈对比，使她发光的身影清晰突出。风格融合传统中国水墨画纹理与现代幻想数字艺术，人物具有绘画插画的质感，丰富的纹理和氛围性光照。
```

### 参数设置：

| 参数 | 值 | 说明 |
|------|---|------|
| Empty Latent Image | 1024x1536 | 竖版全身构图 |
| 采样器 | euler | schnell 专用 |
| 调度器 | simple | schnell 专用 |
| Steps | **4** | schnell 蒸馏模型 |
| CFG | **1.0** | Flux 必须为 1.0 |
| 降噪 | 1.0 | 纯文生图 |
| 负向提示词 | 空 | schnell 不需要 |

---

## 三、完整封面合成版（备用方案，1920x1080）

> 如果不想分层合成，可一次性生成完整场景。但人物和背景融合后难以分离，灵活性较低。
> 仅作为备用方案。

### 英文提示词：

```
A vast ethereal xianxia night scene. In the background, towering jade-green mountain peaks rise from an endless swirling cloud sea, painted in traditional Chinese ink wash style. A massive pale silver crescent moon dominates the upper sky, casting cool blue-white moonlight across the clouds and illuminating mountain ridges with faint golden highlights. The sky is deep dark indigo filled with stars and faint purple-teal nebula streaks. Wisps of luminous cyan spirit energy drift upward from valleys. Ancient stone gate pillars stand on a distant peak through the mist, radiating warm amber glow. In the foreground, a petite celestial fairy girl floats gracefully before the crescent moon. She has long flowing two-tone gradient hair from silver to indigo in waves, with an asymmetric side braid. Her pale luminous skin glows with inner moonlight. She wears an asymmetric translucent moonlight-blue and white dress with mismatched sleeves, crescent moon hair ornament and earrings, star earrings, multiple bracelets, arm ring, anklets, sheer thigh-high stockings, heeled shoes, and a flowing shawl. She looks upward with serene determination. Faint luminous spirit particles drift around her like fireflies. The scene has rich atmospheric depth, dramatic contrast between dark valleys and luminous sky, with volumetric fog creating infinite vertical space. The style blends traditional Chinese ink wash painting textures with modern fantasy digital art. Painted illustration quality, not photographic.
```

### 中文提示词：

```
一片浩瀚空灵的仙侠夜景。背景中，翠玉色巍峨山峰从无尽的翻涌云海中拔起，以传统中国水墨风格绘制。一轮巨大的淡银色弯月占据上方天空，投下冷蓝白色月光遍及云海，并以淡金色高光点缀山脊。天空呈深邃暗靛蓝色，布满星辰和隐约紫青星云纹路。缕缕发光的青色灵气从山谷飘升。远处山峰上古老的石门柱在雾中隐约可见，散发温暖琥珀色光芒。前景中，一位娇小的仙界仙女少女优雅地漂浮在弯月之前。她有飘逸的双色渐变头发从银色到靛蓝色波浪状流淌，带不对称侧辫。苍白透亮的皮肤散发内在月光。她穿着不对称的半透明月光蓝白色连衣裙，袖子不对称，新月形发饰和耳环，星形耳环，多条手镯，臂环，脚链，半透明过膝袜，高跟鞋，飘逸披肩。她向上凝望，神态宁静坚定。微弱发光灵气粒子如萤火围绕她飘浮。场景具有丰富的空气纵深，暗色山谷与发光天空的戏剧性对比，体积雾营造无限垂直空间。风格融合传统中国水墨画纹理与现代幻想数字艺术。绘画插画质感，而非照片。
```

### 参数设置：

| 参数 | 值 | 说明 |
|------|---|------|
| Empty Latent Image | 1920x1080 | 16:9 封面比例 |
| 采样器 | euler | schnell 专用 |
| 调度器 | simple | schnell 专用 |
| Steps | **4** | schnell 蒸馏模型 |
| CFG | **1.0** | Flux 必须为 1.0 |
| 降噪 | 1.0 | 纯文生图 |
| 负向提示词 | 空 | schnell 不需要 |

---

## 四、后期组装流程

### Step 1: ComfyUI 生成
- 分别运行提示词一（背景）和提示词二（人物）
- 输出文件：`art/cover/cover_bg_raw.png` + `art/cover/cover_character_raw.png`

### Step 2: 人物抠图
- 用 Photoshop 或在线工具去除人物图背景
- 保留人物+新月+发光粒子，去除暗色星空背景
- 导出：`art/cover/cover_character.png`（PNG 透明底）

### Step 3: Godot 分层叠加
- 背景层：`cover_bg.png`（Scale=1.0）
- 人物层：`cover_character.png`（Scale=0.6~0.7，居中偏右放置，z_index=1）
- 仙气粒子层：Godot GPUParticles2D（青色+金色粒子，缓慢上升）
- LOGO层："一世仙"书法LOGO（居中偏上，z_index=2）
- Slogan层：文字叠加（LOGO下方，z_index=2）

### Step 4: 导出多尺寸
| 输出 | 尺寸 | 说明 |
|------|------|------|
| `cover_main.png` | 1920x1080 | 主封面 |
| `cover_icon_512.png` | 512x512 | App图标 |
| `cover_icon_1024.png` | 1024x1024 | 高清图标 |
| `cover_steam_header.png` | 460x215 | Steam横幅 |
| `cover_steam_capsule.png` | 616x353 | Steam胶囊 |

---

## 五、ComfyUI 工作流文件

使用与卡牌相同的 Flux schnell 工作流，只需修改：
1. **Empty Latent Image** 尺寸：背景 1920x1080 / 人物 1024x1536
2. **Positive Prompt** 替换为上述提示词

| 文件 | 用途 |
|------|------|
| `flux-workflow-card.json` | 基础工作流，修改尺寸和提示词即可 |
| `tools/flux_batch_generate.py` | 批量脚本，添加封面提示词 |

---

*文档版本：v1.0 | 日期：2026-06-18 | 模型：Flux.1-schnell-fp8 | 用途：ComfyUI 游戏封面生成*
