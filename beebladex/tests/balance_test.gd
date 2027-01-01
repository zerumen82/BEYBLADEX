extends SceneTree
## Regresión del balance (R23): SPIN 0/0 entra en muerte rápida (3 rondas),
## después se decide con el giro restante medido y, si está empatado, empate
## técnico. La ronda de tiebreak suma punto y no reinicia.

const Config = preload("res://scripts/config.gd")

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
		chk(Config.SUDDEN_DEATH_MAX == 3, "B_MAX")
		main.sudden_death_rounds = 0
		for i in 3:
			var r: Dictionary = main._sudden_death_outcome(500.0, 500.0)
			chk(bool(r.get("restart", false)), "B_SD_RESTART_%d" % i)
			chk(str(r.get("winner", "")) == "", "B_SD_NO_WINNER_%d" % i)
		chk(main.sudden_death_rounds == 3, "B_SD_ROUNDS")
		var r4: Dictionary = main._sudden_death_outcome(600.0, 400.0)
		chk(str(r4.get("winner", "")) == "P1", "B_SD_TIEBREAK_P1")
		chk(int(r4.get("points", 0)) == 1, "B_SD_POINTS")
		chk(not bool(r4.get("restart", false)), "B_SD_NO_RESTART")
		main.sudden_death_rounds = 0
		for i in 3:
			main._sudden_death_outcome(500.0, 500.0)
		var r4b: Dictionary = main._sudden_death_outcome(500.0, 500.0)
		chk(str(r4b.get("winner", "")) == "", "B_SD_TECH_DRAW")
		chk(str(r4b.get("text", "")).contains("técnico"), "B_SD_TECH_TEXT")
		# Integración: _end_battle con SPIN 0/0 y giros distintos suma el punto.
		main.sudden_death_rounds = 3
		main.p1_score = 0
		main.p2_score = 0
		main.p1.desired_spin = 600.0
		main.p2.desired_spin = 400.0
		main.p1.launched = true
		main.p2.launched = true
		main._end_battle({"result": "DRAW", "finish": "SPIN", "winner": "", "points": 0}, "")
	if f == 8:
		chk(main.p1_score == 1, "B_INTEGRATION_P1")
		chk(main.p2_score == 0, "B_INTEGRATION_P2")
		chk(main.sudden_death_restart == false, "B_INTEGRATION_NO_RESTART")
		chk(main.state == main.State.RESULT, "B_INTEGRATION_RESULT")
		chk(main.melody_events == 1, "B_TIEBREAK_VICTORY_MELODY")
	if f == 12:
		print("BALANCE TEST: ", "PASS" if ok else "FAIL")
		quit(1 if not ok else 0)
		return true
	return false
