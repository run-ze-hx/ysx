extends Control
## 世界地图场景 - 黄皮纸分叉路线地图风格
## 固定路线结构：3条分支→汇合→2条分支→汇合→Boss

# -- UI引用 --
@onready var title_label: Label = $TitleLabel
@onready var info_panel: Panel = $InfoPanel
@onready var realm_info: Label = $InfoPanel/RealmInfo
@onready var backpack_btn: Button = $BackpackBtn
@onready var relic_btn: Button = $RelicBtn
@onready var lines_layer: Control = $MapArea/LinesLayer
@onready var node_container: Control = $MapArea/NodeContainer
@onready var detail_panel: Panel = $NodeDetailPanel
@onready var detail_title: Label = $NodeDetailPanel/NodeDetailTitle
@onready var detail_label: Label = $NodeDetailPanel/NodeDetailLabel
@onready var enter_btn: Button = $NodeDetailPanel/EnterBtn
@onready var backpack_panel: Panel = $BackpackPanel
@onready var backpack_title: Label = $BackpackPanel/BackpackTitle
@onready var backpack_tabs: HBoxContainer = $BackpackPanel/BackpackTabs
@onready var backpack_scroll: ScrollContainer = $BackpackPanel/BackpackScroll
@onready var backpack_list: VBoxContainer = $BackpackPanel/BackpackScroll/BackpackList
@onready var backpack_close_btn: Button = $BackpackPanel/BackpackCloseBtn
@onready var shop_panel: Panel = $ShopPanel
@onready var shop_label: Label = $ShopPanel/ShopLabel
@onready var shop_items_container: VBoxContainer = $ShopPanel/ShopItemsContainer
@onready var shop_close_btn: Button = $ShopPanel/ShopCloseBtn
@onready var relic_equip_panel: Panel = $RelicEquipPanel
@onready var relic_equip_label: Label = $RelicEquipPanel/RelicEquipLabel
@onready var relic_equip_content: VBoxContainer = $RelicEquipPanel/RelicEquipContent
@onready var relic_equip_close_btn: Button = $RelicEquipPanel/RelicEquipCloseBtn

# -- 地图数据 --
var map_nodes: Dictionary = {}  # id -> node_data
var map_connections: Array = []  # [{from, to}, ...]
var node_buttons: Dictionary = {}  # id -> Button
var selected_node_id: String = ""
var available_nodes: Array[String] = []

# -- 商店数据 --
var shop_inventory: Array = []

# -- 休息点选择面板（二选一：回血 or 升级卡牌）--
var rest_panel: Control = null

# -- 背包当前tab --
var current_tab: String = "deck"

# -- 黄皮纸配色 --
const PARCHMENT_INK := Color(0.30, 0.20, 0.10, 1)
const PARCHMENT_LINE := Color(0.45, 0.35, 0.25, 0.7)
const PARCHMENT_LINE_ACTIVE := Color(0.60, 0.45, 0.25, 0.9)
const NODE_START_COLOR := Color(0.75, 0.65, 0.50, 1)
const NODE_BATTLE_COLOR := Color(0.55, 0.40, 0.35, 1)
const NODE_ELITE_COLOR := Color(0.70, 0.35, 0.15, 1)
const NODE_BOSS_COLOR := Color(0.60, 0.20, 0.20, 1)
const NODE_EVENT_COLOR := Color(0.25, 0.55, 0.70, 1)
const NODE_REST_COLOR := Color(0.35, 0.60, 0.35, 1)
const NODE_SHOP_COLOR := Color(0.80, 0.60, 0.20, 1)
const NODE_TREASURE_COLOR := Color(0.85, 0.65, 0.90, 1)
const NODE_BLOOD_COLOR := Color(0.75, 0.20, 0.30, 1)

# -- 节点图标素材（500×500 PNG，圆形约占 90%） --
const NODE_ICON_PATHS := {
	"START": "res://assets/art/ui/map_nodes/start.png",
	"BATTLE": "res://assets/art/ui/map_nodes/battle.png",
	"ELITE": "res://assets/art/ui/map_nodes/elite.png",
	"BOSS": "res://assets/art/ui/map_nodes/boss.png",
	"EVENT": "res://assets/art/ui/map_nodes/event.png",
	"REST": "res://assets/art/ui/map_nodes/rest.png",
	"SHOP": "res://assets/art/ui/map_nodes/shop.png",
	"TREASURE": "res://assets/art/ui/map_nodes/treasure.png",
}
var node_icon_textures: Dictionary = {}  # 懒加载缓存


func _get_node_icon(type: String) -> Texture2D:
	if node_icon_textures.has(type):
		return node_icon_textures[type]
	var path: String = NODE_ICON_PATHS.get(type, "")
	if path.is_empty():
		return null
	var tex = load(path)
	if tex:
		node_icon_textures[type] = tex
	return tex

# -- 敌人池 --
const NORMAL_ENEMIES := ["shanlangyao", "zhizhujing", "shujing",
						  "shixianggui", "fengmo", "shuigui",
						  "huoya", "tufeixiushi"]
const ELITE_ENEMIES := ["qianniansheyao", "xieuxiasanxiu"]

# -- 列位置映射 (col -> x pixel in 1920 viewport) --
const COL_X = {
	0: 480, 0.5: 720, 1: 960, 1.5: 1200, 2: 1440
}

# -- 地图总层数 --
# 固定结构：
# 第1-4层：路1（左）第1-9节点, 路2（中）第1-10节点, 路3（右）第1-8节点
# 第5层：汇合点（路1第4, 路2第5, 路3第3 → 汇合）
# 第6-10层：两条分支各5节点
# 第11层：再次汇合 → Boss
var MAP_TOTAL_LAYERS: int = 11


func _ready() -> void:
	_setup_ui()
	_connect_signals()
	_init_map()
	AudioManager.play_sfx("open_map")


func _setup_ui() -> void:
	title_label.add_theme_font_size_override("font_size", 28)
	title_label.add_theme_color_override("font_color", PARCHMENT_INK)
	realm_info.add_theme_font_size_override("font_size", 14)
	realm_info.add_theme_color_override("font_color", PARCHMENT_INK)
	UITheme.style_as_primary(enter_btn)
	enter_btn.add_theme_font_size_override("font_size", 18)
	enter_btn.add_theme_color_override("font_color", Color(0.95, 0.82, 0.50, 1))
	# 背包按钮
	UITheme.style_as_secondary(backpack_btn)
	backpack_btn.add_theme_font_size_override("font_size", 18)
	backpack_btn.text = "🎒 背包"
	# 法宝按钮
	UITheme.style_as_secondary(relic_btn)
	relic_btn.add_theme_font_size_override("font_size", 18)
	relic_btn.text = "🔮 法宝"
	# 背包面板
	detail_label.add_theme_font_size_override("font_size", 15)
	detail_label.add_theme_color_override("font_color", PARCHMENT_INK)
	detail_label.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	detail_title.add_theme_font_size_override("font_size", 22)
	detail_title.add_theme_color_override("font_color", Color(1.0, 0.85, 0.45, 1))
	backpack_title.add_theme_font_size_override("font_size", 22)
	backpack_title.add_theme_color_override("font_color", REST_TEXT_GOLD)
	UITheme.style_as_small(backpack_close_btn)
	backpack_close_btn.add_theme_font_size_override("font_size", 16)
	# 商店面板
	shop_label.add_theme_font_size_override("font_size", 16)
	shop_label.add_theme_color_override("font_color", PARCHMENT_INK)
	UITheme.style_as_secondary(shop_close_btn)
	shop_close_btn.add_theme_font_size_override("font_size", 16)
	_style_parchment_panel(info_panel)
	_style_parchment_panel(detail_panel)
	_style_backpack_panel()
	_style_parchment_panel(shop_panel)
	_style_glass_panel(relic_equip_panel)
	_apply_node_detail_glass_style()
	_update_info_panel()


## 给节点详情面板应用玻璃质感（覆盖 _style_parchment_panel 的设置）
func _apply_node_detail_glass_style() -> void:
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.08, 0.05, 0.15, 0.88)
	style.border_color = Color(0.78, 0.66, 0.43, 0.95)
	style.border_width_left = 2
	style.border_width_right = 2
	style.border_width_top = 2
	style.border_width_bottom = 2
	style.set_corner_radius_all(12)
	style.content_margin_left = 8
	style.content_margin_right = 8
	style.content_margin_top = 6
	style.content_margin_bottom = 6
	# 覆盖 _style_parchment_panel 的浅色样式
	detail_panel.add_theme_stylebox_override("panel", style)
	# 详情文字颜色改为暖白（在深色玻璃上更易读）
	detail_label.add_theme_color_override("font_color", Color(0.94, 0.90, 0.80, 1))
	# "进入" 按钮改为 primary 风格，字体覆盖为地图金色（style_as_primary 会把字色重置为深色，必须在调用之后再覆盖）
	UITheme.style_as_primary(enter_btn)
	var gold_text := Color(0.95, 0.82, 0.50, 1)
	enter_btn.add_theme_color_override("font_color", gold_text)
	enter_btn.add_theme_color_override("font_hover_color", Color(1.0, 0.92, 0.62, 1))
	enter_btn.add_theme_color_override("font_pressed_color", gold_text)
	enter_btn.add_theme_color_override("font_disabled_color", Color(0.55, 0.50, 0.40, 0.6))


## 给指定面板应用半透明玻璃质感（深色基底 + 金边 + 圆角）
func _style_glass_panel(panel: Panel) -> void:
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.08, 0.05, 0.15, 0.85)
	style.border_color = Color(0.78, 0.66, 0.43, 0.9)
	style.border_width_left = 2
	style.border_width_right = 2
	style.border_width_top = 2
	style.border_width_bottom = 2
	style.set_corner_radius_all(10)
	panel.add_theme_stylebox_override("panel", style)


func _style_parchment_panel(panel: Panel) -> void:
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.78, 0.68, 0.52, 0.85)
	style.border_color = Color(0.45, 0.35, 0.25, 1)
	style.border_width_left = 2
	style.border_width_right = 2
	style.border_width_top = 2
	style.border_width_bottom = 2
	style.corner_radius_top_left = 4
	style.corner_radius_top_right = 4
	style.corner_radius_bottom_left = 4
	style.corner_radius_bottom_right = 4
	panel.add_theme_stylebox_override("panel", style)


func _connect_signals() -> void:
	enter_btn.pressed.connect(_on_enter_node)
	backpack_btn.pressed.connect(_on_backpack)
	backpack_close_btn.pressed.connect(_on_backpack_close)
	shop_close_btn.pressed.connect(_on_shop_close)
	relic_btn.pressed.connect(_on_relic_equip)
	relic_equip_close_btn.pressed.connect(_on_relic_equip_close)


## 安全地从数组中随机选取
func _safe_pick(arr: Array, fallback: String) -> String:
	var result = RNGService.pick_random(arr)
	if result == null or result is bool:
		return fallback
	return str(result)


func _init_map() -> void:
	if GameState.map_data.is_empty():
		_generate_map()
	else:
		_load_map_from_state()
	_create_node_buttons()
	_draw_map_lines()
	_update_available_nodes()
	_update_button_states()
	_update_info_panel()


## 计算Y位置（从下往上推进）
func _layer_y(layer: int) -> float:
	# 底部(起点) y=980, 顶部(boss) y=80
	var top_y: float = 80.0
	var bottom_y: float = 980.0
	var spacing: float = (bottom_y - top_y) / float(MAP_TOTAL_LAYERS)
	return bottom_y - layer * spacing


