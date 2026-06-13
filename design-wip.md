# 一世仙 — 设计 WIP

> **游戏名**：一世仙（"一世" = 一生 = 一命通关；"仙" = 修仙目标）
>
> 状态：增量设计中。每节确认后追加。所有节确认完成后，迁移到 `docs/superpowers/specs/2026-06-12-一世仙-design.md` 作为正式 spec。

---

## 0. 共识快照

| 维度 | 决策 |
|---|---|
| 游戏名 | 一世仙 |
| 题材 | 东方神话 / 仙侠 |
| 叙事框架 | 凡人修仙长跨度（练气 → 筑基 → 金丹 → … → 飞升） |
| 叙事形态 | 打牌 + 过场剧情交替（立绘 + 对话框式 AVG） |
| 战斗骨架 | 杀戮尖塔型（手牌 + 敌人意图 + 费用） |
| 卡牌内涵 | 法术 = 手牌；法宝/灵药/灵宠/功法 = 装备/技能/被动 |
| 境界循环 | 每境界多场战斗（练气 20 层、筑基 10 层等），跨境界有瓶颈局（渡劫） |
| 境界提升 | 战斗给资源 → 玩家主动冲击瓶颈（消耗资源、有失败风险） |
| 死亡循环 | 一命通关；陨落 = 完全重开（无元进度）；渡劫失败可受伤逃走（降境界 + 受伤 debuff） |
| 平台 | Godot |
| MVP 范围 | 单境界原型（练气），紧凑验证型（方案 A） |

---

## 1. 核心体验与设计目标

**核心体验**：玩家在 30-45 分钟里完整走完一个境界的修仙——从初入练气到冲击瓶颈、跨入筑基。每场战斗都是真切的策略博弈；战斗之间通过立绘对话框的过场剧情，让玩家感受到仙侠世界的氛围、人物、与抉择的重量。一命通关的设定让每次决策都紧绷。

**三大设计目标**：

1. **战斗-修炼-剧情三位一体**：三者紧密咬合，任何一环不能孤立存在。战斗给修炼资源，修炼解锁剧情节点，剧情塑造角色与抉择。
2. **真实修仙感**：节奏慢、有仪式感、有"悟道"的余味；不是爽文式的"打怪升级"，而是"今日方知我离大道尚远"的渐进感。
3. **MVP 可验证**：每个系统都做到能跑、能玩、能给人"想再玩一次"的冲动。不为想象中的内容做框架。

**明确不追求**：开放世界、3A 美术、长线运营、多人、商业化设计。本作是单机叙事肉鸽。

---

## 2. 核心循环

**一世的全景**（玩家从开新存档到死亡/通关做什么）：

```
新开局（练气 1 层）
  ↓
探索节点 ──┐
  ↓        │
遭遇战斗 ──┤  ← 每场战斗之间可能有过场
  ↓        │
结算：     │
  - 灵气+  │
  - 掉落   │
  - 功法熟练+ │
  ↓        │
修炼选择 ──┘  ← 提升功法层 / 装备法宝 / 服用灵药 / 冲击瓶颈
  ↓
（重复 N 战，攒够灵气）
  ↓
冲击瓶颈事件 ── 成功 → 跨境界（练气→筑基），过场剧情
            └─ 失败 → 资源扣减 + 可能受伤 debuff
  ↓
（下一境界，循环）
  ↓
渡劫 / 大境界瓶颈局 ── 胜 → 进入下一阶段
                   ├─ 伤逃 → 降境界 + 受伤 debuff
                   └─ 陨落 → 完全重开
  ↓
…直到飞升（最终通关）或陨落
```

**每场战斗的微循环**（杀戮尖塔型）：
- 回合开始：抽 5 张手牌，真元回满（如 3 点）
- 看敌人意图（下回合打你 X 伤害 / 防御 / 施法）
- 出牌：法术牌消耗真元，产生攻击/防御/特效
- 弃牌 → 敌人回合 → 重复
- 敌人 HP = 0 → 战斗胜利
- 玩家 HP = 0 → 战斗失败（进入"逃走 or 死"判定）

**资源流向**：
- 战斗内：真元（每回合重置）→ 法术牌的代价
- 战斗外：灵气（战斗胜利累积）→ 冲击瓶颈 / 升功法层的燃料
- 永久：法宝（装备位）/ 功法（技能树层）/ 灵宠（召唤位）

