extends SceneTree
## Identifica botones impresos 1–4 por pulsación física, en orden.
var elapsed := 0.0
var number := 1
var waiting_release := false
var detected := -1
var label: Label

func _initialize() -> void:
	root.size = Vector2i(850, 300)
	label = Label.new()
	label.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", 26)
	root.add_child(label)
	_prompt()

func _prompt() -> void:
	label.text = "MANDO: pulsa y suelta el botón %d" % number

func _process(delta: float) -> bool:
	elapsed += delta
	for pad in Input.get_connected_joypads():
		if waiting_release:
			if not Input.is_joy_button_pressed(pad, detected):
				waiting_release = false
				number += 1
				if number > 4:
					label.text = "Botones registrados. Gracias."
					quit()
					return true
				_prompt()
		else:
			for button in range(0, 4):
				if Input.is_joy_button_pressed(pad, button):
					detected = button
					waiting_release = true
					print("BOTON_IMPRESO_%d=%d" % [number, button])
					label.text = "Suelta el botón %d" % number
					break
	if elapsed >= 90.0:
		print("TIEMPO AGOTADO número=", number)
		quit(1)
		return true
	return false
