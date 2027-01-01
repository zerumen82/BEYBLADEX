extends Control

var color: Color = Color(0.20, 0.85, 1.0, 1.0)
var _t: float = 0.0

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_process(true)

func _process(delta: float) -> void:
	_t += delta
	queue_redraw()

func _draw() -> void:
	if size.x < 4.0 or size.y < 4.0:
		return
	var c := size * 0.5
	var r := minf(size.x, size.y) * 0.44
	draw_arc(c, r, _t, _t + TAU * 0.88, 64, Color(color.r, color.g, color.b, 0.95), 5.0, true)
	draw_arc(c, r * 0.82, _t + PI, _t + PI + TAU * 0.52, 48, Color(color.r, color.g, color.b, 0.28), 3.0, true)
	draw_circle(c, 3.0, color)
