# TASK-A01-10~21 · 核心战斗 + 剧情音效 编导文档

## 基本信息

| 字段 | 内容 |
|------|------|
| 任务ID | TASK-A01-10 ~ TASK-A01-21 |
| 产出物 | 12个音效WAV文件 |
| 规格要求 | WAV, 48kHz, 16bit, 单声道 |
| 优先级 | P0 × 10（战斗核心）, P1 × 2（剧情） |

---

## 一、统一设计语言

### 仙侠音效风格锚点

所有音效需统一以下风格特征：

| 维度 | 定义 |
|------|------|
| **音色基调** | 清脆、空灵、有"灵气感"——不是硬科幻的电子音，也不是写实武侠的金属碰撞 |
| **频率倾向** | 中高频为主（2000-8000Hz），避免沉闷低频（修仙者的法术攻击不是蛮力） |
| **起音特征** | 干净利落（Attack 5-20ms），不拖泥带水 |
| **衰减特征** | 余韵适度（Decay 0.1-0.5s），有"气"的消散感 |
| **空间感** | 中等混响（RT60 0.5-1.2s），模拟室内/山洞环境，不做完全dry |
| **禁止元素** | 不使用真实枪声/爆炸/金属碰撞采样；不使用过度的电子synth音色 |

### 音效分类色彩

| 类别 | 色彩关键词 | 听感比喻 |
|------|-----------|---------|
| **出牌/抽牌** | 轻快、灵动 | 如翻开玉简、灵光闪过 |
| **攻击** | 凌厉、锐利 | 如剑气划破虚空 |
| **防御** | 厚实、安宁 | 如灵气护体、金钟共鸣 |
| **胜利** | 澄澈、振奋 | 如劫后余生的清亮钟声 |
| **失败** | 沉重、苍凉 | 如道基动摇的嗡鸣 |
| **系统** | 朴实、明确 | 如木鱼轻敲 |

---

## 二、P0 音效详细编导（10个）

### SFX-01: 出牌音效 `sfx_card_play.wav`

| 字段 | 内容 |
|------|------|
| 任务ID | TASK-A01-10 |
| 时长 | 0.15 - 0.25秒 |
| 触发时机 | 玩家点击手牌→确认打出时 |

**情绪与音色**：轻快、笃定。像翻开一片灵玉竹简，伴随微弱的灵光释放声。

**时域设计**：
```
0.00s         0.05s         0.15s         0.25s
  │              │             │              │
  ▼              ▼             ▼              ▼
[短促"嗒"]   [灵光释放泛音]  [快速衰减]    [消散]
  Attack        Sustain        Decay          tail
```

| 层 | 时间 | 描述 | 频率范围 | 音量 |
|----|------|------|----------|------|
| L1 触发 | 0.00 - 0.05s | 短促的木质/玉石"嗒"声 | 1000-4000Hz | mf |
| L2 灵光 | 0.03 - 0.15s | 极短的高频泛音"叮"闪烁 | 4000-10000Hz | mp → pp |

**SongGeneration提示词**：
```
A short card play sound effect for a Chinese xianxia card game. Duration 0.2 seconds. A crisp brief "tak" sound like a jade slip being snapped open, immediately followed by a faint high-frequency shimmer suggesting spiritual energy release. Clean attack, quick decay. No reverb. Dry, clear, ethereal quality. Single hit, not looped. Mono 48kHz.
```

---

### SFX-02: 攻击命中音效 `sfx_attack_hit.wav`

| 字段 | 内容 |
|------|------|
| 任务ID | TASK-A01-11 |
| 时长 | 0.2 - 0.4秒 |
| 触发时机 | 攻击牌打出→伤害数字弹出时 |

**情绪与音色**：凌厉、有穿透力。如剑气击中目标的瞬间，尖锐但不刺耳，有"灵力注入"的质感。

