extends SceneTree
## Regresión del disparo de melodías (R23): victoria al ganar P1 y derrota al
## ganar P2 en la partida completa, usando el reproductor de melodía propio.

const AudioBank = preload("res://scripts/audio.gd")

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
		main.p1.launched = true
		main.p2.launched = true
		main.p1.desired_spin = 500.0
		main.p2.desired_spin = 500.0
		main.p1_score = 3
		main.p2_score = 0
		main._end_battle({"winner": "P1", "finish": "SPIN", "points": 1}, "")
	if f == 6:
		chk(main.melody_events > 0, "M_PLAYED")
		# R27: al decidirse la partida con P1 ganador suena la fanfarria 8-bit.
		chk(main.melody_player != null and main.melody_player.stream == AudioBank.get_stream("fanfare"), "M_FANFARE")
		chk(main.match_over, "M_MATCH_OVER")
		main._reset_match()
		main.p1_score = 0
		main.p2_score = 3
		main._end_battle({"winner": "P2", "finish": "SPIN", "points": 1}, "")
	if f == 10:
		chk(main.melody_player != null and main.melody_player.stream == AudioBank.get_stream("defeat"), "M_DEFEAT")
		chk(main.match_over, "M_MATCH_OVER2")
	if f == 14:
		print("MELODY TRIGGER TEST: ", "PASS" if ok else "FAIL")
		quit(1 if not ok else 0)
		return true
	return false
