extends SceneTree
## R28: aviso «ultima vuelta», camara lenta del golpe decisivo y empujon de
## camara en los impactos fuertes.

var main: Node
var f := 0
var step := 0
var ok := true
var z0 := 0.0

func chk(cond: bool, tag: String) -> void:
	if not cond:
		ok = false
		print("  CHECK FAIL: ", tag)

func _process(_delta: float) -> bool:
	if main == null:
		seed(4242)
		root.size = Vector2i(1280, 720)
		main = load("res://scenes/main.tscn").instantiate()
		root.add_child(main)
		return false
	f += 1
	match step:
		0:
			if f > 3:
				main.p1_select.selected = 1
				main.p2_select.selected = 16
				main._apply_models()
				main._start_match()
				main._quick_launch()
				step = 1
				f = 0
		1:
			if main.state == main.State.BATTLE and f > 5:
				chk(main.last_spin_label != null, "L_NOTICE_NODE")
				chk(not main.last_spin_label.visible, "L_NOTICE_HIDDEN")
				# Giro de P1 al 15 % del nominal -> aviso, sin terminar la ronda.
				main.p1.desired_spin = signf(main.p1.desired_spin) * 0.15 * main.p1.spin_speed
				main.p1.spin_decay = 0.0
				step = 2
				f = 0
		2:
			if f == 3:
				chk(main.p1.get_spin_ratio() <= GameConfig.LOW_SPIN_WARNING, "L_RATIO ratio=%s" % str(main.p1.get_spin_ratio()))
				chk(main.last_spin_label.visible, "L_NOTICE_SHOWN")
				chk(str(main.last_spin_label.text).contains("ÚLTIMA VUELTA"), "L_NOTICE_TEXT text=%s" % str(main.last_spin_label.text))
				chk(str(main.last_spin_label.text).contains("P1"), "L_NOTICE_PLAYER")
				chk(main._last_spin_announced[0], "L_FLAG_P1")
				# Solo se anuncia una vez.
				main._update_hud()
				chk(main._last_spin_timer <= main.LAST_SPIN_NOTICE_SECONDS, "L_ONCE")
				step = 3
				f = 0
		3:
			if f > 130:
				chk(not main.last_spin_label.visible, "L_NOTICE_FADES")
				step = 4
				f = 0
		4:
			# Camara lenta y empujon de camara.
			chk(Engine.time_scale == 1.0, "C_SCALE_BASE")
			main.start_slowmo()
			chk(is_equal_approx(Engine.time_scale, main.SLOWMO_SCALE), "C_SLOWMO_ON")
			z0 = main.camera_rig.get_node("Camera3D").position.z
			main.camera_rig.punch(0.18)
			step = 5
			f = 0
		5:
			if f == 3:
				var z1: float = main.camera_rig.get_node("Camera3D").position.z
				chk(z1 < z0 - 0.2, "C_PUNCH z0=%s z1=%s" % [str(z0), str(z1)])
				step = 6
				f = 0
		6:
			if f == 6:
				# El reloj real devuelve la escala sola pasados SLOWMO_MS.
				OS.delay_msec(int(main.SLOWMO_MS) + 120)
				main._update_slowmo()
				chk(Engine.time_scale == 1.0, "C_SLOWMO_AUTO")
				main.start_slowmo()
				chk(is_equal_approx(Engine.time_scale, main.SLOWMO_SCALE), "C_SLOWMO_ON2")
				main._end_slowmo()
				chk(Engine.time_scale == 1.0, "C_SLOWMO_OFF")
				step = 7
				f = 0
		7:
			if f > 120:
				var z2: float = main.camera_rig.get_node("Camera3D").position.z
				chk(z2 > z0 - 0.12, "C_PUNCH_DECAYS z0=%s z2=%s" % [str(z0), str(z2)])
				# _reset_battle deja la escala en 1 y el aviso oculto.
				main.start_slowmo()
				main._reset_battle()
				chk(Engine.time_scale == 1.0, "C_RESET_SCALE")
				chk(not main.last_spin_label.visible, "C_RESET_NOTICE")
				chk(not main._last_spin_announced[0] and not main._last_spin_announced[1], "C_RESET_FLAGS")
				print("FINISH FEEDBACK TEST: ", "PASS" if ok else "FAIL")
				quit(0 if ok else 1)
	return false