**时域设计**：
```
0.00s    0.05s    0.15s    0.25s    0.40s
  │        │        │        │        │
  ▼        ▼        ▼        ▼        ▼
[锐利切]  [冲击]   [灵力共鸣] [衰减]  [消散]
  Slash    Impact   Resonance  Fade    Tail
```

| 层 | 时间 | 描述 | 频率范围 | 音量 |
|----|------|------|----------|------|
| L1 切割 | 0.00 - 0.05s | 极快的"嘶"——如剑气划过空气 | 3000-8000Hz | f |
| L2 冲击 | 0.03 - 0.10s | 低频冲击感——如灵力击中 | 200-1000Hz | ff → f |
| L3 共鸣 | 0.08 - 0.25s | 中频余韵——灵力在目标处扩散 | 1000-3000Hz | mp → pp |
| L4 气散 | 0.20 - 0.40s | 极轻的高频尾音 | 4000-6000Hz | pp → 静音 |

**SongGeneration提示词**：
```
A magical attack hit sound effect for a Chinese xianxia card game. Duration 0.3 seconds. Starts with a razor-sharp "hiss" slash like sword qi cutting through air, immediately followed by a low-impact thud of spiritual energy hitting the target. A brief mid-range resonance ring suggests the energy dispersing. Clean sharp transient, medium decay with faint high-frequency tail. Ethereal and piercing but not harsh. Slight hall reverb. Mono 48kHz.
```

---

### SFX-03: 护盾格挡音效 `sfx_shield_block.wav`

| 字段 | 内容 |
|------|------|
| 任务ID | TASK-A01-12 |
| 时长 | 0.3 - 0.5秒 |
| 触发时机 | 敌人攻击被护盾完全吸收时 |

**情绪与音色**：厚实、安宁、有"金钟罩"的共鸣感。不是金属碰撞，而是灵气屏障被撞击后的嗡鸣。

**时域设计**：
```
0.00s    0.08s    0.25s    0.50s
  │        │        │        │
  ▼        ▼        ▼        ▼
[碰撞]   [屏障共鸣] [衰减]   [消散]
  Impact   Bell      Fade     Tail
```

| 层 | 时间 | 描述 | 频率范围 | 音量 |
|----|------|------|----------|------|
| L1 碰撞 | 0.00 - 0.08s | 柔和的冲击感（不是硬碰撞） | 300-800Hz | mf |
| L2 屏障共鸣 | 0.05 - 0.30s | 金钟般的嗡鸣，如铜钟被轻敲后的余韵 | 800-2500Hz | f → mp |
| L3 灵气散 | 0.25 - 0.50s | 轻柔的高频气感消散 | 3000-6000Hz | pp → 静音 |

**SongGeneration提示词**：
```
A shield block sound effect for a Chinese xianxia card game. Duration 0.4 seconds. A soft impact as an enemy attack hits a spiritual barrier, followed by a resonant bell-like hum like a bronze bell being struck gently. The tone is warm and protective, suggesting a qi shield absorbing the blow. Medium sustain with smooth decay. Not metallic or harsh. Gentle reverb suggesting enclosed spiritual space. Mono 48kHz.
```

---

### SFX-04: 敌人攻击音效 `sfx_enemy_attack.wav`

| 字段 | 内容 |
|------|------|
| 任务ID | TASK-A01-13 |
| 时长 | 0.2 - 0.35秒 |
| 触发时机 | 敌人回合执行攻击意图时 |

**情绪与音色**：粗粝、有妖气/魔气感。与玩家攻击的"清锐"形成对比，敌人攻击应偏向"浊"——如妖兽的咆哮低鸣或魔修的邪气冲击。

**时域设计**：
```
0.00s    0.06s    0.15s    0.35s
  │        │        │        │
  ▼        ▼        ▼        ▼
[浊起音]  [冲击波]  [邪气余韵] [消散]
  Gritty   Shock    Miasma    Tail
```

