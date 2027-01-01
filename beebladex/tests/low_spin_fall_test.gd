extends SceneTree

## Regression test: when a bey's spin reaches zero it must stop spinning and
## topple instead of standing on a dead spin. The spin is forced down to keep
## the check deterministic.

var main: Node
var frame := 0

func _process(_delta: float) -> bool:
	if main == null:
		seed(1234)
		main = load("res://scenes/main.tscn").instantiate()
		root.add_child(main)
		return false
	frame += 1
	if frame == 30:
		main.state = 4
		main.p1.launch(Vector3.BACK, 1.0)
	if frame == 45:
		main.p1.global_position = Vector3.ZERO
		main.p1.linear_velocity = Vector3.ZERO
		main.p1.angular_velocity = Vector3.ZERO
		main.p1.desired_spin = 20.0
		main.p1.spin_decay = 100.0
	if frame == 240:
		var ok: bool = main.p1.get_spin_speed() < 5.0 and main.p1.global_transform.basis.y.dot(Vector3.UP) < 0.90
		print("LOW-SPIN FALL TEST: %s (spin=%.1f up=%.2f fin=%s)" % [
			"PASS" if ok else "FAIL", main.p1.get_spin_speed(),
			main.p1.global_transform.basis.y.dot(Vector3.UP), main.p1.finish_type
		])
		quit(0 if ok else 1)
		return false
	return false