---

## 3. 整体架构

### 3.1 场景层（Godot Scenes）

| 场景 | 职责 |
|---|---|
| `BootScene` | 启动、加载存档、初始化 Autoload |
| `WorldMapScene` | 当前境界的节点地图（战斗/事件/休息/商人），玩家选路 |
| `BattleScene` | 战斗主循环（杀戮尖塔型） |
| `CultivationScene` | 修炼操作界面（冲击瓶颈、升功法层、装备法宝、服灵药） |
| `StoryScene` | 过场剧情（立绘+对话框式 AVG），含选项分支 |
| `DeathScene` | 陨落结算 → 完全重开确认 |
| `AscensionScene` | 飞升通关（MVP 不实现） |

### 3.2 系统层（Autoload 单例）

| 单例 | 职责 |
|---|---|
| `GameState` | 玩家全局状态：境界、境界层数、HP、本源、灵气、真元、牌组、法宝、功法熟练度、灵宠、剧情变量 |
| `ContentRegistry` | 所有静态内容（卡/敌/事件/法宝/功法/灵药/灵宠/境界），启动时从 `data/` 加载 |
| `RNGService` | 种子随机（肉鸽核心，确保同种子可复现，便于调试与未来"分享种子"） |
| `SaveService` | 单存档读写；陨落即清空 |
| `EventBus` | 跨系统事件总线（玩家受伤、战斗胜利、剧情结束、冲击成功…） |

### 3.3 数据流

```
新开局 → RNGService 生成种子 → 生成当前境界地图（节点树）
  ↓
玩家在 WorldMapScene 选节点
  ↓
根据节点类型路由 → BattleScene / StoryScene / CultivationScene
  ↓
场景结束 → 更新 GameState → 触发 EventBus 事件
  ↓
WorldMapScene 监听事件，推进节点状态
  ↓
攒够灵气 → 解锁 CultivationScene 的"冲击瓶颈"动作
  ↓
冲击成功 → 加载下一境界地图（MVP 仅练气→筑基 stub）
冲击失败 → 扣资源/受伤 debuff
  ↓
HP = 0 且无法逃 → DeathScene → 清档 → 回 BootScene
```

### 3.4 内容数据目录

```
data/
  cards/        法术牌（id, cost, type, effects, text）
  enemies/      敌人（hp, intents, ai, drops）
  relics/       法宝（被动 buff/能力）
  techniques/   功法（层数、每层效果、对境界速度的影响）
  elixirs/      灵药（消耗品效果）
  spirits/      灵宠（召唤/被动）
  events/       剧情事件（条件、文本、选项、后果）
  realms/       境界定义（层数、瓶颈 boss id、地图生成参数）
  nodes/        地图节点模板
```

### 3.5 MVP 简化

- 单境界（练气），跨境界切换做最简 stub（练气→筑基直接进入"开发中"占位）
- 不做种子分享 UI，但保留种子内部表示
- 不做解锁/成就系统

---

## 4. 战斗系统

杀戮尖塔型回合制卡牌战。每场战斗独立结算，状态在战斗间通过 GameState 流转。

### 4.1 回合流程

```
战斗开始
  ↓
洗牌：牌组 → 抽牌堆
  ↓
玩家回合：
  1. 抽 5 张
  2. 真元回满（基础 3，法宝/功法可加）
  3. 显示敌人下回合意图
  4. 玩家出牌 / 用法宝主动技 / 用灵宠主动技
  5. 玩家点"结束回合" → 弃手牌
  ↓
敌人回合：按意图行动 → 更新玩家 HP/状态
  ↓
循环 → 一方 HP=0 或玩家逃走
```

### 4.2 玩家牌组（战斗内）

- **抽牌堆**：未抽到的牌
- **手牌**：当前可出（上限无 / 软上限 10 张视觉警示）
- **弃牌堆**：出过/回合结束弃掉的牌
- **消耗堆**：被"消耗"效果的牌，本场不再抽到（除非有召回效果）

### 4.3 法术牌类型

| 类型 | 作用 | 例子 |
|---|---|---|
| 攻击 | 直接伤害 | 火球术：2 真元，造成 6 火伤 |
| 防御 | 获护盾 | 金钟罩：1 真元，获 5 护盾 |
| 法术 | 特效（抽牌/增伤/反伤…） | 凝神：0 真元，抽 2 张 |
| 功法衍生 | 来自功法的派生牌，每回合概率加入 | 烈焰诀修炼后：火星（1 真元，1 火伤+点燃） |
| 状态 | 临时负面 | 内伤：不可打出，回合末扣 2 HP |

