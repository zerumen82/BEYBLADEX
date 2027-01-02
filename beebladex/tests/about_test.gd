extends SceneTree
## R38: fila «Acerca de» del menú (panel de version y creditos).
## Comprueba que la fila existe, que Enter la abre sin iniciar partida,
## que el panel muestra version y conteo de blades, y que Esc lo cierra.

var main: Node
var f := 0
var ok := true

func chk(cond: bool, tag: String) -> void:
	if not cond:
		ok = false
		print("  CHECK FAIL: ", tag)

func _key(code: int) -> InputEventKey:
	var e := InputEventKey.new()
	e.keycode = code
	e.pressed = true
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
		chk(main.state == main.State.SELECT, "A_STATE")
		chk(main._menu_rows().has("about"), "A_ROW_EXISTS")
		chk(main.about_button != null, "A_BUTTON")
		chk(str(main.about_button.text).contains("Acerca"), "A_BUTTON_TEXT")
		chk(main.about_row != null and main.about_row.visible, "A_ROW_VISIBLE")
		chk(main.about_layer != null and not main.about_layer.visible, "A_CLOSED_START")

		# Enter sobre la fila «about» abre el panel y NO inicia la partida.
		var idx: int = main._menu_rows().find("about")
		main.menu_row = idx
		main._highlight_menu_row()
		main._input(_key(KEY_ENTER))
		chk(main.about_layer.visible, "A_OPEN_BY_ENTER")
		chk(main.state == main.State.SELECT, "A_NO_LAUNCH")

		# El panel dice version y numero de blades del catalogo.
		var txt := ""
		for line in main._about_lines():
			txt += str(line) + "\n"
		chk(txt.contains("v1.0"), "A_VERSION")
		chk(txt.contains(str(main.models.size()) + " blades"), "A_BLADE_COUNT")
		chk(txt.contains("Particle"), "A_CREDIT")

		# Esc cierra el panel.
		main._input(_key(KEY_ESCAPE))
		chk(not main.about_layer.visible, "A_CLOSE_ESC")
		chk(main.state == main.State.SELECT, "A_STILL_SELECT")

		# El boton abre y cierra alternando.
		main._toggle_about()
		chk(main.about_layer.visible, "A_TOGGLE_OPEN")
		main._toggle_about()
		chk(not main.about_layer.visible, "A_TOGGLE_CLOSE")
		print("  rows=", main._menu_rows().size(), " blades=", main.models.size())
	if f == 3:
		print("ABOUT TEST: ", "PASS" if ok else "FAIL")
		quit(1 if not ok else 0)
		return true
	return false