## --- 程序化地图生成（固定路线结构） ---
func _generate_map() -> void:
	var realm = ContentRegistry.get_realm(GameState.realm_id)
	var boss_id: String = "boss_liangi"
	if not realm.is_empty():
		boss_id = str(realm.get("boss", "boss_liangi"))

	map_connections.clear()
	map_nodes.clear()

	# === 阶段1：起点 ===
	map_nodes["start"] = {
		"id": "start", "layer": 0, "col": 1,
		"type": "START", "enemy_id": "",
		"label": "起点", "visited": true
	}

	# === 阶段2：三条分支路线 ===
	# 路线1（左路）9个节点：layer 1-4, 6-10 (第5层汇合)
	# 路线2（中路）10个节点：layer 1-5, 6-10 (第5层汇合前还在中路)
	# 路线3（右路）8个节点：layer 1-3, 6-10 (第4层汇合)

	# 各路线节点分布：
	# 路线1（左9节点）：l1_start→l1_1→l1_2→l1_3→merge1→b1_1→b1_2→b1_3→b1_4→merge2
	# 路线2（中10节点）：l2_start→l2_1→l2_2→l2_3→l2_4→merge1→b2_1→b2_2→b2_3→b2_4→merge2
	# 路线3（右8节点）：l3_start→l3_1→l3_2→merge1→b3_1→b3_2→b3_3→b3_4→merge2

	# 第1层：3条路线各自分叉
	var l1_ids := ["l1_1", "l1_2", "l1_3"]  # 左路前3节点
	var l2_ids := ["l2_1", "l2_2", "l2_3", "l2_4"]  # 中路前4节点
	var l3_ids := ["l3_1", "l3_2"]  # 右路前2节点

	# 分配节点类型 - 精英/商店/休息/事件
	var left_elites := ["l1_2"]  # 左路1精英
	var mid_elites := ["l2_2", "l2_4"]  # 中路2精英
	var right_elites := ["l3_1"]  # 右路1精英

	var shop_nodes := ["l2_3"]  # 商店节点
	var rest_nodes := ["l1_3"]  # 休息节点
	var event_nodes := ["l3_2"]  # 奇遇节点

	# 左路节点（col=0, layer 1-3）
	for i in range(l1_ids.size()):
		var layer: int = i + 1
		var node_type: String = "BATTLE"
		if l1_ids[i] in left_elites:
			node_type = "ELITE"
		elif l1_ids[i] in shop_nodes:
			node_type = "SHOP"
		elif l1_ids[i] in rest_nodes:
			node_type = "REST"
		elif l1_ids[i] in event_nodes:
			node_type = "EVENT"
		map_nodes[l1_ids[i]] = {
			"id": l1_ids[i], "layer": layer, "col": 0,
			"type": node_type,
			"enemy_id": _get_enemy_for_type(node_type),
			"label": _node_label(node_type, false), "visited": false
		}

	# 中路节点（col=1, layer 1-4）
	for i in range(l2_ids.size()):
		var layer: int = i + 1
		var node_type: String = "BATTLE"
		if l2_ids[i] in mid_elites:
			node_type = "ELITE"
		elif l2_ids[i] in shop_nodes:
			node_type = "SHOP"
		elif l2_ids[i] in rest_nodes:
			node_type = "REST"
		elif l2_ids[i] in event_nodes:
			node_type = "EVENT"
		map_nodes[l2_ids[i]] = {
			"id": l2_ids[i], "layer": layer, "col": 1,
			"type": node_type,
			"enemy_id": _get_enemy_for_type(node_type),
			"label": _node_label(node_type, false), "visited": false
		}

	# 右路节点（col=2, layer 1-2）
	for i in range(l3_ids.size()):
		var layer: int = i + 1
		var node_type: String = "BATTLE"
		if l3_ids[i] in right_elites:
			node_type = "ELITE"
		elif l3_ids[i] in shop_nodes:
			node_type = "SHOP"
		elif l3_ids[i] in rest_nodes:
			node_type = "REST"
		elif l3_ids[i] in event_nodes:
			node_type = "EVENT"
		map_nodes[l3_ids[i]] = {
			"id": l3_ids[i], "layer": layer, "col": 2,
			"type": node_type,
			"enemy_id": _get_enemy_for_type(node_type),
			"label": _node_label(node_type, false), "visited": false
		}

	# 连接：start → 三条路第一个节点
	map_connections.append({"from": "start", "to": "l1_1"})
	map_connections.append({"from": "start", "to": "l2_1"})
	map_connections.append({"from": "start", "to": "l3_1"})

	# 左路内部连接
	map_connections.append({"from": "l1_1", "to": "l1_2"})
	map_connections.append({"from": "l1_2", "to": "l1_3"})

	# 中路内部连接
	map_connections.append({"from": "l2_1", "to": "l2_2"})
	map_connections.append({"from": "l2_2", "to": "l2_3"})
	map_connections.append({"from": "l2_3", "to": "l2_4"})

	# 右路内部连接
	map_connections.append({"from": "l3_1", "to": "l3_2"})

	# === 阶段3：第一次汇合 ===
	# 路线1第4节点、路线2第5节点、路线3第3节点 → 汇合为1个节点
	# 即：l1_3→merge1, l2_4→merge1, l3_2→merge1
	map_nodes["merge1"] = {
		"id": "merge1", "layer": 5, "col": 1,
		"type": "TREASURE",
		"enemy_id": "",
		"label": _node_label("TREASURE", false), "visited": false
	}
	map_connections.append({"from": "l1_3", "to": "merge1"})
	map_connections.append({"from": "l2_4", "to": "merge1"})
	map_connections.append({"from": "l3_2", "to": "merge1"})

	# === 阶段4：两条分支路线各5节点 ===
	# 分支1（左5节点）：b1_1→b1_2→b1_3→b1_4→merge2
	# 分支2（右5节点）：b2_1→b2_2→b2_3→b2_4→merge2
	var b1_ids := ["b1_1", "b1_2", "b1_3", "b1_4"]
	var b2_ids := ["b2_1", "b2_2", "b2_3", "b2_4"]

	# 精英分配（每条2精英）
	var b1_elites := ["b1_2", "b1_4"]
	var b2_elites := ["b2_2", "b2_4"]

	# 商店/休息/献血
	var b_shop := ["b2_3"]  # 后半段商店（移至右路）
	var b_rest := ["b2_1"]  # 后半段休息（右路首节点）
	var b_blood := ["b1_3"]  # 后半段献血（左路）

	for i in range(b1_ids.size()):
		var layer: int = 5 + i + 1  # layer 6-9
		var node_type: String = "BATTLE"
		if b1_ids[i] in b1_elites:
			node_type = "ELITE"
		elif b1_ids[i] in b_shop:
			node_type = "SHOP"
		elif b1_ids[i] in b_rest:
			node_type = "REST"
		elif b1_ids[i] in b_blood:
			node_type = "BLOOD"
		map_nodes[b1_ids[i]] = {
			"id": b1_ids[i], "layer": layer, "col": 0.5,
			"type": node_type,
			"enemy_id": _get_enemy_for_type(node_type),
			"label": _node_label(node_type, false), "visited": false
		}

	for i in range(b2_ids.size()):
		var layer: int = 5 + i + 1  # layer 6-9
		var node_type: String = "BATTLE"
		if b2_ids[i] in b2_elites:
			node_type = "ELITE"
		elif b2_ids[i] in b_shop:
			node_type = "SHOP"
		elif b2_ids[i] in b_rest:
			node_type = "REST"
		elif b2_ids[i] in b_blood:
			node_type = "BLOOD"
		map_nodes[b2_ids[i]] = {
			"id": b2_ids[i], "layer": layer, "col": 1.5,
			"type": node_type,
			"enemy_id": _get_enemy_for_type(node_type),
			"label": _node_label(node_type, false), "visited": false
		}

	# 连接：merge1 → 两条分支
	map_connections.append({"from": "merge1", "to": "b1_1"})
	map_connections.append({"from": "merge1", "to": "b2_1"})

	# 分支1内部
	map_connections.append({"from": "b1_1", "to": "b1_2"})
	map_connections.append({"from": "b1_2", "to": "b1_3"})
	map_connections.append({"from": "b1_3", "to": "b1_4"})

	# 分支2内部
	map_connections.append({"from": "b2_1", "to": "b2_2"})
	map_connections.append({"from": "b2_2", "to": "b2_3"})
	map_connections.append({"from": "b2_3", "to": "b2_4"})

	# === 阶段5：第二次汇合 → Boss ===
	# 第10层所有路线汇合，然后Boss
	map_nodes["merge2"] = {
		"id": "merge2", "layer": 10, "col": 1,
		"type": "BATTLE",
		"enemy_id": _safe_pick(NORMAL_ENEMIES, "shanlangyao"),
		"label": _node_label("BATTLE", false), "visited": false
	}
	map_connections.append({"from": "b1_4", "to": "merge2"})
	map_connections.append({"from": "b2_4", "to": "merge2"})

	# Boss
	map_nodes["boss"] = {
		"id": "boss", "layer": MAP_TOTAL_LAYERS, "col": 1,
		"type": "BOSS", "enemy_id": boss_id,
		"label": "⚔ Boss", "visited": false
	}
	map_connections.append({"from": "merge2", "to": "boss"})

	# 保存到GameState
	GameState.map_data = {
		"nodes": map_nodes.duplicate(true),
		"connections": map_connections.duplicate(true),
		"depth": MAP_TOTAL_LAYERS,
	}
	GameState.map_position = "start"
	GameState.locked_nodes = []
	SaveService.save_game()


func _get_enemy_for_type(node_type: String) -> String:
	match node_type:
		"BATTLE": return _safe_pick(NORMAL_ENEMIES, "shanlangyao")
		"ELITE": return _safe_pick(ELITE_ENEMIES, "qianniansheyao")
		"BOSS": return "boss_liangi"
		_: return ""


func _load_map_from_state() -> void:
	map_nodes = GameState.map_data.get("nodes", {})
	map_connections = GameState.map_data.get("connections", [])
	MAP_TOTAL_LAYERS = GameState.map_data.get("depth", 11)
	_migrate_map_data()
	# 同步visited状态
	for node_id in map_nodes:
		if node_id in GameState.visited_nodes:
			map_nodes[node_id]["visited"] = true
		# 确保enemy_id是String类型
		if map_nodes[node_id].has("enemy_id"):
			var eid = map_nodes[node_id]["enemy_id"]
			if eid is bool or eid == null:
				map_nodes[node_id]["enemy_id"] = ""
			else:
				map_nodes[node_id]["enemy_id"] = str(eid)


## 修复历史存档中已知的地图结构问题。每次加载存档时跑一遍，幂等。
func _migrate_map_data() -> void:
	var changed: bool = false
	# v1 fix: merge1 曾被错误地放在 layer 4，和 l2_4 重叠在 (960, 653)，
	# 导致 disabled 的 merge1 orb（z-order 在上层）吞掉 l2_4 的点击。
	if map_nodes.has("merge1") and int(map_nodes["merge1"].get("layer", 0)) == 4:
		map_nodes["merge1"]["layer"] = 5
		changed = true
		print("[WorldMap] 存档迁移: merge1.layer 4 → 5（修复与 l2_4 重叠）")
	# v2 fix: merge1 改为 TREASURE 节点（老存档可能是 EVENT）
	if map_nodes.has("merge1") and str(map_nodes["merge1"].get("type", "")) == "EVENT":
		map_nodes["merge1"]["type"] = "TREASURE"
		map_nodes["merge1"]["label"] = _node_label("TREASURE", map_nodes["merge1"].get("visited", false))
		changed = true
		print("[WorldMap] 存档迁移: merge1.type EVENT → TREASURE（新节点系统）")
	if changed:
		GameState.map_data["nodes"] = map_nodes.duplicate(true)
		SaveService.save_game()


