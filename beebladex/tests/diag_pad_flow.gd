extends SceneTree
## Flujo real de botones de mando (A) en 2P: lanzar, continuar tras el
## resultado y repetir. Imprime el marcador en cada paso.

var main: Node
var GamepadInput: Object = null
var f := 0
var phase := "boot"
var round_i := 0

func press(b: int) -> void:
	main._handle_gamepad_button(0, b, true)

func release(b: int) -> void:
	main._handle_gamepad_button(0, b, false)

func _kbd(code: int, pressed: bool) -> void:
	var e := InputEventKey.new()
	e.keycode = code
	e.pressed = pressed
	main._input(e)

func _process(_d: float) -> bool:
	if main == null:
		seed(99)
		root.size = Vector2i(1280, 720)
		GamepadInput = load("res://scripts/gamepad_input.gd")
		main = load("res://scenes/main.tscn").instantiate()
		root.add_child(main)
		return false
	if main.splash != null:
		main.splash.skip()
		main.splash.visible = false
	f += 1
	match phase:
		"boot":
			if f == 4:
				main.gamepad.clear_inject()
				main._reset_match()
				main.mode_select.selected = 1
				main.input_mode = 1
				main._apply_models()
				main._start_match()
				phase = "launch"
				f = 0
		"launch":
			if f == 3:
				print("-- ronda ", round_i, ": A (lanzar P1) + -> (lanzar P2)")
				press(GamepadInput.BTN_A)
				_kbd(KEY_RIGHT, true)
			if f == 6:
				release(GamepadInput.BTN_A)
			if f == 25:
				_kbd(KEY_RIGHT, false)
			if main.state == main.State.BATTLE:
				phase = "battle"
				f = 0
			elif f > 600:
				print("TRABADO en ", main.state, " p1_ready=", main.p1_ready)
				quit(1)
				return true
		"battle":
			if main.state == main.State.RESULT:
				var who := ""
				for l in [main.score_p1_value, main.score_p2_value]:
					who += str(l.text) + "/"
				print("   RESULT: marcador HUD=", who, " p1_score=", main.p1_score, " p2_score=", main.p2_score,
					" match_over=", main.match_over, " | ", str(main.status_label.text).substr(0, 60))
				phase = "result"
				f = 0
			elif f > 4200:
				print("ronda sin resultado; state=", main.state)
				quit(1)
				return true
		"result":
			if f == 30:
				print("   -> A (seguir)")
				press(GamepadInput.BTN_A)
			if f == 33:
				release(GamepadInput.BTN_A)
			if f == 40:
				print("   tras A: state=", main.state, " p1_score=", main.p1_score, " p2_score=", main.p2_score,
					" HUD=", main.score_p1_value.text, "/", main.score_p2_value.text)
				round_i += 1
				if round_i >= 5 or main.state == main.State.SELECT:
					quit(0)
					return true
				phase = "launch"
				f = 0
	return false
