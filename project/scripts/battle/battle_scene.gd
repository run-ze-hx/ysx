extends Control
## 战斗场景核心控制器

# -- UI引用 --
@onready var turn_label: Label = $TurnLabel
@onready var player_hp_label: Label = $PlayerInfoPanel/PlayerHPLabel
@onready var player_mana_label: Label = $PlayerInfoPanel/PlayerManaLabel
@onready var player_block_label: Label = $PlayerInfoPanel/PlayerBlockLabel
@onready var draw_pile_label: Label = $DrawPileLabel
@onready var discard_pile_label: Label = $DiscardPileLabel
@onready var enemy_name_label: Label = $EnemyArea/EnemyNameLabel
@onready var enemy_hp_bar: ProgressBar = $EnemyArea/EnemyHPBar
@onready var enemy_hp_text: Label = $EnemyArea/EnemyHPText
@onready var enemy_intent_label: Label = $EnemyArea/EnemyIntentLabel
@onready var enemy_sprite: TextureRect = $EnemyArea/EnemySprite
@onready var hand_container: HBoxContainer = $HandArea/HandContainer
@onready var end_turn_btn: Button = $EndTurnButton
@onready var battle_log: RichTextLabel = $BattleLog
@onready var result_panel: Panel = $ResultPanel
@onready var result_title: Label = $ResultPanel/ResultTitle
@onready var result_details: Label = $ResultPanel/ResultDetails
@onready var continue_btn: Button = $ResultPanel/ContinueBtn
@onready var elixir_btn: Button = $ElixirButton
@onready var enemy_status_label: Label = $EnemyArea/StatusEffectsPanel/StatusLabel
@onready var player_status_label: Label = $PlayerInfoPanel/PlayerStatusLabel

# -- 特效层 --
var fx_layer: Control = null

# 特效纹理缓存
var _hit_textures: Dictionary = {}
# 伤害数字纹理缓存
var _damage_number_textures: Dictionary = {}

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
var player_statuses: Dictionary = {}  # status_id -> {stacks, turns_left}

# 敌人状态
var enemy_id: String = ""
var enemy_hp: int = 0
var enemy_max_hp: int = 0
var enemy_block: int = 0
var enemy_statuses: Dictionary = {}
var current_intent: Dictionary = {}
var intent_index: int = 0

# 敌人数据
var enemy_data: Dictionary = {}
var enemy_intents: Array = []
var enemy_ai_type: String = ""

# 当前战斗类型（避免跨场景残留）
var current_battle_node_type: String = ""

# -- 卡牌UI节点缓存 --
var card_ui_nodes: Array[Control] = []


func _ready() -> void:
	_connect_signals()
	_setup_font_sizes()
	result_panel.visible = false
	
	# 停止封面BGM
	AudioManager.stop_bgm()
	
	# 初始化特效层（独立于字体设置，职责分离）
	_setup_fx_layer()
	
	# 从全局状态获取敌人ID并启动战斗
	if GameState.next_enemy_id != "":
		start_battle(GameState.next_enemy_id)
		GameState.next_enemy_id = ""


func _setup_font_sizes() -> void:
	turn_label.add_theme_font_size_override("font_size", 16)
	enemy_name_label.add_theme_font_size_override("font_size", 22)
	enemy_intent_label.add_theme_font_size_override("font_size", 18)
	UITheme.style_as_large(end_turn_btn)
	end_turn_btn.add_theme_font_size_override("font_size", 20)
	UITheme.style_as_small(elixir_btn)
	elixir_btn.add_theme_font_size_override("font_size", 16)
	UITheme.style_as_primary(continue_btn)
	result_title.add_theme_font_size_override("font_size", 28)
	result_details.add_theme_font_size_override("font_size", 16)


## 初始化特效层
func _setup_fx_layer() -> void:
	fx_layer = Control.new()
	fx_layer.name = "FxLayer"
	fx_layer.set_anchors_preset(Control.PRESET_FULL_RECT)
	fx_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(fx_layer)
	# 确保特效层在最上层
	fx_layer.z_index = 100
	
	# 预加载命中特效纹理
	var textures: Dictionary = {
		"fire": "res://assets/art/effect/hit_fire.png",
		"ice": "res://assets/art/effect/hit_ice.png",
		"lightning": "res://assets/art/effect/hit_lightning.png",
		"normal": "res://assets/art/effect/hit_normal.png",
		"shield": "res://assets/art/effect/shield_gain.png",
		"flash": "res://assets/art/effect/damage_flash.png",
	}
	for key: String in textures:
		var tex: Texture2D = load(textures[key])
		if tex:
			_hit_textures[key] = tex
		else:
			push_warning("[BattleScene] 无法加载特效纹理: %s" % textures[key])
	
	# 预加载伤害数字纹理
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
	
	var tex_rect = TextureRect.new()
	tex_rect.texture = _hit_textures[key]
	tex_rect.expand_mode = TextureRect.EXPAND_FIT_WIDTH_PROPORTIONAL
	tex_rect.custom_minimum_size = Vector2(120, 120)
	tex_rect.modulate.a = 0.0
	# 定位到敌人立绘中心
	var enemy_pos = enemy_sprite.global_position
	tex_rect.global_position = Vector2(
		enemy_pos.x + enemy_sprite.size.x * 0.5 - 60,
		enemy_pos.y + enemy_sprite.size.y * 0.5 - 60
	)
	tex_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fx_layer.add_child(tex_rect)
	
	# 淡入淡出动画
	var tween = create_tween()
	tween.tween_property(tex_rect, "modulate:a", 0.9, 0.1)
	tween.tween_interval(0.15)
	tween.tween_property(tex_rect, "modulate:a", 0.0, 0.25)
	tween.tween_callback(tex_rect.queue_free)