func _node_label(type: String, is_visited: bool) -> String:
	var mark = " ✗" if is_visited else ""
	match type:
		"START": return "起点" + mark
		"BATTLE": return "战斗" + mark
		"ELITE": return "精英" + mark
		"BOSS": return "Boss" + mark
		"EVENT": return "奇遇" + mark
		"REST": return "休息" + mark
		"SHOP": return "商人" + mark
		"TREASURE": return "宝藏" + mark
		"BLOOD": return "献血" + mark
	return "?" + mark


## 节点中央显示的图标（emoji 或单字符）
func _node_icon(type: String) -> String:
	match type:
		"START": return "✦"
		"BATTLE": return "⚔"
		"ELITE": return "☠"
		"BOSS": return "龍"
		"EVENT": return "卷"
		"REST": return "宿"
		"SHOP": return "商"
		"TREASURE": return "宝"
		"BLOOD": return "血"
	return "?"


func _node_color(type: String) -> Color:
	match type:
		"START": return NODE_START_COLOR
		"BATTLE": return NODE_BATTLE_COLOR
		"ELITE": return NODE_ELITE_COLOR
		"BOSS": return NODE_BOSS_COLOR
		"EVENT": return NODE_EVENT_COLOR
		"REST": return NODE_REST_COLOR
		"SHOP": return NODE_SHOP_COLOR
		"TREASURE": return NODE_TREASURE_COLOR
		"BLOOD": return NODE_BLOOD_COLOR
	return Color.WHITE


func _get_node_pos(node_data: Dictionary) -> Vector2:
	var col = node_data.get("col", 1)
	var layer = node_data.get("layer", 0)
	# 支持0.5和1.5的中间列
	var x: float = COL_X.get(col, 960.0) if COL_X.has(col) else 960.0
	var y: float = _layer_y(layer)
	return Vector2(x, y)


func _create_node_buttons() -> void:
	for entry in node_buttons.values():
		if entry is Dictionary and entry.has("container"):
			entry["container"].queue_free()
	node_buttons.clear()

	for node_id in map_nodes:
		var node_data = map_nodes[node_id]
		var pos = _get_node_pos(node_data)
		var node_type: String = str(node_data.get("type", "BATTLE"))
		var is_visited: bool = node_data.get("visited", false)

		# 容器：圆珠 + 下方标签，整体 100x120，居中于 pos
		var container = Control.new()
		container.custom_minimum_size = Vector2(100, 120)
		container.size = Vector2(100, 120)
		container.position = pos - Vector2(50, 60)
		container.mouse_filter = Control.MOUSE_FILTER_IGNORE

		# 玉石圆珠按钮（80x80，加载 500×500 图标自动缩放填充）
		var orb = Button.new()
		orb.custom_minimum_size = Vector2(80, 80)
		orb.size = Vector2(80, 80)
		orb.position = Vector2(10, 10)
		orb.flat = true
		orb.text = ""
		var icon_tex: Texture2D = _get_node_icon(node_type)
		if icon_tex:
			orb.icon = icon_tex
			orb.expand_icon = true
			orb.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
			orb.vertical_icon_alignment = VERTICAL_ALIGNMENT_CENTER
		else:
			orb.text = _node_icon(node_type)
			orb.add_theme_font_size_override("font_size", 30)
		_apply_orb_style(orb, node_type, is_visited)
		orb.pressed.connect(_on_node_selected.bind(node_id))
		# hover/pressed 用 modulate 模拟玻璃高光（图标自带玉珠底）
		if not is_visited:
			orb.mouse_entered.connect(func(): orb.modulate = Color(1.12, 1.08, 0.95, 1.0))
			orb.mouse_exited.connect(func(): orb.modulate = Color(1.0, 1.0, 1.0, 1.0))
		container.add_child(orb)
		# 节点类型标签
		var type_lbl = Label.new()
		type_lbl.text = _node_label(node_type, is_visited)
		type_lbl.position = Vector2(0, 82)
		type_lbl.size = Vector2(100, 22)
		type_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		type_lbl.add_theme_font_size_override("font_size", 14)
		type_lbl.add_theme_color_override("font_color", PARCHMENT_INK)
		type_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		container.add_child(type_lbl)

		node_container.add_child(container)
		node_buttons[node_id] = {"container": container, "orb": orb, "label": type_lbl}


## 节点按钮样式：图标自带玉珠质感（500×500 圆形 ~90%），按钮背景透明，状态用 modulate 区分
func _apply_orb_style(orb: Button, node_type: String, is_visited: bool) -> void:
	# 四态全部用空 StyleBox，让 icon 独占渲染
	var empty := StyleBoxEmpty.new()
	orb.add_theme_stylebox_override("normal", empty)
	orb.add_theme_stylebox_override("hover", empty)
	orb.add_theme_stylebox_override("pressed", empty)
	orb.add_theme_stylebox_override("disabled", empty)
	orb.add_theme_stylebox_override("focus", empty)
	orb.flat = true
	# 已访问节点变暗（灰纱效果）
	if is_visited:
		orb.modulate = Color(0.55, 0.50, 0.45, 0.65)
	else:
		orb.modulate = Color(1.0, 1.0, 1.0, 1.0)


func _draw_map_lines() -> void:
	var segments: Array = []
	var current_pos_id = GameState.map_position

	for conn in map_connections:
		var from_id: String = str(conn.get("from", ""))
		var to_id: String = str(conn.get("to", ""))
		if not map_nodes.has(from_id) or not map_nodes.has(to_id):
			continue
		var from_data = map_nodes[from_id]
		var to_data = map_nodes[to_id]
		var from_pos = _get_node_pos(from_data)
		var to_pos = _get_node_pos(to_data)

		var from_visited = from_data.get("visited", false) or from_id == current_pos_id
		var to_locked = to_id in GameState.locked_nodes
		var line_color = PARCHMENT_LINE
		var line_width = 2.5

		if to_locked:
			line_color = Color(0.30, 0.28, 0.25, 0.3)
			line_width = 1.5
		elif from_visited and not to_locked:
			line_color = PARCHMENT_LINE_ACTIVE
			line_width = 3.0

		segments.append({
			"from": from_pos, "to": to_pos,
			"color": line_color, "width": line_width
		})

	lines_layer.update_lines(segments)


func _update_available_nodes() -> void:
	available_nodes.clear()
	var current = GameState.map_position

	for conn in map_connections:
		if str(conn.get("from", "")) == current:
			var to_id: String = str(conn.get("to", ""))
			if map_nodes.has(to_id):
				if not map_nodes[to_id].get("visited", false) and to_id not in GameState.locked_nodes:
					if to_id not in available_nodes:
						available_nodes.append(to_id)


func _update_button_states() -> void:
	_update_available_nodes()

	for node_id in node_buttons:
		var entry = node_buttons[node_id]
		if not entry is Dictionary or not entry.has("orb"):
			continue
		var orb: Button = entry["orb"]
		var type_lbl: Label = entry["label"]
		var node_data = map_nodes[node_id]
		var node_type: String = str(node_data.get("type", "BATTLE"))
		var is_visited: bool = node_data.get("visited", false)

		type_lbl.text = _node_label(node_type, is_visited)

		if is_visited:
			orb.modulate.a = 0.40
			orb.disabled = true
		elif node_id in GameState.locked_nodes:
			orb.modulate.a = 0.28
			orb.disabled = true
		elif node_id in available_nodes:
			orb.modulate.a = 1.0
			orb.disabled = false
		else:
			orb.modulate.a = 0.55
			orb.disabled = true

	_draw_map_lines()


func _on_node_selected(node_id: String) -> void:
	selected_node_id = node_id
	detail_panel.visible = true

	var node_data = map_nodes[node_id]
	var title = ""
	var body = ""
	var node_type: String = str(node_data.get("type", ""))

	match node_type:
		"BATTLE":
			title = "⚔  普通战斗"
			body = "前方似有杀气……\n\n进入战斗后才能知道对手！"
		"ELITE":
			title = "☠  精英战斗"
			body = "⚠ 精英怪：血量×1.5，伤害×1.5\n\n胜利后可获得丰厚奖励！"
		"BOSS":
			title = "龍  瓶颈Boss"
			body = "冲击瓶颈的最终试炼！\n\n⚠ 此战不可退缩！"
		"EVENT":
			title = "卷  奇遇事件"
			body = "一段奇妙的遭遇……\n\n五五之数：\n• 50% 迎战精英\n• 50% 直接获得奖励"
		"REST":
			title = "宿  休息"
			body = "找到一处安全之地\n\n可二选一：\n• 恢复 30% 生命\n• 升级一张卡牌"
		"SHOP":
			title = "商  游方商人"
			body = "可用灵石购买法宝与功法"
		"TREASURE":
			title = "宝  先人遗宝"
			body = "古修洞府之中，法宝静待有缘人\n\n★ 必定获得一件随机法宝 ★"
		"BLOOD":
			title = "血  滴血立誓"
			body = "以血饲器，立誓斩敌\n\n-8 HP，换取本关 +20% 伤害倍率\n（到下次休息前）"
		"START":
			title = "✦  起点"
			body = "你已经在这里了"
			enter_btn.disabled = true
		_:
			title = "?"
			body = ""

	detail_title.text = title
	detail_label.text = body
	enter_btn.text = "进入此节点"
	if node_type != "START":
		enter_btn.disabled = false


func _on_enter_node() -> void:
	if selected_node_id.is_empty():
		return

	var node_data = map_nodes[selected_node_id]
	var node_type: String = str(node_data.get("type", ""))

	if node_type == "START":
		return

	# 标记为已访问
	map_nodes[selected_node_id]["visited"] = true
	GameState.visited_nodes.append(selected_node_id)
	GameState.current_node_id = selected_node_id
	GameState.map_position = selected_node_id
	EventBus.node_visited.emit(selected_node_id)

	# 路线锁定
	_lock_other_branches(selected_node_id)

	SaveService.save_game()
	detail_panel.visible = false

	match node_type:
		"BATTLE", "ELITE", "BOSS":
			var eid: String = str(node_data.get("enemy_id", ""))
			GameState.next_enemy_id = eid
			GameState.next_node_type = node_type
			# Boss战前剧情
			if node_type == "BOSS" and ContentRegistry.events.has("pre_boss"):
				var played = GameState.variables.get("played_events", [])
				if "pre_boss" not in played:
					GameState.variables["force_story_event"] = "pre_boss"
					GameState.variables["post_boss_enemy"] = eid
					get_tree().change_scene_to_file("res://scenes/StoryScene.tscn")
					return
			# 精英怪胜利后需要奖励，标记来源
			if node_type == "ELITE":
				GameState.variables["reward_source"] = "elite"
			get_tree().change_scene_to_file("res://scenes/BattleScene.tscn")
		"EVENT":
			# 50% 迎战精英（胜利后进奖励页）/ 50% 直接进奖励页选择奖励
			# 两条路最终都进入 RewardScene，复用 elite 奖励池
			GameState.variables["reward_source"] = "elite"
			if RNGService.chance(0.5):
				var eid: String = _get_enemy_for_type("ELITE")
				GameState.next_enemy_id = eid
				GameState.next_node_type = "ELITE"
				_log_event("奇遇生变，精英拦路！")
				get_tree().change_scene_to_file("res://scenes/BattleScene.tscn")
				return
			_log_event("奇遇临门，吉运天降！")
			SaveService.save_game()
			get_tree().change_scene_to_file("res://scenes/RewardScene.tscn")
		"REST":
			# 休息点：二选一（回血 or 升级卡牌）
			AudioManager.play_sfx("rest_recover")
			GameState.variables.erase("blood_oath_active")
			_open_rest_choice()
			SaveService.save_game()
		"SHOP":
			_open_shop()
		"TREASURE":
			_grant_treasure_reward()
		"BLOOD":
			_do_blood_oath()


