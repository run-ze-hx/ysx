# MVP 战斗音效 + BGM · 编导总览

> 关联ISSUE：#7 | 编制：配乐编导师 | 版本：v1.0

---

## 任务完成状态

| 任务ID | 资产 | 优先级 | 状态 | 编导文档 | 产出物路径 |
|--------|------|--------|------|----------|-----------|
| TASK-A01-01 | 基础战斗BGM（普通怪） | **P1** | ✅ 编导完成 | [bgm-battle-normal-direction.md](./bgm-battle-normal-direction.md) | `assets/audio/bgm_battle_normal.ogg` |
| TASK-A01-02 | Boss战BGM（瓶颈Boss双阶段） | **P1** | ✅ 编导完成 | [bgm-battle-boss-direction.md](./bgm-battle-boss-direction.md) | `assets/audio/bgm_battle_boss.ogg` |
| TASK-A01-03 | 修炼场景BGM | **P1** | ✅ 编导完成 | [bgm-cultivation-direction.md](./bgm-cultivation-direction.md) | `assets/audio/bgm_cultivation.ogg` |
| TASK-A01-04 | 陨落场景BGM | **P1** | ⏳ 后续补 | — | `assets/audio/bgm_death.ogg` |
| TASK-A01-05 | 冲击瓶颈场景BGM | **P1** | ⏳ 后续补 | — | `assets/audio/bgm_breakthrough.ogg` |

| 任务ID | 资产 | 优先级 | 状态 | 编导文档 | 产出物路径 |
|--------|------|--------|------|----------|-----------|
| TASK-A01-10 | 出牌音效 | **P0** | ✅ 编导完成 | [sfx-battle-core-direction.md](./sfx-battle-core-direction.md) | `assets/audio/sfx_card_play.wav` |
| TASK-A01-11 | 攻击命中音效 | **P0** | ✅ 编导完成 | [sfx-battle-core-direction.md](./sfx-battle-core-direction.md) | `assets/audio/sfx_attack_hit.wav` |
| TASK-A01-12 | 护盾格挡音效 | **P0** | ✅ 编导完成 | [sfx-battle-core-direction.md](./sfx-battle-core-direction.md) | `assets/audio/sfx_shield_block.wav` |
| TASK-A01-13 | 敌人攻击音效 | **P0** | ✅ 编导完成 | [sfx-battle-core-direction.md](./sfx-battle-core-direction.md) | `assets/audio/sfx_enemy_attack.wav` |
| TASK-A01-14 | 胜利音效 | **P0** | ✅ 编导完成 | [sfx-battle-core-direction.md](./sfx-battle-core-direction.md) | `assets/audio/sfx_victory.wav` |
| TASK-A01-15 | 失败/陨落音效 | **P0** | ✅ 编导完成 | [sfx-battle-core-direction.md](./sfx-battle-core-direction.md) | `assets/audio/sfx_defeat.wav` |
| TASK-A01-16 | 抽牌音效 | **P0** | ✅ 编导完成 | [sfx-battle-core-direction.md](./sfx-battle-core-direction.md) | `assets/audio/sfx_card_draw.wav` |
| TASK-A01-17 | 真元不足音效 | **P0** | ✅ 编导完成 | [sfx-battle-core-direction.md](./sfx-battle-core-direction.md) | `assets/audio/sfx_mana_fail.wav` |
| TASK-A01-18 | 结束回合音效 | **P0** | ✅ 编导完成 | [sfx-battle-core-direction.md](./sfx-battle-core-direction.md) | `assets/audio/sfx_end_turn.wav` |
| TASK-A01-19 | 回合开始音效 | **P0** | ✅ 编导完成 | [sfx-battle-core-direction.md](./sfx-battle-core-direction.md) | `assets/audio/sfx_turn_start.wav` |
| TASK-A01-20 | 剧情typewriter嘀声 | **P1** | ✅ 编导完成 | [sfx-battle-core-direction.md](./sfx-battle-core-direction.md) | `assets/audio/sfx_typewriter.wav` |
| TASK-A01-21 | 选项点击音效 | **P1** | ✅ 编导完成 | [sfx-battle-core-direction.md](./sfx-battle-core-direction.md) | `assets/audio/sfx_choice_click.wav` |

---

## MVP 音乐策略说明

根据设计文档 `design-wip.md` §8.8 明确标注：**「音乐（除最基础音效外不做）」**。

### 优先级定义

| 级别 | 定义 | 范围 |
|------|------|------|
| **P0** | 必须有，缺失影响MVP核心体验 | 10个核心战斗音效（出牌/攻击/格挡/胜负/抽牌/真元不足/回合切换） |
| **P1** | 后续补，提升沉浸感 | 3首BGM（普通战斗/Boss战/修炼）+ 2个剧情音效（typewriter/选项）+ 陨落BGM + 突破BGM |

### P0 最小可用方案

如果资源/时间有限，P0 音效可用以下简化方案：
- 所有战斗音效用短促合成器音色生成（无需AI音乐生成，用Godot内置AudioStreamGenerator即可）
- 每个音效 0.1-0.3 秒，单声道 WAV
- 关键：**风格统一为清脆、有"灵气感"的音色**，不使用真实乐器采样

### P1 BGM 生成注意事项

- 使用 SongGeneration(ComfyUI) 生成时，提示词已按本编导文档提供
- 若AI生成质量不达标，每首BGM均标注了"最小可用简化版本"
- 战斗BGM核心要求：**可循环、不腻、不喧宾夺主**（玩家需专注卡牌策略）

---

## 编导文档索引

| 文档 | 内容 |
|------|------|
| [sfx-battle-core-direction.md](./sfx-battle-core-direction.md) | 12个核心战斗+剧情音效详细编导 |
| [bgm-battle-normal-direction.md](./bgm-battle-normal-direction.md) | 普通战斗BGM编导 |
| [bgm-battle-boss-direction.md](./bgm-battle-boss-direction.md) | Boss战BGM（双阶段）编导 |
| [bgm-cultivation-direction.md](./bgm-cultivation-direction.md) | 修炼场景BGM编导 |

---

*编制：配乐编导师 | 版本：v1.0 | 关联ISSUE：#7*
