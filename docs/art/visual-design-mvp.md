# 一世仙 — 美术视觉设计文档 (MVP)

> **版本**：v1.0 | **日期**：2026-06-16 | **作者**：美术设计师
> **范围**：练气境界 MVP 所需全部视觉资产的设计描述与 AI 生成提示词

---

## 1. 总体视觉规范

### 1.1 视觉风格定义

| 维度 | 描述 |
|------|------|
| **美术风格** | 东方仙侠国风，水墨工笔融合 |
| **画面基调** | 青墨金为主调，配合五行属性色，整体偏冷色调 |
| **线条语言** | 工笔细线勾勒主体 + 水墨渲染背景氛围 |
| **质感方向** | 宣纸/绢帛底纹，墨色晕染过渡，金箔点缀 |

### 1.2 全局色调体系

| 色系 | 色值 | 用途 |
|------|------|------|
| **主色-墨青** | `#2A3A4A` / `#1A2832` | UI 背景主色、面板底色 |
| **主色-玄金** | `#C8A96E` / `#E8D5A3` | 标题文字、金色边框、高品质标识 |
| **辅色-黛紫** | `#4A3A5A` / `#6B4F82` | 法术类卡牌、神秘氛围 |
| **辅色-月白** | `#E8E4DC` / `#F0ECE4` | 正文文字、浅色面板 |
| **火属性** | `#E8443C` / `#FF6B4A` | 火系卡牌、火焰特效、伤害数字 |
| **水属性** | `#3C8CE8` / `#6CB4FF` | 水系/冰系卡牌、护盾特效 |
| **雷属性** | `#8B5CF6` / `#A78BFA` | 雷系卡牌、雷电特效 |
| **土属性** | `#D4A04A` / `#E8C76A` | 土系卡牌、防御类 |
| **木属性** | `#4CAF50` / `#66BB6A` | 木系/毒系卡牌、恢复类 |
| **危险红** | `#DC3545` | 敌人攻击意图、HP低位警告 |
| **安全绿** | `#28A745` | 回血、正面状态、胜利标识 |

### 1.3 字体规范

| 用途 | 字体风格 | 大小基准 |
|------|---------|---------|
| 游戏标题 | 毛笔行书/楷书 | 48-64px |
| 场景标题 | 楷体/仿宋 | 28-36px |
| 对话文字 | 宋体/楷体 | 18-22px |
| UI 文字 | 宋体/黑体 | 14-18px |
| 卡牌名称 | 楷体加粗 | 16-18px |
| 卡牌描述 | 宋体 | 12-14px |
| 数值/标签 | 黑体 | 12-16px |

### 1.4 AI 生成通用 Prompt 前缀

所有 AI 提示词使用以下基础风格前缀：
```
Chinese ink wash painting, oriental xianxia style, gongbi fine-line details,
traditional Chinese art, muted color palette, ink texture, rice paper texture,
gold foil accents, dark atmospheric mood, 8k quality, highly detailed
```

---

## 2. 卡牌美术设计

### 2.1 卡牌通用规格

| 参数 | 值 |
|------|-----|
| 画布尺寸 | 120×170px (游戏内显示) / 600×850px (源图) |
| 边框样式 | 内嵌双层边框：外层金色细线 2px + 内层墨色粗线 1px |
| 圆角 | 8px |
| 卡面区域 | 上60%插图 + 下40%信息区（名称/费用/描述） |
| 稀有度边框 | 普通(灰边)、稀有(青边)、珍贵(金边) |
| 卡背统一 | 墨色底 + 金色太极纹样 |

### 2.2 卡牌类型视觉规范

#### 2.2.1 攻击牌 (ATTACK)

- **底色**：`#3A1A1A` 暗红墨底
- **边框**：火属性边框渐变 `#8B2020` → `#E8443C`
- **费用图标**：火焰形真元水晶，左上角
- **视觉主题**：以攻击手法为核心的动态构图（火焰/刀剑/雷电等元素）
- **背景纹理**：干裂的岩石纹理 + 力量感的放射线条

#### 2.2.2 防御牌 (DEFEND)

- **底色**：`#1A2A3A` 暗蓝墨底
- **边框**：土属性边框渐变 `#4A6A8A` → `#8AB4D4`
- **费用图标**：水波纹真元水晶，左上角
- **视觉主题**：盾牌/屏障/结界等防御意象
- **背景纹理**：水波纹 + 柔和光晕

#### 2.2.3 法术牌 (SPELL)

- **底色**：`#2A1A3A` 暗紫墨底
- **边框**：雷属性边框渐变 `#5A3A7A` → `#9B6AC0`
- **费用图标**：星芒真元水晶，左上角
- **视觉主题**：神秘符咒/灵力涌动/抽象能量形态
- **背景纹理**：星云/雾气 + 微光粒子

#### 2.2.4 衍生牌 (DERIVED)

- **底色**：`#3A2A1A` 暗橙墨底
- **边框**：金属性边框渐变 `#8A6A2A` → `#D4A04A`
- **费用图标**：小火焰真元水晶
- **视觉主题**：功法衍生的小型法术形态，视觉上比基础牌更小/更精炼
- **背景纹理**：功法属性对应的能量纹理（如火诀→火纹）

### 2.3 卡牌稀有度视觉标识

| 稀有度 | 边框颜色 | 卡名颜色 | 角标 |
|--------|---------|---------|------|
| COMMON | `#6B7280` 灰色 | `#D1D5DB` 浅灰 | 无 |
| UNCOMMON | `#3B82F6` 青蓝 | `#93C5FD` 浅蓝 | ◆ 蓝色菱形 |
| RARE | `#F59E0B` 金色 | `#FDE68A` 金色 | ★ 金色星 |

### 2.4 全部18张卡牌设计详述

---

#### 🃏 火球术 (fireball) — ATTACK / COMMON / 火属性

**外观描述**：一团赤红的火焰法球悬浮在黑暗中，周围环绕金色符文。火焰核心为白热色向外渐变为深红。背景是焦灼的黑色焦痕。

**配色方案**：
- 主色：`#E8443C` 火焰红
- 辅色：`#FF8C00` 橙焰
- 点缀色：`#FFD700` 符文金

**AI Prompt**：
```
Chinese ink wash painting, a glowing crimson fireball floating in darkness,
golden talisman runes orbiting around it, white-hot core fading to deep red,
charred black background texture, fire element, xianxia magic art,
muted color palette with vivid fire accents, 600x850px, vertical card art
```

---

#### 🃏 金钟罩 (jinzhongzhao) — DEFEND / COMMON / 无属性

**外观描述**：一口金色大钟虚影笼罩着修行者的剪影，钟面上刻有佛家梵文。背景为水墨渲染的青灰色山岚。钟身发出柔和的金色光晕。

**配色方案**：
- 主色：`#C8A96E` 古铜金
- 辅色：`#4A6A8A` 青蓝
- 点缀色：`#FFD700` 光晕金

