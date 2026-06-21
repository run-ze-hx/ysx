# 商店修复 + 卡牌内容扩充 设计文档

**日期：** 2026-06-21
**分支：** `dev/shop-and-content`

## 目标

1. 修复商店节点现存问题（图片路径 bug + 定价随机不合理）
2. 给 12 张无图卡牌补充 AI 绘图提示词
3. 新增 6 张覆盖 4 个主题的卡牌（JSON + AI 提示词）

---

## 阶段 1：商店修复 + 定价

### 1.1 代码修复

**Bug：法宝图标显示不出来**
- `project/data/relics/relic_ciyunjian.json`、`relic_huxinyu.json`、`relic_lingfu.json` 里 `illustration` 写的是 `.png`，但磁盘上实际是 `.jpg`。
- `world_map.gd:1136-1141` 已经有 fallback（png 失败再试 jpg），但同理 `relic_lingfu` 和 `relic_ciyunjian` 也会先失败一次。直接把 JSON 里的 `.png` 改成 `.jpg` 即可。

**改进：固定定价替换随机**
- `world_map.gd:992`：`relic.get("shop_price", RNGService.randi_range(60, 150))` — 改为所有法宝 JSON 都显式写 `shop_price`，兜底用 80。
- `world_map.gd:1015`：卡牌价格 `RNGService.randi_range(30, 80)` — 改为按稀有度+费用查表（见表格）。

### 1.2 法宝定价表

基于效果强度 + 玩家收入曲线（开局 200 灵石，事件 5-15/次，精英战 100+）：

| 法宝 id | 名称 | 效果 | 稀有度 | shop_price |
|---|---|---|---|---|
| relic_lingfu | 古老灵符 | 战斗开始+3护盾 | common | 50 |
| yupei | 玉佩 | 每回合+1抽 | common | 80 |
| lingfu | 灵符 | 每回合+1真元 | common | 80 |
| ningshenzhu | 凝神珠 | 每回合+1灵气 | uncommon | 100 |
| yutanpei | 玉兔佩 | 每回合+2护盾 | uncommon | 110 |
| xuantiejian | 玄铁剑 | 攻击+2 | uncommon | 120 |
| relic_ciyunjian | 慈云剑坠 | 攻击+2 | uncommon | 120 |
| leijifu | 雷击符 | 主动8雷伤/3回合 | uncommon | 140 |
| relic_huxinyu | 护心玉 | 复活回10HP | uncommon | 180 |
| wuxingqi | 五行旗 | 首伤减半 | rare | 200 |

### 1.3 卡牌定价表

按费用 × 稀有度：

| 费用 \ 稀有度 | COMMON | UNCOMMON | RARE |
|---|---|---|---|
| 0 费 | 35 | — | 90（如灵气涌动） |
| 1 费 | 40 | 55 | — |
| 2 费 | — | 75 | 95 |
| 3 费 | — | — | 110 |

具体到每张卡：
- 0费 C：`huoxing`（衍生）→ 35
- 0费 R：`lingqiyongdong` → 90
- 1费 C：`spirit_strike` → 40
- 1费 U：`huishenjue`、`taiqinghushen` → 55
- 1费 U 毒：`jiuyoudu` → 55
- 2费 U：`hanbingci`、`shehunshu`、`xuanwudun` → 75
- 2费 R：`wuxinglunzhuan`、`break_formation`、`pozhangzhou` → 95
- 3费 R：`wuxingpo` → 110

---

## 阶段 2：12 张无图卡牌的 AI 提示词

### 2.1 统一风格参考

基于现有 `fireball.png` / `jinzhongzhao.png` 的风格分析：
- **数字 CG 插画**，扁平化写实（非传统国画）
- **纯黑背景**（约 70% 负空间），主体绝对居中
- **高对比度光影**，光从上方打来
- **金色书法字**（"劫""雷""破"等）环绕主体作为装饰
- **无传统边框**，竖版 3:2 构图
- 暖色调（火/毒/破障）或冷色调（冰/护身/玄武）
- 主体周围有能量光晕 + 散落粒子

