# TASK-A01-03 · 修炼场景BGM 编导文档

## 基本信息

| 字段 | 内容 |
|------|------|
| 资产ID | bgm_cultivation |
| 任务ID | TASK-A01-03 |
| 产出物路径 | `assets/audio/bgm_cultivation.ogg` |
| 规格要求 | 2:00 - 3:00，无缝循环(loop) |
| 优先级 | **P1** — 后续补 |

---

## 一、情绪与氛围

**核心情绪**：安静、仪式感、"悟道"的余味

修炼场景是战斗之间的"呼吸空间"——玩家在此升功法层、装备法宝、服用灵药、冲击瓶颈。这里的BGM要让玩家感到"沉淀"，像打坐冥想时的心境：安静但不沉闷，有灵气流动的生动感。

**情绪关键词**：空灵、澄澈、内省、微妙的灵气流动

**情绪弧线**：
```
空灵起笔 → 灵气渐流 → 内省沉思 → 微妙的提升感 → 回归空灵 → 循环
```

---

## 二、技术参数

| 参数 | 值 |
|------|-----|
| BPM | 50-60（非常缓慢，如深度冥想时的呼吸） |
| 调式 | 五声音阶（宫调），偏明亮、纯净 |
| 时长 | 2:30 - 3:00（含无缝循环接点） |
| 格式 | OGG Vorbis，44.1kHz，立体声 |
| 动态范围 | 窄动态，整体保持在 pp - mp（非常安静） |

---

## 三、主乐器配置

| 乐器 | 角色 | 音区 | 备注 |
|------|------|------|------|
| 古琴 | 核心氛围 | 低-中音区 | 泛音+空弦音交替，极慢节奏 |
| 磬 | 点缀/灵气暗示 | 高音区 | 极偶尔的轻击，像灵气在空中闪烁 |
| 箫（洞箫） | 次要氛围（中段渐入） | 中音区 | 气息悠长的长音，不做旋律，做"呼吸" |

**不使用的乐器**：鼓（修炼不需要节奏压力）、笛（太活跃）、编钟（太庄严/仪式感太重）

**特殊处理**：
- 可加入极轻的自然环境音底噪（微弱的风声/流水声），通过单独的环境音层叠加实现
- 本编导仅负责BGM，环境音另编导

---

## 四、段落结构

### A段：空灵起笔（0:00 - 0:40）
- **情绪**：进入修炼状态，心境逐渐沉静
- **乐器**：古琴独奏
- **旋律特征**：古琴泛音开场，每5-8秒一个音，音符之间大量留白。偶尔一个空弦低音加深空间感
- **空间感**：极大混响（RT60 4-5秒），如在深山洞穴中冥想
- **音量**：pp - ppp（极弱）

### B段：灵气渐流（0:40 - 1:20）
- **情绪**：修炼过程中灵气在体内流动的微妙感觉
- **乐器**：古琴 + 箫渐入 + 磬轻击
- **旋律特征**：古琴的音符略微加密（每3-5秒一音），有微妙的旋律走向（不再是随机散音）。箫从远处吹一个悠长的单音（约8-10秒），像是"呼吸"。磬在乐句间隙极轻一击
- **音量**：pp - mp

### C段：内省沉思（1:20 - 2:00）
- **情绪**：深度修炼的内省，"悟道"的边缘
- **乐器**：古琴+箫
- **旋律特征**：古琴有最复杂的段落——一段缓慢的五声音阶下行旋律（如"叹气"），但节奏极自由（rubato）。箫回应一个上行长音（如"吸气"）。两者形成"呼-吸"的对话
- **音量**：p → mp（这是BGM最"活跃"的一段，但"活跃"是相对的——绝对音量仍然很低）

### A'段：回归空灵（2:00 - 2:30/3:00）
- **情绪**：修炼完毕或继续，回到沉静
- **乐器**：箫渐出 → 只剩古琴
- **旋律特征**：回到A段的泛音散音状态
- **音量**：mp → pp

### 循环接点
- A'段末尾古琴泛音自然衰减，同时A段的第一个泛音无缝接入
- 循环点应在"呼吸"的间隙

---

## 五、混音与空间设计

| 层次 | 乐器 | 声像(pan) | 混响量 | 距离感 |
|------|------|-----------|--------|--------|
| 前景 | 箫（B/C段） | 中 | 大 | 中 |
| 中景 | 古琴 | 中偏左 | 极大 | 中 |
| 远景 | 磬 | 中央 | 极大 | 极远 |

**混响特征**：极大混响（RT60 4-5秒），模拟深山石室或洞穴的自然混响。修炼场景应是游戏中"最空旷"的听觉空间。混响的尾音本身就是"灵气消散"的隐喻。

---

## 六、SongGeneration 提示词（ComfyUI）

### description 字段

```
A meditation and cultivation background music for a Chinese xianxia game. Extremely slow tempo around 55 BPM in pentatonic gong mode, pure and luminous. Opens with solo guqin playing extremely sparse harmonics and open strings — one note every 5-8 seconds with vast silence between them. Large natural cave reverb (RT60 4-5 seconds). At 0:40, a dongxiao (Chinese bamboo flute) gradually enters from far distance playing a single long breath note lasting 8-10 seconds. Occasional qing stone chime strikes at ultra-quiet volume suggest spiritual energy flickering. The guqin becomes slightly more active with a slow descending pentatonic phrase around 1:20, answered by the xiao's ascending long breath — forming a call-and-response "breathe out, breathe in" dialogue. Overall mood: deeply meditative, ethereal, tranquil, with a subtle sense of qi flowing. Must not be boring — the silence between notes should feel alive, not empty. Narrow dynamic range from ppp to mp only. No drums, no rhythm, no melody in conventional sense. Instruments: guqin, dongxiao, qing stone chime. Style: Chinese meditation music, cultivation, zen, daoist contemplation, spacious reverb, minimal, loop.
```

### 标签补充

```
instrumental, meditation, cultivation, chinese traditional, guqin, dongxiao, qing, pentatonic, xianxia, zen, daoist, ambient, minimal, slow, sparse, loop, tranquil, ethereal, quiet, breathing
```

---

## 七、制作注意事项

1. **留白比音符重要**——修炼BGM的核心是"不说满"，音符之间的沉默是"悟道"的空间
2. **绝对音量极低**——这是游戏中音量最低的BGM，不应在任何情况下让玩家觉得吵
3. **不要做旋律**——修炼BGM不是"好听的曲子"，而是"氛围"。如果有人想单独拿出来听这首歌，那就做过了
4. **循环必须自然**——因为修炼场景停留时间可能很长（玩家在思考和选择），BGM循环5分钟以上不能察觉
5. **与战斗BGM的对比**——从战斗切到修炼时，BGM的变化应让玩家明显感到"从紧张到放松"的切换

---

## 八、冲击瓶颈特殊处理

当玩家在修炼场景选择"冲击瓶颈"时，建议：

1. **修炼BGM渐弱**（2-3秒淡出）
2. **瓶颈BGM渐入**（如后续制作 bgm_breakthrough）
3. **MVP简化**：瓶颈时可直接静音或继续播放修炼BGM，靠音效（冲击音效）区分

---

## 九、最小可用简化版本

如果AI生成不达标：

- 仅保留古琴泛音散音循环（每8秒一音，20秒一段循环）
- 去掉箫、磬
- 极简版，但保持"不静音也能接受"的底线

---

*编制：配乐编导师 | 版本：v1.0 | 关联ISSUE：#7*