**AI Prompt**：
```
Chinese ink wash painting, a translucent golden bell shield protecting
a cultivator silhouette, Sanskrit runes on bell surface, misty blue-gray
mountain background, soft golden glow aura, Buddhist protection magic,
gongbi fine details, 600x850px, vertical card art
```

---

#### 🃏 凝神 (ningshen) — SPELL / COMMON / 无属性

**外观描述**：一位修行者盘坐于莲花台上，双手结印，头顶浮现一道清澈的灵光柱。周围水墨晕染出宁静的禅意空间。灵光粒子如萤火般上升。

**配色方案**：
- 主色：`#6B4F82` 靛紫
- 辅色：`#9B8EC0` 淡紫
- 点缀色：`#E8E4DC` 灵光白

**AI Prompt**：
```
Chinese ink wash painting, a meditating cultivator on lotus platform,
hands in mudra, clear spiritual light pillar above head, ink wash meditation
space, floating spirit particles like fireflies, serene zen atmosphere,
gongbi fine-line figure, 600x850px, vertical card art
```

---

#### 🃏 突刺 (tuci) — ATTACK / COMMON / 无属性

**外观描述**：一道凝聚的灵力剑气直刺而出，剑气呈淡青色，撕裂周围空气产生气旋。背景为水墨渲染的竹林。

**配色方案**：
- 主色：`#5B8C6B` 竹叶青
- 辅色：`#E8E4DC` 剑气白
- 点缀色：`#3A4A3A` 墨绿

**AI Prompt**：
```
Chinese ink wash painting, a sharp cyan spirit sword energy thrusting forward,
tearing the air with wind vortex, bamboo forest ink wash background,
martial arts qi technique, dynamic motion, gongbi fine details,
600x850px, vertical card art
```

---

#### 🃏 烈焰闪 (lieyanshan) — ATTACK / UNCOMMON / 火属性

**外观描述**：一条火龙从修行者掌心喷涌而出，火焰呈橙红到深红的渐变，周围空气被烧得扭曲变形。背景为火山/熔岩的暗红色水墨渲染。

**配色方案**：
- 主色：`#FF4500` 炽焰红
- 辅色：`#FF6B00` 橙焰
- 点缀色：`#FFD700` 龙鳞金

**AI Prompt**：
```
Chinese ink wash painting, a fire dragon erupting from cultivator's palm,
orange to deep red flame gradient, heat distortion in the air,
dark red volcanic ink wash background, xianxia fire magic,
dramatic lighting, 600x850px, vertical card art
```

---

#### 🃏 寒冰刺 (hanbingci) — ATTACK / UNCOMMON / 冰属性

**外观描述**：数根晶莹剔透的冰刺从虚空中射出，冰面折射出蓝白色的冷光。冰刺周围飘散着雪花与冰雾。背景为深邃的冰川水墨。

**配色方案**：
- 主色：`#6CB4FF` 冰蓝
- 辅色：`#E0F0FF` 冰白
- 点缀色：`#3C8CE8` 深蓝

**AI Prompt**：
```
Chinese ink wash painting, crystalline ice spikes shooting from void,
blue-white frost refraction, drifting snowflakes and ice mist,
deep glacier ink wash background, ice element magic, cold atmosphere,
frozen water surface detail, 600x850px, vertical card art
```

---

#### 🃏 雷霆斩 (leitingzhan) — ATTACK / UNCOMMON / 雷属性

**外观描述**：一道闪电从天而降劈在剑刃上，剑身泛着紫色电弧。整个画面被闪电照亮，明暗对比强烈。背景是暴风云层与山巅。

**配色方案**：
- 主色：`#8B5CF6` 雷紫
- 辅色：`#A78BFA` 电弧淡紫
- 点缀色：`#F0ECE4` 闪电白

**AI Prompt**：
```
Chinese ink wash painting, a lightning bolt striking down on a sword blade,
purple electric arcs, dramatic high contrast lighting, storm clouds and
mountain peak background, thunder element, xianxia sword technique,
gongbi details on sword, 600x850px, vertical card art
```

---

#### 🃏 九幽毒 (jiuyoudu) — ATTACK / UNCOMMON / 毒属性

**外观描述**：一团墨绿色的毒雾中隐约可见骷髅纹样，毒雾从下往上翻涌，带有不祥的暗紫光泽。背景为幽暗的地下洞穴水墨。

**配色方案**：
- 主色：`#2D5A27` 幽绿
- 辅色：`#6B3A5A` 暗紫
- 点缀色：`#8BC34A` 毒光绿

**AI Prompt**：
```
Chinese ink wash painting, dark green poison mist with hidden skull patterns,
rising from below, ominous purple glow, dark underground cave ink wash
background, xianxia poison art, eerie atmosphere, toxic miasma,
600x850px, vertical card art
```

---

#### 🃏 摄魂术 (shehunshu) — SPELL / UNCOMMON / 无属性

**外观描述**：一个巨大的紫色眼球悬浮在黑暗中，瞳孔中映出灵魂被抽离的虚影。周围有紫色丝线向四周延伸。背景为墨色虚空。

**配色方案**：
- 主色：`#7C3AED` 幽紫
- 辅色：`#C4B5FD` 淡紫
- 点缀色：`#E0D5F5` 光晕

**AI Prompt**：
```
Chinese ink wash painting, a giant purple mystical eye floating in darkness,
pupil reflecting a soul being extracted, purple threads extending outward,
dark void ink wash background, soul magic art, hypnotic and eerie,
ethereal glow, 600x850px, vertical card art
```

---

#### 🃏 玄武盾 (xuanwudun) — DEFEND / UNCOMMON / 无属性

**外观描述**：玄武图腾（龟蛇缠绕）化为一面巨大的灵力护盾，深墨色龟甲纹路上泛着青蓝光。背景为水墨渲染的深海。

**配色方案**：
- 主色：`#2C3E50` 玄墨
- 辅色：`#3498DB` 海蓝
- 点缀色：`#5DADE2` 龟甲光

**AI Prompt**：
```
Chinese ink wash painting, Xuanwu totem (turtle-snake) transformed into
a massive spirit shield, dark ink turtle shell pattern with blue glow,
deep ocean ink wash background, four symbols guardian, mythological,
gongbi fine-line details, 600x850px, vertical card art
```

---

#### 🃏 太清护身 (taiqinghushen) — DEFEND / UNCOMMON / 无属性

**外观描述**：一道清白色光罩笼罩全身，光罩表面流动着道家八卦纹路。周围散发出柔和的仙气。背景为云海之上的水墨山峰。

**配色方案**：
- 主色：`#E8E4DC` 仙光白
- 辅色：`#C8A96E` 八卦金
- 点缀色：`#87CEEB` 仙气蓝

