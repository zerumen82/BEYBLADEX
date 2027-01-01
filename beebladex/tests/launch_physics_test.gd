extends SceneTree

const POWERS := [2.0, 3.0, 4.0]
var scenario := 0
var main: Node
var frames := 0
var contacted := false
var out_before_contact := false
var max_x := 0.0
var max_z := 0.0
var all_ok := true
var spin_ok := false

func _process(_delta: float) -> bool:
	if main == null:
		seed(1234)
		if scenario >= POWERS.size():
			print("LAUNCH PHYSICS TEST: %s" % ["PASS", "FAIL"][0 if all_ok else 1])
			quit(0 if all_ok else 1)
			return false
		main = load("res://scenes/main.tscn").instantiate()
		root.add_child(main)
		frames = 0
		contacted = false
		out_before_contact = false
		max_x = 0.0
		max_z = 0.0
		return false
	frames += 1
	if frames == 2:
		# Aísla la física de lanzamiento en el estadio oficial y respawnea.
		main.stadium_select.selected = 0
		main._on_stadium_selected(0)
		main._reset_battle()
	if frames == 20:
		main.state = 4
		main.p1.launch(Vector3.BACK, POWERS[scenario])
		main.p2.launch(Vector3.FORWARD, POWERS[scenario])
	if frames % 10 == 0:
		max_x = maxf(max_x, maxf(absf(main.p1.global_position.x), absf(main.p2.global_position.x)))
		max_z = maxf(max_z, maxf(absf(main.p1.global_position.z), absf(main.p2.global_position.z)))
		if main.p1.contacted or main.p2.contacted:
			contacted = true
		if (main.p1.out_of_play or main.p2.out_of_play) and not contacted:
			out_before_contact = true
	if frames == 60:
		spin_ok = main.p1.get_spin_speed() > 300.0 or main.p2.get_spin_speed() > 300.0
	if frames == 600:
		# Outer guard walls sit at outer_x/outer_z (3.08/3.01); the bey centre can
		# reach the wall face minus its radius (2.95/2.88) plus solver slack.
		var ok: bool = contacted and not out_before_contact and max_x < 3.25 and max_z < 3.20 and spin_ok
		print("POWER %s: contacted=%s out_before=%s max=(%.2f, %.2f) spin_ok=%s -> %s" % [
			POWERS[scenario], contacted, out_before_contact, max_x, max_z, spin_ok, "PASS" if ok else "FAIL"
		])
		if not ok:
			all_ok = false
		main.queue_free()
		main = null
		scenario += 1
		frames = 0
	return false