## 在玩家位置显示受伤闪烁
func _show_damage_flash() -> void:
	if not _hit_textures.has("flash"):
		return
	var tex_rect = TextureRect.new()
	tex_rect.texture = _hit_textures["flash"]
	tex_rect.expand_mode = TextureRect.EXPAND_FIT_WIDTH_PROPORTIONAL
	tex_rect.custom_minimum_size = Vector2(240, 85)
	tex_rect.modulate.a = 0.0
	var panel_pos = $PlayerInfoPanel.global_position
	tex_rect.global_position = panel_pos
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
	var tex_rect = TextureRect.new()
	tex_rect.texture = _hit_textures["shield"]
	tex_rect.expand_mode = TextureRect.EXPAND_FIT_WIDTH_PROPORTIONAL
	tex_rect.custom_minimum_size = Vector2(100, 100)
	tex_rect.modulate.a = 0.0
	var panel_pos = $PlayerInfoPanel.global_position
	tex_rect.global_position = Vector2(panel_pos.x + 70, panel_pos.y - 20)
	tex_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fx_layer.add_child(tex_rect)
	
	var tween = create_tween()
	tween.tween_property(tex_rect, "modulate:a", 0.8, 0.1)
	tween.tween_interval(0.2)
	tween.tween_property(tex_rect, "modulate:a", 0.0, 0.3)
	tween.tween_callback(tex_rect.queue_free)


## 显示伤害数字飘字
func _show_damage_number(amount: int, target: String = "enemy", damage_type: String = "normal") -> void:
	if amount <= 0:
		return
	var color_key = "red"
	match damage_type:
		"fire": color_key = "red"
		"ice": color_key = "blue"
		"lightning": color_key = "gold"
		"heal": color_key = "green"
		_: color_key = "red"
	
	if not _damage_number_textures.has(color_key):
		return
	
	var tex_rect = TextureRect.new()
	tex_rect.texture = _damage_number_textures[color_key]
	tex_rect.expand_mode = TextureRect.EXPAND_FIT_WIDTH_PROPORTIONAL
	tex_rect.custom_minimum_size = Vector2(40, 20)
	tex_rect.modulate.a = 0.0
	
	var base_pos: Vector2
	if target == "enemy":
		base_pos = enemy_sprite.global_position
		base_pos.x += enemy_sprite.size.x * 0.5 - 20
		base_pos.y -= 10
	else:
		base_pos = $PlayerInfoPanel.global_position
		base_pos.x += 70
		base_pos.y -= 10
	tex_rect.global_position = base_pos
	tex_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fx_layer.add_child(tex_rect)
	
	# 在纹理上叠加数字标签，让玩家看到具体数值
	var num_label = Label.new()
	num_label.text = str(amount)
	num_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	num_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	num_label.size = tex_rect.custom_minimum_size
	num_label.add_theme_font_size_override("font_size", 16)
	num_label.add_theme_color_override("font_color", Color.WHITE)
	num_label.add_theme_color_override("font_outline_color", Color.BLACK)
	num_label.add_theme_constant_override("outline_size", 3)
	tex_rect.add_child(num_label)
	
	# 飘字动画：淡入上移 → 停留 → 淡出
	var tween = create_tween()
	tween.tween_property(tex_rect, "modulate:a", 1.0, 0.1)
	tween.tween_property(tex_rect, "global_position:y", base_pos.y - 30, 0.4)
	tween.tween_interval(0.2)
	tween.tween_property(tex_rect, "modulate:a", 0.0, 0.3)
	tween.tween_callback(tex_rect.queue_free)


func _connect_signals() -> void:
	end_turn_btn.pressed.connect(_on_end_turn)
	continue_btn.pressed.connect(_on_continue)
	elixir_btn.pressed.connect(_on_elixir_button)