**AI Prompt**：
```
Chinese ink wash painting, a pure white spirit shield covering a cultivator,
flowing Daoist bagua patterns on shield surface, gentle immortal aura,
cloud sea above mountain peaks background, Daoist protection magic,
ethereal atmosphere, 600x850px, vertical card art
```

---

#### 🃏 灵气涌动 (lingqiyongdong) — SPELL / RARE / 无属性

**外观描述**：天地灵气以可见的彩色气旋形式汇聚向中心点，形成一个小型灵气漩涡。灵气呈青/金/紫三色交织。背景为星空与山峦的水墨渲染。

**配色方案**：
- 主色：`#4A6A8A` 灵气青
- 辅色：`#C8A96E` 灵气金
- 点缀色：`#7C3AED` 灵气紫

**AI Prompt**：
```
Chinese ink wash painting, visible spiritual energy vortex swirling
toward center, cyan gold and purple qi intertwining, starry sky above
mountain landscape ink wash background, xianxia energy gathering,
magical and majestic, particle effects, 600x850px, vertical card art
```

---

#### 🃏 破障咒 (pozhangzhou) — SPELL / RARE / 火属性

**外观描述**：一道金色火焰符咒从纸符上飞出，化为无数小火焰粒子冲击前方屏障。符咒碎片如蝶翼般飘散。背景为裂开的石壁。

**配色方案**：
- 主色：`#FFD700` 符咒金
- 辅色：`#E8443C` 破障红
- 点缀色：`#FF8C00` 火花橙

**AI Prompt**：
```
Chinese ink wash painting, golden fire talisman flying from paper charm,
transforming into countless small flame particles breaking through barrier,
talisman fragments floating like butterfly wings, cracked stone wall background,
xianxia talisman magic, golden fire effects, 600x850px, vertical card art
```

---

#### 🃏 五行破 (wuxingpo) — ATTACK / RARE / 全属性

**外观描述**：五行元素（金木水火土）化为五色光芒汇聚于一点，形成一道纯白色的破灭之光。五色光流如丝带般缠绕。背景为虚空破裂的黑洞。

**配色方案**：
- 主色：`#FFFFFF` 纯白（五行合一）
- 辅色：五色渐变（红/蓝/紫/黄/绿）
- 点缀色：`#000000` 虚空黑

**AI Prompt**：
```
Chinese ink wash painting, five elements (metal wood water fire earth) merging
into a single point of pure white destructive light, five-colored ribbons
intertwining, void black hole crack background, ultimate xianxia spell,
cosmic power, dramatic composition, 600x850px, vertical card art
```

---

#### 🃏 五行轮转 (wuxinglunzhuan) — DEFEND / RARE / 无属性

**外观描述**：一个巨大的五行轮盘旋转护身，五行符文在轮盘上依次点亮。轮盘中心发出柔和的金色光芒。背景为太极图的水墨渲染。

**配色方案**：
- 主色：`#C8A96E` 金色轮盘
- 辅色：五色渐变
- 点缀色：`#F0ECE4` 光芒白

**AI Prompt**：
```
Chinese ink wash painting, a large five-element wheel spinning as shield,
five elemental runes lighting up sequentially, golden glow from center,
Taiji diagram ink wash background, Daoist five elements magic,
protective golden light, 600x850px, vertical card art
```

---

#### 🃏 回神诀 (huishenjue) — SPELL / UNCOMMON / 无属性

**外观描述**：修行者额头第三只眼打开，一道清光从天灵盖灌入体内。周围灵气如流水般涌入修行者周身经脉（以光点示意）。背景为雨后天晴的水墨山色。

**配色方案**：
- 主色：`#87CEEB` 清光蓝
- 辅色：`#F0ECE4` 灵光白
- 点缀色：`#4CAF50` 生命绿

**AI Prompt**：
```
Chinese ink wash painting, cultivator's third eye opening on forehead,
clear light pouring from above into body, spiritual energy flowing like
water into meridian paths as light points, post-rain mountain landscape
background, xianxia meditation recovery art, 600x850px, vertical card art
```

---

#### 🃏 火星 (huoxing) — DERIVED / COMMON / 火属性

**外观描述**：一颗小巧的火精灵，像一颗跃动的火星，带有可爱的小眼睛和火焰尾巴。体积比其他卡牌插图更小，更显精巧。背景为暗红色的简单渐变。

**配色方案**：
- 主色：`#FF6B4A` 活力橙红
- 辅色：`#FFD700` 火星金
- 点缀色：`#2A1A1A` 暗底

**AI Prompt**：
```
Chinese ink wash painting, a small cute fire spirit sprite like a bouncing
spark, with tiny cute eyes and flame tail, small and delicate compared
to other card art, dark red gradient background, fire elemental companion,
chibi style spirit, 600x850px, vertical card art
```

---

### 2.5 卡背设计

**外观描述**：纯墨色底上绘有太极阴阳鱼纹样，以金色细线勾勒。四周环绕八卦符号。整体庄重而不失仙侠韵味。

**AI Prompt**：
```
Chinese ink wash painting, card back design, pure dark ink background,
golden fine-line Taiji yin-yang symbol, bagua trigrams around border,
solemn xianxia style, symmetrical composition, gold foil details,
600x850px, vertical card back art
```

---

## 3. 敌人美术设计

### 3.1 敌人通用规格

| 参数 | 值 |
|------|-----|
| 显示尺寸 | 160×120px (游戏内) / 800×600px (源图) |
| 位置 | 敌人区域居中偏上 |
| 血条 | 敌人名下，红色渐变血条 |
| 意图气泡 | 敌人头顶偏左，圆角矩形气泡 |
| 状态图标 | 敌人脚下横排小图标 |

### 3.2 敌人分类视觉规范

#### 普通怪
- 边框：无特殊边框
- 背景：暗色水墨渐变
- 体型：约占画布60-70%

#### 精英怪
- 边框：金色双层边框 + 微光效果
- 背景：暗紫色水墨 + 氛围光
- 体型：约占画布70-80%
- 特殊：名字下有"精英"金标

#### Boss
- 边框：红色金丝边框 + 动态火焰光效
- 背景：裂开的天空 + 雷电/暗云
- 体型：约占画布85-95%
- 特殊：名字下有"Boss"红金标识

### 3.3 全部11种敌人设计详述

---

#### 👹 山狼妖 (wolf_demon) — NORMAL / BEAST

**外观描述**：一头体态巨大的灰狼，毛发中夹杂墨色妖纹，双眼泛红光。脖颈处缠绕着黑色妖气。整体水墨风格，毛发用干笔技法表现。

**配色方案**：
- 主色：`#4A4A4A` 狼灰
- 辅色：`#8B0000` 妖纹红
- 点缀色：`#FF4444` 眼睛红光

**特征标识**：红眼妖纹

**AI Prompt**：
```
Chinese ink wash painting, a large grey wolf demon, ink-textured fur with
dark demon patterns, glowing red eyes, black demonic qi around neck,
dry brush fur technique, beast monster, dark forest background,
xianxia yokai, 800x600px, character art
```