| 层 | 时间 | 描述 | 频率范围 | 音量 |
|----|------|------|----------|------|
| L1 浊起 | 0.00 - 0.06s | 粗粝的"嗡"——偏中低频，有噪音成分 | 200-1500Hz | f |
| L2 冲击 | 0.04 - 0.12s | 低频冲击波 | 100-500Hz | ff → f |
| L3 邪气 | 0.10 - 0.35s | 不谐和的余韵（微妙的频率不稳定性） | 500-2000Hz | mp → pp |

**SongGeneration提示词**：
```
An enemy attack sound effect for a Chinese xianxia card game. Duration 0.3 seconds. A gritty, dark rumble of demonic or beastly energy. The attack has a rough, impure quality contrasting with the player's clean spiritual attacks. A low-frequency shock wave followed by slightly dissonant ominous resonance suggesting corrupted miasma energy. Not a roar or scream — more like a concentrated burst of dark qi. Slight dark reverb. Mono 48kHz.
```

---

### SFX-05: 胜利音效 `sfx_victory.wav`

| 字段 | 内容 |
|------|------|
| 任务ID | TASK-A01-14 |
| 时长 | 0.8 - 1.5秒 |
| 触发时机 | 敌人HP归零→战斗胜利结算面板出现时 |

**情绪与音色**：澄澈、振奋但不张扬。如劫后余生，一声清亮的编钟钟声——既有仪式感，又有"这一战我赢了"的成就感。不是"VICTORY!"的号角，而是"危机已除"的释然。

**时域设计**：
```
0.00s    0.15s    0.40s    0.80s    1.50s
  │        │        │        │        │
  ▼        ▼        ▼        ▼        ▼
[钟鸣起]  [泛音爬升] [钟鸣主体] [余韵]  [消散]
  Strike   Shimmer  Sustain   Ring     Tail
```

| 层 | 时间 | 描述 | 频率范围 | 音量 |
|----|------|------|----------|------|
| L1 钟鸣 | 0.00 - 0.15s | 编钟被敲击的瞬间，清亮 | 2000-5000Hz | ff |
| L2 泛音 | 0.10 - 0.40s | 丰富的泛音列逐渐建立 | 1000-8000Hz | f → mf |
| L3 主体 | 0.15 - 0.80s | 钟鸣的sustain，温暖稳定 | 1500-4000Hz | mf → mp |
| L4 余韵 | 0.60 - 1.50s | 渐弱的共鸣 | 1000-3000Hz | pp → 静音 |

**SongGeneration提示词**：
```
A battle victory sound effect for a Chinese xianxia card game. Duration 1.2 seconds. A clear, luminous bianzhong (bronze bell chime) strike suggesting relief after overcoming danger. The tone is ceremonial and triumphant but restrained — not a bombastic fanfare, more like "the crisis has passed." Rich harmonic overtones that build then slowly decay into peaceful resonance. Ethereal, crystalline, with a sense of ritual completion. Large hall reverb. Mono 48kHz.
```

---

### SFX-06: 失败/陨落音效 `sfx_defeat.wav`

| 字段 | 内容 |
|------|------|
| 任务ID | TASK-A01-15 |
| 时长 | 1.0 - 2.0秒 |
| 触发时机 | 玩家HP归零→进入逃走判定/陨落流程时 |

**情绪与音色**：沉重、苍凉、有叙事重量。如道基崩裂的低沉嗡鸣，伴随碎裂的质感。不是Game Over的刺耳警报，而是"这一世到此为止"的悲凉。

**时域设计**：
```
0.00s    0.15s    0.50s    1.00s    2.00s
  │        │        │        │        │
  ▼        ▼        ▼        ▼        ▼
[沉闷冲击] [碎裂感] [低频嗡鸣] [悲凉余韵] [沉寂]
  Thud     Crack    Drone     Mourn    Silence
```