## 初始化战斗
func start_battle(enemy: String) -> void:
	enemy_id = enemy
	enemy_data = ContentRegistry.get_enemy(enemy_id)
	if enemy_data.is_empty():
		push_error("[BattleScene] 敌人数据不存在: %s" % enemy_id)
		return
	
	# 初始化玩家
	player_hp_battle = GameState.hp
	player_max_hp_battle = GameState.max_hp
	player_block = 0
	player_statuses = {}
	max_mana = GameState.get_current_mana()
	
	# 初始化敌人
	enemy_max_hp = enemy_data.get("max_hp", 50)
	enemy_hp = enemy_max_hp
	enemy_block = 0
	enemy_statuses = {}
	enemy_intents = enemy_data.get("intents", [])
	enemy_ai_type = enemy_data.get("ai", "aggressive")
	intent_index = 0
	
	# 初始化牌堆
	draw_pile = RNGService.shuffle_array(GameState.deck.duplicate())
	hand.clear()
	discard_pile.clear()
	exhaust_pile.clear()
	
	# 清除旧卡牌UI
	for card_node in card_ui_nodes:
		card_node.queue_free()
	card_ui_nodes.clear()
	
	battle_turn = 0
	result_panel.visible = false
	end_turn_btn.disabled = false
	
	battle_log.clear()
	_log("[color=yellow]战斗开始！面对 %s[/color]" % enemy_data.get("name", "未知敌人"))
	
	# 记录当前战斗类型供结算使用
	current_battle_node_type = GameState.next_node_type
	
	EventBus.battle_started.emit(enemy_id)
	
	# 开始第一回合
	_start_player_turn()


## --- 玩家回合 ---

func _start_player_turn() -> void:
	battle_turn += 1
	is_player_turn = true
	current_mana = max_mana
	player_block = 0  # 护盾回合开始重置
	first_hit_reduced = false  # 重置五行旗标记
	
	# 回合开始音效
	AudioManager.play_sfx("turn_start")
	
	# 确保关键按钮可用
	end_turn_btn.disabled = false
	end_turn_btn.visible = true
	elixir_btn.disabled = false
	
	# 清除旧法宝/灵宠主动技按钮，防止重复累积
	_clear_active_skill_buttons()
	
	# 灵宠被动效果
	_apply_spirit_passive()
	
	# 法宝被动效果（BLOCK类法宝如玉兔佩）
	_apply_relic_passives_on_turn_start()
	
	# 处理玩家状态效果
	_process_player_statuses_start()
	
	# 检查玩家是否因状态效果死亡（如内伤）
	if player_hp_battle <= 0:
		_on_battle_defeat()
		return
	
	# 抽牌
	var draw_count = GameState.get_draw_count()
	for _i in range(draw_count):
		_draw_card()
	
	# 敌人选择意图
	_pick_enemy_intent()
	
	# 刷新法宝主动技和灵宠主动技按钮
	_refresh_active_skill_buttons()
	_refresh_spirit_skill_button()
	
	_update_ui()
	_log("[color=cyan]--- 回合 %d (玩家) ---[/color]" % battle_turn)
	EventBus.player_turn_started.emit()


func _draw_card() -> void:
	if draw_pile.is_empty():
		if discard_pile.is_empty():
			return
		# 洗入弃牌堆
		draw_pile = RNGService.shuffle_array(discard_pile.duplicate())
		discard_pile.clear()
		_log("弃牌堆已洗入抽牌堆")
	
	var card_id = draw_pile.pop_front()
	hand.append(card_id)
	_add_card_to_ui(card_id)
	AudioManager.play_sfx("card_draw")


