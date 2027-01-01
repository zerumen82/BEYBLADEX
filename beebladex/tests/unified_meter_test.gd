extends SceneTree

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
		var meter: Control = main.get_node_or_null("UI/HUD/UnifiedBattleMeter")
		var ok: bool = meter != null and not main.get_node("UI/HUD/P1Block").visible and not main.get_node("UI/HUD/P2Block").visible
		if meter != null:
			main.p1.launched = true
			main.p2.launched = true
			main.p1.desired_spin = main.p1.spin_speed * 0.6
			main.p2.desired_spin = main.p2.spin_speed * 0.3
			main.p1.burst_meter = main.p1.burst_resistance * 0.25
			main.p2.burst_meter = main.p2.burst_resistance * 0.8
			main.p1_boost_cd = 1.0
			main._update_hud()
			ok = ok and absf(meter.spin[0] - 0.6) < 0.01 and absf(meter.spin[1] - 0.3) < 0.01
			ok = ok and absf(meter.burst[0] - 0.25) < 0.01 and absf(meter.burst[1] - 0.8) < 0.01
			ok = ok and meter.cooldown[0] == 1.0
			ok = ok and not meter.low_spin_warning(1) and not meter.burst_warning(1) and meter.burst_warning(2)
			meter.set_values(1, 0.1, 0.0, 0.0, true)
			ok = ok and meter.low_spin_warning(1)
			meter.set_values(1, 0.1, 0.0, 0.0, false)
			ok = ok and not meter.low_spin_warning(1)
			main.state = main.State.BATTLE
			main._on_bey_hit(main.p1, 4.0)
			ok = ok and main.impact_notice.visible and main.impact_notice.text == "ROCE"
			main._on_bey_hit(main.p1, 7.0)
			ok = ok and main.impact_notice.text == "IMPACTO"
			main._on_bey_hit(main.p1, 9.0)
			ok = ok and main.impact_notice.text == "GOLPE FUERTE"
		print("UNIFIED METER TEST: ", "PASS" if ok else "FAIL")
		quit(0 if ok else 1)
		return true
	return false
