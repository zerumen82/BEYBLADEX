extends SceneTree
## R43: cámara lenta del lanzamiento (solo con ventana) y parámetros.
## En headless (tests) NO se activa para no descolocar los tiempos; con
## ventana el listón es 0,55x durante 480 ms y luego vuelve a 1.

var main: Node
var f := 0
var ok := true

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
		chk(is_equal_approx(main.LAUNCH_SLOWMO_SCALE, 0.55), "L43_SCALE_CFG")
		chk(main.LAUNCH_SLOWMO_MS == 480, "L43_MS_CFG")
		# start_slowmo acepta duración y escala propias y se apaga al caducar.
		main.start_slowmo(main.LAUNCH_SLOWMO_SCALE, main.LAUNCH_SLOWMO_MS)
		chk(is_equal_approx(Engine.time_scale, 0.55), "L43_SLOWMO_ON")
		chk(main._slowmo_until_ms > Time.get_ticks_msec(), "L43_TIMER")
		main._slowmo_until_ms = Time.get_ticks_msec() - 1
		main._update_slowmo()
		chk(is_equal_approx(Engine.time_scale, 1.0), "L43_SLOWMO_OFF")
		# En headless el lanzamiento no toca el reloj.
		main._start_match()
		main._quick_launch()
		chk(Engine.time_scale == 1.0, "L43_HEADLESS_CLEAN")
		print("R43 LAUNCH TEST: ", "PASS" if ok else "FAIL")
		quit(1 if not ok else 0)
		return true
	return false