### 4.4 敌人意图

- 敌人头上显示下回合行动：攻击 X / 防御 / 充能 / 施法 / 召唤 / 不明（高阶敌人伪装）
- 玩家可见 → 可提前规划
- 多敌人各自独立意图

### 4.5 法宝（装备位 3-5）

- **被动 buff**：灵符（+1 真元/回合）、玉佩（开局多抽 1 张）…
- **主动技**：有冷却或灵气消耗。雷击符（CD 3，主动 8 伤害）

### 4.6 灵宠（召唤位 1-2）

- **被动产出**：玉兔（每回合 +1 真元）、灵龟（每回合获 2 护盾）
- **主动技**：火鸦（CD 2，主动 4 火伤 + 点燃）

### 4.7 战斗结果与逃跑

- **胜利**：敌人 HP=0 → 结算灵气、掉落（法宝/灵药/灵宠/功法/牌）、可选小回血
- **失败**：玩家 HP ≤ 0
  - 触发**逃走判定**：基于剩余法宝/灵药/灵宠给出"逃走成功率"，玩家选"赌一把逃"或"认陨"
  - 逃走成功：本节点无掉落、回少量 HP、获得"受伤" debuff（如本境界剩余战斗 -1 真元/回合），降境界 1 层
  - 逃走失败：彻底陨落 → DeathScene
- **主动逃跑**：玩家可在战斗中主动放弃，消耗 1 件法宝或 1 颗灵药作为代价，本节点无掉落

### 4.8 关键参数（MVP 默认值，待调）

| 参数 | 默认值 |
|---|---|
| 起始 HP | 30 |
| 起始真元/回合 | 3 |
| 抽牌数/回合 | 5 |
| 起始牌组张数 | 10 |
| 法宝装备位 | 3 |
| 灵宠召唤位 | 1 |
| 胜利回血 | 5 HP |

---

## 5. 修炼系统

修炼是战斗之外的核心循环。玩家通过修炼消耗灵气、提升功法层、装备法宝、最终冲击瓶颈跨境界。

### 5.1 修炼资源

| 资源 | 来源 | 用途 |
|---|---|---|
| **灵气** | 战斗胜利结算（按敌人难度 5-20 不等）；部分事件 | 冲击瓶颈 / 升功法层 / 主动消耗加冲击成功率 |
| **HP** | 战斗内伤害；战斗胜利回少量 | 触底 = 逃走判定 |
| **真元** | 战斗内每回合重置 | 出牌代价（不属于修炼资源，但影响战斗表现） |

MVP 不引入"本源/道基"这类二级永久资源——受伤 debuff 仅是状态效果，不扣永久值。

### 5.2 冲击瓶颈

玩家在 `CultivationScene` 主动选择冲击。流程：

1. 检查灵气是否达到本境界阈值（练气→筑基：50 灵气）
2. 显示冲击面板：
   - **基础成功率**：60%
   - **可选加成投入**（任选叠加）：
     - +20 灵气 → +15% 成功率
     - 1 颗破障丹 → +20% 成功率
     - 1 件法宝永久损耗 → +10% 成功率
   - **失败惩罚预览**：投入全部损失 + HP -10 + 受伤 debuff
3. 玩家确认 → RNG 判定
4. **成功** → 进入下一境界 + 过场剧情
5. **失败** → 扣投入的灵气/物品/法宝损耗，HP -10，进入"受伤" debuff 状态

**设计意图**：玩家面临"稳着来（多攒资源几乎稳过）" vs "冒险（早冲省时间但失败代价大）"的权衡，而不是无脑摁按钮升境界。

### 5.3 功法系统

- 玩家可同时修炼 **1-2 门功法**（MVP 上限 2）
- 每门功法 **3-5 层**
- 每层提供：
  - **被动**：永久 buff（如 +1 真元/回合）
  - **主动/衍生**：解锁新衍生牌（如《烈焰诀》第 2 层解锁"火星"衍生牌）
  - **境界修炼速度**：影响下次冲击瓶颈的基础成功率（如《静心诀》+10% 成功率、《血煞功》-10% 但战斗增伤）
