# TASK-A01-01 · 普通战斗BGM 编导文档

## 基本信息

| 字段 | 内容 |
|------|------|
| 资产ID | bgm_battle_normal |
| 任务ID | TASK-A01-01 |
| 产出物路径 | `assets/audio/bgm_battle_normal.ogg` |
| 规格要求 | 1:30 - 2:00，无缝循环(loop) |
| 优先级 | **P1** — 后续补 |

---

## 一、情绪与氛围

**核心情绪**：沉稳、内敛、有张力

修仙战斗不是爽文打斗——不是刀光剑影的激烈交锋，而是策略博弈中的心静如水。这首BGM要营造"棋手对弈"般的紧张感，不是"武将对决"的激昂。

**情绪弧线**：
```
沉稳起笔 → 微妙紧张 → 策略沉思 → 力量释放 → 回归沉稳 → 无缝循环
```

**关键原则**：
- **不喧宾夺主**：玩家需要思考出牌策略，BGM不能干扰认知
- **不单调乏味**：1-5分钟循环不能让人想静音，但也不能抢注意力
- **有仙侠味道**：古琴/笛/鼓的组合，不使用交响乐或电子舞曲

---

## 二、技术参数

| 参数 | 值 |
|------|-----|
| BPM | 80-90（中速，如稳健的心跳） |
| 调式 | 五声音阶（商调/角调），偏中性偏紧 |
| 时长 | 1:30 - 2:00（含无缝循环接点） |
| 格式 | OGG Vorbis，44.1kHz，立体声 |
| 动态范围 | 中等动态，避免大起大落，保持在 mf-f 范围 |

---

## 三、主乐器配置

| 乐器 | 角色 | 音区 | 备注 |
|------|------|------|------|
| 古琴 | 律动骨架 | 中低音区 | 持续的拨弦节奏，提供沉稳的底座律动 |
| 笛（竹笛） | 紧张感线条 | 中高音区 | 吹奏短促旋律片段，暗示"出招"时机 |
| 鼓（堂鼓/小鼓） | 节奏支撑 | 低音区 | 简约的鼓点，每拍或每两拍一下，不密集 |
| 编钟 | 点缀 | 中高音区 | 每4-8小节轻敲一音，增加仪式感 |

**不使用的乐器**：钢琴、电吉他、合成器pad（不用氛围铺底）、弦乐群（留给Boss战）

---

## 四、段落结构

### A段：沉稳律动（0:00 - 0:20）
- **情绪**：冷静、准备
- **乐器**：古琴拨弦节奏 + 鼓点简约律动
- **旋律特征**：古琴弹奏固定音型（如"空-空-低音-空"），像打坐的呼吸节奏。鼓每两拍一击
- **音量**：mp - mf

### B段：微妙紧张（0:20 - 0:45）
- **情绪**：局势紧张，需要思考
- **乐器**：加入竹笛短句
- **旋律特征**：竹笛在古琴律动上穿插短促的上行/下行音型，像对手出招。鼓点密度略微增加
- **编钟**：第40秒处一击
- **音量**：mf

### C段：策略释放（0:45 - 1:10）
- **情绪**：出牌高潮——策略执行的瞬间
- **乐器**：全乐器
- **旋律特征**：竹笛旋律更连贯（不再是碎片），古琴节奏加密。鼓点最强段。编钟连续两击
- **音量**：f（最高段，但不过激——最高不超过f，不是fff）

### A'段：回归沉稳（1:10 - 1:30/2:00）
- **情绪**：回合结束，思考下一手
- **乐器**：竹笛渐出 → 只剩古琴+鼓
- **旋律特征**：回到A段的固定音型，但微妙变化（如节奏错位半拍）
- **音量**：mf → mp

### 循环接点
- A'段末尾古琴音符自然衰减，同时A段的古琴起音无缝接入
- 循环点选在"呼吸"的间隙（古琴两个拨弦之间的留白处）

---

## 五、混音与空间设计

| 层次 | 乐器 | 声像(pan) | 混响量 | 距离感 |
|------|------|-----------|--------|--------|
| 前景 | 笛 | 中偏右 | 少 | 近 |
| 中景 | 古琴 | 中偏左 | 中等 | 中 |
| 底层 | 鼓 | 中央 | 少 | 近-中 |
| 点缀 | 编钟 | 中央 | 大 | 远 |

**混响特征**：中等混响（RT60约1.5秒），模拟山中道场的空间感。不像封面BGM那样空旷，而是有一定的"围合感"——战斗场景的空间应更紧凑。

---

## 六、SongGeneration 提示词（ComfyUI）

### description 字段

```
A background battle music for a Chinese xianxia card game similar to Slay the Spire. Medium tempo around 85 BPM in Chinese pentatonic scale (shang/jiao mode). Guqin plays steady plucked rhythmic patterns as the foundation, with a simple Chinese bamboo flute (dizi) interjecting short melodic phrases suggesting strategic tension. A minimal Chinese tang drum provides light rhythmic support hitting every beat or every other beat. Occasional single bianzhong (bronze bell) chimes add ritualistic weight every 4-8 bars. The mood is calm, focused and subtly tense — like two cultivators in a mental duel, not a physical brawl. Must not be distracting or bombastic. Players need to think about card strategy while this plays. Medium dynamic range staying between mf and f. Medium reverb suggesting a mountain temple courtyard. No synth pads, no orchestral strings, no percussion heavy beats. Loop-friendly structure: steady build to a moderate peak then return to calm. Instruments: guqin, dizi, tang drum, bianzhong. Style: restrained Chinese xianxia battle underscore, meditative combat.
```

### 标签补充

```
instrumental, battle music, card game, chinese traditional, guqin, dizi, drum, pentatonic, xianxia, tactical, calm, focused, loop, medium tempo, no vocals, strategic
```

---

## 七、制作注意事项

1. **核心原则：不抢注意力**——如果玩家玩着玩着想关BGM，就失败了
2. **循环测试**：必须测试连续播放5分钟以上是否产生听觉疲劳
3. **与Boss BGM的关系**：普通战斗BGM应明显弱于Boss BGM的强度，形成对比
4. **与音效的关系**：BGM不应和出牌/攻击音效的频率范围冲突，音效出时BGM最好略有避让
5. **MVP注意**：本曲P1可后续补。MVP阶段可静音运行，或用最简合成音占位（单古琴拨弦循环）

---

## 八、最小可用简化版本（AI生成不达标时）

如果AI生成质量不佳，可用以下简化版：

- 仅保留古琴拨弦固定音型（循环4小节，约10秒）
- 去掉笛子、鼓、编钟
- 纯古琴律动循环，保持"不静音也能接受"的底线

---

*编制：配乐编导师 | 版本：v1.0 | 关联ISSUE：#7*
