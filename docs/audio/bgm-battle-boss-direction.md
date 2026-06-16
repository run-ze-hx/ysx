# TASK-A01-02 · Boss战BGM（瓶颈Boss双阶段）编导文档

## 基本信息

| 字段 | 内容 |
|------|------|
| 资产ID | bgm_battle_boss |
| 任务ID | TASK-A01-02 |
| 产出物路径 | `assets/audio/bgm_battle_boss.ogg` |
| 规格要求 | 2:00 - 2:30，分段式（双阶段），可循环 |
| 优先级 | **P1** — 后续补 |

---

## 一、设计意图

瓶颈Boss"魔修劫雷"为双阶段设计（设计文档 §8.3）：一阶段劫雷天降→二阶段魔修现身。BGM必须反映这一结构变化。

### 双阶段需求

| 阶段 | 游戏表现 | 音乐需求 |
|------|---------|---------|
| **阶段一：劫雷** | 天劫降下，雷光交织，Boss为自然/天道之力 | 压迫、庄严、天威——以鼓和编钟为主，雷声暗示 |
| **阶段二：魔修** | 劫雷散去，魔修真身现身，更具人性化的恶意 | 诡异、紧张、策略性——古琴+箫为主，旋律性更强 |

### 实现方案

**方案A（推荐）：单文件两段式**
- 一首完整曲目内分两个段落：0:00-0:55为阶段一，0:55-2:00为阶段二
- 游戏内通过 `AudioStreamPlayer.set_playback_position()` 切换
- 好处：过渡自然、一个文件管理

**方案B：两首独立BGM**
- `bgm_boss_phase1.ogg` + `bgm_boss_phase2.ogg`
- 游戏内阶段切换时crossfade
- 好处：更灵活，但需管理过渡

本编导采用**方案A**。

---

## 二、情绪与氛围

**核心情绪**：压迫 → 诡异、庄严 → 危机

Boss战是境界瓶颈的最高潮。这不是热血沸腾的最终决战，而是"生死存亡"的紧绷感。劫雷是天道的考验——庄严而无情；魔修是人的堕落——诡异而危险。

**情绪弧线**：
```
阶段一：
  [天劫降临] → [压迫鼓阵] → [雷光闪烁] → [劫雷高潮]
                                        ↓ (阶段切换)
阶段二：
  [魔修现身] → [诡异旋律] → [紧张策略] → [生死博弈] → 循环
```

---

## 三、技术参数

| 参数 | 值 |
|------|-----|
| BPM | 阶段一 70-80（缓慢有力）；阶段二 85-95（略快，更紧迫） |
| 调式 | 阶段一：宫调（庄严、天）；阶段二：变调偏暗（魔气、人性） |
| 时长 | 阶段一 0:00-0:55；过渡 0:55-1:00；阶段二 1:00-2:00 |
| 格式 | OGG Vorbis，44.1kHz，立体声 |
| 动态范围 | 阶段一强动态（ff-pp）；阶段二中等动态（mf-f） |

---

## 四、主乐器配置

| 乐器 | 阶段一角色 | 阶段二角色 | 备注 |
|------|-----------|-----------|------|
| 大鼓（堂鼓/战鼓） | ★ 核心：压迫性鼓点 | 退为辅助：节奏底座 | 阶段一每拍或半拍一击 |
| 编钟 | ★ 核心：庄严天威 | 退为点缀 | 阶段一连续敲击序列 |
| 古琴 | 辅助：低音嗡鸣 | ★ 核心：诡异旋律 | 阶段二展现魔修的"人性" |
| 箫（洞箫） | 不出现 | ★ 核心：紧张对位 | 阶段二与古琴对答 |
| 弦乐群（低音） | 铺底drone | 退为氛围层 | 增加厚度 |

---

## 五、段落结构

### 阶段一：劫雷天降（0:00 - 0:55）

#### P1A段：天劫降临（0:00 - 0:20）
- **情绪**：庄严、不可抗拒的力量降临
- **乐器**：大鼓低频锤击 + 弦乐低音drone
- **旋律特征**：无旋律，纯节奏+氛围。鼓点从缓慢（每2拍一击）逐渐加密（每拍一击）。弦乐做持续低音
- **音量**：pp → mf（渐强，如雷云逼近）

#### P1B段：劫雷高潮（0:20 - 0:55）
- **情绪**：天劫全力降临，压迫到极点
- **乐器**：大鼓+编钟+弦乐drone+古琴泛音点缀
- **旋律特征**：编钟敲击加速序列（模拟雷声的节奏型），鼓点密集。古琴偶尔一个泛音像雷光闪烁
- **音量**：f → ff（达到顶点）
- **结束处理**：第50秒起突然收束——鼓停、编钟最后一击的余韵延至0:55

#### 过渡段：魔修现身（0:55 - 1:00）
- 大鼓停，编钟余韵渐弱
- 古琴单音从寂静中浮现（过渡到阶段二的调式）
- 5秒的"呼吸"——音乐从"天威"切换到"人性"

### 阶段二：魔修现身（1:00 - 2:00）