- **突破条件**：
  - 灵气消耗（10 / 层）
  - **至少打完一场战斗**（用户原话：功法层突破至少需要战斗一局）
- **突破流程**：战斗胜利后选"运功消化" → 消耗灵气 → 升一层

**MVP 内置功法（2 门）**：
- 《静心诀》：稳态、加成功率、加真元
- 《烈焰诀》：攻击向、衍生火伤牌、减成功率

### 5.4 法宝（装备位 3）

- **获取**：战斗掉落 / 剧情奖励 / 商人
- **形态**：被动 buff 或主动技（CD/灵气消耗）
- **装备/卸下**：在 CultivationScene 自由切换；MVP 不做"法宝认主"绑定
- **耐久**：MVP 无耐久（除冲击瓶颈的"永久损耗"选项时才消耗）

### 5.5 灵药（消耗品）

| 类型 | 效果 |
|---|---|
| 回血丹 | 战斗内/外恢复 HP |
| 凝气丹 | +灵气 |
| 破障丹 | 冲击成功率 +20% / 战斗中增伤 |
| 解毒丹 | 清除一个 debuff |
| 强身丹 | 永久 +1 最大 HP |

- 战斗中每场限用 1-2 颗
- 战斗外 CultivationScene 可随时使用（除回血丹限战斗内）

### 5.6 灵宠（召唤位 1）

- **获取**：剧情/特殊战斗掉落
- **形态**：被动产出 或 主动技（CD）
- MVP 不做亲密度/喂养

### 5.7 修炼场景 UI 布局

```
┌─ 左：当前状态 ─┐  ┌─ 中：操作 ─┐  ┌─ 右：装备/库存 ─┐
│ 境界: 练气   │  │ [冲击瓶颈]  │  │ 法宝装备槽 ×3   │
│ 层数: 12/20  │  │             │  │ 灵宠召唤槽 ×1   │
│ HP: 22/30    │  │ [升功法层]  │  │                 │
│ 灵气: 38     │  │  ├ 静心诀   │  │ 灵药库存：       │
│ 功法:        │  │  └ 烈焰诀   │  │  回血丹 ×2      │
│  静心诀 L2   │  │             │  │  凝气丹 ×1      │
│  烈焰诀 L1   │  │             │  │                 │
└──────────────┘  └─────────────┘  └─────────────────┘
```

---

## 6. 叙事系统

立绘 + 对话框式 AVG。每段过场是若干"场景帧"的序列，部分帧带选项。

### 6.1 触发机制

| 触发类型 | 例子 |
|---|---|
| **节点触发** | 玩家走到地图上的"剧情节点" → 触发对应事件 |
| **进度触发** | 每境界打满 N 场战斗后强制进入剧情 |
| **冲击前后** | 冲击瓶颈成功/失败各触发对应剧情 |
| **Boss 前后** | 瓶颈 boss 战前后各一段 |
| **条件触发** | 基于剧情变量（"已遇到 X"、"道心 > 50"）解锁/触发 |

### 6.2 一段过场的结构

```
事件 (event)
  ├─ 触发条件 (triggers + conditions)
  ├─ 场景帧序列 (scenes[])
  │   ├─ 帧 1: 背景 + 立绘 + 旁白/对话 + 选项（可选）
  │   ├─ 帧 2: ...
  │   └─ 帧 N: 结算（落地效果）
  └─ 后置效果 (on_complete)
```

### 6.3 场景帧字段

```gdscript
{
  bg: "art/bg/mountain_path",        # 背景图
  speaker: "老者",                    # 说话人名（"" = 旁白）
  portrait: "art/portrait/elder_smile", # 立绘（null = 无立绘）
  text: "小友，可愿拜入我门？",
  choices: [                          # 可选
    {
      text: "拜入青云宗",
      effects: [
        {kind: "set_var", key: "sect", value: "qingyun"},
        {kind: "add_item", id: "jade_pendant"},
        {kind: "go_to_event", id: "qingyun_init"}
      ]
    },
    {
      text: "婉拒，独行修仙",
      effects: [
        {kind: "set_var", key: "independent", value: true},
        {kind: "add_hp", amount: -5}  # 独行受挫
      ]
    }
  ]
}
```

### 6.4 效果类型（effects）

