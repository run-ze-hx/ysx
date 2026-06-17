extends Control
## 世界地图场景 - 节点选择与进度推进

@onready var title_label: Label = $TitleLabel
@onready var info_panel: Panel = $InfoPanel
@onready var realm_info: Label = $InfoPanel/RealmInfo
@onready var tech_info: Label = $InfoPanel/TechInfo
@onready var cultivate_btn: Button = $InfoPanel/CultivateBtn
@onready var node_container: Control = $NodeContainer
@onready var detail_panel: Panel = $NodeDetailPanel
@onready var detail_label: Label = $NodeDetailPanel/NodeDetailLabel
@onready var enter_btn: Button = $NodeDetailPanel/EnterBtn

# 地图节点
var map_nodes: Array[Dictionary] = []
var node_buttons: Array[Control] = []
var selected_node: Dictionary = {}
var current_layer_nodes: Array[Dictionary] = []

func _ready() -> void:
	_setup_ui()
	_connect_signals()
	_generate_map()
	# 世界地图播放封面BGM作为背景音乐
	AudioManager.play_bgm("cover")


func _setup_ui() -> void:
	title_label.add_theme_font_size_override("font_size", 22)
	realm_info.add_theme_font_size_override("font_size", 14)
	tech_info.add_theme_font_size_override("font_size", 14)
	UITheme.style_as_primary(enter_btn)
	enter_btn.add_theme_font_size_override("font_size", 18)
	UITheme.style_as_large(cultivate_btn)
	cultivate_btn.add_theme_font_size_override("font_size", 16)
	detail_label.add_theme_font_size_override("font_size", 14)
	_update_info_panel()


func _connect_signals() -> void:
	enter_btn.pressed.connect(_on_enter_node)
	cultivate_btn.pressed.connect(_on_cultivate)


func _generate_map() -> void:
	# 清除旧节点
	for btn in node_buttons:
		btn.queue_free()
	node_buttons.clear()
	
	# 根据当前层数生成地图
	var realm = ContentRegistry.get_realm(GameState.realm_id)
	if realm.is_empty():
		realm_info.text = "未知境界"
		return
	
	var total_layers: int = realm.get("total_layers", 20)
	var current: int = GameState.realm_layer
	
	title_label.text = "%s - 第%d层/%d层" % [realm.get("name", "练气"), current, total_layers]
	
	# 生成当前层可选节点
	current_layer_nodes = _generate_layer_nodes(current, total_layers)
	
	# 布局节点
	_layout_nodes()
	_update_info_panel()


func _generate_layer_nodes(layer: int, total: int) -> Array[Dictionary]:
	var nodes: Array[Dictionary] = []
	
	# 是否是boss层（最后一层）
	if layer >= total:
		# Boss节点
		var realm = ContentRegistry.get_realm(GameState.realm_id)
		nodes.append({
			"id": "boss_node",
			"type": "BOSS",
			"enemy_id": realm.get("boss_id", "magic_robber"),
			"label": "⚔ 瓶颈Boss",
			"description": "冲击瓶颈的最终试炼！",
			"color": Color(0.8, 0.2, 0.2),
			"visited": "boss_node" in GameState.visited_nodes
		})
		# 突破节点
		nodes.append({
			"id": "breakthrough_node",
			"type": "BREAKTHROUGH",
			"enemy_id": "",
			"label": "★ 冲击瓶颈",
			"description": "冲击筑基境界",
			"color": Color(0.9, 0.8, 0.2),
			"visited": "breakthrough_node" in GameState.visited_nodes
		})
	elif layer % 5 == 0 and layer > 0:
		# 每5层精英战
		var elite_enemies = ["snake_demon", "evil_cultivator"]
		var e_id = RNGService.pick_random(elite_enemies)
		nodes.append({
			"id": "elite_%d" % layer,
			"type": "ELITE",
			"enemy_id": e_id if e_id else "snake_demon",
			"label": "💀 精英战",
			"description": "强大的敌人拦住了去路",
			"color": Color(0.7, 0.4, 0.1),
			"visited": false
		})
		# 同时提供一个事件选择
		nodes.append({
			"id": "event_%d" % layer,
			"type": "EVENT",
			"event_id": "",
			"label": "📜 修炼奇遇",
			"description": "发现一处修炼洞府",
			"color": Color(0.2, 0.6, 0.8),
			"visited": false
		})
	else:
		# 普通层：提供战斗节点 + 偶尔事件
		var normal_enemies = ["wolf_demon", "spider_spirit", "tree_spirit", 
							   "stone_gargoyle", "wind_demon", "water_ghost",
							   "fire_crow", "bandit"]
		var enemy_id = RNGService.pick_random(normal_enemies)
		if enemy_id == null: enemy_id = "wolf_demon"
		
		nodes.append({
			"id": "battle_%d" % layer,
			"type": "BATTLE",
			"enemy_id": enemy_id,
			"label": "⚔ %s" % ContentRegistry.get_enemy(enemy_id).get("name", "战斗"),
			"description": "遭遇敌人",
			"color": Color(0.5, 0.3, 0.3),
			"visited": "battle_%d" % layer in GameState.visited_nodes
		})
		
		# 分叉：有一定概率有额外节点
		if RNGService.chance(0.4):
			var extra_type = RNGService.pick_random(["EVENT", "REST", "SHOP"])
			match extra_type:
				"EVENT":
					nodes.append({
						"id": "event_%d" % layer,
						"type": "EVENT",
						"event_id": "",
						"label": "📜 奇遇",
						"description": "发现有趣的事",
						"color": Color(0.2, 0.6, 0.8),
						"visited": false
					})
				"REST":
					nodes.append({
						"id": "rest_%d" % layer,
						"type": "REST",
						"event_id": "",
						"label": "🏔 休息",
						"description": "找到一处安全的地方休息，恢复10HP",
						"color": Color(0.3, 0.7, 0.3),
						"visited": false
					})
				"SHOP":
					nodes.append({
						"id": "shop_%d" % layer,
						"type": "SHOP",
						"event_id": "",
						"label": "🏪 商人",
						"description": "遇到一位游方商修",
						"color": Color(0.8, 0.6, 0.2),
						"visited": false
					})
	
	return nodes