### 2.2 通用提示词模板

```
A Chinese xianxia card illustration, [SUBJECT] centered on pure black background,
[COLOR PALETTE] palette with [ENERGY TYPE] energy halo, golden calligraphic
Chinese characters ("[CHAR1]", "[CHAR2]") scattered around the subject as
decoration, 3:2 vertical aspect ratio, high contrast lighting, digital CG style,
flat yet realistic texture, symmetrical composition, no border, floating
particles, dramatic lighting from above, clean bold lines, fantasy card game art.
```

### 2.3 每张卡的具体提示词

| 卡牌 | 主体 | 配色 | 书法字 | 完整提示词要点 |
|---|---|---|---|---|
| `huoxing`（火星） | 小型火星/火苗 | 橙红+黄 | "火" | single small ember spark with soft glow, minimalist |
| `huishenjue`（回神诀） | 翠绿灵气环绕的人形剪影 | 翡翠绿 | "愈""灵" | translucent emerald healing aura, silhouette meditating |
| `lingqiyongdong`（灵气涌动） | 金色气流漩涡 | 金黄+白 | "气""聚" | swirling golden qi vortex, radiant energy convergence |
| `shehunshu`（摄魂术） | 紫色幽光中的鬼面符文 | 深紫+银 | "魂""摄" | eerie purple soul-binding sigil, ghostly face emerging |
| `pozhangzhou`（破障咒） | 红光炸裂屏障 | 赤红+黑 | "破""灭" | shattering crimson barrier, explosive fracture |
| `jiuyoudu`（九幽毒） | 绿色毒雾+骷髅 | 暗绿+紫 | "毒""幽" | necrotic green poison cloud, skull motif, nine hells theme |
| `spirit_strike`（灵力冲击） | 白色冲击波 | 银白+蓝 | "破""力" | silver spirit shockwave, dispelling energy |
| `break_formation`（破阵突袭） | 金光斩击战阵 | 金+红 | "破""阵" | golden slash breaking through formation lines |
| `taiqinghushen`（太清护身） | 青色太极护罩 | 青蓝+白 | "护""清" | cyan taiji protective barrier, daoist sigil |
| `xuanwudun`（玄武盾） | 龟蛇玄武虚影 | 墨绿+黑 | "玄""武" | dark coiled turtle-snake (xuanwu), ancient stone shield |
| `wuxinglunzhuan`（五行轮转） | 五色旋转圆环（金木水火土） | 五彩 | "五""行" | five-element rotating ring (gold/wood/water/fire/earth) |
| `wuxingpo`（五行破） | 五色能量剑 | 五彩 | "破""灭" | five-colored energy sword piercing through, elemental fusion |

### 2.4 负面提示词（所有卡共用）

```
lowres, bad anatomy, text overlay, border, frame, watermark, signature,
multiple subjects, cluttered background, blurry, deformed, ugly,
realistic photo, 3d render, cartoon style, anime eyes
```

---

## 阶段 3：6 张新卡牌

### 3.1 卡牌设计

#### 风水元素

**1. 风刃术 (fengren)**
- 主题：风水
- 费用：1，稀有度：COMMON，元素：wind
- 效果：造成 5 点风伤。若敌人有任意状态，额外造成 3 点伤害。
- JSON effects：`[{"kind": "DAMAGE", "amount": 5, "target": "ENEMY", "damage_type": "wind"}, {"kind": "CONDITIONAL_DAMAGE", "amount": 3, "target": "ENEMY", "condition": "ENEMY_HAS_STATUS"}]`

**2. 寒霜阵 (hanshuangzhen)**
- 主题：风水
- 费用：2，稀有度：UNCOMMON，元素：water
- 效果：造成 3 点水伤，施加冰冻 1 回合。
- JSON effects：`[{"kind": "DAMAGE", "amount": 3, "target": "ENEMY", "damage_type": "water"}, {"kind": "APPLY_DEBUFF", "amount": 1, "target": "ENEMY", "debuff_id": "bingdong"}]`

