extends Node
class_name RNGService

## 种子随机服务 - 确保同种子可复现

var _rng: RandomNumberGenerator = RandomNumberGenerator.new()


func _ready() -> void:
	reseed(Time.get_ticks_msec())
	print("[RNGService] 已初始化")


## 设置种子
func reseed(seed: int) -> void:
	_rng.seed = seed
	print("[RNGService] 种子已设置: %d" % seed)


## 随机整数 [0, max)
func randi_range_max(max_val: int) -> int:
	return _rng.randi() % max_val


## 随机整数 [min, max]
func randi_range(min_val: int, max_val: int) -> int:
	return _rng.randi_range(min_val, max_val)


## 随机浮点 [0.0, 1.0)
func randf() -> float:
	return _rng.randf()


## 概率判定 (0.0 ~ 1.0)
func chance(probability: float) -> bool:
	return _rng.randf() < probability


## 从数组中随机选一个
func pick_random(array: Array) -> Variant:
	if array.is_empty():
		return null
	return array[_rng.randi() % array.size()]


## 从加权表中按权重随机选取
## entries: [{"id": "xxx", "weight": 10}, ...]
func pick_weighted(entries: Array) -> Dictionary:
	if entries.is_empty():
		return {}
	var total_weight: int = 0
	for e in entries:
		total_weight += e.get("weight", 1)
	if total_weight <= 0:
		return {}
	var roll: int = _rng.randi() % total_weight
	var acc: int = 0
	for e in entries:
		acc += e.get("weight", 1)
		if roll < acc:
			return e
	return entries[-1]


## 从掉落表中随机获取掉落
## drop_table: {"items": [{"id": "xxx", "chance": 0.3}], "lingqi": {"min": 5, "max": 15}}
func roll_drops(drop_table: Dictionary) -> Dictionary:
	var result: Dictionary = {}
	# 灵气
	var lingqi_data: Dictionary = drop_table.get("lingqi", {})
	if lingqi_data:
		var min_lq: int = lingqi_data.get("min", 0)
		var max_lq: int = lingqi_data.get("max", 0)
		result["lingqi"] = randi_range(min_lq, max_lq)
	# 物品掉落
	var items: Array = drop_table.get("items", [])
	var dropped: Array = []
	for item in items:
		if chance(item.get("chance", 0.0)):
			dropped.append({"id": item.get("id"), "type": item.get("type", "card")})
	result["items"] = dropped
	return result


## 洗牌（Fisher-Yates）
func shuffle_array(array: Array) -> Array:
	var arr = array.duplicate()
	for i in range(arr.size() - 1, 0, -1):
		var j = _rng.randi() % (i + 1)
		var temp = arr[i]
		arr[i] = arr[j]
		arr[j] = temp
	return arr


## 获取当前种子
func get_seed() -> int:
	return _rng.seed
