extends SceneTree

## Observe the rendered mesh and trajectory after a launch. Each model is
## launched alone (so real collisions/ring-outs cannot end the sampling
## window) and measured over six seconds: path, tangential travel, visual
## turns, added tilt and surviving spin.

const SAMPLE_START := 120
const SAMPLE_END := 480
var main: Node
var frames := 0
var scenario := 0
var paths: Array[float] = [0.0, 0.0]
var arc_travel: Array[float] = [0.0, 0.0]
var rotation_travel: Array[float] = [0.0, 0.0]
var peak_tilt: Array[float] = [0.0, 0.0]
var prev_pos := Vector3.ZERO
var prev_basis := Basis.IDENTITY
var spin_end: Array[float] = [0.0, 0.0]

func _load() -> void:
	seed(1234)
	main = preload("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	main._start_match()
	frames = 0

func _process(_delta: float) -> bool:
	if main == null:
		if scenario >= 2:
			var ok := true
			for i in 2:
				ok = ok and paths[i] > main_stadium_radius
				ok = ok and arc_travel[i] > main_stadium_radius
				ok = ok and rotation_travel[i] > TAU and peak_tilt[i] > deg_to_rad(2.0)
				ok = ok and spin_end[i] > 2.0
			print("MOVEMENT/SPIN: %s path=%s tangential=%s visual_turns=%s tilt_rad=%s" % [
				"PASS" if ok else "FAIL", paths, arc_travel,
				Vector2(rotation_travel[0], rotation_travel[1]) / TAU, peak_tilt])
			quit(0 if ok else 1)
			return false
		_load()
		return false
	frames += 1
	if frames == 30:
		main.state = main.State.BATTLE
		var bey: RigidBody3D = main.p1 if scenario == 0 else main.p2
		bey.launch(main._launch_dir(scenario + 1), 4.0)
	if frames < SAMPLE_START:
		return false
	var bey: RigidBody3D = main.p1 if scenario == 0 else main.p2
	var pos := bey.global_position
	var visual := bey.get_node("Model") as Node3D
	var basis := visual.global_basis
	if frames == SAMPLE_START:
		prev_pos = pos
		prev_basis = basis
	else:
		var step := pos - prev_pos
		var radial := Vector3(pos.x, 0, pos.z).normalized()
		arc_travel[scenario] += absf(step.dot(radial.cross(Vector3.UP)))
		paths[scenario] += Vector2(step.x, step.z).length()
		rotation_travel[scenario] += prev_basis.get_rotation_quaternion().angle_to(basis.get_rotation_quaternion())
		peak_tilt[scenario] = maxf(peak_tilt[scenario], basis.y.angle_to(bey.global_basis.y))
		prev_pos = pos
		prev_basis = basis
	if frames == SAMPLE_END:
		spin_end[scenario] = bey.get_spin_speed()
		main_stadium_radius = main.stadium_node.battle_radius
		main.queue_free()
		main = null
		scenario += 1
	return false

var main_stadium_radius := 0.0