| kind | 作用 |
|---|---|
| `set_var` | 写入剧情变量 |
| `add_item` | 获得物品（法宝/灵药/灵宠/牌） |
| `remove_item` | 失去物品 |
| `add_hp` | HP ± |
| `add_lingqi` | 灵气 ± |
| `add_debuff` | 添加 debuff |
| `go_to_event` | 立即跳转到另一事件 |
| `unlock_node` | 解锁地图节点 |
| `set_flag` | 设置全局 flag |

### 6.5 AVG 呈现细节

- **立绘**：每个 NPC 一张基础立绘 + 2-3 张表情变体（笑/怒/默）。MVP 不做立绘动画
- **背景**：每个场景一张静态背景图
- **文字**：typewriter 逐字出现（每字 30ms），点击跳过当前帧动画
- **选项**：高亮 + 鼠标 hover 反馈
- **音效**：可选，文字出现时轻"嘀"声；选项点击"咚"声

### 6.6 剧情变量与存档

- `GameState.variables: Dictionary` 持有所有剧情变量
- 跨节点/战斗/境界保留（同一世内）
- 死亡清档 → 变量归零
- 事件可读 variables 改变分支（如"如果 sect == qingyun，显示宗门长老剧情"）

### 6.7 MVP 剧情节清单（约 10 段）

| ID | 节点 | 内容 |
|---|---|---|
| `intro` | 开局 | 主角出身、初入修仙、宗门/独行选择 |
| `qi_1` | 练气 5 战后 | 师父/同门初遇，给基础功法 |
| `qi_2` | 练气 9 战后 | 第一次遇到反派势力暗示 |
| `qi_3` | 练气 13 战后 | 内心独白：是否继续 |
| `qi_4` | 练气 17 战后 | 准备瓶颈，师门考验 |
| `pre_breakthrough` | 冲击前 | 心境描写、立 flag |
| `post_breakthrough_ok` | 冲击成功 | 跨入筑基的顿悟 |
| `post_breakthrough_fail` | 冲击失败 | 受挫反思 |
| `pre_boss` | 瓶颈 boss 前 | 反派/劫难亮相 |
| `post_boss` | 瓶颈 boss 后（成功） | 进入筑基 stub |

---

## 7. 死亡 / 失败处理

一命通关是本作的核心张力来源。死亡流程必须既是机制结算，也是叙事时刻。

### 7.1 死亡触发路径

| 路径 | 触发 | 后续 |
|---|---|---|
| **战斗 HP ≤ 0** | 普通战斗中血量触底 | 进入"逃走判定" |
| **瓶颈 boss 战 HP ≤ 0** | 渡劫/瓶颈局中血量触底 | 逃走判定（成功率减半） |
| **冲击瓶颈失败** | §5.2 冲击失败 | 仅扣资源+受伤 debuff，**不直接死**（除非 HP 触底） |
| **主动认陨** | 玩家在 DeathScene 前选择放弃 | 直接进入 DeathScene |

### 7.2 逃走成功率计算

```
基础成功率：20%
每剩余 1 件装备的法宝：+10%
每剩余 1 颗灵药：+5%
拥有特定灵宠（如"灵狐"逃生特性）：+15%
瓶颈 boss 战：所有加成减半
上限：80%（总有失败可能）
```

玩家看到成功率后选「赌一把逃」或「认陨」。

### 7.3 逃走成功

- 本节点无任何掉落
- HP 回到最大值的 30%
- **降境界 1 层**（如当前层数 > 1；如在境界第 1 层则不降）
- 瓶颈 boss 战中逃走成功：直接降回上一境界（最重惩罚）
- 获得"受伤" debuff（见 §7.6）

### 7.4 逃走失败 = 彻底陨落

- 进入 `DeathScene`
- 清档 → 回 `BootScene`
- **无任何元进度、无解锁、无传承**

### 7.5 DeathScene 呈现

```
[陨落背景 CG]

旁白（typewriter）：
"道阻且长，汝于练气十七层陨落。
 修炼三十六战，得《静心诀》第三层。
 与青云宗结缘，又因师门内斗远走。
 此生至此，魂归天地。"

[这一世回顾]
- 修炼：36 战
- 境界：练气 17 层
- 道路：青云宗 / 独行 / ...
- 功法：静心诀 L3、烈焰诀 L1
- 关键抉择：宗门选择、是否吞噬同修...

[重新开始]   ← 唯一按钮
```