## 宝藏节点：必定给一件随机法宝（存入owned_relics）
func _grant_treasure_reward() -> void:
	AudioManager.play_sfx("rest_recover")
	var pool: Array = []
	for relic_id in ContentRegistry.get_all_relic_ids():
		# 排除已有同名的
		var owned: Array = GameState.variables.get("owned_relics", [])
		if relic_id in owned:
			continue
		pool.append(relic_id)
	if pool.is_empty():
		# 全都有了，回退给灵石
		GameState.lingqi += 150
		_log_event("宝藏空空，只得灵石 +150")
	else:
		var picked: String = pool[randi() % pool.size()]
		var owned: Array = GameState.variables.get("owned_relics", [])
		owned.append(picked)
		GameState.variables["owned_relics"] = owned
		var relic_data = ContentRegistry.get_relic(picked)
		_log_event("获得法宝：%s" % relic_data.get("name", picked))
	SaveService.save_game()
	_refresh_map()


## 献血节点：-8 HP，换取本关 +20% 伤害倍率（下次休息前有效）
func _do_blood_oath() -> void:
	if GameState.hp <= 8:
		_log_event("气血不足，献血失败")
		_refresh_map()
		return
	AudioManager.play_sfx("hit")
	GameState.hp -= 8
	# 叠加 ×1.2 倍率
	var current_mult: float = float(GameState.variables.get("player_damage_mult", 1.0))
	GameState.variables["player_damage_mult"] = current_mult * 1.2
	GameState.variables["blood_oath_active"] = true
	_log_event("滴血立誓！HP -8，本关伤害 +20%%（→×%.2f）" % float(GameState.variables["player_damage_mult"]))
	SaveService.save_game()
	_refresh_map()


func _lock_other_branches(chosen_id: String) -> void:
	var chosen_data = map_nodes[chosen_id]
	var chosen_layer = chosen_data.get("layer", 0)

	var same_layer_ids: Array[String] = []
	for nid in map_nodes:
		if map_nodes[nid].get("layer", 0) == chosen_layer:
			same_layer_ids.append(nid)

	if same_layer_ids.size() <= 1:
		return

	# 汇合节点：有≥2条入路的节点
	var merge_nodes: Array[String] = []
	for nid in same_layer_ids:
		var incoming_count = 0
		for conn in map_connections:
			if str(conn.get("to", "")) == nid:
				incoming_count += 1
		if incoming_count >= 2:
			merge_nodes.append(nid)

	for nid in same_layer_ids:
		if nid == chosen_id:
			continue
		if nid in merge_nodes:
			continue
		if map_nodes[nid].get("visited", false):
			continue
		if nid not in GameState.locked_nodes:
			GameState.locked_nodes.append(nid)


func _apply_event_reward() -> void:
	var reward_type = RNGService.pick_random(["lingqi", "hp", "card"])
	if reward_type == null:
		reward_type = "lingqi"
	match str(reward_type):
		"lingqi":
			var amount = RNGService.randi_range(5, 15)
			GameState.lingqi += amount
			_log_event("在修炼洞府中悟道，获得 %d 灵石" % amount)
		"hp":
			var amount = RNGService.randi_range(5, 12)
			GameState.hp = min(GameState.max_hp, GameState.hp + amount)
			_log_event("找到一处灵泉，恢复 %d HP" % amount)
		"card":
			# 从当前激活卡池随机抽 1 张（剑修 demo：通用 7 张 + 剑修流派卡）
			var available_cards: Array = ContentRegistry.get_active_pool_card_ids().filter(
				func(cid): return str(cid) not in GameState.deck
			)
			if available_cards.is_empty():
				available_cards = ContentRegistry.get_active_pool_card_ids()
			var card_id = RNGService.pick_random(available_cards)
			if card_id != null:
				GameState.add_card_to_deck(str(card_id))
				_log_event("获得卡牌: %s" % ContentRegistry.get_card(str(card_id)).get("name", str(card_id)))


func _refresh_map() -> void:
	_update_button_states()
	_update_info_panel()

	var event_id = _check_story_event()
	if not event_id.is_empty():
		GameState.variables["force_story_event"] = event_id
		get_tree().change_scene_to_file("res://scenes/StoryScene.tscn")


# --- 背包面板样式（黄皮纸 + 古铜金，与休息点一致）---
func _style_backpack_panel() -> void:
	var style := StyleBoxFlat.new()
	style.bg_color = REST_PANEL_BG
	style.border_color = REST_PANEL_BORDER
	style.set_border_width_all(2)
	style.set_corner_radius_all(18)
	style.set_content_margin_all(16)
	style.shadow_color = Color(0, 0, 0, 0.55)
	style.shadow_size = 14
	style.shadow_offset = Vector2(0, 6)
	backpack_panel.add_theme_stylebox_override("panel", style)
	backpack_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED


## Tab 按钮 StyleBox（normal / hover / active 三态）
func _bp_tab_style(active: bool, hover: bool) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	if active:
		s.bg_color = Color(0.30, 0.26, 0.18, 0.95)
		s.border_color = REST_PANEL_BORDER
		s.set_border_width_all(2)
	elif hover:
		s.bg_color = Color(0.20, 0.24, 0.22, 0.85)
		s.border_color = Color(REST_PANEL_BORDER.r, REST_PANEL_BORDER.g, REST_PANEL_BORDER.b, 0.7)
		s.set_border_width_all(1)
	else:
		s.bg_color = Color(0.14, 0.18, 0.16, 0.7)
		s.border_color = Color(REST_PANEL_BORDER_INNER.r, REST_PANEL_BORDER_INNER.g, REST_PANEL_BORDER_INNER.b, 0.45)
		s.set_border_width_all(1)
	s.set_corner_radius_all(8)
	s.set_content_margin_all(8)
	s.content_margin_left = 14
	s.content_margin_right = 14
	return s


## 卡片背景 StyleBox
func _bp_make_card(bg: Color, border: Color) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = bg
	s.border_color = border
	s.set_border_width_all(1)
	s.set_corner_radius_all(6)
	s.set_content_margin_all(10)
	return s


## 新增一张卡片到 backpack_list
func _bp_add_card(border_color: Color) -> PanelContainer:
	var card := PanelContainer.new()
	card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var bg := Color(0.10, 0.13, 0.15, 0.65)
	card.add_theme_stylebox_override("panel", _bp_make_card(bg, border_color))
	backpack_list.add_child(card)
	return card


## 空状态提示
func _bp_add_empty_hint(text: String) -> void:
	var lbl := Label.new()
	lbl.text = text
	lbl.add_theme_font_size_override("font_size", 15)
	lbl.add_theme_color_override("font_color", REST_TEXT_DIM)
	lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	backpack_list.add_child(lbl)


# --- 背包（3-tab：手牌 / 法宝 / 功法）---
func _on_backpack() -> void:
	backpack_panel.visible = true
	current_tab = "deck"
	_create_backpack_tabs()
	_update_backpack_content()


func _on_backpack_close() -> void:
	backpack_panel.visible = false


func _create_backpack_tabs() -> void:
	for child in backpack_tabs.get_children():
		child.queue_free()

	var tabs := [
		{"id": "deck", "label": "📜 手牌"},
		{"id": "relics", "label": "🔮 法宝"},
		{"id": "techniques", "label": "📖 功法"},
	]

	for tab in tabs:
		var btn = Button.new()
		btn.text = tab["label"]
		btn.custom_minimum_size = Vector2(160, 46)
		btn.add_theme_font_size_override("font_size", 17)
		btn.flat = true
		btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		var is_active: bool = (str(tab["id"]) == current_tab)
		btn.add_theme_stylebox_override("normal", _bp_tab_style(is_active, false))
		btn.add_theme_stylebox_override("hover", _bp_tab_style(is_active, true))
		btn.add_theme_stylebox_override("pressed", _bp_tab_style(true, true))
		btn.add_theme_stylebox_override("focus", _bp_tab_style(is_active, false))
		if is_active:
			btn.add_theme_color_override("font_color", REST_TEXT_GOLD)
			btn.add_theme_color_override("font_hover_color", REST_TEXT_GOLD)
		else:
			btn.add_theme_color_override("font_color", REST_TEXT_MAIN)
			btn.add_theme_color_override("font_hover_color", REST_TEXT_GOLD)
		btn.pressed.connect(_on_tab_switch.bind(str(tab["id"])))
		backpack_tabs.add_child(btn)


func _on_tab_switch(tab_id: String) -> void:
	current_tab = tab_id
	_create_backpack_tabs()
	_update_backpack_content()


func _update_backpack_content() -> void:
	for child in backpack_list.get_children():
		child.queue_free()

	if current_tab == "deck":
		_build_deck_tab()
	elif current_tab == "relics":
		_build_relics_tab()
	elif current_tab == "techniques":
		_build_techniques_tab()


