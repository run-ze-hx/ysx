extends Control
## 战斗场景核心控制器 - 横向对决风格
## 主角左+敌人右同一水平线，HP条动态定位在角色中心正上方，状态图标栏

# -- UI引用（场景中静态节点） --
@onready var turn_label: Label = $TurnLabel
@onready var player_sprite: AnimatedSprite2D = $BattleArea/PlayerSection/PlayerSprite
@onready var player_mana_label: Label = $CardArea/PlayerInfoPanel/PlayerManaLabel
@onready var player_block_label: Label = $CardArea/PlayerInfoPanel/PlayerBlockLabel
@onready var draw_pile_label: Label = $CardArea/DrawPileLabel
@onready var discard_pile_label: Label = $CardArea/DiscardPileLabel
@onready var background_rect: TextureRect = $Background
@onready var enemy_sprite: AnimatedSprite2D = $BattleArea/EnemySection/EnemySprite
@onready var hand_container: Control = $CardArea/HandContainer
@onready var end_turn_btn: Button = $CardArea/EndTurnButton
@onready var battle_log: RichTextLabel = $CardArea/BattleLog
@onready var result_panel: Panel = $ResultPanel
@onready var result_title: Label = $ResultPanel/ResultTitle
@onready var result_details: RichTextLabel = $ResultPanel/ResultDetails
@onready var continue_btn: Button = $ResultPanel/ContinueBtn
@onready var elixir_btn: Button = $CardArea/ElixirButton
@onready var battle_area: Control = $BattleArea
@onready var player_section: Control = $BattleArea/PlayerSection
@onready var enemy_section: Control = $BattleArea/EnemySection

# -- 动态创建的UI节点 --
var player_hp_bar: ProgressBar
var player_hp_text: Label
var player_status_icons: HBoxContainer
var enemy_hp_bar: ProgressBar
var enemy_hp_text: Label
var enemy_name_label: Label
var enemy_status_icons: HBoxContainer
# 敌人意图指示器（精灵头顶悬浮）：图标 + 数值 + 附带状态
var enemy_intent_panel: Panel
var enemy_intent_icon: TextureRect
var enemy_intent_amount: Label
var enemy_intent_effects: HBoxContainer

# -- 特效层 --
var fx_layer: Control = null

# 特效纹理缓存
var _hit_textures: Dictionary = {}
# 精灵图帧数配置
var _hit_frames_config: Dictionary = {}
# 伤害数字纹理缓存
var _damage_number_textures: Dictionary = {}
# 剑气贴图（按 damage_type 索引：normal/fire/ice/lightning）
var _slash_textures: Dictionary = {}

# -- 战斗状态 --
var battle_turn: int = 0
var is_player_turn: bool = false
var current_mana: int = 3
var max_mana: int = 3

# 牌堆
var draw_pile: Array[String] = []
var hand: Array[String] = []
var discard_pile: Array[String] = []
var exhaust_pile: Array[String] = []

# 玩家战斗属性
var player_block: int = 0
var player_hp_battle: int = 30
var player_max_hp_battle: int = 30
var player_statuses: Dictionary = {}
# 仙剑层数（剑修·万剑归宗核心机制）— 存储在 player_statuses["xianjian"]
const XIANJIAN_STATUS_KEY := "xianjian"
# BLOCK 成长：每打出一张防御卡 +1（封顶 +3），让防御流派也能滚雪球
var block_growth_stacks: int = 0
const BLOCK_GROWTH_CAP: int = 3

# 敌人状态
var enemy_id: String = ""
var enemy_hp: int = 0
var enemy_max_hp: int = 0
var enemy_block: int = 0
var enemy_statuses: Dictionary = {}
var current_intent: Dictionary = {}
var intent_index: int = 0

# 敌人破绽（Stagger）系统：每次命中+1，满了进入破绽状态（受到2倍伤害1次）
var enemy_stagger: int = 0
var enemy_stagger_max: int = 5
var enemy_is_staggered: bool = false

# 主角精灵"原位"（攻击 lunge / 受击击退都用这个做基准，避免位置累积漂移）
var _player_home_pos: Vector2 = Vector2.ZERO
# 敌人精灵"原位"（受击击退基准，按破绽档位拉远）
var _enemy_home_pos: Vector2 = Vector2.ZERO

# 敌人数据
var enemy_data: Dictionary = {}
var enemy_intents: Array = []
var enemy_ai_type: String = ""

# 当前战斗类型
var current_battle_node_type: String = ""

# -- 卡牌UI节点缓存 --
var card_ui_nodes: Array[Control] = []

# -- 卡牌悬停：固定常量，避免反复累积升高bug --
const CARD_HOVER_UP_PX: float = 48.0   # 悬停时上浮48px（杀戮尖塔感）
const CARD_HAND_OVERLAP: float = 0.62  # 卡牌间间距占卡宽的比例（<1 表示重叠）

# -- 卡牌拖拽出牌（杀戮尖塔风格） --
const CARD_DRAG_THRESHOLD: float = 14.0  # 鼠标移动超过该距离才进入拖拽态
const CARD_ARC_MAX_ROT: float = 10.0      # 手牌弧形旋转最大角度（度）
const CARD_ARC_MAX_DROP: float = 26.0     # 边缘卡牌下沉像素（弧形深度）
const CARD_PLAY_ANIM_TIME: float = 0.22   # 出牌飞行动画时长（秒）
var _dragging_card: Control = null        # 正在拖拽的卡牌根节点
var _dragging_card_id: String = ""        # 拖拽卡牌的ID
var _drag_mouse_offset: Vector2 = Vector2.ZERO  # 拖拽起始时鼠标→卡牌的偏移
var _drag_started: bool = false           # 已进入真正的拖拽态（跨过阈值）
var _drag_start_global: Vector2 = Vector2.ZERO  # 拖拽起始鼠标全局坐标
var _drag_home_pos: Vector2 = Vector2.ZERO  # 卡牌拖拽前的手牌位置（用于回弹）
var _drag_home_rot: float = 0.0            # 卡牌拖拽前的旋转
var _targeting_line: Control = null        # 瞄准线节点
var _hovered_card: Control = null          # 当前悬停的卡牌（避免弧形动画与悬停动画打架）

# -- 凝神：下回合额外真元+额外抽牌（临时存储，回合开始时发放） --
var pending_next_turn_mana: int = 0
var pending_next_turn_draw: int = 0

# -- 突击打断标记 --
var _assault_interrupted: bool = false

# -- 招架(Parry)：玩家在敌人攻击回合使用"见切"后置真 --
var player_parry_active: bool = false
var player_parry_damage: int = 0

# -- 蓄势(Stance)：记录上一次打出的攻击元素，连续同元素第3张+50%伤害 --
var stance_last_element: String = ""
var stance_consecutive: int = 0

# -- 卡牌尺寸（234x324，与f016e58一致） --
const CARD_W: float = 160.0
const CARD_H: float = 220.0

# -- 角色立绘最大高度（不超过屏幕1/3） --
const MAX_SPRITE_H_RATIO: float = 0.28

# -- 卡牌类型颜色 --
const TYPE_COLORS: Dictionary = {
	"ATTACK":  Color(1.0, 0.55, 0.4),
	"DEFEND":  Color(0.4, 0.7, 1.0),
	"SPELL":   Color(0.6, 0.85, 0.95),
	"ASSAULT": Color(1.0, 0.4, 0.15),
	"DERIVED": Color(1.0, 0.8, 0.4),
}

# -- 状态图标配置 --
const STATUS_ICON_SIZE: float = 32.0
const STATUS_ICON_CONFIG: Dictionary = {
	"strength":      {"color": Color(1.0, 0.85, 0.3),  "text": "力", "path": "res://assets/art/ui/status/status_strength.png"},
	"burn":          {"color": Color(1.0, 0.5, 0.1),   "text": "燃", "path": "res://assets/art/ui/status/status_burn.png"},
	"zhuoshao":      {"color": Color(1.0, 0.4, 0.05),  "text": "灼", "path": "res://assets/art/ui/status/status_zhuoshao.png"},
	"poison":        {"color": Color(0.6, 0.2, 0.8),   "text": "毒", "path": "res://assets/art/ui/status/status_poison.png"},
	"neishang":      {"color": Color(0.7, 0.3, 0.5),   "text": "伤", "path": "res://assets/art/ui/status/status_neishang.png"},
	"bingdong":      {"color": Color(0.3, 0.7, 1.0),   "text": "冰", "path": "res://assets/art/ui/status/status_bingdong.png"},
	"chudian":       {"color": Color(0.9, 0.9, 0.3),   "text": "电", "path": "res://assets/art/ui/status/status_chudian.png"},
	"thorns":        {"color": Color(0.8, 0.3, 0.5),   "text": "刺", "path": "res://assets/art/ui/status/status_thorns.png"},
	"vulnerable":    {"color": Color(1.0, 0.45, 0.3),  "text": "破", "path": "res://assets/art/ui/status/status_vulnerable.png"},
	"weak":          {"color": Color(0.55, 0.55, 0.55),"text": "弱", "path": "res://assets/art/ui/status/status_weak.png"},
}

# -- 敌人意图图标配置（kind → 字符+颜色+中文标签+纹理路径）--
const INTENT_ICON_CONFIG: Dictionary = {
	"ATTACK":  {"char": "攻", "color": Color(1.0, 0.38, 0.32), "label": "攻击", "path": "res://assets/art/ui/intent/intent_attack.png"},
	"DEFEND":  {"char": "防", "color": Color(0.42, 0.75, 1.0), "label": "防御", "path": "res://assets/art/ui/intent/intent_defend.png"},
	"BUFF":    {"char": "强", "color": Color(1.0, 0.85, 0.32), "label": "强化", "path": "res://assets/art/ui/intent/intent_buff.png"},
	"CAST":    {"char": "法", "color": Color(0.85, 0.55, 1.0), "label": "施法", "path": "res://assets/art/ui/intent/intent_cast.png"},
	"UNKNOWN": {"char": "?", "color": Color(0.78, 0.78, 0.78), "label": "诡变", "path": "res://assets/art/ui/intent/intent_unknown.png"},
}


## 动态创建HP条+状态图标栏（挂到BattleArea下，不依赖锚点）
func _create_dynamic_ui() -> void:
	# === 主角 HP条 ===
	player_hp_bar = ProgressBar.new()
	player_hp_bar.name = "PlayerHPBar"
	player_hp_bar.max_value = 30
	player_hp_bar.value = 30
	player_hp_bar.custom_minimum_size = Vector2(140, 16)
	var pb_style = StyleBoxFlat.new()
	pb_style.bg_color = Color(0.15, 0.15, 0.15, 0.8)
	pb_style.set_corner_radius_all(4)
	pb_style.set_border_width_all(1)
	pb_style.border_color = Color(0.5, 0.5, 0.5, 0.5)
	player_hp_bar.add_theme_stylebox_override("background", pb_style)
	var pb_fill = StyleBoxFlat.new()
	pb_fill.bg_color = Color(0.2, 0.7, 0.3)
	pb_fill.set_corner_radius_all(4)
	player_hp_bar.add_theme_stylebox_override("fill", pb_fill)
	battle_area.add_child(player_hp_bar)

	# 主角 HP文字
	player_hp_text = Label.new()
	player_hp_text.name = "PlayerHPText"
	player_hp_text.add_theme_font_size_override("font_size", 14)
	player_hp_text.add_theme_color_override("font_color", Color(1, 1, 1, 0.9))
	player_hp_text.add_theme_color_override("font_outline_color", Color.BLACK)
	player_hp_text.add_theme_constant_override("outline_size", 2)
	battle_area.add_child(player_hp_text)

	# 主角 状态图标栏
	player_status_icons = HBoxContainer.new()
	player_status_icons.name = "PlayerStatusIcons"
	player_status_icons.add_theme_constant_override("separation", 3)
	battle_area.add_child(player_status_icons)

	# === 敌人 HP条 ===
	enemy_hp_bar = ProgressBar.new()
	enemy_hp_bar.name = "EnemyHPBar"
	enemy_hp_bar.max_value = 100
	enemy_hp_bar.value = 100
	enemy_hp_bar.custom_minimum_size = Vector2(140, 16)
	var eb_style = StyleBoxFlat.new()
	eb_style.bg_color = Color(0.15, 0.15, 0.15, 0.8)
	eb_style.set_corner_radius_all(4)
	eb_style.set_border_width_all(1)
	eb_style.border_color = Color(0.5, 0.5, 0.5, 0.5)
	enemy_hp_bar.add_theme_stylebox_override("background", eb_style)
	var eb_fill = StyleBoxFlat.new()
	eb_fill.bg_color = Color(0.8, 0.2, 0.2)
	eb_fill.set_corner_radius_all(4)
	enemy_hp_bar.add_theme_stylebox_override("fill", eb_fill)
	battle_area.add_child(enemy_hp_bar)

	# 敌人 HP文字
	enemy_hp_text = Label.new()
	enemy_hp_text.name = "EnemyHPText"
	enemy_hp_text.add_theme_font_size_override("font_size", 14)
	enemy_hp_text.add_theme_color_override("font_color", Color(1, 1, 1, 0.9))
	enemy_hp_text.add_theme_color_override("font_outline_color", Color.BLACK)
	enemy_hp_text.add_theme_constant_override("outline_size", 2)
	battle_area.add_child(enemy_hp_text)

	# 敌人 名称
	enemy_name_label = Label.new()
	enemy_name_label.name = "EnemyNameLabel"
	enemy_name_label.add_theme_font_size_override("font_size", 16)
	enemy_name_label.add_theme_color_override("font_color", Color(1, 0.85, 0.3))
	enemy_name_label.add_theme_color_override("font_outline_color", Color.BLACK)
	enemy_name_label.add_theme_constant_override("outline_size", 2)
	battle_area.add_child(enemy_name_label)

	# 敌人 状态图标栏
	enemy_status_icons = HBoxContainer.new()
	enemy_status_icons.name = "EnemyStatusIcons"
	enemy_status_icons.add_theme_constant_override("separation", 3)
	battle_area.add_child(enemy_status_icons)

	# === 敌人破绽(Stagger)条（加大，半透明深底，金边）===
	var stagger_bar := ProgressBar.new()
	stagger_bar.name = "EnemyStaggerBar"
	stagger_bar.max_value = 5
	stagger_bar.value = 0
	# 关键：禁用 ProgressBar 自带的百分比文字（"X%"），否则会与下面的自定义 Label 居中重叠
	stagger_bar.show_percentage = false
	stagger_bar.custom_minimum_size = Vector2(220, 22)
	var sb_style = StyleBoxFlat.new()
	sb_style.bg_color = Color(0.10, 0.08, 0.06, 0.9)
	sb_style.set_corner_radius_all(5)
	sb_style.set_border_width_all(2)
	sb_style.border_color = Color(0.78, 0.66, 0.43, 0.9)
	sb_style.set_content_margin_all(2)
	stagger_bar.add_theme_stylebox_override("background", sb_style)
	var sb_fill = StyleBoxFlat.new()
	sb_fill.bg_color = Color(1.0, 0.78, 0.28)
	sb_fill.set_corner_radius_all(4)
	sb_fill.set_content_margin_all(2)
	sb_fill.shadow_color = Color(1.0, 0.65, 0.2, 0.6)
	sb_fill.shadow_size = 8
	stagger_bar.add_theme_stylebox_override("fill", sb_fill)
	battle_area.add_child(stagger_bar)
	# 破绽条上叠一个Label用于显示文字
	var stagger_label := Label.new()
	stagger_label.name = "StaggerLabel"
	stagger_label.add_theme_font_size_override("font_size", 14)
	stagger_label.add_theme_color_override("font_color", Color(1, 0.95, 0.7))
	stagger_label.add_theme_color_override("font_outline_color", Color.BLACK)
	stagger_label.add_theme_constant_override("outline_size", 3)
	stagger_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	stagger_label.set_anchors_preset(Control.PRESET_FULL_RECT)
	stagger_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	stagger_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stagger_bar.add_child(stagger_label)

	# === 敌人意图指示器（精灵头顶悬浮）===
	enemy_intent_panel = Panel.new()
	enemy_intent_panel.name = "EnemyIntentPanel"
	enemy_intent_panel.custom_minimum_size = Vector2(170, 46)
	var intent_style := StyleBoxFlat.new()
	intent_style.bg_color = Color(0.10, 0.07, 0.16, 0.94)
	intent_style.set_corner_radius_all(10)
	intent_style.set_border_width_all(2)
	intent_style.border_color = Color(0.78, 0.66, 0.43, 0.95)
	intent_style.set_content_margin_all(5)
	intent_style.shadow_color = Color(0, 0, 0, 0.6)
	intent_style.shadow_size = 6
	enemy_intent_panel.add_theme_stylebox_override("panel", intent_style)
	enemy_intent_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var intent_hbox := HBoxContainer.new()
	intent_hbox.set_anchors_preset(Control.PRESET_FULL_RECT)
	intent_hbox.add_theme_constant_override("separation", 6)
	intent_hbox.alignment = BoxContainer.ALIGNMENT_CENTER
	intent_hbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
	enemy_intent_icon = TextureRect.new()
	enemy_intent_icon.name = "IntentIcon"
	enemy_intent_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	enemy_intent_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	enemy_intent_icon.custom_minimum_size = Vector2(34, 34)
	enemy_intent_icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	enemy_intent_amount = Label.new()
	enemy_intent_amount.name = "IntentAmount"
	enemy_intent_amount.add_theme_font_size_override("font_size", 22)
	enemy_intent_amount.add_theme_color_override("font_color", Color.WHITE)
	enemy_intent_amount.add_theme_color_override("font_outline_color", Color.BLACK)
	enemy_intent_amount.add_theme_constant_override("outline_size", 3)
	enemy_intent_amount.mouse_filter = Control.MOUSE_FILTER_IGNORE
	enemy_intent_effects = HBoxContainer.new()
	enemy_intent_effects.name = "IntentEffects"
	enemy_intent_effects.add_theme_constant_override("separation", 3)
	enemy_intent_effects.mouse_filter = Control.MOUSE_FILTER_IGNORE
	intent_hbox.add_child(enemy_intent_icon)
	intent_hbox.add_child(enemy_intent_amount)
	intent_hbox.add_child(enemy_intent_effects)
	enemy_intent_panel.add_child(intent_hbox)
	enemy_intent_panel.visible = false
	battle_area.add_child(enemy_intent_panel)

	# 初始定位（延迟一帧等布局稳定）
	call_deferred("_position_dynamic_ui")


## 计算角色精灵实际可见高度（含 scale）
func _get_sprite_visible_height(sprite: AnimatedSprite2D) -> float:
	var default_h: float = 256.0
	if not is_instance_valid(sprite) or sprite.sprite_frames == null:
		return default_h
	var anim_name: String = sprite.animation
	if not sprite.sprite_frames.has_animation(anim_name):
		anim_name = "idle"
	if not sprite.sprite_frames.has_animation(anim_name):
		return default_h
	if sprite.sprite_frames.get_frame_count(anim_name) <= 0:
		return default_h
	var tex: Texture2D = sprite.sprite_frames.get_frame_texture(anim_name, 0)
	if tex == null:
		return default_h
	return float(tex.get_height()) * sprite.scale.y


