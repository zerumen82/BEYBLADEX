extends SceneTree

## R2: every Beyblade X bit code maps to a tip profile, and the bit changes
## how the bey moves on the real bowl. A flat attack tip travels the flower
## pattern much further than a needle tip (which stays near its landing spot
## and keeps its spin longer). Blade data also carries real masses and bits.

const CODES := ["I", "N"]
var scenario := 0
var main: Node
var frame := 0
var path := 0.0
var prev := Vector3.ZERO
var results := {}
var unit_ok := true

func _load() -> void:
	seed(1234)
	main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	frame = 0
	path = 0.0

func _process(_delta: float) -> bool:
	if main == null:
		if scenario >= CODES.size():
			var flat: Dictionary = results["I"]
			var needle: Dictionary = results["N"]
			var ok: bool = unit_ok
			ok = ok and float(flat["path"]) > float(needle["path"]) * 1.5
			ok = ok and float(flat["path"]) > 1.0
			ok = ok and float(needle["spin"]) > float(flat["spin"]) + 5.0
			print("BIT TEST: %s path_FLAT=%.2f path_NEEDLE=%.2f spin_FLAT=%.0f spin_NEEDLE=%.0f" % [
				"PASS" if ok else "FAIL", flat["path"], needle["path"], flat["spin"], needle["spin"]
			])
			quit(0 if ok else 1)
			return false
		_load()
		return false
	frame += 1
	if frame == 2 and scenario == 0:
		main.p2_select.selected = 1
		main._apply_models()
		# Main's blade data drives bit + mass (P1 Sol Eclipse TK 32 g, P2 Drake Brave I 53 g).
		unit_ok = unit_ok and main.p1.bit_type == "TAPER" and main.p2.bit_type == "FLAT"
		unit_ok = unit_ok and main.p2.tip_friction_accel > main.p1.tip_friction_accel
		unit_ok = unit_ok and absf(main.p1.mass - 0.032) < 0.0005 and absf(main.p2.mass - 0.053) < 0.0005
		main.p1.apply_bit("GU")
		unit_ok = unit_ok and main.p1.bit_type == "GEAR"
		main.p1.apply_bit("N")
		unit_ok = unit_ok and main.p1.bit_type == "NEEDLE" and is_equal_approx(main.p1.tip_friction_accel, 1.3)
		main.p1.apply_bit("ZZ")
		unit_ok = unit_ok and main.p1.bit_type == "TAPER"
		print("  BIT UNIT p1=%s(%s)/%s p2=%s(%s)/%s ok=%s" % [
			main.p1.bit_type, str(main.p1.mass), str(main.p1.tip_friction_accel),
			main.p2.bit_type, str(main.p2.mass), str(main.p2.tip_friction_accel), unit_ok
		])
	if frame == 2:
		# Aísla el comportamiento del bit en el estadio oficial; el Hyperion
		# (default) es más grande y cambia trayectorias/giro.
		main.stadium_select.selected = 0
		main._on_stadium_selected(0)
	if frame == 3:
		main.state = main.State.BATTLE
		main.p1.apply_bit(CODES[scenario])
		main.p1.launch(Vector3.BACK, 1.0)
		var y: float = main.stadium_node.surface_height_at(1.0, 0.0)
		main.p1.global_position = Vector3(1.0, y + 0.02, 0.0)
		main.p1.linear_velocity = Vector3.ZERO
		main.p1._drop_pending = false
		main.p1.desired_spin = main.p1.spin_speed
		prev = main.p1.global_position
	if frame > 3 and frame <= 153:
		var pos: Vector3 = main.p1.global_position
		path += Vector2(pos.x - prev.x, pos.z - prev.z).length()
		prev = pos
	if frame == 154:
		results[CODES[scenario]] = {"path": path, "spin": main.p1.get_spin_speed()}
		main.queue_free()
		main = null
		scenario += 1
	return false