func _add_card_to_ui(card_id: String) -> void:
	var card_data = ContentRegistry.get_card(card_id)
	if card_data.is_empty():
		return
	
	# -- 卡牌类型颜色 --
	var type_color: Color
	match card_data.get("type", ""):
		"ATTACK": type_color = Color(1, 0.6, 0.6)
		"DEFEND": type_color = Color(0.6, 0.8, 1.0)
		"SPELL": type_color = Color(0.7, 0.6, 1.0)
		"DERIVED": type_color = Color(1.0, 0.8, 0.4)
		_: type_color = Color(0.8, 0.8, 0.8)
	
	# -- 卡牌根容器 --
	var card_root = MarginContainer.new()
	card_root.custom_minimum_size = Vector2(130, 180)
	card_root.add_theme_constant_override("margin_left", 3)
	card_root.add_theme_constant_override("margin_right", 3)
	card_root.add_theme_constant_override("margin_top", 3)
	card_root.add_theme_constant_override("margin_bottom", 3)
	
	# 卡面背景（类型色边框 + 暗底）
	var card_bg = Panel.new()
	var bg_style = StyleBoxFlat.new()
	bg_style.bg_color = Color(0.12, 0.08, 0.18, 0.95)
	bg_style.border_color = type_color
	bg_style.set_border_width_all(2)
	bg_style.set_corner_radius_all(4)
	card_bg.add_theme_stylebox_override("panel", bg_style)
	card_bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	
	# -- VBox：上半插画 + 下半信息 --
	var card_vbox = VBoxContainer.new()
	card_vbox.set_anchors_preset(Control.PRESET_FULL_RECT)
	card_vbox.add_theme_constant_override("separation", 2)
	
	# 插画区（TextureRect）
	var illus_path: String = card_data.get("illustration", "")
	var illus_rect = TextureRect.new()
	illus_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	illus_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	illus_rect.custom_minimum_size = Vector2(124, 100)
	if illus_path != "":
		var tex: Texture2D = load(illus_path) as Texture2D
		if tex:
			illus_rect.texture = tex
		else:
			push_warning("[BattleScene] 卡牌插画加载失败: %s" % illus_path)
			illus_rect.texture = null
	
	# 信息区（暗色底 + 文字）
	var info_panel = PanelContainer.new()
	var info_style = StyleBoxFlat.new()
	info_style.bg_color = Color(0.08, 0.06, 0.14, 0.9)
	info_style.set_content_margin_all(4)
	info_style.set_corner_radius_all(2)
	info_panel.add_theme_stylebox_override("panel", info_style)
	
	var info_label = Label.new()
	info_label.text = "%s\n%d真元 | %s" % [
		card_data.get("name", "?"),
		card_data.get("cost", 0),
		card_data.get("description", "")
	]
	info_label.add_theme_font_size_override("font_size", 11)
	info_label.add_theme_color_override("font_color", type_color)
	info_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	info_panel.add_child(info_label)
	
	card_vbox.add_child(illus_rect)
	card_vbox.add_child(info_panel)
	
	# 点击层（透明Button覆盖全卡）
	var click_btn = Button.new()
	click_btn.set_anchors_preset(Control.PRESET_FULL_RECT)
	var transparent = StyleBoxFlat.new()
	transparent.bg_color = Color.TRANSPARENT
	click_btn.add_theme_stylebox_override("normal", transparent)
	click_btn.add_theme_stylebox_override("hover", transparent)
	click_btn.add_theme_stylebox_override("pressed", transparent)
	click_btn.focus_mode = Control.FOCUS_NONE
	
	card_root.tooltip_text = "%s (费%d): %s" % [
		card_data.get("name", ""),
		card_data.get("cost", 0),
		card_data.get("description", "")
	]
	
	click_btn.pressed.connect(_on_card_played.bind(card_id, card_root))
	card_bg.add_child(card_vbox)
	card_bg.add_child(click_btn)
	card_root.add_child(card_bg)
	
	hand_container.add_child(card_root)
	card_ui_nodes.append(card_root)


func _on_card_played(card_id: String, card_btn: Control) -> void:
	if not is_player_turn:
		return
	
	var card_data = ContentRegistry.get_card(card_id)
	if card_data.is_empty():
		return
	
	var cost = card_data.get("cost", 0)
	if cost > current_mana:
		_log("[color=red]真元不足！需要 %d，当前 %d[/color]" % [cost, current_mana])
		AudioManager.play_sfx("mana_fail")
		return
	
	# 消耗真元
	current_mana -= cost
	
	# 执行效果
	_execute_card_effects(card_data)
	
	_log("打出 [color=white]%s[/color] (-%d真元)" % [card_data.get("name", ""), cost])
	EventBus.card_played.emit(card_id)
	AudioManager.play_sfx("card_play")
	
	# 移出手牌
	hand.erase(card_id)
	
	# 处理消耗
	if card_data.get("exhaust", false):
		exhaust_pile.append(card_id)
		_log("  [color=gray]%s 被消耗[/color]" % card_data.get("name", ""))
	else:
		discard_pile.append(card_id)
	
	# 移除UI
	card_btn.queue_free()
	card_ui_nodes.erase(card_btn)
	
	_update_ui()
	
	# 检查敌人是否死亡
	if enemy_hp <= 0:
		_on_battle_victory()
		return


## 执行卡牌效果
func _execute_card_effects(card_data: Dictionary) -> void:
	var effects = card_data.get("effects", [])
	for eff in effects:
		_execute_effect(eff, card_data)


