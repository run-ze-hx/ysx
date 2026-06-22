# 战斗反馈 TODO（下一轮做）

> 上一轮（2026-06-23）做完了：破绽三档伤害数字、顿帧 hit-stop、击杀慢镜头、升级金色提示、背包升级卡标识、数值重平衡 B 方案。
>
> 本文档列剩下的两块——**音效** 和 **粒子火花**——以及一些零散小项。

最后更新：2026-06-23

---

## 1. 音效（权重最高，成本最低）

### 现状
`AudioManager` 已存在并接入：`play_sfx(name)`。但命中等关键反馈**没有音效**，或音效覆盖不全。

### 需要补的事件音（按优先级）

| 优先级 | sfx key | 触发点 | 参考 |
|---|---|---|---|
| P0 | `hit_heavy` | 破绽 ×2 满破命中（tier 2） | 低频重击 + 玻璃碎裂感 |
| P0 | `hit_medium` | 半破 ×1.5 命中（tier 1） | 中频砍击 |
| P0 | `crit_number` | 大字飘出时（tier ≥ 1） | 短促金属叮 |
| P1 | `player_hurt_heavy` | 主角受击 ≥10 伤害 | 现有 `player_hurt` 的强化版 |
| P1 | `block_gain` | 打出 BLOCK 卡 | 现有 `bell` 可复用，或换成更"护盾"的音 |
| P1 | `card_play_heavy` | 打出 3 费卡 | 比 `card_draw` 更厚重 |
| P2 | `stagger_break` | 敌人进入破绽状态 | 锁链断 / 玻璃碎 |
| P2 | `kill_blow` | 击杀慢镜头触发 | 低频 boom + 残响 |
| P2 | `parry_success` | 见切/招架反伤成功 | 清脆金属交击 |

### 实施步骤
1. 素材放到 `project/assets/audio/sfx/`（目录可能要新建）
2. 在 `AudioManager` 的 sfx 字典里注册（看 `scripts/autoload/audio_manager.gd`）
3. 在 `battle_scene.gd` 对应的触发点 `AudioManager.play_sfx("hit_heavy")` 等
4. **关键触发点参考**（battle_scene.gd）：
   - tier 2 命中：line 1344 `_show_damage_number(actual, "enemy", damage_type, stagger_tier)` 之前
   - tier 1 命中：同上
   - 主角受击：line 2037 / 2087 附近的 `_player_hurt_fx(actual)`
   - 破绽状态触发：line 1686 附近 `enemy_is_staggered = true` 之后
   - 击杀慢镜头：`_on_battle_victory` 里 `await _kill_slow_mo(0.45)` 之前
   - 招架反伤：line 1994 / 2055 附近

### 注意
- 素材格式 wav（无版权问题，从 freesound.org 或 opengameart.org 找）
- 文件命名：`sfx_hit_heavy.wav` 等
- 文件大小 < 100KB 每个（裁剪到 0.5-1.5s）

---

## 2. 粒子火花（中等成本）

### 现状
命中只有静态 PNG 闪图（`hit_normal/fire/ice/lightning.png`），没有实时粒子。

### 需要补的粒子效果

| 类型 | 触发 | 参数建议 |
|---|---|---|
| 命中火花 | 玩家普通攻击命中 | 8-12 个黄色火花，0.3s 寿命，向外辐射 |
| 火系冲击 | fire damage_type 命中 | 15 个红橙色粒子，向上飘 |
| 冰系碎裂 | ice damage_type 命中 | 10 个浅蓝粒子，向四周炸开 |
| 雷系电弧 | lightning damage_type 命中 | 5-8 个黄色折线，短促 |
| 破绽爆发 | stagger_tier == 2 时 | 20-30 个金色粒子 + 屏幕径向冲击波 |
| 主角受击血雾 | `_player_hurt_fx` 触发 | 5 个红色粒子从主角位置喷出 |

### 实施方案（二选一）

**方案 A：GPUParticles2D（推荐）**
- 性能好，参数灵活
- 每种粒子做一个 `PackedScene`（`.tscn`），放在 `project/scenes/effects/`
- 触发时 `var fx = preload("res://scenes/effects/hit_sparks.tscn").instantiate(); fx.global_position = ...; add_child(fx)`
- 设置 `one_shot = true`，自动 `queue_free`（用 tween 延迟 1s）

**方案 B：CanvasDraw 自绘**
- 不需要素材，全代码画
- 性能稍差但灵活
- 适合做"破绽爆发"这种一次性大效果

### 实施步骤
1. 先做 1 个命中火花（方案 A），验证工作流
2. 复制模板做火/冰/雷 3 种属性变体
3. 最后做破绽爆发 + 主角血雾
4. 在 `_show_hit_effect`（line 601）旁边新增 `_spawn_hit_particles(damage_type, tier)`

---

## 3. 其他零散 TODO

### 3.1 主角前冲攻击动画
- 攻击时精灵向前 lunge 一下（30-50px）再回位
- 实施点：`"DAMAGE"` effect 处理，`_set_player_anim("attack")` 附近
- 参考：`_player_hurt_fx` 的击退 tween 反向做

### 3.2 敌人受击后退
- 敌人精灵命中时向右（远离玩家方向）小幅击退
- 实施点：`_show_hit_effect` 之后
- 参考：`_player_hurt_fx` 击退逻辑

### 3.3 暴击/破绽满时屏幕径向冲击波
- tier 2 命中时，从命中点向外扩散一个金色冲击波圈
- 用 `Sprite2D` + scale 动画 + alpha 淡出
- 简单写法：1 个 PNG 环 + tween，0.3s

### 3.4 升级提示强化
- 现在只有"升级成功"金色字
- 可以加：升级瞬间一道金光从下往上扫过卡面（tween + 渐变 ColorRect）

---

## 4. 数值设计.md 需同步

`数值设计.md` 里记录的是旧数值（HP 30、升级 +5、初始牌组 6/3/2）。B 方案落地后需同步：

- 玩家 max_hp：30 → **50**
- 升级 max_hp 成长：+5 → **+10**
- 初始牌组：6/3/2 → **5/4/2**（火球术×2、金钟罩×4、凝神×2、突刺×2、灵力冲击×1）
- 新增卡：玄女伞（1费 DEFEND，BLOCK 5 + thorns 3）、金身诀（2费 DEFEND RARE，BLOCK 12 -1 真元）
- BLOCK 成长机制：每打 1 张防御卡 +1（封顶 +3）
- 敌人伤害封顶：精英 ≤12，BOSS ≤18

---

## 5. 验证清单（下次做之前）

- [ ] 先开新档跑 2 把，确认 B 方案数值手感
- [ ] 重点关注：精英怪不再一下秒、BLOCK 成长可见、金身诀反噬生效
- [ ] 如果数值仍偏，再考虑 C 方案（单次受击 ≤ max_hp × 35%）
