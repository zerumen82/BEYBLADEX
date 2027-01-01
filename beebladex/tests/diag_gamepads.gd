extends SceneTree
## Lectura de dispositivos reales; ejecutar con ventana para disponer de HID.

var elapsed := 0.0

func _process(delta: float) -> bool:
	elapsed += delta
	if elapsed >= 2.0:
		var pads := Input.get_connected_joypads()
		print("MANDOS DETECTADOS: ", pads.size())
		for pad in pads:
			print("  id=", pad, " nombre=", Input.get_joy_name(pad), " mapeo_conocido=", Input.is_joy_known(pad), " guid=", Input.get_joy_guid(pad))
		quit()
		return true
	return false