func _execute_effect(eff: Dictionary, source: Dictionary = {}) -> void:
	var kind = eff.get("kind", "")
	var amount = eff.get("amount", 0)
	var target = eff.get("target", "ENEMY")
	
	match kind:
		"DAMAGE":
			if target == "ENEMY":
				var bonus: int = _get_attack_bonus()
				var total_amount: int = amount + bonus
				var actual: int = max(0, total_amount - enemy_block)
				enemy_block = max(0, enemy_block - total_amount)
				enemy_hp -= actual
				_log("  造成 [color=red]%d 伤害[/color]" % actual)
				if enemy_block > 0:
					_log("  [color=blue]破盾 %d[/color]" % (total_amount - actual))
				EventBus.damage_dealt.emit("enemy", actual, eff.get("damage_type", "normal"))
				AudioManager.play_sfx("attack_hit")
				_show_hit_effect(eff.get("damage_type", "normal"))
				_show_damage_number(actual, "enemy", eff.get("damage_type", "normal"))
		"BLOCK":
			if target == "SELF":
				player_block += amount
				_log("  获得 [color=blue]%d 护盾[/color]" % amount)
				EventBus.block_gained.emit("player", amount)
				AudioManager.play_sfx("shield_block")
				_show_shield_effect()
		"DRAW":
			if target == "SELF":
				for _i in range(amount):
					_draw_card()
		"HEAL":
			if target == "SELF":
				player_hp_battle = min(player_max_hp_battle, player_hp_battle + amount)
				_log("  恢复 [color=green]%d HP[/color]" % amount)
				_show_damage_number(amount, "player", "heal")
		"ADD_MANA":
			if target == "SELF":
				current_mana += amount
				_log("  [color=cyan]+%d 真元[/color]" % amount)
		"APPLY_STATUS":
			var status_id = eff.get("status_id", "burn")
			var status_target = eff.get("target", "ENEMY")
			_apply_status(status_target, status_id, amount)
		"REMOVE_STATUS":
			var status_id = eff.get("status_id", "")
			var status_target = eff.get("target", "ENEMY")
			_remove_status(status_target, status_id)
		"DAMAGE_ALL":
			# 简化：只对敌人
			var bonus_all: int = _get_attack_bonus()
			var total_all: int = amount + bonus_all
			var actual = max(0, total_all - enemy_block)
			enemy_block = max(0, enemy_block - total_all)
			enemy_hp -= actual
			_log("  造成 [color=red]%d 范围伤害[/color]" % actual)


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
	else:
		status_dict[status_id] = {"stacks": stacks, "turns_left": -1}
	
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
			"neishang":  # 内伤：每回合开始 -2 HP
				player_hp_battle -= 2
				_log("[color=purple]内伤发作 -2 HP[/color]")
				data["turns_left"] = data.get("turns_left", 0) - 1
				if data["turns_left"] == 0:
					to_remove.append(status_id)
	for s in to_remove:
		player_statuses.erase(s)


func _process_enemy_statuses_start() -> void:
	var to_remove: Array[String] = []
	for status_id in enemy_statuses:
		var data = enemy_statuses[status_id]
		var dmg: int = 0
		match status_id:
			"burn":  # 点燃：每回合 -2 HP
				dmg = 2
			"poison":  # 中毒：每回合 -stacks HP，stacks-1
				dmg = data["stacks"]
				data["stacks"] -= 1
				if data["stacks"] <= 0:
					to_remove.append(status_id)
		if dmg > 0:
			var actual = max(0, dmg - enemy_block)
			enemy_block = max(0, enemy_block - dmg)
			enemy_hp -= actual
			_log("  [color=orange]%s 造成 %d 伤害[/color]" % [status_id, actual])
	for s in to_remove:
		enemy_statuses.erase(s)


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


## -- 攻击加成计算 --

func _get_attack_bonus() -> int:
	var bonus: int = 0
	# 法宝被动 ATTACK_BONUS
	for relic_id in GameState.relics_equipped:
		var relic = ContentRegistry.get_relic(relic_id)
		if relic:
			for eff in relic.get("passive_effects", []):
				if eff.get("kind") == "ATTACK_BONUS":
					bonus += eff.get("amount", 0)
	# 玩家 strength 状态
	if player_statuses.has("strength"):
		bonus += player_statuses["strength"].get("stacks", 0)
	return bonus


## -- 敌人回合 --

func _on_end_turn() -> void:
	if not is_player_turn:
		return
	is_player_turn = false
	end_turn_btn.disabled = true
	elixir_btn.disabled = true
	AudioManager.play_sfx("end_turn")
	
	# 弃掉手牌
	for card_id in hand:
		discard_pile.append(card_id)
	hand.clear()
	for card_node in card_ui_nodes:
		card_node.queue_free()
	card_ui_nodes.clear()
	_clear_active_skill_buttons()
	
	# 敌人回合
	_start_enemy_turn()


func _start_enemy_turn() -> void:
	_log("[color=red]--- 回合 %d (敌人) ---[/color]" % battle_turn)
	
	# 处理敌人状态（先结算DOT，消耗护盾）
	_process_enemy_statuses_start()
	
	# 敌人护盾回合重置（DOT结算后再重置）
	enemy_block = 0
	
	if enemy_hp <= 0:
		_on_battle_victory()
		return
	
	# 执行敌人意图
	_execute_enemy_intent()
	
	_update_ui()
	
	if player_hp_battle <= 0:
		_on_battle_defeat()
		return
	
	# 下一回合（安全等待，防止场景切换时崩溃）
	if is_instance_valid(self):
		await get_tree().create_timer(0.5).timeout
		if is_instance_valid(self):
			_start_player_turn()


