extends SceneTree
## Regresión del cierre de ronda (R23, bug reportado: «cuando termina algún
## combate a veces si estalla se queda colgado»).
##
## El avance de la pantalla de resultado ya no es una corrutina con await sino
## un contador en _process (_result_wait). Este test recorre los cierres que
## pueden dejar la ronda colgada: BURST forzado (espera y Enter), BURST mutuo
## (empate), partida ganada por BURST (no debe avanzar sola), espera perdida
## (vigilante) y muerte súbita por empate a giro.

var main: Node
var f := 0
var step := 0
var ok := true
var _t0 := 0

func chk(cond: bool, tag: String) -> void:
	if not cond:
		ok = false
		print("  CHECK FAIL: ", tag)

func _key(code: int) -> InputEventKey:
	var e := InputEventKey.new()
	e.keycode = code
	e.pressed = true
	return e

## Un BURST sin contacto previo cuenta como «own finish» (1 punto, sin
## etiqueta). Para probar el cierre por BURST de verdad hay que marcar el
## contacto antes de estallar.
func _burst(who: Node) -> void:
	main.p1.contacted = true
	main.p2.contacted = true
	who.call("_burst")

func _ready_round(p1_time: float = 0.35) -> void:
	main.p1_score = 0
	main.p2_score = 0
	main.match_over = false
	main._reset_battle()
	main._quick_launch()

