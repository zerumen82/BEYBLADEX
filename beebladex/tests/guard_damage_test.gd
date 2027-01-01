extends SceneTree
## Compara el mismo contacto con y sin defensa activa.
var main: Node
var frames := 0

func _process(_delta: float) -> bool:
	if main == null:
		seed(1234)
		main = load("res://scenes/main.tscn").instantiate()
		root.add_child(main)
		return false
	frames += 1
	if frames == 2:
		var normal := _impact(-1.0)
		var guarded := _impact(0.3)
		var perfect := _impact(0.05)
		var counter_p1: float = main.p2.linear_velocity.x
		var normal_p2 := _impact(-1.0, 2)
		var perfect_p2 := _impact(0.05, 2)
		var counter_p2: float = main.p1.linear_velocity.x
		var graze_normal := _impact(-1.0, 1, 5.0)
		var graze_guard := _impact(0.05, 1, 5.0)
		var graze_counter: float = main.p2.linear_velocity.length()
		var ok := normal > 0.0 and absf(guarded / normal - GameConfig.GUARD_DAMAGE_FACTOR) < 0.02 and absf(perfect / normal - GameConfig.PERFECT_GUARD_DAMAGE_FACTOR) < 0.02 and normal_p2 > 0.0 and absf(perfect_p2 / normal_p2 - GameConfig.PERFECT_GUARD_DAMAGE_FACTOR) < 0.02 and counter_p1 > 0.0 and counter_p2 < 0.0 and graze_normal > 0.0 and absf(graze_guard / graze_normal - GameConfig.GUARD_DAMAGE_FACTOR) < 0.02 and graze_counter < 0.001
		print("GUARD DAMAGE TEST: ", "PASS" if ok else "FAIL", " normal=", normal, " guard=", guarded, " perfect=", perfect)
		quit(0 if ok else 1)
		return true
	return false

func _impact(guard_age: float, player: int = 1, speed: float = 8.0) -> float:
	main.p1.launch(Vector3.BACK, 4.0)
	main.p2.launch(Vector3.FORWARD, 4.0)
	main.p1.global_position = Vector3.ZERO
	main.p2.global_position = Vector3.RIGHT
	main.p1.linear_velocity = Vector3.ZERO
	main.p2.linear_velocity = Vector3.ZERO
	main.p1.luck_factor = 0.0
	main.p2.luck_factor = 0.0
	main.p1.trick_name = ""
	main.p2.trick_name = ""
	if speed < GameConfig.IMPACT_GRAZE_THRESHOLD:
		main.p1.contacts = 1
		main.p2.contacts = 1
	var target: Node = main.p1 if player == 1 else main.p2
	if guard_age >= 0.0:
		target.activate_guard()
		target.battle_time = guard_age
	main.p1._pending_hit = main.p2
	main.p1._pending_impact = speed
	main.p1._process_contact()
	return target.burst_meter
