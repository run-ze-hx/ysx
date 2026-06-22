extends Control
## 叙事场景 - 支持进度触发 + 分支选择

@onready var background: ColorRect = $Background
@onready var bg_texture: TextureRect = $BgTexture
@onready var speaker_label: Label = $SpeakerLabel
@onready var text_label: RichTextLabel = $TextLabel
@onready var choices_container: VBoxContainer = $ChoicesContainer
@onready var continue_hint: Label = $ContinueHint

# 当前事件状态
var current_event: Dictionary = {}
var current_frame_index: int = 0
var is_typing: bool = false
var full_text: String = ""
var char_index: int = 0
var type_timer: float = 0.0
var type_speed: float = 0.03  # 每字30ms
var type_tick_counter: int = 0
# 当前帧的 choices（不渲染按钮，点击空白自动选第一个，保持剧情逻辑）
var pending_choices: Array = []

# 强制事件ID（从外部场景传入）
var forced_event_id: String = ""

func _ready() -> void:
	_setup_ui()
	# 检查是否从外部场景传入强制事件ID
	if GameState.variables.has("force_story_event"):
		forced_event_id = GameState.variables.get("force_story_event", "")
		GameState.variables.erase("force_story_event")
	_start_event()



func _setup_ui() -> void:
	# RichTextLabel 用 normal_font_size 才生效（普通 font_size 在 RichTextLabel 上无效）
	text_label.add_theme_font_size_override("normal_font_size", 36)
	text_label.add_theme_font_size_override("bold_font_size", 36)
	# RichTextLabel 用 default_color 覆盖默认文字颜色
	text_label.add_theme_color_override("default_color", Color(0.9, 0.8, 0.5, 1))
	speaker_label.add_theme_font_size_override("font_size", 40)
	speaker_label.add_theme_color_override("font_color", Color(0.9, 0.8, 0.5, 1))
	continue_hint.add_theme_font_size_override("font_size", 22)
	continue_hint.add_theme_color_override("font_color", Color(0.5, 0.5, 0.5, 0.5))


func _start_event() -> void:
	var event_id = ""
	
	# 优先使用强制事件ID（从外部场景传入）
	if not forced_event_id.is_empty():
		event_id = forced_event_id
	elif GameState.variables.get("breakthrough_result") == "success" and ContentRegistry.events.has("post_breakthrough_ok"):
		event_id = "post_breakthrough_ok"
		GameState.variables.erase("breakthrough_result")
	elif GameState.variables.get("breakthrough_result") == "fail" and ContentRegistry.events.has("post_breakthrough_fail"):
		event_id = "post_breakthrough_fail"
		GameState.variables.erase("breakthrough_result")
	elif GameState.variables.get("pre_breakthrough_pending", false) and ContentRegistry.events.has("pre_breakthrough"):
		event_id = "pre_breakthrough"
	elif GameState.realm_layer == 1 and GameState.visited_nodes.is_empty() and "intro" in ContentRegistry.events:
		# 开局intro
		event_id = "intro"
	else:
		# 根据当前进度检查是否有匹配的事件
		event_id = _find_progress_event()
	
	if event_id.is_empty():
		get_tree().change_scene_to_file("res://scenes/WorldMapScene.tscn")
		return
	
	current_event = ContentRegistry.get_event(event_id)
	if current_event.is_empty():
		get_tree().change_scene_to_file("res://scenes/WorldMapScene.tscn")
		return
	
	EventBus.story_event_started.emit(event_id)
	current_frame_index = 0
	type_tick_counter = 0  # 重置打字音效计数器
	_show_frame()


## 根据当前进度查找匹配的事件
func _find_progress_event() -> String:
	var battles = GameState.total_battles
	var realm = ContentRegistry.get_realm(GameState.realm_id)
	var total_layers: int = realm.get("total_layers", 20)
	var current_layer: int = GameState.realm_layer
	
	for event_id in ContentRegistry.events:
		var event = ContentRegistry.events[event_id]
		if event_id == "intro":
			continue
		if event_id == "pre_breakthrough":
			continue
		if event.get("repeatable", false) == false and _event_was_played(event_id):
			continue
		
		var triggers = event.get("triggers", [])
		for trigger in triggers:
			var trigger_type = trigger.get("type", "")
			var matched = false
			match trigger_type:
				"PROGRESS":
					var progress = trigger.get("progress", 0)
					matched = battles >= progress
				"BOSS_PRE":
					matched = current_layer >= total_layers
				"PRE_BREAKTHROUGH":
					matched = current_layer >= total_layers and GameState.variables.get("pre_breakthrough_pending", false)
			if matched and _check_event_conditions(event):
				return event_id
	
	return ""


## 检查事件条件是否满足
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


## 检查事件是否已经播放过
func _event_was_played(event_id: String) -> bool:
	var played = GameState.variables.get("played_events", [])
	return event_id in played


