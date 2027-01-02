extends SceneTree
## R40: cámara controlable con el mando en combate.
## Cruceta ↑/↓ (o stick derecho arriba/abajo) acerca y aleja; el stick derecho
## en horizontal orbita; R3 cambia de preset. Fuera de BATTLE no toca nada
## (en READY la cruceta apunta el lanzamiento).

var main: Node
var f := 0
var ok := true
var dist0 := 0.0
var dist_zoom := 0.0
var dist_back := 0.0
var yaw0 := 0.0

func chk(cond: bool, tag: String) -> void:
	if not cond:
		ok = false
		print("  CHECK FAIL: ", tag)

func _process(_d: float) -> bool:
	if main == null:
		seed(1234)
		root.size = Vector2i(1280, 720)
		main = load("res://scenes/main.tscn").instantiate()
		root.add_child(main)
		return false
	f += 1
	if f == 3:
		chk(main.camera_rig != null, "C_RIG")
		chk(main.camera_rig.has_method("zoom_by"), "C_ZOOM_FN")
		chk(main.camera_rig.has_method("orbit_by"), "C_ORBIT_FN")
		# Fuera de combate la cruceta no mueve la cámara (sirve para apuntar).
		main.state = main.State.READY_P1
		dist0 = main.camera_rig._distance
		main.gamepad.inject_button(0, GamepadInput.BTN_DPAD_UP, true)
		main._poll_camera_gamepad(0.2)
		chk(is_equal_approx(main.camera_rig._distance, dist0), "C_READY_NO_ZOOM")
		main.gamepad.clear_inject()
		# En combate: cruceta abajo aleja (modo libre).
		main.state = main.State.BATTLE
		dist0 = main.camera_rig._distance
		main.gamepad.inject_button(0, GamepadInput.BTN_DPAD_DOWN, true)
		main._poll_camera_gamepad(0.2)
		main.gamepad.clear_inject()
		dist_zoom = main.camera_rig._distance
		chk(dist_zoom > dist0 + 0.1, "C_ZOOM_OUT")
		chk(main.camera_rig.mode == "free", "C_FREE_MODE")
		# cruceta arriba acerca
		main.gamepad.inject_button(0, GamepadInput.BTN_DPAD_UP, true)
		main._poll_camera_gamepad(0.2)
		main.gamepad.clear_inject()
		dist_back = main.camera_rig._distance
		chk(dist_back < dist_zoom - 0.1, "C_ZOOM_IN")
		# stick derecho horizontal orbita (yaw cambia)
		yaw0 = main.camera_rig._yaw
		main.gamepad.inject_axis(0, JOY_AXIS_RIGHT_X, 1.0)
		main._poll_camera_gamepad(0.2)
		main.gamepad.clear_inject()
		chk(absf(main.camera_rig._yaw - yaw0) > 0.05, "C_ORBIT")
		# stick derecho vertical acerca/aleja también
		dist0 = main.camera_rig._distance
		main.gamepad.inject_axis(0, JOY_AXIS_RIGHT_Y, 1.0)
		main._poll_camera_gamepad(0.2)
		main.gamepad.clear_inject()
		chk(main.camera_rig._distance > dist0 + 0.05, "C_STICK_ZOOM")
		# R3 cambia el preset (modo libre -> auto)
		main.camera_rig.mode = "free"
		main._handle_gamepad_button(0, GamepadInput.BTN_RSTICK, true)
		chk(main.camera_rig.mode == "auto", "C_R3_PRESET")
		# La tecla + y - también hacen zoom (antes solo la rueda del ratón)
		main.camera_rig.set_preset("auto")
		dist0 = main.camera_rig._distance
		var e := InputEventKey.new()
		e.keycode = KEY_MINUS
		e.pressed = true
		main.camera_rig._unhandled_input(e)
		chk(main.camera_rig._distance > dist0 + 0.01, "C_KEY_MINUS")
		print("CAMERA PAD TEST: ", "PASS" if ok else "FAIL")
		quit(1 if not ok else 0)
		return true
	return false