## 根据角色精灵实际尺寸动态定位：意图/状态在精灵顶部上方，名字/HP/破绽在精灵底部下方
func _position_dynamic_ui() -> void:
	if not player_hp_bar or not enemy_hp_bar:
		return

	# === 精灵定位：放在屏幕高度的2/3处再往上80px ===
	var screen_h: float = get_viewport_rect().size.y
	var target_sprite_y: float = screen_h * 2.0 / 3.0 - 80.0
	var ba_global_y: float = battle_area.get_global_rect().position.y
	player_sprite.position.y = target_sprite_y - ba_global_y
	enemy_sprite.position.y = target_sprite_y - ba_global_y
	# 记录主角 X 基准（攻击 lunge 用，避免累积偏移）
	_player_home_pos = player_sprite.position
	_enemy_home_pos = enemy_sprite.position

	var p_center: Vector2 = player_sprite.global_position
	var e_center: Vector2 = enemy_sprite.global_position

	# 用精灵实际可见高度推算 top / bottom（精灵 position 即纹理中心）
	var p_sprite_h: float = _get_sprite_visible_height(player_sprite)
	var e_sprite_h: float = _get_sprite_visible_height(enemy_sprite)
	var p_top: float = p_center.y - p_sprite_h * 0.5
	var p_bottom: float = p_center.y + p_sprite_h * 0.5
	var e_top: float = e_center.y - e_sprite_h * 0.5
	var e_bottom: float = e_center.y + e_sprite_h * 0.5

	var hp_bar_h: float = 16.0
	var p_bar_w: float = 140.0

	# ===== 主角（无意图）：状态 → HP → 文字（自下而上堆叠在精灵底部下方）=====
	# 主角状态图标栏：精灵底部下方 4px
	player_status_icons.global_position = Vector2(
		p_center.x - 70,
		p_bottom + 4
	)
	# 主角HP条：状态图标栏下方
	player_hp_bar.global_position = Vector2(
		p_center.x - p_bar_w * 0.5,
		p_bottom + 4 + STATUS_ICON_SIZE + 4
	)
	player_hp_bar.size = Vector2(p_bar_w, hp_bar_h)
	# 主角HP文字
	player_hp_text.global_position = Vector2(
		player_hp_bar.global_position.x + p_bar_w + 4,
		player_hp_bar.global_position.y - 1
	)
	player_hp_text.size = Vector2(60, hp_bar_h + 4)

	# ===== 敌人：意图（顶部上方）→ 状态（意图下方）→ 精灵 → 名字 → HP → 破绽 =====
	# 敌人意图面板：精灵顶部上方 14px
	if enemy_intent_panel:
		var panel_w: float = enemy_intent_panel.size.x if enemy_intent_panel.size.x > 0 else 170.0
		var panel_h: float = enemy_intent_panel.size.y if enemy_intent_panel.size.y > 0 else 46.0
		enemy_intent_panel.global_position = Vector2(
			e_center.x - panel_w * 0.5,
			e_top - panel_h - 14
		)

	# 敌人状态图标栏：意图面板下方 6px（精灵顶部上方一点）
	if enemy_intent_panel:
		enemy_status_icons.global_position = Vector2(
			e_center.x - 70,
			enemy_intent_panel.global_position.y + enemy_intent_panel.size.y + 6
		)
	else:
		enemy_status_icons.global_position = Vector2(
			e_center.x - 70,
			e_top - STATUS_ICON_SIZE - 8
		)

	# 敌人名称：精灵底部下方 4px
	enemy_name_label.global_position = Vector2(
		e_center.x - 60,
		e_bottom + 4
	)
	enemy_name_label.size = Vector2(120, 18)

	# 敌人HP条：名称下方
	enemy_hp_bar.global_position = Vector2(
		e_center.x - p_bar_w * 0.5,
		e_bottom + 24
	)
	enemy_hp_bar.size = Vector2(p_bar_w, hp_bar_h)

	# 敌人HP文字
	enemy_hp_text.global_position = Vector2(
		enemy_hp_bar.global_position.x + p_bar_w + 4,
		enemy_hp_bar.global_position.y - 1
	)
	enemy_hp_text.size = Vector2(60, hp_bar_h + 4)

	# 敌人破绽条：HP 条下方 6px
	var stagger_bar := battle_area.get_node_or_null("EnemyStaggerBar")
	if stagger_bar != null:
		stagger_bar.global_position = Vector2(
			enemy_hp_bar.global_position.x,
			enemy_hp_bar.global_position.y + hp_bar_h + 6
		)
		stagger_bar.size = Vector2(p_bar_w, 22)

	# 卡牌基准由弧形排列动态计算（每张牌都有自己的rest_pos/rest_rot meta）


func _ready() -> void:
	_connect_signals()
	result_panel.visible = false

	# 动态创建HP条+状态图标栏（在BattleArea层，不跟随角色锚点）
	_create_dynamic_ui()

	# 动态UI创建完成后才能设置字体大小（player_hp_text等在_create_dynamic_ui中创建）
	_setup_font_sizes()

	# 停止封面氛围钟声，切换到战斗恐怖氛围BGM
	AudioManager.stop_ambient_bell()
	AudioManager.play_bgm("battle")

	# 初始化特效层
	_setup_fx_layer()

	# 加载主角立绘占位（暂用封面角色图，后续替换为专门的主角立绘）
	_load_player_sprite()

	# 从全局状态获取敌人ID和节点类型并启动战斗
	if GameState.next_enemy_id != "":
		current_battle_node_type = GameState.next_node_type
		start_battle(GameState.next_enemy_id)
		GameState.next_enemy_id = ""
		GameState.next_node_type = ""


func _setup_font_sizes() -> void:
	turn_label.add_theme_font_size_override("font_size", 20)
	player_hp_text.add_theme_font_size_override("font_size", 16)
	enemy_name_label.add_theme_font_size_override("font_size", 20)
	enemy_hp_text.add_theme_font_size_override("font_size", 16)
	UITheme.style_as_large(end_turn_btn)
	end_turn_btn.add_theme_font_size_override("font_size", 22)
	# 结束回合文字采用金色（与修炼场景"使用灵药"主按钮的金色一致）
	var gold := Color(0.91, 0.84, 0.64, 1)
	end_turn_btn.add_theme_color_override("font_color", gold)
	end_turn_btn.add_theme_color_override("font_hover_color", Color(1.0, 0.92, 0.72, 1))
	end_turn_btn.add_theme_color_override("font_pressed_color", gold)
	end_turn_btn.add_theme_color_override("font_disabled_color", Color(0.55, 0.50, 0.40, 0.6))
	UITheme.style_as_small(elixir_btn)
	elixir_btn.add_theme_font_size_override("font_size", 18)
	UITheme.style_as_primary(continue_btn)
	var continue_gold := Color(0.91, 0.84, 0.64, 1)
	continue_btn.add_theme_color_override("font_color", continue_gold)
	continue_btn.add_theme_color_override("font_hover_color", Color(1.0, 0.92, 0.72, 1))
	continue_btn.add_theme_color_override("font_pressed_color", continue_gold)
	continue_btn.add_theme_color_override("font_disabled_color", Color(0.55, 0.50, 0.40, 0.6))
	result_title.add_theme_font_size_override("font_size", 36)
	result_details.add_theme_font_size_override("font_size", 22)
	# 战斗结算弹窗：深色底+金边+大圆角，胜利/失败共用
	var result_style := StyleBoxFlat.new()
	result_style.bg_color = Color(0.08, 0.05, 0.15, 0.95)
	result_style.border_color = Color(0.78, 0.66, 0.43, 0.95)
	result_style.set_border_width_all(3)
	result_style.set_corner_radius_all(24)
	result_style.content_margin_left = 12
	result_style.content_margin_right = 12
	result_style.content_margin_top = 10
	result_style.content_margin_bottom = 10
	result_panel.add_theme_stylebox_override("panel", result_style)


## 加载主角精灵图（1536×1536精灵图，idle/attack两状态）
## 精灵图布局：4列×4行，每帧384×384
## idle: row 2-3（8帧），attack: row 0-1（8帧）
func _load_player_sprite() -> void:
	# 优先使用编辑器中配置的 SpriteFrames
	if player_sprite.sprite_frames != null and player_sprite.sprite_frames.has_animation("idle"):
		player_sprite.play("idle")
		player_sprite.flip_h = true
		return
	
	# 尝试加载1536×1536精灵图（新版）
	var idle_sheet_path: String = "res://assets/art/player/主角常态精灵图_1536.png"
	var attack_sheet_path: String = "res://assets/art/player/主角攻击精灵图_1536.png"
	var idle_tex: Texture2D = load(idle_sheet_path) as Texture2D
	var attack_tex: Texture2D = load(attack_sheet_path) as Texture2D
	
	if idle_tex and attack_tex:
		# 1536×1536精灵图，4列×4行，每帧384×384
		var frame_w: int = 384
		var frame_h: int = 384
		var cols: int = 4
		
		var sf: SpriteFrames = SpriteFrames.new()
		# idle动画：row 2-3（8帧）
		sf.add_animation("idle")
		for row in range(2, 4):
			for col in range(cols):
				var at: AtlasTexture = AtlasTexture.new()
				at.atlas = idle_tex
				at.region = Rect2(col * frame_w, row * frame_h, frame_w, frame_h)
				sf.add_frame("idle", at)
		sf.set_animation_speed("idle", 5.0)
		
		# attack动画：row 0-1（8帧）
		sf.add_animation("attack")
		for row in range(0, 2):
			for col in range(cols):
				var at: AtlasTexture = AtlasTexture.new()
				at.atlas = attack_tex
				at.region = Rect2(col * frame_w, row * frame_h, frame_w, frame_h)
				sf.add_frame("attack", at)
		sf.set_animation_speed("attack", 5.0)
		
		player_sprite.sprite_frames = sf
		player_sprite.play("idle")
		player_sprite.flip_h = true
	elif idle_tex:
		# 只有idle精灵图
		var frame_w: int = 384
		var frame_h: int = 384
		var cols: int = 4
		var sf: SpriteFrames = SpriteFrames.new()
		sf.add_animation("idle")
		for row in range(2, 4):
			for col in range(cols):
				var at: AtlasTexture = AtlasTexture.new()
				at.atlas = idle_tex
				at.region = Rect2(col * frame_w, row * frame_h, frame_w, frame_h)
				sf.add_frame("idle", at)
		sf.set_animation_speed("idle", 5.0)
		player_sprite.sprite_frames = sf
		player_sprite.play("idle")
		player_sprite.flip_h = true
	else:
		# 回退：尝试旧版精灵图
		var old_idle: String = "res://assets/art/player/主角常态精灵图-removebg-preview.png"
		var old_attack: String = "res://assets/art/player/主角攻击精灵图-removebg-preview.png"
		var old_idle_tex: Texture2D = load(old_idle) as Texture2D
		var old_attack_tex: Texture2D = load(old_attack) as Texture2D
		if old_idle_tex and old_attack_tex:
			var sf: SpriteFrames = SpriteFrames.new()
			# 旧版：2列×2行布局
			var old_cols: int = 2
			var old_rows: int = 2
			# 用AtlasTexture拆帧（估算旧版帧尺寸）
			var old_w: int = int(old_idle_tex.get_width())
			var old_h: int = int(old_idle_tex.get_height())
			var old_fw: int = old_w / old_cols
			var old_fh: int = old_h / old_rows
			sf.add_animation("idle")
			for r in range(old_rows):
				for c in range(old_cols):
					var at: AtlasTexture = AtlasTexture.new()
					at.atlas = old_idle_tex
					at.region = Rect2(c * old_fw, r * old_fh, old_fw, old_fh)
					sf.add_frame("idle", at)
			sf.set_animation_speed("idle", 5.0)
			sf.add_animation("attack")
			for r in range(old_rows):
				for c in range(old_cols):
					var at: AtlasTexture = AtlasTexture.new()
					at.atlas = old_attack_tex
					at.region = Rect2(c * old_fw, r * old_fh, old_fw, old_fh)
					sf.add_frame("attack", at)
			sf.set_animation_speed("attack", 5.0)
			player_sprite.sprite_frames = sf
			player_sprite.play("idle")
			player_sprite.flip_h = true
		else:
			# 全部加载失败：文字占位
			var placeholder_label = Label.new()
			placeholder_label.text = "主角"
			placeholder_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			placeholder_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
			placeholder_label.add_theme_font_size_override("font_size", 28)
			placeholder_label.add_theme_color_override("font_color", Color(0.6, 0.8, 1.0))
			placeholder_label.set_anchors_preset(Control.PRESET_FULL_RECT)
			placeholder_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
			player_section.add_child(placeholder_label)
	# 重新定位HP条和状态栏
	_position_dynamic_ui()


## 切换主角动画状态（idle/attack/defend），短暂显示后回到idle
## 动态调整scale使不同动画帧的视觉高度一致（idle帧306px，attack帧166px）
func _set_player_anim(anim_name: String, duration: float = 0.6) -> void:
	if player_sprite.sprite_frames == null:
		return
	if not player_sprite.sprite_frames.has_animation(anim_name):
		anim_name = "idle"
	player_sprite.play(anim_name)
	player_sprite.flip_h = true

	# 动态调整scale：idle帧306高,attack帧166高,保持视觉高度一致
	if anim_name == "attack":
		# attack帧166高 → 需放大到与idle(306*0.8=244.8)相同视觉高度
		# scale = 244.8 / 166 ≈ 1.476
		player_sprite.scale = Vector2(1.476, 1.476)
	elif anim_name == "defend":
		# defend帧：假设与idle同高306px，使用idle的scale
		player_sprite.scale = Vector2(0.8, 0.8)
	else:
		player_sprite.scale = Vector2(0.8, 0.8)

	# 非idle动画短暂播放后回到idle（同时还原scale）
	if anim_name != "idle" and duration > 0:
		var tween = create_tween()
		tween.tween_interval(duration)
		tween.tween_callback(func():
			player_sprite.play("idle")
			player_sprite.scale = Vector2(0.8, 0.8)
		)


## 初始化特效层
func _setup_fx_layer() -> void:
	fx_layer = Control.new()
	fx_layer.name = "FxLayer"
	fx_layer.set_anchors_preset(Control.PRESET_FULL_RECT)
	fx_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(fx_layer)
	fx_layer.z_index = 100

	var textures: Dictionary = {
		"fire": "res://assets/art/effect/hit_fire.png",
		"ice": "res://assets/art/effect/hit_ice.png",
		"lightning": "res://assets/art/effect/hit_lightning.png",
		"normal": "res://assets/art/effect/hit_normal.png",
		"shield": "res://assets/art/effect/shield_gain.png",
		"flash": "res://assets/art/effect/damage_flash.png",
		"sprite_fire": "res://assets/art/effect/sprite_fire.png",
		"sprite_ice": "res://assets/art/effect/sprite_ice.png",
		"sprite_lightning": "res://assets/art/effect/sprite_lightning.png",
	}
	_hit_frames_config = {
		"fire":      {"hframes": 4, "vframes": 4, "total": 16, "frame_w": 256, "frame_h": 192},
		"ice":       {"hframes": 4, "vframes": 4, "total": 16, "frame_w": 256, "frame_h": 192},
		"lightning": {"hframes": 4, "vframes": 4, "total": 16, "frame_w": 256, "frame_h": 192},
		"normal":    {"hframes": 4, "vframes": 2, "total": 8,  "frame_w": 256, "frame_h": 256},
		"sprite_fire":      {"hframes": 4, "vframes": 5, "total": 20, "frame_w": 256, "frame_h": 192},
		"sprite_ice":       {"hframes": 4, "vframes": 4, "total": 16, "frame_w": 256, "frame_h": 192},
		"sprite_lightning": {"hframes": 4, "vframes": 3, "total": 12, "frame_w": 256, "frame_h": 192},
	}
	for key: String in textures:
		var tex: Texture2D = load(textures[key])
		if tex:
			_hit_textures[key] = tex
		else:
			push_warning("[BattleScene] 无法加载特效纹理: %s" % textures[key])

	# 剑气贴图（4 种元素，1024x1024，运动方向右上→左下，代码用 flip_h 翻成左→右）
	var slash_paths: Dictionary = {
		"normal":    "res://assets/art/effect/slash/slash_normal.png",
		"fire":      "res://assets/art/effect/slash/slash_fire.png",
		"ice":       "res://assets/art/effect/slash/slash_ice.png",
		"lightning": "res://assets/art/effect/slash/slash_lightning.png",
	}
	for key: String in slash_paths:
		var stex: Texture2D = load(slash_paths[key])
		if stex:
			_slash_textures[key] = stex
		else:
			push_warning("[BattleScene] 无法加载剑气纹理: %s" % slash_paths[key])

	var dmg_num_textures: Dictionary = {
		"red": "res://assets/art/effect/damage_number_red.png",
		"gold": "res://assets/art/effect/damage_number_gold.png",
		"blue": "res://assets/art/effect/damage_number_blue.png",
		"green": "res://assets/art/effect/damage_number_green.png",
	}
	for key: String in dmg_num_textures:
		var tex2: Texture2D = load(dmg_num_textures[key])
		if tex2:
			_damage_number_textures[key] = tex2
		else:
			push_warning("[BattleScene] 无法加载伤害数字纹理: %s" % dmg_num_textures[key])


## 在敌人位置显示命中特效
func _show_hit_effect(damage_type: String) -> void:
	var key = "normal"
	match damage_type:
		"fire": key = "fire"
		"ice": key = "ice"
		"lightning": key = "lightning"
		_: key = "normal"

	if not _hit_textures.has(key):
		return

	var cfg = _hit_frames_config.get(key, {})
	var hframes: int = cfg.get("hframes", 4)
	var vframes: int = cfg.get("vframes", 2)
	var total_frames: int = cfg.get("total", 8)
	var frame_w: float = cfg.get("frame_w", 256.0)
	var frame_h: float = cfg.get("frame_h", 256.0)

	var display_w: float = 200.0
	var display_h: float = 200.0 * (frame_h / frame_w)

	var sprite = Sprite2D.new()
	sprite.texture = _hit_textures[key]
	sprite.hframes = hframes
	sprite.vframes = vframes
	sprite.frame = 0
	sprite.scale = Vector2(display_w / frame_w, display_h / frame_h)
	sprite.z_index = 100

	var enemy_center = enemy_section.get_global_rect().position + enemy_section.get_global_rect().size * 0.5
	sprite.global_position = enemy_center + Vector2(-110, 120)
	fx_layer.add_child(sprite)

	var fps: float = 20.0
	var frame_dur: float = 1.0 / fps
	var tween = create_tween()
	for i in range(1, total_frames):
		tween.tween_callback(sprite.set_frame.bind(i)).set_delay(frame_dur)
	tween.tween_interval(0.05)
	tween.tween_property(sprite, "modulate:a", 0.0, 0.15)
	tween.tween_callback(sprite.queue_free)


## 在玩家位置显示受伤闪烁
func _show_damage_flash() -> void:
	if not _hit_textures.has("flash"):
		return
	var tex_rect = TextureRect.new()
	tex_rect.texture = _hit_textures["flash"]
	tex_rect.expand_mode = TextureRect.EXPAND_FIT_WIDTH_PROPORTIONAL
	tex_rect.custom_minimum_size = Vector2(240, 85)
	tex_rect.modulate.a = 0.0
	var sprite_pos = player_sprite.global_position
	tex_rect.global_position = sprite_pos
	tex_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fx_layer.add_child(tex_rect)

	var tween = create_tween()
	tween.tween_property(tex_rect, "modulate:a", 0.7, 0.08)
	tween.tween_interval(0.1)
	tween.tween_property(tex_rect, "modulate:a", 0.0, 0.2)
	tween.tween_callback(tex_rect.queue_free)


## 在玩家位置显示护盾获得特效
func _show_shield_effect() -> void:
	if not _hit_textures.has("shield"):
		return
	if not is_instance_valid(player_sprite):
		return
	var sprite_pos: Vector2 = player_sprite.global_position
	# 护盾基础尺寸（贴图 256，放大到约 192 覆盖角色躯干）
	var base_scale: float = 0.75

	# 内层：护盾主体（蓝金），淡入 → 弹出 → 稳定 → 淡出
	var shield := Sprite2D.new()
	shield.texture = _hit_textures["shield"]
	shield.global_position = sprite_pos
	shield.modulate = Color(0.75, 0.92, 1.0, 0.0)
	shield.scale = Vector2(base_scale * 0.5, base_scale * 0.5)
	fx_layer.add_child(shield)
	var tw := create_tween()
	tw.tween_property(shield, "modulate:a", 0.95, 0.10).set_ease(Tween.EASE_OUT)
	tw.tween_property(shield, "scale", Vector2(base_scale * 1.15, base_scale * 1.15), 0.12).set_ease(Tween.EASE_OUT)
	tw.tween_property(shield, "scale", Vector2(base_scale, base_scale), 0.10).set_ease(Tween.EASE_OUT)
	tw.tween_interval(0.20)
	tw.tween_property(shield, "modulate:a", 0.0, 0.35).set_ease(Tween.EASE_IN)
	tw.tween_callback(shield.queue_free)

	# 外层：光晕（更大、更淡、向外扩散）
	var glow := Sprite2D.new()
	glow.texture = _hit_textures["shield"]
	glow.global_position = sprite_pos
	glow.modulate = Color(0.55, 0.82, 1.0, 0.0)
	glow.scale = Vector2(base_scale * 0.9, base_scale * 0.9)
	fx_layer.add_child(glow)
	var tw_glow := create_tween()
	tw_glow.tween_property(glow, "modulate:a", 0.45, 0.12).set_ease(Tween.EASE_OUT)
	tw_glow.parallel().tween_property(glow, "scale", Vector2(base_scale * 1.8, base_scale * 1.8), 0.55) \
		.set_ease(Tween.EASE_OUT)
	tw_glow.tween_property(glow, "modulate:a", 0.0, 0.45).set_ease(Tween.EASE_IN)
	tw_glow.tween_callback(glow.queue_free)

	# 短促震屏（微）+ 音效（已在调用处播 bell）
	_screen_shake(2.0, 0.10)


