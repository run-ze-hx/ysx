# 背包 UI 优化方案（背包/法宝/灵宠 三标签面板）

> 目标：把背包面板从「一大段纯文本 Label」重做为一个**卡片化、可滚动、分层清晰**的面板，和已有的「休息点弹窗」「商店面板」风格统一（黄皮纸 / 墨色字 / 古铜金边）。

---

## 0. 会话检查清单（新会话先做）

- [ ] 确认 Godot MCP 已连接：`claude mcp list` 应显示 `godot: ✓ Connected`
- [ ] 确认在 `dev/shop-and-content` 分支：`git branch --show-current`
- [ ] 读关键记忆（避免重踩坑）：
  - `memory/feedback_gdscript_lambda_and_props.md` — **lambda 不能用 `var_name()` 调用，要用 `.call()` 或提升到 class 级 func；`mouse_default_cursor_shape` 是属性不是方法**
  - `memory/feedback_gdscript_nested_match.md` — **match 里不要嵌 match，改用 if/elif**
  - `memory/feedback_godot_mouse_filter.md` — **全屏 Control 要设 `mouse_filter = 2 (IGNORE)`，否则吞掉兄弟按钮点击**
  - `memory/feedback_gdscript_onready_type.md` — 改 `.tscn` 节点类型必须同步改 `@onready var` 的类型注解
- [ ] 任务列表：`#26 优化背包 UI 设计` 应标记为 `in_progress`

---

## 1. 当前实现与问题

### 涉及文件
- **`project/scenes/WorldMapScene.tscn`** line 135-165：`BackpackPanel` 节点结构
- **`project/scripts/world_map.gd`**：
  - line 17-20：`@onready` 引用
  - line 942-1045：`_on_backpack` / `_create_backpack_tabs` / `_update_backpack_content` 三个函数
  - line 144：`_style_glass_panel(backpack_panel)` 套用深紫玻璃风格

### 当前节点结构（`.tscn`）
```
BackpackPanel (Panel, 360,80 → 1560,600, 即 1200×520)
├── BackpackTabs (HBoxContainer, 20,15 → 1180,55)
├── BackpackContent (Label, 20,65 → 1180,480)  ← 问题所在
└── BackpackCloseBtn (Button, 460,470 → 620,500)
```

### 核心问题
1. **内容是纯文本 Label** — 所有信息糊在一个 Label 里，没有视觉层次，卡牌/法宝看不出区别。
2. **Label 不可滚动** — 牌组 15+ 张时会被截断或挤出面板。
3. **标签名误导**：「📖 功法」tab 里显示的是「手牌库」（牌组）；真正的功法（`techniques`）没显示。
4. **关闭按钮位置尴尬** — 在面板底部正中，容易和内容挤在一起。
5. **风格不统一** — 用了 `_style_glass_panel`（深紫玻璃），而休息点和奖励场景用的是「黄皮纸 + 古铜金边」风格。
6. **tab 样式简单** — 当前 tab 只有「普通色」和「亮色」两种，没有 `hover` 状态，视觉反馈弱。

---

## 2. 目标设计

### 整体风格
和休息点（`_rest_make_panel` in world_map.gd:1071）一致：
- **背景**：`Color(0.10, 0.14, 0.12, 0.97)` 深墨青
- **外边框**：`Color(0.78, 0.66, 0.43, 0.9)` 古铜金，2px，圆角 18
- **内层细边**：`Color(0.55, 0.45, 0.28, 0.6)` 古铜偏内 6px，圆角 13
- **阴影**：`shadow_color = Color(0, 0, 0, 0.55)`, `shadow_size = 14`, `shadow_offset = Vector2(0, 6)`

### 新节点结构（建议）
```
BackpackPanel (Panel)  ← 复用 _rest_make_panel() 风格
├── BackpackTitle (Label, "百宝囊", 古铜金 22pt)
├── BackpackTabs (HBoxContainer, 3 个 tab 按钮，每个 160×46)
├── BackpackScroll (ScrollContainer, 内容区)  ← 新增，可滚动
│   └── BackpackList (VBoxContainer)  ← 新增，卡片纵向排列
└── BackpackCloseBtn (Button, 右下角)
```

> **关键改动**：删除 `BackpackContent` (Label)，新增 `BackpackScroll` (ScrollContainer) + `BackpackList` (VBoxContainer)。

### 三个 Tab 的卡片化展示

#### Tab 1: 📜 手牌（原「功法」tab，改名）
- 显示 `GameState.deck` 的所有卡牌
- 每张卡是一行 HBoxContainer：
  ```
  [费用圆形徽章] [卡名（18pt 古铜金）] [描述（14pt 浅墨）]
  ```