# --- 手牌 tab ---
func _build_deck_tab() -> void:
	var counts: Dictionary = {}
	var order: Array[String] = []
	for card_id in GameState.deck:
		var cid := str(card_id)
		if not counts.has(cid):
			counts[cid] = 0
			order.append(cid)
		counts[cid] = int(counts[cid]) + 1

	if order.is_empty():
		_bp_add_empty_hint("尚未拥有手牌")
		return

	for cid in order:
		var is_upgraded: bool = cid.ends_with("+")
		var lookup_id: String = cid.trim_suffix("+")
		var card: Dictionary = ContentRegistry.get_card(lookup_id)
		var card_name: String = str(card.get("name", lookup_id))
		var cost: int = int(card.get("cost", 0))
		var desc: String = str(card.get("description", ""))
		var count: int = int(counts[cid])

		# 升级后：描述换成升级数值
		if is_upgraded:
			desc = _upgraded_card_desc(card)

		var card_panel := _bp_add_card(Color(0.55, 0.45, 0.30, 0.6))
		# 升级卡额外加金色边
		if is_upgraded:
			var s := card_panel.get_theme_stylebox("panel")
			if s is StyleBoxFlat:
				var ss: StyleBoxFlat = (s as StyleBoxFlat).duplicate()
				ss.border_color = REST_TEXT_GOLD
				ss.set_border_width_all(2)
				card_panel.add_theme_stylebox_override("panel", ss)

		var hbox := HBoxContainer.new()
		hbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		hbox.add_theme_constant_override("separation", 12)
		card_panel.add_child(hbox)

		# 费用圆形徽章
		var cost_panel := PanelContainer.new()
		cost_panel.custom_minimum_size = Vector2(38, 38)
		var cost_bg := StyleBoxFlat.new()
		cost_bg.bg_color = Color(0.12, 0.18, 0.28, 0.85)
		cost_bg.border_color = Color(0.35, 0.70, 0.95, 0.9)
		cost_bg.set_border_width_all(2)
		cost_bg.set_corner_radius_all(18)
		cost_panel.add_theme_stylebox_override("panel", cost_bg)
		hbox.add_child(cost_panel)

		var cost_lbl := Label.new()
		cost_lbl.text = str(cost)
		cost_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		cost_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		cost_lbl.add_theme_font_size_override("font_size", 18)
		cost_lbl.add_theme_color_override("font_color", Color(0.45, 0.80, 1.0, 1))
		cost_panel.add_child(cost_lbl)

		# 名称 + 描述
		var vbox := VBoxContainer.new()
		vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		vbox.add_theme_constant_override("separation", 2)
		hbox.add_child(vbox)

		var name_row := HBoxContainer.new()
		name_row.add_theme_constant_override("separation", 8)
		vbox.add_child(name_row)

		var name_lbl := Label.new()
		name_lbl.text = card_name + ("  ×%d" % count if count > 1 else "")
		name_lbl.add_theme_font_size_override("font_size", 18)
		name_lbl.add_theme_color_override("font_color", REST_TEXT_GOLD)
		name_row.add_child(name_lbl)

		# 升级标记：金色 +
		if is_upgraded:
			var plus_lbl := Label.new()
			plus_lbl.text = "+"
			plus_lbl.add_theme_font_size_override("font_size", 22)
			plus_lbl.add_theme_color_override("font_color", REST_TEXT_GOLD)
			# 发光描边
			plus_lbl.add_theme_color_override("font_shadow_color", Color(0.85, 0.65, 0.25, 0.9))
			plus_lbl.add_theme_constant_override("shadow_offset_y", 1)
			plus_lbl.add_theme_constant_override("shadow_outline_size", 2)
			name_row.add_child(plus_lbl)

		if not desc.is_empty():
			var desc_lbl := Label.new()
			desc_lbl.text = desc
			desc_lbl.add_theme_font_size_override("font_size", 14)
			desc_lbl.add_theme_color_override("font_color", REST_TEXT_DIM if not is_upgraded else REST_TEXT_MAIN)
			desc_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			desc_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			vbox.add_child(desc_lbl)


## 计算升级后卡的描述：把 effects 数值加上升级加成，拼成新描述
func _upgraded_card_desc(card: Dictionary) -> String:
	var effects = card.get("effects", [])
	if effects.is_empty():
		# 无 effects（纯描述型卡），直接在原描述后加 ★ 标记
		return str(card.get("description", "")) + "  ★已升级"
	# 按 effects 合成简短数值串
	var parts: Array[String] = []
	for eff in effects:
		var kind: String = str(eff.get("kind", ""))
		var amount: int = int(eff.get("amount", 0))
		match kind:
			"DAMAGE": parts.append("伤害 %d" % (amount + 2))
			"BLOCK":  parts.append("格挡 %d" % (amount + 3))
			"HEAL":   parts.append("治疗 %d" % (amount + 3))
			"DRAW":   parts.append("抽牌 %d" % (amount + 1))
			_:        parts.append("%s %d" % [kind, amount])
	return "、".join(parts)


# --- 法宝 tab（底部含灵宠占位）---
func _build_relics_tab() -> void:
	var slot_info := Label.new()
	slot_info.text = "法宝槽位: %d / %d" % [GameState.relics_equipped.size(), GameState.relic_slots]
	slot_info.add_theme_font_size_override("font_size", 15)
	slot_info.add_theme_color_override("font_color", REST_TEXT_MAIN)
	backpack_list.add_child(slot_info)

	var seen: Dictionary = {}
	var relic_ids: Array = []
	for rid in GameState.relics_equipped:
		var rid_str := str(rid)
		if not seen.has(rid_str):
			seen[rid_str] = true
			relic_ids.append(rid_str)
	for rid in GameState.variables.get("owned_relics", []):
		var rid_str := str(rid)
		if not seen.has(rid_str):
			seen[rid_str] = true
			relic_ids.append(rid_str)

	if relic_ids.is_empty():
		_bp_add_empty_hint("尚未获得法宝")
	else:
		for rid in relic_ids:
			var relic: Dictionary = ContentRegistry.get_relic(str(rid))
			var r_name: String = str(relic.get("name", str(rid)))
			var r_desc: String = str(relic.get("description", ""))
			var is_equipped: bool = GameState.relics_equipped.has(str(rid))
			var border := Color(0.78, 0.66, 0.43, 0.9) if is_equipped else Color(0.42, 0.38, 0.30, 0.55)
			var card_panel := _bp_add_card(border)

			var vbox := VBoxContainer.new()
			vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			vbox.add_theme_constant_override("separation", 3)
			card_panel.add_child(vbox)

			var name_row := HBoxContainer.new()
			name_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			vbox.add_child(name_row)

			var name_lbl := Label.new()
			name_lbl.text = r_name
			name_lbl.add_theme_font_size_override("font_size", 18)
			name_lbl.add_theme_color_override("font_color", REST_TEXT_GOLD)
			name_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			name_row.add_child(name_lbl)

			if is_equipped:
				var tag := Label.new()
				tag.text = "已装备"
				tag.add_theme_font_size_override("font_size", 13)
				tag.add_theme_color_override("font_color", Color(0.55, 0.85, 0.60, 1))
				name_row.add_child(tag)

			if not r_desc.is_empty():
				var desc_lbl := Label.new()
				desc_lbl.text = r_desc
				desc_lbl.add_theme_font_size_override("font_size", 14)
				desc_lbl.add_theme_color_override("font_color", REST_TEXT_DIM)
				desc_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
				desc_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				vbox.add_child(desc_lbl)

	# 分隔线 + 灵宠
	var sep := HSeparator.new()
	sep.add_theme_constant_override("separation", 10)
	backpack_list.add_child(sep)

	var spirit_title := Label.new()
	spirit_title.text = "🐾 灵宠"
	spirit_title.add_theme_font_size_override("font_size", 16)
	spirit_title.add_theme_color_override("font_color", REST_TEXT_MAIN)
	backpack_list.add_child(spirit_title)

	var sp_lbl := Label.new()
	if GameState.spirit_id.is_empty():
		sp_lbl.text = "尚未获得灵宠（灵宠战斗功能暂未开放）"
	else:
		var spirit: Dictionary = ContentRegistry.get_spirit(GameState.spirit_id)
		sp_lbl.text = "当前灵宠: %s（灵宠战斗功能暂未开放）" % str(spirit.get("name", GameState.spirit_id))
	sp_lbl.add_theme_font_size_override("font_size", 14)
	sp_lbl.add_theme_color_override("font_color", REST_TEXT_DIM)
	sp_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	sp_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	backpack_list.add_child(sp_lbl)


# --- 功法 tab（真正的功法）---
func _build_techniques_tab() -> void:
	if GameState.techniques.is_empty():
		_bp_add_empty_hint("尚未修炼功法")
		return

	for tech_data in GameState.techniques:
		var tid := str(tech_data.get("id", ""))
		var tech: Dictionary = ContentRegistry.get_technique(tid)
		var t_name: String = str(tech.get("name", tid))
		var t_desc: String = str(tech.get("description", ""))
		var lvl: int = int(tech_data.get("level", 0))
		var battles: int = int(tech_data.get("battles_since_last_bt", 0))
		var costs: Array = tech.get("breakthrough_cost", [10, 15, 20, 25, 30])
		var levels: Array = tech.get("levels", [])
		var max_level: int = int(levels.size()) - 1
		var is_max: bool = lvl >= max_level
		var next_cost: int = int(costs[lvl]) if lvl < costs.size() else -1

		var card_panel := _bp_add_card(Color(0.55, 0.45, 0.30, 0.65))
		var vbox := VBoxContainer.new()
		vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		vbox.add_theme_constant_override("separation", 3)
		card_panel.add_child(vbox)

		var name_row := HBoxContainer.new()
		name_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		vbox.add_child(name_row)

		var icon_lbl := Label.new()
		icon_lbl.text = "📖"
		icon_lbl.add_theme_font_size_override("font_size", 18)
		name_row.add_child(icon_lbl)

		var name_lbl := Label.new()
		name_lbl.text = "%s   Lv.%d" % [t_name, lvl]
		name_lbl.add_theme_font_size_override("font_size", 18)
		name_lbl.add_theme_color_override("font_color", REST_TEXT_GOLD)
		name_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		name_row.add_child(name_lbl)

		if not t_desc.is_empty():
			var desc_lbl := Label.new()
			desc_lbl.text = t_desc
			desc_lbl.add_theme_font_size_override("font_size", 14)
			desc_lbl.add_theme_color_override("font_color", REST_TEXT_DIM)
			desc_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			desc_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			vbox.add_child(desc_lbl)

		var progress_lbl := Label.new()
		if is_max:
			progress_lbl.text = "已达最高境界"
			progress_lbl.add_theme_color_override("font_color", Color(0.55, 0.85, 0.60, 1))
		else:
			progress_lbl.text = "距下次突破: %d 战  |  突破消耗: %d 灵气" % [battles, next_cost]
			progress_lbl.add_theme_color_override("font_color", REST_TEXT_MAIN)
		progress_lbl.add_theme_font_size_override("font_size", 13)
		vbox.add_child(progress_lbl)


# --- 休息点（二选一：回血 or 升级卡牌）---

# 休息点面板主题色
const REST_PANEL_BG := Color(0.10, 0.14, 0.12, 0.97)         # 深墨青
const REST_PANEL_BG_TOP := Color(0.14, 0.20, 0.17, 0.97)     # 顶部稍亮
const REST_PANEL_BORDER := Color(0.78, 0.66, 0.43, 0.9)      # 古铜金边
const REST_PANEL_BORDER_INNER := Color(0.55, 0.45, 0.28, 0.6) # 内层细边
const REST_TEXT_GOLD := Color(0.94, 0.86, 0.65, 1)
const REST_TEXT_MAIN := Color(0.92, 0.88, 0.80, 1)
const REST_TEXT_DIM := Color(0.70, 0.66, 0.58, 0.9)
const REST_CHOICE_HEAL := Color(0.30, 0.55, 0.40, 1)         # 翠绿（炼气养神）
const REST_CHOICE_HEAL_HV := Color(0.42, 0.70, 0.52, 1)
const REST_CHOICE_UPGRADE := Color(0.62, 0.50, 0.22, 1)      # 古金（参悟精进）
const REST_CHOICE_UPGRADE_HV := Color(0.82, 0.66, 0.30, 1)


func _close_rest_panel() -> void:
	if rest_panel and is_instance_valid(rest_panel):
		rest_panel.queue_free()
	rest_panel = null


## 构造休息点弹窗背景（圆角 + 双层金边 + 阴影 + 顶部高光）
func _rest_make_panel(w: int, h: int) -> Panel:
	var inner = Panel.new()
	inner.size = Vector2(w, h)
	var style := StyleBoxFlat.new()
	style.bg_color = REST_PANEL_BG
	style.border_color = REST_PANEL_BORDER
	style.set_border_width_all(2)
	style.set_corner_radius_all(18)
	style.set_content_margin_all(16)
	style.shadow_color = Color(0, 0, 0, 0.55)
	style.shadow_size = 14
	style.shadow_offset = Vector2(0, 6)
	inner.add_theme_stylebox_override("panel", style)
	# 内层装饰细边（古铜色，偏内 6px）
	var inner_border = Panel.new()
	var inset := 6
	inner_border.position = Vector2(inset, inset)
	inner_border.size = Vector2(w - inset * 2, h - inset * 2)
	var ib_style := StyleBoxFlat.new()
	ib_style.bg_color = Color(0, 0, 0, 0)
	ib_style.border_color = REST_PANEL_BORDER_INNER
	ib_style.set_border_width_all(1)
	ib_style.set_corner_radius_all(13)
	inner_border.add_theme_stylebox_override("panel", ib_style)
	inner.add_child(inner_border)
	return inner


