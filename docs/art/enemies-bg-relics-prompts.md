# 一世仙 · 敌人/战斗背景/法宝 ComfyUI 提示词

> **模型**：Flux.1-schnell-fp8（本地 ComfyUI，4步蒸馏版）
> **核心原则**：Flux 使用自然语言描述，不是逗号标签堆砌。
> **不要加**：quality boosters（masterpiece, 8k, best quality 等对 Flux 无效）
> **不要用**：hex 色值，改用颜色名称描述

---

## 通用设置

| 参数 | 推荐值 | 说明 |
|------|--------|------|
| 采样器 | euler | schnell 专用 |
| 谦度器 | simple | schnell 专用 |
| Steps | **4** | schnell 4步蒸馏 |
| CFG | **1.0** | Flux 必须为 1.0 |
| 降噪 | 1.0 | 纯文生图 |
| 负向提示词 | 空 | schnell 不需要 |

---

## 一、敌人立绘提示词（832x1216 竖版）

> 敌人立绘是竖版全身构图，暗色背景便于后期抠图去背景做透明PNG精灵图。
> 生成后用 Photoshop 去除背景，导出为透明PNG。
> 在 Godot 中用 TextureRect 加载，`stretch_mode = KEEP_ASPECT_CENTERED`。

### 1.1 山狼妖 shanlangyao — 普通/妖兽

**英文**：
```
A demonic mountain wolf spirit standing on rocky ground, snarling with glowing crimson eyes. Its fur is dark gray with streaks of blood-red running along its spine and tail. The wolf is larger than a normal wolf, about twice the size, with elongated fangs and claws that gleam with a faint red aura. Dark mist swirls around its paws. Its body has subtle spirit energy patterns visible on its fur, like faint red glowing veins. The background is pure dark black, providing strong contrast for the figure. The style is a blend of traditional Chinese ink wash painting and modern fantasy game art, with rich textures and dramatic lighting. Painted illustration quality, not photographic.
```

**中文**：
```
一只妖化的山狼精站在岩石地面上，龇牙咧嘴，眼中闪烁着赤红妖光。它的毛皮呈暗灰色，脊背和尾巴上有血红色条纹。这只狼比普通狼大约两倍，獠牙伸长，爪子泛着微弱的红色灵气光环。暗色雾气在爪下翻涌。毛皮上有隐约可见的灵气纹路，如同微弱发光的红色脉络。背景为纯暗黑色，提供强烈对比突出形象。风格融合传统中国水墨画与现代幻想游戏美术，丰富纹理与戏剧性光照。绘画插画质感，而非照片。
```

### 1.2 蜘蛛精 zhizhujing — 普通/妖兽

**英文**：
```
A humanoid spider demon creature with eight slender legs extending from a dark purple-black body, standing in an eerie pose with front legs raised threateningly. Its upper body has a vaguely feminine silhouette with pale violet skin, multiple glowing red eyes arranged in a cluster on its face, and mandibles dripping with dark venom. Translucent purple web threads extend from its spinnerets. Its body is covered in dark purple chitin plates with faint iridescent patterns. The background is pure dark black, providing strong contrast. The style blends Chinese ink wash painting textures with modern fantasy game art, rich textures and atmospheric lighting. Painted illustration quality, not photographic.
```

**中文**：
```
一只人形蜘蛛妖，八条细长节肢从暗紫黑色身体伸出，前肢举起呈威胁姿态。上半身有隐约的女性轮廓，苍白紫色的皮肤，面部簇生多只发光红眼，颚部滴落暗色毒液。半透明紫色蛛丝从吐丝器延伸。身体覆盖暗紫色甲壳板，带有隐约的虹彩纹路。背景为纯暗黑色，提供强烈对比。风格融合中国水墨画纹理与现代幻想游戏美术，丰富纹理与氛围性光照。绘画插画质感，而非照片。
```

### 1.3 树精 shujing — 普通/妖兽

**英文**：
```
A massive tree spirit creature, an ancient tree twisted into a humanoid form. Its body is a thick trunk with bark textured like ancient wood, and its arms are long gnarled branches extending outward like tentacles. Roots dig into the ground beneath it, and its head is a twisted crown of dead branches with a single glowing green eye in the center of the trunk where a face would be. Moss and tiny spirit mushrooms grow on its bark. Green spirit energy pulses faintly through its wooden veins. The background is pure dark black. The style blends Chinese ink wash painting textures with modern fantasy game art, rich textures. Painted illustration quality.
```

**中文**：
```
一个巨大的树精生物，一棵古树扭曲为人形。身体是粗壮树干，树皮纹理如古木，双臂是伸出的扭曲枝干如触手。根须扎入地面，头部是扭曲枯枝冠，树干中央（面部位置）有一只发光的绿色独眼。苔藓和小灵菌生长在树皮上。绿色灵气在木质脉络中微微脉动。背景为纯暗黑色。风格融合中国水墨画纹理与现代幻想游戏美术，丰富纹理。绘画插画质感。
```

### 1.4 石像鬼 shixianggui — 普通/造物

