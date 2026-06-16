# 一世仙 · 攻击特效设计文档

> **版本**：v1.0 | **日期**：2026-06-17 | **作者**：美术设计师
> **范围**：战斗场景中所有攻击命中特效的详细设计描述与 AI 生成提示词

---

## 1. 特效总览

### 1.1 特效分类

| 类型 | 数量 | 帧数 | 时长 | 分辨率 | 格式 |
|------|------|------|------|--------|------|
| 属性命中特效 | 4种 | 12帧/种 | 0.5s | 256×256 | Sprite Sheet (4×3) |
| 普通命中特效 | 1种 | 8帧 | 0.4s | 256×256 | Sprite Sheet (4×2) |
| 护盾获得特效 | 1种 | 8帧 | 0.3s | 256×256 | Sprite Sheet (4×2) |
| 受伤闪红特效 | 1种 | 6帧 | 0.2s | 256×256 | Sprite Sheet (3×2) |
| 浮动数字特效 | 4种 | 1帧/种 | 1.0s(飘动) | 64×64 | 单帧PNG |

### 1.2 特效触发流程

```
玩家出牌 → 卡牌飞行动画 → 命中判定
                                    ↓ 成功
                              ┌─────────────┐
                              │ 命中特效播放   │ ← 根据卡牌属性选择对应特效
                              └─────────────┘
                                    ↓
                              ┌─────────────┐
                              │ 敌人闪红+震屏│ ← damage_flash
                              └─────────────┘
                                    ↓
                              ┌─────────────┐
                              │ 浮动数字上飘  │ ← 红色伤害/蓝色护盾/绿色回血/金色真元
                              └─────────────┘
                                    ↓
                              敌人HP条更新
```

---

## 2. 属性命中特效详细设计

### 2.1 火属性命中特效 (hit_fire)

**触发条件**：火属性攻击牌（火球术、烈焰闪、九幽毒、火星、破障咒等）命中敌人

**帧序列描述（12帧，0.5s总时长，每帧~42ms）**：

| 帧 | 时间 | 描述 | 视觉表现 |
|----|------|------|---------|
| 1-2 | 0-0.08s | 初始爆发 | 中心出现白热色光点，快速膨胀 |
| 3-5 | 0.08-0.21s | 火焰扩散 | 红橙色火焰环向外扩展，火舌四射 |
| 6-8 | 0.21-0.33s | 粒子飞散 | 火焰碎片化为火星粒子，沿径向飞散 |
| 9-10 | 0.33-0.42s | 余焰消散 | 橙色余烬逐渐变暗、消散 |
| 11-12 | 0.42-0.5s | 淡出完成 | 残留的烟缕淡出消失 |

**配色方案**：
- 核心：白热色 `#FFFFFF` → `#FFFAF0`
- 内圈：橙红 `#FF4500` → `#E8443C`
- 外圈：深红 `#8B0000` → `#4A0000`
- 粒子：橙金 `#FF8C00` → `#FFD700`
- 烟缕：灰褐 `#696969` 低透明度

**运动轨迹**：
- 整体：以命中点为圆心，径向扩散
- 火焰环：匀速向外扩展（半径 20px → 100px）
- 粒子：沿径向飞散，速度略高于火焰环，带轻微重力下坠

**AI 生成提示词（单帧中间帧参考）**：
```
Chinese ink wash fire explosion effect, radial fire burst on black background,
white-hot core expanding to orange-red flame ring, fire particles scattering outward,
ember sparks in gold-orange, xianxia fire magic impact, 
muted ink tones with vivid fire accents, cinematic, 
dark background, transparent edges, game VFX sprite, 256x256
```

**ComfyUI 提示词**：
```
(masterpiece, best quality:1.2), fire impact explosion effect, radial burst,
white-hot center, orange-red flame ring, flying ember particles,
dark transparent background, game VFX sprite sheet frame,
Chinese ink wash style, muted tones with vivid fire, 256x256
Negative: background detail, character, text, watermark
```

