# 游戏攻击特效（战斗特效帧） · 编导文档

> 关联ISSUE：#1 | 编制：配乐编导师 | 版本：v1.0
> **注**：本文档由配乐编导师和美术设计师协作产出，涵盖特效视觉描述+音频配合+ComfyUI生成提示词

---

## 总览

本文档为MVP战斗场景所需的全部特效素材提供编导指引，包括：
- **视觉特效**：攻击命中/护盾获得/受伤闪红/浮动数字/属性粒子等
- **音频配合**：每个特效对应的音效层叠关系和时序
- **AI生成提示词**：可用于LTX-auto-MV (ComfyUI) 的图像生成Prompt

---

## 一、特效素材清单

| 特效ID | 类型 | 用途 | 优先级 | 帧数 | 循环 |
|--------|------|------|--------|------|------|
| fx_hit_normal | 命中特效 | 普通攻击命中（白/青色光芒爆散） | P0 | 8-12帧 | 否 |
| fx_hit_fire | 命中特效 | 火属性命中（红橙火焰粒子爆散） | P0 | 10-15帧 | 否 |
| fx_hit_ice | 命中特效 | 冰属性命中（蓝白冰晶碎片飞散） | P0 | 10-15帧 | 否 |
| fx_hit_lightning | 命中特效 | 雷属性命中（紫色闪电链闪烁） | P0 | 10-15帧 | 否 |
| fx_hit_poison | 命中特效 | 毒属性命中（墨绿毒雾扩散） | P1 | 8-12帧 | 否 |
| fx_hit_five_elements | 命中特效 | 五行属性命中（五色光芒汇聚白光） | P1 | 15-20帧 | 否 |
| fx_shield_gain | 防御特效 | 获得护盾（蓝色光圈扩散渐隐） | P0 | 8-12帧 | 否 |
| fx_shield_block | 格挡特效 | 护盾吸收伤害（金色波纹震动） | P0 | 8-10帧 | 否 |
| fx_damage_flash | 受伤特效 | 受伤闪红（全屏红色叠加渐隐） | P0 | 3-4帧 | 否 |
| fx_screen_shake | 屏幕震动 | 受击时画面微震（引擎层实现） | P0 | 引擎实现 | — |
| fx_dmg_number_red | 浮动数字 | 伤害数字（红色向上飘动+淡出） | P0 | 引擎/字体 | — |
| fx_dmg_number_blue | 浮动数字 | 护盾数字（蓝色向上飘动+淡出） | P0 | 引擎/字体 | — |
| fx_dmg_number_green | 浮动数字 | 回血数字（绿色向上飘动+淡出） | P0 | 引擎/字体 | — |
| fx_dmg_number_gold | 浮动数字 | 真元/灵气数字（金色向上飘动+淡出） | P0 | 引擎/字体 | — |
| fx_heal_glow | 治疗特效 | 回血（绿色柔和光芒笼罩） | P1 | 8-12帧 | 否 |
| fx_status_ignite | 状态特效 | 点燃状态（持续火焰环绕目标脚下） | P1 | 12-16帧 | 是 |
| fx_status_poison | 状态特效 | 中毒状态（持续绿色气泡冒出） | P1 | 12-16帧 | 是 |
| fx_intent_switch | UI特效 | 意图气泡切换（淡出→淡入） | P0 | 引擎实现 | — |
| fx_card_play_glow | 出牌特效 | 打出牌时的灵光轨迹 | P0 | 8-10帧 | 否 |
| fx_card_draw_spark | 抽牌特效 | 抽牌时的微光闪烁 | P1 | 6-8帧 | 否 |
| fx_enemy_attack_sweep | 敌人攻击特效 | 敌人攻击波纹/气浪 | P0 | 10-15帧 | 否 |
| fx_victory_burst | 胜利特效 | 战斗胜利金色光圈爆发 | P1 | 15-20帧 | 否 |
| fx_death_crack | 死亡特效 | 陨落画面裂痕扩散 | P1 | 12-16帧 | 否 |
| fx_breakthrough_boom | 突破特效 | 冲击瓶颈灵气爆发 | P1 | 20-25帧 | 否 |

### 统计
- P0（必须有）：14个
- P1（后续补）：10个
- **P2+**：无

---

## 二、P0 特效详细编导

### FX-01: 普通命中特效 `fx_hit_normal`

**视觉描述**：一道灵力冲击击中目标后，光芒向四周爆散，形成放射状的光点粒子。整体偏白色/淡青色，有水墨晕染的扩散质感。

