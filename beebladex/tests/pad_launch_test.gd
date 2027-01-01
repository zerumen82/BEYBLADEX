extends SceneTree
## R28b: el mando tambien lanza con un boton (A/X/Start) en READY. Antes solo
## valia el gatillo, asi que en 2P con un mando cuyo HID no reporta gatillos la
## ronda se quedaba esperando y el marcador no avanzaba nunca.

var main: Node
var f := 0
var phase := "boot"
var ok := true

func chk(cond: bool, tag: String) -> void:
	if not cond:
		ok = false
		print("  CHECK FAIL: ", tag)

func key(code: int, pressed: bool) -> InputEventKey:
	var e := InputEventKey.new()
	e.keycode = code
	e.pressed = pressed
	return e

func setup_2p(mode: int) -> void:
	main.gamepad.clear_inject()
	main._reset_match()
	main.mode_select.selected = 1
	main.input_mode = mode
	main.input_select.selected = mode
	main._apply_models()
	main._start_match()

func _process(_d: float) -> bool:
	if main == null:
		seed(31337)
		root.size = Vector2i(1280, 720)
		main = load("res://scenes/main.tscn").instantiate()
		root.add_child(main)
		return false
	if main.splash != null:
		main.splash.skip()
	f += 1
	match phase:
		"boot":
			if f > 3:
				main.gamepad.clear_inject()
				main._reset_match()
				main.mode_select.selected = 0
				main._apply_models()
				main._start_match()
				phase = "1p"
				f = 0
		"1p":
			if f == 4:
				main.gamepad.inject_axis(0, 3, 0.0)
				main._handle_gamepad_button(0, GamepadInput.BTN_A, true)
				chk(main.p1_ready, "A_1P_READY")
				chk(main._countdown_running, "A_1P_COUNTDOWN")
				main.gamepad.clear_inject()
				setup_2p(1)
				phase = "2p_pad"
				f = 0
		"2p_pad":
			if f == 4:
				main.gamepad.inject_axis(0, 3, 0.0)
				main._handle_gamepad_button(0, GamepadInput.BTN_A, true)
				chk(main.p1_ready, "A_2P_P1_READY")
				chk(not main.p2_ready, "A_2P_P2_STILL_IDLE")
				chk(not main._countdown_running, "A_2P_NO_COUNTDOWN_YET")
				main._input(key(KEY_RIGHT, true))
			if f == 7:
				main._input(key(KEY_RIGHT, false))
			if f == 12:
				chk(main.p2_ready, "A_2P_P2_READY")
				chk(main._countdown_running, "A_2P_COUNTDOWN")
				phase = "battle"
				f = 0
		"battle":
			if main.state == main.State.BATTLE:
				chk(main.p1.launched and main.p2.launched, "A_2P_LAUNCHED")
				main.p1.contacted = true
				main.p2.contacted = true
				main.p1.call("_burst")
				phase = "result"
				f = 0
			elif f > 400:
				ok = false
				print("  CHECK FAIL: no llega a BATTLE (state=%d)" % main.state)
				quit(1)
				return true
		"result":
			if main.state == main.State.RESULT:
				chk(main.p1_score == 0 and main.p2_score == 1, "A_2P_SCORE p1=%d p2=%d" % [main.p1_score, main.p2_score])
				chk(str(main.winner_label.text).contains("P2"), "A_2P_WINNER")
				main._result_continue()
				phase = "second"
				f = 0
			elif f > 900:
				ok = false
				print("  CHECK FAIL: sin RESULT")
				quit(1)
				return true
		"second":
			if f == 6:
				# Segunda ronda: el boton vuelve a lanzar sin soltar nada raro.
				main.gamepad.inject_axis(0, 3, 0.0)
				main._handle_gamepad_button(0, GamepadInput.BTN_A, true)
				main.gamepad.inject_axis(0, 4, 1.0)
				main.gamepad.inject_axis(0, 4, 0.0)
				chk(main.p1_ready, "A_2P_ROUND2_READY")
				print("PAD LAUNCH TEST: ", "PASS" if ok else "FAIL")
				quit(0 if ok else 1)
	return false
