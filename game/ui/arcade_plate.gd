extends Control

var _accent: Color
var _primary: bool
var _active: bool
var _button: Button

func _init(accent: Color, primary: bool, active: bool) -> void:
	_accent = accent
	_primary = primary
	_active = active
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	show_behind_parent = true

func _ready() -> void:
	_button = get_parent() as Button
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	resized.connect(queue_redraw)
	_button.mouse_entered.connect(queue_redraw)
	_button.mouse_exited.connect(queue_redraw)
	_button.button_down.connect(queue_redraw)
	_button.button_up.connect(queue_redraw)

func _draw() -> void:
	var cut := minf(17.0, size.y * 0.35)
	var points := PackedVector2Array([
		Vector2(cut, 1.0), Vector2(size.x - 1.0, 1.0),
		Vector2(size.x - cut, size.y - 1.0), Vector2(1.0, size.y - 1.0),
	])
	var fill := _accent if _primary else Color("#141b33f5")
	var line := _accent if _primary or _active else Color("#596177")
	if _button.disabled:
		fill = Color("#181f30")
		line = Color("#3f485c")
	elif _button.get_draw_mode() == BaseButton.DRAW_PRESSED:
		fill = fill.darkened(0.20)
	elif _button.is_hovered():
		fill = fill.lightened(0.13)
	draw_colored_polygon(points, fill)
	points.append(points[0])
	draw_polyline(points, line, 1.5, true)
	if _active and not _primary:
		draw_line(Vector2(cut, size.y - 1.5), Vector2(size.x - cut - 8.0, size.y - 1.5), _accent, 2.5, true)
