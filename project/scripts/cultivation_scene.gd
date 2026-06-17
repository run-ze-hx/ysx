extends Control
## 修炼场景 - 升功法、装备法宝、使用灵药

@onready var title_label: Label = $TitleLabel
@onready var status_label: RichTextLabel = $StatusPanel/StatusLabel
@onready var action_label: Label = $ActionPanel/ActionLabel
@onready var detail_label: RichTextLabel = $DetailPanel/DetailLabel
@onready var upgrade_tech_btn: Button = $ActionPanel/UpgradeTechBtn
@onready var equip_relic_btn: Button = $ActionPanel/EquipRelicBtn
@onready var use_elixir_btn: Button = $ActionPanel/UseElixirBtn
@onready var back_btn: Button = $BackBtn

var current_mode: String = "idle"  # idle, upgrade_tech, equip_relic, use_elixir

func _ready() -> void:
	_setup_ui()
	_connect_signals()
	_update_status()
	AudioManager.play_bgm("cover")


func _setup_ui() -> void:
	title_label.add_theme_font_size_override("font_size", 24)
	action_label.add_theme_font_size_override("font_size", 18)
	UITheme.style_as_primary(upgrade_tech_btn)
	UITheme.style_as_primary(equip_relic_btn)
	UITheme.style_as_primary(use_elixir_btn)
	UITheme.style_as_secondary(back_btn)
	for btn in [upgrade_tech_btn, equip_relic_btn, use_elixir_btn, back_btn]:
		btn.add_theme_font_size_override("font_size", 14)


func _connect_signals() -> void:
	upgrade_tech_btn.pressed.connect(_on_upgrade_tech)
	equip_relic_btn.pressed.connect(_on_equip_relic)
	use_elixir_btn.pressed.connect(_on_use_elixir)
	back_btn.pressed.connect(_on_back)


func _clear_dynamic_buttons() -> void:
	for child in detail_label.get_parent().get_children():
		if child is Button and child not in [upgrade_tech_btn, equip_relic_btn, use_elixir_btn]:
			child.queue_free()


func _update_status() -> void:
	var realm = ContentRegistry.get_realm(GameState.realm_id)
	var realm_name = realm.get("name", "练气") if not realm.is_empty() else "练气"
	
	var text = "[color=cyan]%s 第%d层[/color]\n\n" % [realm_name, GameState.realm_layer]
	text += "[color=green]HP: %d/%d[/color]\n" % [GameState.hp, GameState.max_hp]
	text += "[color=yellow]灵气: %d[/color]\n\n" % GameState.lingqi
	
	# 功法
	text += "[color=purple]功法:[/color]\n"
	for tech_data in GameState.techniques:
		var tech = ContentRegistry.get_technique(tech_data.get("id", ""))
		var name = tech.get("name", tech_data.get("id", "?"))
		var lvl = tech_data.get("level", 0)
		var battles = tech_data.get("battles_since_last_bt", 0)
		text += "  %s L%d (战后%d次)\n" % [name, lvl, battles]
	
	# 装备
	text += "\n[color=orange]法宝 (%d/3):[/color]\n" % GameState.relics_equipped.size()
	for rid in GameState.relics_equipped:
		var relic = ContentRegistry.get_relic(rid)
		text += "  %s\n" % relic.get("name", rid)
	
	# 灵宠
	text += "\n[color=cyan]灵宠:[/color]\n"
	if GameState.spirit_id.is_empty():
		text += "  无\n"
	else:
		var spirit = ContentRegistry.get_spirit(GameState.spirit_id)
		text += "  %s\n" % spirit.get("name", GameState.spirit_id)
	
	# 灵药
	text += "\n[color=green]灵药:[/color]\n"
	if GameState.elixirs.is_empty():
		text += "  无\n"
	else:
		for e in GameState.elixirs:
			var elixir = ContentRegistry.get_elixir(e.get("id", ""))
			text += "  %s ×%d\n" % [elixir.get("name", e.get("id", "?")), e.get("count", 0)]
	
	# Debuff
	if not GameState.debuffs.is_empty():
		text += "\n[color=red]Debuff:[/color]\n"
		for d in GameState.debuffs:
			var name = _get_debuff_name(d.get("id", ""))
			text += "  %s ×%d\n" % [name, d.get("stacks", 1)]
	
	status_label.text = text


func _on_upgrade_tech() -> void:
	current_mode = "upgrade_tech"
	var text = "[color=purple]选择功法升级:[/color]\n\n"
	
	for i in range(GameState.techniques.size()):
		var tech_data = GameState.techniques[i]
		var tech = ContentRegistry.get_technique(tech_data.get("id", ""))
		if tech.is_empty():
			continue
		
		var name = tech.get("name", "?")
		var current_level = tech_data.get("level", 0)
		var max_levels = tech.get("levels", []).size()
		var battles = tech_data.get("battles_since_last_bt", 0)
		var costs = tech.get("breakthrough_cost", [10, 15, 20, 25, 30])
		
		if current_level >= max_levels:
			text += "%d. %s [color=yellow]已满级[/color]\n" % [i + 1, name]
		elif battles < 1:
			text += "%d. %s L%d→L%d [color=gray]需先战斗[/color]\n" % [
				i + 1, name, current_level, current_level + 1
			]
		else:
			var cost = costs[current_level] if current_level < costs.size() else 10
			var can_afford = GameState.lingqi >= cost
			text += "%d. %s L%d→L%d (%d灵气) %s\n" % [
				i + 1, name, current_level, current_level + 1, cost,
				"[color=green]✓[/color]" if can_afford else "[color=red]✗[/color]"
			]
	
	text += "\n[color=gray]输入功法序号升级 (1/2)，或按返回[/color]"
	detail_label.text = text
	
	# 暂时用简单的按钮选择
	_setup_tech_upgrade_buttons()