#### 状态流派

**3. 蚀骨蛊 (shigugu)**
- 主题：状态
- 费用：1，稀有度：UNCOMMON，元素：poison
- 效果：施加 2 层中毒。若敌人已有中毒，额外施加 2 层。
- JSON effects：`[{"kind": "APPLY_STATUS", "amount": 2, "target": "ENEMY", "status_id": "poison"}, {"kind": "CONDITIONAL_STATUS", "amount": 2, "target": "ENEMY", "status_id": "poison", "condition": "STATUS_POISON_EXISTS"}]`

#### 辅助过牌

**4. 元气流转 (yuanqiiliuzhuan)**
- 主题：过牌
- 费用：1，稀有度：UNCOMMON，元素：none
- 效果：抽 2 张牌，弃 1 张牌。
- JSON effects：`[{"kind": "DRAW", "amount": 2}, {"kind": "DISCARD", "amount": 1, "target": "SELF"}]`

#### 高费大招

**5. 天雷劫 (tianleijie)**
- 主题：大招
- 费用：3，稀有度：RARE，元素：lightning
- 效果：造成 15 点雷伤，消耗（exhaust）。
- JSON effects：`[{"kind": "DAMAGE", "amount": 15, "target": "ENEMY", "damage_type": "lightning"}]`，`"exhaust": true`

**6. 万剑归宗 (wanjianganguizong)**
- 主题：大招
- 费用：3，稀有度：RARE，元素：none
- 效果：造成敌人每层状态 × 2 点伤害（最大 12）。
- JSON effects：`[{"kind": "DAMAGE_PER_STATUS_STACK", "amount": 2, "max": 12, "target": "ENEMY"}]`

> ⚠️ 需要在 `battle_scene.gd` 实现新的 effect kind：`CONDITIONAL_DAMAGE`、`CONDITIONAL_STATUS`、`DISCARD`、`DAMAGE_PER_STATUS_STACK`。这些是新机制，不在阶段 1 代码修复范围内。

### 3.2 新卡的 AI 提示词

| 卡牌 | 主体 | 配色 | 书法字 |
|---|---|---|---|
| 风刃术 | 锐利青白风刃 | 青白+银 | "风""刃" |
| 寒霜阵 | 冰蓝法阵 | 冰蓝+白 | "霜""寒" |
| 蚀骨蛊 | 紫绿蛊虫虚影 | 暗绿+紫 | "蛊""毒" |
| 元气流转 | 金色气流循环 | 金黄+白 | "气""转" |
| 天雷劫 | 巨大黑色雷云劈下紫雷 | 紫+黑 | "劫""雷" |
| 万剑归宗 | 成百金色飞剑汇聚 | 金+白 | "剑""宗" |

---

## 不在本设计范围内

- 丹药（elixir）进商店
- 功法（technique）进商店
- 灵宠系统实装
- 给 7 张无图法宝 JSON 补 illustration 路径
- 给 8 种丹药画插图
- 新卡牌机制（`CONDITIONAL_DAMAGE` 等）的实际代码实现 — 这部分留给下一轮做计划

---

## 验收标准

- [ ] 3 个法宝 JSON 的 illustration 改成 `.jpg`
- [ ] 10 个法宝 JSON 都有 `shop_price` 字段，值与表格一致
- [ ] `world_map.gd` 的 `_generate_shop_inventory` 读取 `shop_price`，卡牌按表查价
- [ ] 12 张已有卡牌的 AI 提示词输出在一个 markdown 文件
- [ ] 6 张新卡 JSON 已写入 `project/data/cards/`
- [ ] 6 张新卡的 AI 提示词在同一份 markdown 里

---

## 后续步骤

设计通过后，进入 writing-plans 出实现计划，包括：
1. 代码修复改动清单
2. JSON 字段更新清单
3. AI 提示词输出文件位置
4. 新卡 JSON + 提示词整合
