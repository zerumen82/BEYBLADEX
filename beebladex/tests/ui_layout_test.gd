extends SceneTree
## Regresión de maquetación (R22): ningún panel, rótulo ni titular sale del
## viewport de 1280x720, el menú entra entero (el título quedaba cortado),
## las ayudas ocupan una sola línea, el resultado no duplica texto y el
## retrato del ganador no pisa el titular.
##
## Nace de tres defectos medidos en R21: panel de 704 px en un alto útil de
## 680, ResultLabel partido en dos líneas bajo el retrato y un titular de
## 920 px con escala 1,25.

var main: Node
var f := 0
var step := 0
var ok := true
var bad: Array[String] = []
var vp := Vector2.ZERO

func chk(cond: bool, tag: String) -> void:
	if not cond:
		ok = false
		print("  CHECK FAIL: ", tag)

func _key(code: int, pressed: bool = true) -> InputEventKey:
	var e := InputEventKey.new()
	e.keycode = code
	e.pressed = pressed
	return e

func _inside(rect: Rect2, tag: String) -> void:
	if rect.position.x < -0.5 or rect.position.y < -0.5 or rect.end.x > vp.x + 0.5 or rect.end.y > vp.y + 0.5:
		ok = false
		bad.append("%s rect=%s vp=%s" % [tag, rect, vp])
		print("  OUT OF VIEW: ", tag, " rect=", rect, " vp=", vp)

func _lines(lbl: Label) -> int:
	if lbl == null or not lbl.visible or lbl.text == "":
		return 0
	return lbl.get_line_count()

func _panel_fits(tag: String) -> void:
	var panel := main.get_node("UI/Panel") as Control
	var btn := main.get_node("UI/Panel/VBox/LaunchButton") as Control
	_inside(panel.get_global_rect(), tag + "/Panel")
	_inside(btn.get_global_rect(), tag + "/LaunchButton")
	var title := main.get_node("UI/Panel/VBox/Title") as Control
	_inside(title.get_global_rect(), tag + "/Title")
	# El botón de iniciar no puede salirse del panel ni tapar el estado.
	var status := main.get_node("UI/Panel/VBox/Status") as Control
	chk(status.get_global_rect().end.y <= btn.get_global_rect().position.y + 0.5, tag + "/status_before_button")
	chk(btn.get_global_rect().end.y <= panel.get_global_rect().end.y + 0.5, tag + "/button_inside_panel")

func _hud_scan(tag: String) -> void:
	var hud := main.get_node("UI/HUD") as Control
	for n in hud.get_children():
		if n is Control and n.visible and not (n.name == "Hint"):
			var c := n as Control
			if c.size.x > 0.0 and c.size.y > 0.0:
				_inside(c.get_global_rect(), "%s/%s" % [tag, c.name])