## 显示伤害数字飘字
## 显示伤害飘字。
## tier: 0=白字(普通×1) / 1=黄字(半破×1.5) / 2=红字(满破×2)，字号和尺寸随 tier 递增
func _show_damage_number(amount: int, target: String = "enemy", damage_type: String = "normal", tier: int = 0) -> void:
	if amount <= 0:
		return
	# 治疗单独走绿字通道
	var color_key = "red"
	match damage_type:
		"fire": color_key = "red"
		"ice": color_key = "blue"
		"lightning": color_key = "gold"
		"heal": color_key = "green"
		_: color_key = "red"
	# tier 2 用 red 纹理，tier 1 用 gold 纹理，tier 0 也用 red 但 label 染白
	if tier == 1:
		color_key = "gold"
	if not _damage_number_textures.has(color_key):
		return

	# 三档尺寸/字号：基础 / +50% / +120%
	var size_mult: float = [1.0, 1.5, 2.2][tier]
	var base_size := Vector2(40, 22) * size_mult
	var font_size: int = [20, 30, 42][tier]

	var tex_rect = TextureRect.new()
	tex_rect.texture = _damage_number_textures[color_key]
	tex_rect.expand_mode = TextureRect.EXPAND_FIT_WIDTH_PROPORTIONAL
	tex_rect.custom_minimum_size = base_size
	tex_rect.modulate.a = 0.0

	var base_pos: Vector2
	if target == "enemy" and is_instance_valid(enemy_sprite):
		# 贴图正中心略偏上（命中躯干位置）
		base_pos = enemy_sprite.global_position + Vector2(0, -30)
	elif target == "player" and is_instance_valid(player_sprite):
		base_pos = player_sprite.global_position + Vector2(0, -30)
	else:
		# fallback：用 section 中心
		var e_rect: Rect2 = enemy_section.get_global_rect()
		var p_rect: Rect2 = player_section.get_global_rect()
		base_pos = (e_rect.position + e_rect.size * 0.5) if target == "enemy" else (p_rect.position + p_rect.size * 0.5)
	# 随机偏移避免同源伤害数字（如烈焰闪主伤+条件伤害）完全重叠
	base_pos.x += randf_range(-28.0, 28.0)
	base_pos.y += randf_range(-12.0, 12.0)
	base_pos.x -= base_size.x * 0.5
	base_pos.y -= base_size.y * 0.5
	tex_rect.global_position = base_pos
	tex_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fx_layer.add_child(tex_rect)

	var num_label = Label.new()
	num_label.text = str(amount)
	num_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	num_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	num_label.size = base_size
	num_label.add_theme_font_size_override("font_size", font_size)
	match tier:
		2:
			# 满破红字：鲜红 + 深红描边
			num_label.add_theme_color_override("font_color", Color(1.0, 0.32, 0.28))
			num_label.add_theme_color_override("font_outline_color", Color(0.45, 0.05, 0.05))
			num_label.add_theme_constant_override("outline_size", 7)
		1:
			# 半破黄字：金色 + 琥珀描边
			num_label.add_theme_color_override("font_color", Color(1.0, 0.92, 0.55))
			num_label.add_theme_color_override("font_outline_color", Color(0.55, 0.35, 0.08))
			num_label.add_theme_constant_override("outline_size", 5)
		_:
			# 普通白字
			num_label.add_theme_color_override("font_color", Color.WHITE)
			num_label.add_theme_color_override("font_outline_color", Color.BLACK)
			num_label.add_theme_constant_override("outline_size", 3)
	if tier > 0:
		# 弹射入场：从 0.4 → 1.25 → 1.0
		num_label.scale = Vector2(0.4, 0.4)
		num_label.pivot_offset = base_size * 0.5
	tex_rect.add_child(num_label)

	var tween = create_tween()
	if tier == 2:
		# 红字：淡入 + 弹射 + 上浮更高 + 停留更长
		tween.tween_property(tex_rect, "modulate:a", 1.0, 0.08)
		tween.parallel().tween_property(num_label, "scale", Vector2(1.3, 1.3), 0.16).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_BACK)
		tween.tween_property(num_label, "scale", Vector2(1.0, 1.0), 0.12).set_ease(Tween.EASE_OUT)
		tween.tween_property(tex_rect, "global_position:y", base_pos.y - 60, 0.5)
		tween.tween_interval(0.3)
		tween.tween_property(tex_rect, "modulate:a", 0.0, 0.4)
	elif tier == 1:
		# 黄字：轻弹射
		tween.tween_property(tex_rect, "modulate:a", 1.0, 0.08)
		tween.parallel().tween_property(num_label, "scale", Vector2(1.2, 1.2), 0.14).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_BACK)
		tween.tween_property(num_label, "scale", Vector2(1.0, 1.0), 0.10).set_ease(Tween.EASE_OUT)
		tween.tween_property(tex_rect, "global_position:y", base_pos.y - 45, 0.45)
		tween.tween_interval(0.2)
		tween.tween_property(tex_rect, "modulate:a", 0.0, 0.35)
	else:
		# 白字：直接淡入上浮
		tween.tween_property(tex_rect, "modulate:a", 1.0, 0.1)
		tween.tween_property(tex_rect, "global_position:y", base_pos.y - 30, 0.4)
		tween.tween_interval(0.2)
		tween.tween_property(tex_rect, "modulate:a", 0.0, 0.3)
	tween.tween_callback(tex_rect.queue_free)


func _connect_signals() -> void:
	end_turn_btn.pressed.connect(_on_end_turn)
	continue_btn.pressed.connect(_on_continue)
	elixir_btn.pressed.connect(_on_elixir_button)


## --- 横向卡牌排列（HBoxContainer居中） ---


## 初始化战斗
func start_battle(enemy: String) -> void:
	enemy_id = enemy
	enemy_data = ContentRegistry.get_enemy(enemy_id)
	if enemy_data.is_empty():
		push_error("[BattleScene] 敌人数据不存在: %s" % enemy_id)
		return

	player_hp_battle = GameState.hp
	player_max_hp_battle = GameState.max_hp
	player_block = 0
	player_statuses = {}
	block_growth_stacks = 0
	max_mana = GameState.get_current_mana()

	enemy_max_hp = enemy_data.get("max_hp", 50)
	enemy_hp = enemy_max_hp
	enemy_block = 0
	enemy_statuses = {}
	enemy_intents = enemy_data.get("intents", []).duplicate(true)
	enemy_ai_type = enemy_data.get("ai", "aggressive")
	intent_index = 0

	# 破绽(Stagger)阈值：默认3，精英5，Boss 8-10（降低门槛让破绽更频繁触发）
	enemy_stagger = 0
	enemy_is_staggered = false
	var enemy_tags_for_stagger: Array = enemy_data.get("tags", [])
	if enemy_tags_for_stagger.has("boss"):
		enemy_stagger_max = int(enemy_data.get("stagger_max", 8))
	elif enemy_tags_for_stagger.has("elite"):
		enemy_stagger_max = int(enemy_data.get("stagger_max", 5))
	else:
		enemy_stagger_max = int(enemy_data.get("stagger_max", 3))

	# 招架与蓄势每场战斗重置
	player_parry_active = false
	player_parry_damage = 0
	stance_last_element = ""
	stance_consecutive = 0

	# 精英倍率：精英战斗 HP×1.3，伤害×1.3
	if current_battle_node_type == "ELITE":
		enemy_max_hp = int(enemy_max_hp * 1.3)
		enemy_hp = enemy_max_hp
		for intent in enemy_intents:
			if intent.has("amount"):
				intent["amount"] = int(intent["amount"] * 1.3)
		_log("[color=orange]精英战斗！敌人血量和伤害×1.3[/color]")

	# 地图节点递增：每通过一个地图节点，后续敌人增强
	# 普通怪 HP+8/步、伤害与防御×1.05/步；精英怪 HP+15/步、×1.08/步；Boss 不增强
	var steps: int = max(0, GameState.visited_nodes.size() - 1)
	if steps > 0 and not enemy_data.get("tags", []).has("boss"):
		var is_elite_node: bool = (current_battle_node_type == "ELITE")
		var hp_per_step: int = 15 if is_elite_node else 8
		var mult_per_step: float = 1.08 if is_elite_node else 1.05
		var hp_inc_total: int = hp_per_step * steps
		var mult_total: float = pow(mult_per_step, steps)
		enemy_max_hp += hp_inc_total
		enemy_hp = enemy_max_hp
		for intent in enemy_intents:
			if intent.has("amount"):
				intent["amount"] = int(intent["amount"] * mult_total)
		_log("[color=red]地图递增 ×%d步：HP+%d，伤害/防御×%.2f[/color]" % [steps, hp_inc_total, mult_total])

	# 加载敌人立绘（AnimatedSprite2D方式）
	var enemy_tex_path: String = enemy_data.get("sprite", "")
	if enemy_tex_path != "":
		var tex: Texture2D = load(enemy_tex_path) as Texture2D
		if tex:
			# 为AnimatedSprite2D动态创建SpriteFrames（敌人只有idle一帧）
			var sf: SpriteFrames = SpriteFrames.new()
			sf.add_animation("idle")
			sf.add_frame("idle", tex)
			sf.set_animation_speed("idle", 5.0)
			enemy_sprite.sprite_frames = sf
			enemy_sprite.play("idle")
		else:
			push_warning("[BattleScene] 敌人立绘加载失败: %s" % enemy_tex_path)
			var placeholder_label = Label.new()
			placeholder_label.text = enemy_data.get("name", "未知敌人")
			placeholder_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			placeholder_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
			placeholder_label.add_theme_font_size_override("font_size", 28)
			placeholder_label.add_theme_color_override("font_color", Color(1, 0.85, 0.3))
			placeholder_label.set_anchors_preset(Control.PRESET_FULL_RECT)
			placeholder_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
			enemy_section.add_child(placeholder_label)

	# 敌人立绘加载后重新定位HP条和状态栏
	_position_dynamic_ui()

	# 加载战斗背景图（全链路：JSON→bg_path→load→texture→expand/stretch→显示）
	var bg_path: String = enemy_data.get("bg", "")
	print("[BattleScene] 背景路径: %s" % bg_path)
	if bg_path != "":
		var bg_tex: Texture2D = load(bg_path) as Texture2D
		if bg_tex:
			background_rect.texture = bg_tex
			background_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			background_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
			print("[BattleScene] 背景加载成功! texture=%s size=%s" % [bg_tex, background_rect.size])
		else:
			push_warning("[BattleScene] 战斗背景加载失败: %s → 尝试PNG备用路径" % bg_path)
			# JPG失败时尝试PNG备用路径
			var png_path: String = bg_path.replace(".jpg", ".png")
			bg_tex = load(png_path) as Texture2D
			if bg_tex:
				background_rect.texture = bg_tex
				background_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
				background_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
				print("[BattleScene] PNG备用背景加载成功!")
			else:
				push_warning("[BattleScene] PNG备用也失败: %s" % png_path)
				background_rect.texture = null

	# 初始化牌堆
	draw_pile = RNGService.shuffle_array(GameState.deck.duplicate())
	hand.clear()
	discard_pile.clear()
	exhaust_pile.clear()

	for card_node in card_ui_nodes:
		card_node.queue_free()
	card_ui_nodes.clear()

	battle_turn = 0
	result_panel.visible = false
	end_turn_btn.disabled = false
	_assault_interrupted = false

	battle_log.clear()
	_log("[color=yellow]战斗开始！面对 %s[/color]" % enemy_data.get("name", "未知敌人"))

	current_battle_node_type = GameState.next_node_type
	EventBus.battle_started.emit(enemy_id)

	_start_player_turn()


## --- 玩家回合 ---


func _start_player_turn() -> void:
	battle_turn += 1
	is_player_turn = true
	current_mana = max_mana
	# 凝神/金身诀：发放上回合积累的真元调整（正或负）+ 额外抽牌
	if pending_next_turn_mana != 0:
		current_mana = max(0, current_mana + pending_next_turn_mana)
		if pending_next_turn_mana > 0:
			_log("  [color=cyan]凝神生效：+%d 真元[/color]" % pending_next_turn_mana)
		else:
			_log("  [color=orange]金身诀反噬：%d 真元[/color]" % pending_next_turn_mana)
		pending_next_turn_mana = 0
	if pending_next_turn_draw > 0:
		for _i in range(pending_next_turn_draw):
			_draw_card()
		_log("  [color=cyan]凝神生效：额外抽 %d 张牌[/color]" % pending_next_turn_draw)
		AudioManager.play_sfx("card_draw")
		pending_next_turn_draw = 0
	player_block = 0
	first_hit_reduced = false
	_assault_interrupted = false
	# 招架每回合重置（只在打出见切的回合内生效）
	player_parry_active = false
	player_parry_damage = 0
	# 招架流：每回合首张见切免耗真元的标记重置
	_parry_free_used_this_turn = false

	AudioManager.play_sfx("turn_start")

	end_turn_btn.disabled = false
	end_turn_btn.visible = true
	elixir_btn.disabled = false

	_clear_active_skill_buttons()
	_apply_spirit_passive()
	_apply_relic_passives_on_turn_start()
	_process_player_statuses_start()

	if player_hp_battle <= 0:
		_on_battle_defeat()
		return

	var draw_count = GameState.get_draw_count()
	for _i in range(draw_count):
		_draw_card()
	if draw_count > 0:
		AudioManager.play_sfx("card_draw")

	_pick_enemy_intent()
	_refresh_active_skill_buttons()
	_refresh_spirit_skill_button()

	_update_ui()
	call_deferred("_refresh_card_playability")
	call_deferred("_apply_hand_arc_layout")
	_log("[color=cyan]--- 回合 %d (玩家) ---[/color]" % battle_turn)
	EventBus.player_turn_started.emit()


func _draw_card() -> void:
	if draw_pile.is_empty():
		if discard_pile.is_empty():
			return
		draw_pile = RNGService.shuffle_array(discard_pile.duplicate())
		discard_pile.clear()
		_log("弃牌堆已洗入抽牌堆")

	var card_id = draw_pile.pop_front()
	hand.append(card_id)
	_add_card_to_ui(card_id)


## 卡牌升级加成：id 以 "+" 结尾表示已升级（休息点参悟）
func _get_effective_card_data(card_id: String) -> Dictionary:
	var base_id := card_id.trim_suffix("+")
	var data := ContentRegistry.get_card(base_id)
	if data.is_empty() or not card_id.ends_with("+"):
		return data
	data = data.duplicate(true)
	data["upgraded"] = true
	data["name"] = str(data.get("name", "")) + "+"
	var effects = data.get("effects", [])
	for eff in effects:
		match str(eff.get("kind", "")):
			"DAMAGE": eff["amount"] = int(eff.get("amount", 0)) + 2
			"BLOCK":  eff["amount"] = int(eff.get("amount", 0)) + 3
			"HEAL":   eff["amount"] = int(eff.get("amount", 0)) + 3
			"DRAW":   eff["amount"] = int(eff.get("amount", 0)) + 1
	return data


func _add_card_to_ui(card_id: String) -> void:
	var card_data = _get_effective_card_data(card_id)
	if card_data.is_empty():
		return

	var card_type: String = card_data.get("type", "ATTACK")
	var type_color: Color = TYPE_COLORS.get(card_type, Color(0.8, 0.8, 0.8))

	# 卡牌类型标签文字
	var type_label_text: String
	match card_type:
		"ATTACK": type_label_text = "攻击"
		"DEFEND": type_label_text = "防御"
		"SPELL": type_label_text = "效果"
		"ASSAULT": type_label_text = "突击"
		"DERIVED": type_label_text = "衍生"
		_: type_label_text = card_type

	# 卡牌根节点（clip_contents裁切溢出图片，实现cover效果）
	var card_root = Control.new()
	card_root.custom_minimum_size = Vector2(CARD_W, CARD_H)
	card_root.size = Vector2(CARD_W, CARD_H)
	card_root.clip_contents = true
	card_root.z_index = card_ui_nodes.size()
	card_root.size_flags_vertical = Control.SIZE_SHRINK_CENTER

	# 3D立体阴影（偏移右下，营造叠放深度）
	var card_shadow = Panel.new()
	card_shadow.position = Vector2(4, 5)
	card_shadow.size = Vector2(CARD_W, CARD_H)
	var shadow_style = StyleBoxFlat.new()
	shadow_style.bg_color = Color(0, 0, 0, 0.35)
	shadow_style.set_corner_radius_all(12)
	shadow_style.set_border_width_all(0)
	card_shadow.add_theme_stylebox_override("panel", shadow_style)
	card_shadow.mouse_filter = Control.MOUSE_FILTER_IGNORE

	# 暗色底板（无图时也可见）
	var card_bg = Panel.new()
	card_bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	var bg_style = StyleBoxFlat.new()
	bg_style.bg_color = Color(0.12, 0.08, 0.18, 0.95)
	bg_style.set_corner_radius_all(10)
	bg_style.set_border_width_all(0)
	card_bg.add_theme_stylebox_override("panel", bg_style)
	card_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE

	# 插画（直接设置position/size，clip_contents裁切溢出）
	var illus_path: String = card_data.get("illustration", "")
	var illus_rect = TextureRect.new()
	illus_rect.position = Vector2(4, 4)
	illus_rect.size = Vector2(CARD_W - 8, CARD_H - 8)
	illus_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	illus_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	var has_illus: bool = false
	if illus_path != "":
		var tex: Texture2D = load(illus_path) as Texture2D
		if tex:
			illus_rect.texture = tex
			has_illus = true
		else:
			push_warning("[BattleScene] 卡牌插画加载失败: %s" % illus_path)

	# 边框叠加层
	var card_border = Panel.new()
	card_border.set_anchors_preset(Control.PRESET_FULL_RECT)
	var border_style = StyleBoxFlat.new()
	border_style.bg_color = Color.TRANSPARENT
	border_style.border_color = type_color
	border_style.set_border_width_all(3)
	border_style.set_corner_radius_all(16)
	card_border.add_theme_stylebox_override("panel", border_style)
	card_border.mouse_filter = Control.MOUSE_FILTER_IGNORE

	# 类型标签（左上角）
	var type_tag = Label.new()
	type_tag.text = type_label_text
	type_tag.position = Vector2(4, 2)
	type_tag.add_theme_font_size_override("font_size", 11)
	type_tag.add_theme_color_override("font_color", type_color)
	type_tag.add_theme_color_override("font_outline_color", Color.BLACK)
	type_tag.add_theme_constant_override("outline_size", 2)

	# 信息叠加层（有插画→底部，无插画→居中）
	var info_panel = PanelContainer.new()
	if has_illus:
		info_panel.position = Vector2(3, CARD_H - 36)
		info_panel.size = Vector2(CARD_W - 6, 32)
	else:
		# 无插画卡牌：信息面板居中显示
		info_panel.position = Vector2(3, (CARD_H - 50) * 0.5)
		info_panel.size = Vector2(CARD_W - 6, 50)
	var info_style = StyleBoxFlat.new()
	info_style.bg_color = Color(0.08, 0.06, 0.14, 0.85)
	info_style.set_content_margin_all(3)
	info_style.set_corner_radius_all(8)
	info_panel.add_theme_stylebox_override("panel", info_style)

	var info_label = Label.new()
	# 火球术：显示包含永久加成的最终伤害数字
	var display_text: String = "%s %d真" % [
		card_data.get("name", "?"),
		_get_card_cost(card_data)
	]
	if card_data.get("id", "") == "fireball":
		var fireball_bonus: int = GameState.variables.get("fireball_usage_bonus", 0)
		var base_dmg: int = 5
		var final_dmg: int = base_dmg + fireball_bonus
		display_text = "火球 %d真 伤%d" % [_get_card_cost(card_data), final_dmg]
	info_label.text = display_text
	info_label.add_theme_font_size_override("font_size", 12)
	info_label.add_theme_color_override("font_color", type_color)
	info_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	info_panel.add_child(info_label)

	# 点击层
	var click_btn = Button.new()
	click_btn.set_anchors_preset(Control.PRESET_FULL_RECT)
	var transparent = StyleBoxFlat.new()
	transparent.bg_color = Color.TRANSPARENT
	click_btn.add_theme_stylebox_override("normal", transparent)
	click_btn.add_theme_stylebox_override("hover", transparent)
	click_btn.add_theme_stylebox_override("pressed", transparent)
	click_btn.focus_mode = Control.FOCUS_NONE

	card_root.tooltip_text = "%s (%s, 费%d): %s" % [
		card_data.get("name", ""),
		type_label_text,
		card_data.get("cost", 0),
		card_data.get("description", "")
	]

	click_btn.gui_input.connect(_on_card_gui_input.bind(card_id, card_root))
	click_btn.mouse_entered.connect(_on_card_hover_enter.bind(card_root))
	click_btn.mouse_exited.connect(_on_card_hover_exit.bind(card_root))

	# 存储卡牌元数据（用于拖拽/出牌判断/可用性刷新）
	card_root.set_meta("card_id", card_id)
	card_root.set_meta("card_cost", _get_card_cost(card_data))
	card_root.set_meta("card_type", card_data.get("type", "ATTACK"))
	card_root.set_meta("is_playable", true)

	# 子节点添加顺序：阴影→底板→插画→边框→信息→按钮
	card_root.add_child(card_shadow)
	card_root.add_child(card_bg)
	card_root.add_child(illus_rect)
	card_root.add_child(card_border)
	card_root.add_child(type_tag)
	card_root.add_child(info_panel)
	card_root.add_child(click_btn)

	hand_container.add_child(card_root)
	card_ui_nodes.append(card_root)
	# 应用弧形排列+可用性（延迟调用以等HBoxContainer完成布局排序）
	call_deferred("_apply_hand_arc_layout")
	call_deferred("_refresh_card_playability")