func _process(_delta: float) -> bool:
	if main == null:
		seed(2025)
		root.size = Vector2i(1280, 720)
		main = load("res://scenes/main.tscn").instantiate()
		root.add_child(main)
		return false
	f += 1
	if f < 3:
		return false
	match step:
		0:
			main.p1_select.selected = 1
			main.p2_select.selected = 16
			main._apply_models()
			main._start_match()
			_ready_round()
			step = 1
			f = 0
		1:
			if main.state == main.State.BATTLE and f >= 10:
				# 1) BURST y no se pulsa nada: debe volver sola a READY.
				_burst(main.p1)
				chk(main.state == main.State.RESULT or main.state == main.State.BATTLE, "F_BURST_STATE state=%d" % main.state)
				step = 2
				f = 0
			elif f > 700:
				ok = false
				print("  CHECK FAIL: no llega a BATTLE")
				quit(1)
				return true
		2:
			if main.state == main.State.READY_P1 or main.state == main.State.READY_P2:
				chk(true, "F_BURST_AUTO")
				# 2) BURST + Enter: avance inmediato sin esperar la melodía.
				_ready_round()
				step = 3
				f = 0
			elif f > 300:
				ok = false
				print("  CHECK FAIL: ronda colgada tras BURST auto (state=%d wait=%s)" % [main.state, str(main._result_wait)])
				quit(1)
				return true
		3:
			if main.state == main.State.BATTLE and f >= 10:
				_burst(main.p2)
				step = 4
				f = 0
			elif f > 700:
				ok = false
				print("  CHECK FAIL: no llega a BATTLE (2)")
				quit(1)
				return true
		4:
			if main.state == main.State.RESULT and f >= 2:
				chk(main.winner_label.visible, "F_BURST_HEADLINE")
				chk(str(main.winner_label.text).contains("Burst"), "F_BURST_LABEL text=%s" % str(main.winner_label.text).replace("
", " | "))
				main._input(_key(KEY_ENTER))
				chk(main.state == main.State.READY_P1, "F_BURST_ENTER state=%d" % main.state)
				# 3) Afinidad: espera perdida => el vigilante devuelve la ronda.
				_ready_round()
				step = 5
				f = 0
			elif f > 400:
				ok = false
				print("  CHECK FAIL: sin RESULT tras BURST (state=%d)" % main.state)
				quit(1)
				return true
		5:
			if main.state == main.State.BATTLE and f >= 10:
				_burst(main.p1)
				step = 6
				f = 0
			elif f > 700:
				ok = false
				print("  CHECK FAIL: no llega a BATTLE (3)")
				quit(1)
				return true
		6:
			if main.state == main.State.RESULT and f >= 2:
				# Simula la espera perdida que provocaba el cuelgue.
				main._result_wait = -1.0
				step = 7
				f = 0
			elif f > 400:
				ok = false
				print("  CHECK FAIL: sin RESULT (vigilante)")
				quit(1)
				return true
		7:
			if main.state == main.State.READY_P1:
				chk(true, "F_WATCHDOG")
				# 4) Partida ganada por BURST: no puede avanzar sola.
				# R30: cada ronda suma 1, asi que falta una sola.
				main.p1_score = main.MATCH_TO - 1
				main.p2_score = 0
				main.match_over = false
				main._reset_battle()
				main._quick_launch()
				step = 8
				f = 0
			elif f > 320:
				ok = false
				print("  CHECK FAIL: el vigilante no rescata la ronda (state=%d)" % main.state)
				quit(1)
				return true
		8:
			if main.state == main.State.BATTLE and f >= 10:
				# P2 estalla: P1 suma 1 (R30) y alcanza MATCH_TO.
				_burst(main.p2)
				step = 9
				f = 0
			elif f > 700:
				ok = false
				print("  CHECK FAIL: no llega a BATTLE (4)")
				quit(1)
				return true
		9:
			if main.state == main.State.RESULT and f >= 2:
				chk(main.match_over, "F_MATCH_OVER")
				chk(main.p1_score == main.MATCH_TO, "F_MATCH_SCORE p1=%d" % main.p1_score)
				step = 10
				f = 0
			elif f > 400:
				ok = false
				print("  CHECK FAIL: sin RESULT (match over)")
				quit(1)
				return true
		10:
			if f >= 330:
				# Pasados 5,5 s sigue esperando a Enter (pantalla de partida ganada).
				chk(main.state == main.State.RESULT and main.match_over, "F_MATCH_WAITS state=%d" % main.state)
				main._input(_key(KEY_ENTER))
				chk(main.state == main.State.READY_P1, "F_MATCH_ENTER state=%d" % main.state)
				chk(main.p1_score == 0 and main.p2_score == 0, "F_MATCH_RESET")
				chk(not main.match_over, "F_MATCH_FLAG")
				# 5) BURST simultáneo (empate) y idle: debe volver sola.
				main._reset_battle()
				main._quick_launch()
				step = 11
				f = 0
		11:
			if main.state == main.State.BATTLE and f >= 10:
				_burst(main.p1)
				_burst(main.p2)
				step = 12
				f = 0
			elif f > 700:
				ok = false
				print("  CHECK FAIL: no llega a BATTLE (5)")
				quit(1)
				return true
		12:
			if main.state == main.State.READY_P1 or main.state == main.State.READY_P2:
				chk(true, "F_DOUBLE_BURST")
				# 6) Muerte súbita por empate a giro: también avanza sola.
				main._reset_battle()
				main._quick_launch()
				step = 13
				f = 0
			elif f > 420:
				ok = false
				print("  CHECK FAIL: empate de BURST colgado (state=%d)" % main.state)
				quit(1)
				return true
		13:
			if main.state == main.State.BATTLE and f >= 10:
				main.p1.desired_spin = 1.0
				main.p2.desired_spin = 1.0
				main._end_battle({"result": "DRAW", "winner": "", "finish": "SPIN", "points": 0}, "")
				step = 14
				f = 0
			elif f > 700:
				ok = false
				print("  CHECK FAIL: no llega a BATTLE (6)")
				quit(1)
				return true
		14:
			if main.state == main.State.READY_P1:
				chk(true, "F_SUDDEN_DEATH")
				print("RESULT FLOW TEST: %s" % ["PASS", "FAIL"][0 if ok else 1])
				quit(0 if ok else 1)
				return true
			elif f > 500:
				ok = false
				print("  CHECK FAIL: muerte súbita colgada (state=%d)" % main.state)
				quit(1)
				return true
	return false
