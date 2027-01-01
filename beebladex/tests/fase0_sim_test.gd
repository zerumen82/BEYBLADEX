extends SceneTree

var main: Node
var frames := 0
var battles := 0

func _launch_battle() -> void:
	main.state = 4
	main.p1.launch(Vector3.BACK, 4.0)
	main.p2.launch(Vector3.FORWARD, 2.0)
	battles += 1

func _process(_delta: float) -> bool:
	if main == null:
		seed(1234)
		main = load("res://scenes/main.tscn").instantiate()
		root.add_child(main)
		return false
	frames += 1
	if frames == 30:
		_launch_battle()
	if main.state == 1 and battles < 8 and (main.p1_score + main.p2_score) < 8:
		_launch_battle()
	if frames % 120 == 0:
		print("t=%d battles=%d scores=%d/%d state=%d p1(fin=%s out=%s spin=%.1f) p2(fin=%s out=%s spin=%.1f)" % [
			frames, battles, main.p1_score, main.p2_score, main.state,
			main.p1.finish_type, main.p1.out_of_play, main.p1.get_spin_speed(),
			main.p2.finish_type, main.p2.out_of_play, main.p2.get_spin_speed()
		])
	if main.p1_score >= 4 or main.p2_score >= 4:
		print("MATCH TO 4: PASS winner=%s score=%d/%d battles=%d" % ["P1" if main.p1_score >= 4 else "P2", main.p1_score, main.p2_score, battles])
		quit(0)
		return false
	if battles >= 20 and frames > 600:
		print("MATCH TO 4: FAIL no one reached 4 score=%d/%d battles=%d" % [main.p1_score, main.p2_score, battles])
		quit(1)
		return false
	if frames > 20000:
		print("MATCH TO 4: FAIL timeout score=%d/%d battles=%d" % [main.p1_score, main.p2_score, battles])
		quit(1)
		return false
	return false