| 层 | 时间 | 描述 | 频率范围 | 音量 |
|----|------|------|----------|------|
| L1 冲击 | 0.00 - 0.15s | 沉闷的"咚"——如巨石落地 | 80-400Hz | ff → f |
| L2 碎裂 | 0.10 - 0.30s | "咔"的碎裂质感（频率不稳定的破裂声） | 500-3000Hz | f → mp |
| L3 嗡鸣 | 0.20 - 1.00s | 低频drone，持续嗡鸣——道基动摇的隐喻 | 100-500Hz | mf → mp |
| L4 悲凉 | 0.80 - 2.00s | 中频的悲凉泛音，如远处箫声的回响 | 800-2000Hz | pp → 静音 |

**SongGeneration提示词**：
```
A defeat and death sound effect for a Chinese xianxia card game. Duration 1.5 seconds. A heavy, mournful low thud like a foundation stone crumbling, followed by a cracking texture suggesting a cultivator's dao base shattering. A sustained low drone underneath represents instability. The overall mood is tragic and heavy — the weight of a lifetime of cultivation ending. Faint sorrowful overtone in mid-range like a distant flute echo. Dark reverb, descending pitch tendency. Mono 48kHz. Not a game over jingle — a narrative sound of fall.
```

---

### SFX-07: 抽牌音效 `sfx_card_draw.wav`

| 字段 | 内容 |
|------|------|
| 任务ID | TASK-A01-16 |
| 时长 | 0.10 - 0.18秒 |
| 触发时机 | 每回合开始抽牌时，每抽一张触发一次（可叠加） |

**情绪与音色**：轻快、微妙。如从灵泉中抽取一张灵玉简的"沙"声，极短促。

**时域设计**：
```
0.00s         0.05s         0.12s         0.18s
  │              │             │              │
  ▼              ▼             ▼              ▼
[轻薄"沙"]   [微弱灵光]   [快速衰减]    [消散]
  Brush         Shimmer      Fade          Tail
```

| 层 | 时间 | 描述 | 频率范围 | 音量 |
|----|------|------|----------|------|
| L1 沙声 | 0.00 - 0.05s | 轻薄的摩擦声（玉石/纸张质感） | 2000-6000Hz | mp |
| L2 灵光 | 0.03 - 0.10s | 极微弱的高频闪烁 | 5000-10000Hz | pp → 静音 |

**SongGeneration提示词**：
```
A card draw sound effect for a Chinese xianxia card game. Duration 0.15 seconds. A light whispery "shh" sound like drawing a jade slip from a stack, with a faint high-frequency shimmer of spiritual energy. Very brief, clean, airy. Dry, no reverb. Mono 48kHz. Quick attack, fast decay.
```

---

### SFX-08: 真元不足音效 `sfx_mana_fail.wav`

| 字段 | 内容 |
|------|------|
| 任务ID | TASK-A01-17 |
| 时长 | 0.12 - 0.20秒 |
| 触发时机 | 玩家尝试打出真元不足的牌时（UI反馈） |

**情绪与音色**：低沉、否定。如灵力不济的"嗡"一声闷响，告知"不行"。短促不烦人。

**时域设计**：
```
0.00s         0.06s         0.12s         0.20s
  │              │             │              │
  ▼              ▼             ▼              ▼
[闷"嗡"]     [快速衰减]     [微弱余音]    [消散]
  Muffled      Quick         Faint          Tail
```

| 层 | 时间 | 描述 | 频率范围 | 音量 |
|----|------|------|----------|------|
| L1 闷响 | 0.00 - 0.06s | 低频的短促"嗡" | 200-800Hz | mf |
| L2 余音 | 0.05 - 0.20s | 极轻的下行滑音 | 400-600Hz | pp → 静音 |

**SongGeneration提示词**：
```
A mana insufficient sound effect for a Chinese xianxia card game. Duration 0.15 seconds. A brief low muffled "wump" like hitting an energy barrier with insufficient power. Short, clear negative feedback. Slightly descending pitch. Dry, no reverb. Mono 48kHz. Not annoying — should feel like a gentle system warning.
```

---

### SFX-09: 结束回合音效 `sfx_end_turn.wav`

| 字段 | 内容 |
|------|------|
| 任务ID | TASK-A01-18 |
| 时长 | 0.20 - 0.35秒 |
| 触发时机 | 玩家点击"结束回合"按钮时 |

