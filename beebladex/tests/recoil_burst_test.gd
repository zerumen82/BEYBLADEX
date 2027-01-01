extends SceneTree

## R3: defense/ratchet burst resistance, blade recoil (real bounce + recoil
## self-damage) and opposite-spin (left vs right) contact.
##
## Scenario 0: same spin, unit checks for burst resistance and recoil bounce.
## Scenario 1: P2 left spin (-1) -> the hit drains spin from both (spin steal).
## Scenario 2/3: P1 recoil 0.9 vs 0.1 -> the high-recoil blade eats more burst
## meter from the same head-on hit.

var scenario := 0
var main: Node
var frame := 0
var hit_frame := -1
var unit_ok := true
var same_total_spin := 0.0
var opposite_total_spin := 0.0
var high_recoil_meter := 0.0
var low_recoil_meter := 0.0

func _load() -> void:
	seed(1234)
	main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	frame = 0
	hit_frame = -1

func _process(_delta: float) -> bool:
	if main == null:
		if scenario >= 4:
			var ok: bool = unit_ok
			ok = ok and opposite_total_spin < same_total_spin - 200.0
			ok = ok and high_recoil_meter > low_recoil_meter + 1.0
			print("RECOIL/BURST TEST: %s spin same=%.0f opposite=%.0f recoil meter high=%.1f low=%.1f" % [
				"PASS" if ok else "FAIL", same_total_spin, opposite_total_spin, high_recoil_meter, low_recoil_meter
			])
			quit(0 if ok else 1)
			return false
		_load()
		return false
	frame += 1
	if frame == 2 and scenario == 0:
		# Burst resistance range by defense stat + ratchet teeth.
		main.p1_select.selected = 3  # Knight Shield 3-80 N (def 55, 3T, recoil 0.2)
		main.p2_select.selected = 1  # Drake Brave G 4-70 I (def 24, 4T, recoil 0.75)
		main._apply_models()
		# R28: la resistencia global se escala 0,85 (antes 88, ahora ~75).
		unit_ok = unit_ok and main.p1.burst_resistance > 65.0 and main.p1.burst_resistance < 85.0
		unit_ok = unit_ok and main.p1.burst_resistance > main.p2.burst_resistance + 8.0
		unit_ok = unit_ok and main.p2.physics_material_override.bounce > main.p1.physics_material_override.bounce + 0.15
		unit_ok = unit_ok and main.p1.recoil < 0.3 and main.p2.recoil > 0.7
		main.p1_select.selected = 0
		main.p2_select.selected = 0
		main._apply_models()
	if frame == 5:
		main.state = main.State.BATTLE
		if scenario == 1:
			main.p2.set_spin_direction(-1.0)
		if scenario == 2:
			main.p1.apply_recoil(0.9)
		if scenario == 3:
			main.p1.apply_recoil(0.1)
		main.p1.launch(Vector3.BACK, 3.0)
		main.p2.launch(Vector3.FORWARD, 3.0)
	if hit_frame < 0 and main.p1.contacts >= 1:
		hit_frame = frame
	if hit_frame > 0 and frame == hit_frame + 2:
		var total: float = main.p1.get_spin_speed() + main.p2.get_spin_speed()
		var meter: float = main.p1.burst_meter
		match scenario:
			0:
				same_total_spin = total
			1:
				opposite_total_spin = total
			2:
				high_recoil_meter = meter
			3:
				low_recoil_meter = meter
		main.queue_free()
		main = null
		scenario += 1
	return false