## 标记事件为已播放
func _mark_event_played(event_id: String) -> void:
	var played = GameState.variables.get("played_events", [])
	if not played is Array:
		played = []
	if event_id not in played:
		played.append(event_id)
		GameState.variables["played_events"] = played


func _show_frame() -> void:
	var scenes_array = current_event.get("scenes", [])
	if current_frame_index >= scenes_array.size():
		_end_event()
		return

	var frame = scenes_array[current_frame_index]
	var speaker = frame.get("speaker", "")
	var text = frame.get("text", "")
	var bg_color = frame.get("bg_color", Color(0.04, 0.06, 0.1, 1))
	var bg_path = frame.get("bg", "")
	var voice_id = frame.get("voice", "")
	
	# 优先处理bg字段（剧情JSON中的背景路径）
	if bg_path is String and bg_path.begins_with("art/"):
		bg_color = _get_bg_color_from_path(bg_path)
		_load_bg_texture(bg_path)
	# 然后处理bg_color字段
	elif bg_color == null or (bg_color is Dictionary and bg_color.is_empty()):
		bg_color = Color(0.04, 0.06, 0.1, 1)
		bg_texture.texture = load("res://assets/art/bg/story_dialogue_bg.png")
	elif bg_color is String and bg_color.begins_with("art/"):
		bg_color = _get_bg_color_from_path(bg_color)
		_load_bg_texture(bg_color)
	elif bg_color is Dictionary:
		bg_color = Color(bg_color.get("r", 0.04), bg_color.get("g", 0.06), bg_color.get("b", 0.1), bg_color.get("a", 1.0))
	
	# 更新UI
	background.color = bg_color
	
	if speaker.is_empty():
		speaker_label.text = "— 旁白 —"
	else:
		speaker_label.text = speaker
	
	# 开始打字机效果
	full_text = text
	char_index = 0
	is_typing = true
	text_label.text = ""
	type_timer = 0.0
	continue_hint.visible = false
	choices_container.visible = false

	# 播放本帧配音（换帧时自动停上一句；voice 字段为空则只停不放）
	AudioManager.stop_voice()
	if not voice_id.is_empty():
		AudioManager.play_voice(voice_id)


## 根据背景路径加载对应的背景纹理
func _load_bg_texture(path: String) -> void:
	# 将剧情JSON中的逻辑背景名映射到实际纹理文件
	var bg_mapping = {
		"qingyun_hall": "res://assets/art/bg/story_sect_interior.png",
		"qingyun_courtyard": "res://assets/art/bg/story_sect_interior.png",
		"qingyun_gate": "res://assets/art/bg/story_sect_interior.png",
		"mountain_path_night": "res://assets/art/bg/story_mountain_night.png",
		"mountain_path": "res://assets/art/bg/story_mountain_night.png",
		"cliff_edge": "res://assets/art/bg/story_mountain_night.png",
		"wild_cave": "res://assets/art/bg/story_dialogue_bg.png",
		"dark_clearing": "res://assets/art/bg/story_dialogue_bg.png",
		"dark_sky": "res://assets/art/bg/story_dialogue_bg.png",
		"meditation_chamber": "res://assets/art/bg/story_sect_interior.png",
		"breakthrough_success": "res://assets/art/bg/story_sect_interior.png",
		"breakthrough_fail": "res://assets/art/bg/story_dialogue_bg.png",
	}
	
	# 从路径中提取逻辑名（如 art/bg/qingyun_hall → qingyun_hall）
	var logical_name = path.replace("art/bg/", "")
	if bg_mapping.has(logical_name):
		var tex = load(bg_mapping[logical_name]) as Texture2D
		if tex:
			bg_texture.texture = tex
			return
	
	# 默认使用通用背景
	var default_tex = load("res://assets/art/bg/story_dialogue_bg.png") as Texture2D
	if default_tex:
		bg_texture.texture = default_tex


## 根据背景路径生成一个有氛围感的颜色
func _get_bg_color_from_path(path: String) -> Color:
	if "qingyun" in path or "courtyard" in path:
		return Color(0.05, 0.08, 0.12, 1)  # 青云宗：淡墨蓝
	elif "dark" in path or "forest" in path or "path" in path:
		return Color(0.03, 0.05, 0.03, 1)  # 暗林/山路：暗绿
	elif "mountain" in path or "cliff" in path:
		return Color(0.06, 0.05, 0.08, 1)  # 山崖：暗灰
	elif "cave" in path or "abyss" in path or "cavern" in path:
		return Color(0.02, 0.02, 0.04, 1)  # 洞穴/深渊
	elif "meditation" in path or "chamber" in path:
		return Color(0.04, 0.03, 0.08, 1)  # 修炼室：深紫
	elif "breakthrough" in path:
		return Color(0.08, 0.06, 0.02, 1)  # 突破：金光
	elif "gate" in path:
		return Color(0.06, 0.08, 0.1, 1)  # 宗门入口
	elif "clearing" in path or "battle" in path:
		return Color(0.07, 0.04, 0.04, 1)  # 战后空地：暗红
	elif "world" in path or "horizon" in path:
		return Color(0.05, 0.06, 0.1, 1)  # 远景：天蓝
	elif "temple" in path or "ruin" in path:
		return Color(0.05, 0.04, 0.06, 1)  # 遗迹
	elif "cabin" in path or "shack" in path:
		return Color(0.06, 0.05, 0.03, 1)  # 茅屋：暖棕
	else:
		return Color(0.04, 0.06, 0.1, 1)  # 默认


