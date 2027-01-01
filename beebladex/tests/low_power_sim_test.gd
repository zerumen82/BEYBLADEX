extends SceneTree

var main: Node
var frames := 0
var launched := false
var saw_battle := false

func _launch_battle() -> void:
	main.state = 4
	main.p1.launch(Vector3.BACK, 2.0)
	main.p2.launch(Vector3.FORWARD, 2.0)
	launched = true

func _process(_delta: float) -> bool:
	if main == null:
		seed(1234)
		main = load("res://scenes/main.tscn").instantiate()
		root.add_child(main)
		return false
	frames += 1
	if frames == 30 and not launched:
		_launch_battle()
	if main.state == 4:
		saw_battle = true
	if frames % 120 == 0:
		print("t=%d state=%d scores=%d/%d p1(fin=%s out=%s spin=%.1f t=%.1f) p2(fin=%s out=%s spin=%.1f t=%.1f)" % [
			frames, main.state, main.p1_score, main.p2_score,
			main.p1.finish_type, main.p1.out_of_play, main.p1.get_spin_speed(), main.p1.battle_time,
			main.p2.finish_type, main.p2.out_of_play, main.p2.get_spin_speed(), main.p2.battle_time
		])
	if main.state == 5 or (saw_battle and main.state == 1) or (main.p1_score + main.p2_score) > 0:
		print("LOW POWER RESULT: state=%d scores=%d/%d finished=true -> PASS" % [main.state, main.p1_score, main.p2_score])
		quit(0)
		return false
	if frames >= 30000:
		print("LOW POWER RESULT: state=%d scores=%d/%d finished=false -> FAIL" % [main.state, main.p1_score, main.p2_score])
		quit(1)
		return false
	return false
