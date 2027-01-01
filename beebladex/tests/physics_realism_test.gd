extends SceneTree

## R1 realism test: motion and blade-to-blade contacts are resolved by Jolt.
## - physics runs at 120 Hz
## - the rival bey layer is in the collider mask (real collision)
## - the manual collision / bowl-pull helpers are gone
## - a head-on hit produces real contacts without overlap or teleports
## - spin comes from the spin state (not a forced angular velocity)
## - the bowl is real geometry: a bey left on the slope slides downhill

var main: Node
var frame := 0
var phase := 0
var ok := true
var prev1 := Vector3.ZERO
var prev2 := Vector3.ZERO
var max_step := 0.0
var min_dist := 99.0
var contacts := 0
var spin_ok := true
var bowl_start := 0.0
var bowl_end := 0.0
var bowl_min := 99.0
var bowl_frame := 0

func _process(_delta: float) -> bool:
	if main == null:
		seed(1234)
		main = load("res://scenes/main.tscn").instantiate()
		root.add_child(main)
		return false
	frame += 1
	if frame == 2:
		ok = ok and Engine.physics_ticks_per_second == 120
		ok = ok and (main.p1.collision_mask & 4) != 0
		ok = ok and (main.p2.collision_mask & 2) != 0
		ok = ok and not main.p1.has_method("_resolve_bey_collision")
		ok = ok and not main.p1.has_method("_apply_bowl_slope")
	if frame == 10:
		main.state = main.State.BATTLE
		main.p1.launch(Vector3.BACK, 3.0)
		main.p2.launch(Vector3.FORWARD, 3.0)
		prev1 = main.p1.global_position
		prev2 = main.p2.global_position
	if phase == 0 and frame > 10:
		var p1pos: Vector3 = main.p1.global_position
		var p2pos: Vector3 = main.p2.global_position
		max_step = maxf(max_step, p1pos.distance_to(prev1))
		max_step = maxf(max_step, p2pos.distance_to(prev2))
		prev1 = p1pos
		prev2 = p2pos
		min_dist = minf(min_dist, p1pos.distance_to(p2pos))
		contacts = maxi(contacts, main.p1.contacts)
		spin_ok = spin_ok and main.p1.get_spin_speed() > 300.0
		if main.state == main.State.RESULT or main.p1.contacts >= 2 or frame >= 200:
			ok = ok and contacts >= 1
			ok = ok and spin_ok
			ok = ok and min_dist > (main.p1.collision_radius + main.p2.collision_radius) * 0.75
			ok = ok and max_step < 0.30
			# Bowl phase: a single bey left on the slope with no power must
			# slide downhill toward the centre under real gravity.
			main._reset_battle()
			main.state = main.State.BATTLE
			main.p1.launch(Vector3.BACK, 1.0)
			var y: float = main.stadium_node.surface_height_at(1.2, 0.0)
			main.p1.global_position = Vector3(1.2, y + 0.02, 0.0)
			main.p1.linear_velocity = Vector3.ZERO
			main.p1._drop_pending = false
			bowl_start = 1.2
			bowl_min = 99.0
			bowl_frame = frame
			phase = 1
	elif phase == 1:
		bowl_end = Vector2(main.p1.global_position.x, main.p1.global_position.z).length()
		bowl_min = minf(bowl_min, bowl_end)
		if frame >= bowl_frame + 150:
			# From the ridge shoulder the top drops into the centre bowl and
			# then orbits it; the radius drop proves the bowl is real geometry.
			ok = ok and bowl_min < bowl_start - 0.15
			print("PHYSICS REALISM TEST: %s tps=%d contacts=%d min_dist=%.3f max_step=%.3f bowl_min=%.2f (from %.2f)" % [
				"PASS" if ok else "FAIL", Engine.physics_ticks_per_second, contacts, min_dist, max_step, bowl_min, bowl_start
			])
			quit(0 if ok else 1)
	return false
