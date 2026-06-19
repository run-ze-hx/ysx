extends Control
## 地图连线绘制器 - 在黄皮纸上绘制路线连接线
## 节点本体已改由 world_map._create_node_buttons 渲染（玉石圆珠），这里只画连线

var line_segments: Array = []  # [{from: Vector2, to: Vector2, color: Color, width: float}, ...]

# 黄皮纸配色
const PARCHMENT_LINE_COLOR := Color(0.35, 0.25, 0.15, 0.6)
const PARCHMENT_LINE_ACTIVE := Color(0.55, 0.40, 0.20, 0.9)


func _draw() -> void:
	# 仅绘制连线（节点本身由 world_map 的按钮渲染）
	for seg in line_segments:
		var from_pos: Vector2 = seg.get("from", Vector2.ZERO)
		var to_pos: Vector2 = seg.get("to", Vector2.ZERO)
		var color: Color = seg.get("color", PARCHMENT_LINE_COLOR)
		var width: float = seg.get("width", 3.0)
		draw_line(from_pos, to_pos, color, width, true)


func update_lines(segments: Array) -> void:
	line_segments = segments
	queue_redraw()


# 兼容旧接口（world_map 可能仍调用），忽略圆圈数据
func update_circles(_circles: Array) -> void:
	pass