func _layout_nodes() -> void:
	var spacing: float = 160.0
	var start_x: float = 80.0
	var y_pos: float = node_container.size.y * 0.5
	
	for i in range(current_layer_nodes.size()):
		var node_data = current_layer_nodes[i]
		var btn = Button.new()
		btn.custom_minimum_size = Vector2(120, 80)
		btn.text = node_data.get("label", "?")
		btn.add_theme_font_size_override("font_size", 14)
		btn.add_theme_color_override("font_color", node_data.get("color", Color.WHITE))
		
		var pos_x = start_x + i * spacing
		btn.position = Vector2(pos_x, y_pos - 40)
		
		if node_data.get("visited", false):
			btn.modulate.a = 0.4
			btn.disabled = true
		
		var node_id = node_data.get("id", "")
		btn.pressed.connect(_on_node_selected.bind(node_data))
		
		node_container.add_child(btn)
		node_buttons.append(btn)


func _on_node_selected(node_data: Dictionary) -> void:
	selected_node = node_data
	detail_panel.visible = true
	
	var text = ""
	match node_data.get("type", ""):
		"BATTLE", "ELITE", "BOSS":
			var enemy = ContentRegistry.get_enemy(node_data.get("enemy_id", ""))
			text = "类型: %s\n" % node_data.get("type", "战斗")
			text += "敌人: %s\n" % enemy.get("name", "未知")
			text += "HP: %d\n\n" % enemy.get("max_hp", 0)
			text += node_data.get("description", "")
		"EVENT":
			text = "类型: 奇遇事件\n\n"
			text += node_data.get("description", "一段奇妙的遭遇...")
		"REST":
			text = "类型: 休息\n\n"
			text += "恢复10HP，修炼功法"
		"SHOP":
			text = "类型: 商人\n\n"
			text += "购买灵药和法宝"
		"BREAKTHROUGH":
			var realm = ContentRegistry.get_realm(GameState.realm_id)
			var bt_lingqi = realm.get("breakthrough_lingqi", 50)
			var rate = GameState.get_breakthrough_rate()
			
			# 计算额外加成
			var bonus: float = 0.0
			var bonus_desc: String = ""
			for e in GameState.elixirs:
				if e.get("id") == "pozhangedan" and e.get("count", 0) > 0:
					bonus += 0.2
					bonus_desc += "\n  破障丹: +20%"
					break
			if GameState.lingqi > bt_lingqi:
				var extra_lingqi: int = min(GameState.lingqi - bt_lingqi, 40)
				var lingqi_bonus: float = min(extra_lingqi / 20.0 * 0.15, 0.3)
				if lingqi_bonus > 0:
					bonus += lingqi_bonus
					bonus_desc += "\n  投入灵气: +%.0f%%" % [lingqi_bonus * 100]
			if GameState.relics_equipped.size() > 0:
				bonus += GameState.relics_equipped.size() * 0.1
				bonus_desc += "\n  法宝共鸣: +%.0f%%" % [GameState.relics_equipped.size() * 10]
			var final_rate = min(rate + bonus, 0.8)
			
			text = "类型: 冲击瓶颈\n\n"
			text += "需要灵气: %d\n" % bt_lingqi
			text += "当前灵气: %d\n" % GameState.lingqi
			text += "基础成功率: %.0f%%\n" % (rate * 100)
			if bonus > 0:
				text += "加成:%s\n" % bonus_desc
				text += "最终成功率: %.0f%%\n" % (final_rate * 100)
			if GameState.lingqi < bt_lingqi:
				text += "\n[color=red]灵气不足！[/color]"
			else:
				text += "\n[color=green]可以冲击！[/color]"
	
	detail_label.text = text
	enter_btn.text = "进入"