---

#### 👹 蜘蛛精 (spider_spirit) — NORMAL / DEMON

**外观描述**：半人半蛛的女妖，上半身是水墨工笔绘制的妖艳面容，下半身融入蛛丝和蜘蛛腿的剪影。周围有蛛丝网纹的水墨渲染。

**配色方案**：
- 主色：`#2A1A2A` 暗紫
- 辅色：`#8B6A8B` 蛛丝淡紫
- 点缀色：`#FF6B8A` 妖唇粉

**特征标识**：蛛丝网背景、多目

**AI Prompt**：
```
Chinese ink wash painting, half-human half-spider female demon,
gongbi fine-line alluring face, lower body merging into spider legs and
web silhouette, ink wash spider web background, dark purple theme,
xianxia spider spirit, yokai beauty, 800x600px, character art
```

---

#### 👹 树精 (tree_spirit) — NORMAL / SPIRIT

**外观描述**：一棵古树有了灵识，树干中浮现出一个苍老的树人脸谱，枝叶化为长发。树根如血管般嵌入地面。背景为幽静的深林水墨。

**配色方案**：
- 主色：`#2D5A27` 古木绿
- 辅色：`#5A7A3A` 嫩叶绿
- 点缀色：`#8BC34A` 灵光绿

**特征标识**：树人脸谱、发光树根

**AI Prompt**：
```
Chinese ink wash painting, an ancient tree spirit with elderly tree face
emerging from trunk, branches as flowing hair, glowing roots embedding
into ground, serene dark forest ink wash background, nature spirit,
xianxia elemental, 800x600px, character art
```

---

#### 👹 石像鬼 (stone_gargoyle) — NORMAL / GOLEM

**外观描述**：一座长满青苔的石像兽，造型类似石狮子但更狰狞，表面有苔藓和水渍痕迹。石像上裂纹中隐约透出蓝色灵光。

**配色方案**：
- 主色：`#6B6B6B` 石灰
- 辅色：`#3A5A3A` 苔藓绿
- 点缀色：`#5DADE2` 裂缝灵光

**特征标识**：石质纹理、裂缝发光

**AI Prompt**：
```
Chinese ink wash painting, a moss-covered stone gargoyle statue with
fierce expression, moss and water stain textures, blue spirit light
glowing from cracks in stone, Chinese guardian lion inspired design,
dark mountain background, xianxia stone construct, 800x600px, character art
```

---

#### 👹 风魔 (wind_demon) — NORMAL / ELEMENTAL

**外观描述**：一个由旋风构成的人形妖魔，身体透明且模糊，只有核心处可见一团暗色的妖眼。周围卷起的落叶和尘土构成身体轮廓。

**配色方案**：
- 主色：`#9E9E9E` 风灰
- 辅色：`#E8D5A3` 落叶黄
- 点缀色：`#8B0000` 妖眼红

**特征标识**：透明风体、旋风效果

**AI Prompt**：
```
Chinese ink wash painting, a humanoid wind demon made of swirling vortex,
translucent blurry body, only a dark demonic eye visible at core,
swirling leaves and dust forming body outline, wind element yokai,
dynamic motion blur, xianxia elemental demon, 800x600px, character art
```

---

#### 👹 水鬼 (water_ghost) — NORMAL / UNDEAD

**外观描述**：一个溺水者的亡魂，面容苍白浮肿，身穿破烂的古服，身体半浸在墨黑色的水中。从水面伸出枯骨般的手臂。背景为幽暗的水下墨色渲染。

**配色方案**：
- 主色：`#2C3E50` 幽水蓝
- 辅色：`#95A5A6` 苍白肤色
- 点缀色：`#E0E0E0` 骨白

**特征标识**：苍白面容、水浸效果

**AI Prompt**：
```
Chinese ink wash painting, a drowned ghost with pale bloated face,
tattered ancient Chinese robes, body half-submerged in dark ink water,
bony arms reaching from water surface, underwater ink wash background,
undead ghost, eerie and haunting, xianxia water ghost, 800x600px, character art
```

---

#### 👹 火鸦 (fire_crow) — NORMAL / BEAST

**外观描述**：一只通体燃烧的黑鸦，翅膀是展开的火焰，眼睛为金色。飞过时留下火星轨迹。背景为暗红色的夜空。

**配色方案**：
- 主色：`#1A1A1A` 火鸦黑
- 辅色：`#E8443C` 火焰红
- 点缀色：`#FFD700` 眼金

**特征标识**：燃烧翅膀、火星轨迹

**AI Prompt**：
```
Chinese ink wash painting, a black crow engulfed in flames, wings made
of spreading fire, golden eyes, leaving sparks trail when flying,
dark red night sky background, fire element beast, mythical creature,
xianxia fire crow, 800x600px, character art
```

---

#### 👹 土匪修士 (bandit) — NORMAL / HUMAN

**外观描述**：一个粗犷的散修汉子，身穿破旧的灰色道袍，手持一把锈迹斑斑的宽刃刀。面部有伤疤，眼神凶狠。背景为荒山野岭。

**配色方案**：
- 主色：`#4A4A4A` 灰袍
- 辅色：`#8B6914` 刀锈铜
- 点缀色：`#CD5C5C` 伤疤红

**特征标识**：破旧道袍、宽刃刀、伤疤

**AI Prompt**：
```
Chinese ink wash painting, a rough bandit cultivator in tattered grey
Daoist robes, wielding a rusty broadsword, facial scar and fierce eyes,
wild mountain landscape background, xianxia rogue cultivator,
gongbi fine-line face, 800x600px, character art
```

---

#### 👹 千年蛇妖 (snake_demon) — ELITE / DEMON / BEAST

**外观描述**：一条巨大的青色蟒蛇盘踞于岩石之上，蛇首为人面，面容妖冶，长发如瀑。蛇身覆盖翠绿鳞片，在阳光下泛出青色光泽。背景为山涧溪流的工笔。

**配色方案**：
- 主色：`#1B5E20` 蛇青绿
- 辅色：`#4CAF50` 鳞翠绿
- 点缀色：`#FF6B8A` 人面妖唇

**特征标识**：人面蛇身、翠绿鳞片、盘踞姿态

**AI Prompt**：
```
Chinese ink wash painting, a giant green python coiled on rocks,
snake head with beautiful alluring human female face, cascading long hair,
emerald green scales reflecting cyan light, mountain stream gongbi background,
xianxia snake demon elite monster, magnificent and terrifying,
800x600px, character art
```

---

#### 👹 邪修散修 (evil_cultivator) — ELITE / HUMAN

**外观描述**：一个身穿墨色长袍的邪修，面容阴鸷，眼窝深陷发出紫色邪光。周身环绕着黑紫色的魔气。手中悬浮着暗色的魔珠。背景为阴森的废弃庙宇。

