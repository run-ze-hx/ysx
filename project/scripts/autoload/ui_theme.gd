extends Node
## 仙侠风格 UI 主题管理器
## 提供 StyleBox 和按钮样式，在所有场景中统一使用

# 颜色常量
const COLOR_BG_DARK := Color(0.05, 0.04, 0.08, 1)
const COLOR_PANEL_BG := Color(0.10, 0.07, 0.16, 0.92)
const COLOR_PANEL_BORDER := Color(0.78, 0.66, 0.43, 0.9)
const COLOR_PRIMARY_GRAD_TOP := Color(0.78, 0.66, 0.43, 1)
const COLOR_PRIMARY_GRAD_BOT := Color(0.63, 0.49, 0.24, 1)
const COLOR_SECONDARY_BG := Color(0.16, 0.12, 0.25, 0.92)
const COLOR_DANGER_GRAD_TOP := Color(0.55, 0.13, 0.13, 1)
const COLOR_DANGER_GRAD_BOT := Color(0.86, 0.21, 0.27, 1)
const COLOR_TEXT_GOLD := Color(0.91, 0.84, 0.64, 1)
const COLOR_TEXT_LIGHT := Color(0.91, 0.89, 0.86, 1)
const COLOR_TEXT_DARK := Color(0.10, 0.16, 0.20, 1)

# 按钮纹理
var btn_textures: Dictionary = {}


func _ready() -> void:
	_load_button_textures()


func _load_button_textures() -> void:
	var paths := {
		"primary_normal": "res://assets/art/ui/buttons/btn_primary_normal.png",
		"primary_hover": "res://assets/art/ui/buttons/btn_primary_hover.png",
		"primary_pressed": "res://assets/art/ui/buttons/btn_primary_pressed.png",
		"primary_disabled": "res://assets/art/ui/buttons/btn_primary_disabled.png",
		"secondary_normal": "res://assets/art/ui/buttons/btn_secondary_normal.png",
		"secondary_hover": "res://assets/art/ui/buttons/btn_secondary_hover.png",
		"secondary_pressed": "res://assets/art/ui/buttons/btn_secondary_pressed.png",
		"secondary_disabled": "res://assets/art/ui/buttons/btn_secondary_disabled.png",
		"danger_normal": "res://assets/art/ui/buttons/btn_danger_normal.png",
		"danger_hover": "res://assets/art/ui/buttons/btn_danger_hover.png",
		"large_normal": "res://assets/art/ui/buttons/btn_large_normal.png",
		"large_hover": "res://assets/art/ui/buttons/btn_large_hover.png",
		"small_normal": "res://assets/art/ui/buttons/btn_small_normal.png",
		"small_hover": "res://assets/art/ui/buttons/btn_small_hover.png",
	}
	for key: String in paths:
		var tex: Texture2D = load(paths[key])
		if tex:
			btn_textures[key] = tex
		else:
			push_warning("[UITheme] 无法加载按钮纹理: %s" % paths[key])


## 获取主按钮 StyleBox（使用纹理）
func get_primary_button_style() -> StyleBoxTexture:
	return _make_button_style("primary_normal", "primary_hover", "primary_pressed", "primary_disabled")


## 获取次按钮 StyleBox
func get_secondary_button_style() -> StyleBoxTexture:
	return _make_button_style("secondary_normal", "secondary_hover", "secondary_pressed", "secondary_disabled")


## 获取危险按钮 StyleBox
func get_danger_button_style() -> StyleBoxTexture:
	return _make_button_style("danger_normal", "danger_hover", "danger_normal", "danger_normal")


## 获取大型按钮 StyleBox
func get_large_button_style() -> StyleBoxTexture:
	return _make_button_style("large_normal", "large_hover", "large_normal", "large_normal")


## 获取小型按钮 StyleBox
func get_small_button_style() -> StyleBoxTexture:
	return _make_button_style("small_normal", "small_hover", "small_normal", "small_normal")


func _make_button_style(
		normal_key: String, hover_key: String,
		pressed_key: String, disabled_key: String) -> StyleBoxTexture:
	var style := StyleBoxTexture.new()
	if btn_textures.has(normal_key):
		style.texture = btn_textures[normal_key]
	# 九宫格切分：让按钮纹理可拉伸
	style.texture_margin_left = 12
	style.texture_margin_right = 12
	style.texture_margin_top = 10
	style.texture_margin_bottom = 10
	style.expand_margin_left = 4
	style.expand_margin_right = 4
	style.expand_margin_top = 2
	style.expand_margin_bottom = 2
	style.modulate_color = Color.WHITE
	return style