func _on_enter_node() -> void:
	if selected_node.is_empty():
		return
	
	var node_type = selected_node.get("type", "")
	var node_id = selected_node.get("id", "")
	
	GameState.visited_nodes.append(node_id)
	GameState.current_node_id = node_id
	EventBus.node_visited.emit(node_id)
	
	match node_type:
		"BATTLE", "ELITE", "BOSS":
			GameState.next_enemy_id = selected_node.get("enemy_id", "")
			GameState.next_node_type = node_type
			# Boss战前触发剧情事件
			if node_type == "BOSS" and ContentRegistry.events.has("pre_boss"):
				var played = GameState.variables.get("played_events", [])
				if "pre_boss" not in played:
					GameState.variables["force_story_event"] = "pre_boss"
					GameState.variables["post_boss_enemy"] = selected_node.get("enemy_id", "")
					get_tree().change_scene_to_file("res://scenes/StoryScene.tscn")
					return
			get_tree().change_scene_to_file("res://scenes/BattleScene.tscn")
		"EVENT":
			# 简化：随机给奖励
			var reward_type = RNGService.pick_random(["lingqi", "hp", "card"])
			match reward_type:
				"lingqi":
					var amount = RNGService.randi_range(3, 8)
					GameState.lingqi += amount
					_log_event("在修炼洞府中悟道，获得 %d 灵气" % amount)
				"hp":
					var amount = RNGService.randi_range(3, 8)
					GameState.hp = min(GameState.max_hp, GameState.hp + amount)
					_log_event("找到一处灵泉，恢复 %d HP" % amount)
				"card":
					var available_cards = ["lieyanshan", "hanbingci", "leitingzhan", "xuanwudun"]
					var card_id = RNGService.pick_random(available_cards)
					if card_id:
						GameState.add_card_to_deck(card_id)
						_log_event("获得法术: %s" % ContentRegistry.get_card(card_id).get("name", card_id))
			SaveService.save_game()
			_advance_layer()
		"REST":
			GameState.hp = min(GameState.max_hp, GameState.hp + 10)
			_log_event("休息片刻，恢复 10 HP")
			SaveService.save_game()
			_advance_layer()
		"SHOP":
			# 简化商人：用灵气换物品
			_log_event("商人暂时离开，下次再来吧")
			_advance_layer()
		"BREAKTHROUGH":
			var realm = ContentRegistry.get_realm(GameState.realm_id)
			var bt_lingqi = realm.get("breakthrough_lingqi", 50)
			if GameState.lingqi >= bt_lingqi:
				# 先检查是否有突破前剧情
				if ContentRegistry.events.has("pre_breakthrough"):
					var played = GameState.variables.get("played_events", [])
					if "pre_breakthrough" not in played:
						GameState.variables["pre_breakthrough_pending"] = true
						GameState.variables["post_breakthrough_node"] = node_id
						get_tree().change_scene_to_file("res://scenes/StoryScene.tscn")
						return
				_do_breakthrough()
			else:
				_log_event("灵气不足，需要 %d 灵气" % bt_lingqi)
	
	detail_panel.visible = false


func _advance_layer() -> void:
	var realm = ContentRegistry.get_realm(GameState.realm_id)
	var total_layers: int = realm.get("total_layers", 20)
	GameState.realm_layer = min(GameState.realm_layer + 1, total_layers)
	EventBus.realm_layer_changed.emit(GameState.realm_layer)
	SaveService.save_game()
	
	# 检查是否有剧情事件需要触发
	var event_id = _check_story_event()
	if not event_id.is_empty():
		# 传入强制事件ID到叙事场景
		GameState.variables["force_story_event"] = event_id
		get_tree().change_scene_to_file("res://scenes/StoryScene.tscn")
	else:
		_generate_map()