func _process(_delta: float) -> bool:
	if main == null:
		seed(1234)
		root.size = Vector2i(1280, 720)
		main = load("res://scenes/main.tscn").instantiate()
		root.add_child(main)
		return false
	f += 1
	if f < 3:
		return false
	vp = root.get_visible_rect().size
	match step:
		0:
			print("VIEW %s" % vp)
			chk(main.state == main.State.SELECT, "L_STATE_SELECT")
			_panel_fits("menu")
			# Todos los blades: 4 líneas de info como máximo y panel en su sitio.
			var models: Array = main.models
			for i in range(models.size()):
				main.p1_info.text = main._blade_info(models[i])
				main.p2_info.text = main._blade_info(models[i])
				if _lines(main.p1_info) > 4:
					ok = false
					print("  CHECK FAIL: menu_info_lines ", i, "=", _lines(main.p1_info))
				_panel_fits("menu_blade_%d" % i)
			# Todas las pistas y lanzadores en el status (máximo 2 líneas).
			for i in range(main.stadium_select.item_count):
				main._show_selector_info("stadium", i)
				if _lines(main.status_label) > 2:
					ok = false
					print("  CHECK FAIL: stadium_status_lines ", i, "=", _lines(main.status_label))
				_panel_fits("menu_stadium_%d" % i)
			for i in range(main.launcher_select.item_count):
				main._show_selector_info("launcher", i)
				if _lines(main.status_label) > 2:
					ok = false
					print("  CHECK FAIL: launcher_status_lines ", i, "=", _lines(main.status_label))
			for i in range(main.height_select.item_count):
				main.height_select.selected = i
				_panel_fits("menu_height_%d" % i)
			# Rótulo de teclas del menú dentro de pantalla.
			chk(main.menu_keys_label != null and main.menu_keys_label.visible, "L_KEYS_VISIBLE")
			_inside(main.menu_keys_label.get_global_rect(), "menu/MenuKeys")
			step = 1
			f = 0
		1:
			# READY 1P: ayuda de una sola línea y HUD dentro de pantalla.
			main.p1_select.selected = 0
			main.p2_select.selected = 0
			main.mode_select.selected = 0
			main._apply_models()
			main._start_match()
			step = 2
			f = 0
		2:
			chk(main.state == main.State.READY_P1, "L_READY")
			chk(_lines(main.hint_label) == 1, "L_HINT_READY_1P lines=%d text=%s" % [_lines(main.hint_label), main.hint_label.text])
			_inside(main.hint_label.get_global_rect(), "ready/Hint")
			_hud_scan("ready")
			# 2P: las dos ayudas de READY y la de combate, cada una en una línea.
			main.mode_select.selected = 1
			main.state = main.State.READY_P1
			main._update_status()
			chk(_lines(main.hint_label) == 1, "L_HINT_READY_2P lines=%d text=%s" % [_lines(main.hint_label), main.hint_label.text])
			main.state = main.State.READY_P2
			main._update_status()
			chk(_lines(main.hint_label) == 1, "L_HINT_P2 lines=%d text=%s" % [_lines(main.hint_label), main.hint_label.text])
			main.state = main.State.BATTLE
			main._update_status()
			chk(_lines(main.hint_label) == 1, "L_HINT_BATTLE_2P lines=%d text=%s" % [_lines(main.hint_label), main.hint_label.text])
			_hud_scan("battle2p")
			main.mode_select.selected = 0
			main._update_status()
			chk(_lines(main.hint_label) == 1, "L_HINT_BATTLE_1P lines=%d text=%s" % [_lines(main.hint_label), main.hint_label.text])
			main.state = main.State.LAUNCH
			main._update_status()
			chk(_lines(main.hint_label) == 1, "L_HINT_LAUNCH lines=%d text=%s" % [_lines(main.hint_label), main.hint_label.text])
			chk(not main.status_label.text.contains("bess"), "L_TYPO_BEYS")
			step = 3
			f = 0
		3:
			# RESULT con ganador y sin partida decidida.
			main._reset_match()
			main._start_match()
			main.p1_score = 0
			main.p2_score = 0
			main._end_battle({"winner": "P1", "finish": "BURST", "points": 2}, "")
			step = 4
			f = 0
		4:
			pass
	return _tick()

