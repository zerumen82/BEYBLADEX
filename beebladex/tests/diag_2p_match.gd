extends SceneTree
## Partida 2P completa jugada de verdad: P1 con mando (gatillo inyectado),
## P2 con teclado (->). Imprime marcador y texto ronda a ronda.

var main: Node
var f := 0
var phase := "boot"
var round_i := 0

func key(code: int, pressed: bool) -> InputEventKey:
	var e := InputEventKey.new()
	e.keycode = code
	e.pressed = pressed
	return e

func _process(_d: float) -> bool:
	if main == null:
		seed(4242)
		root.size = Vector2i(1280, 720)
		main = load("res://scenes/main.tscn").instantiate()
		root.add_child(main)
		return false
	if main.splash != null:
		main.splash.skip()
	f += 1
	match phase:
		"boot":
			if f == 4:
				main.gamepad.clear_inject()
				main._reset_match()
				main.mode_select.selected = 1
				main.input_mode = 1
				main.input_select.selected = 1
				main.input_auto = false
				main._apply_models()
				main._start_match()
				print("pads=", main.gamepad.connected_pads(), " input_mode=", main.input_mode,
					" kbd1=", main._keyboard_controls(1), " kbd2=", main._keyboard_controls(2),
					" pad_p1=", main._pad_for_player(1), " pad_p2=", main._pad_for_player(2))
				phase = "ready"
				f = 0
		"ready":
			if f == 3:
				main.gamepad.inject_axis(0, 4, 1.0)
				main._input(key(KEY_RIGHT, true))
			if f == 30:
				main.gamepad.inject_axis(0, 4, 0.0)
				main._input(key(KEY_RIGHT, false))
			if main.state == main.State.BATTLE:
				phase = "battle"
				f = 0
			elif f > 600:
				print("ronda ", round_i, ": TRABADO state=", main.state, " p1_ready=", main.p1_ready, " p2_ready=", main.p2_ready)
				quit(1)
				return true
		"battle":
			if main.state == main.State.RESULT:
				print("ronda %d -> P1 %d  P2 %d  t=%.1fs  '%s'" % [round_i, main.p1_score, main.p2_score,
					float(f) / 60.0, str(main.winner_label.text).replace("\n", " | ").substr(0, 70)])
				round_i += 1
				main._result_continue()
				phase = "next"
				f = 0
			elif f > 3600:
				print("ronda ", round_i, ": sin resultado")
				quit(1)
				return true
		"next":
			if f == 6:
				if main.state == main.State.SELECT or main.match_over:
					print("FIN DE PARTIDA tras ", round_i, " rondas: P1 ", main.p1_score, " P2 ", main.p2_score)
					quit(0)
					return true
				phase = "ready"
				f = 0
	return false
