# 一世仙 · 美术素材清单与缺口

> 更新日期：2026-06-18
> 本文档追踪所有游戏美术素材的状态：已完成 ✅ / 需AI生成 ⏳ / 需代码整合 🔧

---

## 一、封面（Cover）

| 资产 | 状态 | 文件路径 |
|------|------|---------|
| 封面背景（仙山月夜云海） | ✅ 已生成+去背景 | `art/cover/cover_background.png` → `project/assets/art/cover/` |
| 修仙女子立绘 | ✅ 已生成+去背景 | `art/cover/cover_character.png` → `project/assets/art/cover/` |
| LOGO | ✅ 已有 | `art/cover/cover_logo.png` |
| Slogan | ✅ 已有 | `art/cover/cover_slogan.png` |
| 封面图标 | ✅ 已有 | `art/cover/cover_icon.png` |
| 封面场景整合 | ✅ 已完成 | `BootScene.tscn` 分层+动画 |
| 封面4K版本 | ⏳ 需超分放大 | `art/cover_4k/` |

---

## 二、卡牌（Cards）— 18张

### 已有数据+图片 ✅

| ID | 名称 | 状态 |
|----|------|------|
| fireball | 火球术 | ✅ 数据+图片 |
| tuci | 突刺 | ✅ 数据+图片 |
| ningshen | 凝神 | ✅ 数据+图片 |
| jinzhongzhao | 金钟罩 | ✅ 数据+图片 |
| lieyanshan | 灵焰闪 | ✅ 数据+图片 |
| hanbingci | 寒冰刺 | ✅ 数据+图片 |
| leitingzhan | 雷霆斩 | ✅ 数据+图片 |

### 已有数据，需生成图片 ⏳

| ID | 名称 | 状态 | 提示词文档 |
|----|------|------|-----------|
| shehunshu | 摄魂术 | ✅数据 / ⏳图片 | `comfyui-buttons-cards-prompts.md` 2.9 |
| xuanwudun | 玄武盾 | ✅数据 / ⏳图片 | 同上 2.10 |
| taiqinghushen | 太清护身 | ✅数据 / ⏳图片 | 同上 2.11 |
| lingqiyongdong | 灵气涌动 | ✅数据 / ⏳图片 | 同上 2.12 |
| pozhangzhou | 破障咒 | ✅数据 / ⏳图片 | 同上 2.13 |
| wuxingpo | 五行破 | ✅数据 / ⏳图片 | 同上 2.14 |
| wuxinglunzhuan | 五行轮转 | ✅数据 / ⏳图片 | 同上 2.15 |
| huishenjue | 回神诀 | ✅数据 / ⏳图片 | 同上 2.16 |
| huoxing | 火星 | ✅数据 / ⏳图片 | 同上 2.17 |

### 其他

| ID | 名称 | 状态 |
|----|------|------|
| card_back | 卡背 | ⏳ 需生成图片 |

---

## 三、敌人（Enemies）— 11个

| ID | 名称 | 数据 | 立绘PNG | 提示词 |
|----|------|------|---------|--------|
| shanlangyao | 山狼妖 | ✅ | ⏳ | `enemies-bg-relics-prompts.md` 1.1 |
| zhizhujing | 蜘蛛精 | ✅ | ⏳ | 同上 1.2 |
| shujing | 树精 | ✅ | ⏳ | 同上 1.3 |
| shixianggui | 石像鬼 | ✅ | ⏳ | 同上 1.4 |
| fengmo | 风魔 | ✅ | ⏳ | 同上 1.5 |
| shuigui | 水鬼 | ✅ | ⏳ | 同上 1.6 |
| huoya | 火鸦 | ✅ | ⏳ | 同上 1.7 |
| tufeixiushi | 土匪修士 | ✅ | ⏳ | 同上 1.8 |
| qianniansheyao | 千年蛇妖 | ✅ | ⏳ | 同上 1.9 (精英) |
| xieuxiasanxiu | 邪修散修 | ✅ | ⏳ | 同上 1.10 (精英) |
| boss_liangi | 灵气风暴 | ✅ | ⏳ | 同上 1.11 (Boss) |

**生成要求**：832x1216，纯黑背景，生成后去除背景做透明PNG精灵图

