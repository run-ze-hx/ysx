extends Control
## 启动/主菜单界面 - 简化版，只有背景+两个按钮

@onready var new_game_btn: Button = $MenuContainer/NewGameBtn
@onready var quit_btn: Button = $MenuContainer/QuitBtn


func _ready() -> void:
	_setup_ui()
	_connect_signals()
	AudioManager.start_ambient_bell()


func _setup_ui() -> void:
	# 封面两个按钮只保留文字，去掉所有背景/边框/圆角
	_make_text_only(new_game_btn)
	new_game_btn.add_theme_font_size_override("font_size", 32)
	new_game_btn.add_theme_color_override("font_color", Color(0.95, 0.88, 0.68, 1))
	new_game_btn.add_theme_color_override("font_hover_color", Color.WHITE)
	new_game_btn.add_theme_color_override("font_pressed_color", Color(0.8, 0.7, 0.5, 1))
	_make_text_only(quit_btn)
	quit_btn.add_theme_font_size_override("font_size", 32)
	quit_btn.add_theme_color_override("font_color", Color(0.85, 0.6, 0.6, 1))
	quit_btn.add_theme_color_override("font_hover_color", Color(1, 0.8, 0.8, 1))
	quit_btn.add_theme_color_override("font_pressed_color", Color(0.7, 0.5, 0.5, 1))


func _make_text_only(btn: Button) -> void:
	# 四种状态全用空 StyleBox，只留文字
	var empty := StyleBoxEmpty.new()
	btn.add_theme_stylebox_override("normal", empty)
	btn.add_theme_stylebox_override("hover", empty)
	btn.add_theme_stylebox_override("pressed", empty)
	btn.add_theme_stylebox_override("disabled", empty)
	btn.add_theme_stylebox_override("focus", empty)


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
