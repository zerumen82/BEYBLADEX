extends SceneTree
## Regresión del menú por teclado (R21): en SELECT se navega por filas con
## ↑/↓ (o W/S), se cambia el valor con ←/→ (o A/D) saltando lo deshabilitado,
## Enter/Espacio confirma (en Modo alterna 1P/2P; en el resto inicia partida)
## y la fila activa queda resaltada. Las flechas con eco repiten solo el valor.

var main: Node
var f := 0
var ok := true

func chk(cond: bool, tag: String) -> void:
	if not cond:
		ok = false
		print("  CHECK FAIL: ", tag)

func _key(code: int, pressed: bool = true, echo: bool = false) -> InputEventKey:
	var e := InputEventKey.new()
	e.keycode = code
	e.pressed = pressed
	e.echo = echo
	return e

func _process(_delta: float) -> bool:
	if main == null:
		seed(1234)
		root.size = Vector2i(1280, 720)
		main = load("res://scenes/main.tscn").instantiate()
		root.add_child(main)
		return false
	f += 1
	if f == 2:
		chk(main.state == main.State.SELECT, "K_STATE")
		chk(main.menu_row == 0, "K_ROW0")
		# El hint del menú menciona las teclas.
		chk(str(main.hint_label.text).contains("fila"), "K_HINT")
		chk(str(main.hint_label.text).contains("Enter"), "K_HINT2")
		# Rótulo de teclas visible en el menú (el Hint del HUD está oculto).
		chk(main.menu_keys_label != null and main.menu_keys_label.visible == true, "K_KEYS_VISIBLE")
		chk(str(main.menu_keys_label.text).contains("Enter"), "K_KEYS_TEXT")

		# ↓ baja una fila (Modo -> P1) y resalta el selector de P1.
		main._input(_key(KEY_DOWN))
		chk(main.menu_row == 1, "K_DOWN")
		var p1_col: Color = main.p1_select.get_theme_color("font_color")
		chk(p1_col.r > 0.9 and p1_col.g > 0.7 and p1_col.b < 0.6, "K_HIGHLIGHT")
		var mode_col: Color = main.mode_select.get_theme_color("font_color")
		chk(mode_col.b > mode_col.r, "K_HIGHLIGHT_OFF")
		var selected_style := main.p1_select.get_theme_stylebox("normal") as StyleBoxFlat
		chk(selected_style != null and selected_style.border_width_left == 3, "K_VISIBLE_BORDER")
		chk(not main.mode_select.has_theme_stylebox_override("normal"), "K_BORDER_MOVES")

		# → cambia la blade de P1 y aplica el modelo.
		main.p1_select.selected = 0
		main._input(_key(KEY_RIGHT))
		chk(main.p1_select.selected == 1, "K_RIGHT")
		chk(str(main.p1.model_path) == str(main.models[1]["path"]), "K_APPLY_MODEL")
		chk(str(main.status_label.text).contains(str(main.models[1]["name"])), "K_STATUS")

		# ← desde la primera da la vuelta al catálogo (última blade).
		main.p1_select.selected = 0
		main._apply_models()
		main._input(_key(KEY_LEFT))
		chk(main.p1_select.selected == main.models.size() - 1, "K_WRAP")
		chk(str(main.status_label.text).contains(str(main.models[main.models.size() - 1]["name"])), "K_WRAP_STATUS")

		# El eco solo repite el valor, no la fila.
		var row_before: int = main.menu_row
		main._input(_key(KEY_RIGHT, true, true))
		chk(main.menu_row == row_before, "K_ECHO_ROW")
		main._input(_key(KEY_DOWN, true, true))
		chk(main.menu_row == row_before, "K_ECHO_SKIP")

		# 1P: modo, P1, P2, CPU, dificultad, lanzador, estadio, altura.
		main.menu_row = 1
		main._input(_key(KEY_DOWN))
		main._input(_key(KEY_DOWN))
		var rows_1p: Array = main._menu_rows()
		chk(rows_1p.size() == 8, "K_ROWS_1P")
		chk(rows_1p.has("p2") and not rows_1p.has("cpu") and rows_1p.has("difficulty"), "K_ROWS_1P_CPU")
		chk(str(rows_1p[main.menu_row]) == "difficulty", "K_ROWS_ORDER")
		main.menu_row = 2
		var p2_before: int = main.p2_select.selected
		main._input(_key(KEY_RIGHT))
		chk(main.p2_select.selected == (p2_before + 1) % main.p2_select.item_count, "K_P2_LIBRE_CHANGE")
		# Dificultad: Normal -> Difícil.
		main.menu_row = 3
		main._input(_key(KEY_RIGHT))
		chk(main.cpu_difficulty == 2, "K_DIFF_HARD")
		# Altura cambia entre 5/10/15/20 cm.
		main.menu_row = 6
		main._input(_key(KEY_LEFT))
		chk(main.launch_height_cm == 15, "K_HEIGHT")
		main._input(_key(KEY_RIGHT))
		chk(main.launch_height_cm == 20, "K_HEIGHT_BACK")

		# En Modo, Enter alterna a 2P y desaparecen CPU/dificultad.
		main.menu_row = 0
		main._input(_key(KEY_ENTER))
		chk(main.mode_select.selected == 1, "K_MODE_TOGGLE")
		var rows_2p: Array = main._menu_rows()
		chk(rows_2p.has("input") and rows_2p.size() == 8, "K_ROWS_2P")
		chk(not rows_2p.has("cpu") and not rows_2p.has("difficulty"), "K_ROWS_2P_NO_CPU")
		main.menu_row = 3
		chk(str(rows_2p[main.menu_row]) == "input", "K_ROWS_2P_INPUT")
		main.menu_row = 0
		main._input(_key(KEY_SPACE))
		chk(main.mode_select.selected == 0, "K_MODE_TOGGLE2")
		chk(main._menu_rows().size() == 8 and not main._menu_rows().has("cpu"), "K_ROWS_BACK")

		# Enter en una fila que no es Modo inicia la partida.
		main.menu_row = 6
		main._input(_key(KEY_ENTER))
		chk(main.state == main.State.READY_P1, "K_START")
		chk(main.menu_keys_label.visible == false, "K_KEYS_HIDDEN")
		# Espacio en READY lanza rápido (3-2-1) y la CPU no usa el rango viejo.
		main._input(_key(KEY_SPACE))
		chk(main._countdown_running or main.state == main.State.LAUNCH, "K_QUICK_LAUNCH")
		chk(main.p2_power > 0.0 and main.p2_power <= 4.0, "K_CPU_QUICK_POWER")
		main._reset_match()
		chk(main.state == main.State.SELECT, "K_RESET")
		print("  rows_1p=", main._menu_rows().size(), " blades=", main.models.size())
	if f == 4:
		print("MENU KEYS TEST: ", "PASS" if ok else "FAIL")
		quit(1 if not ok else 0)
		return true
	return false