**英文**：
```
A stone gargoyle creature standing upright on ruined temple ground. Its body is carved from dark gray stone with visible chisel marks and ancient weathering cracks. Its wings are folded behind it, made of stone slabs with carved feather patterns. Its face is a fearsome demonic visage with a wide gaping mouth and hollow eye sockets that glow with faint amber light from within. Its fists are massive stone blocks, ready to strike. The stone surface has faint runic carvings that pulse with dim golden light. The background is pure dark black. The style blends Chinese ink wash painting textures with modern fantasy game art, rich textures. Painted illustration quality.
```

**中文**：
```
一只石像鬼直立站在破败庙宇地面上。身体由暗灰色石头雕成，可见凿痕和古风化裂纹。翅膀折叠于背后，石板雕刻羽翼纹。面部是恐怖的鬼面，张口空洞眼眶内散发微弱琥珀色光。拳头是巨大的石块，蓄势待击。石面有隐约的符文刻痕，微弱金光脉动。背景为纯暗黑色。风格融合中国水墨画纹理与现代幻想游戏美术，丰富纹理。绘画插画质感。
```

### 1.5 风魔 fengmo — 普通/元素

**英文**：
```
A wind demon spirit, a semi-translucent humanoid figure made entirely of swirling wind and compressed air. Its body is mostly invisible, only visible as a faint outline of distorted air currents and shifting pressure zones. Its face is a mask of condensed air with two glowing cyan-white eyes. Its arms extend into visible wind blade vortexes that cut through anything nearby. Small debris and leaves spiral perpetually around its core. Its form shifts and flows constantly, never fully solid. The background is pure dark black. The style blends Chinese ink wash painting textures with modern fantasy game art. Painted illustration quality.
```

**中文**：
```
一个风魔灵体，半透明人形由盘旋的风和压缩空气构成。身体几乎不可见，仅以扭曲气流和压力变化区的模糊轮廓呈现。面部是凝聚的气流面具，双眼发光的青白色。双臂延伸为可见的风刃漩涡。碎叶和灰尘围绕核心永恒旋绕。形体不断流动变幻，从不完全凝固。背景为纯暗黑色。风格融合中国水墨画纹理与现代幻想游戏美术。绘画插画质感。
```

### 1.6 水鬼 shuigui — 普通/鬼魂

**英文**：
```
A water ghost rising from dark murky water, its body translucent and dripping with black water. Its form is a drowned human silhouette, bloated and pale bluish-white, with hollow dark eye sockets that emit faint blue-green phosphorescent light. Long wet hair hangs in tangled strands over its face. Water continuously drips from its outstretched claw-like hands. Dark tendrils of water extend from its lower body, connecting it to the water below. Its expression is cold and menacing. The background is pure dark black. The style blends Chinese ink wash painting textures with modern fantasy game art, atmospheric lighting. Painted illustration quality.
```

**中文**：
```
一个水鬼从暗浊水面升起，身体半透明，滴落黑色水液。形体是溺亡者剪影，膨胀苍白蓝白色，空洞眼眶散发微弱蓝绿磷光。湿长发纠缠垂面。水液从伸出的爪状双手持续滴落。暗色水触须从下半身延伸，连接下方水面。表情冷酷凶险。背景为纯暗黑色。风格融合中国水墨画纹理与现代幻想游戏美术，氛围性光照。绘画插画质感。
```

### 1.7 鸦 huoya — 普通/妖兽/火

**英文**：
```
A demonic fire crow perched on a burning branch, larger than a normal crow with wingspan about three feet wide. Its feathers are black with deep crimson edges that glow like embers. Its eyes are blazing orange-red fire. Flames leak from between its feathers and trail behind it when it moves. Its beak and talons have a faint metallic red sheen. Small fire particles drift from its wings. Its tail feathers trail like burning ribbons. The background is pure dark black. The style blends Chinese ink wash painting textures with modern fantasy game art. Painted illustration quality.
```

**中文**：
```
一只妖化的火鸦栖息在燃烧的树枝上，比普通鸦大，翅展约三尺。羽毛黑色，边缘深红如余烬发光。双眼是炽烈的橘红火焰。火焰从羽隙渗出，移动时拖曳焰尾。喙和爪有微弱金属红色光泽。小火粒子从翅膀飘散。尾羽如燃烧的绸带拖曳。背景为纯暗黑色。风格融合中国水墨画纹理与现代幻想游戏美术。绘画插画质感。
```

### 1.8 土匪修士 tufeixiushi — 普通/人

**英文**：
```
A rough-looking rogue cultivator standing with a sneer, holding a short crude sword in one hand and a tattered spirit talisman in the other. He wears patched and dirty dark brown robes with a crude leather belt. His face is scarred and unshaven, with narrow suspicious eyes. Faint unstable spirit energy flickers around his hands, showing poor cultivation control. A crude wooden spirit bead bracelet hangs on his wrist. His posture is aggressive and bullying. The background is pure dark black. The style blends Chinese ink wash painting textures with modern fantasy game art. Painted illustration quality.
```

