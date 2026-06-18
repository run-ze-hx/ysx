extends Control
## 启动/主菜单界面

@onready var new_game_btn: Button = $MenuContainer/NewGameBtn
@onready var continue_btn: Button = $MenuContainer/ContinueBtn
@onready var quit_btn: Button = $MenuContainer/QuitBtn
@onready var version_label: Label = $VersionLabel
@onready var title_label: Label = $TitleLabel
@onready var subtitle_label: Label = $SubtitleLabel


func _ready() -> void:
	_setup_ui()
	_connect_signals()
	# 播放封面BGM
	AudioManager.play_bgm("cover")


func _setup_ui() -> void:
	# 设置字体大小（1920x1080适配）
	title_label.add_theme_font_size_override("font_size", 72)
	subtitle_label.add_theme_font_size_override("font_size", 26)
	subtitle_label.add_theme_color_override("font_color", Color(0.7, 0.7, 0.7, 1))
	version_label.add_theme_font_size_override("font_size", 16)
	version_label.add_theme_color_override("font_color", Color(0.5, 0.5, 0.5, 1))
	
	# 按钮样式（1920x1080适配）
	UITheme.style_as_primary(new_game_btn)
	new_game_btn.add_theme_font_size_override("font_size", 28)
	UITheme.style_as_secondary(continue_btn)
	continue_btn.add_theme_font_size_override("font_size", 28)
	UITheme.style_as_danger(quit_btn)
	quit_btn.add_theme_font_size_override("font_size", 28)
	
	# 继续按钮状态
	continue_btn.disabled = not SaveService.has_save()
	if not SaveService.has_save():
		continue_btn.modulate.a = 0.5


func _connect_signals() -> void:
	new_game_btn.pressed.connect(_on_new_game)
	continue_btn.pressed.connect(_on_continue)
	quit_btn.pressed.connect(_on_quit)


func _on_new_game() -> void:
	AudioManager.play_sfx("cover_sword")
	print("[BootScene] 开始新游戏")
	var seed_val: int = RNGService.randi_range(0, 999999)
	RNGService.reseed(seed_val)
	GameState.new_game(seed_val)
	SaveService.save_game()
	_start_game()


func _on_continue() -> void:
	print("[BootScene] 继续游戏")
	if SaveService.load_game():
		_start_game()
	else:
		continue_btn.disabled = true
		continue_btn.modulate.a = 0.5


func _on_quit() -> void:
	print("[BootScene] 退出游戏")
	get_tree().quit()


func _start_game() -> void:
	# 触发开局剧情
	if ContentRegistry.events.has("intro"):
		get_tree().change_scene_to_file("res://scenes/StoryScene.tscn")
	else:
		# 无剧情则直接进入地图
		get_tree().change_scene_to_file("res://scenes/WorldMapScene.tscn")