- 相同卡可聚合显示数量（×2、×3）

#### Tab 2: 🔮 法宝（显示所有已拥有法宝）
- 源数据：`GameState.relics_equipped` + `GameState.variables.get("owned_relics", [])`
- 每件法宝卡片：
  ```
  ┌────────────────────────────────────┐
  │ [图标] 法宝名（18pt 金色）  [已装备] │
  │ 描述（14pt 浅墨，自动换行）          │
  └────────────────────────────────────┘
  ```
- 已装备的加金边，未装备的加灰边

#### Tab 3: 📿 功法（真正的功法，新增！）
- 源数据：`GameState.techniques`（`[{id, level, battles_since_last_bt}, ...]`）
- 每本功法卡片：
  ```
  ┌────────────────────────────────────┐
  │ 📖 功法名（Lv.2）                   │
  │ 描述 / 下级突破所需战斗数            │
  └────────────────────────────────────┘
  ```

#### Tab 4: 🐾 灵宠（保留，暂未开放占位）

> 4 个 tab 可能略多，可合并为「财产」(法宝+灵宠) 和「修行」(手牌+功法) 两组。**建议保留 3 个：手牌 / 法宝 / 功法**，灵宠暂时放进法宝 tab 底部。

---

## 3. 具体改动清单

### 改动 1：`.tscn` 节点结构

**删除**（line 151-157）：
```
[node name="BackpackContent" type="Label" parent="BackpackPanel"]
...
```

**新增**（同位置）：
```
[node name="BackpackScroll" type="ScrollContainer" parent="BackpackPanel"]
layout_mode = 1
offset_left = 20.0
offset_top = 80.0
offset_right = 1180.0
offset_bottom = 470.0

[node name="BackpackList" type="VBoxContainer" parent="BackpackPanel/BackpackScroll"]
layout_mode = 2
size_flags_horizontal = 3
theme_override_constants/separation = 8
```

**移动** BackpackCloseBtn 到右下角：
```
offset_left = 1060.0  (原 460)
offset_top = 480.0    (原 470)
offset_right = 1180.0 (原 620, 宽度保持 120)
```

### 改动 2：`@onready` 引用（world_map.gd line 17-20）

替换为：
```gdscript
@onready var backpack_panel: Panel = $BackpackPanel
@onready var backpack_tabs: HBoxContainer = $BackpackPanel/BackpackTabs
@onready var backpack_scroll: ScrollContainer = $BackpackPanel/BackpackScroll
@onready var backpack_list: VBoxContainer = $BackpackPanel/BackpackScroll/BackpackList
@onready var backpack_close_btn: Button = $BackpackPanel/BackpackCloseBtn
```

### 改动 3：面板样式（world_map.gd line 144）

**改前**：
```gdscript
_style_glass_panel(backpack_panel)
```

**改后**：重写一个 `_style_backpack_panel()`，复用 `_rest_make_panel` 的双层金边 + 圆角 + 阴影风格。或者直接调 `_rest_make_panel(1200, 520)` 把它的 Panel 当背景 — 但 `_rest_make_panel` 返回新 Panel，用法不同，**建议复制其样式逻辑**：

```gdscript
func _style_backpack_panel() -> void:
    var style := StyleBoxFlat.new()
    style.bg_color = Color(0.10, 0.14, 0.12, 0.97)
    style.border_color = Color(0.78, 0.66, 0.43, 0.9)
    style.set_border_width_all(2)
    style.set_corner_radius_all(18)
    style.shadow_color = Color(0, 0, 0, 0.55)
    style.shadow_size = 14
    style.shadow_offset = Vector2(0, 6)
    backpack_panel.add_theme_stylebox_override("panel", style)
```

### 改动 4：Tab 样式增强（world_map.gd `_create_backpack_tabs`）

参考 `_rest_make_panel` 的三层按钮样式：normal / hover / active 各一套。**避免 lambda，全部用 `func _bp_tab_style(active: bool, hover: bool) -> StyleBoxFlat:`**。

### 改动 5：重写 `_update_backpack_content()`

把原来的 `text += ...` 全部改成「构造 `VBoxContainer` 的子节点」。**注意 match 里不要嵌 match**（踩过坑），改用 if/elif：

```gdscript
func _update_backpack_content() -> void:
    for child in backpack_list.get_children():
        child.queue_free()
    
    if current_tab == "deck":
        _build_deck_tab()
    elif current_tab == "relics":
        _build_relics_tab()
    elif current_tab == "techniques":
        _build_techniques_tab()
    elif current_tab == "pets":
        _build_pets_tab()
```