**情绪与音色**：沉稳、过渡性。如木鱼轻敲或磬声——回合结束的仪式信号，平静但不冷漠。

**时域设计**：
```
0.00s         0.08s         0.20s         0.35s
  │              │             │              │
  ▼              ▼             ▼              ▼
[磬石轻敲]   [泛音]       [衰减]       [消散]
  Stone Tap    Overtone      Decay          Tail
```

| 层 | 时间 | 描述 | 频率范围 | 音量 |
|----|------|------|----------|------|
| L1 敲击 | 0.00 - 0.08s | 石磬/木鱼的单次敲击 | 1500-4000Hz | mf |
| L2 泛音 | 0.05 - 0.25s | 清亮的泛音共鸣 | 2000-6000Hz | mp → pp |
| L3 尾音 | 0.20 - 0.35s | 轻柔消散 | 1000-3000Hz | pp → 静音 |

**SongGeneration提示词**：
```
An end turn sound effect for a Chinese xianxia card game. Duration 0.25 seconds. A calm single strike on a qing stone chime or wooden fish, signaling the turn's end. Clear, resonant, ritualistic. A transition sound — neither positive nor negative. Medium reverb. Mono 48kHz.
```

---

### SFX-10: 回合开始音效 `sfx_turn_start.wav`

| 字段 | 内容 |
|------|------|
| 任务ID | TASK-A01-19 |
| 时长 | 0.15 - 0.25秒 |
| 触发时机 | 新回合开始（玩家/敌人均可，但音色有微妙区别） |

**情绪与音色**：清新、唤醒。如晨钟初鸣或清风拂过——"新的一轮开始了"。与结束回合音效形成对仗，但偏向"开"而非"合"。

**时域设计**：
```
0.00s         0.05s         0.12s         0.25s
  │              │             │              │
  ▼              ▼             ▼              ▼
[清亮起音]   [上行泛音]   [衰减]       [消散]
  Bright        Rise          Decay         Tail
```

| 层 | 时间 | 描述 | 频率范围 | 音量 |
|----|------|------|----------|------|
| L1 起音 | 0.00 - 0.05s | 清亮的短促音（比结束回合更明亮） | 2000-5000Hz | mf |
| L2 上行 | 0.03 - 0.12s | 微妙的上行泛音（"升起"感） | 3000-7000Hz | mp → pp |
| L3 尾音 | 0.10 - 0.25s | 轻柔消散 | 1500-4000Hz | pp → 静音 |

**SongGeneration提示词**：
```
A turn start sound effect for a Chinese xianxia card game. Duration 0.2 seconds. A bright, awakening single tone like a morning bell chime. Slightly brighter and more ascending than the end turn sound, suggesting a new beginning. Clean, fresh, with subtle rising overtone quality. Light reverb. Mono 48kHz.
```

---

## 三、P1 音效详细编导（2个）

### SFX-11: 剧情typewriter嘀声 `sfx_typewriter.wav`

| 字段 | 内容 |
|------|------|
| 任务ID | TASK-A01-20 |
| 时长 | 0.03 - 0.06秒 |
| 触发时机 | AVG对话中每出现一个字时触发（高频触发，需极短） |
| 优先级 | P1 |

**情绪与音色**：极轻柔的"嘀"——如毛笔落在宣纸上的触感音。不突兀，听久了不烦。

**SongGeneration提示词**：
```
A typewriter tick sound for visual novel dialogue text. Duration 0.04 seconds. An extremely brief, soft "tik" sound like a brush tip touching rice paper. High frequency, very quiet, non-intrusive. Must not become annoying when triggered rapidly. Dry, no reverb. Mono 48kHz.
```

---

### SFX-12: 选项点击音效 `sfx_choice_click.wav`

| 字段 | 内容 |
|------|------|
| 任务ID | TASK-A01-21 |
| 时长 | 0.08 - 0.15秒 |
| 触发时机 | AVG对话中选项按钮被点击时 |
| 优先级 | P1 |

