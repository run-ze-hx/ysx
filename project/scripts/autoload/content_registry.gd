extends Node

## 内容注册表 - 启动时加载所有游戏内容数据

# 构建版本（每次发布手动 +1）—— 用于验证部署是否更新
const BUILD_TAG := "v2026.06.22-build-1"

# -- 数据缓存 --
var cards: Dictionary = {}       # id -> Dictionary
var enemies: Dictionary = {}    # id -> Dictionary
var relics: Dictionary = {}      # id -> Dictionary
var techniques: Dictionary = {} # id -> Dictionary
var elixirs: Dictionary = {}     # id -> Dictionary
var spirits: Dictionary = {}      # id -> Dictionary
var events: Dictionary = {}       # id -> Dictionary
var realms: Dictionary = {}       # id -> Dictionary

# 所有数据 JSON 的显式清单（兜底：DirAccess 在 PCK 导出里可能不可靠）
const DATA_FILES: PackedStringArray = [
		"res://data/cards/break_formation.json",
		"res://data/cards/fengren.json",
		"res://data/cards/fireball.json",
		"res://data/cards/hanbingci.json",
		"res://data/cards/hanshuangzhen.json",
		"res://data/cards/huishenjue.json",
		"res://data/cards/huoxing.json",
		"res://data/cards/jinzhongzhao.json",
		"res://data/cards/jiuyoudu.json",
		"res://data/cards/jinshenjue.json",
		"res://data/cards/leitingzhan.json",
		"res://data/cards/lieyanshan.json",
		"res://data/cards/lingqiyongdong.json",
		"res://data/cards/ningshen.json",
		"res://data/cards/pozhangzhou.json",
		"res://data/cards/shehunshu.json",
		"res://data/cards/shigugu.json",
		"res://data/cards/spirit_strike.json",
		"res://data/cards/taiqinghushen.json",
		"res://data/cards/tianleijie.json",
		"res://data/cards/tuci.json",
		"res://data/cards/wanjianganguizong.json",
		"res://data/cards/wuxinglunzhuan.json",
		"res://data/cards/wuxingpo.json",
		"res://data/cards/xuannvsan.json",
		"res://data/cards/xuanwudun.json",
		"res://data/cards/yuanqiiliuzhuan.json",
		"res://data/elixirs/elixir_huilingdan.json",
		"res://data/elixirs/elixir_julingdan.json",
		"res://data/elixirs/elixir_tieguodan.json",
		"res://data/elixirs/huixuedan.json",
		"res://data/elixirs/jiedudan.json",
		"res://data/elixirs/ningqidan.json",
		"res://data/elixirs/pozhangedan.json",
		"res://data/elixirs/qiangshendan.json",
		"res://data/enemies/bandit.json",
		"res://data/enemies/boss_liangi.json",
		"res://data/enemies/evil_cultivator.json",
		"res://data/enemies/fengmo.json",
		"res://data/enemies/fire_crow.json",
		"res://data/enemies/huoya.json",
		"res://data/enemies/magic_robber.json",
		"res://data/enemies/qianniansheyao.json",
		"res://data/enemies/shanlangyao.json",
		"res://data/enemies/shixianggui.json",
		"res://data/enemies/shuigui.json",
		"res://data/enemies/shujing.json",
		"res://data/enemies/snake_demon.json",
		"res://data/enemies/spider_spirit.json",
		"res://data/enemies/stone_gargoyle.json",
		"res://data/enemies/tree_spirit.json",
		"res://data/enemies/tufeixiushi.json",
		"res://data/enemies/water_ghost.json",
		"res://data/enemies/wind_demon.json",
		"res://data/enemies/wolf_demon.json",
		"res://data/enemies/xieuxiasanxiu.json",
		"res://data/enemies/zhizhujing.json",
		"res://data/events/intro.json",
		"res://data/events/liangi/post_boss.json",
		"res://data/events/liangi/post_breakthrough_fail.json",
		"res://data/events/liangi/post_breakthrough_ok.json",
		"res://data/events/liangi/pre_boss.json",
		"res://data/events/liangi/pre_breakthrough.json",
		"res://data/events/liangi/qi_2.json",
		"res://data/events/liangi/qi_3.json",
		"res://data/events/liangi/qi_4.json",
		"res://data/events/liangi/qi_4_sect.json",
		"res://data/realms/liangi.json",
		"res://data/realms/qi_1.json",
		"res://data/realms/qi_2.json",
		"res://data/realms/qi_3.json",
		"res://data/realms/qi_4.json",
		"res://data/relics/leijifu.json",
		"res://data/relics/lingfu.json",
		"res://data/relics/ningshenzhu.json",
		"res://data/relics/relic_ciyunjian.json",
		"res://data/relics/relic_huxinyu.json",
		"res://data/relics/relic_lieyanzhu.json",
		"res://data/relics/relic_lingfu.json",
		"res://data/relics/relic_qishenfu.json",
		"res://data/relics/relic_shenyuanpei.json",
		"res://data/relics/relic_tishou.json",
		"res://data/relics/relic_zhuoshoujia.json",
		"res://data/relics/relic_zhuoshouyin.json",
		"res://data/relics/wuxingqi.json",
		"res://data/relics/xuantiejian.json",
		"res://data/relics/yupei.json",
		"res://data/relics/yutanpei.json",
		"res://data/spirits/huoya.json",
		"res://data/spirits/linghu.json",
		"res://data/spirits/spirit_xiaoling.json",
		"res://data/spirits/spirit_yunhe.json",
		"res://data/spirits/yutu.json",
		"res://data/techniques/jingxinjue.json",
		"res://data/techniques/lieyanjue.json",
		"res://data/techniques/tech_jianqi.json",
		"res://data/techniques/tech_qixin.json",
		"res://data/techniques/tech_tigu.json",
]