## 选择卡片的 StyleBox（半透明填充 + 圆角 + 可选发光）
func _rest_choice_card_style(c: Color, glow: float) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = Color(c.r, c.g, c.b, 0.22)
	s.border_color = Color(c.r, c.g, c.b, 0.85)
	s.set_border_width_all(2)
	s.set_corner_radius_all(14)
	s.set_content_margin_all(12)
	if glow > 0:
		s.shadow_color = Color(c.r, c.g, c.b, glow)
		s.shadow_size = 18
		s.shadow_offset = Vector2(0, 0)
	return s


## 牌组条目的 StyleBox（hover 状态用 accent 发光）
func _rest_deck_item_style(accent: Color, hover: bool) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = Color(0.10, 0.13, 0.15, 0.75) if not hover else Color(0.16, 0.20, 0.18, 0.9)
	s.border_color = accent if hover else Color(accent.r, accent.g, accent.b, 0.55)
	s.set_border_width_all(2 if hover else 1)
	s.set_corner_radius_all(10)
	s.set_content_margin_all(10)
	s.content_margin_left = 14
	s.content_margin_right = 14
	if hover:
		s.shadow_color = Color(accent.r, accent.g, accent.b, 0.35)
		s.shadow_size = 12
	return s


## 构造一张大选择卡片（icon + 标题 + 描述 + hover 发光）
func _rest_make_choice_card(icon: String, title: String, desc: String, base_color: Color, hover_color: Color) -> Button:
	var btn = Button.new()
	btn.custom_minimum_size = Vector2(230, 180)
	btn.size = Vector2(230, 180)
	btn.flat = true
	btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND

	btn.add_theme_stylebox_override("normal", _rest_choice_card_style(base_color, 0))
	btn.add_theme_stylebox_override("hover", _rest_choice_card_style(hover_color, 0.55))
	btn.add_theme_stylebox_override("pressed", _rest_choice_card_style(hover_color, 0.8))
	btn.add_theme_stylebox_override("focus", _rest_choice_card_style(base_color, 0))

	# 内容容器：竖排 icon / 标题 / 描述
	var vbox := VBoxContainer.new()
	vbox.set_anchors_preset(Control.PRESET_FULL_RECT)
	vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	vbox.add_theme_constant_override("separation", 6)
	btn.add_child(vbox)

	var icon_lbl := Label.new()
	icon_lbl.text = icon
	icon_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	icon_lbl.add_theme_font_size_override("font_size", 38)
	vbox.add_child(icon_lbl)

	var title_lbl := Label.new()
	title_lbl.text = title
	title_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title_lbl.add_theme_font_size_override("font_size", 19)
	title_lbl.add_theme_color_override("font_color", REST_TEXT_GOLD)
	vbox.add_child(title_lbl)

	var desc_lbl := Label.new()
	desc_lbl.text = desc
	desc_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	desc_lbl.add_theme_font_size_override("font_size", 13)
	desc_lbl.add_theme_color_override("font_color", REST_TEXT_MAIN)
	desc_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	desc_lbl.custom_minimum_size = Vector2(200, 0)
	vbox.add_child(desc_lbl)
	return btn


func _open_rest_choice() -> void:
	_close_rest_panel()
	rest_panel = Control.new()
	rest_panel.set_anchors_preset(Control.PRESET_FULL_RECT)
	rest_panel.mouse_filter = Control.MOUSE_FILTER_STOP
	rest_panel.z_index = 60

	var dim := ColorRect.new()
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	dim.color = Color(0, 0, 0, 0.65)
	dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rest_panel.add_child(dim)

	var panel_w := 580
	var panel_h := 400
	var viewport_size := get_viewport_rect().size
	var inner := _rest_make_panel(panel_w, panel_h)
	inner.position = Vector2((viewport_size.x - panel_w) * 0.5, (viewport_size.y - panel_h) * 0.5)
	rest_panel.add_child(inner)

	# 顶部装饰图标
	var emblem := Label.new()
	emblem.text = "✦"
	emblem.position = Vector2(0, 22)
	emblem.size = Vector2(panel_w, 36)
	emblem.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	emblem.add_theme_font_size_override("font_size", 28)
	emblem.add_theme_color_override("font_color", REST_TEXT_GOLD)
	inner.add_child(emblem)

	var title := Label.new()
	title.text = "宿  休息"
	title.position = Vector2(0, 62)
	title.size = Vector2(panel_w, 36)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 24)
	title.add_theme_color_override("font_color", REST_TEXT_GOLD)
	inner.add_child(title)

	var desc := Label.new()
	desc.text = "找到一处安全之地，请选择一项"
	desc.position = Vector2(0, 104)
	desc.size = Vector2(panel_w, 24)
	desc.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	desc.add_theme_font_size_override("font_size", 14)
	desc.add_theme_color_override("font_color", REST_TEXT_DIM)
	inner.add_child(desc)

	# 装饰分隔线（金色细线 + 两端菱形点缀）
	var sep := HSeparator.new()
	sep.position = Vector2(120, 138)
	sep.size = Vector2(panel_w - 240, 6)
	var sep_style := StyleBoxFlat.new()
	sep_style.bg_color = Color(0.78, 0.66, 0.43, 0.35)
	sep.add_theme_stylebox_override("separator", sep_style)
	inner.add_child(sep)

	# 两张选择卡片，居中并排
	var cards_container := HBoxContainer.new()
	cards_container.position = Vector2(40, 162)
	cards_container.size = Vector2(panel_w - 80, 190)
	cards_container.alignment = BoxContainer.ALIGNMENT_CENTER
	cards_container.add_theme_constant_override("separation", 24)
	inner.add_child(cards_container)

	var heal_amt: int = max(10, int(round(GameState.max_hp * 0.3)))
	var heal_btn := _rest_make_choice_card(
		"✿", "炼气养神", "恢复 %d HP" % heal_amt,
		REST_CHOICE_HEAL, REST_CHOICE_HEAL_HV
	)
	heal_btn.pressed.connect(_rest_choice_heal)
	cards_container.add_child(heal_btn)

	var upgrade_btn := _rest_make_choice_card(
		"✦", "参悟精进", "升级一张卡牌",
		REST_CHOICE_UPGRADE, REST_CHOICE_UPGRADE_HV
	)
	upgrade_btn.pressed.connect(_rest_choice_show_upgrade)
	cards_container.add_child(upgrade_btn)

	# 底部离开按钮
	var leave_btn := Button.new()
	leave_btn.text = "离开"
	leave_btn.position = Vector2(panel_w * 0.5 - 70, panel_h - 54)
	leave_btn.size = Vector2(140, 34)
	leave_btn.add_theme_font_size_override("font_size", 14)
	UITheme.style_as_secondary(leave_btn)
	leave_btn.pressed.connect(_close_rest_panel)
	inner.add_child(leave_btn)

	# 入场动画
	inner.modulate.a = 0.0
	inner.scale = Vector2(0.92, 0.92)
	inner.pivot_offset = Vector2(panel_w * 0.5, panel_h * 0.5)
	var tween := create_tween().set_parallel(true)
	tween.tween_property(inner, "modulate:a", 1.0, 0.18).set_ease(Tween.EASE_OUT)
	tween.tween_property(inner, "scale", Vector2(1.0, 1.0), 0.18).set_ease(Tween.EASE_OUT)

	add_child(rest_panel)


func _rest_choice_heal() -> void:
	var heal_amt: int = max(10, int(round(GameState.max_hp * 0.3)))
	GameState.hp = min(GameState.max_hp, GameState.hp + heal_amt)
	_log_event("炼气养神，恢复 %d HP" % heal_amt)
	_close_rest_panel()
	SaveService.save_game()
	_refresh_map()


func _rest_choice_show_upgrade() -> void:
	if not rest_panel or not is_instance_valid(rest_panel):
		return
	for child in rest_panel.get_children():
		child.queue_free()

	var panel_w := 720
	var panel_h := 540
	var viewport_size := get_viewport_rect().size

	var dim := ColorRect.new()
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	dim.color = Color(0, 0, 0, 0.65)
	dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rest_panel.add_child(dim)

	var inner := _rest_make_panel(panel_w, panel_h)
	inner.position = Vector2((viewport_size.x - panel_w) * 0.5, (viewport_size.y - panel_h) * 0.5)
	rest_panel.add_child(inner)

	var emblem := Label.new()
	emblem.text = "✦"
	emblem.position = Vector2(0, 20)
	emblem.size = Vector2(panel_w, 32)
	emblem.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	emblem.add_theme_font_size_override("font_size", 24)
	emblem.add_theme_color_override("font_color", REST_TEXT_GOLD)
	inner.add_child(emblem)

	var title := Label.new()
	title.text = "参悟精进"
	title.position = Vector2(0, 56)
	title.size = Vector2(panel_w, 32)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 22)
	title.add_theme_color_override("font_color", REST_TEXT_GOLD)
	inner.add_child(title)

	var subtitle := Label.new()
	subtitle.text = "选择一张卡牌进行升级"
	subtitle.position = Vector2(0, 92)
	subtitle.size = Vector2(panel_w, 22)
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	subtitle.add_theme_font_size_override("font_size", 13)
	subtitle.add_theme_color_override("font_color", REST_TEXT_DIM)
	inner.add_child(subtitle)

	# 升级规则提示（带背景的 chip）
	var hint := Panel.new()
	hint.position = Vector2(panel_w * 0.5 - 200, 120)
	hint.size = Vector2(400, 26)
	var hint_style := StyleBoxFlat.new()
	hint_style.bg_color = Color(0.18, 0.14, 0.10, 0.7)
	hint_style.border_color = Color(0.62, 0.50, 0.22, 0.7)
	hint_style.set_border_width_all(1)
	hint_style.set_corner_radius_all(13)
	hint_style.set_content_margin_all(4)
	hint.add_theme_stylebox_override("panel", hint_style)
	inner.add_child(hint)
	var hint_lbl := Label.new()
	hint_lbl.text = "★ 攻击 +2   防御 +3   治疗 +3   抽牌 +1"
	hint_lbl.set_anchors_preset(Control.PRESET_FULL_RECT)
	hint_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	hint_lbl.add_theme_font_size_override("font_size", 12)
	hint_lbl.add_theme_color_override("font_color", REST_TEXT_MAIN)
	hint.add_child(hint_lbl)

	# 卡牌列表（滚动）
	var scroll := ScrollContainer.new()
	scroll.position = Vector2(30, 162)
	scroll.size = Vector2(panel_w - 60, panel_h - 220)
	inner.add_child(scroll)

	var vbox := VBoxContainer.new()
	vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vbox.add_theme_constant_override("separation", 8)
	scroll.add_child(vbox)

	# 收集可升级的卡 id（按 cid 聚合，同名卡只显示一次）
	var upgrade_counts: Dictionary = {}  # cid -> count
	var upgrade_order: Array[String] = []
	for i in range(GameState.deck.size()):
		var cid: String = GameState.deck[i]
		if cid.ends_with("+"):
			continue
		if not upgrade_counts.has(cid):
			upgrade_counts[cid] = 0
			upgrade_order.append(cid)
		upgrade_counts[cid] = int(upgrade_counts[cid]) + 1

	if upgrade_order.is_empty():
		var empty := Label.new()
		empty.text = "（牌组中没有可升级的卡牌）"
		empty.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		empty.custom_minimum_size = Vector2(0, 80)
		empty.add_theme_font_size_override("font_size", 14)
		empty.add_theme_color_override("font_color", REST_TEXT_DIM)
		vbox.add_child(empty)
	else:
		for cid in upgrade_order:
			var card = ContentRegistry.get_card(cid)
			var count: int = int(upgrade_counts[cid])
			vbox.add_child(_rest_make_deck_card_button(cid, card, count))

	var back_btn := Button.new()
	back_btn.text = "返回"
	back_btn.position = Vector2(panel_w * 0.5 - 70, panel_h - 50)
	back_btn.size = Vector2(140, 34)
	back_btn.add_theme_font_size_override("font_size", 14)
	UITheme.style_as_secondary(back_btn)
	back_btn.pressed.connect(_open_rest_choice)
	inner.add_child(back_btn)

	# 入场动画
	inner.modulate.a = 0.0
	inner.scale = Vector2(0.95, 0.95)
	inner.pivot_offset = Vector2(panel_w * 0.5, panel_h * 0.5)
	var tween := create_tween().set_parallel(true)
	tween.tween_property(inner, "modulate:a", 1.0, 0.16).set_ease(Tween.EASE_OUT)
	tween.tween_property(inner, "scale", Vector2(1.0, 1.0), 0.16).set_ease(Tween.EASE_OUT)