## -- 卡牌悬停动画（斗地主风格：固定上浮30px+放大+置顶，绝不累积升高） --


func _on_card_hover_enter(card: Control) -> void:
	if not is_instance_valid(card):
		return
	# 拖拽中的卡牌：完全不响应悬停（否则 Button 的 mouse_entered 会反复触发 tween 拉扯）
	if _dragging_card == card:
		return
	if _dragging_card != null and _dragging_card != card:
		return
	# 清理上一个悬停（避免两张同时浮起）
	if _hovered_card != null and _hovered_card != card and is_instance_valid(_hovered_card):
		_restore_card_to_rest(_hovered_card)
	_hovered_card = card
	card.z_index = 100
	var rest_pos: Vector2 = card.get_meta("rest_pos", card.position)
	var hover_pos: Vector2 = Vector2(rest_pos.x, rest_pos.y - CARD_HOVER_UP_PX)
	var playable: bool = bool(card.get_meta("is_playable", true))
	_kill_card_tween(card)
	var tween = create_tween().set_parallel(true)
	card.set_meta("card_tween", tween)
	tween.tween_property(card, "position", hover_pos, 0.14).set_ease(Tween.EASE_OUT)
	tween.tween_property(card, "rotation", 0.0, 0.14).set_ease(Tween.EASE_OUT)
	tween.tween_property(card, "scale", Vector2(1.12, 1.12), 0.14).set_ease(Tween.EASE_OUT)
	if playable:
		tween.tween_property(card, "modulate", Color(1.18, 1.18, 1.18, 1.0), 0.14).set_ease(Tween.EASE_OUT)


func _on_card_hover_exit(card: Control) -> void:
	if not is_instance_valid(card):
		return
	if _dragging_card == card:
		return
	if _hovered_card == card:
		_hovered_card = null
	_restore_card_to_rest(card)


## 把指定卡牌平滑还原到弧形基准（rest_pos/rest_rot）
func _restore_card_to_rest(card: Control) -> void:
	if not is_instance_valid(card):
		return
	var idx = card_ui_nodes.find(card)
	card.z_index = idx if idx >= 0 else 0
	var rest_pos: Variant = card.get_meta("rest_pos", card.position)
	var rest_rot: Variant = card.get_meta("rest_rot", 0.0)
	_kill_card_tween(card)
	var tween = create_tween().set_parallel(true)
	card.set_meta("card_tween", tween)
	tween.tween_property(card, "position", rest_pos, 0.16).set_ease(Tween.EASE_OUT)
	tween.tween_property(card, "rotation", rest_rot, 0.16).set_ease(Tween.EASE_OUT)
	tween.tween_property(card, "scale", Vector2(1.0, 1.0), 0.16).set_ease(Tween.EASE_OUT)
	tween.tween_property(card, "modulate", Color(1.0, 1.0, 1.0, 1.0), 0.16).set_ease(Tween.EASE_OUT)


func _kill_card_tween(card: Control) -> void:
	if card.has_meta("card_tween"):
		var old: Variant = card.get_meta("card_tween")
		if old is Tween and old.is_valid():
			(old as Tween).kill()
		card.remove_meta("card_tween")


## -- 拖拽出牌系统（杀戮尖塔风格） --

func _on_card_gui_input(event: InputEvent, card_id: String, card: Control) -> void:
	if not is_player_turn:
		return
	if not is_instance_valid(card):
		return
	if not bool(card.get_meta("is_playable", true)):
		return
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		# 鼠标按下：登记可能的拖拽，后续在 _input 中跟踪
		_dragging_card = card
		_dragging_card_id = card_id
		_drag_started = false
		_drag_start_global = get_global_mouse_position()
		_drag_home_pos = card.position
		_drag_home_rot = card.rotation
		_drag_mouse_offset = card.global_position - _drag_start_global


## 场景级输入：拖拽过程用 _input 跟踪，避免 Button 在鼠标离开后停止接收 motion
func _input(event: InputEvent) -> void:
	if _dragging_card == null or not is_instance_valid(_dragging_card):
		_dragging_card = null
		_drag_started = false
		return
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and not event.pressed:
		var card: Control = _dragging_card
		var card_id: String = _dragging_card_id
		if _drag_started:
			if _is_mouse_over_valid_drop(card):
				_commit_card_play(card_id, card)
			else:
				_return_card_to_hand(card)
		else:
			# 未跨阈值视为点击：检查目标是否允许（玩家区优先以更宽容）
			_commit_card_play(card_id, card)
		_dragging_card = null
		_drag_started = false
		_hide_targeting_line()
	elif event is InputEventMouseMotion:
		var mouse_global: Vector2 = get_global_mouse_position()
		if not _drag_started:
			var moved: float = (mouse_global - _drag_start_global).length()
			if moved > CARD_DRAG_THRESHOLD:
				_drag_started = true
				_kill_card_tween(_dragging_card)
				# 清掉悬停态：拖拽中不再视为悬停，防止 hover_enter 复触发 tween
				_hovered_card = null
				_dragging_card.z_index = 1000
				_dragging_card.rotation = 0.0
				var enter_tween = create_tween().set_parallel(true)
				enter_tween.tween_property(_dragging_card, "scale", Vector2(1.18, 1.18), 0.08).set_ease(Tween.EASE_OUT)
				_show_targeting_line()
		if _drag_started:
			_dragging_card.global_position = mouse_global + _drag_mouse_offset
			_update_targeting_line()


## 判定卡牌的目标类型：enemy 或 player
func _get_card_target_kind(card_data: Dictionary) -> String:
	var t: String = str(card_data.get("type", "ATTACK"))
	match t:
		"ATTACK", "ASSAULT":
			return "enemy"
		"DEFEND", "SPELL":
			return "player"
		"DERIVED":
			# 衍生卡按效果判定：含 DAMAGE 或对敌 debuff → enemy，否则 player
			var effects = card_data.get("effects", [])
			for eff in effects:
				var k: String = str(eff.get("kind", ""))
				if k == "DAMAGE" or k == "STATUS_ENEMY":
					return "enemy"
			return "player"
		_:
			return "enemy"


## AnimatedSprite2D 全局矩形（Node2D 没有 get_global_rect，手动计算）
func _get_sprite_global_rect(sprite: AnimatedSprite2D) -> Rect2:
	if not is_instance_valid(sprite):
		return Rect2(Vector2.ZERO, Vector2.ZERO)
	var center: Vector2 = sprite.global_position
	var size: Vector2 = Vector2(200.0, 256.0)  # 兜底尺寸
	if sprite.sprite_frames != null:
		var anim_name: String = sprite.animation
		if not sprite.sprite_frames.has_animation(anim_name):
			anim_name = "idle"
		if sprite.sprite_frames.has_animation(anim_name) and sprite.sprite_frames.get_frame_count(anim_name) > 0:
			var tex: Texture2D = sprite.sprite_frames.get_frame_texture(anim_name, 0)
			if tex != null:
				size = tex.get_size() * sprite.scale
	# AnimatedSprite2D 默认以原点为中心居中
	return Rect2(center - size * 0.5 + sprite.offset, size)


## 获取目标矩形（玩家/敌人精灵周围 + 缓冲）
func _get_target_rect(kind: String) -> Rect2:
	var sprite: AnimatedSprite2D = enemy_sprite if kind == "enemy" else player_sprite
	if is_instance_valid(sprite):
		return _get_sprite_global_rect(sprite).grow(60.0)
	# 兜底：战斗区域的上半（敌人）/下半（玩家）
	var ba_rect: Rect2 = battle_area.get_global_rect()
	if kind == "enemy":
		return Rect2(ba_rect.position, Vector2(ba_rect.size.x, ba_rect.size.y * 0.5))
	return Rect2(ba_rect.position + Vector2(0, ba_rect.size.y * 0.5),
				 Vector2(ba_rect.size.x, ba_rect.size.y * 0.5))


## 鼠标是否在卡牌对应的有效释放目标上
func _is_mouse_over_valid_drop(card: Control) -> bool:
	var card_id: String = str(card.get_meta("card_id", ""))
	var card_data = _get_effective_card_data(card_id)
	var kind: String = _get_card_target_kind(card_data)
	return _get_target_rect(kind).has_point(get_global_mouse_position())


## 真正执行出牌：扣费、效果、动画
func _commit_card_play(card_id: String, card: Control) -> void:
	if not is_instance_valid(card):
		return
	var card_data = _get_effective_card_data(card_id)
	if card_data.is_empty():
		return
	var cost: int = _get_card_cost(card_data)
	if cost > current_mana:
		_log("[color=red]真元不足！需要 %d，当前 %d[/color]" % [cost, current_mana])
		AudioManager.play_sfx("mana_fail")
		_return_card_to_hand(card)
		return

	var target_kind: String = _get_card_target_kind(card_data)

	# 锁定输入：替换点击层为忽略
	_disable_card_input(card)
	_kill_card_tween(card)
	if _hovered_card == card:
		_hovered_card = null

	# 计算飞行终点：根据目标类型选择精灵
	var target_sprite: AnimatedSprite2D = enemy_sprite if target_kind == "enemy" else player_sprite
	var target_pos: Vector2
	if is_instance_valid(target_sprite):
		target_pos = target_sprite.global_position
	else:
		target_pos = Vector2(get_viewport().get_visible_rect().size.x * 0.5,
							  get_viewport().get_visible_rect().size.y * 0.5)

	# 飞行动画：平移到目标 + 缩小 + 淡出
	var tween = create_tween().set_parallel(true)
	tween.tween_property(card, "global_position", target_pos, CARD_PLAY_ANIM_TIME) \
		.set_ease(Tween.EASE_IN)
	tween.tween_property(card, "scale", Vector2(0.6, 0.6), CARD_PLAY_ANIM_TIME) \
		.set_ease(Tween.EASE_IN)
	tween.tween_property(card, "modulate:a", 0.0, CARD_PLAY_ANIM_TIME) \
		.set_ease(Tween.EASE_IN)
	tween.chain().tween_callback(_free_card_after_play.bind(card))

	# 扣费/效果（立即结算，与视觉并行）
	current_mana -= cost
	if card_id == "jianchi" and GameState.variables.get("school_parry_free_first", false):
		_parry_free_used_this_turn = true
	_execute_card_effects(card_data)
	var card_type: String = card_data.get("type", "")
	if card_type == "ASSAULT":
		_handle_assault_interrupt()
	_log("打出 [color=white]%s[/color] (-%d真元)" % [card_data.get("name", ""), cost])
	EventBus.card_played.emit(card_id)
	hand.erase(card_id)
	if card_data.get("exhaust", false):
		exhaust_pile.append(card_id)
		_log("  [color=gray]%s 被消耗[/color]" % card_data.get("name", ""))
	else:
		discard_pile.append(card_id)
	card_ui_nodes.erase(card)
	_update_ui()
	call_deferred("_refresh_card_playability")
	call_deferred("_apply_hand_arc_layout")
	if enemy_hp <= 0:
		_on_battle_victory()


## 拖拽取消：把卡牌滑回手牌原位
func _return_card_to_hand(card: Control) -> void:
	if not is_instance_valid(card):
		return
	# 直接用 rest_pos/rest_rot（弧形基准）作为归位目标，比 drag_home 更稳健
	var rest_pos: Variant = card.get_meta("rest_pos", _drag_home_pos)
	var rest_rot: Variant = card.get_meta("rest_rot", _drag_home_rot)
	card.z_index = 100
	_kill_card_tween(card)
	var tween = create_tween().set_parallel(true)
	card.set_meta("card_tween", tween)
	tween.tween_property(card, "position", rest_pos, 0.18).set_ease(Tween.EASE_OUT)
	tween.tween_property(card, "rotation", rest_rot, 0.18).set_ease(Tween.EASE_OUT)
	tween.tween_property(card, "scale", Vector2(1.0, 1.0), 0.18).set_ease(Tween.EASE_OUT)
	if _hovered_card == card:
		_hovered_card = null


## 把卡牌的点击层置为忽略（出牌动画期间不能再点）
func _disable_card_input(card: Control) -> void:
	for child in card.get_children():
		if child is Button:
			child.mouse_filter = Control.MOUSE_FILTER_IGNORE


## 动画结束后释放卡牌
func _free_card_after_play(card: Control) -> void:
	if is_instance_valid(card):
		card.queue_free()


## 刷新所有手牌的可打出状态（真元不足时置灰）
func _refresh_card_playability() -> void:
	for card in card_ui_nodes:
		if not is_instance_valid(card):
			continue
		var card_id: String = str(card.get_meta("card_id", ""))
		var card_data = _get_effective_card_data(card_id)
		var cost: int = _get_card_cost(card_data)
		var playable: bool = is_player_turn and cost <= current_mana
		card.set_meta("is_playable", playable)
		# 不可打出：降饱和+变暗；可打出：还原（不影响正在拖拽的卡牌）
		if _dragging_card == card:
			continue
		var tween = create_tween()
		if playable:
			tween.tween_property(card, "modulate", Color(1.0, 1.0, 1.0, 1.0), 0.12) \
				.set_ease(Tween.EASE_OUT)
		else:
			tween.tween_property(card, "modulate", Color(0.55, 0.55, 0.55, 0.85), 0.12) \
				.set_ease(Tween.EASE_OUT)


## 手牌弧形排列：计算每张牌的基准位置（rest_pos/rest_rot）并平滑过渡
## - 跳过拖拽中的卡牌
## - 悬停中的卡牌只更新 meta，不打断 hover 动画（hover_exit 时会用到新基准）
func _apply_hand_arc_layout() -> void:
	var n: int = card_ui_nodes.size()
	if n == 0:
		return
	var container_w: float = hand_container.size.x
	var container_h: float = hand_container.size.y
	if container_w <= 1.0:
		# 容器尚未布局，延迟重试
		call_deferred("_apply_hand_arc_layout")
		return
	var pitch: float = CARD_W * CARD_HAND_OVERLAP  # 卡牌间距
	var total_span: float = CARD_W + (n - 1) * pitch
	var start_x: float = (container_w - total_span) * 0.5
	var baseline_y: float = container_h - CARD_H  # 底对齐
	var center_idx: float = (n - 1) * 0.5
	for i in range(n):
		var card: Control = card_ui_nodes[i]
		if not is_instance_valid(card):
			continue
		var offset_from_center: float = i - center_idx
		var t: float = offset_from_center / max(center_idx, 1.0)  # [-1, 1]
		var rot_deg: float = t * CARD_ARC_MAX_ROT
		# 弧形：边缘卡牌往下沉（屏幕坐标Y增加）
		var y_drop: float = t * t * CARD_ARC_MAX_DROP
		var target_pos: Vector2 = Vector2(start_x + i * pitch, baseline_y + y_drop)
		var target_rot: float = deg_to_rad(rot_deg)
		# 更新 meta（hover/拖拽取消/出牌动画都用得到）
		card.set_meta("rest_pos", target_pos)
		card.set_meta("rest_rot", target_rot)
		# 拖拽中（含点击未跨阈值的过渡期）：不要动画这张卡，避免与 _input 的 global_position 更新打架
		if _dragging_card == card:
			continue
		# 悬停中：不打断 hover（meta 已更新，hover_exit 时用新基准）
		if _hovered_card == card:
			continue
		# 设置卡牌大小（一次性）
		if card.size != Vector2(CARD_W, CARD_H):
			card.size = Vector2(CARD_W, CARD_H)
		# 平滑过渡
		_kill_card_tween(card)
		var tween = create_tween().set_parallel(true)
		card.set_meta("card_tween", tween)
		tween.tween_property(card, "position", target_pos, 0.18).set_ease(Tween.EASE_OUT)
		tween.tween_property(card, "rotation", target_rot, 0.18).set_ease(Tween.EASE_OUT)
		card.z_index = i


## -- 瞄准线（拖拽时从卡牌到目标的直线，颜色反映是否锁定） --

func _ensure_targeting_line() -> void:
	if _targeting_line != null and is_instance_valid(_targeting_line):
		return
	_targeting_line = Control.new()
	_targeting_line.name = "TargetingLine"
	_targeting_line.set_anchors_preset(Control.PRESET_FULL_RECT)
	_targeting_line.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_targeting_line.z_index = 999
	add_child(_targeting_line)
	_targeting_line.draw.connect(_draw_targeting_line)


func _show_targeting_line() -> void:
	_ensure_targeting_line()
	_targeting_line.visible = true
	_targeting_line.queue_redraw()


func _hide_targeting_line() -> void:
	if _targeting_line != null and is_instance_valid(_targeting_line):
		_targeting_line.visible = false


func _update_targeting_line() -> void:
	if _targeting_line != null and is_instance_valid(_targeting_line):
		_targeting_line.queue_redraw()


func _draw_targeting_line() -> void:
	if _dragging_card == null or not is_instance_valid(_dragging_card):
		return
	var card_data = _get_effective_card_data(_dragging_card_id)
	var kind: String = _get_card_target_kind(card_data)
	var target_sprite: AnimatedSprite2D = enemy_sprite if kind == "enemy" else player_sprite
	var from: Vector2 = _dragging_card.global_position \
		+ Vector2(_dragging_card.size.x * 0.5, _dragging_card.size.y * 0.5)
	var to: Vector2
	if is_instance_valid(target_sprite):
		to = target_sprite.global_position
	else:
		to = get_global_mouse_position()
	# 转换到 _targeting_line 局部坐标
	var t: Transform2D = _targeting_line.get_global_transform().affine_inverse()
	var local_from: Vector2 = t * from
	var local_to: Vector2 = t * to
	# 颜色：锁定=金色实线，未锁定=灰白虚线感（用 alpha 区分）
	var locked: bool = _is_mouse_over_valid_drop(_dragging_card)
	var col: Color = Color(1.0, 0.85, 0.35, 0.9) if locked else Color(1.0, 1.0, 1.0, 0.35)
	_targeting_line.draw_line(local_from, local_to, col, 2.5)
	_targeting_line.draw_circle(local_to, 10.0, col)
	# 目标矩形外框（视觉提示玩家"放这里"）
	var target_rect_local: Rect2 = Rect2(t * _get_target_rect(kind).position, _get_target_rect(kind).size)
	_targeting_line.draw_rect(target_rect_local, col, false, 1.5)