func _tick() -> bool:
	if step == 4 and f >= 24:
		chk(main.state == main.State.RESULT, "L_RESULT_STATE")
		chk(not main.result_label.visible, "L_RESULT_NO_DUP")
		chk(main.winner_label.visible, "L_RESULT_HEADLINE")
		chk(main.winner_label.text.contains("P1"), "L_RESULT_IDENTIFIES_PLAYER")
		chk(_lines(main.winner_label) == 2, "L_RESULT_LINES lines=%d text=%s" % [_lines(main.winner_label), main.winner_label.text])
		_inside(main.winner_label.get_global_rect(), "result/WinnerLabel")
		chk(main.winner_portrait != null and main.winner_portrait.visible, "L_RESULT_PORTRAIT")
		var port: Rect2 = main.winner_portrait.get_global_rect()
		var head: Rect2 = main.winner_label.get_global_rect()
		_inside(port, "result/WinnerPortrait")
		chk(not port.intersects(head), "L_RESULT_NO_OVERLAP portrait=%s head=%s" % [port, head])
		chk(_lines(main.hint_label) == 1, "L_RESULT_HINT lines=%d text=%s" % [_lines(main.hint_label), main.hint_label.text])
		chk(main.hint_label.text.contains("Enter"), "L_RESULT_HINT_KEY")
		chk(main.menu_chip_label != null and main.menu_chip_label.text.contains("MENÚ"), "L_RESULT_CHIP")
		# Enter pasa de ronda sin esperar los 2,5 s.
		main._input(_key(KEY_ENTER))
		chk(main.state == main.State.READY_P1, "L_RESULT_ENTER_NEXT state=%d" % main.state)
		step = 5
		f = 0
	elif step == 5 and f >= 200:
		# El aviso automático de 2,5 s del resultado anterior no debe tocar la
		# ronda nueva ya en READY.
		chk(main.state == main.State.READY_P1, "L_STALE_TIMER state=%d" % main.state)
		main.p1_score = main.MATCH_TO
		main.p2_score = 1
		main.state = main.State.BATTLE
		main._end_battle({"winner": "P1", "finish": "XTREME", "points": 2}, "")
		step = 6
		f = 0
	elif step == 6 and f >= 24:
		chk(main.match_over, "L_MATCH_OVER")
		chk(main.winner_label.visible and main.winner_label.text.contains("PARTIDA GANADA"), "L_OVER_TEXT")
		chk(_lines(main.winner_label) == 3, "L_OVER_LINES lines=%d text=%s" % [_lines(main.winner_label), main.winner_label.text])
		_inside(main.winner_label.get_global_rect(), "over/WinnerLabel")
		var port2: Rect2 = main.winner_portrait.get_global_rect()
		_inside(port2, "over/WinnerPortrait")
		chk(not port2.intersects(main.winner_label.get_global_rect()), "L_OVER_NO_OVERLAP portrait=%s head=%s" % [port2, main.winner_label.get_global_rect()])
		chk(_lines(main.hint_label) == 1, "L_OVER_HINT lines=%d text=%s" % [_lines(main.hint_label), main.hint_label.text])
		chk(main.hint_label.text.contains("Enter"), "L_OVER_HINT_KEY")
		# Enter reinicia la partida (marcador a 0) directo en READY.
		main._input(_key(KEY_ENTER))
		chk(main.state == main.State.READY_P1, "L_OVER_ENTER state=%d" % main.state)
		chk(main.p1_score == 0 and main.p2_score == 0, "L_OVER_SCORES")
		chk(not main.match_over, "L_OVER_FLAG")
		# Empate: sin titular grande, el rótulo pequeño cabe en una línea.
		main._end_battle({"result": "DRAW"}, "")
		step = 7
		f = 0
	elif step == 7 and f >= 8:
		chk(not main.winner_label.visible, "L_DRAW_NO_HEADLINE")
		chk(main.result_label.visible, "L_DRAW_LABEL")
		chk(_lines(main.result_label) == 1, "L_DRAW_LINES lines=%d text=%s" % [_lines(main.result_label), main.result_label.text])
		_inside(main.result_label.get_global_rect(), "draw/ResultLabel")
		# R pide confirmación: el primer pulso arma, el segundo vuelve al menú.
		main._input(_key(KEY_R))
		main._unhandled_input(_key(KEY_R))
		chk(main.state != main.State.SELECT, "L_EXIT_ARMED state=%d" % main.state)
		chk(main.menu_chip_label.text.contains("OTRA VEZ"), "L_EXIT_CHIP text=%s" % main.menu_chip_label.text)
		chk(main._exit_arm_t > 0.0, "L_EXIT_TIMER")
		main._unhandled_input(_key(KEY_R))
		chk(main.state == main.State.SELECT, "L_EXIT_CONFIRMED state=%d" % main.state)
		chk(main.p1_score == 0 and main.p2_score == 0, "L_EXIT_SCORES")
		# El armado caduca a los 2 s: un R suelto no sale de la ronda.
		main._start_match()
		main._unhandled_input(_key(KEY_ESCAPE))
		chk(main._exit_arm_t > 0.0, "L_ESC_ARM")
		step = 8
		f = 0
	elif step == 8 and f >= 130:
		chk(main._exit_arm_t == 0.0, "L_ARM_EXPIRED t=%s" % str(main._exit_arm_t))
		main._unhandled_input(_key(KEY_R))
		chk(main.state != main.State.SELECT, "L_R_AFTER_EXPIRE state=%d" % main.state)
		chk(main._exit_arm_t > 0.0, "L_R_REARM")
		main._unhandled_input(_key(KEY_ESCAPE))
		chk(main.state == main.State.SELECT, "L_ESC_CONFIRM state=%d" % main.state)
		# Otra relación de aspecto lógica (4:3): el panel sigue entrando.
		root.content_scale_size = Vector2i(1024, 768)
		step = 9
		f = 0
	elif step == 9 and f >= 6:
		vp = root.get_visible_rect().size
		print("VIEW_ALT %s" % vp)
		vp = root.get_visible_rect().size
		_panel_fits("menu_alt")
		step = 10
		f = 0
	elif step == 10:
		if bad.size() > 0:
			for b in bad:
				print("  BAD: ", b)
		print("UI LAYOUT TEST: %s" % ["PASS", "FAIL"][0 if ok else 1])
		quit(0 if ok else 1)
		return true
	return false
