extends SceneTree

## Temporary debug: log position and speed of both beys after a launch.

var main: Node
var frames := 0

func _process(_delta: float) -> bool:
	if main == null:
		main = load("res://scenes/main.tscn").instantiate()
		root.add_child(main)
		return false
	frames += 1
	if frames == 30:
		main.state = 4
		main.p1.launch(Vector3.BACK, 4.0)
		main.p2.launch(Vector3.FORWARD, 2.0)
	if frames > 30 and frames <= 200 and frames % 5 == 0:
		print("f=%d p1=(%.2f,%.2f,%.2f) v=%.2f | p2=(%.2f,%.2f,%.2f) v=%.2f" % [
			frames,
			main.p1.global_position.x, main.p1.global_position.y, main.p1.global_position.z, main.p1.linear_velocity.length(),
			main.p2.global_position.x, main.p2.global_position.y, main.p2.global_position.z, main.p2.linear_velocity.length(),
		])
	if frames == 200:
		quit(0)
	return false