**帧数**：10帧，每帧50ms → 总时长0.5s

**帧序列**：
```
帧1: 中心亮点（直径20px，白色核心）
帧2: 亮点扩大（40px），开始出现4-6条放射线
帧3: 放射线延伸（最长60px），同时产生6-8个小光点粒子
帧4: 主体开始消散，粒子向外飞散
帧5-8: 粒子继续飞散，逐渐变淡变小
帧9-10: 粒子几乎不可见，完全消散
```

**音频配合**：
- 同步播放 `sfx_attack_hit.wav`（0.3s）
- 音效Attack起音 = 帧2（光芒初绽）
- 音效Decay = 帧4-10（粒子消散）

**AI生成提示词**：
```
Chinese xianxia magic impact effect, spirit energy burst on hit,
white and pale cyan radial light rays, ink wash diffusion quality,
6-8 particle sparks flying outward, glowing center point,
traditional Chinese fantasy aesthetic, transparent background,
single frame illustration, 512x512px, glowing ethereal particles
```

**Godot实现建议**：用GPUParticles2D更高效，但如使用帧动画精灵表，可生成如下尺寸的SpriteSheet：
- 单帧：128×128px
- SpriteSheet排列：4×3（12格，最后2格空白）
- 总尺寸：512×384px

---

### FX-02: 火属性命中特效 `fx_hit_fire`

**视觉描述**：火灵力击中后，红橙色火焰粒子爆散。火焰从冲击点向外飞溅，有灼热的扭曲感。粒子带有墨色烟迹。

**帧数**：12帧，每帧40ms → 总时长0.48s

**帧序列**：
```
帧1: 中心橙色火焰核心（直径30px）
帧2: 火焰爆散，产生5-7个大火星粒子
帧3-4: 火星粒子飞散，带拖尾（橙→红→暗红渐变）
帧5-8: 火星变小，开始产生烟迹（墨色半透明）
帧9-12: 烟迹消散，火星完全熄灭
```

**音频配合**：
- 同步播放 `sfx_attack_hit.wav`（0.3s）
- 可叠加一个微弱的"嘶"声（火焰燃烧感，短促0.1s）

**AI生成提示词**：
```
Chinese xianxia fire element impact effect, orange-red flame burst on hit,
5-7 fire sparks flying outward with trailing embers, ink smoke traces,
flame core to dark ember gradient, burning heat distortion quality,
traditional Chinese fantasy aesthetic, transparent background,
single frame illustration, 512x512px, dynamic fire particles
```

---

### FX-03: 冰属性命中特效 `fx_hit_ice`

**视觉描述**：冰灵力击中后，蓝白色冰晶碎片从冲击点飞散。冰面折射出棱形冷光。有短暂的冰霜扩散环。

**帧数**：12帧，每帧40ms → 总时长0.48s

**帧序列**：
```
帧1: 中心蓝白冰晶核心，有六角形棱光
帧2: 冰晶碎裂为8-12个碎片向外飞散
帧3: 碎片飞散中，伴随细小雪花/冰雾
帧4-6: 碎片开始变透明，冰雾扩散
帧7-10: 冰霜扩散环形成，逐渐消散
帧11-12: 完全消散
```

**音频配合**：
- 同步播放 `sfx_attack_hit.wav`（0.3s）
- 叠加冰裂声（极短促的"咔"声，0.05s）

**AI生成提示词**：
```
Chinese xianxia ice element impact effect, blue-white ice crystal fragments
shattering outward from impact point, hexagonal prismatic refraction light,
small snowflakes and frost mist, frost expansion ring,
cold crystalline quality, traditional Chinese fantasy,
transparent background, single frame illustration, 512x512px
```

---

### FX-04: 雷属性命中特效 `fx_hit_lightning`

**视觉描述**：雷电击中后，紫色闪电从冲击点呈锯齿形向周围延伸，同时产生电弧光球。有电离的蓝紫色光晕。

**帧数**：12帧，每帧30ms → 总时长0.36s（闪电要快）

**帧序列**：
```
帧1: 中心紫色电光球（极亮）
帧2: 闪电主弧线形成，向2-3个方向延伸（锯齿形）
帧3-4: 电弧分支产生次级闪电，整体最亮
帧5-8: 电弧快速衰减，残留光晕
帧9-12: 光晕消散，可能有小电弧闪烁
```

**音频配合**：
- 同步播放 `sfx_attack_hit.wav`（0.3s）
- 叠加极短电弧声（高频"滋"声，0.05s）

