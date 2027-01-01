extends Control
## Splash animado de BEYBLADEX: logo, hoja/rotor girando, barra de carga y
## "pulsa para empezar". Se quita solo a los `duration` segundos o al pulsar.

signal finished
signal start_requested

var duration: float = 2.5
var elapsed: float = 0.0
var closing: bool = false
var _fade: float = 0.0
var _t: float = 0.0

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	set_process(true)
	set_process_input(true)
	queue_redraw()

func _process(delta: float) -> void:
	if closing:
		_fade += delta / 0.32
		modulate.a = clampf(1.0 - _fade, 0.0, 1.0)
		if _fade >= 1.0:
			visible = false
			finished.emit()
			queue_free()
		return
	elapsed += delta
	_t += delta
	if elapsed >= duration:
		_dismiss()
	queue_redraw()

func _input(event: InputEvent) -> void:
	if closing:
		return
	var skip := false
	if event is InputEventKey and event.pressed and not event.echo:
		skip = true
	elif event is InputEventMouseButton and event.pressed:
		skip = true
	if skip:
		start_requested.emit()
		_dismiss()
		get_viewport().set_input_as_handled()

func skip() -> void:
	_dismiss()

func _dismiss() -> void:
	if closing:
		return
	closing = true
	set_process_input(false)

func _draw() -> void:
	var w := maxf(size.x, 1.0)
	var h := maxf(size.y, 1.0)
	var c := Vector2(w * 0.5, h * 0.405)
	var k := minf(w / 1280.0, h / 720.0)
	var bold_font := UiTheme.bold()
	var semi := UiTheme.semibold()

	# Fondo oscuro con halo central.
	draw_rect(Rect2(0, 0, w, h), Color(0.018, 0.024, 0.045, 1.0))
	for i in 7:
		var f := float(i) / 6.0
		var rad := (360.0 - f * 260.0) * k
		var glow := Color(0.10 + 0.10 * (1.0 - f), 0.42, 1.0, 0.035 + 0.03 * (1.0 - f))
		draw_circle(c, rad, glow)
	draw_circle(c, 250.0 * k, Color(0.10, 0.22, 0.42, 0.22))

	# Rejilla/velocidad de fondo.
	for i in 18:
		var y := (float(i) / 18.0) * h
		draw_line(Vector2(0, y), Vector2(w, y), Color(0.30, 0.45, 0.70, 0.035), 1.0)
	for i in 12:
		var a := float(i) / 12.0 * TAU + _t * 0.12
		var p0 := c + Vector2(cos(a), sin(a)) * (330.0 * k)
		var p1 := c + Vector2(cos(a), sin(a)) * (430.0 * k)
		draw_line(p0, p1, Color(0.35, 0.60, 0.95, 0.10), 2.0 * k)

	# Hoja/ala izquierda (cian) y derecha (naranja), respirando.
	var pulse := 1.0 + 0.03 * sin(_t * 2.4)
	var wing_y := 96.0 * k * pulse
	var wing_x := 190.0 * k * pulse
	var hub := 40.0 * k
	var left := PackedVector2Array([
		c + Vector2(-hub, -hub * 0.45),
		c + Vector2(-wing_x, -wing_y * 0.42),
		c + Vector2(-wing_x * 0.84, 0.0),
		c + Vector2(-wing_x * 1.02, wing_y * 0.50),
		c + Vector2(-hub, hub * 0.50),
	])
	var right := PackedVector2Array([
		c + Vector2(hub, -hub * 0.45),
		c + Vector2(wing_x, -wing_y * 0.42),
		c + Vector2(wing_x * 0.84, 0.0),
		c + Vector2(wing_x * 1.02, wing_y * 0.50),
		c + Vector2(hub, hub * 0.50),
	])
	draw_colored_polygon(left, Color(0.06, 0.50, 0.95, 0.30))
	draw_colored_polygon(right, Color(1.0, 0.42, 0.14, 0.28))
	draw_polyline(_closed(left), Color(0.25, 0.78, 1.0, 0.90), 3.0 * k)
	draw_polyline(_closed(right), Color(1.0, 0.58, 0.25, 0.90), 3.0 * k)

	# Rotor central girando (3 aspas + muescas).
	var spin := _t * 5.0
	draw_arc(c, hub * 1.02, 0.0, TAU, 64, Color(1.0, 0.78, 0.25, 0.95), 4.0 * k)
	draw_arc(c, hub * 0.78, 0.0, TAU, 48, Color(1.0, 0.78, 0.25, 0.35), 2.0 * k)
	for i in 3:
		var a := spin + float(i) * TAU / 3.0
		var p0 := c + Vector2(cos(a - 0.28), sin(a - 0.28)) * hub * 0.22
		var p1 := c + Vector2(cos(a), sin(a)) * hub * 0.92
		var p2 := c + Vector2(cos(a + 0.34), sin(a + 0.34)) * hub * 0.92
		draw_colored_polygon(PackedVector2Array([p0, p1, p2]), Color(1.0, 0.82, 0.32, 0.95))
	draw_circle(c, hub * 0.18, Color(1.0, 0.95, 0.80, 1.0))

	# Título y subtítulo.
	draw_string(bold_font, Vector2(0, c.y + 195.0 * k), "BEYBLADEX", HORIZONTAL_ALIGNMENT_CENTER, w, int(76.0 * k), Color(1, 1, 1, 1))
	var tag := "PROTOTIPO · BEYBLADE X SIM"
	draw_string(semi, Vector2(0, c.y + 230.0 * k), tag, HORIZONTAL_ALIGNMENT_CENTER, w, int(16.0 * k), Color(0.45, 0.82, 1.0, 1.0))
	var tag2 := "Estadio oficial Xtreme · 13 pistas · 24 blades · física real"
	draw_string(semi, Vector2(0, c.y + 254.0 * k), tag2, HORIZONTAL_ALIGNMENT_CENTER, w, int(14.0 * k), Color(0.60, 0.68, 0.80, 1.0))

	# Barra de carga.
	var bar_w := 420.0 * k
	var bar_h := 6.0 * k
	var bar_x := (w - bar_w) * 0.5
	var bar_y := c.y + 286.0 * k
	draw_rect(Rect2(bar_x, bar_y, bar_w, bar_h), Color(1, 1, 1, 0.10))
	var prog := clampf(elapsed / maxf(duration, 0.01), 0.0, 1.0)
	draw_rect(Rect2(bar_x, bar_y, bar_w * prog, bar_h), Color(0.22, 0.82, 1.0, 1.0))
	draw_rect(Rect2(bar_x + bar_w * prog - 12.0 * k, bar_y - 2.0 * k, 12.0 * k, bar_h + 4.0 * k), Color(1, 1, 1, 0.55))

	# Prompt parpadeante.
	var blink := 0.55 + 0.45 * absf(sin(_t * 3.2))
	draw_string(semi, Vector2(0, bar_y + 42.0 * k), "PULSA CUALQUIER TECLA O HAZ CLIC PARA EMPEZAR", HORIZONTAL_ALIGNMENT_CENTER, w, int(15.0 * k), Color(0.92, 0.95, 1.0, blink))
	draw_string(semi, Vector2(0, h - 26.0 * k), "v0.18 · Godot 4.8 · Arena procedural", HORIZONTAL_ALIGNMENT_CENTER, w, int(12.0 * k), Color(0.45, 0.52, 0.65, 0.8))

func _closed(pts: PackedVector2Array) -> PackedVector2Array:
	var out := PackedVector2Array(pts)
	if out.size() > 0:
		out.append(out[0])
	return out