**情绪与音色**：笃定的"咚"——如玉石印章落下的质感。确认感、仪式感。

**SongGeneration提示词**：
```
A dialogue choice click sound for a Chinese xianxia visual novel. Duration 0.1 seconds. A solid, reassuring "thok" like a jade seal being pressed down. Sense of confirmation and weight. Clean attack, quick resonance, medium reverb. Mono 48kHz.
```

---

## 四、技术规格汇总

| 音效ID | 文件名 | 时长(s) | 优先级 | 音量基准(dBFS) |
|--------|--------|---------|--------|---------------|
| SFX-01 | sfx_card_play.wav | 0.15-0.25 | P0 | -12 |
| SFX-02 | sfx_attack_hit.wav | 0.20-0.40 | P0 | -6 |
| SFX-03 | sfx_shield_block.wav | 0.30-0.50 | P0 | -10 |
| SFX-04 | sfx_enemy_attack.wav | 0.20-0.35 | P0 | -8 |
| SFX-05 | sfx_victory.wav | 0.80-1.50 | P0 | -12 |
| SFX-06 | sfx_defeat.wav | 1.00-2.00 | P0 | -10 |
| SFX-07 | sfx_card_draw.wav | 0.10-0.18 | P0 | -15 |
| SFX-08 | sfx_mana_fail.wav | 0.12-0.20 | P0 | -14 |
| SFX-09 | sfx_end_turn.wav | 0.20-0.35 | P0 | -14 |
| SFX-10 | sfx_turn_start.wav | 0.15-0.25 | P0 | -14 |
| SFX-11 | sfx_typewriter.wav | 0.03-0.06 | P1 | -20 |
| SFX-12 | sfx_choice_click.wav | 0.08-0.15 | P1 | -12 |

---

## 五、Godot 引擎集成建议

### AudioBus 分配

| Bus | 用途 | 音效 |
|-----|------|------|
| Master | 主输出 | — |
| BGM | 背景音乐（独立音量控制） | 所有BGM |
| SFX | 音效主通道 | 所有战斗音效 |
| SFX_Quiet | 安静音效（typewriter等高频触发） | sfx_typewriter |

### 代码调用示例（伪GDScript）

```gdscript
# 音效管理器建议（AudioManager.gd）
# 使用 AudioStreamPlayer2D 池化，避免频繁实例化

func play_sfx(stream: AudioStream, bus: String = "SFX", volume_db: float = 0.0):
    var player := _pool.acquire()
    player.stream = stream
    player.bus = bus
    player.volume_db = volume_db
    player.play()
    # 播放结束后归还池
```

### MVP 最小可用方案（无AI生成）

如AI音效生成不可用，P0音效可用以下Godot内置方案快速替代：

1. **出牌/抽牌/回合切换类**：使用 `AudioStreamGenerator` 生成短促正弦波脉冲 + 白噪声混合
2. **攻击命中**：锯齿波快速衰减 + 带通滤波
3. **护盾格挡**：正弦波 + 长衰减 + 低通滤波
4. **胜负**：多个正弦波叠加形成和弦感

核心原则：**先用合成音占位跑通流程，后续替换为高质量AI生成版本**。

---

## 六、制作注意事项

1. **高频触发音效（抽牌/typewriter）必须极短**：≤ 0.18秒，否则叠加后声音糊成一团
2. **同一类音效的变体**：MVP不要求变体，但未来建议每个音效做2-3个变体随机播放（避免单调）
3. **音量平衡**：攻击/格挡是最响的，抽牌/typewriter是最轻的，避免音效抢BGM的风头
4. **风格统一**：所有12个音效应像一个"音效家族"——不是东拼西凑的免费素材，而是统一设计的
5. **MVP注意**：P0音效是MVP核心体验的一部分，P1可后续补，但P0不应跳过

---

*编制：配乐编导师 | 版本：v1.0 | 关联ISSUE：#7*
