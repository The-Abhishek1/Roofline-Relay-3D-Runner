extends Control

var _kind: String
var _color: Color

func _init(kind: String, color: Color, extent: float = 22.0) -> void:
	_kind = kind
	_color = color
	custom_minimum_size = Vector2(extent, extent)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	resized.connect(queue_redraw)

func _draw() -> void:
	var fitted := minf(size.x, size.y)
	draw_set_transform((size - Vector2.ONE * fitted) * 0.5, 0.0, Vector2.ONE * (fitted / 24.0))
	match _kind:
		"courses":
			stroke([Vector2(3, 20), Vector2(7, 7), Vector2(11, 7), Vector2(14, 17), Vector2(17, 17), Vector2(21, 4)])
			stroke([Vector2(16, 4), Vector2(21, 4), Vector2(21, 9)])
		"events":
			stroke([Vector2(10, 3), Vector2(4, 13), Vector2(11, 13), Vector2(8, 21), Vector2(20, 9), Vector2(13, 9), Vector2(16, 3), Vector2(10, 3)])
		"overdrive":
			stroke([Vector2(3, 5), Vector2(10, 12), Vector2(3, 19)])
			stroke([Vector2(11, 5), Vector2(18, 12), Vector2(11, 19)])
		"reverse":
			stroke([Vector2(20, 20), Vector2(20, 8), Vector2(5, 8)])
			stroke([Vector2(11, 2), Vector2(5, 8), Vector2(11, 14)])
		"phase":
			stroke([Vector2(3, 5), Vector2(21, 5), Vector2(21, 19), Vector2(3, 19), Vector2(3, 5)])
			stroke([Vector2(12, 5), Vector2(12, 19)])
			stroke([Vector2(16, 9), Vector2(18, 12), Vector2(16, 15)])
		"forest":
			stroke([Vector2(12, 2), Vector2(19, 11), Vector2(16, 11), Vector2(22, 18), Vector2(2, 18),
				Vector2(8, 11), Vector2(5, 11), Vector2(12, 2)])
			stroke([Vector2(12, 18), Vector2(12, 22)])
		"locker":
			draw_rect(Rect2(4, 9, 16, 11), _color, false, 1.7, true)
			stroke([Vector2(8, 9), Vector2(8, 5), Vector2(16, 5), Vector2(16, 9)])
			stroke([Vector2(4, 13), Vector2(20, 13)])
		"credits":
			draw_arc(Vector2(12, 12), 8.0, 0, TAU, 28, _color, 1.7, true)
			stroke([Vector2(12, 8), Vector2(12, 16)])
		"flag":
			stroke([Vector2(5, 21), Vector2(5, 4), Vector2(19, 4), Vector2(16, 8), Vector2(19, 12), Vector2(5, 12)])
		"endless":
			stroke([Vector2(12, 12), Vector2(8, 7), Vector2(4, 7), Vector2(2, 10), Vector2(2, 14), Vector2(4, 17), Vector2(8, 17), Vector2(16, 7), Vector2(20, 7), Vector2(22, 10), Vector2(22, 14), Vector2(20, 17), Vector2(16, 17), Vector2(12, 12)])
		"calendar":
			draw_rect(Rect2(4, 5, 16, 15), _color, false, 1.7, true)
			stroke([Vector2(8, 3), Vector2(8, 7)])
			stroke([Vector2(16, 3), Vector2(16, 7)])
			stroke([Vector2(4, 10), Vector2(20, 10)])
		"medal":
			draw_arc(Vector2(12, 14.5), 5.4, 0, TAU, 24, _color, 1.7, true)
			stroke([Vector2(8, 10.8), Vector2(5, 3), Vector2(9, 3), Vector2(12, 9)])
			stroke([Vector2(16, 10.8), Vector2(19, 3), Vector2(15, 3), Vector2(12, 9)])
		"runner":
			draw_arc(Vector2(12, 7), 3.5, 0, TAU, 24, _color, 1.7, true)
			draw_arc(Vector2(12, 22), 8.0, PI, TAU, 24, _color, 1.7, true)
		"package":
			stroke([Vector2(12, 3), Vector2(21, 7), Vector2(21, 17), Vector2(12, 21), Vector2(3, 17), Vector2(3, 7), Vector2(12, 3)])
			stroke([Vector2(3, 7), Vector2(12, 11), Vector2(21, 7)])
			stroke([Vector2(12, 11), Vector2(12, 21)])
		"arrow":
			stroke([Vector2(4, 12), Vector2(20, 12)])
			stroke([Vector2(14, 6), Vector2(20, 12), Vector2(14, 18)])
		"check":
			stroke([Vector2(5, 12), Vector2(10, 17), Vector2(20, 6)])
		"lock":
			draw_rect(Rect2(6, 11, 12, 9), _color, false, 1.7, true)
			draw_arc(Vector2(12, 9.5), 4, PI, TAU, 20, _color, 1.7, true)
		"pause":
			draw_rect(Rect2(7, 5, 3, 14), _color)
			draw_rect(Rect2(14, 5, 3, 14), _color)
		"shield":
			stroke([Vector2(12, 3), Vector2(20, 6), Vector2(20, 13), Vector2(17, 18), Vector2(12, 21),
				Vector2(7, 18), Vector2(4, 13), Vector2(4, 6), Vector2(12, 3)])
		"magnet":
			stroke([Vector2(4, 5), Vector2(4, 13), Vector2(7, 18), Vector2(12, 20), Vector2(17, 18),
				Vector2(20, 13), Vector2(20, 5), Vector2(15, 5), Vector2(15, 13), Vector2(12, 15),
				Vector2(9, 13), Vector2(9, 5), Vector2(4, 5)])
			stroke([Vector2(4, 9), Vector2(9, 9)])
			stroke([Vector2(15, 9), Vector2(20, 9)])

func stroke(points: PackedVector2Array) -> void:
	draw_polyline(points, _color, 1.75, true)
