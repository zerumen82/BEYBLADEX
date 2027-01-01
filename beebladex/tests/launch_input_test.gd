extends SceneTree
## Regresión del primer clic durante el splash: el primer clic en el botón
## debe dismissar el splash y arrancar la partida (sin segundo clic). Antes
## el splash se comía el clic y el usuario tenía que clicar otra vez.
var main: Node
var f := 0
var ok := true

func chk(cond: bool, tag: String) -> void:
	if not cond:
		ok = false
		print("  CHECK FAIL: ", tag)

func _mouse(pos: Vector2, pressed: bool) -> void:
	var ev := InputEventMouseButton.new()
	ev.button_index = MOUSE_BUTTON_LEFT
	ev.pressed = pressed
	ev.position = pos
	ev.global_position = pos
	root.push_input(ev)

func _button() -> Button:
	return main.get_node("UI/Panel/VBox/LaunchButton") as Button

func _center() -> Vector2:
	return _button().get_global_rect().get_center()

func _process(_delta: float) -> bool:
	if main == null:
		seed(1234)
		root.size = Vector2i(1280, 720)
		main = load("res://scenes/main.tscn").instantiate()
		root.add_child(main)
		return false
	f += 1
	if f == 2:
		print("SPLASH_AT_FIRST_CLICK=", main._splash_active())
		var motion := InputEventMouseMotion.new()
		motion.position = _center()
		motion.global_position = _center()
		root.push_input(motion)
		_mouse(_center(), true)
	if f == 4:
		_mouse(_center(), false)
	if f == 120:
		print("STATE_AFTER_FIRST_CLICK=", main.state, " splash=", main._splash_active(), " launched=", main.p1.launched, "/", main.p2.launched)
		chk(not main._splash_active(), "FIRST_CLICK_DISMISSES_SPLASH")
		chk(main.state == main.State.READY_P1, "FIRST_CLICK_STARTS")
		print("LAUNCH INPUT TEST: ", "PASS" if ok else "FAIL")
		quit(1 if not ok else 0)
		return true
	return false