每个 `_build_xxx_tab()` 是独立 func，负责往 `backpack_list` 里加卡片。

### 改动 6：卡片样式 helper

```gdscript
func _bp_make_card(bg: Color, border: Color) -> StyleBoxFlat:
    var s := StyleBoxFlat.new()
    s.bg_color = bg
    s.border_color = border
    s.set_border_width_all(1)
    s.set_corner_radius_all(6)
    s.set_content_margin_all(10)
    return s
```

---

## 4. 执行步骤

1. 备份当前 `world_map.gd` 和 `WorldMapScene.tscn`（git diff 检查）
2. 改 `.tscn`：删 Label、加 ScrollContainer + VBoxContainer、移关闭按钮
3. 改 `@onready` 引用
4. 加 `_style_backpack_panel()` helper
5. 加 `_bp_tab_style()` 和 `_bp_make_card()` helpers
6. 重写 `_create_backpack_tabs()`（用新样式）
7. 重写 `_update_backpack_content()` 为 if/elif 分发 + 4 个 `_build_xxx_tab()` 函数
8. 实现 `_build_deck_tab()`、`_build_relics_tab()`、`_build_techniques_tab()`、`_build_pets_tab()`
9. 在 Godot 编辑器里打开 `WorldMapScene.tscn`，点 ▶ 运行到世界地图，点 🎒 背包按钮，依次切 4 个 tab 检查：
   - 卡片是否正确显示
   - ScrollContainer 是否可滚动（牌组多张时）
   - 关闭按钮是否可点（不被卡片挡）
   - hover 高亮是否生效
10. 检查无报错后标记 task #26 completed

---

## 5. 验收标准

- [ ] 4 个 tab 都能正常切换，点击有视觉反馈
- [ ] 卡片有明显的视觉层次（标题/描述分开，颜色不同）
- [ ] 内容多时可滚动，不溢出面板
- [ ] 关闭按钮位置合理，不被卡片遮挡
- [ ] 整体风格（黄皮纸 + 古铜金边 + 圆角 + 阴影）和休息点面板一致
- [ ] **全文扫描** `:= func` 和 `mouse_default_cursor_shape(` 两个坑（memory 里强调过）
- [ ] **全文扫描** `match` 里嵌套 `match`（改用 if/elif）

---

## 6. 风险与注意事项

| 风险 | 缓解 |
|------|------|
| `BackpackContent` 节点被删，但代码里还有引用 | 用 Grep 全局搜 `backpack_content`，确保所有引用都改掉 |
| ScrollContainer 的 VBoxContainer 自动大小 | `size_flags_horizontal = 3` (EXPAND_FILL) + ScrollContainer 自动处理 |
| 卡片过多影响性能 | 每张卡都是简单 Panel + Label，单场景 20-30 张无压力 |
| 内容自动换行 | Label 需设 `autowrap_mode = AUTOWRAP_WORD_SMART` 且 `size_flags_horizontal = 3` |
| 字体码点 | 确保使用 `UITheme` 提供的 `res://assets/fonts/main-font.ttf`（已在 autoload 应到 root） |

---

## 7. 相关引用速查

- **休息点面板样式参考**：`world_map.gd` `_rest_make_panel` (line 1071-1096)
- **按钮 hover 样式参考**：`world_map.gd` `_rest_deck_item_style` (line 1115 附近)
- **奖励场景按钮样式参考**：`reward_scene.gd` line 84-121（完整的 normal/hover/pressed 三套 StyleBoxFlat）
- **GameState 字段**：
  - `deck: Array[String]` — 牌组卡 id 列表
  - `relics_equipped: Array[String]` — 已装备法宝 id
  - `variables["owned_relics"]` — 所有拥有的法宝（含未装备）
  - `techniques: Array[Dictionary]` — `[{id, level, battles_since_last_bt}, ...]`
  - `spirit_id: String` — 灵宠 id
  - `relic_slots: int` — 法宝槽位数
- **ContentRegistry**：
  - `get_card(id)` → `{name, cost, description, ...}`
  - `get_relic(id)` → `{name, description, passive_effects, ...}`
  - `get_technique(id)` → `{name, description, realm_speed_modifier, ...}`

---

## 8. 完成后

- [ ] 把 task #26 标记为 `completed`
- [ ] 接着做 #23（战斗场景 UI）和 #24（法宝装备面板 UI）
- [ ] 新会话完成时，把这次对话要点追加到 `chat.md`（仅用户消息，不记 Claude 回复，按 `memory/feedback_chat_log.md` 规则）