### 7.6 受伤 debuff 类型

| Debuff | 效果 | 来源 |
|---|---|---|
| 轻伤 | 本境界剩余战斗 -1 真元/回合 | 逃走成功（普通战斗） |
| 重伤 | 本境界剩余战斗 -2 真元/回合 + 最大 HP -5 | 逃走成功（瓶颈 boss 战） |
| 内伤 | 每场战斗开始 -2 HP | 特殊事件 / 强力敌人 |
| 心伤 | 冲击成功率 -10%（直到下一次成功冲击） | 冲击失败 |

不同 debuff 可叠加。破障丹可清除一个 debuff。

### 7.7 清档细节

```
1. SaveService.delete_save()       # 删除存档文件
2. GameState.reset()                # 清空所有字段
3. RNGService.reseed()              # 重新生成种子
4. 加载 BootScene                   # 回到主菜单/开局
```

### 7.8 设计原则

- **死亡的叙事重量**：不是 Game Over 弹窗，而是这一世的墓志铭
- **不留余地**：玩家必须感受到"这一世真的没了"
- **失败有梯度**：从受伤 debuff → 降境界 → 彻底陨落，三层渐进
- **复盘可见**：DeathScene 给玩家"看自己走错在哪"的机会，但不给"重来时更强"的能力

---

## 8. MVP 内容范围（练气境界原型）

MVP 只做练气一个境界的完整可玩原型，验证核心循环。

### 8.1 内容清单总览

| 类型 | 数量 | 备注 |
|---|---|---|
| 法术牌 | 20-25 张 | 含 5 张初始牌 |
| 敌人 | 8-10 种 | 普通 6-8 + 精英 1-2 + Boss 1 |
| 法宝 | 6-8 件 | 战斗掉落为主 |
| 功法 | 2 门 | 静心诀 + 烈焰诀 |
| 灵药 | 5 种 | 回血/凝气/破障/解毒/强身 |
| 灵宠 | 2 只 | 一被动一主动 |
| 剧情事件 | 10 段 | §6.7 清单 |
| 地图节点 | 约 25 个 | 20 战斗 + 5 非战斗 |

### 8.2 法术牌清单（25 张）

**初始牌组（10 张）**：
- 火球术 ×3（2 真元，6 火伤）
- 金钟罩 ×3（1 真元，5 护盾）
- 凝神 ×2（0 真元，抽 2）
- 突刺 ×2（1 真元，4 伤害）

**可获得（15 张）**：
- 攻击向：烈焰闪、寒冰刺、雷霆斩、九幽毒、五行破
- 防御向：玄武盾、太清护身、五行轮转
- 法术向：摄魂术、回神诀、灵气涌动、破障咒
- 衍生/状态：火星（烈焰诀衍生）、内伤（负面状态）

### 8.3 敌人清单

**普通（6-8 种）**：山狼妖、蜘蛛精、树精、石像鬼、风魔、水鬼、火鸦、土匪修士
**精英（1-2 种）**：千年蛇妖（高血厚防）、邪修散修（牌组对抗）
**Boss（1）**：练气瓶颈 Boss——"魔修劫雷"双阶段（一阶段劫雷天降、二阶段魔修现身）

### 8.4 法宝清单（6-8 件）

- 灵符（被动：+1 真元/回合）
- 玉佩（被动：开局多抽 1 张）
- 玄铁剑（被动：攻击牌 +2 伤害）
- 雷击符（主动：CD 3，造成 8 雷伤）
- 玉兔佩（被动：每回合获 2 护盾）
- 凝神珠（被动：每回合 +1 灵气）
- 五行旗（被动：首次受伤减半）

### 8.5 灵宠清单（2 只）

- 玉兔（被动：每回合 +1 真元）
- 火鸦（主动：CD 2，4 火伤 + 点燃状态）

### 8.6 地图节点分布（练气 20 战）

MVP 采用线性 + 少量分支（每 3-4 战一个分叉点）：

