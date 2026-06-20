extends Control
## 启动/主菜单界面 - 简化版，只有背景+两个按钮

@onready var new_game_btn: Button = $MenuContainer/NewGameBtn
@onready var quit_btn: Button = $MenuContainer/QuitBtn


func _ready() -> void:
	_setup_ui()
	_connect_signals()
	_show_build_tag()
	AudioManager.start_ambient_bell()


func _setup_ui() -> void:
	UITheme.style_as_primary(new_game_btn)
	new_game_btn.add_theme_font_size_override("font_size", 32)
	UITheme.style_as_danger(quit_btn)
	quit_btn.add_theme_font_size_override("font_size", 32)


func _show_build_tag() -> void:
	# 屏幕左下角显示构建版本，用于肉眼判断部署是否更新
	var label := Label.new()
	label.name = "BuildTagLabel"
	label.text = "BUILD: " + ContentRegistry.BUILD_TAG
	label.position = Vector2(12, 60)
	label.add_theme_color_override("font_color", Color(1, 1, 1, 0.6))
	label.add_theme_font_size_override("font_size", 16)
	add_child(label)


func _connect_signals() -> void:
	new_game_btn.pressed.connect(_on_new_game)
	quit_btn.pressed.connect(_on_quit)


func _on_new_game() -> void:
	print("[BootScene] 开始新游戏")
	# 点击开始修仙后停止封面钟声
	AudioManager.stop_ambient_bell()
	var seed_val: int = RNGService.randi_range(0, 999999)
	RNGService.reseed(seed_val)
	GameState.new_game(seed_val)
	SaveService.save_game()
	# 先进入intro剧情，再进奖励页面，再进地图
	if ContentRegistry.events.has("intro"):
		GameState.variables["force_story_event"] = "intro"
		GameState.variables["after_story_goto"] = "reward"
		get_tree().change_scene_to_file("res://scenes/StoryScene.tscn")
	else:
		get_tree().change_scene_to_file("res://scenes/RewardScene.tscn")


func _on_quit() -> void:
	print("[BootScene] 退出游戏")
	get_tree().quit()