func _on_cultivate() -> void:
	get_tree().change_scene_to_file("res://scenes/CultivationScene.tscn")


## 检查当前进度是否触发剧情事件
func _check_story_event() -> String:
	var battles = GameState.total_battles
	var played = GameState.variables.get("played_events", [])
	
	for event_id in ContentRegistry.events:
		if event_id == "intro":
			continue
		if event_id == "pre_breakthrough":
			continue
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


## 执行突破逻辑
func _do_breakthrough() -> void:
	var realm = ContentRegistry.get_realm(GameState.realm_id)
	var bt_lingqi = realm.get("breakthrough_lingqi", 50)
	
	# 计算可用的加成
	var bonus_rate: float = 0.0
	
	# 破障丹加成
	for i in range(GameState.elixirs.size()):
		var e = GameState.elixirs[i]
		if e.get("id") == "pozhangedan" and e.get("count", 0) > 0:
			bonus_rate += 0.2
			GameState.remove_elixir("pozhangedan")
			_log_event("使用破障丹，冲击成功率 +20%")
			break
	
	# 投入灵气加成（每20灵气+15%，上限+30%）
	var remaining_lingqi: int = GameState.lingqi - bt_lingqi
	var lingqi_for_bt: int = min(remaining_lingqi, 40)
	var lingqi_bonus: float = lingqi_for_bt / 20.0 * 0.15
	lingqi_bonus = min(lingqi_bonus, 0.3)
	if lingqi_for_bt > 0:
		GameState.lingqi -= lingqi_for_bt
		bonus_rate += lingqi_bonus
		_log_event("投入 %d 灵气，冲击成功率 +%.0f%%" % [lingqi_for_bt, lingqi_bonus * 100])
	
	# 法宝损耗加成（每件+10%）
	var relic_count = GameState.relics_equipped.size()
	if relic_count > 0:
		bonus_rate += relic_count * 0.1
		_log_event("法宝共鸣加持，冲击成功率 +%.0f%%" % [relic_count * 10])
	
	GameState.lingqi -= bt_lingqi
	var base_rate = GameState.get_breakthrough_rate()
	var final_rate = min(base_rate + bonus_rate, 0.8)
	
	_log_event("突破判定：基础 %.0f%% + 加成 %.0f%% = %.0f%%" % [base_rate * 100, bonus_rate * 100, final_rate * 100])
	
	if RNGService.chance(final_rate):
		EventBus.breakthrough_succeeded.emit()
		# 检查突破成功剧情
		if ContentRegistry.events.has("post_breakthrough_ok"):
			GameState.variables["breakthrough_result"] = "success"
			get_tree().change_scene_to_file("res://scenes/StoryScene.tscn")
		else:
			get_tree().change_scene_to_file("res://scenes/BreakthroughScene.tscn")
	else:
		EventBus.breakthrough_failed.emit()
		GameState.hp -= 10
		GameState.hp = max(1, GameState.hp)
		GameState.debuffs.append({"id": "xin_shang", "stacks": 1})
		# 检查突破失败剧情
		if ContentRegistry.events.has("post_breakthrough_fail"):
			GameState.variables["breakthrough_result"] = "fail"
			get_tree().change_scene_to_file("res://scenes/StoryScene.tscn")
		else:
			SaveService.save_game()
			_advance_layer()


func _update_info_panel() -> void:
	var realm = ContentRegistry.get_realm(GameState.realm_id)
	var realm_name = realm.get("name", "练气") if not realm.is_empty() else "练气"
	
	realm_info.text = "%s 第%d层\n\nHP: %d/%d\n灵气: %d" % [
		realm_name, GameState.realm_layer, GameState.hp, GameState.max_hp, GameState.lingqi
	]
	
	var tech_text = "功法:\n"
	for tech_data in GameState.techniques:
		var tech = ContentRegistry.get_technique(tech_data.get("id", ""))
		if not tech.is_empty():
			tech_text += "%s L%d\n" % [tech.get("name", tech_data.get("id", "?")), tech_data.get("level", 0)]
		else:
			tech_text += "%s L%d\n" % [tech_data.get("id", "?"), tech_data.get("level", 0)]
	tech_info.text = tech_text


func _log_event(text: String) -> void:
	print("[WorldMap] %s" % text)
	# Show as toast on screen
	if not detail_label.text.is_empty():
		detail_label.text += "\n" + text
