extends Node
## 仙侠风格 UI 主题管理器
## 纯色 StyleBoxFlat，不使用任何按钮纹理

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

const FONT_PATH := "res://assets/fonts/main-font.ttf"


func _ready() -> void:
	_apply_default_font()


## 显式加载中文字体并设为全局默认
## project.godot 的 gui/theme/custom_font 在某些场景下不生效，
## 这里在 UITheme autoload 启动时强制套到 root 窗口的 theme 上
func _apply_default_font() -> void:
	var font: Font = load(FONT_PATH) as Font
	if font == null:
		push_warning("[UITheme] 默认字体加载失败: %s" % FONT_PATH)
		return
	var theme := Theme.new()
	theme.default_font = font
	# 覆盖常见 Control 类型的字体（Button/Label/LineEdit 等）
	for type_name in ["Button", "Label", "LineEdit", "RichTextLabel", "CheckBox", "OptionButton"]:
		theme.set_font("font", type_name, font)
	get_tree().root.theme = theme
	print("[UITheme] 默认字体已应用: %s" % FONT_PATH)


## 通用 StyleBoxFlat 构造（纯色填充 + 边框 + 圆角，不用图片）
func _make_flat_style(bg: Color, border: Color, font_color: Color) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = bg
	style.border_color = border
	style.set_border_width_all(2)
	style.set_corner_radius_all(6)
	style.set_content_margin_all(8)
	style.content_margin_top = 6
	style.content_margin_bottom = 6
	return style


func _make_button_styles(bg_normal: Color, bg_hover: Color, bg_pressed: Color, border: Color) -> Dictionary:
	return {
		"normal": _make_flat_style(bg_normal, border, COLOR_TEXT_DARK),
		"hover": _make_flat_style(bg_hover, border, COLOR_TEXT_DARK),
		"pressed": _make_flat_style(bg_pressed, border, COLOR_TEXT_DARK),
		"disabled": _make_flat_style(Color(0.3, 0.3, 0.3, 0.7), border, Color(0.5, 0.5, 0.5, 0.7)),
	}


var _primary_styles: Dictionary = {}
var _secondary_styles: Dictionary = {}
var _danger_styles: Dictionary = {}
var _large_styles: Dictionary = {}
var _small_styles: Dictionary = {}


func _get_primary_styles() -> Dictionary:
	if _primary_styles.is_empty():
		_primary_styles = _make_button_styles(
			COLOR_PRIMARY_GRAD_BOT, COLOR_PRIMARY_GRAD_TOP, Color(0.5, 0.4, 0.2, 1),
			Color(0.91, 0.84, 0.64, 1))
	return _primary_styles


func _get_secondary_styles() -> Dictionary:
	if _secondary_styles.is_empty():
		_secondary_styles = _make_button_styles(
			COLOR_SECONDARY_BG, Color(0.25, 0.2, 0.35, 1), Color(0.1, 0.08, 0.18, 1),
			COLOR_PANEL_BORDER)
	return _secondary_styles


func _get_danger_styles() -> Dictionary:
	if _danger_styles.is_empty():
		_danger_styles = _make_button_styles(
			COLOR_DANGER_GRAD_BOT, COLOR_DANGER_GRAD_TOP, Color(0.4, 0.1, 0.1, 1),
			Color(1.0, 0.6, 0.6, 1))
	return _danger_styles


func _get_large_styles() -> Dictionary:
	if _large_styles.is_empty():
		_large_styles = _make_button_styles(
			COLOR_PRIMARY_GRAD_BOT, COLOR_PRIMARY_GRAD_TOP, Color(0.5, 0.4, 0.2, 1),
			Color(0.91, 0.84, 0.64, 1))
	return _large_styles


func _get_small_styles() -> Dictionary:
	if _small_styles.is_empty():
		_small_styles = _make_button_styles(
			COLOR_SECONDARY_BG, Color(0.25, 0.2, 0.35, 1), Color(0.1, 0.08, 0.18, 1),
			COLOR_PANEL_BORDER)
	return _small_styles


## 为指定按钮应用主按钮样式（金色）
func style_as_primary(btn: Button) -> void:
	var s := _get_primary_styles()
	btn.add_theme_stylebox_override("normal", s["normal"])
	btn.add_theme_stylebox_override("hover", s["hover"])
	btn.add_theme_stylebox_override("pressed", s["pressed"])
	btn.add_theme_stylebox_override("disabled", s["disabled"])
	btn.add_theme_color_override("font_color", COLOR_TEXT_DARK)
	btn.add_theme_color_override("font_hover_color", COLOR_TEXT_DARK)
	btn.add_theme_color_override("font_pressed_color", COLOR_TEXT_DARK)
	btn.add_theme_color_override("font_disabled_color", Color(0.5, 0.5, 0.5, 0.7))


## 为指定按钮应用次按钮样式（深色）
func style_as_secondary(btn: Button) -> void:
	var s := _get_secondary_styles()
	btn.add_theme_stylebox_override("normal", s["normal"])
	btn.add_theme_stylebox_override("hover", s["hover"])
	btn.add_theme_stylebox_override("pressed", s["pressed"])
	btn.add_theme_stylebox_override("disabled", s["disabled"])
	btn.add_theme_color_override("font_color", COLOR_TEXT_GOLD)
	btn.add_theme_color_override("font_hover_color", COLOR_TEXT_LIGHT)
	btn.add_theme_color_override("font_pressed_color", COLOR_TEXT_GOLD)
	btn.add_theme_color_override("font_disabled_color", Color(0.5, 0.5, 0.5, 0.7))


## 为指定按钮应用危险按钮样式（红色）
func style_as_danger(btn: Button) -> void:
	var s := _get_danger_styles()
	btn.add_theme_stylebox_override("normal", s["normal"])
	btn.add_theme_stylebox_override("hover", s["hover"])
	btn.add_theme_stylebox_override("pressed", s["pressed"])
	btn.add_theme_stylebox_override("disabled", s["disabled"])
	btn.add_theme_color_override("font_color", Color(1.0, 0.91, 0.91, 1))
	btn.add_theme_color_override("font_hover_color", Color.WHITE)
	btn.add_theme_color_override("font_pressed_color", Color(0.9, 0.8, 0.8, 1))


## 为指定按钮应用大型按钮样式（同 primary，留给调用方调字体大小）
func style_as_large(btn: Button) -> void:
	var s := _get_large_styles()
	btn.add_theme_stylebox_override("normal", s["normal"])
	btn.add_theme_stylebox_override("hover", s["hover"])
	btn.add_theme_stylebox_override("pressed", s["pressed"])
	btn.add_theme_stylebox_override("disabled", s["disabled"])
	btn.add_theme_color_override("font_color", COLOR_TEXT_DARK)
	btn.add_theme_color_override("font_hover_color", COLOR_TEXT_DARK)
	btn.add_theme_color_override("font_pressed_color", COLOR_TEXT_DARK)


## 为指定按钮应用小型按钮样式（同 secondary）
func style_as_small(btn: Button) -> void:
	var s := _get_small_styles()
	btn.add_theme_stylebox_override("normal", s["normal"])
	btn.add_theme_stylebox_override("hover", s["hover"])
	btn.add_theme_stylebox_override("pressed", s["pressed"])
	btn.add_theme_stylebox_override("disabled", s["disabled"])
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
