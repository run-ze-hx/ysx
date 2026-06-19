extends Control
## 奖励场景 - 开局选择一项增益 / 精英怪胜利后选择一项奖励

@onready var title_label: Label = $TitleLabel
@onready var subtitle_label: Label = $SubtitleLabel
@onready var choices_container: VBoxContainer = $ChoicesContainer

const PARCHMENT_INK := Color(0.30, 0.20, 0.10, 1)

func _ready() -> void:
	_setup_ui()
	_create_choices()
	AudioManager.play_bgm("cover")


func _setup_ui() -> void:
	title_label.add_theme_color_override("font_color", PARCHMENT_INK)
	subtitle_label.add_theme_color_override("font_color", PARCHMENT_INK)


func _create_choices() -> void:
	for child in choices_container.get_children():
		child.queue_free()

	# 根据来源决定选项
	var source: String = GameState.variables.get("reward_source", "start")
	GameState.variables.erase("reward_source")

	var choices = []

	if source == "elite":
		# 精英怪胜利后的6个选项（含火焰亲和特殊奖励）
		title_label.text = "战果收获"
		subtitle_label.text = "击败精英怪后，选择一项奖励..."
		choices = [
			{"text": "❤ 提升10点最大生命值", "desc": "最大生命+10，当前HP也+10",
			 "effect": "max_hp"},
			{"text": "⚡ 增加一点法力", "desc": "每回合真元上限+1（可多打出1张手牌）",
			 "effect": "mana"},
			{"text": "🔥 增加5点火球术伤害", "desc": "火球术基础伤害+5",
			 "effect": "fireball_damage"},
			{"text": "🔥 增加1点灼烧伤害", "desc": "灼烧效果每回合伤害+1",
			 "effect": "burn_damage"},
			{"text": "⚡ 提升5点闪电功法伤害", "desc": "雷属性攻击牌伤害+5",
			 "effect": "lightning_damage"},
			{"text": "🔥 火焰亲和", "desc": "火属性手牌真元消耗-1（最低0），流派核心天赋",
			 "effect": "fire_affinity"},
			{"text": "💰 获得100灵石", "desc": "灵石+100，可用于商店购买法宝和功法",
			 "effect": "lingqi_100"},
		]
	else:
		# 开局奖励的3个选项
		title_label.text = "天降机缘"
		subtitle_label.text = "长辈传功，选择一项增益..."
		choices = [
			{"text": "❤ 提升10点最大生命值", "desc": "最大生命+10，当前HP也+10",
			 "effect": "max_hp"},
			{"text": "⚡ 增加一点每回合法力", "desc": "每回合真元上限+1（可多打出1张手牌）",
			 "effect": "mana"},
			{"text": "💰 获得200灵石", "desc": "灵石+200，可用于商店购买法宝和功法",
			 "effect": "lingqi"},
		]

	for choice in choices:
		var btn = Button.new()
		btn.text = choice["text"]
		btn.custom_minimum_size = Vector2(400, 55)
		btn.add_theme_font_size_override("font_size", 22)
		btn.add_theme_color_override("font_color", PARCHMENT_INK)
		btn.add_theme_color_override("font_hover_color", Color(0.50, 0.35, 0.15, 1))
		btn.add_theme_color_override("font_pressed_color", Color.WHITE)
		# 黄皮纸风格按钮
		var btn_style := StyleBoxFlat.new()
		btn_style.bg_color = Color(0.75, 0.65, 0.50, 0.9)
		btn_style.border_color = Color(0.45, 0.35, 0.25, 1)
		btn_style.border_width_left = 2
		btn_style.border_width_right = 2
		btn_style.border_width_top = 2
		btn_style.border_width_bottom = 2
		btn_style.corner_radius_top_left = 8
		btn_style.corner_radius_top_right = 8
		btn_style.corner_radius_bottom_left = 8
		btn_style.corner_radius_bottom_right = 8
		btn.add_theme_stylebox_override("normal", btn_style)

		var hover_style := StyleBoxFlat.new()
		hover_style.bg_color = Color(0.85, 0.75, 0.60, 0.95)
		hover_style.border_color = Color(0.55, 0.45, 0.30, 1)
		hover_style.border_width_left = 3
		hover_style.border_width_right = 3
		hover_style.border_width_top = 3
		hover_style.border_width_bottom = 3
		hover_style.corner_radius_top_left = 8
		hover_style.corner_radius_top_right = 8
		hover_style.corner_radius_bottom_left = 8
		hover_style.corner_radius_bottom_right = 8
		btn.add_theme_stylebox_override("hover", hover_style)

		var pressed_style := StyleBoxFlat.new()
		pressed_style.bg_color = Color(0.65, 0.55, 0.40, 1)
		pressed_style.border_color = Color(0.35, 0.25, 0.15, 1)
		pressed_style.border_width_left = 2
		pressed_style.border_width_right = 2
		pressed_style.border_width_top = 2
		pressed_style.border_width_bottom = 2
		pressed_style.corner_radius_top_left = 8
		pressed_style.corner_radius_top_right = 8
		pressed_style.corner_radius_bottom_left = 8
		pressed_style.corner_radius_bottom_right = 8
		btn.add_theme_stylebox_override("pressed", pressed_style)

		btn.pressed.connect(_on_choice.bind(choice["effect"]))
		choices_container.add_child(btn)

		# 描述文字
		var desc_label = Label.new()
		desc_label.text = choice["desc"]
		desc_label.add_theme_font_size_override("font_size", 14)
		desc_label.add_theme_color_override("font_color", Color(0.40, 0.30, 0.20, 0.7))
		desc_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		choices_container.add_child(desc_label)


func _on_choice(effect: String) -> void:
	match effect:
		"max_hp":
			GameState.max_hp += 10
			GameState.hp += 10
			print("[RewardScene] 选择：最大生命值+10 → HP=%d/%d" % [GameState.hp, GameState.max_hp])
		"mana":
			GameState.mana_bonus += 1
			print("[RewardScene] 选择：每回合法力+1 → mana=%d" % GameState.get_current_mana())
		"lingqi":
			GameState.lingqi += 200
			print("[RewardScene] 选择：灵石+200 → lingqi=%d" % GameState.lingqi)
		"lingqi_100":
			GameState.lingqi += 100
			print("[RewardScene] 选择：灵石+100 → lingqi=%d" % GameState.lingqi)
		"fireball_damage":
			var current_bonus: int = GameState.variables.get("fireball_damage_bonus", 0)
			GameState.variables["fireball_damage_bonus"] = current_bonus + 5
			print("[RewardScene] 选择：火球伤害+5 → bonus=%d" % (current_bonus + 5))
		"burn_damage":
			var current_bonus: int = GameState.variables.get("burn_damage_bonus", 0)
			GameState.variables["burn_damage_bonus"] = current_bonus + 1
			print("[RewardScene] 选择：灼烧伤害+1 → bonus=%d" % (current_bonus + 1))
		"lightning_damage":
			var current_bonus: int = GameState.variables.get("lightning_damage_bonus", 0)
			GameState.variables["lightning_damage_bonus"] = current_bonus + 5
			print("[RewardScene] 选择：闪电伤害+5 → bonus=%d" % (current_bonus + 5))
		"fire_affinity":
			GameState.variables["fire_affinity"] = true
			print("[RewardScene] 选择：火焰亲和 → 火属性手牌消耗-1")

	SaveService.save_game()
	_proceed()


func _proceed() -> void:
	# 奖励选择后，回到地图
	get_tree().change_scene_to_file("res://scenes/WorldMapScene.tscn")