**配色方案**：
- 主色：`#1A1A2A` 墨袍黑紫
- 辅色：`#7C3AED` 魔气紫
- 点缀色：`#FF4444` 邪眼红

**特征标识**：紫色魔气、邪光双眼、魔珠

**AI Prompt**：
```
Chinese ink wash painting, an evil cultivator in dark purple-black robes,
sinister face with sunken eyes glowing purple, dark demonic qi swirling
around body, dark magic orb floating in hand, abandoned temple background,
xianxia dark cultivator, elite enemy, 800x600px, character art
```

---

#### 👑 魔修劫雷 (magic_robber) — BOSS / DEMON

**外观描述**：一个身披雷电铠甲的魔修巨人，全身被紫色闪电环绕。面容狰狞，双眼为纯黑色深渊。一手持雷锤，一手持魔盾。身后是裂开的天空与紫色雷暴。体型压迫感极强。

**配色方案**：
- 主色：`#1A0A2A` 魔甲深紫
- 辅色：`#8B5CF6` 雷电紫
- 点缀色：`#FFD700` 铠甲金线

**特征标识**：雷电铠甲、雷锤魔盾、裂天背景、巨大体型

**AI Prompt**：
```
Chinese ink wash painting, a towering dark cultivator in lightning armor,
body wreathed in purple lightning bolts, terrifying face with black abyss
eyes, holding thunder hammer and dark shield, cracked sky with purple
thunderstorm behind, imposing colossal figure, xianxia boss, epic scale,
dramatic lighting, 800x600px, character art
```

---

## 4. UI 视觉设计

### 4.1 战斗场景 UI (BattleScene)

#### 布局结构 (1280×720 参考)

```
┌─────────────────────────────────────────────────────┐
│ 回合: 1                                    [战斗日志]│
│                                                     │
│ ┌───玩家信息──┐     ┌───敌人区域──────────────┐     │
│ │ HP: 30/30   │     │    敌人名称              │     │
│ │ 真元: 3/3   │     │    ████████ HP条         │     │
│ │ 护盾: 0     │     │    HP: 50/50             │     │
│ │ 抽/弃: 10/0 │     │    [意图: ⚔攻击 8]       │     │
│ └─────────────┘     │                          │     │
│                      │    ┌──────────────┐      │     │
│                      │    │              │      │     │
│                      │    │   敌人立绘    │      │     │
│                      │    │              │      │     │
│                      │    └──────────────┘      │     │
│                      │    [状态: 🏷×2]           │     │
│                      └──────────────────────────┘     │
│                                                     │
│ ┌────手牌区──────────────────────────────────────┐   │
│ │  [牌1] [牌2] [牌3] [牌4] [牌5]                  │   │
│ └────────────────────────────────────────────────┘   │
│                                         [结束回合]    │
└─────────────────────────────────────────────────────┘
```

#### 面板视觉规范

**背景**：
- 全屏底色：`#140E1C` 深墨紫
- 叠加水墨山脉纹理（低透明度 0.1）
- 底部微弱金色光晕渐变

**玩家信息面板**：
- 位置：左上角
- 尺寸：240×85px
- 背景：`rgba(20, 14, 28, 0.85)` 半透明墨色 + 金色细边框 1px
- 圆角：6px
- HP 文字：`#28A745` 安全 / `#FF4444` 低位(<30%) / `#FF8C00` 中位(<60%)
- 真元图标：水滴形水晶，`#3C8CE8` 蓝色
- 护盾图标：盾形，`#5DADE2` 浅蓝

**敌人区域**：
- 位置：画面中央偏上
- 背景透明，敌人立绘为主体
- HP条：宽300px，高20px，红色渐变 `#DC3545` → `#8B0000`
- HP条边框：金色 1px
- 意图气泡：
  - 尺寸：自适应文字，最小 120×40px
  - 背景：`rgba(60, 50, 80, 0.9)` 暗紫色 + 金色细边框
  - 攻击意图：红色图标 ⚔
  - 防御意图：蓝色图标 🛡
  - 强化意图：黄色图标 ⬆
  - 施法意图：紫色图标 ✦
  - 未知意图：灰色 ??? 图标

**手牌区**：
- 位置：底部
- 背景透明
- 卡牌排列：HBox，间距 -40px（扇形重叠效果）
- 选中状态：卡牌上移 20px + 金色外发光
- 悬停状态：卡牌上移 10px + 微弱光晕
- 不可出牌状态：灰度 50% + 降低透明度

**结束回合按钮**：
- 位置：右下角
- 尺寸：200×60px
- 背景：渐变 `#C8A96E` → `#A07D3E`（金色）
- 文字：`#1A2832` 深色
- Hover：亮度+10%
- Disabled：灰度 60%

**战斗日志**：
- 位置：右侧
- 宽度：280px
- 背景：`rgba(15, 10, 20, 0.8)` 深色半透明
- 文字颜色随类型变化（白/红/蓝/金）
- 自动滚到底部

**胜利/失败结算面板**：
- 居中弹出，背景 `rgba(20, 14, 28, 0.95)`
- 金色边框 2px
- 胜利：标题 `#FDE68A` 金色 + "⚔ 战斗胜利！"
- 失败：标题 `#DC3545` 红色 + "☠ 战斗失败！"

### 4.2 世界地图 UI (WorldMapScene)

#### 布局结构

```
┌─────────────────────────────────────────────────────┐
│ 练气 - 第12层/20层                                   │
│                                                     │
│ ┌───信息面板──┐                                      │
│ │ 练气 第12层  │     ┌───节点区域──────────────┐     │
│ │ HP: 22/30   │     │                         │     │
│ │ 灵气: 38    │     │  [⚔] ── [💀] ── [📜]   │     │
│ │ 功法:       │     │       │                 │     │
│ │  静心诀 L2  │     │      [⚔]              │     │
│ │  烈焰诀 L1  │     │                         │     │
│ └─────────────┘     └─────────────────────────┘     │
│                                                     │
│ ┌───节点详情──┐                              [修炼]  │
│ │ 敌人: 蜘蛛精 │                                      │
│ │ HP: 22      │                                      │
│ │ 类型: 战斗  │                                      │
│ └─────────────┘                                      │
│                               [进入节点]              │
└─────────────────────────────────────────────────────┘
```

#### 节点视觉规范

**节点类型图标与配色**：

| 类型 | 图标 | 节点色 | 连线色 |
|------|------|--------|--------|
| BATTLE | ⚔ 剑形 | `#8B4513` 褐红 | `#4A3020` 暗褐 |
| ELITE | 💀 骷髅 | `#D4A04A` 金褐 | `#6A5020` 暗金 |
| BOSS | 👑 皇冠 | `#DC3545` 红 | `#8B0000` 暗红 |
| EVENT | 📜 卷轴 | `#3C8CE8` 蓝 | `#2A5A8A` 暗蓝 |
| REST | 🏔 山峰 | `#4CAF50` 绿 | `#2A6A30` 暗绿 |
| SHOP | 🏪 钱袋 | `#FF9800` 橙 | `#8A5A00` 暗橙 |
| BREAKTHROUGH | ★ 星芒 | `#FFD700` 金 | `#8A7A00` 暗金 |