func _setup_tech_upgrade_buttons() -> void:
	# 清除旧按钮
	_clear_dynamic_buttons()
	
	for i in range(GameState.techniques.size()):
		var tech_data = GameState.techniques[i]
		var tech = ContentRegistry.get_technique(tech_data.get("id", ""))
		if tech.is_empty():
			continue
		
		var current_level = tech_data.get("level", 0)
		var max_levels = tech.get("levels", []).size()
		var battles = tech_data.get("battles_since_last_bt", 0)
		
		if current_level >= max_levels or battles < 1:
			continue
		
		var costs = tech.get("breakthrough_cost", [10, 15, 20, 25, 30])
		var cost = costs[current_level] if current_level < costs.size() else 10
		
		var btn = Button.new()
		btn.text = "%s L%d→L%d (%d灵气)" % [
			tech.get("name", "?"), current_level, current_level + 1, cost
		]
		btn.add_theme_font_size_override("font_size", 14)
		UITheme.style_as_small(btn)
		if GameState.lingqi < cost:
			btn.disabled = true
			btn.modulate.a = 0.5
		btn.pressed.connect(_do_upgrade_tech.bind(i, cost))
		
		var parent = detail_label.get_parent()
		parent.add_child(btn)
		btn.position = Vector2(10, 180 + i * 40)
		btn.size = Vector2(360, 35)


func _do_upgrade_tech(index: int, cost: int) -> void:
	if GameState.lingqi < cost:
		return
	
	GameState.lingqi -= cost
	GameState.techniques[index]["level"] += 1
	GameState.techniques[index]["battles_since_last_bt"] = 0
	
	var tech_data = GameState.techniques[index]
	var tech = ContentRegistry.get_technique(tech_data.get("id", ""))
	EventBus.technique_level_up.emit(tech_data.get("id", ""), tech_data.get("level", 0))
	
	print("[Cultivation] %s 升至 L%d" % [tech.get("name", "?"), tech_data.get("level", 0)])
	
	SaveService.save_game()
	_update_status()
	_on_upgrade_tech()  # 刷新列表


func _on_equip_relic() -> void:
	current_mode = "equip_relic"
	var text = "[color=orange]法宝管理:[/color]\n\n"
	
	# 已装备
	text += "已装备:\n"
	if GameState.relics_equipped.is_empty():
		text += "  无\n"
	else:
		for i in range(GameState.relics_equipped.size()):
			var rid = GameState.relics_equipped[i]
			var relic = ContentRegistry.get_relic(rid)
			text += "  %d. %s - %s\n" % [
				i + 1, relic.get("name", rid), relic.get("description", "")
			]
	
	text += "\n[color=gray]MVP: 法宝通过战斗掉落获取[/color]"
	detail_label.text = text


func _on_use_elixir() -> void:
	current_mode = "use_elixir"
	var text = "[color=green]使用灵药:[/color]\n\n"
	
	if GameState.elixirs.is_empty():
		text += "没有灵药可用"
		detail_label.text = text
		return
	
	# 清除旧按钮
	_clear_dynamic_buttons()
	
	for i in range(GameState.elixirs.size()):
		var e = GameState.elixirs[i]
		var elixir = ContentRegistry.get_elixir(e.get("id", ""))
		if elixir.is_empty():
			continue
		
		var name = elixir.get("name", "?")
		var count = e.get("count", 0)
		var desc = elixir.get("description", "")
		var use_ctx = elixir.get("use_context", "WORLD")
		
		if use_ctx == "BATTLE":
			text += "%s ×%d [color=gray](仅战斗中可用)[/color]\n" % [name, count]
			continue
		
		text += "%s ×%d: %s\n" % [name, count, desc]
		
		var btn = Button.new()
		btn.text = "使用 %s" % name
		btn.add_theme_font_size_override("font_size", 12)
		UITheme.style_as_small(btn)
		btn.pressed.connect(_do_use_elixir.bind(i))
		var parent = detail_label.get_parent()
		parent.add_child(btn)
		btn.position = Vector2(10, 180 + i * 35)
		btn.size = Vector2(360, 30)
	
	detail_label.text = text


func _do_use_elixir(index: int) -> void:
	if index >= GameState.elixirs.size():
		return
	
	var e = GameState.elixirs[index]
	var elixir = ContentRegistry.get_elixir(e.get("id", ""))
	if elixir.is_empty():
		return
	
	# 执行效果
	var effects = elixir.get("effects", [])
	for eff in effects:
		_execute_world_effect(eff)
	
	# 减少数量
	GameState.remove_elixir(e.get("id", ""))
	EventBus.elixir_used.emit(e.get("id", ""))
	
	print("[Cultivation] 使用了 %s" % elixir.get("name", "?"))
	SaveService.save_game()
	_update_status()
	_on_use_elixir()


func _execute_world_effect(eff: Dictionary) -> void:
	var kind = eff.get("kind", "")
	var amount = eff.get("amount", 0)
	match kind:
		"HEAL":
			GameState.hp = min(GameState.max_hp, GameState.hp + amount)
		"ADD_LINGQI":
			GameState.lingqi += amount
		"ADD_MAX_HP":
			GameState.max_hp += amount
			GameState.hp += amount
		"REMOVE_STATUS":
			GameState.remove_debuff(eff.get("status_id", ""))


func _get_debuff_name(debuff_id: String) -> String:
	match debuff_id:
		"qing_shang": return "轻伤"
		"zhong_shang": return "重伤"
		"neishang": return "内伤"
		"xin_shang": return "心伤"
		_: return debuff_id


func _on_back() -> void:
	get_tree().change_scene_to_file("res://scenes/WorldMapScene.tscn")
