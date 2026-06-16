# TASK-COV-013 · 剑鸣音效（LOGO浮现）编导文档

## 基本信息

| 字段 | 内容 |
|------|------|
| 资产ID | sfx_cover_sword |
| 任务ID | TASK-COV-013 |
| 产出物路径 | `assets/audio/sfx_cover_sword.wav` |
| 规格要求 | 1-2秒，单次触发 |
| 优先级 | **P0** — 必须有 |

---

## 一、设计意图

这是封面场景中LOGO"一世仙"浮现时触发的音效。一声清脆的剑鸣——像是长剑出鞘的瞬间，又像是剑意划破虚空的声音。它要完成两个功能：

1. **听觉锚点**：在封面BGM的安静氛围中，这一声剑鸣是"封面动画开始"的明确信号
2. **品牌印记**：让玩家在听到这个声音时，联想到"一世仙"这个游戏

---

## 二、情绪与音色

**核心情绪**：凌厉、清冷

这不是武侠片中那种"锵——"的金属碰撞声，而是更内敛的、带有灵气感觉的剑鸣。像是在寂静的山巅，有人轻轻一拨剑身，剑刃发出的一声悠长的嗡鸣。

**音色关键词**：
- 金属质感但不过度锐利（不是刀砍铁板的声音）
- 带有泛音的"嗡鸣"感（像寺庙铜钟被敲击后的余韵，但频率更高、更薄）
- 有"气"的成分——不是纯物理碰撞，而是剑气振动

---

## 三、技术参数

| 参数 | 值 |
|------|-----|
| 时长 | 1.2 - 1.8秒（含完整的Attack-Sustain-Decay） |
| 格式 | WAV，48kHz，16bit，单声道（音效通常单声道即可） |
| 音高 | 基频约2000-4000Hz，泛音可延伸至8000Hz+ |
| 动态 | 起音瞬态尖锐（Attack < 10ms），之后快速衰减 |

---

## 四、声音结构（时域设计）

```
时间轴：
0.00s ─────── 0.05s ─────── 0.30s ─────── 1.50s
  │             │              │              │
  ▼             ▼              ▼              ▼
[极短瞬态]   [金属泛音爬升]  [主体剑鸣]    [尾音消散]
  "叮"          ↗ shimmer      "嗡————"      淡入无声
  Attack       Sustain前      Sustain        Decay
```

### 详细分层

| 层 | 时间 | 描述 | 频率范围 | 音量 |
|----|------|------|----------|------|
| L1 瞬态攻击 | 0.00 - 0.05s | 极短的高频"叮"声，像指甲弹击剑刃 | 4000-12000Hz | ff（很强，但极短） |
| L2 金属泛音 | 0.02 - 0.30s | 泛音列快速建立，从低到高"爬升" | 1000-8000Hz | f → mf |
| L3 主体嗡鸣 | 0.05 - 1.00s | 剑鸣的核心 sustaining 音，带轻微颤音(vibrato) | 2000-5000Hz为主 | mf → mp |
| L4 气感尾韵 | 0.80 - 1.50s | 极轻的"气声"余韵，像是剑气消散在空气中 | 1000-3000Hz | pp → 静音 |

---

## 五、空间感设计

| 参数 | 值 |
|------|-----|
| 声像 | 中央 |
| 混响 | 中等混响（RT60约1.5秒），模拟石壁环境 |
| 早期反射 | 明显的早期反射，增加空间感 |
| 距离感 | 中距离（3-5米），不要太近（会太刺耳），不要太远（失去锐利感） |

**空间叙事**：这个声音应该让玩家感觉——剑就在面前约一臂之距，在一个有石壁的山洞/山巅环境中。

---

## 六、触发时机（与画面配合）

```
画面时间线：
[黑屏] → [LOGO笔画开始浮现] → [LOGO完全显现] → [BGM渐入]
  0s          0.3s                   1.0s           1.5s
              ↑
           剑鸣音效触发点
```

剑鸣音效在LOGO笔画开始浮现的瞬间触发。音效的锐利起音对应笔画的第一笔"一"的起笔动作。

---

## 七、SongGeneration 提示词（ComfyUI）

### description 字段

```
A single short sword sound effect for a Chinese xianxia game logo reveal. Duration 1.5 seconds. Starts with an extremely brief sharp metallic "ting" transient attack like a fingernail flicking a blade edge, followed immediately by a sustained resonant sword hum with shimming overtones that rise and then slowly decay. The tone is cold, ethereal and qi-infused — not a heavy metallic clang or clash, but a refined, spiritual sword chime. The sustain has a subtle vibrato suggesting living sword energy. The tail fades into a faint breath-like whisper of dissipating sword qi. Frequency centered around 3000Hz with harmonics extending to 8000Hz. Medium hall reverb with clear early reflections suggesting a stone mountain environment. Mono, 48kHz. Sharp attack under 10ms, exponential decay over 1.5 seconds. Style: Chinese fantasy cultivation sword resonance, cold and clear, spiritual and otherworldly, not aggressive.
```

### 标签补充（如有tags字段）

```
sound effect, sfx, sword, blade, chime, resonance, hum, metallic, ethereal, xianxia, Chinese fantasy, cold, clear, sharp attack, long decay, qi, spiritual, brief, 1.5 seconds, logo reveal, transient
```

---

## 八、备选方案

如果AI生成无法达到理想效果，以下为手动合成/调用的备选思路：

1. **方案A：采样+处理** — 找一段金属打击乐采样（如三角铁/音叉），做pitch shift到3000Hz区间，加reverb和chorus
2. **方案B：合成器设计** — 用正弦波+锯齿波的泛音叠加，快速ADSR包络，加大量reverb
3. **方案C：简化版** — 仅保留L1(瞬态) + L3(嗡鸣)两层，去掉中间过渡，总时长缩短至0.8秒

---

## 九、制作注意事项

1. **不要做长**：1-2秒是极限，超过2秒就拖沓了，会影响封面动画节奏
2. **不要做重**：这是仙侠不是暗黑动作游戏，剑鸣要有"灵气"而非"杀气"
3. **音量平衡**：此音效在最终混音中应明显突出于BGM（BGM此时应是最弱段），但不应刺耳到让用户想调低音量
4. **测试**：在实际游戏场景中反复播放测试，确保与LOGO动画帧精确对齐
5. **MVP注意**：本音效为P0必须有，如果AI生成不理想，方案C（简化版0.8秒）可作为最小可用版本

---

*编制：配乐编导师 | 版本：v1.0 | 关联ISSUE：#2*