**中文**：
```
一个粗犷的流氓修士，嗤笑着站立，一手持短粗铁剑，另一手持破烂灵符。穿着修补肮脏的暗褐色道袍，粗皮带束腰。面部有疤痕，未剃胡，狭长狐疑之眼。微弱不稳定的灵气在手中闪烁，显示修为拙劣。粗质木灵珠手串挂在腕上。姿态嚣张欺人。背景为纯暗黑色。风格融合中国水墨画纹理与现代幻想游戏美术。绘画插画质感。
```

### 1.9 千年蛇妖 qianniansheyao — 精英/妖兽

**英文**：
```
A massive ancient serpent demon, a giant snake with a vaguely humanoid upper body. Its lower body is a thick coiled snake tail with iridescent dark green and gold scales. Its upper torso has pale greenish-white skin, a serpentine face with slitted golden eyes and a forked tongue. Two thin snake-like arms extend from its shoulders, ending in clawed hands dripping with venom. Its hair is a mass of writhing smaller snakes. Spirit energy in dark green and sickly yellow pulses around its body. The background is pure dark black. The style blends Chinese ink wash painting textures with modern fantasy game art, dramatic lighting. Painted illustration quality.
```

**中文**：
```
一条巨大的古蛇妖，下半身粗壮盘蛇尾，虹彩暗绿金色鳞甲。上半身苍白绿白色皮肤，蛇面横瞳金眼分叉舌。肩部延伸两条蛇形细臂，爪手滴落毒液。头发是蠕动的小蛇群。暗绿与病态黄色灵气在身周脉动。背景为纯暗黑色。风格融合中国水墨画纹理与现代幻想游戏美术，戏剧性光照。绘画插画质感。
```

### 1.10 邪修散修 xieuxiasanxiu — 精英/人

**英文**：
```
An evil rogue cultivator standing with a menacing aura. He wears tattered dark purple-black robes with jagged tears, and his hands are wreathed in twisted purple-black evil spirit energy. His face is gaunt and pale with dark veins visible beneath the skin, and his eyes glow with an unhealthy purple light. He holds a twisted black iron sword that pulses with dark energy. Dark talismans with illegible runes hang from his belt. His entire figure radiates an oppressive, corrupt aura. The background is pure dark black. The style blends Chinese ink wash painting textures with modern fantasy game art. Painted illustration quality.
```

**中文**：
```
一个邪修散修站立，散发凶险气息。穿着破烂暗紫黑色道袍，撕裂锯齿状，双手缠绕扭曲的紫黑色邪灵气。面部瘦削苍白，皮下可见暗色脉络，双眼散发不健康的紫光。手持扭曲黑铁剑，脉动暗色能量。腰带挂暗色符咒，符文模糊难辨。整体散发压迫性的腐化气息。背景为纯暗黑色。风格融合中国水墨画纹理与现代幻想游戏美术。绘画插画质感。
```

### 1.11 灵气风暴（瓶颈Boss） boss_liangi — Boss/突破

**英文**：
```
A colossal spirit energy storm vortex, a towering pillar of swirling multicolored spirit energy that fills the entire scene. The vortex rotates violently, intertwining ribbons of cyan, gold, deep purple, and crimson energy spiraling inward toward a blazing white core at the center. The energy streams have different textures: liquid for water energy, fiery for fire energy, crystalline for metal energy, bark-like for wood energy, and earthen for earth energy. At the vortex center, a blinding point of pure white spiritual light pulses and expands, representing the bottleneck barrier that must be broken through. Ancient Daoist runic symbols float within the energy streams, glowing faintly. The entire scene is overwhelming, cosmic in scale, representing the immense power of a cultivation realm bottleneck. The background fades to pure dark black at the edges. The style blends Chinese ink wash painting textures with modern fantasy game art, cosmic dramatic lighting. Painted illustration quality.
```

**中文**：
```
一个巨大的灵气风暴漩涡，高耸的旋转多彩灵气柱充满整个画面。漩涡猛烈旋转，青色、金色、深紫色和赤红色的灵气带交织向内螺旋，汇聚到中心一个炽烈白色核心。能量流各有质感：液体感的水灵气、火焰感的火灵气、晶透感的金灵气、树皮感的木灵气、岩石感的土灵气。漩涡中心，一个纯白灵光点脉动膨胀，代表必须突破的瓶颈屏障。古老道家符文浮于能量流中，微弱发光。整个画面气势磅礴，宇宙尺度，代表修仙境瓶颈的巨大力量。边缘渐变为纯暗黑色。风格融合中国水墨画纹理与现代幻想游戏美术，宇宙戏剧性光照。绘画插画质感。
```

---

## 二、战斗场景背景提示词（1920x1080）

> 战斗背景图是16:9宽幅横版场景，不含人物。
> 在 Godot 中作为 BattleScene 的底层背景，敌人立绘叠加在上层。

### 2.1 山林 mountain_forest — 山狼妖/土匪修士