**节点样式**：
- 尺寸：120×80px 圆角矩形
- 背景：深色半透明 + 金色细边框
- 未访问：正常显示
- 已访问：降低透明度 0.4 + 禁用
- 当前可选：金色外发光脉冲
- 选中：放大 1.1x + 明显金色边框

**连线**：
- 宽度：3px
- 样式：虚线（5px线 + 3px间隔）
- 已走过：实线 + 淡化
- 节点间用贝塞尔曲线连接

### 4.3 修炼场景 UI (CultivationScene)

#### 三栏布局

```
┌───────────┐  ┌───────────────┐  ┌──────────────┐
│ 当前状态    │  │ 操作           │  │ 装备/库存     │
│           │  │               │  │              │
│ 境界: 练气  │  │ [冲击瓶颈]    │  │ 法宝装备 ×3   │
│ 层数: 12   │  │               │  │ ┌─┐┌─┐┌─┐   │
│ HP: 22/30  │  │ [升功法层]    │  │ └─┘└─┘└─┘   │
│ 灵气: 38   │  │ ├ 静心诀 L2  │  │              │
│           │  │ └ 烈焰诀 L1  │  │ 灵宠 ×1      │
│ 功法:      │  │               │  │ ┌─────┐      │
│ 静心诀 L2  │  │ [服用灵药]    │  │ │玉兔  │      │
│ 烈焰诀 L1  │  │               │  │ └─────┘      │
│           │  │               │  │              │
│ Debuff:    │  │               │  │ 灵药库存:     │
│ 轻伤 ×1    │  │               │  │ 回血丹 ×2     │
└───────────┘  └───────────────┘  │ 凝气丹 ×1     │
                                └──────────────┘
```

**视觉规范**：
- 整体背景：`#140E1C` 深墨紫
- 三个面板各自独立，间距 20px
- 面板背景：`rgba(25, 20, 35, 0.9)` + 金色边框
- 冲击瓶颈按钮：大号金色按钮，需要灵气足够时才高亮
- 功法进度条：蓝/紫渐变条，显示当前层数/满层数
- 法宝装备槽：3个菱形槽位，空槽虚线框，已装备显示图标

### 4.4 叙事场景 UI (StoryScene)

#### AVG 对话框布局

```
┌──────────────────────────────────────────┐
│                                          │
│  ┌────背景图──────────────────────────┐  │
│  │                                   │  │
│  │        ┌──立绘──┐                 │  │
│  │        │        │                 │  │
│  │        │  NPC   │                 │  │
│  │        └────────┘                 │  │
│  │                                   │  │
│  └───────────────────────────────────┘  │
│                                          │
│  ┌────对话框─────────────────────────┐  │
│  │ [角色名]                           │  │
│  │ "文字内容，逐字显示..."              │  │
│  │                                   │  │
│  │ ┌──选项1──┐  ┌──选项2──┐          │  │
│  │ └─────────┘  └─────────┘          │  │
│  └───────────────────────────────────┘  │
│                              [点击继续]  │
└──────────────────────────────────────────┘
```

**视觉规范**：
- 背景图：全屏覆盖，可加暗色渐变遮罩(vignette)增强对话框可读性
- 立绘位置：画面中偏左或偏右（多角色时左右分布）
- 对话框：
  - 位置：底部，高度占屏幕 25-30%
  - 背景：`rgba(10, 8, 15, 0.85)` + 金色上边框 2px
  - 角色名：左上角，`#C8A96E` 金色，楷体
  - 文字：白色宋体，18px，typewriter效果(每字30ms)
  - 旁白模式：无名，文字居中，斜体
- 选项按钮：
  - 金色边框，深色填充
  - Hover：背景变亮 + 金色发光
  - 尺寸：自适应文字，最小 150×40px

### 4.5 死亡场景 UI (DeathScene)

**视觉规范**：
- 背景：全屏陨落CG（灰黑水墨风格，碎裂的天空意象）
- 墓志铭文字：居中，`#E8E4DC` 白色，逐字显示
- 回顾列表：左侧，半透明面板
- "重新开始"按钮：居中下方，红色调暗金边框
- 整体氛围：庄重、沉寂、水墨灰调

### 4.6 通用 UI 组件规范

#### 按钮样式

| 状态 | 主按钮(金色) | 次按钮(暗色) | 危险按钮(红色) |
|------|------------|------------|-------------|
| 正常 | `#C8A96E`→`#A07D3E` 渐变 | `#2A2040` + 金边 | `#8B2020`→`#DC3545` 渐变 |
| Hover | 亮度+15% | 背景变亮 | 亮度+15% |
| Pressed | 亮度-10% | 亮度-10% | 亮度-10% |
| Disabled | 灰度+50% | 灰度+50% | 灰度+50% |
| 圆角 | 8px | 8px | 8px |

#### HP条样式

| 区域 | 颜色 | 边框 |
|------|------|------|
| 玩家 | `#28A745`→`#16A34A` 绿渐变 | 金色 1px |
| 敌人 | `#DC3545`→`#8B0000` 红渐变 | 金色 1px |
| 低位(<30%) | `#DC3545` 闪烁红 | 金色 1px |

#### 数值标签
- HP变化：红色(-) / 绿色(+) 浮动文字，1秒后淡出
- 护盾变化：蓝色(+) 浮动文字
- 真元变化：金色浮动文字

---

## 5. 背景美术设计

### 5.1 背景规格

| 参数 | 值 |
|------|-----|
| 画布尺寸 | 1280×720px (全屏源图) |
| 风格 | 水墨全景背景，可叠加暗色渐变遮罩 |
| 格式 | PNG (支持透明遮罩) |

### 5.2 背景清单

---

#### 🏔 仙山晨曦 (story_mountain) — 开局intro背景

**构图描述**：远山层叠，晨雾缭绕，山巅有一座古观若隐若现。近处有石阶小路蜿蜒向上。

**氛围关键词**：晨曦、希望、静谧、仙境

**光影方向**：左上方柔和晨光，金色暖调

**色彩情绪**：青金主调，象征修仙之路的开始

**AI Prompt**：
```
Chinese ink wash landscape painting, layered misty mountains at dawn,
ancient temple barely visible on peak, stone path winding upward,
morning mist, golden sunrise light from top-left, serene and hopeful,
xianxia immortal mountain, panoramic background, 1280x720px,
atmospheric perspective
```

---

#### 🏯 宗门大殿 (story_sect_hall) — 青云宗相关剧情

**构图描述**：宏伟的宗门大殿内部，大殿深处有高台宝座，两侧立有青铜烛台。殿柱上刻有符文。

**氛围关键词**：庄严、肃穆、气势

