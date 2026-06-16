# TASK-COV-012 · 封面主旋律BGM 编导文档

## 基本信息

| 字段 | 内容 |
|------|------|
| 资产ID | bgm_cover_theme |
| 任务ID | TASK-COV-012 |
| 产出物路径 | `assets/audio/bgm_cover_theme.ogg` |
| 规格要求 | 2-3分钟，无缝循环(loop) |
| 优先级 | **P0** — 必须有 |

---

## 一、情绪与氛围

**核心情绪**：苍凉、坚定、孤独、仙气

这首曲子是玩家第一次接触游戏的声音，需要在2-3秒内建立"仙侠世界"的听觉印象。它不是热血战斗曲，也不是纯粹的冥想曲——它是一个孤独的修仙者站在仙山之巅，面对无尽仙途时的内心独白。苍凉中有坚定，孤独中有力量。

**情绪弧线**：
```
孤独起笔 → 渐入苍凉 → 中段坚定 → 回归寂寥 → 无缝循环
```

---

## 二、技术参数

| 参数 | 值 |
|------|-----|
| BPM | 60-72（缓慢、沉稳，如心跳节奏） |
| 调式 | 五声音阶（宫调或商调），偏小调色彩 |
| 时长 | 2:30 - 3:00（含无缝循环接点） |
| 格式 | OGG Vorbis，44.1kHz，立体声 |
| 动态范围 | 宽动态，最弱处近无声，最强处不过载 |

---

## 三、主乐器配置

| 乐器 | 角色 | 音区 | 备注 |
|------|------|------|------|
| 古琴 | 主旋律/核心乐器 | 中低音区 | 开场独奏，贯穿全曲的骨架 |
| 箫（洞箫） | 次旋律/情感载体 | 中音区 | 第30秒渐入，负责"苍凉"的呼吸感 |
| 弦乐群（大提琴+低音提琴） | 铺底/和声支撑 | 低音区 | 第45秒渐入，不抢旋律，只做氛围基座 |
| 编钟 | 点缀/仪式感 | 中高音区 | 偶尔在乐句末尾敲击一两个音，暗示"道"的存在 |
| 磬 | 氛围层 | 高音区 | 极轻，在背景中偶尔泛音，增加空灵感 |

**不使用的乐器**：钢琴、电吉他、合成器lead、打击乐鼓组（不使用常规节奏鼓点，修仙封面不需要律动感）

---

## 四、段落结构

### A段：古琴独奏（0:00 - 0:30）
- **情绪**：孤独、空旷
- **乐器**：古琴独奏，泛音+散音交替
- **旋律特征**：五声音阶，缓慢下行音型，如叹息。每音之间留足空间（留白是仙侠配乐的灵魂）
- **空间感**：大混响（大厅级），古琴声如在空山之中回荡
- **音量**：pp - p（很弱到弱）

### A'段：箫声渐入（0:30 - 1:00）
- **情绪**：苍凉渐起
- **乐器**：古琴继续 → 第35秒箫声从中景缓缓进入
- **旋律特征**：箫吹奏与古琴对答式旋律，如山谷中的回声。箫的气息感要突出，能听到换气
- **空间感**：箫比古琴略近，形成前中景层次
- **音量**：p - mp

### B段：弦乐铺底（1:00 - 1:45）
- **情绪**：坚定、力量感上升
- **乐器**：古琴+箫+大提琴/低音提琴弦乐群
- **旋律特征**：弦乐不做旋律，做长音pad铺底。古琴和箫的旋律在此段达到最丰富的对位。可以有一个简短的"主题再现"——即A段主旋律的变奏
- **编钟**：在1:20左右，乐句转折处，编钟轻敲一个音
- **音量**：mf - f（中强到强，但不过激）

### A''段：回归寂寥（1:45 - 2:30）
- **情绪**：回归孤独，但有变化——不再是开场的茫然，而是"选择后的平静"
- **乐器**：弦乐渐弱退出 → 只剩古琴+箫 → 最后15秒只剩古琴泛音
- **旋律特征**：A段旋律的变形再现，节奏更自由（rubato），像是回忆
- **音量**：mp - pp

### 循环接点（2:25 - 2:30）
- 最后5秒古琴泛音渐弱至无声，同时第一个音的泛音前奏已隐约可闻
- 循环点需做到无缝衔接，听不出剪辑痕迹

---

## 五、混音与空间设计

| 层次 | 乐器 | 声像(pan) | 混响量 | 距离感 |
|------|------|-----------|--------|--------|
| 前景 | 箫 | 中偏右 | 中等 | 近 |
| 中景 | 古琴 | 中偏左 | 大（大厅混响） | 中 |
| 远景 | 弦乐群 | 展宽（左右） | 大 | 远 |
| 最远 | 编钟/磬 | 中央 | 极大 | 极远 |

**整体混响特征**：模拟高山空谷的自然混响，RT60约3-4秒。不用板式混响或电子混响，要有"石壁回声"的自然感。

---

## 六、SongGeneration 提示词（ComfyUI）

### description 字段

```
A melancholic yet resolute Chinese xianxia theme music. Slow tempo around 66 BPM. Opens with solo guqin (ancient Chinese zither) playing sparse pentatonic melodies with harmonics and open strings in a large hall reverb. At 0:30, a dongxiao (Chinese bamboo flute) gradually enters from mid-distance with breathy, sorrowful phrases answering the guqin. At 1:00, a low string pad of cellos and double basses fades in as harmonic foundation without melodic competition. Occasional single bianzhong (bronze chime bell) strikes at phrase endings add ritualistic weight. The mood is lonely, desolate but unwavering — a lone cultivator standing atop immortal mountains gazing at an endless path. The piece uses Chinese pentatonic scale with minor inflections. No percussion, no electronic instruments. Large natural mountain-valley reverb, wide dynamic range from pp to f. The arrangement gradually builds then recedes, ending with only guqin harmonics fading into silence for seamless loop. Instruments: guqin, dongxiao, cello ensemble, double bass, bianzhong, qing stone chime. Style reference: traditional Chinese instrumental music meets cinematic underscore, reminiscent of Journey to the West soundtrack and classic wuxia film scores.
```

### 标签补充（如有tags字段）

```
instrumental, chinese traditional music, guqin, xiao, string pad, pentatonic scale, xianxia, wuxia, melancholic, resolute, lonely, ethereal, cinematic, slow tempo, no percussion, loop, ambient, meditation, cultivation
```

---

## 七、制作注意事项

1. **留白**：仙侠配乐最重要的特征是"不说满"。音符之间的沉默和音符本身一样重要
2. **避免油滑**：古琴和箫的演奏要有"涩感"，不要过于流畅华丽。录音/采样的表情要偏向克制
3. **循环点**：务必测试循环播放3次以上，确保接点自然无突兀
4. **MVP注意**：本曲为P0必须有，但如果AI生成质量不达标，可用简化版本（仅古琴+箫，去掉弦乐铺底）作为最小可用版本
5. **格式确认**：最终导出为OGG Vorbis格式，适合Godot引擎流式播放

---

*编制：配乐编导师 | 版本：v1.0 | 关联ISSUE：#2*