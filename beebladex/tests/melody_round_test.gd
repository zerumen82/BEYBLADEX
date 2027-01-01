extends SceneTree
## Regresión de melodía por ronda (R23+): victoria/derrota deben sonar al
## terminar cada ronda, no solo al final de partida. Un draw no suena.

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
		main.p1_score = 0
		main.p2_score = 0
		main._end_battle({"winner": "P1", "finish": "SPIN", "points": 1}, "")
	if f == 6:
		chk(main.melody_events > 0, "R_PLAYED")
		chk(main.melody_player != null and main.melody_player.stream == AudioBank.get_stream("victory"), "R_VICTORY")
		chk(not main.match_over, "R_ROUND_NOT_MATCH")
		main._reset_match()
		main.p1_score = 0
		main.p2_score = 0
		main._end_battle({"winner": "P2", "finish": "SPIN", "points": 1}, "")
	if f == 10:
		chk(main.melody_events >= 2, "R_PLAYED2")
		chk(main.melody_player.stream == AudioBank.get_stream("defeat"), "R_DEFEAT")
		main._reset_match()
		main._end_battle({"result": "DRAW"}, "")
	if f == 14:
		chk(main.melody_events == 2, "R_DRAW_NO_MELODY")
		print("MELODY ROUND TEST: ", "PASS" if ok else "FAIL")
		quit(1 if not ok else 0)
		return true
	return false