**英文**：
```
A misty mountain forest scene at twilight, viewed from a medium distance. Dense pine and bamboo trees grow on steep rocky slopes covered in moss. Faint blue-gray mist drifts between the trees, obscuring the distant peaks. The ground is uneven with exposed roots and scattered stones. A narrow winding path cuts through the forest, barely visible. The sky above is a deep twilight blue fading to dark indigo at the top, with a few pale stars emerging. The overall atmosphere is quiet but slightly ominous, like a place where wild beasts lurk. Painted in a blend of traditional Chinese ink wash style and modern fantasy digital art. Rich atmospheric depth, soft volumetric mist. Painted illustration quality, not photographic.
```

### 2.2 暗洞 cave_dark — 蜘蛛精/邪修散修

**英文**：
```
A dark underground cave interior, viewed from inside looking toward the entrance. The cave walls are rough dark stone with mineral veins of faint purple and blue glow. Thick cobwebs stretch across the ceiling and between stalactites. The floor is uneven stone with small pools of dark water reflecting faint glows from the mineral veins. The cave entrance in the far distance is a small opening of pale moonlight, creating deep contrast between the dark interior and the distant light. The atmosphere is eerie, damp, and claustrophobic. Painted in Chinese ink wash style blended with modern fantasy art. Rich textures, dramatic contrast. Painted illustration quality.
```

### 2.3 古林 ancient_forest — 树精

**英文**：
```
An ancient primordial forest with massive old trees towering into misty sky. The trees are enormous, their trunks wider than houses, covered in thick moss and spirit mushrooms that glow with faint green and gold light. Gnarled roots create a labyrinth on the forest floor. Faint green spirit energy wisps float upward from the ground like slow rivers of light. The canopy above is so dense that only scattered beams of pale golden sunlight filter through, creating dramatic shafts of light in the mist. The atmosphere is ancient, mystical, and alive with spirit energy. Painted in Chinese ink wash style blended with modern fantasy art. Rich atmospheric depth. Painted illustration quality.
```

### 2.4 废寺 ruined_temple — 石像鬼

**英文**：
```
A ruined ancient Chinese temple in dark moonlight. Broken stone pillars and collapsed roof beams litter the scene. Crumbling stone walls have faded Buddhist murals barely visible under centuries of weathering. Stone gargoyle statues sit on remaining rooftop corners, some intact, some broken. The ground is cracked stone pavement with weeds growing through. Faint amber light pulses from runic carvings on the surviving pillars. The sky above is dark with a pale crescent moon. The atmosphere is desolate, haunted, and ancient. Painted in Chinese ink wash style blended with modern fantasy art. Rich textures. Painted illustration quality.
```

### 2.5 风崖 wind_peak — 风魔

**英文**：
```
A high mountain peak with violent winds, seen from the peak itself. Jagged rock formations are sculpted by constant wind into sharp twisted shapes. The air is visibly distorted with wind currents, shown as faint white and cyan streaks of compressed air. Clouds race across the sky at extreme speed, creating dramatic motion. Small rocks and dust particles are suspended in the air. The sky is a dramatic gradient from pale blue-gray at the horizon to deep indigo above. The atmosphere is wild, chaotic, and elemental. Painted in Chinese ink wash style blended with modern fantasy art. Painted illustration quality.
```

### 2.6 夜沼 swamp_night — 水鬼

**英文**：
```
A dark swamp at night, viewed from the edge of murky black water. Twisted dead trees rise from the water, their branches draped with hanging moss and faint blue-green phosphorescent fungus. The water surface is black and still, with occasional bubbles rising and faint blue-green glow beneath the surface suggesting something lurking below. Mist rises from the water in slow curls. The sky is completely dark, no moon visible, only a few dim stars. The atmosphere is oppressive, damp, and ghostly. Painted in Chinese ink wash style blended with modern fantasy art. Rich atmospheric depth. Painted illustration quality.
```

### 2.7 火脊 volcanic_ridge — 鸦

**英文**：
```
A volcanic mountain ridge at night with active lava flows. Dark jagged basalt rock formations create sharp ridges. Cracks in the ground glow with molten orange-red lava beneath the surface. Small vents release streams of fire and smoke. Ember particles float in the air. The sky above is dark but the ground glow illuminates the lower atmosphere with an orange-red haze. A few dead burned trees stand as black silhouettes. The atmosphere is hot, dangerous, and primordial. Painted in Chinese ink wash style blended with modern fantasy art. Dramatic lighting from the lava glow. Painted illustration quality.
```

### 2.8 蛇窟 snake_cave — 千年蛇妖

**英文**：
```
A massive underground serpent cave. The cave walls are covered in iridescent snake scales embedded in the rock, shimmering with dark green and gold reflections. Thick snake skeletons and molted skins litter the ground. Pools of dark venomous liquid sit in hollows. The cave is lit by faint green-gold phosphorescent glow emanating from the scale-covered walls and pools. Massive snake-carved stone pillars rise from the floor, ancient and weathered. The atmosphere is ancient, predatory, and regal. Painted in Chinese ink wash style blended with modern fantasy art. Rich textures. Painted illustration quality.
```

### 2.9 邪洞 evil_cave — 邪修散修