---

### 2.2 冰属性命中特效 (hit_ice)

**触发条件**：冰属性攻击牌（寒冰刺）命中敌人

**帧序列描述（12帧，0.5s总时长）**：

| 帧 | 时间 | 描述 | 视觉表现 |
|----|------|------|---------|
| 1-3 | 0-0.12s | 冰晶凝结 | 命中点出现蓝白色闪光，冰霜快速结晶扩展 |
| 4-6 | 0.12-0.25s | 冰刺碎裂 | 冰晶形成后立即碎裂，尖锐冰刺向四周弹射 |
| 7-9 | 0.25-0.38s | 冰雾扩散 | 碎裂产生的冰雾和雪花粒子向外飘散 |
| 10-12 | 0.38-0.5s | 冻结消散 | 冰雾逐渐变淡消散，残留霜花缓慢坠落 |

**配色方案**：
- 核心：冰白 `#E0F0FF` → `#FFFFFF`
- 冰晶：冰蓝 `#6CB4FF` → `#3C8CE8`
- 碎片：深蓝 `#1E3A5F` 透明边缘
- 冰雾：淡蓝白 `#B0D4FF` 低透明度
- 霜花：浅蓝 `#87CEEB` 微光

**运动轨迹**：
- 冰晶：先向内收缩凝结，然后向外爆裂
- 冰刺碎片：沿放射状飞散，旋转运动
- 冰雾：缓慢向外飘散，无固定方向
- 霜花：受微弱重力影响缓慢下落

**AI 生成提示词**：
```
Chinese ink wash ice crystal impact effect, blue-white frost burst,
sharp ice shards shattering and scattering outward, 
snowflake particles and ice mist, cold atmosphere,
xianxia ice magic, dark background with transparent edges,
game VFX sprite, 256x256
```

---

### 2.3 雷属性命中特效 (hit_lightning)

**触发条件**：雷属性攻击牌（雷霆斩）命中敌人

**帧序列描述（12帧，0.5s总时长）**：

| 帧 | 时间 | 描述 | 视觉表现 |
|----|------|------|---------|
| 1-2 | 0-0.08s | 电弧汇聚 | 多条细小电弧从四周汇聚到命中点 |
| 3-4 | 0.08-0.17s | 主电弧爆发 | 中心产生明亮紫色闪光，粗壮电弧向外辐射 |
| 5-8 | 0.17-0.33s | 分叉闪电 | 主电弧分叉成多条细电弧，向各方向延伸 |
| 9-10 | 0.33-0.42s | 电弧衰减 | 电弧变细变暗，残留光点 |
| 11-12 | 0.42-0.5s | 余光消散 | 紫色光点逐渐消散，微量臭氧烟雾 |

**配色方案**：
- 核心：亮白 `#F0ECE4`
- 主电弧：紫色 `#8B5CF6` → `#A78BFA`
- 分叉：淡紫 `#C4B5FD`
- 光点：淡蓝紫 `#DDD6FE`
- 残余：暗紫 `#4A2A6A`

**运动轨迹**：
- 汇聚期：从四周向中心
- 爆发期：从中心向外辐射
- 分叉：锯齿形折线延伸，每段偏移8-15px
- 衰减：直线缩短+透明度降低

**AI 生成提示词**：
```
Chinese ink wash lightning strike impact effect, purple electric arcs radiating from center,
branching lightning bolts, bright white-purple flash, 
electric sparks and residual glow, xianxia thunder magic,
dark background with transparent edges, game VFX sprite, 256x256
```

---

### 2.4 普通属性命中特效 (hit_normal)

**触发条件**：无属性攻击牌（突刺）命中敌人

**帧序列描述（8帧，0.4s总时长）**：

