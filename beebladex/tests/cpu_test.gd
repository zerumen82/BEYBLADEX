extends SceneTree
## CPU independiente y niveles de dificultad.

var main: Node
var f := 0
var ok := true

func chk(cond: bool, tag: String) -> void:
	if not cond:
		ok = false
		print("  CHECK FAIL: ", tag)

func _process(_delta: float) -> bool:
	if main == null:
		seed(1234)
		root.size = Vector2i(1280, 720)
		main = load("res://scenes/main.tscn").instantiate()
		root.add_child(main)
		return false
	f += 1
	if f == 2:
		chk(main._menu_rows().size() == 7 and not main._menu_rows().has("cpu"), "C_ROWS_1P")
		chk(not main.p2_select.disabled and main.p2_select.selected == main.models.size(), "C_RANDOM_DEFAULT")
		main.p2_select.selected = 5
		main._on_p2_select_item_selected(5)
		main.p1_select.selected = 3
		main._on_p1_select_item_selected(3)
		chk(main.p2_select.selected == 5 and main.p2_preview.blade == main.models[5], "C_RIVAL_PRESERVED")
		main._start_match()
		chk(main._rival_index() == 5, "C_MANUAL_MATCH")
		main._reset_match()
		main.p2_select.selected = main.models.size()
		main._on_p2_select_item_selected(main.models.size())
		var seen := {}
		for attempt in 8:
			main._start_match()
			var rival: int = main._rival_index()
			seen[rival] = true
			chk(rival != main.p1_select.selected and not main.p2_select.is_item_disabled(rival), "C_RANDOM_PLAYABLE")
			main._reset_battle()
			chk(main._rival_index() == rival, "C_RANDOM_STABLE")
		chk(seen.size() > 1, "C_RANDOM_VARIETY")
		main._reset_match()
		# Dificultad y filas en 2P.
		main.difficulty_select.selected = 2
		main._on_difficulty_selected(2)
		chk(main.cpu_difficulty == 2, "C_DIFF_HARD")
		main.menu_row = 0
		main._input(_key(KEY_ENTER))
		chk(main.mode_select.selected == 1, "C_MODE_2P")
		chk(main._menu_rows().size() == 7 and main._menu_rows().has("input"), "C_ROWS_2P")
		chk(not main._menu_rows().has("cpu") and not main._menu_rows().has("difficulty"), "C_ROWS_2P_NO_CPU")
		chk(main.difficulty_row != null and not main.difficulty_row.visible, "C_DIFF_HIDDEN_2P")
		main.menu_row = 0
		main._input(_key(KEY_SPACE))
		chk(main.mode_select.selected == 0 and main.p2_select.selected == main.models.size(), "C_MODE_BACK_1P")
		# Rangos de potencia/puntería por dificultad (Libre).
		main.cpu_difficulty = 0
		main.p1_power = 3.0
		var easy_ok := true
		for i in 12:
			main._set_cpu_launch_values()
			if main.p2_power < 1.5 or main.p2_power > 2.5 or absf(main.p2_aim_deg) > 0.01:
				easy_ok = false
		chk(easy_ok, "C_EASY_RANGE")
		main.cpu_difficulty = 1
		var normal_ok := true
		for i in 30:
			main._set_cpu_launch_values()
			if main.p2_power < 2.65 or main.p2_power > 3.35 or absf(main.p2_aim_deg) > 3.51:
				normal_ok = false
		chk(normal_ok, "C_NORMAL_RANGE")
		main.cpu_difficulty = 2
		var hard_ok := true
		for i in 30:
			main._set_cpu_launch_values()
			if main.p2_power < 2.85 or main.p2_power > 3.15 or absf(main.p2_aim_deg) > 1.51:
				hard_ok = false
		chk(hard_ok, "C_HARD_RANGE")
		# Lanzamiento rápido 1P: la CPU ya tiene potencia/ángulo válidos.
		main.state = main.State.READY_P1
		main.cpu_difficulty = 2
		main.p1_power = 3.0
		main._quick_launch()
		chk(main.p2_ready, "C_QUICK_CPU_READY")
		chk(main.p2_power >= 2.35 and main.p2_power <= 2.65, "C_QUICK_CPU_POWER")
		chk(absf(main.p2_aim_deg) <= 1.51, "C_QUICK_CPU_AIM")
		main._reset_match()
	if f == 4:
		print("CPU TEST: ", "PASS" if ok else "FAIL")
		quit(1 if not ok else 0)
		return true
	return false

func _key(code: int, pressed: bool = true, echo: bool = false) -> InputEventKey:
	var e := InputEventKey.new()
	e.keycode = code
	e.pressed = pressed
	e.echo = echo
	return e