**光影方向**：烛火暖光从两侧照入，中央较暗

**色彩情绪**：暖金主调，庄重而不失温暖

**AI Prompt**：
```
Chinese ink wash painting interior, grand cultivation sect hall,
throne platform in the distance, bronze candle stands on both sides,
talisman runes on pillars, warm candlelight illumination from sides,
solemn and imposing, xianxia sect architecture, 1280x720px,
interior panoramic background
```

---

#### 🌲 山间小径 (battle_forest) — 野外战斗背景

**构图描述**：一条林间小路，两侧古木参天，地面覆盖落叶和苔藓。远处有一道瀑布。

**氛围关键词**：幽静、危险、自然

**光影方向**：树冠间隙洒下的斑驳日光

**色彩情绪**：青绿主调，自然幽深

**AI Prompt**：
```
Chinese ink wash painting, forest path with ancient towering trees,
fallen leaves and moss on ground, distant waterfall, dappled sunlight
through canopy, quiet but dangerous, nature atmosphere,
xianxia wild forest, battle arena background, 1280x720px,
atmospheric landscape
```

---

#### 🏔️ 悬崖绝壁 (battle_cliff) — 高难度战斗背景

**构图描述**：狭窄的山崖边缘，身后是万丈深渊和云海。天空有暗红色的雷云积聚。

**氛围关键词**：险峻、压迫、天劫

**光影方向**：从上方打下的冷光 + 侧面闪电

**色彩情绪**：暗紫红主调，压迫感

**AI Prompt**：
```
Chinese ink wash painting, narrow cliff edge with abyss and sea of
clouds behind, dark red thunderstorm clouds gathering in sky,
cold light from above with side lightning, perilous and oppressive,
xianxia cliff battle arena, dramatic weather, 1280x720px,
atmospheric landscape
```

---

#### ☠️ 幽冥深渊 (death_abyss) — 死亡场景背景

**构图描述**：无底的黑暗深渊，天空碎裂如镜面，碎裂处透出灰白色的光。飘散的魂魄如萤火虫般消散。

**氛围关键词**：寂灭、陨落、虚无

**光影方向**：碎裂处透出的灰白冷光

**色彩情绪**：灰黑主调，极简，庄重

**AI Prompt**：
```
Chinese ink wash painting, bottomless dark abyss, sky shattering like
broken mirror, pale light seeping through cracks, scattered souls
dissolving like fireflies, silence and desolation, death scene,
xianxia underworld, minimal and solemn, 1280x720px, atmospheric
```

---

## 6. 特效描述

### 6.1 战斗特效

#### 攻击命中特效
- **触发条件**：攻击牌打出命中敌人
- **运动轨迹**：从手牌区 → 敌人立绘位置的弧线运动
- **持续时间**：0.5s
- **色彩变化**：
  - 火属性：红→橙 粒子爆散
  - 冰属性：蓝白 冰晶碎片飞散
  - 雷属性：紫色 闪电链式闪烁
  - 普通属性：白色 简单闪光

#### 护盾获得特效
- **触发条件**：防御牌打出
- **运动轨迹**：从手牌区 → 玩家信息面板的光圈扩散
- **持续时间**：0.3s
- **色彩变化**：蓝色光圈向外扩散渐隐

#### 受伤特效
- **触发条件**：角色受到伤害
- **运动轨迹**：目标位置红色闪光 + 画面微震(0.1s)
- **持续时间**：0.2s
- **色彩变化**：红色闪光

#### 浮动数字特效
- **触发条件**：伤害/护盾/真元变化时
- **运动轨迹**：目标位置向上飘动 → 1秒后淡出
- **持续时间**：1s
- **色彩变化**：伤害=红、护盾=蓝、回血=绿、真元=金

#### 敌人意图切换特效
- **触发条件**：新回合开始
- **运动轨迹**：旧意图气泡淡出 → 新意图气泡淡入
- **持续时间**：0.3s (淡出) + 0.3s (淡入)

### 6.2 叙事特效

#### Typewriter 文字效果
- **速度**：每字 30ms
- **音效**：可选轻"嘀"声
- **点击跳过**：立即显示全部文字

#### 选项出现效果
- **运动轨迹**：从下方滑入 + 淡入
- **持续时间**：0.3s
- **错开延迟**：每个选项延迟 0.1s

#### 场景转场效果
- **触发条件**：SceneFrame 切换背景
- **效果**：淡出旧背景 → 淡入新背景（交叉淡入淡出）
- **持续时间**：0.5s

---

## 7. NPC 立绘设计

### 7.1 NPC 立绘规格

| 参数 | 值 |
|------|-----|
| 画布尺寸 | 400×600px (源图) |
| 显示高度 | 约屏幕 60-70% |
| 风格 | 水墨工笔人物 |
| 变体数 | 每角色 基础1 + 表情2-3 |
| MVP 变体 | 仅做"正面(默认)"+"微笑"+"严肃"3种 |

### 7.2 NPC 清单

---

#### 👤 老者 (elder) — intro 剧情 NPC

**外观描述**：白发白须的老修士，身穿青色道袍，手持拂尘。面容慈祥，目光深邃。

**配色方案**：
- 主色：`#3A6A6A` 青色道袍
- 辅色：`#E8E4DC` 白发白须
- 点缀色：`#C8A96E` 拂尘金柄

**表情变体**：
1. 默认：慈祥微笑
2. 微笑：欣慰点头
3. 严肃：凝重告诫

**AI Prompt (基础)**：
```
Chinese ink wash gongbi painting, elderly immortal cultivator portrait,
white hair and long white beard, cyan Daoist robes, holding horsetail
whisk, kind face with deep wise eyes, xianxia elder character,
upper body portrait, clean background, 400x600px, character art
```

---

#### 👤 路人修士 (traveler) — qi_1 等剧情 NPC

**外观描述**：一个年轻修士，身穿朴素灰色道袍，背负一把剑，面容坚毅。代表修仙路上的同行者。

**配色方案**：
- 主色：`#6A6A6A` 灰色道袍
- 辅色：`#4A4A4A` 剑鞘黑
- 点缀色：`#5DADE2` 剑穗蓝

**表情变体**：
1. 默认：平静淡然
2. 微笑：友好招呼
3. 惊讶：震惊表情

**AI Prompt (基础)**：
```
Chinese ink wash gongbi painting, young cultivator portrait, plain grey
Daoist robes, sword on back with blue tassel, determined calm face,
xianxia traveler character, upper body portrait, clean background,
400x600px, character art
```

---

#### 👤 反派 (villain) — qi_2 / pre_boss 剧情 NPC

**外观描述**：一个面覆半截面具的神秘人物，身穿黑色长袍，只露出一双冰冷的眼睛。气质危险而压迫。

**配色方案**：
- 主色：`#1A1A1A` 黑袍
- 辅色：`#8B2020` 面具红纹
- 点缀色：`#7C3AED` 眼光紫

