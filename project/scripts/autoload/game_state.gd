extends Node

## 玩家全局状态管理（一命通关，死亡清空）

# -- 种子与基础 --
var seed_value: int = 0
var current_node_id: String = ""
var visited_nodes: Array[String] = []
var is_dead: bool = false
var next_enemy_id: String = ""
var next_node_type: String = ""

# -- 地图 --
var map_data: Dictionary = {}
var map_position: String = ""
var locked_nodes: Array[String] = []

# -- 境界 --
var realm_id: String = "qi_1"
var realm_layer: int = 1
var total_battles: int = 0

# -- 等级与经验 --
var player_level: int = 1
var player_exp: int = 0

# -- 属性 --
var hp: int = 50
var max_hp: int = 50
var lingqi: int = 0
var mana_bonus: int = 0  # 每回合额外真元加成

# -- 牌组 --
var deck: Array[String] = []

# -- 装备 --
var relics_equipped: Array[String] = []  # 上限1（初始），可通过奖励扩展

# -- 灵宠 --
var spirit_id: String = ""
var relic_slots: int = 1  # 法宝槽位（初始1个）

# -- 功法 --
var techniques: Array[Dictionary] = []
# 格式: [{"id": "jingxinjue", "level": 0, "battles_since_last_bt": 0}, ...]

# -- 灵药 --
var elixirs: Array[Dictionary] = []
# 格式: [{"id": "huixuedan", "count": 1}, ...]

# -- Debuff --
var debuffs: Array[Dictionary] = []
# 格式: [{"id": "qing_shang", "stacks": 1}, ...]

# -- 剧情变量 --
var variables: Dictionary = {}


## 初始化新游戏
func new_game(new_seed: int = -1) -> void:
	if new_seed == -1:
		new_seed = randi()
	reset()
	seed_value = new_seed
	realm_id = "qi_1"
	realm_layer = 1
	player_level = 1
	player_exp = 0
	hp = 50
	max_hp = 50
	lingqi = 0
	# 初始牌组：火球术×2, 金钟罩×4, 凝神×2, 突刺×2, 灵力冲击×1
	deck = ["fireball", "fireball",
			"jinzhongzhao", "jinzhongzhao", "jinzhongzhao", "jinzhongzhao",
			"ningshen", "ningshen",
			"tuci", "tuci",
			"spirit_strike"]
	# 初始功法
	techniques = [
		{"id": "jingxinjue", "level": 0, "battles_since_last_bt": 0},
		{"id": "lieyanjue", "level": 0, "battles_since_last_bt": 0}
	]
	# 初始灵药
	elixirs = [
		{"id": "huixuedan", "count": 2},
		{"id": "ningqidan", "count": 1}
	]
	spirit_id = ""
	relics_equipped = []
	relic_slots = 1
	visited_nodes = []
	locked_nodes = []
	map_data = {}
	map_position = ""
	is_dead = false
	variables = {}
	print("[GameState] 新游戏已初始化，种子: %d" % seed_value)


## 完全重置
func reset() -> void:
	seed_value = 0
	realm_id = ""
	realm_layer = 1
	player_level = 1
	player_exp = 0
	total_battles = 0
	hp = 50
	max_hp = 50
	lingqi = 0
	mana_bonus = 0
	deck.clear()
	relics_equipped.clear()
	relic_slots = 1
	spirit_id = ""
	techniques.clear()
	elixirs.clear()
	debuffs.clear()
	variables.clear()
	current_node_id = ""
	visited_nodes.clear()
	locked_nodes.clear()
	map_data = {}
	map_position = ""
	is_dead = false
	print("[GameState] 状态已重置")


## 升到下一级所需的经验值（基础10，每级+5）
func exp_to_next_level() -> int:
	return 10 + (player_level - 1) * 5

## 增加经验值，自动处理升级；返回本次触发升级的次数（0 表示未升级）
func add_exp(amount: int) -> int:
	if amount <= 0:
		return 0
	player_exp += amount
	EventBus.player_exp_gained.emit(amount, player_exp, player_level)
	var levels_gained: int = 0
	while player_exp >= exp_to_next_level():
		player_exp -= exp_to_next_level()
		player_level += 1
		max_hp += 10
		hp += 10
		levels_gained += 1
		EventBus.player_leveled_up.emit(player_level, 10)
		print("[GameState] 升级！Lv.%d  max_hp=%d  hp=%d" % [player_level, max_hp, hp])
	return levels_gained


## 获取当前真元（基础3 + 法宝加成 + debuff扣减）
func get_current_mana() -> int:
	var mana: int = 3 + mana_bonus
	# 法宝加成
	for relic_id in relics_equipped:
		var relic = ContentRegistry.get_relic(relic_id)
		if relic:
			for eff in relic.get("passive_effects", []):
				if eff.get("kind") == "ADD_MANA_PER_TURN":
					mana += eff.get("amount", 0)
	# debuff 扣减
	for debuff in debuffs:
		if debuff.get("id") == "qing_shang":
			mana -= debuff.get("stacks", 1)
		elif debuff.get("id") == "zhong_shang":
			mana -= 2 * debuff.get("stacks", 1)
	return max(mana, 1)


## 获取抽牌数（基础5 + 法宝加成）
func get_draw_count() -> int:
	var count: int = 5
	for relic_id in relics_equipped:
		var relic = ContentRegistry.get_relic(relic_id)
		if relic:
			for eff in relic.get("passive_effects", []):
				if eff.get("kind") == "DRAW_EXTRA":
					count += eff.get("amount", 0)
	return count