func _pick_enemy_intent() -> void:
	if enemy_intents.is_empty():
		current_intent = {"kind": "ATTACK", "amount": 5, "display": "攻击 5"}
		return
	
	# 简单AI：按顺序轮换
	match enemy_ai_type:
		"aggressive":
			intent_index = intent_index % enemy_intents.size()
		"defensive":
			intent_index = intent_index % enemy_intents.size()
		"boss":
			# Boss特殊逻辑：HP<50%切换到二阶段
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


func _execute_enemy_intent() -> void:
	var kind = current_intent.get("kind", "ATTACK")
	var amount = current_intent.get("amount", 0)
	
	match kind:
		"ATTACK":
			var enemy_str: int = 0
			if enemy_statuses.has("strength"):
				enemy_str = enemy_statuses["strength"].get("stacks", 0)
			var total_dmg: int = amount + enemy_str
			total_dmg = _apply_first_hit_reduce(total_dmg)
			var actual = max(0, total_dmg - player_block)
			player_block = max(0, player_block - total_dmg)
			player_hp_battle -= actual
			_log("%s [color=red]攻击 %d 伤害[/color]" % [enemy_data.get("name", "敌人"), actual])
			if player_block > 0 and actual == 0:
				_log("[color=blue]护盾吸收了全部伤害[/color]")
			EventBus.damage_dealt.emit("player", actual, "normal")
			AudioManager.play_sfx("enemy_attack")
			_show_damage_flash()
			_show_damage_number(actual, "player", "normal")
		"DEFEND":
			enemy_block += amount
			_log("%s [color=blue]防御 +%d 护盾[/color]" % [enemy_data.get("name", "敌人"), amount])
			EventBus.block_gained.emit("enemy", amount)
			AudioManager.play_sfx("shield_block")
		"BUFF":
			# 简化：增加力量状态
			_apply_status("ENEMY", "strength", amount)
			_log("%s [color=yellow]强化 +%d 力量[/color]" % [enemy_data.get("name", "敌人"), amount])
		"CAST":
			var enemy_str_cast: int = 0
			if enemy_statuses.has("strength"):
				enemy_str_cast = enemy_statuses["strength"].get("stacks", 0)
			var total_cast: int = amount + enemy_str_cast
			total_cast = _apply_first_hit_reduce(total_cast)
			var actual = max(0, total_cast - player_block)
			player_block = max(0, player_block - total_cast)
			player_hp_battle -= actual
			_log("%s 施法造成 [color=purple]%d 伤害[/color]" % [enemy_data.get("name", "敌人"), actual])
			AudioManager.play_sfx("enemy_attack")
			_show_damage_flash()
			_show_damage_number(actual, "player", "normal")
		"UNKNOWN":
			_log("%s 的意图不明..." % enemy_data.get("name", "敌人"))
			# 未知意图也有概率攻击
			if RNGService.chance(0.3):
				var total_unk: int = amount
				if enemy_statuses.has("strength"):
					total_unk += enemy_statuses["strength"].get("stacks", 0)
				total_unk = _apply_first_hit_reduce(total_unk)
				var actual = max(0, total_unk - player_block)
				player_block = max(0, player_block - total_unk)
				player_hp_battle -= actual
				_log("%s 突然[color=red]攻击 %d 伤害[/color]" % [enemy_data.get("name", "敌人"), actual])


## -- 战斗结算 --