func _process(delta: float) -> void:
	if is_typing:
		type_timer += delta
		while type_timer >= type_speed and char_index < full_text.length():
			type_timer -= type_speed
			char_index += 1
			text_label.text = full_text.substr(0, char_index)
			# 剧情文字音效已移除
		
		if char_index >= full_text.length():
			is_typing = false
			text_label.text = full_text
			_show_frame_controls()


func _show_frame_controls() -> void:
	var scenes_array = current_event.get("scenes", [])
	if current_frame_index >= scenes_array.size():
		return

	var frame = scenes_array[current_frame_index]
	# 记录 choices 供点击空白时自动应用（不渲染按钮）
	pending_choices = frame.get("choices", [])
	# 永远显示"点击继续"，按钮全部去掉
	continue_hint.visible = true


func _input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed:
		if is_typing:
			is_typing = false
			text_label.text = full_text
			_show_frame_controls()
		elif continue_hint.visible:
			_advance_frame()


## 点击空白推进：若当前帧有 choices，自动选第一个（应用 effects + next_event_id），否则下一帧
func _advance_frame() -> void:
	if not pending_choices.is_empty():
		var first: Dictionary = pending_choices[0]
		pending_choices = []
		_on_choice_selected(first.get("effects", []), first.get("next_event_id", ""))
		return
	current_frame_index += 1
	_show_frame()


func _on_choice_selected(effects: Array, next_event_id: String) -> void:
	for eff in effects:
		_execute_event_effect(eff)
	
	choices_container.visible = false
	
	if not next_event_id.is_empty():
		current_event = ContentRegistry.get_event(next_event_id)
		if current_event.is_empty():
			_end_event()
			return
		current_frame_index = 0
		_show_frame()
	else:
		current_frame_index += 1
		_show_frame()


func _execute_event_effect(eff: Dictionary) -> void:
	var kind = eff.get("kind", "")
	match kind:
		"set_var":
			GameState.variables[eff.get("key", "")] = eff.get("value", null)
			EventBus.story_variable_changed.emit(eff.get("key", ""), eff.get("value", null))
		"add_item":
			var id = eff.get("id", "")
			var type = eff.get("type", "card")
			# 处理technique类型的前缀
			if id.begins_with("technique_"):
				id = id.replace("technique_", "")
				type = "technique"
			# 用 if/elif 代替嵌套 match（GDScript 对 match 分支内直接嵌套 match 的解析有歧义）
			if type == "card":
				GameState.add_card_to_deck(id)
			elif type == "relic":
				# 存入owned_relics，可在法宝界面装备
				var owned: Array = GameState.variables.get("owned_relics", [])
				if id not in owned:
					owned.append(id)
				GameState.variables["owned_relics"] = owned
			elif type == "elixir":
				GameState.add_elixir(id)
			elif type == "technique":
				# 功法已经通过new_game初始化，这里不重复添加
				pass
		"add_hp":
			GameState.hp = min(GameState.max_hp, GameState.hp + eff.get("amount", 0))
		"add_lingqi":
			GameState.lingqi += eff.get("amount", 0)


