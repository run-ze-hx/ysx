extends Node
class_name SaveService

## 存档服务 - 单存档，陨落即清空

const SAVE_PATH: String = "user://save.json"


func _ready() -> void:
	print("[SaveService] 已初始化，存档路径: %s" % SAVE_PATH)


## 保存游戏
func save_game() -> bool:
	var data: Dictionary = GameState.serialize()
	var file = FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if not file:
		push_error("[SaveService] 无法打开存档文件写入")
		return false
	file.store_string(JSON.stringify(data, "\t"))
	file.close()
	print("[SaveService] 游戏已保存")
	return true


## 加载游戏
func load_game() -> bool:
	if not FileAccess.file_exists(SAVE_PATH):
		print("[SaveService] 无存档")
		return false
	var file = FileAccess.open(SAVE_PATH, FileAccess.READ)
	if not file:
		push_error("[SaveService] 无法打开存档文件读取")
		return false
	var json = JSON.new()
	var err = json.parse(file.get_as_text())
	if err != OK:
		push_error("[SaveService] 存档解析失败: %s" % json.get_error_message())
		return false
	GameState.deserialize(json.get_data())
	RNGService.reseed(GameState.seed_value)
	print("[SaveService] 游戏已加载")
	return true


## 是否有存档
func has_save() -> bool:
	return FileAccess.file_exists(SAVE_PATH)


## 删除存档
func delete_save() -> bool:
	if FileAccess.file_exists(SAVE_PATH):
		var dir = DirAccess.open("user://")
		if dir:
			dir.remove(SAVE_PATH)
			print("[SaveService] 存档已删除")
			return true
	print("[SaveService] 存档不存在，无需删除")
	return true
