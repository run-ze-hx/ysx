extends Node

## 内容注册表 - 启动时加载所有游戏内容数据

# -- 数据缓存 --
var cards: Dictionary = {}       # id -> Dictionary
var enemies: Dictionary = {}    # id -> Dictionary
var relics: Dictionary = {}      # id -> Dictionary
var techniques: Dictionary = {} # id -> Dictionary
var elixirs: Dictionary = {}     # id -> Dictionary
var spirits: Dictionary = {}      # id -> Dictionary
var events: Dictionary = {}       # id -> Dictionary
var realms: Dictionary = {}       # id -> Dictionary


func _ready() -> void:
	load_all_content()
	print("[ContentRegistry] 所有内容加载完成: %d卡 %d敌 %d宝 %d功法 %d药 %d宠 %d事件 %d境界" % [
		cards.size(), enemies.size(), relics.size(),
		techniques.size(), elixirs.size(), spirits.size(),
		events.size(), realms.size()
	])


func load_all_content() -> void:
	_load_directory("res://data/cards", cards)
	_load_directory("res://data/enemies", enemies)
	_load_directory("res://data/relics", relics)
	_load_directory("res://data/techniques", techniques)
	_load_directory("res://data/elixirs", elixirs)
	_load_directory("res://data/spirits", spirits)
	_load_directory("res://data/events", events)
	_load_directory("res://data/realms", realms)


func _load_directory(dir_path: String, target_dict: Dictionary) -> void:
	_load_directory_recursive(dir_path, target_dict)


func _load_directory_recursive(dir_path: String, target_dict: Dictionary) -> void:
	var dir = DirAccess.open(dir_path)
	if not dir:
		print("[ContentRegistry] 目录不存在: %s" % dir_path)
		return
	dir.list_dir_begin()
	var file_name = dir.get_next()
	while file_name != "":
		if dir.current_is_dir():
			if file_name != "." and file_name != "..":
				_load_directory_recursive(dir_path + "/" + file_name, target_dict)
		elif file_name.ends_with(".json"):
			var full_path = dir_path + "/" + file_name
			var data = _load_json(full_path)
			if data and data.has("id"):
				target_dict[data["id"]] = data
			else:
				push_warning("[ContentRegistry] 跳过无id或解析失败: %s" % full_path)
		file_name = dir.get_next()
	dir.list_dir_end()


func _load_json(path: String) -> Variant:
	if not FileAccess.file_exists(path):
		return null
	var file = FileAccess.open(path, FileAccess.READ)
	if not file:
		return null
	var json = JSON.new()
	var err = json.parse(file.get_as_text())
	if err != OK:
		push_warning("[ContentRegistry] JSON解析失败 %s: %s" % [path, json.get_error_message()])
		return null
	return json.get_data()


## --- 查询接口 ---

func get_card(id: String) -> Dictionary:
	return cards.get(id, {})

func get_enemy(id: String) -> Dictionary:
	return enemies.get(id, {})

func get_relic(id: String) -> Dictionary:
	return relics.get(id, {})

func get_technique(id: String) -> Dictionary:
	return techniques.get(id, {})

func get_elixir(id: String) -> Dictionary:
	return elixirs.get(id, {})

func get_spirit(id: String) -> Dictionary:
	return spirits.get(id, {})

func get_event(id: String) -> Dictionary:
	return events.get(id, {})

func get_realm(id: String) -> Dictionary:
	return realms.get(id, {})

func get_cards_by_type(card_type: String) -> Array:
	var result: Array = []
	for c in cards.values():
		if c.get("type") == card_type:
			result.append(c)
	return result

func get_enemies_by_tag(tag: String) -> Array:
	var result: Array = []
	for e in enemies.values():
		if tag in e.get("tags", []):
			result.append(e)
	return result