---

## 四、战斗背景（Battle Backgrounds）— 11张

| ID | 场景 | PNG | 提示词 |
|----|------|-----|--------|
| mountain_forest | 山林 | ⏳ | `enemies-bg-relics-prompts.md` 2.1 |
| cave_dark | 暗洞 | ⏳ | 同上 2.2 |
| ancient_forest | 古林 | ⏳ | 同上 2.3 |
| ruined_temple | 废寺 | ⏳ | 同上 2.4 |
| wind_peak | 风崖 | ⏳ | 同上 2.5 |
| swamp_night | 夜沼 | ⏳ | 同上 2.6 |
| volcanic_ridge | 火脊 | ⏳ | 同上 2.7 |
| snake_cave | 蛇窟 | ⏳ | 同上 2.8 |
| evil_cave | 邪洞 | ⏳ | 同上 2.9 |
| breakthrough_storm | 突破风暴 | ⏳ | 同上 2.10 |
| wild_path | 野外小径 | ⏳ | 同上 2.11 |

**生成要求**：1920x1080，纯场景无人物

---

## 五、法宝（Relics）— 3个

| ID | 名称 | 数据 | 图标PNG | 提示词 |
|----|------|------|---------|--------|
| relic_lingfu | 古老灵符 | ✅ | ⏳ | `enemies-bg-relics-prompts.md` 3.1 |
| relic_huxinyu | 护心玉 | ✅ | ⏳ | 同上 3.2 |
| relic_ciyunjian | 慈云剑坠 | ✅ | ⏳ | 同上 3.3 |

**生成要求**：512x512，暗色底+发光主体

---

## 六、其他数据框架（已有JSON，需图标）

| 类别 | 已有数据 | 需图标 |
|------|---------|--------|
| 境界 realms | 4个(练气1-4) | 无（纯数据） |
| 灵药 elixirs | 3个 | ⏳ 3个图标PNG |
| 灵宠 spirits | 2个 | ⏳ 2个图标PNG |
| 功法 techniques | 3个 | ⏳ 3个图标PNG |

---

## 七、UI素材

| 资产 | 状态 | 备注 |
|------|------|------|
| 按钮纹理(金色) | ✅ 已有 | `flux_button_gold_.png` |
| 按钮纹理(合集) | ✅ 已有 | `FLUX_buttion_all.png` |
| 战斗特效(hit/shield/dmg) | ✅ 已有 | `project/assets/art/effect/` 10张 |
| 按钮交互态(hover/pressed) | ⏳ | 可用纹理裁剪方案替代 |

---

## 八、优先级排序

### 🔴 最高优先（影响游戏可玩性）

1. **敌人立绘**（11个） — 没有立绘就无法辨认敌人
2. **战斗背景**（11张） — 没有背景战斗场景就是黑屏

### 🟡 高优先（影响视觉完整度）

3. **缺失卡牌插画**（9张） — 已有数据但游戏里会显示空卡面
4. **法宝图标**（3个） — 奖励时无法展示
5. **卡背**（1张） — 手牌堆叠时需要

### 🟢 中优先（锦上添花）

6. **灵药/灵宠/功法图标** — 事件选择时展示
7. **封面4K放大版** — Steam商店胶囊
8. **按钮交互态** — 当前用代码样式替代，暂可运行

---

## 九、ComfyUI 批量生成计划

### 第一批：敌人+背景（22张，最紧急）

用 `flux-workflow-card.json` 文生图工作流：
- 11个敌人立绘：832x1216，纯黑背景，CFG=1.0, Steps=4
- 11个战斗背景：1920x1080，无人，CFG=1.0, Steps=4

**产出路径**：
- 敌人立绘 → `project/assets/art/enemy/{id}.png`（生成后需去背景）
- 战斗背景 → `project/assets/art/bg/{id}.png`

### 第二批：卡牌插画+法宝+卡背（13张）

用 `flux-workflow-card.json`：
- 9张缺失卡牌：832x1216
- 3个法宝：512x512
- 1张卡背：832x1216

### 第三批：灵药/灵宠/功法（8张）

512x512 或 256x256 小图标。

---

*文档版本：v1.0 | 更新：2026-06-18*