func _end_event() -> void:
	# 标记事件为已播放
	_mark_event_played(current_event.get("id", ""))
	# 离开剧情场景前停掉配音
	AudioManager.stop_voice()

	EventBus.story_event_ended.emit(current_event.get("id", ""))
	SaveService.save_game()
	
	var event_id = current_event.get("id", "")
	
	# 检查是否有指定跳转目标（如：intro → reward）
	if GameState.variables.has("after_story_goto"):
		var goto: String = GameState.variables.get("after_story_goto", "")
		GameState.variables.erase("after_story_goto")
		match goto:
			"reward":
				get_tree().change_scene_to_file("res://scenes/RewardScene.tscn")
				return
			"map":
				get_tree().change_scene_to_file("res://scenes/WorldMapScene.tscn")
				return
	
	# 冲突瓶颈剧情播放后，执行突破判定
	if event_id == "pre_breakthrough":
		GameState.variables.erase("pre_breakthrough_pending")
		get_tree().change_scene_to_file("res://scenes/WorldMapScene.tscn")
		return
	
	# 突破成功剧情
	if event_id == "post_breakthrough_ok":
		get_tree().change_scene_to_file("res://scenes/BreakthroughScene.tscn")
		return
	
	# 突破失败剧情
	if event_id == "post_breakthrough_fail":
		get_tree().change_scene_to_file("res://scenes/WorldMapScene.tscn")
		return

	# 最终boss通关剧情播完，尝试进入下一境界；失败则弹结算面板
	if event_id == "post_boss":
		if GameState.advance_to_next_realm():
			SaveService.save_game()
			get_tree().change_scene_to_file("res://scenes/WorldMapScene.tscn")
			return
		_show_endgame_panel()
		return

	# 检查是否需要转入战斗（pre_boss事件后）
	if GameState.variables.has("post_boss_enemy"):
		GameState.next_enemy_id = GameState.variables.get("post_boss_enemy", "")
		GameState.next_node_type = "BOSS"
		GameState.variables.erase("post_boss_enemy")
		get_tree().change_scene_to_file("res://scenes/BattleScene.tscn")
		return

	get_tree().change_scene_to_file("res://scenes/WorldMapScene.tscn")


## 最终boss通关后的结算面板：黑色弹窗 + 金色按钮（返回主菜单 / 退出游戏）
func _show_endgame_panel() -> void:
	# 隐藏继续提示，防止点击穿透推进剧情
	continue_hint.visible = false
	choices_container.visible = false

	# 半透明黑色遮罩
	var overlay := ColorRect.new()
	overlay.name = "EndgameOverlay"
	overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	overlay.color = Color(0, 0, 0, 0.85)
	overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(overlay)

	# 居中黑色面板
	var panel := PanelContainer.new()
	panel.set_anchors_preset(Control.PRESET_CENTER)
	panel.custom_minimum_size = Vector2(560, 280)
	panel.position = -panel.custom_minimum_size / 2.0
	var panel_style := StyleBoxFlat.new()
	panel_style.bg_color = Color(0, 0, 0, 0.95)
	panel_style.border_color = Color(0.91, 0.84, 0.64, 1)
	panel_style.set_border_width_all(3)
	panel_style.set_corner_radius_all(18)
	panel_style.set_content_margin_all(28)
	panel.add_theme_stylebox_override("panel", panel_style)
	overlay.add_child(panel)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 22)
	vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	panel.add_child(vbox)

	var gold := Color(0.91, 0.84, 0.64, 1)
	var title := Label.new()
	title.text = "★ 通关·筑基已成 ★"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 34)
	title.add_theme_color_override("font_color", gold)
	vbox.add_child(title)

	var subtitle := Label.new()
	subtitle.text = "这一世，你已在练气之境刻下了自己的名字。"
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	subtitle.add_theme_font_size_override("font_size", 20)
	subtitle.add_theme_color_override("font_color", Color(0.85, 0.80, 0.65, 0.9))
	vbox.add_child(subtitle)

	var btn_home := _make_endgame_button("返回游戏主菜单")
	btn_home.pressed.connect(func():
		get_tree().change_scene_to_file("res://scenes/BootScene.tscn")
	)
	vbox.add_child(btn_home)

	var btn_quit := _make_endgame_button("退出游戏")
	btn_quit.pressed.connect(func():
		get_tree().quit()
	)
	vbox.add_child(btn_quit)


## 结算面板按钮：黑底金字
func _make_endgame_button(label_text: String) -> Button:
	var btn := Button.new()
	btn.text = label_text
	btn.custom_minimum_size = Vector2(0, 56)
	var gold := Color(0.91, 0.84, 0.64, 1)
	var style_normal := StyleBoxFlat.new()
	style_normal.bg_color = Color(0, 0, 0, 0.9)
	style_normal.border_color = Color(0.91, 0.84, 0.64, 0.8)
	style_normal.set_border_width_all(2)
	style_normal.set_corner_radius_all(10)
	style_normal.set_content_margin_all(12)
	var style_hover := style_normal.duplicate()
	style_hover.bg_color = Color(0.12, 0.10, 0.05, 0.95)
	style_hover.border_color = gold
	var style_pressed := style_normal.duplicate()
	style_pressed.bg_color = Color(0.20, 0.16, 0.08, 1)
	btn.add_theme_stylebox_override("normal", style_normal)
	btn.add_theme_stylebox_override("hover", style_hover)
	btn.add_theme_stylebox_override("pressed", style_pressed)
	btn.add_theme_font_size_override("font_size", 24)
	btn.add_theme_color_override("font_color", gold)
	btn.add_theme_color_override("font_hover_color", gold)
	btn.add_theme_color_override("font_pressed_color", gold)
	return btn