func _on_card_played(card_id: String, card_btn: Control) -> void:
	if not is_player_turn:
		return

	var card_data = _get_effective_card_data(card_id)
	if card_data.is_empty():
		return

	var cost = _get_card_cost(card_data)
	if cost > current_mana:
		_log("[color=red]真元不足！需要 %d，当前 %d[/color]" % [cost, current_mana])
		AudioManager.play_sfx("mana_fail")
		return

	current_mana -= cost

	# 招架流：若本次打出的是【见切】且本回合尚未使用过免耗，则标记已用
	if card_id == "jianchi" and GameState.variables.get("school_parry_free_first", false):
		_parry_free_used_this_turn = true

	# 执行卡牌效果
	_execute_card_effects(card_data)

	# 突击卡牌额外效果：打断敌人效果意图
	var card_type: String = card_data.get("type", "")
	if card_type == "ASSAULT":
		_handle_assault_interrupt()

	_log("打出 [color=white]%s[/color] (-%d真元)" % [card_data.get("name", ""), cost])
	EventBus.card_played.emit(card_id)

	hand.erase(card_id)

	if card_data.get("exhaust", false):
		exhaust_pile.append(card_id)
		_log("  [color=gray]%s 被消耗[/color]" % card_data.get("name", ""))
	else:
		discard_pile.append(card_id)

	card_btn.queue_free()
	card_ui_nodes.erase(card_btn)

	_update_ui()

	if enemy_hp <= 0:
		_on_battle_victory()
		return


## 突击卡牌打断机制
func _handle_assault_interrupt() -> void:
	var intent_kind: String = current_intent.get("kind", "")
	if intent_kind == "BUFF" or intent_kind == "CAST":
		_assault_interrupted = true
		_log("  [color=orange]★ 突击打断！敌人效果意图被取消[/color]")
		current_intent = {"kind": "ATTACK", "amount": 3, "display": "打断攻击 3"}
		_update_ui()


## 计算卡牌实际真元消耗（考虑火焰亲和等减费效果）
## 注意：此函数仅用于UI显示/最终扣费，不要在其中修改状态。
func _get_card_cost(card_data: Dictionary) -> int:
	var base_cost: int = card_data.get("cost", 1)
	var element: String = card_data.get("element", "none")
	# 火焰亲和：火属性手牌消耗-1（最低0）
	if element == "fire" and GameState.variables.get("fire_affinity", false):
		base_cost = max(0, base_cost - 1)
	# 招架流：每回合首张【见切】免耗真元（只在UI显示时反映）
	var card_id: String = card_data.get("id", "")
	if card_id == "jianchi" and GameState.variables.get("school_parry_free_first", false):
		if not _parry_free_used_this_turn:
			base_cost = max(0, base_cost - card_data.get("cost", 1))
	return base_cost


## 招架流：本回合首张【见切】免耗是否已用（实际打出时置true）
var _parry_free_used_this_turn: bool = false


## 执行卡牌效果
func _execute_card_effects(card_data: Dictionary) -> void:
	var effects = card_data.get("effects", [])
	for eff in effects:
		_execute_effect(eff, card_data)
	# 根据卡牌元素自动触发状态效果
	_apply_element_status(card_data)


## 获取当前仙剑层数
func _get_xianjian_count() -> int:
	var entry: Variant = player_statuses.get(XIANJIAN_STATUS_KEY, {})
	if entry is Dictionary:
		return int(entry.get("stacks", 0))
	return 0


## 增加仙剑层数并刷新 UI
func _add_xianjian(amount: int) -> void:
	var current: int = _get_xianjian_count()
	player_statuses[XIANJIAN_STATUS_KEY] = {"stacks": current + amount, "turns_left": -1}
	_update_xianjian_ui()
	_log("  [color=gold]⚔ 仙剑 +%d（当前 %d）[/color]" % [amount, _get_xianjian_count()])


## 仙剑 UI 显示（玩家血条上方金色剑形 + 数字）
func _update_xianjian_ui() -> void:
	if battle_area == null:
		return
	var xj_label: Label = battle_area.get_node_or_null("PlayerXianjianLabel")
	if xj_label == null:
		xj_label = Label.new()
		xj_label.name = "PlayerXianjianLabel"
		xj_label.add_theme_font_size_override("font_size", 20)
		xj_label.add_theme_color_override("font_color", Color(1, 0.85, 0.3))
		xj_label.add_theme_color_override("font_outline_color", Color.BLACK)
		xj_label.add_theme_constant_override("outline_size", 3)
		xj_label.z_index = 10
		xj_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
		battle_area.add_child(xj_label)
	if player_hp_bar != null:
		xj_label.global_position = Vector2(
			player_hp_bar.global_position.x,
			player_hp_bar.global_position.y - 32
		)
	var count: int = _get_xianjian_count()
	xj_label.text = "⚔ 仙剑 %d" % count
	xj_label.visible = count > 0


func _execute_effect(eff: Dictionary, source: Dictionary = {}) -> void:
	var kind = eff.get("kind", "")
	var amount = eff.get("amount", 0)
	var target = eff.get("target", "ENEMY")
	# 从卡牌element推断damage_type（用于命中特效颜色）
	var damage_type: String = eff.get("damage_type", "normal")
	if damage_type == "normal" and source.has("element"):
		var el: String = source.get("element", "none")
		if el in ["fire", "ice", "lightning"]:
			damage_type = el

	match kind:
		"ADD_XIANJIAN":
			if target == "SELF":
				_add_xianjian(amount)
		"ADD_XIANJIAN_PER_ATTACK":
			# 剑势如虹能力：本回合每次打出 ATTACK 牌后 +N 仙剑
			if target == "SELF":
				GameState.variables["xianjian_per_attack_this_turn"] = amount
				_log("  [color=gold]⚔ 剑势如虹：本回合每次攻击牌 +%d 仙剑[/color]" % amount)
		"DISCARD":
			if target == "SELF":
				var to_discard: int = min(amount, hand.size())
				for _i in range(to_discard):
					if hand.is_empty():
						break
					var idx: int = RNGService.randi_range(0, hand.size() - 1)
					var discarded_id: String = hand[idx]
					hand.remove_at(idx)
					discard_pile.append(discarded_id)
				_log("  弃 %d 张牌" % to_discard)
				call_deferred("_refresh_hand_ui")
		"BLOCK_CONDITIONAL":
			if target == "SELF":
				var cond: String = str(eff.get("condition", ""))
				var threshold: int = int(eff.get("threshold", 0))
				var triggered: bool = false
				if cond == "XIANJIAN_AT_LEAST":
					triggered = _get_xianjian_count() >= threshold
				if triggered:
					player_block += amount
					_log("  [color=blue]+%d 护盾（仙剑≥%d 条件满足）[/color]" % [amount, threshold])
					call_deferred("_update_ui")
		"DAMAGE_XIANJIAN_WITH_HAND_BONUS":
			if target == "ENEMY":
				# 万剑归宗终极：仙剑 + 手牌中「剑」类卡数 → 乘算
				var hand_bonus: int = 0
				var tag: String = str(eff.get("card_tag", "sword"))
				for card_id in hand:
					var cdata: Dictionary = ContentRegistry.get_card(card_id) if ContentRegistry.has_card(str(card_id)) else {}
					var tags: Array = cdata.get("tags", [])
					if tag in tags:
						hand_bonus += 1
				var xj_total: int = _get_xianjian_count() + hand_bonus
				var multiplier: int = max(1, xj_total)
				var eff_copy: Dictionary = eff.duplicate(true)
				eff_copy["kind"] = "DAMAGE"
				eff_copy["amount"] = amount * multiplier
				eff_copy.erase("multiply_by_xianjian")
				_log("  [color=gold]⚔ 万剑归宗！手牌剑 %d + 仙剑 %d = ×%d[/color]" % [hand_bonus, _get_xianjian_count(), multiplier])
				_execute_effect(eff_copy, source)
				return
		"SELF_DAMAGE":
			if target == "SELF":
				player_hp_battle -= amount
				_log("  [color=red]自损 %d HP[/color]" % amount)
				_show_damage_number(amount, "player", "normal")
				if player_hp_battle <= 0:
					player_hp_battle = 0
					_on_battle_defeat()
		"DAMAGE":
			if target == "ENEMY":
				_set_player_anim("attack")
				_player_attack_lunge()
				# 剑气在 lunge 0.05s 后触发（lunge 顶峰附近）—— 用 tween 延迟，避免改 _execute_effect 签名
				var delay_tw := create_tween()
				delay_tw.tween_interval(0.05)
				delay_tw.tween_callback(_play_slash_effect.bind(damage_type))
				var bonus: int = _get_attack_bonus()
				# 剑修流：攻击牌+2固定伤害
				if GameState.variables.has("school_sword_attack_bonus"):
					bonus += int(GameState.variables.get("school_sword_attack_bonus", 0))
				# 火球术：每次使用永久+1伤害（一局游戏内累积）
				var card_id: String = source.get("id", "")
				var fireball_permanent_bonus: int = 0
				if card_id == "fireball":
					fireball_permanent_bonus = GameState.variables.get("fireball_usage_bonus", 0)
				# 闪电功法伤害加成
				var lightning_bonus: int = 0
				if damage_type == "lightning":
					lightning_bonus = GameState.variables.get("lightning_damage_bonus", 0)
				# 蓄势(Stance)：同元素连击 — 第N张同元素攻击牌 +（N-1）伤害（被动叠层）
				var stance_bonus: int = _compute_stance_bonus(source)
				# 流派加成：同元素伤害 ×school_mult
				var school_mult: float = 1.0
				var src_element: String = source.get("element", "none")
				var player_school: String = str(GameState.variables.get("player_school", ""))
				if player_school != "" and src_element != "none" and src_element != "all":
					var school_el: String = str(GameState.variables.get("school_element", ""))
					if src_element == school_el:
						var mult_key: String = "school_" + player_school + "_damage_mult"
						school_mult = float(GameState.variables.get(mult_key, 1.0))
				# 玩家全局伤害倍率（来自奖励/献血，可叠加）
				var damage_mult: float = float(GameState.variables.get("player_damage_mult", 1.0))
				var base_amount: int = int((amount + bonus + fireball_permanent_bonus + lightning_bonus + stance_bonus) * damage_mult * school_mult)
				# 仙剑乘算（剑修流派核心）：multiply_by_xianjian=true 时改写为 amount × (仙剑/divisor)
				if eff.get("multiply_by_xianjian", false):
					var xj_divisor: int = int(eff.get("xianjian_divisor", 1))
					var xj_count: int = _get_xianjian_count()
					var xj_multiplier: int = max(1, int(xj_count / xj_divisor))
					base_amount = int(amount * xj_multiplier * damage_mult * school_mult)
					_log("  [color=gold]⚔ × 仙剑 %d（÷%d = ×%d）→ 基础 %d[/color]" % [xj_count, xj_divisor, xj_multiplier, base_amount])
				# 脆弱(vulnerable)：敌人受伤+50%
				var vuln_mult: float = 1.0
				if enemy_statuses.has("vulnerable"):
					vuln_mult = 1.5
				base_amount = int(base_amount * vuln_mult)
				# 破绽(Stagger) 三档增伤：普通×1 / 半破(50%+)×1.5 / 满破×2
				var stagger_tier: int = 0
				var stagger_mult: float = 1.0
				if enemy_is_staggered:
					stagger_tier = 2
					stagger_mult = 2.0
				elif enemy_stagger_max > 0 and enemy_stagger * 2 >= enemy_stagger_max:
					stagger_tier = 1
					stagger_mult = 1.5
				var total_amount: int = int(round(base_amount * stagger_mult))
				var actual: int = max(0, total_amount - enemy_block)
				enemy_block = max(0, enemy_block - total_amount)
				enemy_hp -= actual
				match stagger_tier:
					2: _log("  造成 [color=red]%d 伤害[/color] [color=gold]★破绽×2！★[/color]" % actual)
					1: _log("  造成 [color=yellow]%d 伤害[/color] [color=yellow]◆破绽×1.5[/color]" % actual)
					_: _log("  造成 [color=red]%d 伤害[/color]" % actual)
				if enemy_block > 0:
					_log("  [color=blue]破盾 %d[/color]" % (total_amount - actual))
				EventBus.damage_dealt.emit("enemy", actual, damage_type)
				# 根据伤害类型播放对应音效
				match damage_type:
					"fire":
						AudioManager.play_sfx("fireball")
					"lightning":
						AudioManager.play_sfx("lightning")
					_:
						AudioManager.play_sfx("slash")
				_show_damage_number(actual, "enemy", damage_type, stagger_tier)
				if actual > 0:
					AudioManager.play_sfx("enemy_hurt")
				# 命中视觉反馈延迟到剑气抵达敌人瞬间触发（~0.43s）
				# 剑气时序：delay 0.05 + 蓄势 0.10 + 突进 0.28 ≈ 0.43s
				var impact_tw := create_tween()
				impact_tw.tween_interval(0.43)
				impact_tw.tween_callback(_enemy_hit_impact.bind(damage_type, stagger_tier, actual))
				# 命中后累积破绽值（破绽状态持续到敌人回合开始，期间不再累积）
				_add_enemy_stagger(1)
				# 火球术使用后永久+1伤害（下次拿到该牌伤害更高）
				if card_id == "fireball":
					GameState.variables["fireball_usage_bonus"] = fireball_permanent_bonus + 1
					_log("  [color=orange]火球术威力增长！下次伤害+1[/color]")
		"BLOCK":
			if target == "SELF":
				_set_player_anim("defend")
				# 应用护盾倍率（精英奖励"防御护盾+30%"可叠加）
				var block_mult: float = float(GameState.variables.get("player_block_mult", 1.0))
				# BLOCK 成长加成：本战每打过一张防御卡 +1（封顶+3）
				var growth_bonus: int = min(block_growth_stacks, BLOCK_GROWTH_CAP)
				var block_gained: int = int(round((amount + growth_bonus) * block_mult))
				player_block += block_gained
				if growth_bonus > 0:
					_log("  获得 [color=blue]%d 护盾[/color] [color=gold](成长 +%d)[/color]" % [block_gained, growth_bonus])
				else:
					_log("  获得 [color=blue]%d 护盾[/color]" % block_gained)
				EventBus.block_gained.emit("player", block_gained)
				AudioManager.play_sfx("bell")
				_show_shield_effect()
				# 累加成长层数（封顶）
				block_growth_stacks = min(block_growth_stacks + 1, BLOCK_GROWTH_CAP)
		"DRAW":
			if target == "SELF":
				for _i in range(amount):
					_draw_card()
				if amount > 0:
					AudioManager.play_sfx("card_draw")
		"HEAL":
			if target == "SELF":
				player_hp_battle = min(player_max_hp_battle, player_hp_battle + amount)
				_log("  恢复 [color=green]%d HP[/color]" % amount)
				_show_damage_number(amount, "player", "heal")
		"ADD_MANA":
			if target == "SELF":
				current_mana += amount
				_log("  [color=cyan]+%d 真元[/color]" % amount)
		"ADD_MANA_NEXT_TURN":
			# 凝神（amount>0）：下回合 +真元 + 额外抽 2 牌
			# 金身诀（amount<0）：仅下回合扣真元，不抽牌
			if target == "SELF":
				pending_next_turn_mana += amount
				if amount > 0:
					pending_next_turn_draw += 2
					_log("  [color=cyan]下回合获得 +%d 真元，额外抽 2 张牌[/color]" % amount)
				else:
					_log("  [color=orange]下回合 %d 真元[/color]" % amount)
		"BREAK_BUFF":
			var buff_list: Array[String] = ["strength"]
			var removed_count: int = 0
			for buff_id in buff_list:
				if enemy_statuses.has(buff_id):
					var stacks = enemy_statuses[buff_id].get("stacks", 0)
					removed_count += stacks
					enemy_statuses.erase(buff_id)
					EventBus.status_removed.emit("ENEMY", buff_id)
			if removed_count > 0:
				_log("  [color=orange]破除敌人强化！消除 %d 层增益[/color]" % removed_count)
				AudioManager.play_sfx("attack_hit")
			else:
				_log("  [color=gray]敌人无强化效果[/color]")
		"APPLY_STATUS":
			var status_id = eff.get("status_id", "burn")
			var status_target = eff.get("target", "ENEMY")
			_apply_status(status_target, status_id, amount)
		"APPLY_DEBUFF":
			var debuff_id = eff.get("debuff_id", "")
			var debuff_target = eff.get("target", "ENEMY")
			if debuff_id != "":
				_apply_status(debuff_target, debuff_id, amount)
		"REMOVE_STATUS":
			var status_id = eff.get("status_id", "")
			var status_target = eff.get("target", "ENEMY")
			_remove_status(status_target, status_id)
		"DAMAGE_ALL":
			var bonus_all: int = _get_attack_bonus()
			var damage_mult_all: float = float(GameState.variables.get("player_damage_mult", 1.0))
			var total_all: int = int((amount + bonus_all) * damage_mult_all)
			var actual = max(0, total_all - enemy_block)
			enemy_block = max(0, enemy_block - total_all)
			enemy_hp -= actual
			_log("  造成 [color=red]%d 范围伤害[/color]" % actual)
		"CONDITIONAL_DAMAGE_BOOST":
			var condition_debuff: String = eff.get("condition_debuff", "")
			var condition: String = eff.get("condition", "")
			var extra_dmg: int = 0
			if condition == "ENEMY_HAS_DEBUFF" and enemy_statuses.has(condition_debuff):
				extra_dmg = amount
				_log("  [color=orange]条件满足！额外+%d伤害[/color]" % extra_dmg)
			if target == "ENEMY" and extra_dmg > 0:
				var bonus_cond: int = _get_attack_bonus()
				var total_cond: int = extra_dmg + bonus_cond
				var actual_cond: int = max(0, total_cond - enemy_block)
				enemy_block = max(0, enemy_block - total_cond)
				enemy_hp -= actual_cond
				_show_damage_number(actual_cond, "enemy", "fire")
		"REMOVE_BLOCK":
			if target == "ENEMY":
				enemy_block = 0
				_log("  [color=blue]移除敌人护盾[/color]")
		"PARRY":
			# 见切：本回合敌人攻击意图触发时，完全抵消伤害并反伤
			player_parry_active = true
			player_parry_damage = amount
			_log("  [color=yellow]◊ 见切！准备招架敌人攻击，反伤 %d ◊[/color]" % amount)
			AudioManager.play_sfx("shield_block")
		"ADD_STAGGER":
			# 破绽打击：直接累积敌人破绽值
			if target == "ENEMY":
				_add_enemy_stagger(amount)
				_log("  [color=orange]敌人破绽值 +%d[/color]" % amount)


## -- 元素触发状态效果（卡牌打出后自动根据element附加） --


func _apply_element_status(card_data: Dictionary) -> void:
	var element: String = card_data.get("element", "none")
	var card_type: String = card_data.get("type", "")
	# 只有攻击/突击类卡牌才触发元素状态效果
	if card_type != "ATTACK" and card_type != "ASSAULT":
		return
	match element:
		"fire":
			# 灼烧：2回合，每回合扣3点血
			_apply_status("ENEMY", "zhuoshao", 2)
			_log("  [color=orange]灼烧！敌人持续燃烧2回合[/color]")
			_show_hit_effect("sprite_fire")
		"ice":
			# 冰冻：冻结1回合不能行动
			_apply_status("ENEMY", "bingdong", 1)
			_log("  [color=cyan]冰冻！敌人冻结1回合[/color]")
			_show_hit_effect("sprite_ice")
		"lightning":
			# 触电：2回合，每回合扣2点血
			_apply_status("ENEMY", "chudian", 2)
			_log("  [color=yellow]触电！敌人持续触电2回合[/color]")
			_show_hit_effect("sprite_lightning")
	# 剑势如虹能力触发：本回合每次打出攻击牌后 +N 仙剑
	var per_attack_bonus: int = int(GameState.variables.get("xianjian_per_attack_this_turn", 0))
	if per_attack_bonus > 0:
		_add_xianjian(per_attack_bonus)