**AI生成提示词**：
```
Chinese xianxia lightning element impact effect, purple electric arcs
branching outward from impact point in zigzag patterns, electric orbs,
blue-purple ionization glow, rapid flash quality, high energy,
traditional Chinese fantasy aesthetic, transparent background,
single frame illustration, 512x512px, dramatic electric discharge
```

---

### FX-05: 护盾获得特效 `fx_shield_gain`

**视觉描述**：从目标脚下升起一道蓝色灵气光圈，光圈向外扩散同时渐隐。有"金钟罩"的仙气质感。

**帧数**：10帧，每帧40ms → 总时长0.4s

**帧序列**：
```
帧1: 脚下出现蓝色光点
帧2-3: 光点向上扩展为半透明光圈
帧4-6: 光圈扩散至最大（约目标1.5倍宽），亮度最高
帧7-9: 光圈逐渐透明化
帧10: 完全消散
```

**音频配合**：
- 同步播放 `sfx_shield_block.wav`（简化版，仅共鸣部分0.2s）

**AI生成提示词**：
```
Chinese xianxia spirit shield activation effect, blue qi energy ring
rising from ground, expanding outward with ethereal glow,
translucent protective aura, golden bell shield quality,
ink wash energy texture, traditional Chinese fantasy,
transparent background, single frame illustration, 512x512px
```

---

### FX-06: 护盾格挡特效 `fx_shield_block`

**视觉描述**：敌人攻击命中护盾时，护盾表面产生金色波纹震动，攻击力被化解的视觉反馈。波纹从命中点向两侧扩散。

**帧数**：8帧，每帧50ms → 总时长0.4s

**帧序列**：
```
帧1: 护盾表面命中点出现金色亮点
帧2-4: 亮点扩散为同心波纹（2-3圈）
帧5-7: 波纹扩散并渐隐
帧8: 消散
```

**音频配合**：
- 同步播放 `sfx_shield_block.wav`（0.4s，完整版）

**AI生成提示词**：
```
Chinese xianxia shield block effect, golden ripples spreading across
a translucent spirit barrier surface, concentric wave pattern,
deflecting attack energy, warm gold on blue shield,
traditional Chinese fantasy aesthetic, transparent background,
single frame illustration, 512x512px, defensive energy absorption
```

---

### FX-07: 受伤闪红特效 `fx_damage_flash`

**视觉描述**：全屏叠加一层半透明红色遮罩，模拟受伤时的视觉冲击。从满红快速淡出至透明。

**帧数**：3帧（引擎ColorRect alpha动画更高效），如用帧动画：
- 帧1：`rgba(220, 50, 50, 0.4)` 全屏红色
- 帧2：`rgba(220, 50, 50, 0.15)` 减淡
- 帧3：`rgba(220, 50, 50, 0)` 消散

**音频配合**：
- 与 `sfx_enemy_attack.wav` 尾部同步（攻击命中时）

**Godot实现建议**：直接用ColorRect + Tween动画，无需帧动画资源：
```gdscript
# GDScript 简化实现
func flash_damage():
    var overlay = $DamageOverlay  # ColorRect, 初始 modulate.a = 0
    overlay.color = Color(0.86, 0.2, 0.2, 0.4)
    var tween = create_tween()
    tween.tween_property(overlay, "color:a", 0.0, 0.15)
```

---

### FX-08: 出牌灵光特效 `fx_card_play_glow`

**视觉描述**：打出卡牌时，手牌区到目标方向出现一道灵光轨迹。光迹从卡片出发呈弧线飞向敌人/自身，留下渐隐的光带。

**帧数**：8帧，每帧30ms → 总时长0.24s

**帧序列**：
```
帧1: 卡片位置出现灵光起点（白/青色小光球）
帧2-4: 光球沿弧线轨迹移动，留下渐隐光带
帧5-6: 光球到达目标，爆散为小光点
帧7-8: 光带消散
```

**音频配合**：
- 帧1同步播放 `sfx_card_play.wav`（0.2s）

**AI生成提示词**：
```
Chinese xianxia card play effect, spirit light trail arc from card position
to target, white and cyan glowing projectile with fading trail,
magical energy projectile motion, ink wash glow quality,
traditional Chinese fantasy aesthetic, transparent background,
single frame illustration, 512x512px
```

---

### FX-09: 敌人攻击波纹特效 `fx_enemy_attack_sweep`

**视觉描述**：敌人发动攻击时，从敌人方向向玩家方向扫过一道暗色气浪/能量波。颜色偏暗红/暗紫，有"浊气"质感。

