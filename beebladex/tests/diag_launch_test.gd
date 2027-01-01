extends SceneTree

const POWERS := [2.0, 3.0, 4.0]
var scenario := 0
var main: Node
var frames := 0

func _process(_delta: float) -> bool:
	if main == null:
		if scenario >= POWERS.size():
			print("DIAG DONE")
			quit(0)
			return false
		main = load("res://scenes/main.tscn").instantiate()
		root.add_child(main)
		frames = 0
		return false
	frames += 1
	if frames == 30:
		main.state = 4
		main.p1.launch(Vector3.BACK, POWERS[scenario])
		main.p2.launch(Vector3.FORWARD, POWERS[scenario])
	if frames % 60 == 0:
		print("p=%0.1f t=%d state=%d scores=%d/%d p1(x=%.2f z=%.2f spin=%.1f contact=%s out=%s fin=%s) p2(x=%.2f z=%.2f spin=%.1f contact=%s out=%s fin=%s)" % [
			POWERS[scenario], frames, main.state, main.p1_score, main.p2_score,
			main.p1.global_position.x, main.p1.global_position.z, main.p1.get_spin_speed(), main.p1.contacted, main.p1.out_of_play, main.p1.finish_type,
			main.p2.global_position.x, main.p2.global_position.z, main.p2.get_spin_speed(), main.p2.contacted, main.p2.out_of_play, main.p2.finish_type
		])
		print("   TILT p1=%.2f p2=%.2f ANG p1=%.1f p2=%.1f LIN p1=%.1f p2=%.1f" % [
			absf(main.p1.global_transform.basis.y.dot(Vector3.UP)), absf(main.p2.global_transform.basis.y.dot(Vector3.UP)),
			main.p1.angular_velocity.length(), main.p2.angular_velocity.length(),
			main.p1.linear_velocity.length(), main.p2.linear_velocity.length()
		])
	if frames == 900:
		print("DIAG END power=%s scores=%d/%d final_state=%d" % [POWERS[scenario], main.p1_score, main.p2_score, main.state])
		main.queue_free()
		main = null
		scenario += 1
		frames = 0
	return false