func _on_battle_victory() -> void:
	# 防止重复调用
	if not is_player_turn and result_panel.visible:
		return
	is_player_turn = false
	end_turn_btn.disabled = true
	_log("[color=gold]★ 战斗胜利！★[/color]")
	EventBus.battle_ended.emit(true, enemy_id)
	AudioManager.play_sfx("victory")
	
	# 计算掉落
	var drops = RNGService.roll_drops(enemy_data.get("drop_table", {}))
	var lingqi_gained = drops.get("lingqi", 0)
	
	# 结算
	GameState.total_battles += 1
	GameState.lingqi += lingqi_gained
	
	# 战斗奖励：回5HP
	var heal_amount = min(5, player_max_hp_battle - player_hp_battle)
	player_hp_battle += heal_amount
	GameState.hp = player_hp_battle
	
	# 更新功法战斗计数
	for tech_data in GameState.techniques:
		tech_data["battles_since_last_bt"] = tech_data.get("battles_since_last_bt", 0) + 1
	
	SaveService.save_game()
	
	# 显示结果
	result_title.text = "⚔ 战斗胜利！"
	result_title.add_theme_color_override("font_color", Color(1, 0.85, 0.2))
	var details = "获得灵气: +%d\n恢复HP: +%d\n" % [lingqi_gained, heal_amount]
	
	# 掉落物品
	var dropped_items = drops.get("items", [])
	if dropped_items.is_empty():
		details += "无额外掉落"
	else:
		for item in dropped_items:
			match item.get("type", ""):
				"card":
					details += "获得卡牌: %s\n" % ContentRegistry.get_card(item.get("id", "")).get("name", item.get("id", ""))
					GameState.add_card_to_deck(item.get("id", ""))
				"relic":
					if GameState.relics_equipped.size() < 3:
						details += "获得法宝: %s\n" % ContentRegistry.get_relic(item.get("id", "")).get("name", item.get("id", ""))
						GameState.relics_equipped.append(item.get("id", ""))
					else:
						details += "获得法宝: %s (装备已满)\n" % ContentRegistry.get_relic(item.get("id", "")).get("name", item.get("id", ""))
				"elixir":
					GameState.add_elixir(item.get("id", ""))
					details += "获得灵药: %s\n" % ContentRegistry.get_elixir(item.get("id", "")).get("name", item.get("id", ""))
	
	result_details.text = details
	result_panel.visible = true
	SaveService.save_game()


func _on_battle_defeat() -> void:
	# 防止重复调用
	if result_panel.visible:
		return
	is_player_turn = false
	end_turn_btn.disabled = true
	_log("[color=red]✖ 战斗失败！✖[/color]")
	EventBus.battle_ended.emit(false, enemy_id)
	AudioManager.play_sfx("defeat")
	
	# 进入逃走判定
	var is_boss = enemy_data.get("tags", []).has("boss")
	var escape_rate = GameState.get_escape_rate(is_boss)
	
	result_title.text = "☠ 战斗失败！"
	result_title.add_theme_color_override("font_color", Color(1, 0.3, 0.3))
	
	var details = "逃走成功率: %.0f%%\n\n" % (escape_rate * 100)
	
	if RNGService.chance(escape_rate):
		# 逃走成功
		details += "逃走成功！\n"
		player_hp_battle = max(1, int(player_max_hp_battle * 0.3))
		GameState.hp = player_hp_battle
		details += "HP恢复至 %d\n" % player_hp_battle
		
		if is_boss:
			details += "降回上一境界"
		else:
			# 实际添加轻伤debuff
			GameState.debuffs.append({"id": "qing_shang", "stacks": 1})
			SaveService.save_game()
			details += "获得[轻伤] debuff"
		
		result_details.text = details
		result_panel.visible = true
	else:
		# 逃走失败 = 彻底陨落
		details += "逃走失败...\n\n[color=red]彻底陨落！此生至此。[/color]"
		result_details.text = details
		GameState.is_dead = true
		SaveService.delete_save()
		result_panel.visible = true


func _on_continue() -> void:
	# Boss战后触发post_boss剧情
	if current_battle_node_type == "BOSS" and ContentRegistry.events.has("post_boss"):
		var played = GameState.variables.get("played_events", [])
		if "post_boss" not in played:
			GameState.variables["force_story_event"] = "post_boss"
			get_tree().change_scene_to_file("res://scenes/StoryScene.tscn")
			return
	
	if GameState.is_dead:
		get_tree().change_scene_to_file("res://scenes/DeathScene.tscn")
	else:
		# 非Boss战斗后推进层数
		if current_battle_node_type != "BOSS":
			var realm = ContentRegistry.get_realm(GameState.realm_id)
			var total_layers: int = realm.get("total_layers", 20)
			GameState.realm_layer = min(GameState.realm_layer + 1, total_layers)
			EventBus.realm_layer_changed.emit(GameState.realm_layer)
			SaveService.save_game()
			# 检查是否有进度剧情需要触发
			var story_evt = _find_progress_story_event()
			if not story_evt.is_empty():
				GameState.variables["force_story_event"] = story_evt
				get_tree().change_scene_to_file("res://scenes/StoryScene.tscn")
				return
		get_tree().change_scene_to_file("res://scenes/WorldMapScene.tscn")


## 查找当前进度匹配的剧情事件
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