**英文**：
```
An evil cultist cave interior with dark ritual markings. The walls are covered in scratched demonic runes and blood stains. Dark purple candles and twisted iron ritual implements are scattered around. A stone altar in the center has dark stains and faint purple-black energy rising from it. Tattered dark cloth hangings drape from the ceiling. The air is thick with corrupt purple-black spirit energy mist. The atmosphere is oppressive, evil, and unsettling. Painted in Chinese ink wash style blended with modern fantasy art. Dramatic contrast. Painted illustration quality.
```

### 2.10 突破风暴 breakthrough_storm — 灵气风暴Boss

**英文**：
```
A cultivation breakthrough storm scene at the peak of a mountain. The sky above is torn open by a massive vortex of swirling multicolored spirit energy: ribbons of cyan, gold, deep purple, crimson, and white spiraling inward toward a blinding white core at the center of the sky. Below, a mountain peak rises from swirling clouds, the ground cracked and glowing with spirit energy veins. Ancient Daoist symbols float in the energy streams. Lightning of multiple colors strikes downward. The entire scene is cosmic in scale, overwhelming, representing the immense barrier between cultivation realms. Painted in Chinese ink wash style blended with modern fantasy art. Cosmic dramatic lighting. Painted illustration quality.
```

### 2.11 野外小径 wild_path — 土匪修士（备用）

**英文**：
```
A wild mountain path at dusk, a narrow dirt trail winding through scrubland and scattered boulders. Dead twisted trees line the path. The ground is dry earth with sparse weeds. The sky is dusk orange-red fading to dark blue, with a few stars. The path looks like a place where travelers might be ambushed. The atmosphere is desolate and slightly threatening. Painted in Chinese ink wash style blended with modern fantasy art. Painted illustration quality.
```

---

## 三、世界地图/战斗选择背景提示词（1920x1080）

> 世界地图是玩家选择战斗节点的场景，需要一个整体背景图，
> 营造修仙路途的氛围感。背景不含具体节点UI，仅作为底层氛围图。
> 在 Godot 中作为 WorldMapScene 的底层背景使用。

### 3.0 修仙路途 world_map_bg — 世界地图背景

**英文**：
```
A mystical cultivation journey path winding through a vast Chinese fantasy landscape. The scene shows a long winding mountain path cutting through misty peaks and ancient forests, with faint spiritual energy ribbons of cyan and gold drifting through the air like slow rivers of light. The path has milestone markers that are small stone pillars with faint glowing Daoist runes. Distant mountain peaks rise into clouds, some with faint temple silhouettes. The sky transitions from dawn pink-gold at the horizon to deep indigo above, with a few bright stars and a crescent moon. Small spirit fireflies drift in the mist. The atmosphere is tranquil but filled with spiritual mystery and promise of adventure. Painted in Chinese ink wash style blended with modern fantasy art. Rich atmospheric depth, volumetric mist. Painted illustration quality, not photographic.
```

**中文**：
```
一条神秘的修仙路途蜿蜒穿过广阔的中国幻想山水。画面展示一条漫长曲折的山路穿越云雾峰峦与古林，青色与金色灵气丝带如慢光河流飘浮空中。路旁里程碑是刻有微弱发光道家符文的小石柱。远处山峰耸入云层，隐约可见寺庙轮廓。天空从地平线的晨曦粉金渐变为上方深靛蓝，几颗亮星与一弯新月。小灵萤在雾中飘浮。氛围宁静但充满灵性神秘与冒险前景。风格融合中国水墨画与现代幻想美术。丰富大气深度，体积感雾气。绘画插画质感。
```

---

## 四、敌人选择图标提示词（256x256 正方形）

> 敌人选择图标是世界地图节点上的简化小图标，
> 用于在战斗选择界面快速识别敌人类型。
> 暗色圆形底+发光简笔主体，风格统一、辨识度高。
> 在 Godot 中以 TextureRect 加载，`stretch_mode = KEEP_ASPECT_CENTERED`。

### 4.1 山狼妖图标 shanlangyao_icon

**英文**：
```
A simple iconic illustration of a demonic wolf head silhouette on a dark circular background. The wolf has glowing crimson eyes and dark gray fur with two streaks of red on its forehead. Its snarling mouth shows fangs. The style is minimal and iconic, like a game UI emblem, with strong contrast between the glowing red eyes and the dark background. Clean lines, no complex textures. Painted illustration quality.
```

**中文**：
```
一个简笔标志化的妖狼头剪影，暗色圆形背景。狼有发光赤红双眼和暗灰毛皮，额头两条红色条纹。龇牙露凶相。风格极简标志化，如游戏UI徽章，红色双眼与暗底强烈对比。干净线条，无复杂纹理。绘画插画质感。
```

### 4.2 蜘蛛精图标 zhizhujing_icon

**英文**：
```
A simple iconic illustration of a spider demon emblem on a dark circular background. A stylized spider body with eight thin legs arranged symmetrically, multiple red glowing eyes in a cluster at the center, and thin purple web threads extending from the legs. The style is minimal and iconic, like a game UI emblem, clean geometric lines. Painted illustration quality.
```

