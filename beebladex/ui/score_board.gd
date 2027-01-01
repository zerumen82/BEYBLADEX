extends Control
class_name ScoreBoard
## Marcador con forma de hoja de beyblade: dos alas afiladas (P1 cian, P2
## naranja) alrededor de un rotor central. Se dibuja por código para que la
## silueta sea angular y no un panel redondeado genérico.

var accent_left := Color(0.20, 0.85, 1.0, 1.0)
var accent_right := Color(1.0, 0.62, 0.25, 1.0)
var accent_gold := Color(1.0, 0.76, 0.28, 1.0)
var _t := 0.0

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_process(true)

func _process(delta: float) -> void:
	_t += delta
	queue_redraw()

func _draw() -> void:
	var w := size.x
	var h := size.y
	if w < 20.0 or h < 20.0:
		return
	var cx := w * 0.5
	var cy := h * 0.5
	var hub := 36.0
	var top := 2.0
	var bot := h - 2.0
	var tip_y := cy + 4.0

	# Silueta de hoja: punta afilada, lomo recto y rotor central.
	var full := PackedVector2Array([
		Vector2(2.0, tip_y),
		Vector2(36.0, top + 4.0),
		Vector2(96.0, top + 4.0),
		Vector2(cx - hub - 26.0, top + 6.0),
		Vector2(cx - hub, top),
		Vector2(cx + hub, top),
		Vector2(cx + hub + 26.0, top + 6.0),
		Vector2(w - 96.0, top + 4.0),
		Vector2(w - 36.0, top + 4.0),
		Vector2(w - 2.0, tip_y),
		Vector2(w - 36.0, bot - 4.0),
		Vector2(w - 96.0, bot - 4.0),
		Vector2(cx + hub + 26.0, bot - 6.0),
		Vector2(cx + hub, bot),
		Vector2(cx - hub, bot),
		Vector2(cx - hub - 26.0, bot - 6.0),
		Vector2(96.0, bot - 4.0),
		Vector2(36.0, bot - 4.0),
	])
	var shadow := PackedVector2Array()
	for p in full:
		shadow.append(p + Vector2(0.0, 4.0))
	draw_colored_polygon(shadow, Color(0.0, 0.0, 0.0, 0.35))
	draw_colored_polygon(full, Color(0.022, 0.036, 0.066, 0.93))

	# Tinte de cada ala (polígonos simples, sin cruces).
	var left_fill := PackedVector2Array([
		Vector2(7.0, tip_y),
		Vector2(39.0, top + 7.0),
		Vector2(96.0, top + 7.0),
		Vector2(cx - hub - 24.0, top + 9.0),
		Vector2(cx - hub - 2.0, top + 5.0),
		Vector2(cx - hub - 2.0, bot - 5.0),
		Vector2(cx - hub - 24.0, bot - 9.0),
		Vector2(96.0, bot - 7.0),
		Vector2(39.0, bot - 7.0),
	])
	draw_colored_polygon(left_fill, Color(accent_left.r, accent_left.g, accent_left.b, 0.14))
	var right_fill := PackedVector2Array()
	for p in left_fill:
		right_fill.append(Vector2(w - p.x, p.y))
	draw_colored_polygon(right_fill, Color(accent_right.r, accent_right.g, accent_right.b, 0.14))

	# Bordes luminosos: cian en P1, naranja en P2.
	var left_line := PackedVector2Array([
		Vector2(2.0, tip_y),
		Vector2(36.0, top + 4.0),
		Vector2(96.0, top + 4.0),
		Vector2(cx - hub - 26.0, top + 6.0),
		Vector2(cx - hub, top),
		Vector2(cx - hub, bot),
		Vector2(cx - hub - 26.0, bot - 6.0),
		Vector2(96.0, bot - 4.0),
		Vector2(36.0, bot - 4.0),
		Vector2(2.0, tip_y),
	])
	draw_polyline(left_line, Color(accent_left.r, accent_left.g, accent_left.b, 0.92), 2.2, true)
	var right_line := PackedVector2Array()
	for p in left_line:
		right_line.append(Vector2(w - p.x, p.y))
	draw_polyline(right_line, Color(accent_right.r, accent_right.g, accent_right.b, 0.92), 2.2, true)

	# Líneas de velocidad dentro de cada ala.
	var pulse := 0.62 + 0.20 * sin(_t * 2.2)
	draw_line(Vector2(30.0, cy), Vector2(cx - hub - 24.0, cy - 13.0), Color(accent_left.r, accent_left.g, accent_left.b, pulse), 1.4, true)
	draw_line(Vector2(30.0, cy), Vector2(cx - hub - 24.0, cy + 13.0), Color(accent_left.r, accent_left.g, accent_left.b, pulse * 0.55), 1.2, true)
	draw_line(Vector2(w - 30.0, cy), Vector2(cx + hub + 24.0, cy - 13.0), Color(accent_right.r, accent_right.g, accent_right.b, pulse), 1.4, true)
	draw_line(Vector2(w - 30.0, cy), Vector2(cx + hub + 24.0, cy + 13.0), Color(accent_right.r, accent_right.g, accent_right.b, pulse * 0.55), 1.2, true)

	# Destellos en las puntas.
	draw_circle(Vector2(8.0, tip_y), 2.2, accent_left)
	draw_circle(Vector2(w - 8.0, tip_y), 2.2, accent_right)

	# Rotor central: aro dorado, aspas y muescas de trinquete.
	var center := Vector2(cx, cy)
	draw_circle(center, hub + 8.0, Color(0.015, 0.024, 0.045, 0.95))
	draw_arc(center, hub + 6.0, 0.0, TAU, 56, Color(1.0, 1.0, 1.0, 0.16), 2.0, true)
	draw_arc(center, hub, 0.0, TAU, 56, Color(accent_gold.r, accent_gold.g, accent_gold.b, 0.95), 2.6, true)
	draw_circle(center, hub - 5.0, Color(0.035, 0.055, 0.095, 1.0))
	var spin := _t * 0.9
	for i in range(3):
		var a := spin + TAU * float(i) / 3.0
		var tri := PackedVector2Array([
			center + Vector2(cos(a), sin(a)) * (hub - 10.0),
			center + Vector2(cos(a + 0.55), sin(a + 0.55)) * 8.0,
			center + Vector2(cos(a + 0.22), sin(a + 0.22)) * 8.0,
		])
		draw_colored_polygon(tri, Color(accent_gold.r, accent_gold.g, accent_gold.b, 0.30))
	for i in range(12):
		var ang := TAU * float(i) / 12.0 + spin * 0.35
		var p0 := center + Vector2(cos(ang), sin(ang)) * (hub + 1.5)
		var p1 := center + Vector2(cos(ang), sin(ang)) * (hub + 5.0)
		draw_line(p0, p1, Color(accent_gold.r, accent_gold.g, accent_gold.b, 0.55), 1.6, true)