## -- 状态效果系统 --


func _apply_status(target: String, status_id: String, stacks: int) -> void:
	var status_dict: Dictionary
	if target == "ENEMY":
		status_dict = enemy_statuses
	elif target == "SELF":
		status_dict = player_statuses
	else:
		return

	if status_dict.has(status_id):
		status_dict[status_id]["stacks"] += stacks
		# 灼烧/触电叠加时重置持续回合为2
		if status_id in ["zhuoshao", "chudian"]:
			status_dict[status_id]["turns_left"] = 2
		# 冰冻叠加时延长冻结回合
		if status_id == "bingdong":
			status_dict[status_id]["turns_left"] = max(status_dict[status_id].get("turns_left", 1), stacks)
		# 脆弱/虚弱叠加时重置持续回合
		if status_id in ["vulnerable", "weak"]:
			status_dict[status_id]["turns_left"] = max(status_dict[status_id].get("turns_left", 0), 2)
	else:
		var turns_left: int = -1
		if status_id == "zhuoshao":
			turns_left = 2
		elif status_id == "chudian":
			turns_left = 2
		elif status_id == "bingdong":
			turns_left = 1
		elif status_id == "vulnerable":
			turns_left = 2
		elif status_id == "weak":
			turns_left = 2
		elif status_id == "thorns":
			turns_left = 1  # thorns 默认只持续1回合（除了法宝给的永久版）
		status_dict[status_id] = {"stacks": stacks, "turns_left": turns_left}

	EventBus.status_applied.emit(target, status_id, stacks)


func _remove_status(target: String, status_id: String) -> void:
	var status_dict: Dictionary = enemy_statuses if target == "ENEMY" else player_statuses
	status_dict.erase(status_id)
	EventBus.status_removed.emit(target, status_id)


func _process_player_statuses_start() -> void:
	var to_remove: Array[String] = []
	for status_id in player_statuses:
		var data = player_statuses[status_id]
		match status_id:
			"neishang":
				player_hp_battle -= 2
				_log("[color=purple]内伤发作 -2 HP[/color]")
				data["turns_left"] = data.get("turns_left", 0) - 1
				if data["turns_left"] == 0:
					to_remove.append(status_id)
			"vulnerable", "weak", "thorns":
				# 法宝给的 thorns 标记为 permanent，不衰减
				if data.get("permanent", false):
					continue
				data["turns_left"] = data.get("turns_left", 0) - 1
				if data["turns_left"] <= 0:
					to_remove.append(status_id)
	for s in to_remove:
		player_statuses.erase(s)
		EventBus.status_removed.emit("SELF", s)


func _process_enemy_statuses_start() -> void:
	var to_remove: Array[String] = []
	for status_id in enemy_statuses:
		var data = enemy_statuses[status_id]
		var dmg: int = 0
		match status_id:
			"burn":
				dmg = 2
			"zhuoshao":
				# 灼烧：第1层每回合2血，每多1层伤害+1（2层=3血,3层=4血...），持续2回合
				var zstacks: int = data.get("stacks", 1)
				dmg = 2 + max(0, zstacks - 1) + GameState.variables.get("burn_damage_bonus", 0)
				data["turns_left"] = data.get("turns_left", 2) - 1
				if data["turns_left"] <= 0:
					to_remove.append(status_id)
				_log("  [color=orange]灼烧发作(%d层) -%d血[/color]" % [zstacks, dmg])
				_show_hit_effect("sprite_fire")
			"chudian":
				# 触电：每回合扣2点血，持续2回合
				dmg = 2
				data["turns_left"] = data.get("turns_left", 2) - 1
				if data["turns_left"] <= 0:
					to_remove.append(status_id)
				_log("  [color=yellow]触电发作[/color]")
				_show_hit_effect("sprite_lightning")
			"poison":
				dmg = data["stacks"]
				data["stacks"] -= 1
				if data["stacks"] <= 0:
					to_remove.append(status_id)
			"vulnerable", "weak":
				data["turns_left"] = data.get("turns_left", 2) - 1
				if data["turns_left"] <= 0:
					to_remove.append(status_id)
		if dmg > 0:
			var actual = max(0, dmg - enemy_block)
			enemy_block = max(0, enemy_block - dmg)
			enemy_hp -= actual
			_log("  [color=orange]%s 造成 %d 伤害[/color]" % [status_id, actual])
	for s in to_remove:
		enemy_statuses.erase(s)
		EventBus.status_removed.emit("ENEMY", s)


## -- 灵宠效果 --


func _apply_spirit_passive() -> void:
	if GameState.spirit_id.is_empty():
		return
	var spirit = ContentRegistry.get_spirit(GameState.spirit_id)
	if spirit.is_empty():
		return
	for eff in spirit.get("passive_effects", []):
		_execute_effect(eff)


## -- 法宝被动 --


func _apply_relic_passives_on_turn_start() -> void:
	for relic_id in GameState.relics_equipped:
		var relic = ContentRegistry.get_relic(relic_id)
		if relic.is_empty():
			continue
		for eff in relic.get("passive_effects", []):
			var kind = eff.get("kind", "")
			if kind == "BLOCK" and eff.get("target", "") == "SELF":
				player_block += eff.get("amount", 0)
				_log("  [color=blue]%s 被动 +%d 护盾[/color]" % [relic.get("name", "法宝"), eff.get("amount", 0)])
			# 荆棘符：每回合刷新 thorns 状态（永久 3 反伤）
			elif kind == "THORNS":
				var amount: int = int(eff.get("amount", 0))
				if amount > 0:
					player_statuses["thorns"] = {"stacks": amount, "turns_left": 99, "permanent": true}
					_log("  [color=orange]%s 被动 反伤 %d[/color]" % [relic.get("name", "法宝"), amount])


## -- 攻击加成计算 --


func _get_attack_bonus() -> int:
	var bonus: int = 0
	for relic_id in GameState.relics_equipped:
		var relic = ContentRegistry.get_relic(relic_id)
		if relic:
			for eff in relic.get("passive_effects", []):
				if eff.get("kind") == "ATTACK_BONUS":
					bonus += eff.get("amount", 0)
	if player_statuses.has("strength"):
		bonus += player_statuses["strength"].get("stacks", 0)
	return bonus


## 蓄势(Stance)被动：同元素攻击牌连击 — 第N张+（N-1）伤害
## 不同元素或非攻击牌会打断连击。无 UI 累积条，纯被动叠层。
func _compute_stance_bonus(source: Dictionary) -> int:
	# 只对攻击牌生效
	if source.get("type", "") != "ATTACK":
		stance_last_element = ""
		stance_consecutive = 0
		return 0
	var el: String = source.get("element", "none")
	if el == "none" or el == "all":
		stance_last_element = ""
		stance_consecutive = 0
		return 0
	if el == stance_last_element:
		stance_consecutive += 1
	else:
		stance_last_element = el
		stance_consecutive = 1
	if stance_consecutive >= 2:
		var bonus: int = stance_consecutive - 1
		_log("  [color=yellow]◈ 同元素连击 %d — 伤害+%d ◈[/color]" % [stance_consecutive, bonus])
		return bonus
	return 0


## 给敌人累积破绽值；满了进入破绽状态（持续到敌人回合开始，期间所有命中×2）
func _add_enemy_stagger(amount: int) -> void:
	if enemy_is_staggered:
		return  # 破绽状态下不再累积
	var prev_stagger: int = enemy_stagger
	enemy_stagger += amount
	# 破绽条数值跳动反馈（金色 +N 飘字）
	if amount > 0 and not enemy_is_staggered:
		_show_stagger_pop(amount, prev_stagger, enemy_stagger_max)
	if enemy_stagger >= enemy_stagger_max and enemy_hp > 0:
		enemy_is_staggered = true
		enemy_stagger = 0
		_log("  [color=gold]★★ 敌人进入破绽状态！本回合所有伤害×2 ★★[/color]")
		AudioManager.play_sfx("attack_hit")
		_trigger_stagger_proc_fx()
	_update_stagger_ui()


## 破绽触发时的视觉爆发：敌人红色闪烁 + 轻微震屏
func _trigger_stagger_proc_fx() -> void:
	# 敌人精灵红闪
	if is_instance_valid(enemy_sprite):
		var prev_mod := enemy_sprite.modulate
		enemy_sprite.modulate = Color(1.6, 0.4, 0.4)
		var tw := create_tween()
		tw.tween_property(enemy_sprite, "modulate", prev_mod, 0.35).set_ease(Tween.EASE_OUT)
	# 破绽条脉冲
	var bar := battle_area.get_node_or_null("EnemyStaggerBar") as CanvasItem
	if bar:
		var prev_scale: Vector2 = bar.scale
		bar.scale = prev_scale * 1.3
		var tw2 := create_tween()
		tw2.tween_property(bar, "scale", prev_scale, 0.25).set_ease(Tween.EASE_OUT)
	# 整屏轻震
	_screen_shake(6.0, 0.18)


## 整屏震动：强度 px, 持续 秒
func _screen_shake(intensity: float, duration: float) -> void:
	var root := get_tree().root
	var vp := root.get_viewport() if root else null
	var canvas := vp.get_final_transform() if vp else Transform2D.IDENTITY
	# 简化：直接抖 battle_area
	if not is_instance_valid(battle_area):
		return
	var orig := battle_area.position
	var tw := create_tween()
	var steps: int = max(2, int(duration / 0.03))
	for i in range(steps):
		var angle := randf() * TAU
		var decay := 1.0 - float(i) / float(steps)
		var offs := Vector2(cos(angle), sin(angle)) * intensity * decay
		tw.tween_property(battle_area, "position", orig + offs, 0.03)
	tw.tween_property(battle_area, "position", orig, 0.03)


var _hit_stopping: bool = false
var _battle_concluding: bool = false  # 防止 victory 重复触发慢镜头
var _player_hurting: bool = false     # 防止受击反馈叠加
## 命中顿帧：瞬间把 Engine.time_scale 压到极低，duration 秒（真实时间）后恢复。
## 重击、破绽、击杀等关键时刻调用，极大增强打击感。
func _hit_stop(duration: float) -> void:
	if _hit_stopping:
		return
	_hit_stopping = true
	Engine.time_scale = 0.05
	await get_tree().create_timer(duration, true, false, true)  # ignore_time_scale=true
	Engine.time_scale = 1.0
	_hit_stopping = false


## 击杀慢镜头：time_scale 压到 0.35，duration 秒后恢复。
func _kill_slow_mo(duration: float) -> void:
	Engine.time_scale = 0.35
	await get_tree().create_timer(duration, true, false, true)
	Engine.time_scale = 1.0


## 主角攻击前冲：向敌人方向 lunge 55px 再回位（参考 _player_hurt_fx 反向）
func _player_attack_lunge() -> void:
	if not is_instance_valid(player_sprite):
		return
	# 杀掉进行中的 lunge tween，避免叠加
	if player_sprite.has_meta("lunge_tween"):
		var old: Variant = player_sprite.get_meta("lunge_tween")
		if old is Tween and old.is_valid():
			(old as Tween).kill()
		player_sprite.remove_meta("lunge_tween")
	# 强制回到 home X，避免上次未完成的 lunge 漂移
	player_sprite.position.x = _player_home_pos.x
	var lunge_dist: float = 55.0  # 朝敌人方向（右）冲 55px
	var tw := create_tween()
	player_sprite.set_meta("lunge_tween", tw)
	# 前 0.10s 冲过去（快速、果断）
	tw.tween_property(player_sprite, "position:x", _player_home_pos.x + lunge_dist, 0.10) \
		.set_ease(Tween.EASE_OUT)
	# 后 0.24s 回到原位（缓动，自然回落）
	tw.tween_property(player_sprite, "position:x", _player_home_pos.x, 0.24) \
		.set_ease(Tween.EASE_IN_OUT).set_trans(Tween.TRANS_SINE)


## 剑气出牌特效：从主角发出，向敌人方向突进并穿透
## 三阶段：蓄势(0.08s) → 突进(0.10s) → 穿透消散(0.12s)，总 0.30s
## 贴图原图方向是 右上→左下，代码用 flip_h=true 翻成 左下→右上（玩家→敌人）
func _play_slash_effect(damage_type: String) -> void:
	if not is_instance_valid(player_sprite) or not is_instance_valid(enemy_sprite):
		return
	var key: String = damage_type if _slash_textures.has(damage_type) else "normal"
	var tex: Texture2D = _slash_textures.get(key)
	if tex == null:
		return

	var from_pos: Vector2 = player_sprite.global_position
	var to_pos: Vector2 = enemy_sprite.global_position
	# 略微抬高起点到胸口/头顶，落点瞄准敌人躯干
	from_pos.y -= 20.0
	to_pos.y -= 10.0
	# 穿透落点：越过敌人 40px
	var through_pos: Vector2 = to_pos + Vector2(40.0, -8.0)

	var slash := Sprite2D.new()
	slash.texture = tex
	slash.global_position = from_pos
	slash.flip_h = true  # 原图方向为右→左，翻转一次变为左→右（主角→敌人方向）
	slash.modulate = Color(1.0, 1.0, 1.0, 0.0)
	slash.scale = Vector2(0.35, 0.35)
	slash.z_index = 95  # 在 fx_layer(100) 之下，但高于角色精灵
	fx_layer.add_child(slash)

	# 第一阶段：蓄势（0-0.10s）——原地出现 + 微反向回抽
	var tw := create_tween()
	tw.tween_property(slash, "modulate:a", 1.0, 0.06).set_ease(Tween.EASE_OUT)
	tw.parallel().tween_property(slash, "scale", Vector2(0.45, 0.45), 0.10).set_ease(Tween.EASE_OUT)

	# 第二阶段：突进到敌人（0.10-0.38s）——较慢平移 + scale.x 拉伸产生速度感
	tw.tween_property(slash, "global_position", to_pos, 0.28) \
		.set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
	tw.parallel().tween_property(slash, "scale", Vector2(0.6, 0.45), 0.28) \
		.set_ease(Tween.EASE_OUT)

	# 第三阶段：穿透 + 消散（0.38-0.54s）——越过敌人 + 淡出 + scale 回收
	tw.tween_property(slash, "global_position", through_pos, 0.16) \
		.set_ease(Tween.EASE_IN)
	tw.parallel().tween_property(slash, "scale", Vector2(0.5, 0.4), 0.16) \
		.set_ease(Tween.EASE_IN)
	tw.parallel().tween_property(slash, "modulate:a", 0.0, 0.16) \
		.set_ease(Tween.EASE_IN)
	tw.tween_callback(slash.queue_free)


## 主角受击反馈：红闪 + 击退 + HP条染色 + 局部震屏
func _player_hurt_fx(damage: int) -> void:
	if damage <= 0 or not is_instance_valid(player_sprite):
		return
	# 红闪 modulate
	var prev_mod: Color = player_sprite.modulate
	player_sprite.modulate = Color(1.8, 0.45, 0.45)
	# 击退：基于 home 基准向左 N px（再回位），避免与 lunge 互相漂移
	var knockback: float = 22.0 if damage >= 8 else 14.0
	# 杀掉进行中的 lunge tween
	if player_sprite.has_meta("lunge_tween"):
		var old_lunge: Variant = player_sprite.get_meta("lunge_tween")
		if old_lunge is Tween and old_lunge.is_valid():
			(old_lunge as Tween).kill()
		player_sprite.remove_meta("lunge_tween")
	player_sprite.position.x = _player_home_pos.x
	var tw := create_tween()
	tw.tween_property(player_sprite, "modulate", prev_mod, 0.35).set_ease(Tween.EASE_OUT)
	# 位置：单独 tween 做往返
	var tw_pos := create_tween()
	tw_pos.tween_property(player_sprite, "position:x", _player_home_pos.x - knockback, 0.07).set_ease(Tween.EASE_OUT)
	tw_pos.tween_property(player_sprite, "position:x", _player_home_pos.x, 0.20).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_SINE)
	# HP 条闪红
	if is_instance_valid(player_hp_bar):
		var hp_prev: Color = player_hp_bar.modulate
		player_hp_bar.modulate = Color(1.7, 0.4, 0.4)
		var tw2 := create_tween()
		tw2.tween_property(player_hp_bar, "modulate", hp_prev, 0.5).set_ease(Tween.EASE_OUT)
	# 受击局部震屏（整体震，但强度弱于命中敌人）
	if damage >= 10:
		_screen_shake(6.0, 0.20)
		_hit_stop(0.06)
	elif damage >= 5:
		_screen_shake(3.5, 0.14)


## 敌人受击反馈：红闪 + 按 stagger_tier 拉伸击退 + 回位
## tier 0（普通命中）：退 14px；tier 1（半破×1.5）：退 24px；tier 2（满破×2）：退 38px
func _enemy_hurt_fx(stagger_tier: int) -> void:
	if not is_instance_valid(enemy_sprite):
		return
	# 红闪 modulate（tier 越高越红）
	var red_intensity: float = 0.5 + float(stagger_tier) * 0.35  # 0.5 / 0.85 / 1.2
	var prev_mod: Color = enemy_sprite.modulate
	enemy_sprite.modulate = Color(1.0 + red_intensity * 0.6, 0.45 - red_intensity * 0.1, 0.45 - red_intensity * 0.1)
	# 击退距离：按破绽档位递增（玩家在左、敌人在右，击退 = 向右移动）
	var knockback: float = 14.0
	match stagger_tier:
		1: knockback = 24.0
		2: knockback = 38.0
		_: knockback = 14.0
	# 杀掉进行中的 enemy knockback tween
	if enemy_sprite.has_meta("knockback_tween"):
		var old: Variant = enemy_sprite.get_meta("knockback_tween")
		if old is Tween and old.is_valid():
			(old as Tween).kill()
		enemy_sprite.remove_meta("knockback_tween")
	enemy_sprite.position.x = _enemy_home_pos.x
	# 红闪 tween
	var tw_mod := create_tween()
	tw_mod.tween_property(enemy_sprite, "modulate", prev_mod, 0.35).set_ease(Tween.EASE_OUT)
	# 击退往返 tween
	var tw_pos := create_tween()
	enemy_sprite.set_meta("knockback_tween", tw_pos)
	tw_pos.tween_property(enemy_sprite, "position:x", _enemy_home_pos.x + knockback, 0.08) \
		.set_ease(Tween.EASE_OUT)
	tw_pos.tween_property(enemy_sprite, "position:x", _enemy_home_pos.x, 0.24) \
		.set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_SINE)


## 剑气命中敌人瞬间的综合视觉反馈（延迟触发）：hit effect + 红闪击退 + 震屏顿帧
func _enemy_hit_impact(damage_type: String, stagger_tier: int, damage: int) -> void:
	if not is_instance_valid(enemy_sprite):
		return
	_show_hit_effect(damage_type)
	_enemy_hurt_fx(stagger_tier)
	# 震屏 + 顿帧：按破绽档位递增（tier 2 最强）
	match stagger_tier:
		2:
			_screen_shake(9.0, 0.24)
			_hit_stop(0.10)
		1:
			_screen_shake(5.0, 0.16)
			_hit_stop(0.05)
		_:
			if damage >= 15:
				_screen_shake(6.0, 0.18)
			elif damage >= 8:
				_screen_shake(3.0, 0.12)