**中文**：
```
一个简笔标志化的蜘蛛妖徽章，暗色圆形背景。风格化的蜘蛛体，八条细腿对称排列，中央簇生多只红色发光眼，细紫色蛛丝从腿部延伸。风格极简标志化，如游戏UI徽章，干净几何线条。绘画插画质感。
```

### 4.3 树精图标 shujing_icon

**英文**：
```
A simple iconic illustration of a tree spirit emblem on a dark circular background. A stylized ancient tree trunk with twisted gnarled branches extending upward like arms, a single large green glowing eye in the center of the trunk, and tiny spirit mushrooms on the bark. Roots extend downward. The style is minimal and iconic, like a game UI emblem, clean organic lines. Painted illustration quality.
```

**中文**：
```
一个简笔标志化的树精徽章，暗色圆形背景。风格化古树干，扭曲枝干向上伸展如手臂，树干中央一只大绿色发光独眼，树皮上有小灵菌。根须向下延伸。风格极简标志化，如游戏UI徽章，干净有机线条。绘画插画质感。
```

### 4.4 石像鬼图标 shixianggui_icon

**英文**：
```
A simple iconic illustration of a stone gargoyle emblem on a dark circular background. A stylized stone creature face with a wide gaping mouth, hollow eye sockets glowing with faint amber light, and rough stone texture visible as simple chisel marks. Folded stone wings behind. The style is minimal and iconic, like a game UI emblem, strong geometric stone shapes. Painted illustration quality.
```

**中文**：
```
一个简笔标志化的石像鬼徽章，暗色圆形背景。风格化石造生物面，大张口空洞眼眶散发微弱琥珀光，粗石纹理简化为凿痕。背后折叠石翼。风格极简标志化，如游戏UI徽章，强烈几何石块造型。绘画插画质感。
```

### 4.5 风魔图标 fengmo_icon

**英文**：
```
A simple iconic illustration of a wind demon emblem on a dark circular background. A stylized semi-translucent face mask made of swirling air currents, with two bright cyan-white glowing eyes. Visible wind blade vortexes extend from where arms would be. Small debris particles spiral around. The style is minimal and iconic, like a game UI emblem, flowing curved lines suggesting wind motion. Painted illustration quality.
```

**中文**：
```
一个简笔标志化的风魔徽章，暗色圆形背景。风格化半透明气流面具，两眼明亮青白发光。可见风刃漩涡从臂部延伸。碎屑粒子环绕旋绕。风格极简标志化，如游戏UI徽章，流动曲线暗示风动。绘画插画质感。
```

### 4.6 水鬼图标 shuigui_icon

**英文**：
```
A simple iconic illustration of a water ghost emblem on a dark circular background. A stylized drowned face with hollow dark eye sockets emitting faint blue-green phosphorescent light, long wet hair strands hanging down, and water droplets falling from claw-like hands below. The style is minimal and iconic, like a game UI emblem, flowing lines suggesting water and hair. Painted illustration quality.
```

**中文**：
```
一个简笔标志化的水鬼徽章，暗色圆形背景。风格化溺亡面，空洞眼眶散发微弱蓝绿磷光，湿长发垂落，水滴从下方爪手滴落。风格极简标志化，如游戏UI徽章，流动线条暗示水与发。绘画插画质感。
```

### 4.7 火鸦图标 huoya_icon

**英文**：
```
A simple iconic illustration of a fire crow emblem on a dark circular background. A stylized crow with black feathers and deep crimson edges that glow like embers, blazing orange-red fire eyes, and flame particles drifting from its wings. The style is minimal and iconic, like a game UI emblem, sharp angular lines with glowing fire accents. Painted illustration quality.
```

**中文**：
```
一个简笔标志化的火鸦徽章，暗色圆形背景。风格化鸦，黑羽深红边缘如余烬发光，炽烈橘红火焰双眼，火粒子从翼飘散。风格极简标志化，如游戏UI徽章，锐角线条配发光火点缀。绘画插画质感。
```

### 4.8 土匪修士图标 tufeixiushi_icon

**英文**：
```
A simple iconic illustration of a rogue cultivator emblem on a dark circular background. A stylized rough face with a scar, narrow suspicious eyes, and a sneering expression. A crude short sword and tattered spirit talisman visible as simple icons beside the face. The style is minimal and iconic, like a game UI emblem, sharp angular lines suggesting aggression. Painted illustration quality.
```

**中文**：
```
一个简笔标志化的土匪修士徽章，暗色圆形背景。风格化粗犷面容有疤痕，狭长狐疑之眼，嗤笑表情。简笔短铁剑与破灵符图标在面部旁。风格极简标志化，如游戏UI徽章，锐角线条暗示凶悍。绘画插画质感。
```

### 4.9 千年蛇妖图标 qianniansheyao_icon

**英文**：
```
A simple iconic illustration of a serpent demon emblem on a dark circular background. A stylized coiled snake with a humanoid face, slitted golden eyes, and a forked tongue. Dark green and gold iridescent scales pattern visible on the coiled body. Venom drips from fangs. The style is minimal and iconic, like a game UI emblem, flowing sinuous curves. Painted illustration quality.
```