```
开局（剧情 intro）
  ↓
战1 → 战2 → 战3 → [战4 | 事件]    ← 第一次分叉
                          ↓
战5 → 战6 → 战7（剧情 qi_1）→ [战8 | 商人]
                          ↓
战9 → 战10 → 战11（剧情 qi_2）→ [战12 | 休息]
                          ↓
战13 → 战14 → 战15（剧情 qi_3）→ [战16 | 精英战]
                          ↓
战17 → 战18（剧情 qi_4）→ 战19 → 战20（剧情 pre_boss）
                          ↓
[冲击瓶颈节点]（剧情 pre_breakthrough）
  ├─ 成功 →（剧情 post_breakthrough_ok）→ 筑基 stub
  └─ 失败 →（剧情 post_breakthrough_fail）→ 重试 / 受伤继续
```

**节点统计**：战斗 20 + 突发事件 4 + 商人 1 + 休息 1 + 精英 1 + 突破 1 = 约 28 节点

### 8.7 单局目标时长

- 平均 **30-45 分钟**
- 每场战斗 1-2 分钟（普通）/ 3-5 分钟（精英、Boss）
- 过场剧情每段 30 秒-1 分钟

### 8.8 明确不做（YAGNI）

- 多境界（仅练气 → 筑基 stub）
- 多结局（仅基础 1 个）
- 大量 NPC（仅关键 3-5 个）
- 解锁/成就/元进度系统
- 种子分享 UI
- 音乐（除最基础音效外）
- 立绘动画 / Spine
- 多语言（仅中文）
- 设置界面（仅最基础音量）

---

## 9. 数据 / 内容结构（Schema）

所有内容统一用 JSON 或 GDScript Resource 文件存储在 `data/` 子目录。本节定义每类内容的 schema。

### 9.1 通用效果（Effect）

```gdscript
Effect = {
  kind: Enum,           # DAMAGE | BLOCK | DRAW | HEAL | ADD_LINGQI
                        # | APPLY_STATUS | REMOVE_STATUS | SUMMON_DERIVED
                        # | UPGRADE_CARD | DISCARD
  amount: int,
  target: Enum,         # SELF | ENEMY | ALL_ENEMIES | HAND | NONE
  condition: String,    # 可选条件表达式
}
```

### 9.2 法术牌（Card）

```gdscript
Card = {
  id: String,
  name: String,
  description: String,        # 玩家可见效果说明
  flavor_text: String,       # 可选背景文字
  cost: int,                 # 真元消耗
  type: Enum,                # ATTACK | DEFEND | SPELL | DERIVED | STATUS
  tags: Array[String],       # ["fire", "draw", "lightning"]
  effects: Array[Effect],
  rarity: Enum,              # COMMON | UNCOMMON | RARE
  art: String,               # 立绘路径
  upgrade_id: String,        # 升级版 card id
}
```

### 9.3 敌人（Enemy）

```gdscript
Enemy = {
  id: String,
  name: String,
  max_hp: int,
  intents: Array[Intent],    # AI 池（按 ai 字段策略选取）
  ai: String,                # AI 脚本 id（如 "aggressive"、"defensive"）
  drops: DropTable,
  art: String,
  tags: Array[String],
}

Intent = {
  kind: Enum,                # ATTACK | DEFEND | BUFF | CAST | SUMMON | UNKNOWN
  amount: int,
  target: Enum,
  display: String,           # 玩家可见描述
}

DropTable = {
  lingqi: {min: int, max: int},
  relics:    Array[{id: String, chance: float}],
  cards:     Array[{id: String, chance: float}],
  elixirs:   Array[{id: String, chance: float}],
  spirits:   Array[{id: String, chance: float}],
  techniques: Array[{id: String, chance: float}],
}
```

### 9.4 法宝（Relic）

```gdscript
Relic = {
  id: String,
  name: String,
  description: String,
  flavor_text: String,
  type: Enum,                # PASSIVE | ACTIVE
  effects: Array[Effect],    # PASSIVE 用
  active: ActiveSkill,       # ACTIVE 用
  rarity: Enum,
  art: String,
}

ActiveSkill = {
  cooldown: int,             # CD 回合数（0 = 每回合可用）
  lingqi_cost: int,
  effects: Array[Effect],
}
```

### 9.5 功法（Technique）

```gdscript
Technique = {
  id: String,
  name: String,
  description: String,
  levels: Array[Level],
  breakthrough_cost: Array[int],   # 每层突破所需灵气
  realm_speed_modifier: float,     # 对冲击成功率的影响（如 -0.1 / +0.1）
  art: String,
}

Level = {
  passive_effects: Array[Effect],
  derived_card_id: String,         # 解锁的衍生牌
}
```

