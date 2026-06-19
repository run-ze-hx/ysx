extends Node

## 全局事件总线 - 跨系统通信

## 信号定义

# -- 战斗 --
signal battle_started(enemy_id: String)
signal battle_ended(victory: bool, enemy_id: String)
signal player_turn_started()
signal enemy_turn_started()
signal card_played(card_id: String)
signal damage_dealt(target: String, amount: int, damage_type: String)
signal block_gained(target: String, amount: int)
signal status_applied(target: String, status_id: String, stacks: int)
signal status_removed(target: String, status_id: String)

# -- 进度 --
signal node_visited(node_id: String)
signal realm_layer_changed(new_layer: int)
signal lingqi_gained(amount: int)
signal hp_changed(new_hp: int, max_hp: int)
signal player_exp_gained(amount: int, total_exp: int, level: int)
signal player_leveled_up(new_level: int, max_hp_bonus: int)

# -- 修炼 --
signal technique_level_up(tech_id: String, new_level: int)
signal breakthrough_attempted(success: bool)
signal breakthrough_succeeded()
signal breakthrough_failed()

# -- 装备 --
signal relic_equipped(relic_id: String)
signal relic_unequipped(relic_id: String)
signal elixir_used(elixir_id: String)
signal spirit_equipped(spirit_id: String)

# -- 叙事 --
signal story_event_started(event_id: String)
signal story_event_ended(event_id: String)
signal story_variable_changed(key: String, value: Variant)

# -- 生命 --
signal player_died()
signal game_reset()

# -- 场景 --
signal scene_change_requested(scene_path: String)


func _ready() -> void:
	print("[EventBus] 事件总线已初始化")