**中文**：
```
一个简笔标志化的蛇妖徽章，暗色圆形背景。风格化盘蛇有人面，横瞳金眼分叉舌。暗绿金色虹彩鳞纹可见于盘蛇体。毒液从獠牙滴落。风格极简标志化，如游戏UI徽章，流动蜿蜒曲线。绘画插画质感。
```

### 4.10 邪修散修图标 xieuxiasanxiu_icon

**英文**：
```
A simple iconic illustration of an evil cultivator emblem on a dark circular background. A stylized gaunt face with dark veins visible beneath pale skin, glowing unhealthy purple eyes, and a twisted black iron sword icon beside. Dark purple-black evil spirit energy mist wisps around. The style is minimal and iconic, like a game UI emblem, jagged angular lines suggesting corruption. Painted illustration quality.
```

**中文**：
```
一个简笔标志化的邪修散修徽章，暗色圆形背景。风格化瘦削面容皮下暗脉可见，不健康紫光双眼，扭曲黑铁剑图标在旁。紫黑色邪灵气雾丝环绕。风格极简标志化，如游戏UI徽章，锯齿锐角线条暗示腐化。绘画插画质感。
```

### 4.11 灵气风暴Boss图标 boss_liangi_icon

**英文**：
```
A simple iconic illustration of a spirit energy storm boss emblem on a dark circular background. A stylized swirling vortex of multicolored energy ribbons (cyan, gold, purple, crimson) spiraling inward toward a blazing white core point at the center. Ancient Daoist rune symbols float within. The style is minimal and iconic, like a game UI emblem, dynamic spiral lines suggesting cosmic power. Painted illustration quality.
```

**中文**：
```
一个简笔标志化的灵气风暴Boss徽章，暗色圆形背景。风格化旋转多彩灵气带（青、金、紫、赤）向内螺旋汇聚中心炽白核心点。古老道家符文浮于其中。风格极简标志化，如游戏UI徽章，动态螺旋线暗示宇宙之力。绘画插画质感。
```

---

## 五、法宝提示词（512x512 正方形）

> 法宝是小尺寸正方形图标式插画，用于UI装备位显示。
> 暗色底+发光主体，便于在游戏中直接使用不需额外抠图。

### 5.1 古老灵符 relic_lingfu — 常见法宝

**英文**：
```
A glowing ancient spirit talisman charm floating in dark void. The talisman is a rectangular yellowed paper with faded red runic characters painted in ancient Daoist script. A warm golden spirit aura radiates from the talisman, pulsing gently. The paper edges are worn and slightly charred. Thin golden spirit threads extend from the talisman like soft tendrils of light. The background is a deep dark void with faint stars. The style is Chinese ink wash painting blended with modern fantasy game UI art, clean and iconic. Painted illustration quality.
```

**中文**：
```
一张发光的古灵符悬浮在暗色虚空。灵符是泛黄矩形纸，褪色红符文以古道家篆字绘制。温暖金色灵气从符咒辐射，轻柔脉动。纸边磨损微焦。细金色灵丝从符咒延伸如柔和光触须。背景是深邃暗色虚空，隐约星辰。风格是中国水墨画融合现代幻想游戏UI美术，清晰而标志化。绘画插画质感。
```

### 5.2 护心玉 relic_huxinyu — 稀有法宝

**英文**：
```
A protective heart jade pendant floating in dark void. The jade is a smooth teardrop-shaped pale white-green jade stone with a faint inner warm golden glow, like a heartbeat pulse. The jade surface has a tiny carved Daoist talisman symbol that glows with golden light. A thin red silk cord loops through a hole at the top of the jade. Gentle white-gold spirit energy radiates outward from the jade in soft waves. The background is deep dark void. The style is Chinese ink wash painting blended with modern fantasy game UI art, clean and iconic. Painted illustration quality.
```

**中文**：
```
一块护心玉佩悬浮在暗色虚空。玉石是光滑泪滴形淡白绿色玉，内有温暖金色辉光如心跳脉动。玉面刻有微小的道家符文，散发金光。细红丝绳穿过玉顶小孔环。柔和白金色灵气从玉石向外辐射如轻波。背景是深邃暗色虚空。风格是中国水墨画融合现代幻想游戏UI美术，清晰而标志化。绘画插画质感。
```

### 5.3 慈云剑坠 relic_ciyunjian — 稀有法宝

**英文**：
```
A慈悲 cloud sword pendant floating in dark void. It is a small ornamental sword charm, about palm-sized, with a slender blade made of pale silver-white spirit metal that glows with faint cyan-blue light. The blade has thin cloud scroll engravings along its edge. The hilt is wrapped in pale blue silk cord. A tiny jade bead hangs from the pommel. Faint cyan spirit energy wisps trail from the blade tip like gentle clouds. The background is deep dark void. The style is Chinese ink wash painting blended with modern fantasy game UI art. Painted illustration quality.
```

