extends SceneTree
## Ventana temporal de diagnóstico de entradas físicas; no altera el juego.
var elapsed := 0.0
var status: Label
var buttons := {}
var axes := {}

func _initialize() -> void:
	root.size = Vector2i(850, 300)
	status = Label.new()
	status.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	status.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	status.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	status.add_theme_font_size_override("font_size", 24)
	status.text = "DIAGNÓSTICO DEL MANDO\nPulsa cruceta, stick, botones y gatillos.\nLa ventana se cierra sola en 60 segundos."
	root.add_child(status)

func _process(delta: float) -> bool:
	elapsed += delta
	for pad in Input.get_connected_joypads():
		for b in 20:
			var key := "%d:%d" % [pad, b]
			var pressed := Input.is_joy_button_pressed(pad, b)
			if pressed and not bool(buttons.get(key, false)):
				print("BOTÓN id=", pad, " raw=", b)
				status.text = "Botón detectado: %d\nSigue probando cruceta, stick y gatillos." % b
			buttons[key] = pressed
		for a in 10:
			var key := "%d:%d" % [pad, a]
			var value := Input.get_joy_axis(pad, a)
			if axes.has(key) and absf(value - float(axes[key])) > 0.5:
				print("EJE id=", pad, " eje=", a, " valor=", snappedf(value, 0.01))
				status.text = "Eje detectado: %d (%.2f)\nSigue probando botones y gatillos." % [a, value]
			axes[key] = value
	if elapsed >= 60.0:
		quit()
		return true
	return false