## 牌组中每张卡牌的升级按钮（左侧 emoji 图标 + 中间名称/费用 + 右侧描述）
## 同名卡聚合：count > 1 时显示 ×N 徽章，升级会作用于全部同名卡
func _rest_make_deck_card_button(cid: String, card: Dictionary, count: int = 1) -> Button:
	var btn := Button.new()
	btn.custom_minimum_size = Vector2(0, 58)
	btn.flat = true
	btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND

	# 卡牌类型配色
	var type_str := str(card.get("type", "ATTACK"))
	var accent: Color = Color(0.62, 0.50, 0.22, 1)
	match type_str:
		"ATTACK": accent = Color(0.80, 0.32, 0.28, 1)
		"DEFEND":  accent = Color(0.36, 0.56, 0.82, 1)
		"SPELL":   accent = Color(0.58, 0.42, 0.78, 1)
		"ASSAULT": accent = Color(0.82, 0.56, 0.28, 1)
		_:         accent = Color(0.62, 0.50, 0.22, 1)

	btn.add_theme_stylebox_override("normal", _rest_deck_item_style(accent, false))
	btn.add_theme_stylebox_override("hover", _rest_deck_item_style(accent, true))
	btn.add_theme_stylebox_override("pressed", _rest_deck_item_style(accent, true))
	btn.add_theme_stylebox_override("focus", _rest_deck_item_style(accent, false))

	# 横向布局容器（Button 本身不会自动排版子节点）
	var hbox := HBoxContainer.new()
	hbox.set_anchors_preset(Control.PRESET_FULL_RECT)
	hbox.alignment = BoxContainer.ALIGNMENT_BEGIN
	hbox.add_theme_constant_override("separation", 12)
	btn.add_child(hbox)

	# 左侧 emoji 图标（按类型）
	var icon := Label.new()
	icon.text = { "ATTACK": "⚔", "DEFEND": "⛨", "SPELL": "✦", "ASSAULT": "☂" }.get(type_str, "❖")
	icon.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	icon.add_theme_font_size_override("font_size", 26)
	icon.add_theme_color_override("font_color", accent)
	icon.custom_minimum_size = Vector2(44, 0)
	icon.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hbox.add_child(icon)

	# 中间文本容器
	var mid := VBoxContainer.new()
	mid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	mid.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	mid.add_theme_constant_override("separation", 2)
	hbox.add_child(mid)

	var name_row := HBoxContainer.new()
	name_row.add_theme_constant_override("separation", 8)
	mid.add_child(name_row)

	var name_lbl := Label.new()
	name_lbl.text = str(card.get("name", "?"))
	name_lbl.add_theme_font_size_override("font_size", 16)
	name_lbl.add_theme_color_override("font_color", REST_TEXT_GOLD)
	name_row.add_child(name_lbl)

	# 同名卡数量徽章
	if count > 1:
		var badge := Label.new()
		badge.text = "×%d" % count
		badge.add_theme_font_size_override("font_size", 13)
		badge.add_theme_color_override("font_color", REST_TEXT_DIM)
		name_row.add_child(badge)

	var cost_lbl := Label.new()
	cost_lbl.text = "[ %d 真 ]" % int(card.get("cost", 0))
	cost_lbl.add_theme_font_size_override("font_size", 12)
	cost_lbl.add_theme_color_override("font_color", REST_TEXT_DIM)
	name_row.add_child(cost_lbl)

	var desc_lbl := Label.new()
	desc_lbl.text = str(card.get("description", ""))
	desc_lbl.add_theme_font_size_override("font_size", 12)
	desc_lbl.add_theme_color_override("font_color", REST_TEXT_MAIN)
	desc_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	desc_lbl.custom_minimum_size = Vector2(0, 18)
	mid.add_child(desc_lbl)

	# 右侧"升级"按钮文字
	var arrow := Label.new()
	arrow.text = "升级"
	arrow.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	arrow.add_theme_font_size_override("font_size", 16)
	arrow.add_theme_color_override("font_color", REST_TEXT_GOLD)
	arrow.custom_minimum_size = Vector2(56, 0)
	arrow.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hbox.add_child(arrow)

	btn.pressed.connect(_rest_upgrade_card.bind(cid))
	return btn


func _rest_upgrade_card(cid: String) -> void:
	if cid.is_empty() or cid.ends_with("+"):
		return
	var base_id := cid.trim_suffix("+")
	var card = ContentRegistry.get_card(base_id)
	var upgraded: int = 0
	for i in range(GameState.deck.size()):
		if GameState.deck[i] == cid:
			GameState.deck[i] = cid + "+"
			upgraded += 1
	if upgraded == 0:
		return
	_log_event("参悟精进：升级了 %s ×%d" % [str(card.get("name", cid)), upgraded])
	_close_rest_panel()
	_show_upgrade_toast(str(card.get("name", cid)))
	SaveService.save_game()
	_refresh_map()


## 升级成功金色飘字（屏幕中央偏上，上浮+淡出）
func _show_upgrade_toast(card_name: String) -> void:
	var toast := Label.new()
	toast.text = "升级成功"
	toast.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	toast.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	toast.add_theme_font_size_override("font_size", 34)
	toast.add_theme_color_override("font_color", REST_TEXT_GOLD)
	# 描边发光，增强金色感
	toast.add_theme_color_override("font_shadow_color", Color(0.55, 0.42, 0.18, 0.9))
	toast.add_theme_constant_override("shadow_offset_x", 0)
	toast.add_theme_constant_override("shadow_offset_y", 2)
	toast.add_theme_constant_override("shadow_outline_size", 2)

	var sub := Label.new()
	sub.text = "%s  已精进" % card_name
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sub.add_theme_font_size_override("font_size", 16)
	sub.add_theme_color_override("font_color", REST_TEXT_MAIN)

	var vbox := VBoxContainer.new()
	vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	vbox.add_theme_constant_override("separation", 6)
	vbox.set_anchors_preset(Control.PRESET_CENTER)
	vbox.position = Vector2(-160, -120)
	vbox.size = Vector2(320, 100)
	vbox.modulate.a = 0.0
	vbox.add_child(toast)
	vbox.add_child(sub)
	add_child(vbox)

	var tw := create_tween().set_parallel(true)
	tw.tween_property(vbox, "modulate:a", 1.0, 0.18).set_ease(Tween.EASE_OUT)
	tw.tween_property(vbox, "position:y", vbox.position.y - 24, 0.7).set_ease(Tween.EASE_OUT)
	# 0.7s 后开始淡出
	var tw2 := create_tween()
	tw2.tween_interval(0.75)
	tw2.tween_property(vbox, "modulate:a", 0.0, 0.4).set_ease(Tween.EASE_IN)
	tw2.tween_callback(vbox.queue_free)


# --- 商店 ---
func _open_shop() -> void:
	shop_panel.visible = true
	_generate_shop_inventory()
	_display_shop_items()


func _on_shop_close() -> void:
	shop_panel.visible = false
	_refresh_map()


func _generate_shop_inventory() -> void:
	shop_inventory.clear()

	# 随机选取2-3个法宝（不含已装备的）
	var available_relics: Array = []
	for relic_id in ContentRegistry.relics:
		if str(relic_id) not in GameState.relics_equipped:
			available_relics.append(relic_id)

	var relic_count: int = min(2, available_relics.size())
	for _i in range(relic_count):
		if available_relics.is_empty():
			break
		var idx: int = RNGService.randi_range(0, available_relics.size() - 1)
		var relic_id: String = str(available_relics[idx])
		var relic = ContentRegistry.get_relic(relic_id)
		available_relics.remove_at(idx)
		shop_inventory.append({
			"type": "relic", "id": relic_id,
			"price": int(relic.get("shop_price", 80)),
			"name": str(relic.get("name", "?")),
			"desc": str(relic.get("description", "?"))
		})

	# 随机选取3-4张功法手牌（不含已在牌组的）
	# 商店卖 ATTACK/SKILL/DEFEND/SPELL/ASSAULT（不卖 DERIVED 衍生卡）
	# 仅从当前激活卡池选取（剑修 demo：7 通用 + 剑修卡）
	var available_cards: Array = []
	for card_id in ContentRegistry.cards:
		if str(card_id) not in GameState.deck:
			if not ContentRegistry.is_card_in_active_pool(str(card_id)):
				continue
			var card = ContentRegistry.get_card(str(card_id))
			var ctype: String = card.get("type", "")
			if ctype in ["ATTACK", "SKILL", "DEFEND", "SPELL", "ASSAULT"]:
				available_cards.append(card_id)

	var card_count: int = min(3, available_cards.size())
	for _i in range(card_count):
		if available_cards.is_empty():
			break
		var idx: int = RNGService.randi_range(0, available_cards.size() - 1)
		var card_id: String = str(available_cards[idx])
		var card = ContentRegistry.get_card(card_id)
		available_cards.remove_at(idx)
		shop_inventory.append({
			"type": "card", "id": card_id,
			"price": _get_card_price(card),
			"name": str(card.get("name", "?")),
			"desc": str(card.get("description", "?"))
		})


## 卡牌定价：按费用 × 稀有度查表（与设计文档 1.3 一致）
func _get_card_price(card: Dictionary) -> int:
	var cost: int = int(card.get("cost", 1))
	var rarity: String = str(card.get("rarity", "COMMON"))
	if cost == 0:
		return 90 if rarity == "RARE" else 35
	elif cost == 1:
		if rarity == "COMMON":
			return 40
		return 55  # UNCOMMON / RARE
	elif cost == 2:
		if rarity == "RARE":
			return 95
		return 75  # COMMON / UNCOMMON
	elif cost >= 3:
		return 110
	return 80  # 兜底


