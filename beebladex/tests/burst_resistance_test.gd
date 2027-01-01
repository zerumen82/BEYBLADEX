extends SceneTree
## Una resistencia superior a 100 también debe poder romperse.
var main: Node
var frames := 0

func _process(_delta: float) -> bool:
	if main == null:
		root.size = Vector2i(1280, 720)
		main = load("res://scenes/main.tscn").instantiate()
		root.add_child(main)
		return false
	frames += 1
	if frames == 2:
		var bey: Node = main.p1
		bey.launch(Vector3.BACK, 3.0)
		bey.burst_resistance = 120.0
		bey.burst_sensitivity = 1.0
		bey._damage(110.0)
		var ok: bool = not bey.is_burst and is_equal_approx(bey.burst_meter, 110.0)
		bey.battle_time += bey.contact_damage_cooldown + 0.01
		bey._damage(11.0)
		ok = ok and bey.is_burst and is_equal_approx(bey.burst_meter, 120.0)
		print("BURST RESISTANCE TEST: ", "PASS" if ok else "FAIL")
		quit(0 if ok else 1)
		return true
	return false