**帧数**：10帧，每帧50ms → 总时长0.5s

**帧序列**：
```
帧1: 敌人前方出现暗色能量聚集
帧2-4: 能量形成一道弧形气浪向玩家方向扫来
帧5-7: 气浪到达最远端，开始消散
帧8-10: 消散完毕
```

**音频配合**：
- 帧2同步播放 `sfx_enemy_attack.wav`（0.3s）

**AI生成提示词**：
```
Chinese xianxia enemy attack energy wave, dark red-purple qi wave
sweeping from enemy toward player, arc-shaped dark energy shockwave,
impure demonic energy quality, ominous miasma texture,
traditional Chinese fantasy aesthetic, transparent background,
single frame illustration, 512x512px, threatening dark energy
```

---

## 三、音频层叠关系总表

| 特效触发 | 主音效 | 叠加音效 | 音量关系 | 时序偏移 |
|----------|--------|----------|----------|----------|
| 普通命中 | sfx_attack_hit (-6dB) | — | — | 0ms |
| 火命中 | sfx_attack_hit (-6dB) | 火焰"嘶" (-12dB) | 主:叠=2:1 | +50ms |
| 冰命中 | sfx_attack_hit (-6dB) | 冰裂"咔" (-14dB) | 主:叠=3:1 | +30ms |
| 雷命中 | sfx_attack_hit (-6dB) | 电弧"滋" (-14dB) | 主:叠=3:1 | +20ms |
| 毒命中 | sfx_attack_hit (-6dB) | 毒雾"咕" (-16dB) | 主:叠=4:1 | +50ms |
| 获护盾 | sfx_shield_block简化 (-10dB) | — | — | 0ms |
| 护盾格挡 | sfx_shield_block (-10dB) | — | — | 0ms |
| 受伤闪红 | (跟随敌人攻击音效) | — | — | 0ms |
| 出牌 | sfx_card_play (-12dB) | — | — | 0ms |
| 抽牌 | sfx_card_draw (-15dB) | — | — | 0ms |
| 敌人攻击 | sfx_enemy_attack (-8dB) | — | — | 0ms |

---

## 四、SpriteSheet 规格汇总

| 特效ID | 单帧尺寸(px) | 帧数 | SpriteSheet尺寸 | 格式 |
|--------|-------------|------|-----------------|------|
| fx_hit_normal | 128×128 | 10 | 512×384 (4×3) | PNG-8 |
| fx_hit_fire | 128×128 | 12 | 512×384 (4×3) | PNG-8 |
| fx_hit_ice | 128×128 | 12 | 512×384 (4×3) | PNG-8 |
| fx_hit_lightning | 128×128 | 12 | 512×384 (4×3) | PNG-8 |
| fx_shield_gain | 128×128 | 10 | 512×384 (4×3) | PNG-8 |
| fx_shield_block | 128×128 | 8 | 512×256 (4×2) | PNG-8 |
| fx_damage_flash | 1280×720 | 3 | 引擎实现 | — |
| fx_card_play_glow | 256×128 | 8 | 512×256 (4×2) | PNG-8 |
| fx_enemy_attack_sweep | 256×128 | 10 | 512×256 (4×3) | PNG-8 |

**AI生成策略**：
1. 用LTX-auto-MV生成单帧关键帧（中间帧，即特效最亮/最饱满的那一帧）
2. 后期用Photoshop/GIMP手工补充过渡帧，或用ComfyUI的Temporal consistency生成帧序列
3. 导出为SpriteSheet时确保对齐

---

## 五、MVP最小可用方案

如果AI特效帧暂不可用，P0特效可用以下Godot引擎内方案替代：

1. **命中特效**：GPUParticles2D（预设粒子材质，白色/属性色）
2. **护盾特效**：ColorRect + Tween圆形扩散
3. **受伤闪红**：ColorRect alpha动画（见FX-07代码）
4. **浮动数字**：Label + Tween上浮+淡出
5. **出牌特效**：GPUParticles2D 微光粒子

**核心原则**：引擎粒子方案足以支撑MVP可玩性，后续可替换为AI生成的高品质帧动画。

---

## 六、文件输出路径

```
assets/art/effect/
  fx_hit_normal.png        # SpriteSheet
  fx_hit_fire.png
  fx_hit_ice.png
  fx_hit_lightning.png
  fx_shield_gain.png
  fx_shield_block.png
  fx_card_play_glow.png
  fx_enemy_attack_sweep.png
```

---

*编制：配乐编导师 + 美术设计师 | 版本：v1.0 | 关联ISSUE：#1*
