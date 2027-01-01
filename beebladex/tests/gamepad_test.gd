extends SceneTree
## Regresión de mando y 2P (R21/R22): teclado y mando no se cruzan, los dos
## jugadores pueden cargar a la vez y el impulso se asigna por jugador/pad.
## Usa inyección manual en GamepadInput, así que corre headless.

var main: Node
var phase := "boot"
var t := 0
var ok := true

func chk(cond: bool, tag: String) -> void:
	if not cond:
		ok = false
		print("  CHECK FAIL: ", tag)

func key(code: Key, pressed: bool = true, echo: bool = false) -> InputEventKey:
	var e := InputEventKey.new()
	e.keycode = code
	e.pressed = pressed
	e.echo = echo
	return e

func press_key(code: Key, pressed: bool = true) -> void:
	main._input(key(code, pressed))

func setup(mode: int) -> void:
	main.gamepad.clear_inject()
	main._reset_match()
	main.mode_select.selected = 1
	main.input_mode = mode
	main.input_select.selected = mode
	main._start_match()

func axis(pad: int, axis: int, value: float) -> void:
	main.gamepad.inject_axis(pad, axis, value)

func button(pad: int, btn: int, pressed: bool = true) -> void:
	main.gamepad.inject_button(pad, btn, pressed)