## 破绽条上方 +N 飘字（金色）
func _show_stagger_pop(amount: int, prev: int, mx: int) -> void:
	var bar := battle_area.get_node_or_null("EnemyStaggerBar")
	if bar == null:
		return
	var pop := Label.new()
	pop.text = "+%d" % amount
	pop.add_theme_font_size_override("font_size", 16)
	pop.add_theme_color_override("font_color", Color(1.0, 0.85, 0.3))
	pop.add_theme_color_override("font_outline_color", Color.BLACK)
	pop.add_theme_constant_override("outline_size", 3)
	pop.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	# 放在破绽条上方
	var bar_global: Vector2 = bar.global_position
	pop.global_position = bar_global + Vector2(bar.size.x * 0.5 - 12, -22)
	pop.z_index = 200
	battle_area.add_child(pop)
	var tw := create_tween()
	tw.tween_property(pop, "global_position:y", pop.global_position.y - 24, 0.5).set_ease(Tween.EASE_OUT)
	tw.parallel().tween_property(pop, "modulate:a", 0.0, 0.5)
	tw.tween_callback(pop.queue_free)


## 更新破绽UI（在_enemy_stagger_bar上）
func _update_stagger_ui() -> void:
	if not is_instance_valid(enemy_hp_bar):
		return
	var bar := battle_area.get_node_or_null("EnemyStaggerBar")
	if bar == null:
		return
	var fill_style := bar.get_theme_stylebox("fill") as StyleBoxFlat
	if enemy_is_staggered:
		bar.value = bar.max_value
		bar.modulate = Color(1.0, 0.35, 0.35)
		(bar.get_child(0) as Label).text = "★ 破绽 ×2 ★"
		# 破绽状态：边框变红 + 发光
		if fill_style:
			fill_style.bg_color = Color(1.0, 0.4, 0.3)
			fill_style.shadow_color = Color(1.0, 0.2, 0.2, 0.9)
			fill_style.shadow_size = 12
		# 持续脉冲
		if not bar.has_meta("pulse_tween"):
			var pt := create_tween().set_loops()
			pt.tween_property(bar, "scale", Vector2(1.05, 1.08), 0.35).set_ease(Tween.EASE_IN_OUT)
			pt.tween_property(bar, "scale", Vector2(1.0, 1.0), 0.35).set_ease(Tween.EASE_IN_OUT)
			bar.set_meta("pulse_tween", pt)
	elif enemy_stagger_max > 0:
		bar.value = enemy_stagger
		# 半破50%+：金光更盛（与伤害黄字档同步）
		if enemy_stagger * 2 >= enemy_stagger_max:
			bar.modulate = Color(1.2, 0.95, 0.5)
			if fill_style:
				fill_style.bg_color = Color(1.0, 0.85, 0.3)
				fill_style.shadow_color = Color(1.0, 0.7, 0.2, 0.8)
				fill_style.shadow_size = 10
		else:
			bar.modulate = Color(1.0, 0.85, 0.3)
			if fill_style:
				fill_style.bg_color = Color(1.0, 0.78, 0.28)
				fill_style.shadow_color = Color(1.0, 0.65, 0.2, 0.5)
				fill_style.shadow_size = 6
		(bar.get_child(0) as Label).text = "韧性 %d/%d" % [enemy_stagger, enemy_stagger_max]
		# 清除脉冲 tween
		if bar.has_meta("pulse_tween"):
			var pt: Tween = bar.get_meta("pulse_tween")
			if pt:
				pt.kill()
			bar.remove_meta("pulse_tween")
			bar.scale = Vector2(1.0, 1.0)
	else:
		bar.value = 0
		(bar.get_child(0) as Label).text = ""


## -- 敌人回合 --


func _on_end_turn() -> void:
	if not is_player_turn:
		return
	# 回合结束：清零「剑势如虹」单回合能力
	GameState.variables.erase("xianjian_per_attack_this_turn")
	is_player_turn = false
	end_turn_btn.disabled = true
	elixir_btn.disabled = true
	AudioManager.play_sfx("end_turn")

	for card_id in hand:
		discard_pile.append(card_id)
	hand.clear()
	for card_node in card_ui_nodes:
		card_node.queue_free()
	card_ui_nodes.clear()
	_clear_active_skill_buttons()

	_start_enemy_turn()


func _start_enemy_turn() -> void:
	_log("[color=red]--- 回合 %d (敌人) ---[/color]" % battle_turn)
	# 敌人回合：手牌全部不可打出（置灰）
	call_deferred("_refresh_card_playability")

	# 敌人回合开始：若玩家未在上一回合利用破绽，破绽状态解除
	if enemy_is_staggered:
		enemy_is_staggered = false
		enemy_stagger = 0
		_update_stagger_ui()

	# 敌人增强已改为"地图节点通过时"触发（见 start_battle），回合内不再增长

	_process_enemy_statuses_start()
	enemy_block = 0

	# 重要：灼烧/触电等debuff扣血后必须先同步血条再判断死亡
	enemy_hp = max(0, enemy_hp)
	_update_ui()

	if enemy_hp <= 0:
		_on_battle_victory()
		return

	# 冰冻检查：冻结时敌人无法行动
	if enemy_statuses.has("bingdong"):
		var bd_data = enemy_statuses["bingdong"]
		bd_data["turns_left"] = bd_data.get("turns_left", 1) - 1
		_log("  [color=cyan]敌人冰冻，无法行动！[/color]")
		_show_hit_effect("sprite_ice")
		if bd_data.get("turns_left", 0) <= 0:
			enemy_statuses.erase("bingdong")
			EventBus.status_removed.emit("ENEMY", "bingdong")
			_log("  [color=cyan]冰冻解除[/color]")
		# 冰冻回合跳过，直接进入下一回合
		_start_player_turn()
		return

	# 如果突击已打断，执行弱攻击代替效果意图
	if _assault_interrupted:
		_log("  [color=orange]敌人效果被突击打断，只能弱攻击[/color]")
	_execute_enemy_intent()

	_update_ui()

	if player_hp_battle <= 0:
		_on_battle_defeat()
		return

	if is_instance_valid(self):
		await get_tree().create_timer(0.5).timeout
		if is_instance_valid(self):
			_start_player_turn()


func _pick_enemy_intent() -> void:
	if enemy_intents.is_empty():
		current_intent = {"kind": "ATTACK", "amount": 5, "display": "攻击 5"}
		return

	match enemy_ai_type:
		"aggressive":
			intent_index = intent_index % enemy_intents.size()
		"defensive":
			intent_index = intent_index % enemy_intents.size()
		"boss":
			if enemy_hp < enemy_max_hp * 0.5 and intent_index < int(enemy_intents.size() / 2):
				intent_index = int(enemy_intents.size() / 2)
			else:
				intent_index = intent_index % enemy_intents.size()
		_:
			intent_index = intent_index % enemy_intents.size()

	if intent_index < enemy_intents.size():
		current_intent = enemy_intents[intent_index]
	else:
		current_intent = enemy_intents[0]

	intent_index = (intent_index + 1) % enemy_intents.size()


## 处理意图附加的状态效果（effects 字段），敌人攻击/防御时都会调用
func _apply_intent_side_effects(intent: Dictionary) -> void:
	var effects = intent.get("effects", [])
	if effects == null or effects.is_empty():
		return
	for eff in effects:
		var eff_kind: String = eff.get("kind", "")
		if eff_kind != "APPLY_STATUS":
			continue
		var status_id: String = eff.get("status_id", "")
		var status_amount: int = int(eff.get("amount", 0))
		var status_target: String = eff.get("target", "PLAYER")
		if status_id == "" or status_amount <= 0:
			continue
		# 注意：ENEMY 这里指"敌人自己"（如自燃 burn 是给敌人自己的 debuff）
		_apply_status(status_target, status_id, status_amount)


## 触发荆棘反伤：玩家受到攻击时，反弹 N 伤害给敌人
func _trigger_thorns(amount: int) -> void:
	if amount <= 0 or enemy_hp <= 0:
		return
	enemy_hp -= amount
	_log("  [color=orange]荆棘反伤 %d！[/color]" % amount)
	EventBus.damage_dealt.emit("enemy", amount, "fire")
	_show_hit_effect("fire")
	_show_damage_number(amount, "enemy", "fire")
	_add_enemy_stagger(1)


func _execute_enemy_intent() -> void:
	var kind = current_intent.get("kind", "ATTACK")
	var amount = current_intent.get("amount", 0)

	match kind:
		"ATTACK":
			# 招架(Parry)：见切激活时，抵消全部伤害并反伤
			if player_parry_active:
				_set_player_anim("defend", 1.0)
				enemy_hp -= player_parry_damage
				_log("[color=yellow]◊ 见切成功！完全招架，反伤 %d ◊[/color]" % player_parry_damage)
				EventBus.damage_dealt.emit("enemy", player_parry_damage, "normal")
				_show_hit_effect("slash")
				_show_damage_number(player_parry_damage, "enemy", "normal")
				AudioManager.play_sfx("shield_block")
				AudioManager.play_sfx("slash")
				player_parry_active = false
				player_parry_damage = 0
				_add_enemy_stagger(2)  # 招架反伤也累积破绽
				return
			# 敌人攻击玩家时，如果玩家有护盾则播放防御动画
			if player_block > 0:
				_set_player_anim("defend", 0.8)
			else:
				_set_player_anim("idle")
			var enemy_str: int = 0
			if enemy_statuses.has("strength"):
				enemy_str = enemy_statuses["strength"].get("stacks", 0)
			var total_dmg: int = amount + enemy_str
			total_dmg = _apply_first_hit_reduce(total_dmg)
			# 玩家虚弱(weak)：受到的攻击伤害+25%
			if player_statuses.has("weak"):
				total_dmg = int(total_dmg * 1.25)
			var actual = max(0, total_dmg - player_block)
			player_block = max(0, player_block - total_dmg)
			actual = _cap_incoming_damage(actual)
			player_hp_battle -= actual
			_log("%s [color=red]攻击 %d 伤害[/color]" % [enemy_data.get("name", "敌人"), actual])
			if player_block > 0 and actual == 0:
				_log("[color=blue]护盾吸收了全部伤害[/color]")
			EventBus.damage_dealt.emit("player", actual, "normal")
			AudioManager.play_sfx("hit")
			if actual > 0:
				AudioManager.play_sfx("player_hurt")
			_show_damage_flash()
			_show_damage_number(actual, "player", "normal")
			_player_hurt_fx(actual)
			# 攻击意图附加的状态效果（如虚弱、脆弱）
			_apply_intent_side_effects(current_intent)
			# 荆棘反伤：玩家有 thorns 状态时，敌人每次命中反弹伤害
			if actual > 0 and player_statuses.has("thorns"):
				_trigger_thorns(player_statuses["thorns"].get("stacks", 0))
		"DEFEND":
			enemy_block += amount
			_log("%s [color=blue]防御 +%d 护盾[/color]" % [enemy_data.get("name", "敌人"), amount])
			EventBus.block_gained.emit("enemy", amount)
			AudioManager.play_sfx("shield_block")
			_apply_intent_side_effects(current_intent)
		"BUFF":
			_apply_status("ENEMY", "strength", amount)
			_log("%s [color=yellow]强化 +%d 力量[/color]" % [enemy_data.get("name", "敌人"), amount])
		"CAST":
			# 招架对法术同样生效
			if player_parry_active:
				_set_player_anim("defend", 1.0)
				enemy_hp -= player_parry_damage
				_log("[color=yellow]◊ 见切成功！化解施法，反伤 %d ◊[/color]" % player_parry_damage)
				EventBus.damage_dealt.emit("enemy", player_parry_damage, "normal")
				_show_hit_effect("slash")
				_show_damage_number(player_parry_damage, "enemy", "normal")
				AudioManager.play_sfx("shield_block")
				AudioManager.play_sfx("slash")
				player_parry_active = false
				player_parry_damage = 0
				_add_enemy_stagger(2)
				return
			if player_block > 0:
				_set_player_anim("defend", 0.8)
			else:
				_set_player_anim("idle")
			var enemy_str_cast: int = 0
			if enemy_statuses.has("strength"):
				enemy_str_cast = enemy_statuses["strength"].get("stacks", 0)
			var total_cast: int = amount + enemy_str_cast
			total_cast = _apply_first_hit_reduce(total_cast)
			# 玩家虚弱时法术伤害也+25%
			if player_statuses.has("weak"):
				total_cast = int(total_cast * 1.25)
			var actual = max(0, total_cast - player_block)
			player_block = max(0, player_block - total_cast)
			actual = _cap_incoming_damage(actual)
			player_hp_battle -= actual
			_log("%s 施法造成 [color=purple]%d 伤害[/color]" % [enemy_data.get("name", "敌人"), actual])
			AudioManager.play_sfx("hit")
			if actual > 0:
				AudioManager.play_sfx("player_hurt")
			_show_damage_flash()
			_show_damage_number(actual, "player", "normal")
			_player_hurt_fx(actual)
			_apply_intent_side_effects(current_intent)
			# 法术命中也触发荆棘
			if actual > 0 and player_statuses.has("thorns"):
				_trigger_thorns(player_statuses["thorns"].get("stacks", 0))
		"UNKNOWN":
			_log("%s 的意图不明..." % enemy_data.get("name", "敌人"))
			if RNGService.chance(0.3):
				var total_unk: int = amount
				if enemy_statuses.has("strength"):
					total_unk += enemy_statuses["strength"].get("stacks", 0)
				total_unk = _apply_first_hit_reduce(total_unk)
				var actual = max(0, total_unk - player_block)
				player_block = max(0, player_block - total_unk)
				actual = _cap_incoming_damage(actual)
				player_hp_battle -= actual
				_log("%s 突然[color=red]攻击 %d 伤害[/color]" % [enemy_data.get("name", "敌人"), actual])


## -- 战斗结算 --


func _on_battle_victory() -> void:
	if _battle_concluding:
		return
	_battle_concluding = true
	is_player_turn = false
	end_turn_btn.disabled = true
	player_sprite.play("idle")  # 胜利保持常态
	# 复位scale：若最后一击是attack(1.476)，tween还在等0.6s还原，这里立即归位避免"变大又变小"
	player_sprite.scale = Vector2(0.8, 0.8)
	# 击杀慢镜头：time_scale 压到 0.35 持续 450ms，再进入结算界面
	await _kill_slow_mo(0.45)
	_log("[color=gold]★ 战斗胜利！★[/color]")
	EventBus.battle_ended.emit(true, enemy_id)
	AudioManager.play_sfx("victory")

	var drops_data = enemy_data.get("drops", {})
	var lingqi_gained = drops_data.get("lingqi", 0)

	GameState.total_battles += 1
	GameState.lingqi += lingqi_gained

	# 经验奖励：按敌人类型
	var enemy_tags: Array = enemy_data.get("tags", [])
	var exp_gained: int = 5
	if enemy_tags.has("boss"):
		exp_gained = 50
	elif enemy_tags.has("elite"):
		exp_gained = 15
	var levels_gained: int = GameState.add_exp(exp_gained)
	# 升级后同步战斗内最大生命与当前生命
	if levels_gained > 0:
		player_max_hp_battle = GameState.max_hp
		player_hp_battle = min(player_max_hp_battle, player_hp_battle + 5 * levels_gained)

	var heal_amount = min(5, player_max_hp_battle - player_hp_battle)
	player_hp_battle += heal_amount
	GameState.hp = player_hp_battle

	for tech_data in GameState.techniques:
		tech_data["battles_since_last_bt"] = tech_data.get("battles_since_last_bt", 0) + 1

	SaveService.save_game()

	result_title.text = "⚔ 战斗胜利！"
	result_title.add_theme_color_override("font_color", Color(1, 0.85, 0.2))
	# RichTextLabel 用 default_color 设置默认文字颜色（font_color 在 RichTextLabel 上无效）
	result_details.add_theme_color_override("default_color", Color(0.94, 0.90, 0.80, 1))
	var details = "获得灵气: +%d\n经验值: +%d%s\n恢复HP: +%d\n" % [lingqi_gained, exp_gained, (" [color=gold]★ 升级 Lv.%d！[/color]" % GameState.player_level if levels_gained > 0 else ""), heal_amount]

	var dropped_cards: Array = drops_data.get("cards", [])
	var dropped_relics: Array = drops_data.get("relics", [])
	var dropped_elixirs: Array = drops_data.get("elixirs", [])
	if dropped_cards.is_empty() and dropped_relics.is_empty() and dropped_elixirs.is_empty():
		details += "无额外掉落"
	else:
		for card_drop in dropped_cards:
			var card_id_str: String = ""
			if card_drop is String:
				card_id_str = card_drop
			elif card_drop is Dictionary:
				card_id_str = card_drop.get("id", "")
			var card_info: Dictionary = ContentRegistry.get_card(card_id_str)
			details += "获得卡牌: %s\n" % card_info.get("name", card_id_str)
			GameState.add_card_to_deck(card_id_str)
		for relic_drop in dropped_relics:
			if relic_drop is String:
				details += "获得法宝: %s\n" % ContentRegistry.get_relic(relic_drop).get("name", relic_drop)
				# 存入owned_relics，可在地图法宝界面装备
				var owned: Array = GameState.variables.get("owned_relics", [])
				if relic_drop not in owned:
					owned.append(relic_drop)
				GameState.variables["owned_relics"] = owned
		for elixir_drop in dropped_elixirs:
			if elixir_drop is String:
				GameState.add_elixir(elixir_drop)
				details += "获得灵药: %s\n" % ContentRegistry.get_elixir(elixir_drop).get("name", elixir_drop)

	result_details.text = details
	result_panel.visible = true
	SaveService.save_game()


func _on_battle_defeat() -> void:
	if _battle_concluding:
		return
	_battle_concluding = true
	is_player_turn = false
	end_turn_btn.disabled = true
	player_sprite.play("idle")  # 失败保持常态
	player_sprite.scale = Vector2(0.8, 0.8)  # 同步复位scale，避免残影
	_log("[color=red]✖ 战斗失败！✖[/color]")
	EventBus.battle_ended.emit(false, enemy_id)
	AudioManager.play_sfx("defeat")

	# 取消逃跑机制：战斗失败直接死亡
	result_title.text = "☠ 战斗失败！"
	result_title.add_theme_color_override("font_color", Color(1, 0.3, 0.3))
	# 失败详情：RichTextLabel 用 default_color 把整段染红
	result_details.add_theme_color_override("default_color", Color(1, 0.4, 0.4))
	var details = "彻底陨落！此生至此。\n\n道阻且长，重头再来。"
	result_details.text = details
	GameState.is_dead = true
	SaveService.delete_save()
	continue_btn.text = "重新开始"
	result_panel.visible = true


func _on_continue() -> void:
	# 离开战斗场景，停止战斗BGM（避免在封面/地图/奖励页继续播放）
	AudioManager.stop_bgm()
	# 彻底死亡 → 直接返回游戏封面重新开始
	if GameState.is_dead:
		GameState.reset()
		get_tree().change_scene_to_file("res://scenes/BootScene.tscn")
		return
	if current_battle_node_type == "BOSS":
		# Boss 通关：若 post_boss 剧情未播放过则先播剧情；之后统一走「推进下一境界」
		if ContentRegistry.events.has("post_boss"):
			var played = GameState.variables.get("played_events", [])
			if "post_boss" not in played:
				GameState.variables["force_story_event"] = "post_boss"
				get_tree().change_scene_to_file("res://scenes/StoryScene.tscn")
				return
		# 剧情已播放过，直接推进下一境界（保留等级/法宝/牌组）
		if GameState.advance_to_next_realm():
			SaveService.save_game()
			get_tree().change_scene_to_file("res://scenes/WorldMapScene.tscn")
			return
		# 已是最终境界：返回封面
		GameState.reset()
		SaveService.delete_save()
		get_tree().change_scene_to_file("res://scenes/BootScene.tscn")
		return

	# 正常流程：保存并进入下一个场景
	SaveService.save_game()
	# 精英怪胜利后，进入奖励页面
	if current_battle_node_type == "ELITE":
		GameState.variables["reward_source"] = "elite"
		get_tree().change_scene_to_file("res://scenes/RewardScene.tscn")
		return
	var story_evt = _find_progress_story_event()
	if not story_evt.is_empty():
		GameState.variables["force_story_event"] = story_evt
		get_tree().change_scene_to_file("res://scenes/StoryScene.tscn")
		return
	get_tree().change_scene_to_file("res://scenes/WorldMapScene.tscn")