| 帧 | 时间 | 描述 | 视觉表现 |
|----|------|------|---------|
| 1-3 | 0-0.15s | 斩击划过 | 一道淡白色弧线从左上划至右下（剑气斩） |
| 4-5 | 0.15-0.25s | 命中闪光 | 弧线末端产生白色闪光 |
| 6-7 | 0.25-0.35s | 光点消散 | 闪光化为几个小光点向上飘散 |
| 8 | 0.35-0.4s | 淡出 | 最后光点消失 |

**配色方案**：
- 斩击弧：淡白 `#E8E4DC` → 月白 `#F0ECE4`
- 闪光：纯白 `#FFFFFF`
- 光点：月白 `#E8E4DC`

**运动轨迹**：
- 斩击弧：从左上到右下的弧形轨迹
- 闪光：斩击末端定点
- 光点：缓慢上升+淡出

**AI 生成提示词**：
```
Chinese ink wash sword slash impact effect, diagonal white slash arc,
bright flash at impact point, small light particles floating upward,
xianxia qi technique, minimal and clean, 
dark background with transparent edges, game VFX sprite, 256x256
```

---

## 3. 防御/状态特效

### 3.1 护盾获得特效 (shield_gain)

**触发条件**：防御牌打出成功

**帧序列（8帧，0.3s）**：
- 中心蓝色光点出现 → 蓝色能量环向外扩展（3层同心环） → 环逐渐扩大淡出 → 完成

**配色方案**：
- 核心：深蓝 `#3498DB`
- 扩散环：浅蓝 `#5DADE2` → `#AED6F1`
- 光晕：青蓝 `#D4E6F1` 低透明度

**AI 生成提示词**：
```
Chinese ink wash shield gain effect, blue energy rings expanding outward,
three concentric blue circles radiating from center, 
xianxia protection magic, dark background with transparent edges,
game VFX sprite, 256x256
```

### 3.2 受伤闪红特效 (damage_flash)

**触发条件**：任何角色受到伤害

**帧序列（6帧，0.2s）**：
- 全屏红色叠加(180透明度) → 逐帧降低透明度 → 完全消失
- 同时画面微震（0.1s）

**注意**：此特效为全屏叠加层，尺寸应匹配游戏分辨率（1280×720），而非256×256

**AI 生成提示词**：
```
Full screen red damage flash overlay, semi-transparent red, 
fading from strong to transparent, game damage indicator,
no detail, pure color overlay, 1280x720
```

### 3.3 浮动数字特效

| 类型 | 文字颜色 | 描边色 | 运动方式 |
|------|---------|--------|---------|
| 伤害数字 | `#DC3545` 红 | `#8B0000` 暗红 | 从命中点上飘 + 缓慢淡出（1s） |
| 护盾数字 | `#5DADE2` 蓝 | `#2C3E50` 深蓝 | 从状态栏上飘 + 缓慢淡出 |
| 回血数字 | `#28A745` 绿 | `#145A32` 暗绿 | 从角色上方上飘 + 缓慢淡出 |
| 真元数字 | `#C8A96E` 金 | `#6A5030` 暗金 | 从真元图标上飘 + 缓慢淡出 |

**字体规范**：
- 字体：黑体加粗
- 大小：32-48px（基础伤害） / 16-24px（小型增益）
- 描边：2px 深色描边，确保在任何背景下可读
- 位移量：向上飘动 40-60px
- 缓动函数：先快后慢（ease-out）

---

## 4. 特效规格与切图标准

### 4.1 Sprite Sheet 格式

```
┌──────┬──────┬──────┬──────┐
│ F0   │ F1   │ F2   │ F3   │  Row 0
├──────┼──────┼──────┼──────┤
│ F4   │ F5   │ F6   │ F7   │  Row 1
├──────┼──────┼──────┼──────┤
│ F8   │ F9   │ F10  │ F11  │  Row 2
└──────┴──────┴──────┴──────┘

每帧尺寸：256×256
排列：从左到右、从上到下
背景：透明 (RGBA, Alpha=0)
```