func _ready() -> void:
	print("[ContentRegistry] === BUILD_TAG: %s ===" % BUILD_TAG)
	load_all_content()
	print("[ContentRegistry] 所有内容加载完成: %d卡 %d敌 %d宝 %d功法 %d药 %d宠 %d事件 %d境界" % [
		cards.size(), enemies.size(), relics.size(),
		techniques.size(), elixirs.size(), spirits.size(),
		events.size(), realms.size()
	])


func load_all_content() -> void:
	# 先用 DirAccess 尝试（支持新增 JSON 自动发现）
	_load_directory("res://data/cards", cards)
	_load_directory("res://data/enemies", enemies)
	_load_directory("res://data/relics", relics)
	_load_directory("res://data/techniques", techniques)
	_load_directory("res://data/elixirs", elixirs)
	_load_directory("res://data/spirits", spirits)
	_load_directory("res://data/events", events)
	_load_directory("res://data/realms", realms)

	# 兜底：显式清单逐个加载（确保 PCK 里 DirAccess 失效时仍能加载）
	var before := {
		"cards": cards.size(), "enemies": enemies.size(),
		"relics": relics.size(), "techniques": techniques.size(),
		"elixirs": elixirs.size(), "spirits": spirits.size(),
		"events": events.size(), "realms": realms.size(),
	}
	_load_from_manifest()
	var after := {
		"cards": cards.size(), "enemies": enemies.size(),
		"relics": relics.size(), "techniques": techniques.size(),
		"elixirs": elixirs.size(), "spirits": spirits.size(),
		"events": events.size(), "realms": realms.size(),
	}
	if before.values().any(func(v): return v == 0):
		print("[ContentRegistry] DirAccess 不完整，使用 manifest 兜底：%s" % str(after))


func _load_directory(dir_path: String, target_dict: Dictionary) -> void:
	_load_directory_recursive(dir_path, target_dict)


func _load_directory_recursive(dir_path: String, target_dict: Dictionary) -> void:
	var dir = DirAccess.open(dir_path)
	if not dir:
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
		file_name = dir.get_next()
	dir.list_dir_end()


func _load_from_manifest() -> void:
	for path in DATA_FILES:
		if not FileAccess.file_exists(path):
			continue
		var data = _load_json(path)
		if data == null or not data.has("id"):
			continue
		var item_id: String = data["id"]
		# 按路径分桶（避免不同类型同名 id 互相覆盖）
		if path.begins_with("res://data/cards/"):
			cards[item_id] = data
		elif path.begins_with("res://data/enemies/"):
			enemies[item_id] = data
		elif path.begins_with("res://data/relics/"):
			relics[item_id] = data
		elif path.begins_with("res://data/techniques/"):
			techniques[item_id] = data
		elif path.begins_with("res://data/elixirs/"):
			elixirs[item_id] = data
		elif path.begins_with("res://data/spirits/"):
			spirits[item_id] = data
		elif path.begins_with("res://data/events/"):
			events[item_id] = data
		elif path.begins_with("res://data/realms/"):
			realms[item_id] = data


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


## 返回所有已注册的法宝ID（用于宝藏节点随机抽取）
func get_all_relic_ids() -> Array:
	return relics.keys()


## --- 当前激活卡池（剑修 demo） ---
## 跨流派通用 7 张 + 所有带 "sword" tag 的流派卡；其余 24 张不进 reward/shop
const GENERIC_ACTIVE_POOL: Array = [
	"tuci", "jinzhongzhao", "ningshen", "lingqiyongdong",
	"huishenjue", "spirit_strike", "taiqinghushen"
]

func is_card_in_active_pool(card_id: String) -> bool:
	if card_id in GENERIC_ACTIVE_POOL:
		return true
	var card: Dictionary = cards.get(card_id, {})
	if card.is_empty():
		return false
	return "sword" in card.get("tags", [])

func get_active_pool_card_ids() -> Array:
	var result: Array = []
	for cid in cards.keys():
		if is_card_in_active_pool(cid):
			result.append(cid)
	return result