func _find_progress_story_event() -> String:
	var battles = GameState.total_battles
	var played = GameState.variables.get("played_events", [])
	for eid in ContentRegistry.events:
		if eid == "intro" or eid == "pre_breakthrough":
			continue
		var evt = ContentRegistry.events[eid]
		if evt.get("repeatable", false) == false and eid in played:
			continue
		for trigger in evt.get("triggers", []):
			if trigger.get("type") == "PROGRESS" and battles >= trigger.get("progress", 0):
				if _check_event_conditions(evt):
					return eid
	return ""


func _check_event_conditions(event: Dictionary) -> bool:
	var conditions = event.get("conditions", [])
	if conditions.is_empty():
		return true
	for cond in conditions:
		match cond.get("kind", ""):
			"VAR_EQ":
				var key = cond.get("key", "")
				var value = cond.get("value", null)
				if GameState.variables.get(key, null) != value:
					return false
			"VAR_NEQ":
				var key2 = cond.get("key", "")
				var value2 = cond.get("value", null)
				if GameState.variables.get(key2, null) == value2:
					return false
	return true


## -- UI更新 --


## 更新敌人意图指示器：玩家回合显示当前意图，敌人回合/无意图时隐藏
## 数值已包含敌人力量加成、玩家虚弱增伤（所见即所受）
func _update_intent_ui() -> void:
	if not is_instance_valid(enemy_intent_panel):
		return
	# 敌人回合执行中 / 战斗结束 / 尚无意图 → 隐藏
	if not is_player_turn or current_intent.is_empty() or _battle_concluding:
		enemy_intent_panel.visible = false
		return

	enemy_intent_panel.visible = true
	var kind: String = current_intent.get("kind", "ATTACK")
	var cfg: Dictionary = INTENT_ICON_CONFIG.get(kind, INTENT_ICON_CONFIG["UNKNOWN"])
	var icon_color: Color = cfg.get("color", Color.WHITE)
	var icon_path: String = cfg.get("path", "")

	# 加载意图纹理图标（自带暗紫底+金边）
	if icon_path != "":
		var icon_tex: Texture2D = load(icon_path) as Texture2D
		if icon_tex:
			enemy_intent_icon.texture = icon_tex
		else:
			enemy_intent_icon.texture = null
	else:
		enemy_intent_icon.texture = null

	# 计算显示数值（与 _execute_enemy_intent 里的最终伤害保持一致）
	var display_amount: String = ""
	if kind == "ATTACK" or kind == "CAST":
		var dmg: int = int(current_intent.get("amount", 0))
		if enemy_statuses.has("strength"):
			dmg += int(enemy_statuses["strength"].get("stacks", 0))
		# 玩家虚弱：受伤 +25%（与执行端一致）
		if player_statuses.has("weak"):
			dmg = int(dmg * 1.25)
		display_amount = "%d" % dmg
	elif kind == "DEFEND":
		display_amount = "+%d" % int(current_intent.get("amount", 0))
	elif kind == "BUFF":
		display_amount = "+%d" % int(current_intent.get("amount", 0))
	elif kind == "UNKNOWN":
		display_amount = "?"
	else:
		display_amount = str(current_intent.get("amount", 0))

	# 图标已表达类型，数值条只显示数字（颜色按类型）
	enemy_intent_amount.text = display_amount
	enemy_intent_amount.add_theme_color_override("font_color", icon_color)

	# 清除旧的附带状态图标
	for child in enemy_intent_effects.get_children():
		child.queue_free()
	# 渲染意图附带的 status 效果（小字提示，如"破2""弱2""力3"）
	var effects = current_intent.get("effects", [])
	if effects != null:
		for eff in effects:
			if eff.get("kind", "") != "APPLY_STATUS":
				continue
			var sid: String = eff.get("status_id", "")
			var samount: int = int(eff.get("amount", 0))
			if sid == "" or samount <= 0:
				continue
			var scfg: Dictionary = STATUS_ICON_CONFIG.get(sid, {"color": Color.WHITE, "text": "?"})
			var eff_label := Label.new()
			eff_label.text = "%s%d" % [scfg.get("text", "?"), samount]
			eff_label.add_theme_font_size_override("font_size", 14)
			eff_label.add_theme_color_override("font_color", scfg.get("color", Color.WHITE))
			eff_label.add_theme_color_override("font_outline_color", Color.BLACK)
			eff_label.add_theme_constant_override("outline_size", 2)
			eff_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
			enemy_intent_effects.add_child(eff_label)


func _update_ui() -> void:
	turn_label.text = "回合: %d" % battle_turn

	# 主角HP条+文字
	player_hp_bar.max_value = player_max_hp_battle
	player_hp_bar.value = player_hp_battle
	player_hp_text.text = "%d/%d" % [player_hp_battle, player_max_hp_battle]
	# 低血量变红
	if player_hp_battle < player_max_hp_battle * 0.3:
		var fill_style = StyleBoxFlat.new()
		fill_style.bg_color = Color(0.9, 0.2, 0.2)
		fill_style.set_corner_radius_all(4)
		player_hp_bar.add_theme_stylebox_override("fill", fill_style)
	else:
		var fill_style = StyleBoxFlat.new()
		fill_style.bg_color = Color(0.2, 0.7, 0.3)
		fill_style.set_corner_radius_all(4)
		player_hp_bar.add_theme_stylebox_override("fill", fill_style)

	player_mana_label.text = "真元: %d/%d" % [current_mana, max_mana]
	player_block_label.text = "护盾: %d" % player_block
	_update_status_icons(player_status_icons, player_statuses)

	draw_pile_label.text = "抽牌堆: %d" % draw_pile.size()
	discard_pile_label.text = "弃牌堆: %d" % discard_pile.size()

	# 敌人HP条+文字
	enemy_name_label.text = enemy_data.get("name", "未知敌人")
	enemy_hp_bar.max_value = enemy_max_hp
	enemy_hp_bar.value = enemy_hp
	enemy_hp_text.text = "%d/%d" % [enemy_hp, enemy_max_hp]
	# 同步破绽条上限
	var stagger_bar := battle_area.get_node_or_null("EnemyStaggerBar")
	if stagger_bar != null:
		stagger_bar.max_value = enemy_stagger_max
	_update_stagger_ui()
	# 低血量变红
	if enemy_hp < enemy_max_hp * 0.3:
		var efill_style = StyleBoxFlat.new()
		efill_style.bg_color = Color(0.9, 0.15, 0.15)
		efill_style.set_corner_radius_all(4)
		enemy_hp_bar.add_theme_stylebox_override("fill", efill_style)
	else:
		var efill_style = StyleBoxFlat.new()
		efill_style.bg_color = Color(0.8, 0.2, 0.2)
		efill_style.set_corner_radius_all(4)
		enemy_hp_bar.add_theme_stylebox_override("fill", efill_style)

	_update_status_icons(enemy_status_icons, enemy_statuses)

	if is_player_turn and current_mana == 0 and hand.is_empty():
		end_turn_btn.text = "结束回合 (无牌可出)"
	else:
		end_turn_btn.text = "结束回合"

	# 刷新敌人意图指示器（最后调用，确保 statuses 已同步）
	_update_intent_ui()


## 更新状态图标栏：每个状态一个纹理图标+右下角层数角标
func _update_status_icons(container: HBoxContainer, statuses: Dictionary) -> void:
	# 清除旧图标
	for child in container.get_children():
		child.queue_free()
	# 添加新图标
	for sid in statuses:
		# 仙剑由专属 PlayerXianjianLabel 显示，不进状态图标栏
		if sid == XIANJIAN_STATUS_KEY:
			continue
		var status_entry: Variant = statuses[sid]
		if not (status_entry is Dictionary):
			continue
		var stacks: int = status_entry.get("stacks", 0)
		var turns_left: int = status_entry.get("turns_left", -1)
		var cfg: Dictionary = STATUS_ICON_CONFIG.get(sid, {"color": Color(0.8, 0.8, 0.8), "text": sid.substr(0, 2), "path": ""})
		var icon_color: Color = cfg.get("color", Color(0.8, 0.8, 0.8))
		var icon_text: String = cfg.get("text", sid.substr(0, 2))
		var icon_path: String = cfg.get("path", "")

		# 包装控件：固定尺寸，便于绝对定位角标
		var wrapper = Control.new()
		wrapper.custom_minimum_size = Vector2(STATUS_ICON_SIZE + 4, STATUS_ICON_SIZE + 4)
		wrapper.mouse_filter = Control.MOUSE_FILTER_IGNORE

		var tex: Texture2D = null
		if icon_path != "":
			tex = load(icon_path) as Texture2D

		if tex:
			# 新版纹理图标：图标自带暗紫底+金边，直接铺满显示
			var tex_rect = TextureRect.new()
			tex_rect.texture = tex
			tex_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			tex_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			tex_rect.size = Vector2(STATUS_ICON_SIZE, STATUS_ICON_SIZE)
			tex_rect.position = Vector2(2, 2)
			tex_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
			wrapper.add_child(tex_rect)
		else:
			# 回退：色块+汉字
			var fb_panel = Panel.new()
			fb_panel.position = Vector2(2, 2)
			fb_panel.size = Vector2(STATUS_ICON_SIZE, STATUS_ICON_SIZE)
			var fb_style = StyleBoxFlat.new()
			fb_style.bg_color = Color(icon_color.r * 0.3, icon_color.g * 0.3, icon_color.b * 0.3, 0.9)
			fb_style.set_corner_radius_all(6)
			fb_style.set_border_width_all(1)
			fb_style.border_color = icon_color
			fb_panel.add_theme_stylebox_override("panel", fb_style)
			fb_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
			var fb_label = Label.new()
			fb_label.text = icon_text
			fb_label.add_theme_font_size_override("font_size", 16)
			fb_label.add_theme_color_override("font_color", icon_color)
			fb_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			fb_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
			fb_label.set_anchors_preset(Control.PRESET_FULL_RECT)
			fb_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
			fb_panel.add_child(fb_label)
			wrapper.add_child(fb_panel)

		# 右下角层数/回合角标（小金圆）
		var count_value: int = turns_left if turns_left > 0 else stacks
		if count_value > 0:
			var count_bg = Panel.new()
			count_bg.size = Vector2(18, 18)
			count_bg.position = Vector2(STATUS_ICON_SIZE - 6, STATUS_ICON_SIZE - 6)
			var cb_style = StyleBoxFlat.new()
			cb_style.bg_color = Color(0.10, 0.07, 0.16, 0.96)
			cb_style.set_corner_radius_all(9)
			cb_style.set_border_width_all(1)
			cb_style.border_color = Color(0.78, 0.66, 0.43, 0.95)
			count_bg.add_theme_stylebox_override("panel", cb_style)
			count_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
			var count_label = Label.new()
			count_label.text = str(count_value)
			count_label.add_theme_font_size_override("font_size", 11)
			count_label.add_theme_color_override("font_color", Color(1.0, 0.85, 0.3))
			count_label.add_theme_color_override("font_outline_color", Color.BLACK)
			count_label.add_theme_constant_override("outline_size", 2)
			count_label.set_anchors_preset(Control.PRESET_FULL_RECT)
			count_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			count_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
			count_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
			count_bg.add_child(count_label)
			wrapper.add_child(count_bg)

		container.add_child(wrapper)


func _log(text: String) -> void:
	if not is_instance_valid(battle_log):
		return
	battle_log.append_text(text + "\n")
	if battle_log.is_inside_tree():
		await get_tree().process_frame
		if is_instance_valid(battle_log):
			battle_log.scroll_to_line(battle_log.get_line_count() - 1)


## -- 五行旗首次受伤减半 --
var first_hit_reduced: bool = false

func _apply_first_hit_reduce(total_dmg: int) -> int:
	if first_hit_reduced:
		return total_dmg
	for relic_id in GameState.relics_equipped:
		var relic = ContentRegistry.get_relic(relic_id)
		if relic.is_empty():
			continue
		for eff in relic.get("passive_effects", []):
			if eff.get("kind") == "FIRST_HIT_REDUCE":
				var reduce_pct = eff.get("amount", 50) / 100.0
				var reduced = int(total_dmg * (1.0 - reduce_pct))
				first_hit_reduced = true
				_log("  [color=gold]五行旗护体！伤害减半 %d→%d[/color]" % [total_dmg, reduced])
				return reduced
	return total_dmg


## 单次受到的敌方伤害上限（防止一击秒杀）
## 普通怪 ≤50% max_hp；精英 ≤35%；Boss ≤40%
func _cap_incoming_damage(dmg: int) -> int:
	if dmg <= 0 or player_max_hp_battle <= 0:
		return dmg
	var cap_ratio: float = 0.5
	if current_battle_node_type == "BOSS" or enemy_data.get("tags", []).has("boss"):
		cap_ratio = 0.4
	elif current_battle_node_type == "ELITE":
		cap_ratio = 0.35
	var cap_value: int = int(player_max_hp_battle * cap_ratio)
	if dmg > cap_value:
		_log("  [color=gray]伤害上限保护 %d→%d[/color]" % [dmg, cap_value])
		return cap_value
	return dmg


## -- 清除动态创建的法宝/灵宠按钮 --
func _clear_active_skill_buttons() -> void:
	var old_btns: Array[Control] = []
	for child in get_children():
		if child is Button and (child.name.begins_with("ActiveSkillBtn") or child.name == "SpiritSkillBtn"):
			old_btns.append(child)
	for b in old_btns:
		if is_instance_valid(b):
			b.queue_free()


## -- 法宝主动技 --
var relic_cooldowns: Dictionary = {}

func _refresh_active_skill_buttons() -> void:
	var to_erase: Array[String] = []
	for rid in relic_cooldowns:
		relic_cooldowns[rid] -= 1
		if relic_cooldowns[rid] <= 0:
			to_erase.append(rid)
	for rid in to_erase:
		relic_cooldowns.erase(rid)

	for relic_id in GameState.relics_equipped:
		var relic = ContentRegistry.get_relic(relic_id)
		if relic.is_empty():
			continue
		if not relic.has("active"):
			continue
		var cd = relic["active"].get("cooldown", 3)
		var on_cooldown = relic_cooldowns.has(relic_id)
		var btn = Button.new()
		btn.name = "ActiveSkillBtn_%s" % relic_id
		btn.text = "%s%s" % [relic.get("name", "法宝"), "(CD)" if on_cooldown else ""]
		btn.custom_minimum_size = Vector2(100, 40)
		btn.add_theme_font_size_override("font_size", 12)
		btn.add_theme_color_override("font_color", Color(1, 0.85, 0.2))
		UITheme.style_as_small(btn)
		btn.disabled = on_cooldown or not is_player_turn
		if on_cooldown:
			btn.modulate.a = 0.5
		btn.pressed.connect(_on_use_active_skill.bind(relic_id))
		add_child(btn)
		btn.position = Vector2(
			end_turn_btn.global_position.x - 160,
			end_turn_btn.global_position.y
		)


func _on_use_active_skill(relic_id: String) -> void:
	if not is_player_turn:
		return
	var relic = ContentRegistry.get_relic(relic_id)
	if relic.is_empty() or not relic.has("active"):
		return

	var active = relic["active"]
	var effects = active.get("effects", [])
	var cd = active.get("cooldown", 3)
	var lingqi_cost = active.get("lingqi_cost", 0)

	if lingqi_cost > GameState.lingqi:
		_log("[color=red]灵气不足！需要 %d[/color]" % lingqi_cost)
		return

	relic_cooldowns[relic_id] = cd
	if lingqi_cost > 0:
		GameState.lingqi -= lingqi_cost

	for eff in effects:
		_execute_effect(eff)

	_log("使用法宝 [color=gold]%s[/color] 主动技 (CD%d回合)" % [relic.get("name", "法宝"), cd])
	EventBus.card_played.emit(relic_id)
	_update_ui()
	_clear_active_skill_buttons()
	_refresh_active_skill_buttons()
	_refresh_spirit_skill_button()

	if enemy_hp <= 0:
		_on_battle_victory()


## -- 灵宠主动技 --
var spirit_cooldown: int = 0

func _refresh_spirit_skill_button() -> void:
	if GameState.spirit_id.is_empty():
		return
	var spirit = ContentRegistry.get_spirit(GameState.spirit_id)
	if spirit.is_empty() or not spirit.has("active"):
		return

	if spirit_cooldown > 0:
		spirit_cooldown -= 1

	var cd = spirit["active"].get("cooldown", 2)
	var on_cooldown = spirit_cooldown > 0
	var btn = Button.new()
	btn.name = "SpiritSkillBtn"
	btn.text = "%s%s" % [spirit.get("name", "灵宠"), "(CD)" if on_cooldown else ""]
	btn.custom_minimum_size = Vector2(100, 40)
	btn.add_theme_font_size_override("font_size", 12)
	btn.add_theme_color_override("font_color", Color(0.5, 0.9, 1.0))
	UITheme.style_as_small(btn)
	btn.disabled = on_cooldown
	if on_cooldown:
		btn.modulate.a = 0.5
	btn.pressed.connect(_on_use_spirit_skill.bind())
	add_child(btn)
	btn.position = Vector2(
		end_turn_btn.global_position.x + 120,
		end_turn_btn.global_position.y
	)


func _on_use_spirit_skill() -> void:
	if not is_player_turn:
		return
	if GameState.spirit_id.is_empty():
		return
	var spirit = ContentRegistry.get_spirit(GameState.spirit_id)
	if spirit.is_empty() or not spirit.has("active"):
		return

	var active = spirit["active"]
	var effects = active.get("effects", [])
	var cd = active.get("cooldown", 2)

	spirit_cooldown = cd

	for eff in effects:
		_execute_effect(eff)

	_log("灵宠 [color=cyan]%s[/color] 发动主动技 (CD%d回合)" % [spirit.get("name", "灵宠"), cd])
	_update_ui()
	_clear_active_skill_buttons()
	_refresh_active_skill_buttons()
	_refresh_spirit_skill_button()

	if enemy_hp <= 0:
		_on_battle_victory()


## -- 灵药使用 --


func _on_elixir_button() -> void:
	if not is_player_turn:
		return
	if GameState.elixirs.is_empty():
		_log("[color=gray]没有灵药可用[/color]")
		return

	var used = false
	for i in range(GameState.elixirs.size()):
		var e = GameState.elixirs[i]
		var elixir = ContentRegistry.get_elixir(e.get("id", ""))
		if elixir.is_empty():
			continue
		var use_ctx = elixir.get("use_context", "WORLD")
		if use_ctx == "BOTH" or use_ctx == "BATTLE":
			var effects = elixir.get("effects", [])
			for eff in effects:
				_execute_battle_elixir_effect(eff)
			GameState.remove_elixir(e.get("id", ""))
			_log("使用了 [color=green]%s[/color]" % elixir.get("name", "灵药"))
			EventBus.elixir_used.emit(e.get("id", ""))
			_update_ui()
			used = true
			break
	if not used:
		_log("[color=gray]没有可在战斗中使用的灵药[/color]")


func _execute_battle_elixir_effect(eff: Dictionary) -> void:
	var kind = eff.get("kind", "")
	var amount = eff.get("amount", 0)
	match kind:
		"HEAL":
			player_hp_battle = min(player_max_hp_battle, player_hp_battle + amount)
			_log("  恢复 [color=green]%d HP[/color]" % amount)
			_show_damage_number(amount, "player", "heal")
		"BLOCK":
			player_block += amount
			_log("  获得 [color=blue]%d 护盾[/color]" % amount)
		"REMOVE_STATUS":
			_remove_status("SELF", eff.get("status_id", ""))
			_log("  清除状态: %s" % eff.get("status_id", ""))
		"ADD_MANA":
			current_mana += amount
			_log("  [color=cyan]+%d 真元[/color]" % amount)
		"DAMAGE":
			var actual = max(0, amount - enemy_block)
			enemy_block = max(0, enemy_block - amount)
			enemy_hp -= actual
			_log("  造成 [color=red]%d 伤害[/color]" % actual)
		"ADD_LINGQI":
			GameState.lingqi += amount
			_log("  [color=yellow]+%d 灵气[/color]" % amount)
		"BREAKTHROUGH_BONUS":
			_log("  [color=gold]破障丹生效！下次冲击成功率+20%%[/color]")
			GameState.variables["breakthrough_bonus_active"] = true