## 获取冲击瓶颈成功率
func get_breakthrough_rate() -> float:
	var realm = ContentRegistry.get_realm(realm_id)
	if not realm:
		return 0.6
	var base_rate: float = realm.get("base_success_rate", 0.6)
	# 功法修正
	for tech_data in techniques:
		var tech = ContentRegistry.get_technique(tech_data.get("id", ""))
		if tech:
			base_rate += tech.get("realm_speed_modifier", 0.0) * tech_data.get("level", 0)
	# 心伤 debuff
	for debuff in debuffs:
		if debuff.get("id") == "xin_shang":
			base_rate -= 0.1 * debuff.get("stacks", 1)
	return clampf(base_rate, 0.1, 0.8)


## 境界推进顺序（Boss通关后按此顺序进入下一境界）
const REALM_PROGRESSION := ["qi_1", "qi_2", "qi_3", "qi_4"]


## 推进至下一境界（Boss通关后调用）
## 保留：HP/max_hp/level/exp/deck/relics/techniques/elixirs/lingqi/variables 中的关键项
## 重置：map_data/current_node_id/visited_nodes/locked_nodes/map_position
## 返回：true=已进入下一境界；false=已是最终境界（应触发通关结算）
func advance_to_next_realm() -> bool:
	var idx: int = REALM_PROGRESSION.find(realm_id)
	if idx < 0 or idx >= REALM_PROGRESSION.size() - 1:
		return false  # 未在列表中或已是最终境界
	var next_realm_id: String = REALM_PROGRESSION[idx + 1]
	if not ContentRegistry.realms.has(next_realm_id):
		return false
	realm_id = next_realm_id
	realm_layer = idx + 2
	# 清理地图状态
	map_data = {}
	map_position = ""
	current_node_id = ""
	visited_nodes.clear()
	locked_nodes.clear()
	# 清理本关临时加成（保留跨境界的关键变量：player_school/owned_relics/fireball_usage_bonus 等）
	variables.erase("blood_oath_active")
	variables.erase("breakthrough_bonus_active")
	# 通关小恢复（避免下一境界开局即败）
	hp = max(hp, int(max_hp * 0.5))
	EventBus.realm_layer_changed.emit(realm_layer)
	print("[GameState] 进入下一境界：%s (第%d层)  hp=%d/%d" % [
		ContentRegistry.get_realm(realm_id).get("name", ""),
		realm_layer, hp, max_hp
	])
	return true


## 增加灵药
func add_elixir(id: String, count: int = 1) -> void:
	for e in elixirs:
		if e.get("id") == id:
			e["count"] = e.get("count", 0) + count
			return
	elixirs.append({"id": id, "count": count})


## 移除灵药
func remove_elixir(id: String, count: int = 1) -> bool:
	for i in range(elixirs.size()):
		if elixirs[i].get("id") == id:
			elixirs[i]["count"] -= count
			if elixirs[i]["count"] <= 0:
				elixirs.remove_at(i)
			return true
	return false


## 增加牌
func add_card_to_deck(card_id: String) -> void:
	deck.append(card_id)


## 是否有 debuff
func has_debuff(debuff_id: String) -> bool:
	for d in debuffs:
		if d.get("id") == debuff_id:
			return true
	return false


## 移除 debuff
func remove_debuff(debuff_id: String) -> void:
	var idx = debuffs.size() - 1
	while idx >= 0:
		if debuffs[idx].get("id") == debuff_id:
			debuffs.remove_at(idx)
			return
		idx -= 1


## 序列化（存档）
func serialize() -> Dictionary:
	return {
		"seed_value": seed_value,
		"realm_id": realm_id,
		"realm_layer": realm_layer,
		"total_battles": total_battles,
		"player_level": player_level,
		"player_exp": player_exp,
		"hp": hp,
		"max_hp": max_hp,
		"lingqi": lingqi,
		"mana_bonus": mana_bonus,
		"deck": deck.duplicate(),
		"relics_equipped": relics_equipped.duplicate(),
		"relic_slots": relic_slots,
		"spirit_id": spirit_id,
		"techniques": techniques.duplicate(true),
		"elixirs": elixirs.duplicate(true),
		"debuffs": debuffs.duplicate(true),
		"variables": variables.duplicate(),
		"current_node_id": current_node_id,
		"visited_nodes": visited_nodes.duplicate(),
		"map_data": map_data.duplicate(true),
		"map_position": map_position,
		"locked_nodes": locked_nodes.duplicate(),
	}


## 反序列化（读档）
func deserialize(data: Dictionary) -> void:
	seed_value = data.get("seed_value", 0)
	realm_id = data.get("realm_id", "qi_1")
	realm_layer = data.get("realm_layer", 1)
	total_battles = data.get("total_battles", 0)
	player_level = data.get("player_level", 1)
	player_exp = data.get("player_exp", 0)
	hp = data.get("hp", 50)
	max_hp = data.get("max_hp", 50)
	lingqi = data.get("lingqi", 0)
	mana_bonus = data.get("mana_bonus", 0)
	deck.assign(data.get("deck", []))
	relics_equipped.assign(data.get("relics_equipped", []))
	relic_slots = data.get("relic_slots", 1)
	spirit_id = data.get("spirit_id", "")
	techniques.assign(data.get("techniques", []))
	elixirs.assign(data.get("elixirs", []))
	debuffs.assign(data.get("debuffs", []))
	variables = data.get("variables", {})
	current_node_id = data.get("current_node_id", "")
	visited_nodes.assign(data.get("visited_nodes", []))
	map_data = data.get("map_data", {})
	map_position = data.get("map_position", "")
	locked_nodes.assign(data.get("locked_nodes", []))
	is_dead = false
