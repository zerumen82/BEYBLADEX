extends SceneTree

var main: Node
var frames := 0

func _process(_delta: float) -> bool:
	if main == null:
		seed(1234)
		main = load("res://scenes/main.tscn").instantiate()
		root.add_child(main)
		frames = 0
		return false
	frames += 1
	if frames == 30:
		main.state = 4
		main.p1.launch(Vector3.BACK, 4.0)
		main.p2.launch(Vector3.FORWARD, 2.0)
	if main.state == main.State.RESULT or frames >= 2400:
		var score: int = main.p1_score + main.p2_score
		# Real physics decides: a hard hit can ring a bey out in a few seconds.
		# Require a resolved battle with points, not shorter than 2.5 s of play
		# and not longer than the 40 s window.
		var ok: bool = score > 0 and main.state == main.State.RESULT and frames >= 30 + 150 and frames <= 2400
		print("DURATION TEST: %s state=%d scores=%d/%d p1_fin=%s p2_fin=%s frames=%d" % [
			"PASS" if ok else "FAIL", main.state, main.p1_score, main.p2_score,
			main.p1.finish_type, main.p2.finish_type, frames
		])
		quit(0 if ok else 1)
		return false
	return false