#### P2A段：诡异开场（1:00 - 1:20）
- **情绪**：劫雷散去，真正的敌人显现——诡异、令人不安
- **乐器**：古琴独奏 → 箫渐入
- **旋律特征**：古琴弹奏偏暗的小调旋律，有"半音"的不稳定感。箫从远处加入，与古琴做不和谐的对位
- **音量**：mp

#### P2B段：紧张策略（1:20 - 1:45）
- **情绪**：与魔修的生死博弈——更有策略感，也更危险
- **乐器**：古琴+箫+大鼓恢复轻节奏
- **旋律特征**：旋律更复杂——古琴和箫交替主导，暗示"攻守交换"。鼓恢复但不密集（阶段一的1/3密度）
- **音量**：mf → f

#### P2C段：循环准备（1:45 - 2:00）
- **情绪**：回归诡异的开场氛围，为循环做准备
- **乐器**：鼓渐弱 → 古琴+箫
- **旋律特征**：P2A段旋律的变奏重现
- **音量**：mp → pp（渐弱，准备无缝循环回P2A）

### 循环设计
- 阶段二可独立循环（1:00-2:00），因为实际Boss战的大部分时间在阶段二
- 阶段一不循环——Boss进入阶段二后不再回阶段一

---

## 六、混音与空间设计

| 层次 | 乐器 | 声像(pan) | 混响量 | 距离感 |
|------|------|-----------|--------|--------|
| 前景 | 箫（P2） | 中 | 中等 | 近 |
| 中景 | 古琴 | 中偏左 | 中等 | 中 |
| 底层 | 大鼓 | 中央 | 少 | 近（压迫感来源） |
| 高层 | 编钟（P1） | 展宽 | 大 | 极远（天威感来源） |
| 背景层 | 弦乐drone | 展宽 | 大 | 极远 |

**混响特征**：
- 阶段一：大混响（RT60 3-4秒），模拟雷云翻涌的广阔天地空间
- 阶段二：中等混响（RT60 1.5-2秒），模拟更"近身"的搏斗空间——从天道回到人间

---

## 七、SongGeneration 提示词（ComfyUI）

### description 字段

```
A two-phase boss battle music for a Chinese xianxia card game. Phase 1 (0:00-0:55): Heavenly tribulation. Slow imposing tempo around 75 BPM in gong mode. Dominated by heavy Chinese war drums (tanggu) building from sparse to intense, with accelerating bianzhong (bronze bell) sequences simulating thunder. Low string drone underneath adds weight. Guqin harmonic plucks sparkle like lightning flashes. No melody — pure rhythm and atmosphere. Gradually builds to ff then suddenly cuts off at 0:55 with a final bell resonance fading. Phase 2 (1:00-2:00): The demonic cultivator appears. Tempo increases to 90 BPM. The texture shifts to intimate and unsettling. Guqin plays dark, unstable melodies with microtonal inflections suggesting demonic corruption. A dongxiao (bamboo flute) enters from mid-distance, creating dissonant counterpoint with the guqin. War drums return but at one-third the density of Phase 1. The mood is eerie, dangerous, and strategic — a personal duel of wits with a corrupted cultivator. Phase 2 loops seamlessly from 1:00 to 2:00. The transition at 0:55-1:00 is a 5-second breathing pause where drums stop and a single guqin note bridges the two phases. Large reverb in Phase 1, medium in Phase 2. Instruments: Chinese war drum, bianzhong, guqin, dongxiao, low strings. Style: Chinese dark fantasy boss battle, two-part structure, ritualistic and tense.
```

### 标签补充

```
instrumental, boss battle, two phase, chinese traditional, xianxia, dark fantasy, war drum, bianzhong, guqin, dongxiao, thunder, demonic, tense, loop, strategic, ritual
```

---

## 八、Godot 引擎集成建议

```gdscript
# Boss战BGM两阶段切换示意
var boss_bgm_phase1_end := 55.0  # 秒
var boss_bgm_phase2_start := 60.0  # 秒

func start_boss_phase_1():
    $BossBGM.play(0.0)

func transition_to_phase_2():
    # 方法1：直接跳转到阶段二起点
    $BossBGM.play(boss_bgm_phase2_start)

func on_boss_defeated():
    $BossBGM.stop()
    $SFX.play_sfx("victory")
```

---

## 九、制作注意事项

1. **双阶段对比是核心**——阶段一和阶段二的听感必须有明显差异，玩家能直觉感到"局势变了"
2. **阶段一不要做旋律**——劫雷是天道之力，没有"人性"，纯节奏+氛围
3. **阶段二旋律要有"扭曲感"**——不是正常的仙侠旋律，而是带有半音/不和谐音的诡异旋律，暗示魔修的堕落
4. **过渡必须顺畅**——5秒过渡期不能突兀，要有"劫雷散去→魔修浮现"的画面感
5. **MVP注意**：本曲P1可后续补。MVP可继续使用普通战斗BGM或静音

---

## 十、最小可用简化版本

如果AI生成无法实现双阶段结构：

**降级方案**：只做阶段二（魔修现身），一首诡异紧张的古琴+箫对位曲，略强于普通战斗BGM。放弃阶段一的劫雷主题，在游戏中通过音效（雷声音效）代替BGM的劫雷感。

---

*编制：配乐编导师 | 版本：v1.0 | 关联ISSUE：#7*
