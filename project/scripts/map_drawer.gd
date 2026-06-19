extends Control
## 地图连线绘制器 - 在黄皮纸上绘制路线连接线

var line_segments: Array = []  # [{from: Vector2, to: Vector2, color: Color, width: float}, ...]
var node_circles: Array = []  # [{pos: Vector2, radius: float, color: Color, type: String}, ...]

# 黄皮纸配色
const PARCHMENT_LINE_COLOR := Color(0.35, 0.25, 0.15, 0.6)
const PARCHMENT_LINE_ACTIVE := Color(0.55, 0.40, 0.20, 0.9)
const NODE_RADIUS := 32.0

func _draw() -> void:
	# 绘制连线
	for seg in line_segments:
		var from_pos: Vector2 = seg.get("from", Vector2.ZERO)
		var to_pos: Vector2 = seg.get("to", Vector2.ZERO)
		var color: Color = seg.get("color", PARCHMENT_LINE_COLOR)
		var width: float = seg.get("width", 3.0)
		draw_line(from_pos, to_pos, color, width, true)
	
	# 绘制节点底圈（外圈阴影）
	for circ in node_circles:
		var pos: Vector2 = circ.get("pos", Vector2.ZERO)
		var color: Color = circ.get("color", Color.WHITE)
		var state: String = circ.get("state", "normal")  # normal, available, locked, visited
		
		# 外圈
		var outer_color = _get_outer_color(state)
		draw_circle(pos, NODE_RADIUS + 4, outer_color)
		# 内圈
		draw_circle(pos, NODE_RADIUS, color)
		# 高亮可用节点
		if state == "available":
			draw_circle(pos, NODE_RADIUS + 8, Color(0.9, 0.75, 0.45, 0.3))


func _get_outer_color(state: String) -> Color:
	match state:
		"available": return Color(0.65, 0.50, 0.30, 0.9)
		"visited": return Color(0.4, 0.35, 0.3, 0.6)
		"locked": return Color(0.3, 0.28, 0.25, 0.4)
		_: return Color(0.5, 0.4, 0.3, 0.7)


func update_lines(segments: Array) -> void:
	line_segments = segments
	queue_redraw()


func update_circles(circles: Array) -> void:
	node_circles = circles
	queue_redraw()
