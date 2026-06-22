extends Control
## 奖励场景 - 开局选择一项增益 / 精英怪胜利后选择一项奖励

@onready var title_label: Label = $TitleLabel
@onready var subtitle_label: Label = $SubtitleLabel
@onready var choices_container: VBoxContainer = $ChoicesContainer

const PARCHMENT_INK := Color(0.30, 0.20, 0.10, 1)

func _ready() -> void:
	_setup_ui()
	_create_choices()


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
	var has_school: bool = GameState.variables.has("player_school")
	var school_id: String = str(GameState.variables.get("player_school", ""))

	if source == "elite":
		title_label.text = "战果收获"
		if not has_school:
			# 首次精英：选择流派（核心天赋）
			subtitle_label.text = "击败首个精英，选择本命修行流派……"
			choices = [
				{"text": "🔥 炎帝流（火）", "desc": "火属性牌伤害+30%，获得 2 张【火球术】+1 张【烈焰连斩】",
				 "effect": "school_fire"},
				{"text": "⚡ 雷霆流（雷）", "desc": "雷属性牌伤害+30%，获得 2 张【雷霆斩】+1 张【天雷劫】",
				 "effect": "school_lightning"},
				{"text": "❄ 玄冰流（冰）", "desc": "冰属性牌伤害+30%，获得 2 张【寒冰刺】+1 张【寒霜阵】",
				 "effect": "school_ice"},
				{"text": "⚔ 剑修流（无属性）", "desc": "攻击牌+2 固定伤害，获得 1 张【破绽打击】+1 张【万剑归宗】",
				 "effect": "school_sword"},
				{"text": "☯ 招架流（防御反击）", "desc": "每回合首张【见切】免耗真元，获得 2 张【见切】+1 张【玄武盾】",
				 "effect": "school_parry"},
			]
		else:
			# 后续精英：流派强化（按当前流派给3选1）
			subtitle_label.text = "战胜精英！选择一项流派强化……"
			choices = _get_school_upgrade_choices(school_id)
			# 追加 2 个通用选项（流派强化里已有 +15 HP，这里不重复给 max_hp）
			choices.append({
				"text": "🔥 灵力激增（所有伤害+10%）", "desc": "全局伤害倍率 ×1.1（可叠加）",
				"effect": "damage_mult_small"
			})
			choices.append({
				"text": "💰 获得200灵石", "desc": "灵石+200，可用于商店购买法宝和功法",
				"effect": "lingqi"
			})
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
		"damage_mult":
			var current_mult: float = float(GameState.variables.get("player_damage_mult", 1.0))
			var new_mult: float = current_mult * 1.25
			GameState.variables["player_damage_mult"] = new_mult
			print("[RewardScene] 选择：伤害倍率×1.25 → mult=%.3f" % new_mult)
		"damage_mult_small":
			var cur_mult: float = float(GameState.variables.get("player_damage_mult", 1.0))
			var new_mult: float = cur_mult * 1.10
			GameState.variables["player_damage_mult"] = new_mult
			print("[RewardScene] 选择：伤害倍率×1.10 → mult=%.3f" % new_mult)
		"fire_affinity":
			GameState.variables["fire_affinity"] = true
			print("[RewardScene] 选择：火焰亲和 → 火属性手牌消耗-1")
		"block_mult":
			var current_block_mult: float = float(GameState.variables.get("player_block_mult", 1.0))
			var new_block_mult: float = current_block_mult * 1.3
			GameState.variables["player_block_mult"] = new_block_mult
			print("[RewardScene] 选择：护盾倍率×1.3 → mult=%.3f" % new_block_mult)
		# === 流派选择（首次精英） ===
		"school_fire":
			_choose_school("fire", ["fireball", "fireball", "lieyanlianzhan"], 1.3, "fire")
		"school_lightning":
			_choose_school("lightning", ["leitingzhan", "leitingzhan", "tianleijie"], 1.3, "lightning")
		"school_ice":
			_choose_school("ice", ["hanbingci", "hanbingci", "hanshuangzhen"], 1.3, "ice")
		"school_sword":
			_choose_school("sword", ["poxiandaji", "wanjianganguizong"], 1.0, "none")
			# 剑修流额外：所有攻击牌+2固定伤害（通过 attack_bonus 变量）
			GameState.variables["school_sword_attack_bonus"] = 2
		"school_parry":
			_choose_school("parry", ["jianchi", "jianchi", "xuanwudun"], 1.0, "none")
			GameState.variables["school_parry_free_first"] = true
		# === 流派强化（后续精英） ===
		"upgrade_school_damage":
			var school: String = str(GameState.variables.get("player_school", ""))
			var mult_key: String = "school_" + school + "_damage_mult"
			var cur: float = float(GameState.variables.get(mult_key, 1.0))
			GameState.variables[mult_key] = cur * 1.2
			print("[RewardScene] 流派[%s]伤害倍率 ×1.2 → %.3f" % [school, cur * 1.2])
		"upgrade_add_card":
			# 再加一张流派专属卡
			var bonus_card: String = str(GameState.variables.get("school_signature_card", ""))
			if bonus_card != "":
				GameState.add_card_to_deck(bonus_card)
				print("[RewardScene] 获得1张流派专属卡: %s" % bonus_card)
		"upgrade_max_hp":
			GameState.max_hp += 15
			GameState.hp += 15
			print("[RewardScene] 选择：最大生命值+15")

	SaveService.save_game()
	_proceed()


## 选定流派：记录到 player_school，加成专属倍率，把流派卡加入牌组
func _choose_school(school: String, cards: Array, damage_mult: float, element: String) -> void:
	GameState.variables["player_school"] = school
	GameState.variables["school_element"] = element
	GameState.variables["school_" + school + "_damage_mult"] = damage_mult
	# 记录流派专属"签名卡"（后续升级时再送一张）
	if cards.size() > 0:
		GameState.variables["school_signature_card"] = cards[0]
	for card_id in cards:
		GameState.add_card_to_deck(card_id)
	print("[RewardScene] 选择流派: %s (×%.2f), 加入卡牌: %s" % [school, damage_mult, str(cards)])


## 返回当前流派的3个强化选项
func _get_school_upgrade_choices(school_id: String) -> Array:
	var school_name: String = ""
	match school_id:
		"fire": school_name = "炎帝流"
		"lightning": school_name = "雷霆流"
		"ice": school_name = "玄冰流"
		"sword": school_name = "剑修流"
		"parry": school_name = "招架流"
		_: school_name = "本命流派"
	return [
		{"text": "★ %s 伤害+20%%" % school_name, "desc": "本流派属性牌伤害倍率 ×1.2（可叠加）",
		 "effect": "upgrade_school_damage"},
		{"text": "✦ 获得1张流派专属卡", "desc": "把流派签名卡再加入牌组",
		 "effect": "upgrade_add_card"},
		{"text": "❤ 提升15点最大生命值", "desc": "最大生命+15，当前HP也+15",
		 "effect": "upgrade_max_hp"},
	]


func _proceed() -> void:
	# 奖励选择后，回到地图
	get_tree().change_scene_to_file("res://scenes/WorldMapScene.tscn")