### 4.2 Godot 导入设置

```gdscript
# Sprite Sheet 动画配置示例
@onready var hit_fire = $HitFireSprite
hit_fire.hframes = 4  # 列数
hit_fire.vframes = 3  # 行数
hit_fire.speed_scale = 2.4  # FPS = 12帧 / 0.5s = 24fps, 但sprite sheet播放以帧为单位

# 播放动画
func play_hit_effect(effect_type: String):
    var sprite = get_node(effect_type)
    sprite.frame = 0
    sprite.play("default")
    await get_tree().create_timer(0.5).timeout
    sprite.visible = false
```

### 4.3 文件命名与路径

```
art/effects/
  hit_fire.png          # 火属性命中 (12帧, 4×3, 1024×768)
  hit_ice.png           # 冰属性命中 (12帧, 4×3, 1024×768)
  hit_lightning.png     # 雷属性命中 (12帧, 4×3, 1024×768)
  hit_normal.png        # 普通命中 (8帧, 4×2, 1024×512)
  shield_gain.png       # 护盾获得 (8帧, 4×2, 1024×512)
  damage_flash.png      # 受伤闪红 (6帧, 3×2, 768×512)
  damage_number_red.png # 伤害数字模板 (单帧, 64×64)
  damage_number_blue.png# 护盾数字模板 (单帧, 64×64)
  damage_number_green.png# 回血数字模板 (单帧, 64×64)
  damage_number_gold.png# 真元数字模板 (单帧, 64×64)
```

---

## 5. MVP 当前实现说明

### 5.1 当前版本
MVP 版本使用 Pillow 程序化生成的基础特效帧。这些特效：
- 提供了正确的帧序列结构和播放节奏
- 色彩符合设计文档的配色方案
- 可在 Godot 中直接作为 Sprite Sheet 使用

### 5.2 未来升级路径
当 AI 绘图模型（如 SDXL + ControlNet）可用时，应：
1. 使用本文档中的 AI 提示词生成高品质单帧
2. 使用帧插值工具（如 FILM/RIFE）生成中间帧
3. 替换当前程序化生成的 Sprite Sheet

### 5.3 ComfyUI 工作流建议

```
[Checkpoint Loader (SDXL)] 
    → [CLIP Text Encode (prompt)] 
    → [KSampler (20 steps, CFG 7, DPM++ 2M)] 
    → [VAE Decode] 
    → [Save Image]
    
Optional: [ControlNet (edge/depth)] → 更精确的特效形状控制
```

推荐模型组合：
- 基础模型：SDXL + 国风LoRA
- 辅助：ControlNet Canny/Depth 精确控制形状
- 放大：4x-UltraSharp 高清放大

---

## 6. 与其他特效的关系

### 6.1 战斗特效完整清单

| 特效 | 文档位置 | 当前状态 |
|------|---------|---------|
| 攻击命中特效（火/冰/雷/普通） | 本文档 | ✅ 已实现（MVP版） |
| 护盾获得特效 | 本文档 | ✅ 已实现（MVP版） |
| 受伤闪红特效 | 本文档 | ✅ 已实现（MVP版） |
| 浮动数字特效 | 本文档 | ✅ 已实现（MVP版） |
| 意图切换特效 | `visual-design-mvp.md` §6 | 📝 设计完成，待实现 |
| 场景转场特效 | `visual-design-mvp.md` §6 | 📝 设计完成，待实现 |
| Typewriter文字效果 | `visual-design-mvp.md` §6 | 📝 设计完成，待实现 |
| 选项滑入特效 | `visual-design-mvp.md` §6 | 📝 设计完成，待实现 |
| 卡牌选中/悬停特效 | `visual-design-mvp.md` §4 | 📝 设计完成，待实现 |

---

*文档版本：v1.0*
*编制：美术设计师*