## 为指定按钮应用主按钮样式
func style_as_primary(btn: Button) -> void:
	btn.add_theme_stylebox_override("normal", get_primary_button_style())
	btn.add_theme_stylebox_override("hover", _make_tex_style("primary_hover"))
	btn.add_theme_stylebox_override("pressed", _make_tex_style("primary_pressed"))
	btn.add_theme_stylebox_override("disabled", _make_tex_style("primary_disabled"))
	btn.add_theme_color_override("font_color", COLOR_TEXT_DARK)
	btn.add_theme_color_override("font_hover_color", COLOR_TEXT_DARK)
	btn.add_theme_color_override("font_pressed_color", COLOR_TEXT_DARK)
	btn.add_theme_color_override("font_disabled_color", Color(0.5, 0.5, 0.5, 0.7))


## 为指定按钮应用次按钮样式
func style_as_secondary(btn: Button) -> void:
	btn.add_theme_stylebox_override("normal", get_secondary_button_style())
	btn.add_theme_stylebox_override("hover", _make_tex_style("secondary_hover"))
	btn.add_theme_stylebox_override("pressed", _make_tex_style("secondary_pressed"))
	btn.add_theme_stylebox_override("disabled", _make_tex_style("secondary_disabled"))
	btn.add_theme_color_override("font_color", COLOR_TEXT_GOLD)
	btn.add_theme_color_override("font_hover_color", COLOR_TEXT_LIGHT)
	btn.add_theme_color_override("font_pressed_color", COLOR_TEXT_GOLD)
	btn.add_theme_color_override("font_disabled_color", Color(0.5, 0.5, 0.5, 0.7))


## 为指定按钮应用危险按钮样式
func style_as_danger(btn: Button) -> void:
	btn.add_theme_stylebox_override("normal", get_danger_button_style())
	btn.add_theme_stylebox_override("hover", _make_tex_style("danger_hover"))
	btn.add_theme_stylebox_override("pressed", _make_tex_style("danger_normal"))
	btn.add_theme_stylebox_override("disabled", _make_tex_style("danger_normal"))
	btn.add_theme_color_override("font_color", Color(1.0, 0.91, 0.91, 1))
	btn.add_theme_color_override("font_hover_color", Color.WHITE)
	btn.add_theme_color_override("font_pressed_color", Color(0.9, 0.8, 0.8, 1))


## 为指定按钮应用大型按钮样式
func style_as_large(btn: Button) -> void:
	btn.add_theme_stylebox_override("normal", get_large_button_style())
	btn.add_theme_stylebox_override("hover", _make_tex_style("large_hover"))
	btn.add_theme_stylebox_override("pressed", _make_tex_style("large_normal"))
	btn.add_theme_stylebox_override("disabled", _make_tex_style("large_normal"))
	btn.add_theme_color_override("font_color", COLOR_TEXT_DARK)
	btn.add_theme_color_override("font_hover_color", COLOR_TEXT_DARK)
	btn.add_theme_color_override("font_pressed_color", COLOR_TEXT_DARK)


## 为指定按钮应用小型按钮样式
func style_as_small(btn: Button) -> void:
	btn.add_theme_stylebox_override("normal", get_small_button_style())
	btn.add_theme_stylebox_override("hover", _make_tex_style("small_hover"))
	btn.add_theme_stylebox_override("pressed", _make_tex_style("small_normal"))
	btn.add_theme_stylebox_override("disabled", _make_tex_style("small_normal"))
	btn.add_theme_color_override("font_color", COLOR_TEXT_GOLD)
	btn.add_theme_color_override("font_hover_color", COLOR_TEXT_LIGHT)
	btn.add_theme_color_override("font_pressed_color", COLOR_TEXT_GOLD)


## 获取面板 StyleBox
func get_panel_style() -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = COLOR_PANEL_BG
	style.border_color = COLOR_PANEL_BORDER
	style.border_width_left = 1
	style.border_width_right = 1
	style.border_width_top = 1
	style.border_width_bottom = 1
	style.corner_radius_top_left = 6
	style.corner_radius_top_right = 6
	style.corner_radius_bottom_left = 6
	style.corner_radius_bottom_right = 6
	style.content_margin_left = 8
	style.content_margin_right = 8
	style.content_margin_top = 6
	style.content_margin_bottom = 6
	return style


## 为面板应用仙侠样式
func style_panel(panel: Panel) -> void:
	panel.add_theme_stylebox_override("panel", get_panel_style())


func _make_tex_style(key: String) -> StyleBoxTexture:
	var style := StyleBoxTexture.new()
	if btn_textures.has(key):
		style.texture = btn_textures[key]
	style.texture_margin_left = 12
	style.texture_margin_right = 12
	style.texture_margin_top = 10
	style.texture_margin_bottom = 10
	style.expand_margin_left = 4
	style.expand_margin_right = 4
	style.expand_margin_top = 2
	style.expand_margin_bottom = 2
	return style