**表情变体**：
1. 默认：冷峻俯视
2. 轻蔑：嘲弄
3. 狂怒：面具裂缝露出狰狞面容

**AI Prompt (基础)**：
```
Chinese ink wash gongbi painting, mysterious villain portrait, half-face
black mask with red patterns, only cold eyes visible, black flowing robes,
dangerous and oppressive presence, xianxia antagonist, upper body portrait,
dark background, 400x600px, character art
```

---

## 8. 切图与资源规范

### 8.1 文件命名

```
art/
  cards/
    fireball.png          # 卡牌插图 (600x850)
    jinzhongzhao.png
    ...
    card_back.png          # 卡背
  enemies/
    wolf_demon.png         # 敌人立绘 (800x600)
    spider_spirit.png
    ...
  portraits/
    elder_default.png      # NPC立绘 (400x600)
    elder_smile.png
    elder_serious.png
    traveler_default.png
    villain_default.png
    ...
  bg/
    story_mountain.png     # 背景 (1280x720)
    story_sect_hall.png
    battle_forest.png
    battle_cliff.png
    death_abyss.png
  ui/
    frame_common.png      # 普通卡牌边框
    frame_uncommon.png    # 稀有卡牌边框
    frame_rare.png        # 珍贵卡牌边框
    panel_bg.png          # 通用面板背景
    btn_primary.png       # 主按钮背景
    btn_secondary.png     # 次按钮背景
    hp_bar_player.png     # 玩家HP条
    hp_bar_enemy.png      # 敌人HP条
    mana_crystal.png      # 真元图标
    shield_icon.png       # 护盾图标
    intent_attack.png     # 攻击意图图标
    intent_defend.png     # 防御意图图标
    intent_buff.png       # 强化意图图标
    intent_cast.png       # 施法意图图标
    intent_unknown.png    # 未知意图图标
    node_battle.png       # 战斗节点图标
    node_elite.png        # 精英节点图标
    node_boss.png         # Boss节点图标
    node_event.png        # 事件节点图标
    node_rest.png         # 休息节点图标
    node_shop.png         # 商人节点图标
    node_breakthrough.png # 突破节点图标
  effects/
    hit_fire.png          # 火属性命中特效帧
    hit_ice.png           # 冰属性命中特效帧
    hit_lightning.png     # 雷属性命中特效帧
    hit_normal.png        # 普通命中特效帧
    shield_gain.png       # 护盾获得特效帧
    damage_flash.png      # 受伤闪红
    damage_number_red.png # 浮动伤害数字
    damage_number_blue.png# 浮动护盾数字
    damage_number_green.png# 浮动回血数字
```

### 8.2 切图标准

| 资源类型 | 源图尺寸 | 格式 | 压缩 |
|---------|---------|------|------|
| 卡牌插图 | 600×850 | PNG-8 | 质量85% |
| 敌人立绘 | 800×600 | PNG-8 | 质量85% |
| NPC立绘 | 400×600 | PNG-8 | 质量90% |
| 背景图 | 1280×720 | PNG-8 | 质量80% |
| UI面板 | 原始尺寸 | PNG-8 | 质量90% |
| 特效帧 | 原始尺寸 | PNG-8 | 质量90% |
| 图标 | 64×64 | PNG-8 | 质量95% |

### 8.3 Godot 导入设置

- **Texture Filter**：Linear (抗锯齿)
- **Mipmaps**：开启（缩放时避免锯齿）
- **Compression**：VRAM Compressed
- **2D 导入**：开启 Texture Region（支持九宫切分面板）

---

## 9. 优先级与 MVP 简化方案

### 9.1 实现优先级

| 优先级 | 内容 | 原因 |
|--------|------|------|
| **P0** | 卡牌类型颜色区分 + 数值文字 | 核心可玩性必须 |
| **P0** | 敌人颜色/类型区分 | 玩家识别敌人 |
| **P0** | HP条 + 意图显示 | 核心战斗反馈 |
| **P0** | 面板基础样式（颜色+边框+半透明） | 统一视觉基础 |
| **P1** | 卡牌插图（18张） | 视觉品质大幅提升 |
| **P1** | 敌人立绘（11种） | 战斗沉浸感 |
| **P1** | 背景图（5张） | 场景氛围 |
| **P1** | 节点图标（7种） | 地图可读性 |
| **P2** | NPC 立绘（3角色×3变体） | 剧情沉浸感 |
| **P2** | UI 图标（真元/护盾/意图） | 细节打磨 |
| **P2** | 特效帧（命中/护盾/浮动数字） | 战斗打击感 |
| **P3** | 卡牌边框稀有度区分 | 收集感 |
| **P3** | 场景转场特效 | 流畅体验 |
| **P3** | 完整 typewriter + 音效 | 剧情氛围 |

### 9.2 MVP 简化方案（无 AI 绘图时）

如果 AI 生成工具暂不可用，以下为最小可用方案：

1. **卡牌**：保留当前颜色文字方案（Button + 颜色文字），增加：
   - 深色面板底色
   - 类型对应边框色
   - 真元费用左上角显示
   - 稀有度角标

2. **敌人**：用带颜色的 TextureRect 占位 + 敌人名称文字
   - 普通：灰底 + 名称
   - 精英：金边 + 名称
   - Boss：红边 + 名称

3. **背景**：继续使用纯色 ColorRect + 暗色渐变
   - 战斗：`#140E1C` 深墨紫
   - 叙事：`#0A0608` 深黑紫

4. **UI 面板**：统一半透明深色 + 金色边框 StyleBox

5. **节点图标**：使用 emoji/unicode 符号 + 圆角按钮样式

---

## 10. 总结

### MVP 美术资产总量

| 类型 | 数量 | 说明 |
|------|------|------|
| 卡牌插图 | 18张 + 1张卡背 | 600×850px |
| 敌人立绘 | 11种 | 800×600px |
| NPC 立绘 | 3角色 × 3变体 = 9张 | 400×600px |
| 背景图 | 5张 | 1280×720px |
| UI 图标 | ~20个 | 64×64px |
| 特效帧 | ~8组 | 帧动画 |
| UI 面板 | ~10个 | 九宫切分 |

### AI 生成可执行方案

本文档中所有 **AI Prompt** 均可直接复制到以下工具使用：
- **ComfyUI** (LTX-auto-MV)：使用 LTX-Video + ControlNet 管线
- **Midjourney**：添加 `--ar 3:4` 或 `--ar 9:16` 参数
- **Stable Diffusion**：搭配 Chinese Ink Wash LoRA + 角色参考

### 下一步行动

1. P0 UI 基础样式可立即在 Godot 中通过 StyleBox 实现
2. P1 卡牌/敌人插图可用 AI 工具批量生成
3. P2 NPC 立绘需配合剧本写作师确认角色描述后制作
4. 所有资源完成后统一导入 Godot 项目并替换占位资源