### 9.6 灵药（Elixir）

```gdscript
Elixir = {
  id: String,
  name: String,
  description: String,
  effects: Array[Effect],
  use_context: Enum,        # BATTLE | WORLD | BOTH
  rarity: Enum,
  art: String,
}
```

### 9.7 灵宠（Spirit）

```gdscript
Spirit = {
  id: String,
  name: String,
  description: String,
  type: Enum,               # PASSIVE | ACTIVE
  passive_effects: Array[Effect],
  active: ActiveSkill,
  art: String,
}
```

### 9.8 剧情事件（Event）

```gdscript
Event = {
  id: String,
  triggers: Array[Trigger],
  conditions: Array[Condition],
  scenes: Array[SceneFrame],
  on_complete: Array[Effect],
  repeatable: bool,
}

Trigger = {
  type: Enum,               # NODE | PROGRESS | PRE_BREAKTHROUGH
                           # | POST_BREAKTHROUGH | BOSS_PRE | BOSS_POST
  node_id: String,         # NODE 用
  progress: int,           # PROGRESS 用（境界内累计战斗数）
}

Condition = {
  kind: Enum,               # VAR_EQ | VAR_NEQ | VAR_GT | VAR_LT
                           # | HAS_ITEM | HP_LT | HP_GT | IN_REALM
  key: String,
  value: Variant,
}

SceneFrame = {
  bg: String,
  speaker: String,          # "" = 旁白
  portrait: String,         # "" 或 null = 无立绘
  text: String,
  choices: Array[Choice],   # 可选；为空 = 仅"继续"
}

Choice = {
  text: String,
  conditions: Array[Condition],
  effects: Array[Effect],
  next_event_id: String,    # 可选；跳转下一事件
}
```

### 9.9 境界（Realm）

```gdscript
Realm = {
  id: String,                       # "liangi" | "zhuji" | ...
  name: String,                     # "练气" | "筑基" | ...
  total_layers: int,                # 20 / 10 / ...
  lingqi_per_layer: int,            # 每层所需灵气
  breakthrough_lingqi: int,         # 冲击瓶颈总门槛
  base_success_rate: float,         # 0.6
  boss_id: String,                  # 瓶颈 boss enemy id
  map_template_id: String,          # 地图模板
}
```

### 9.10 地图节点（MapNode）

```gdscript
MapNode = {
  id: String,
  type: Enum,                # BATTLE | ELITE | EVENT | REST | SHOP
                           # | BOSS | BREAKTHROUGH
  enemy_id: String,         # BATTLE/ELITE/BOSS 用
  event_id: String,         # EVENT 用
  shop_inventory: ShopInv,  # SHOP 用
  next_nodes: Array[String],
  position: Vector2,
}

ShopInv = {
  relics:  Array[{id: String, price: int}],
  elixirs: Array[{id: String, price: int}],
  cards:   Array[{id: String, price: int}],
}
```

### 9.11 玩家全局状态（GameState）

```gdscript
GameState = {
  seed: int,
  realm_id: String,
  realm_layer: int,
  hp: int,
  max_hp: int,
  lingqi: int,
  deck: Array[String],              # card ids
  relics_equipped: Array[String],   # 装备的法宝（≤3）
  spirit_id: String,                # 当前召唤的灵宠
  techniques: Array[{
    id: String,
    level: int,
    battles_since_last_breakthrough: int,   # ≥1 才能再升一层
  }],
  elixirs: Array[{id: String, count: int}],
  debuffs: Array[{id: String, stacks: int}],
  variables: Dictionary,            # 剧情变量
  current_node_id: String,
  visited_nodes: Array[String],
  is_dead: bool,
}
```

### 9.12 文件组织约定

```
data/
  cards/liangi/fireball.json
  cards/liangi/jinzhongzhao.json
  enemies/normal/wolf_demon.json
  enemies/elite/snake_demon.json
  enemies/boss/magic_robber.json
  relics/passive/lingfu.json
  relics/active/leijifu.json
  techniques/jingxinjue.json
  techniques/lieyanjue.json
  elixirs/huixuedan.json
  spirits/yutu.json
  events/liangi/intro.json
  events/liangi/qi_1.json
  realms/liangi.json
  maps/liangi_template.json
```

---

<!-- 后续章节会追加：
10. 开发阶段拆分
-->
