extends Control
## 死亡场景 - 陨落结算

@onready var epitaph_label: Label = $EpitaphLabel
@onready var summary_label: Label = $SummaryLabel
@onready var restart_btn: Button = $RestartBtn

func _ready() -> void:
	_setup_ui()
	_connect_signals()
	AudioManager.play_sfx("defeat")
	_show_epitaph()


func _setup_ui() -> void:
	epitaph_label.add_theme_font_size_override("font_size", 40)
	epitaph_label.add_theme_color_override("font_color", Color(0.8, 0.3, 0.3, 1))
	summary_label.add_theme_font_size_override("font_size", 16)
	summary_label.add_theme_color_override("font_color", Color(0.7, 0.7, 0.7, 1))
	UITheme.style_as_primary(restart_btn)
	restart_btn.add_theme_font_size_override("font_size", 20)


func _connect_signals() -> void:
	restart_btn.pressed.connect(_on_restart)


func _show_epitaph() -> void:
	var realm = ContentRegistry.get_realm(GameState.realm_id)
	var realm_name = realm.get("name", "练气") if not realm.is_empty() else "练气"
	
	var text = "道阻且长，汝于%s第%d层陨落。\n\n" % [realm_name, GameState.realm_layer]
	text += "修炼 %d 战\n" % GameState.total_battles
	
	# 功法回顾
	text += "\n功法:\n"
	for tech_data in GameState.techniques:
		var tech = ContentRegistry.get_technique(tech_data.get("id", ""))
		var name = tech.get("name", tech_data.get("id", "?"))
		text += "  %s 第%d层\n" % [name, tech_data.get("level", 0)]
	
	# 牌组回顾
	text += "\n牌组: %d 张\n" % GameState.deck.size()
	
	# 灵气
	text += "\n灵气: %d\n" % GameState.lingqi
	
	# 剧情回顾
	if GameState.variables.has("sect"):
		text += "\n道途: "
		match GameState.variables.get("sect", ""):
			"qingyun": text += "青云宗"
			_: text += "独行修仙"
	
	text += "\n\n此生至此，魂归天地。\n无存档。无重来。这一世，真的没了。"
	
	summary_label.text = text


func _on_restart() -> void:
	GameState.reset()
	SaveService.delete_save()
	get_tree().change_scene_to_file("res://scenes/BootScene.tscn")