**中文**：
```
一枚慈云剑坠悬浮在暗色虚空。是掌心大小的装饰剑坠，纤细剑身由淡银白色灵金铸成，散发微弱青蓝色光。刃边刻有细云纹。剑柄缠淡蓝丝绳。剑端悬小玉珠。微弱青色灵气从剑尖飘散如柔和云雾。背景是深邃暗色虚空。风格是中国水墨画融合现代幻想游戏UI美术。绘画插画质感。
```

---

## 六、生成尺寸与参数总览

| 素材类型 | Latent尺寸 | CFG | Steps | 采样器 | 谦度器 |
|---------|-----------|-----|-------|--------|--------|
| 敌人立绘 | 832x1216 | 1.0 | **4** | euler | simple |
| 战斗背景 | 1920x1080 | 1.0 | **4** | euler | simple |
| 世界地图背景 | 1920x1080 | 1.0 | **4** | euler | simple |
| 敌人选择图标 | 256x256 | 1.0 | **4** | euler | simple |
| 法宝图标 | 512x512 | 1.0 | **4** | euler | simple |

---

## 七、后期处理流程

### 敌人立绘
1. ComfyUI 生成 → Photoshop 去除纯黑背景 → 导出透明PNG
2. 最终尺寸：裁剪为合适比例（保持竖版），放置于 `project/assets/art/enemy/`

### 战斗背景
1. ComfyUI 生成 → 可直接使用，无需额外处理
2. 放置于 `project/assets/art/bg/`
3. Godot 中 TextureRect 加载，`stretch_mode = KEEP_ASPECT_COVER`

### 世界地图背景
1. ComfyUI 生成 → 可直接使用，无需额外处理
2. 放置于 `project/assets/art/bg/world_map_bg.png`
3. Godot 中 TextureRect 加载，`stretch_mode = KEEP_ASPECT_COVERED`

### 敌人选择图标
1. ComfyUI 生成 → 可直接使用（暗色圆形底+发光简笔主体）
2. 放置于 `project/assets/art/enemy_icon/`
3. Godot 中 TextureRect 加载，`stretch_mode = KEEP_ASPECT_CENTERED`

### 法宝图标
1. ComfyUI 生成 → 可直接使用（暗色底+发光主体，游戏中直接显示）
2. 放置于 `project/assets/art/relic/`

---

## 八、产出路径对照

| 场景 | 背景路径 |
|------|---------|
| 世界地图 | `assets/art/bg/world_map_bg.png` |

| 敌人ID | 立绘路径 | 背景路径 | 图标路径 |
|--------|---------|---------|---------|
| shanlangyao | `assets/art/enemy/shanlangyao.png` | `assets/art/bg/mountain_forest.png` | `assets/art/enemy_icon/shanlangyao_icon.png` |
| zhizhujing | `assets/art/enemy/zhizhujing.png` | `assets/art/bg/cave_dark.png` | `assets/art/enemy_icon/zhizhujing_icon.png` |
| shujing | `assets/art/enemy/shujing.png` | `assets/art/bg/ancient_forest.png` | `assets/art/enemy_icon/shujing_icon.png` |
| shixianggui | `assets/art/enemy/shixianggui.png` | `assets/art/bg/ruined_temple.png` | `assets/art/enemy_icon/shixianggui_icon.png` |
| fengmo | `assets/art/enemy/fengmo.png` | `assets/art/bg/wind_peak.png` | `assets/art/enemy_icon/fengmo_icon.png` |
| shuigui | `assets/art/enemy/shuigui.png` | `assets/art/bg/swamp_night.png` | `assets/art/enemy_icon/shuigui_icon.png` |
| huoya | `assets/art/enemy/huoya.png` | `assets/art/bg/volcanic_ridge.png` | `assets/art/enemy_icon/huoya_icon.png` |
| tufeixiushi | `assets/art/enemy/tufeixiushi.png` | `assets/art/bg/wild_path.png` | `assets/art/enemy_icon/tufeixiushi_icon.png` |
| qianniansheyao | `assets/art/enemy/qianniansheyao.png` | `assets/art/bg/snake_cave.png` | `assets/art/enemy_icon/qianniansheyao_icon.png` |
| xieuxiasanxiu | `assets/art/enemy/xieuxiasanxiu.png` | `assets/art/bg/evil_cave.png` | `assets/art/enemy_icon/xieuxiasanxiu_icon.png` |
| boss_liangi | `assets/art/enemy/boss_liangi.png` | `assets/art/bg/breakthrough_storm.png` | `assets/art/enemy_icon/boss_liangi_icon.png` |

| 法宝ID | 插画路径 |
|--------|---------|
| relic_lingfu | `assets/art/relic/relic_lingfu.png` |
| relic_huxinyu | `assets/art/relic/relic_huxinyu.png` |
| relic_ciyunjian | `assets/art/relic/relic_ciyunjian.png` |

---

*文档版本：v1.1 | 日期：2026-06-18 | 模型：Flux.1-schnell-fp8 | 用途：ComfyUI 敌人/背景/法宝/图标生成*