func _process(_delta: float) -> bool:
	if main == null:
		seed(1234)
		root.size = Vector2i(1280, 720)
		main = load("res://scenes/main.tscn").instantiate()
		root.add_child(main)
		return false
	t += 1
	match phase:
		"boot":
			if t == 3:
				chk(GamepadInput.BTN_A == JOY_BUTTON_A and GamepadInput.BTN_DPAD_UP == JOY_BUTTON_DPAD_UP, "PAD_GODOT_MAPPING")
				chk(GamepadInput.DRAGONRISE_BUTTONS[0] == GamepadInput.BTN_X and GamepadInput.DRAGONRISE_BUTTONS[2] == GamepadInput.BTN_A, "PAD_PHYSICAL_NUMBER_MAPPING")
				main.gamepad.inject_axis(4, 1, 1.0)
				main.menu_row = 0
				main._gamepad_menu_held(0.016)
				chk(main.menu_row == 1, "PAD_MENU_FIRST_PRESS_NONZERO_ID")
				chk(main._pad_for_player(1) == 4, "PAD_NONZERO_ID")
				main.gamepad.clear_inject()
				chk(main._keyboard_controls(1), "KBD_1P_P1")
				chk(not main._keyboard_controls(2), "KBD_1P_NO_P2_KEYBOARD")
				main.menu_row = 7
				button(0, GamepadInput.BTN_A, true)
				phase = "menu_gamepad_wait"
				t = 0
		"menu_gamepad_wait":
			if t == 3:
				chk(main.state == main.State.READY_P1, "PAD_MENU_A_START")
				chk(not main.p1_charging and not main.p1_ready, "PAD_MENU_CONFIRM_DOES_NOT_LAUNCH")
				button(0, GamepadInput.BTN_A, false)
				main._gamepad_charge_held()
				button(0, GamepadInput.BTN_B, true)
				main._gamepad_charge_held()
				chk(not main.p1_charging, "PAD_FRONT_IGNORED")
				button(0, GamepadInput.BTN_B, false)
				main._gamepad_charge_held()
				chk(not main.p1_ready, "PAD_FRONT_RELEASE_IGNORED")
				axis(0, 4, 1.0)
				main._gamepad_charge_held()
				axis(0, 4, 0.0)
				main._gamepad_charge_held()
				chk(main.p1_ready and main._countdown_running, "PAD_TRIGGER_RELEASE_LAUNCHES")
				chk(main.pad_probe_layer != null, "PROBE_LAYER")
				phase = "probe_test"
				t = 0
		"probe_test":
			if t == 2:
				main._input(key(KEY_F1))
				chk(main.pad_probe_layer.visible, "PROBE_OPEN")
				main._gamepad_held(0.016)
				chk(main.pad_probe_layer.visible, "PROBE_NO_FLICKER")
			if t == 5:
				main._input(key(KEY_F1))
				phase = "probe_wait"
				t = 0
		"probe_wait":
			if t == 3:
				chk(not main.pad_probe_layer.visible, "PROBE_CLOSE")
				main._handle_gamepad_button(0, GamepadInput.BTN_BACK, true)
				chk(main.state == main.State.SELECT, "PAD_SELECT_EXITS_COUNTDOWN")
				main._start_match()
				main.state = main.State.RESULT
				main._handle_gamepad_button(0, GamepadInput.BTN_BACK, true)
				chk(main.state == main.State.SELECT, "PAD_SELECT_EXITS_RESULT")
				setup(0)
				phase = "kbd_charge"
				t = 0
		"kbd_charge":
			if t == 2:
				press_key(KEY_LEFT, true)
			if t == 3:
				press_key(KEY_RIGHT, true)
			if t == 4:
				chk(main.p1_charging and main.p2_charging, "KBD_BOTH_CHARGE")
				main.p1_aim_deg = 0.0
				main.p2_aim_deg = 0.0
				press_key(KEY_UP, true)
				press_key(KEY_UP, false)
				press_key(KEY_W, true)
				press_key(KEY_W, false)
				chk(main.p1_aim_deg != 0.0 and main.p2_aim_deg != 0.0, "KBD_2P_AIM")
			if t == 5:
				press_key(KEY_LEFT, false)
			if t == 6:
				press_key(KEY_RIGHT, false)
			if t == 10:
				chk(main.p1_ready and main.p2_ready, "KBD_BOTH_READY")
				chk(main._countdown_running, "KBD_BOTH_COUNTDOWN")
				setup(1)
				phase = "mode1_keys"
				t = 0
		"mode1_keys":
			if t == 2:
				press_key(KEY_LEFT, true)
			if t == 3:
				chk(not main.p1_charging, "MODE1_KEY_LEFT_NOT_P1")
			if t == 4:
				press_key(KEY_RIGHT, true)
			if t == 5:
				chk(main.p2_charging, "MODE1_KEY_RIGHT_P2")
			if t == 6:
				press_key(KEY_RIGHT, false)
			if t == 7:
				chk(main.p2_ready, "MODE1_P2_READY")
				main.p1_aim_deg = 0.0
				main.p2_aim_deg = 0.0
				press_key(KEY_UP, true)
				press_key(KEY_UP, false)
				chk(main.p1_aim_deg == 0.0, "MODE1_KEY_UP_NOT_P1")
				press_key(KEY_W, true)
				press_key(KEY_W, false)
				chk(main.p2_aim_deg != 0.0, "MODE1_KEY_W_P2")
				axis(0, 3, -1.0)
				phase = "mode1_pad_aim"
				t = 0
		"mode1_pad_aim":
			if t == 20:
				chk(main.p1_aim_deg != 0.0, "MODE1_PAD_UP_P1")
				axis(0, 3, 0.0)
				axis(0, 4, 1.0)
				phase = "mode1_pad_charge"
				t = 0
		"mode1_pad_charge":
			if t == 2:
				chk(main.p1_charging, "MODE1_PAD_LEFT_CHARGE_P1")
			if t == 4:
				axis(0, 4, 0.0)
			if t == 8:
				chk(main.p1_ready and main._countdown_running, "MODE1_PAD_P1_READY_COUNTDOWN")
				setup(2)
				phase = "mode2_keys"
				t = 0
		"mode2_keys":
			if t == 2:
				press_key(KEY_LEFT, true)
			if t == 3:
				chk(main.p1_charging, "MODE2_KEY_LEFT_P1")
			if t == 4:
				press_key(KEY_RIGHT, true)
			if t == 5:
				chk(not main.p2_charging, "MODE2_KEY_RIGHT_NOT_P2")
			if t == 6:
				press_key(KEY_LEFT, false)
			if t == 7:
				press_key(KEY_RIGHT, false)
			if t == 8:
				chk(main.p1_ready, "MODE2_P1_READY")
				main.p1_aim_deg = 0.0
				main.p2_aim_deg = 0.0
				press_key(KEY_UP, true)
				press_key(KEY_UP, false)
				chk(main.p1_aim_deg != 0.0, "MODE2_KEY_UP_P1")
				press_key(KEY_W, true)
				press_key(KEY_W, false)
				chk(main.p2_aim_deg == 0.0, "MODE2_KEY_W_NOT_P2")
				axis(0, 1, -1.0)
				phase = "mode2_pad_aim"
				t = 0
		"mode2_pad_aim":
			if t == 20:
				chk(main.p2_aim_deg != 0.0, "MODE2_PAD_UP_P2")
				axis(0, 1, 0.0)
				axis(0, 5, 1.0)
				phase = "mode2_pad_charge"
				t = 0
		"mode2_pad_charge":
			if t == 2:
				chk(main.p2_charging, "MODE2_PAD_RIGHT_CHARGE_P2")
			if t == 4:
				axis(0, 5, 0.0)
			if t == 8:
				chk(main.p2_ready and main._countdown_running, "MODE2_PAD_P2_READY_COUNTDOWN")
				setup(3)
				phase = "mode3_pad_charge"
				t = 0
		"mode3_pad_charge":
			if t == 2:
				axis(0, 4, 1.0)
			if t == 3:
				axis(1, 5, 1.0)
			if t == 4:
				chk(main.p1_charging and main.p2_charging, "MODE3_PADS_CHARGE_BOTH")
			if t == 6:
				axis(0, 4, 0.0)
			if t == 7:
				axis(1, 5, 0.0)
			if t == 11:
				chk(main.p1_ready and main.p2_ready and main._countdown_running, "MODE3_PADS_READY_COUNTDOWN")
				setup(4)
				phase = "mode4_shared_charge"
				t = 0
		"mode4_shared_charge":
			if t == 2:
				axis(0, 4, 1.0)
			if t == 3:
				axis(0, 5, 1.0)
			if t == 4:
				chk(main.p1_charging and main.p2_charging, "MODE4_SHARED_CHARGE_BOTH")
			if t == 6:
				axis(0, 4, 0.0)
			if t == 7:
				axis(0, 5, 0.0)
			if t == 11:
				chk(main.p1_ready and main.p2_ready and main._countdown_running, "MODE4_SHARED_READY_COUNTDOWN")
				phase = "wait_battle"
				t = 0
		"wait_battle":
			if main.state == main.State.BATTLE:
				button(0, GamepadInput.BTN_A, true)
				button(0, GamepadInput.BTN_X, true)
				phase = "boost_check"
				t = 0
			elif t > 600:
				chk(false, "MODE4_WAIT_BATTLE")
				phase = "done"
				t = 0
		"boost_check":
			if t == 3:
				chk(main.p1_boost_cd > 0.0, "MODE4_P1_BOOST")
				chk(main.p2_boost_cd > 0.0, "MODE4_P2_BOOST")
				chk(not main._keyboard_controls(1) and not main._keyboard_controls(2), "MODE4_NO_KEYBOARD")
				main._refresh_menu_chip()
				chk(main.menu_chip_label.text.contains("SELECT"), "PAD_SELECT_HINT")
				main._handle_gamepad_button(0, GamepadInput.BTN_BACK, true)
				chk(main.state == main.State.SELECT, "PAD_SELECT_EXITS_BATTLE")
				phase = "done"
				t = 0
		"done":
			print("GAMEPAD TEST: ", "PASS" if ok else "FAIL")
			quit(1 if not ok else 0)
			return true
	return false