func _update_ui() -> void:
	turn_label.text = "回合: %d" % battle_turn
	player_hp_label.text = "HP: %d/%d" % [player_hp_battle, player_max_hp_battle]
	player_mana_label.text = "真元: %d/%d" % [current_mana, max_mana]
	player_block_label.text = "护盾: %d" % player_block
	draw_pile_label.text = "抽牌堆: %d" % draw_pile.size()
	discard_pile_label.text = "弃牌堆: %d" % discard_pile.size()
	
	enemy_name_label.text = enemy_data.get("name", "未知敌人")
	enemy_hp_bar.max_value = enemy_max_hp
	enemy_hp_bar.value = enemy_hp
	enemy_hp_text.text = "HP: %d/%d" % [enemy_hp, enemy_max_hp]
	
	# 意图显示
	var intent_display = current_intent.get("display", "")
	if intent_display.is_empty():
		match current_intent.get("kind", ""):
			"ATTACK": intent_display = "攻击 %d" % current_intent.get("amount", 0)
			"DEFEND": intent_display = "防御 %d" % current_intent.get("amount", 0)
			"BUFF": intent_display = "强化"
			"CAST": intent_display = "施法 %d" % current_intent.get("amount", 0)
			"UNKNOWN": intent_display = "???"
			_: intent_display = "???"
	enemy_intent_label.text = "意图: " + intent_display
	
	# 血条颜色
	if enemy_hp < enemy_max_hp * 0.3:
		enemy_hp_bar.add_theme_color_override("font_color", Color(1, 0.3, 0.3))
	else:
		enemy_hp_bar.remove_theme_color_override("font_color")
	
	# 状态效果显示
	enemy_status_label.text = _format_statuses(enemy_statuses)
	player_status_label.text = _format_statuses(player_statuses)
	
	# 真元为0且无手牌时提示
	if is_player_turn and current_mana == 0 and hand.is_empty():
		end_turn_btn.text = "结束回合 (无牌可出)"
	else:
		end_turn_btn.text = "结束回合"


func _format_statuses(statuses: Dictionary) -> String:
	if statuses.is_empty():
		return ""
	var parts: Array[String] = []
	for sid in statuses:
		var stacks = statuses[sid].get("stacks", 0)
		var name = _get_status_name(sid)
		parts.append("%s%d" % [name, stacks])
	return " ".join(parts)


func _get_status_name(sid: String) -> String:
	match sid:
		"strength": return "力"
		"burn": return "燃"
		"poison": return "毒"
		"neishang": return "伤"
		_: return sid.substr(0, 2)


func _log(text: String) -> void:
	if not is_instance_valid(battle_log):
		return
	battle_log.append_text(text + "\n")
	# 自动滚动到底部（安全等待）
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


## -- 清除动态创建的法宝/灵宠按钮 --
func _clear_active_skill_buttons() -> void:
	var parent = hand_container.get_parent()
	var old_btns: Array[Control] = []
	for child in parent.get_children():
		if child is Button and (child.name.begins_with("ActiveSkillBtn") or child.name == "SpiritSkillBtn"):
			old_btns.append(child)
	for b in old_btns:
		if is_instance_valid(b):
			b.queue_free()


## -- 法宝主动技 --
var relic_cooldowns: Dictionary = {}  # relic_id -> cooldown_remaining

func _refresh_active_skill_buttons() -> void:
	# 清除旧按钮（由 _start_player_turn 统一调用 _clear_active_skill_buttons）
	
	# 减少冷却
	var to_erase: Array[String] = []
	for rid in relic_cooldowns:
		relic_cooldowns[rid] -= 1
		if relic_cooldowns[rid] <= 0:
			to_erase.append(rid)
	for rid in to_erase:
		relic_cooldowns.erase(rid)
	
	# 为有主动技的法宝创建按钮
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
		hand_container.get_parent().add_child(btn)
		btn.position = Vector2(end_turn_btn.position.x - 160, end_turn_btn.position.y)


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
	
	# 设置冷却
	relic_cooldowns[relic_id] = cd
	
	# 扣灵气
	if lingqi_cost > 0:
		GameState.lingqi -= lingqi_cost
	
	# 执行效果
	for eff in effects:
		_execute_effect(eff)
	
	_log("使用法宝 [color=gold]%s[/color] 主动技 (CD%d回合)" % [relic.get("name", "法宝"), cd])
	EventBus.card_played.emit(relic_id)
	_update_ui()
	# 刷新所有按钮
	_clear_active_skill_buttons()
	_refresh_active_skill_buttons()
	_refresh_spirit_skill_button()
	
	# 检查敌人是否死亡
	if enemy_hp <= 0:
		_on_battle_victory()


## -- 灵宠主动技 --
var spirit_cooldown: int = 0

func _refresh_spirit_skill_button() -> void:
	# 清除旧按钮（由 _start_player_turn 统一调用 _clear_active_skill_buttons）
	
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
	hand_container.get_parent().add_child(btn)
	btn.position = Vector2(end_turn_btn.position.x + 280, end_turn_btn.position.y)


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
	# 刷新所有按钮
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
	
	# 使用第一个可在战斗中使用的灵药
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
			# 战斗中使用破障丹增加突破率
			_log("  [color=gold]破障丹生效！下次冲击成功率+20%%[/color]")
			GameState.variables["breakthrough_bonus_active"] = true
