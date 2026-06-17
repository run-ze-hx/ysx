extends Control
## 突破场景 - MVP 简化版（突破成功后显示开发中提示）

@onready var title_label: Label = $TitleLabel
@onready var message_label: Label = $MessageLabel
@onready var back_btn: Button = $BackBtn

func _ready() -> void:
	_setup_ui()
	_connect_signals()
	_show_message()
	AudioManager.play_sfx("cover_bell")


func _setup_ui() -> void:
	title_label.add_theme_font_size_override("font_size", 36)
	title_label.add_theme_color_override("font_color", Color(1, 0.85, 0.3, 1))
	message_label.add_theme_font_size_override("font_size", 16)
	message_label.add_theme_color_override("font_color", Color(0.8, 0.8, 0.8, 1))
	UITheme.style_as_primary(back_btn)
	back_btn.add_theme_font_size_override("font_size", 18)


func _connect_signals() -> void:
	back_btn.pressed.connect(_on_back)


func _show_message() -> void:
	title_label.text = "🌟 突破成功！踏入筑基 🌟"
	message_label.text = (
		"一道金光贯体而出，天地灵气奔涌入体！\n\n"
		"你成功突破练气瓶颈，踏入筑基境界！\n\n"
		"然而，前方的路还很长...\n\n"
		"[color=yellow]筑基境界内容正在开发中[/color]\n"
		"[color=gray]MVP仅包含练气境界[/color]"
	)


func _on_back() -> void:
	GameState.reset()
	SaveService.delete_save()
	get_tree().change_scene_to_file("res://scenes/BootScene.tscn")