func _display_shop_items() -> void:
	for child in shop_items_container.get_children():
		child.queue_free()

	shop_label.text = "🏪 商人\n灵石: %d" % GameState.lingqi

	for item in shop_inventory:
		var hbox = HBoxContainer.new()

		var info_label = Label.new()
		var type_icon: String = "📖" if item["type"] == "card" else "🔮"
		info_label.text = "%s %s (%d灵石)\n  %s" % [type_icon, item["name"], item["price"], item["desc"]]
		info_label.add_theme_font_size_override("font_size", 13)
		info_label.add_theme_color_override("font_color", PARCHMENT_INK)
		info_label.custom_minimum_size = Vector2(250, 45)
		hbox.add_child(info_label)

		var buy_btn = Button.new()
		buy_btn.text = "购买"
		buy_btn.custom_minimum_size = Vector2(70, 35)
		buy_btn.add_theme_font_size_override("font_size", 14)
		buy_btn.add_theme_color_override("font_color", PARCHMENT_INK)
		UITheme.style_as_primary(buy_btn)
		if GameState.lingqi < item["price"]:
			buy_btn.disabled = true
		buy_btn.pressed.connect(_on_buy_item.bind(item))
		hbox.add_child(buy_btn)

		shop_items_container.add_child(hbox)


func _on_buy_item(item: Dictionary) -> void:
	var price: int = item.get("price", 0)
	if GameState.lingqi < price:
		return

	GameState.lingqi -= price

	match item.get("type", ""):
		"relic":
			var relic_id: String = str(item.get("id", ""))
			# 购买后存入owned_relics，可在法宝界面装备
			var owned: Array = GameState.variables.get("owned_relics", [])
			if relic_id not in owned:
				owned.append(relic_id)
			GameState.variables["owned_relics"] = owned
			_log_event("购买法宝: %s（请在法宝界面装备）" % str(item.get("name", "")))
		"card":
			var card_id: String = str(item.get("id", ""))
			GameState.add_card_to_deck(card_id)
			_log_event("购买功法: %s（已加入手牌）" % str(item.get("name", "")))

	# 从商店列表移除已购物品
	for i in range(shop_inventory.size()):
		if shop_inventory[i].get("id", "") == item.get("id", ""):
			shop_inventory.remove_at(i)
			break

	SaveService.save_game()
	_display_shop_items()
	_update_info_panel()


func _update_info_panel() -> void:
	var realm = ContentRegistry.get_realm(GameState.realm_id)
	var realm_name: String = "练气"
	if not realm.is_empty():
		realm_name = str(realm.get("name", "练气"))

	realm_info.text = "✦ Lv.%d  (%d/%d)\n❤ %d/%d\n⚡ 元: %d/回合\n💰 灵石: %d\n🔮 法宝槽: %d/%d" % [
		GameState.player_level, GameState.player_exp, GameState.exp_to_next_level(),
		GameState.hp, GameState.max_hp,
		GameState.get_current_mana(),
		GameState.lingqi,
		GameState.relics_equipped.size(), GameState.relic_slots
	]


# --- 法宝装备/卸下 ---
func _on_relic_equip() -> void:
	relic_equip_panel.visible = true
	_refresh_relic_equip_content()


func _on_relic_equip_close() -> void:
	relic_equip_panel.visible = false


func _refresh_relic_equip_content() -> void:
	for child in relic_equip_content.get_children():
		child.queue_free()

	relic_equip_label.text = "法宝装备 (槽位: %d/%d)" % [GameState.relics_equipped.size(), GameState.relic_slots]

	# 显示已装备的法宝（可卸下）
	if not GameState.relics_equipped.is_empty():
		var equipped_label = Label.new()
		equipped_label.text = "── 已装备 ──"
		equipped_label.add_theme_font_size_override("font_size", 16)
		equipped_label.add_theme_color_override("font_color", Color(0.5, 0.35, 0.15))
		relic_equip_content.add_child(equipped_label)

		for relic_id in GameState.relics_equipped:
			var relic = ContentRegistry.get_relic(str(relic_id))
			if relic.is_empty():
				continue
			var row = HBoxContainer.new()
			row.add_theme_constant_override("separation", 10)

			# 法宝图标（圆角）
			var icon_rect = TextureRect.new()
			icon_rect.custom_minimum_size = Vector2(64, 64)
			icon_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			icon_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			var tex_path: String = relic.get("illustration", "")
			if tex_path != "":
				# 尝试jpg和png
				var tex = load(tex_path) as Texture2D
				if tex == null:
					tex = load(tex_path.replace(".png", ".jpg")) as Texture2D
				if tex:
					icon_rect.texture = tex
			# 圆角遮罩用StyleBox
			var icon_bg = Panel.new()
			icon_bg.custom_minimum_size = Vector2(68, 68)
			var icon_style = StyleBoxFlat.new()
			icon_style.bg_color = Color(0.15, 0.12, 0.2, 0.8)
			icon_style.set_corner_radius_all(10)
			icon_style.set_border_width_all(1)
			icon_style.border_color = Color(0.78, 0.66, 0.43, 0.6)
			icon_bg.add_theme_stylebox_override("panel", icon_style)
			icon_bg.add_child(icon_rect)
			icon_rect.position = Vector2(2, 2)
			icon_rect.size = Vector2(64, 64)
			icon_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
			row.add_child(icon_bg)

			# 法宝名称+描述
			var info = VBoxContainer.new()
			info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			info.add_theme_constant_override("separation", 2)
			var name_lbl = Label.new()
			name_lbl.text = relic.get("name", "?")
			name_lbl.add_theme_font_size_override("font_size", 16)
			name_lbl.add_theme_color_override("font_color", PARCHMENT_INK)
			info.add_child(name_lbl)
			var desc_lbl = Label.new()
			desc_lbl.text = relic.get("description", "")
			desc_lbl.add_theme_font_size_override("font_size", 13)
			desc_lbl.add_theme_color_override("font_color", Color(0.6, 0.5, 0.4))
			info.add_child(desc_lbl)
			row.add_child(info)

			# 卸下按钮
			var unequip_btn = Button.new()
			unequip_btn.text = "卸下"
			unequip_btn.custom_minimum_size = Vector2(80, 40)
			UITheme.style_as_small(unequip_btn)
			unequip_btn.pressed.connect(_on_relic_unequip.bind(str(relic_id)))
			row.add_child(unequip_btn)

			relic_equip_content.add_child(row)

	# 显示可装备的法宝（从背包中未装备的）
	var all_relics: Array = GameState.variables.get("owned_relics", [])
	var unequipped: Array = []
	for rid in all_relics:
		if str(rid) not in GameState.relics_equipped:
			unequipped.append(rid)

	if not unequipped.is_empty():
		var avail_label = Label.new()
		avail_label.text = "── 可装备 ──"
		avail_label.add_theme_font_size_override("font_size", 16)
		avail_label.add_theme_color_override("font_color", Color(0.5, 0.35, 0.15))
		relic_equip_content.add_child(avail_label)

		for relic_id in unequipped:
			var relic = ContentRegistry.get_relic(str(relic_id))
			if relic.is_empty():
				continue
			var row = HBoxContainer.new()
			row.add_theme_constant_override("separation", 10)

			var icon_rect = TextureRect.new()
			icon_rect.custom_minimum_size = Vector2(64, 64)
			icon_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			icon_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			var tex_path: String = relic.get("illustration", "")
			if tex_path != "":
				var tex = load(tex_path) as Texture2D
				if tex == null:
					tex = load(tex_path.replace(".png", ".jpg")) as Texture2D
				if tex:
					icon_rect.texture = tex
			var icon_bg = Panel.new()
			icon_bg.custom_minimum_size = Vector2(68, 68)
			var icon_style = StyleBoxFlat.new()
			icon_style.bg_color = Color(0.15, 0.12, 0.2, 0.8)
			icon_style.set_corner_radius_all(10)
			icon_style.set_border_width_all(1)
			icon_style.border_color = Color(0.78, 0.66, 0.43, 0.6)
			icon_bg.add_theme_stylebox_override("panel", icon_style)
			icon_bg.add_child(icon_rect)
			icon_rect.position = Vector2(2, 2)
			icon_rect.size = Vector2(64, 64)
			icon_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
			row.add_child(icon_bg)

			var info = VBoxContainer.new()
			info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			info.add_theme_constant_override("separation", 2)
			var name_lbl = Label.new()
			name_lbl.text = relic.get("name", "?")
			name_lbl.add_theme_font_size_override("font_size", 16)
			name_lbl.add_theme_color_override("font_color", PARCHMENT_INK)
			info.add_child(name_lbl)
			var desc_lbl = Label.new()
			desc_lbl.text = relic.get("description", "")
			desc_lbl.add_theme_font_size_override("font_size", 13)
			desc_lbl.add_theme_color_override("font_color", Color(0.6, 0.5, 0.4))
			info.add_child(desc_lbl)
			row.add_child(info)

			var equip_btn = Button.new()
			equip_btn.text = "装备"
			equip_btn.custom_minimum_size = Vector2(80, 40)
			UITheme.style_as_small(equip_btn)
			var can_equip: bool = GameState.relics_equipped.size() < GameState.relic_slots
			equip_btn.disabled = not can_equip
			equip_btn.pressed.connect(_on_relic_equip_one.bind(str(relic_id)))
			row.add_child(equip_btn)

			relic_equip_content.add_child(row)

	if GameState.relics_equipped.is_empty() and unequipped.is_empty():
		var empty_lbl = Label.new()
		empty_lbl.text = "暂无法宝\n\n通过战斗掉落或商店购买获取法宝"
		empty_lbl.add_theme_font_size_override("font_size", 16)
		empty_lbl.add_theme_color_override("font_color", Color(0.6, 0.5, 0.4))
		empty_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		relic_equip_content.add_child(empty_lbl)


func _on_relic_equip_one(relic_id: String) -> void:
	if GameState.relics_equipped.size() >= GameState.relic_slots:
		return
	# 移除旧法宝效果（ADD_MAX_HP类需要逆向）
	GameState.relics_equipped.append(relic_id)
	# 应用新法宝效果
	var relic = ContentRegistry.get_relic(relic_id)
	for eff in relic.get("passive_effects", []):
		if eff.get("kind") == "ADD_MAX_HP":
			GameState.max_hp += eff.get("amount", 0)
			GameState.hp += eff.get("amount", 0)
	AudioManager.play_sfx("equip")
	SaveService.save_game()
	_refresh_relic_equip_content()
	_update_info_panel()


func _on_relic_unequip(relic_id: String) -> void:
	# 移除法宝效果（ADD_MAX_HP类需要逆向）
	var relic = ContentRegistry.get_relic(relic_id)
	for eff in relic.get("passive_effects", []):
		if eff.get("kind") == "ADD_MAX_HP":
			GameState.max_hp = max(1, GameState.max_hp - eff.get("amount", 0))
			GameState.hp = min(GameState.hp, GameState.max_hp)
	GameState.relics_equipped.erase(relic_id)
	AudioManager.play_sfx("equip")
	SaveService.save_game()
	_refresh_relic_equip_content()
	_update_info_panel()


func _check_story_event() -> String:
	var battles = GameState.total_battles
	var played = GameState.variables.get("played_events", [])

	for event_id in ContentRegistry.events:
		if event_id == "intro": continue
		if event_id == "pre_breakthrough": continue
		var event = ContentRegistry.events[event_id]
		if event.get("repeatable", false) == false and event_id in played:
			continue
		var triggers = event.get("triggers", [])
		for trigger in triggers:
			match trigger.get("type", ""):
				"PROGRESS":
					if battles >= trigger.get("progress", 0):
						return event_id
	return ""


func _log_event(text: String) -> void:
	print("[WorldMap] %s" % text)
