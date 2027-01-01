extends SceneTree
## R29: avisos fuera de los medidores, estela mas visible, marca de caida en
## la pantalla de carga y lanzamiento perfecto con banda dorada.

var main: Node
var f := 0
var step := 0
var ok := true
var predicted := Vector3.ZERO

func chk(cond: bool, tag: String) -> void:
	if not cond:
		ok = false
		print("  CHECK FAIL: ", tag)

func _process(_delta: float) -> bool:
	if main == null:
		seed(4242)
		root.size = Vector2i(1280, 720)
		main = load("res://scenes/main.tscn").instantiate()
		root.add_child(main)
		return false
	if main.splash != null:
		main.splash.skip()
		main.splash.visible = false
	f += 1
	match step:
		0:
			if f > 4:
				main.p1_select.selected = 1
				main.p2_select.selected = 16
				main._apply_models()
				main._start_match()
				step = 1
				f = 0
		1:
			if f == 4:
				# --- V2: avisos centrados y por debajo del marcador ---
				var imp: Label = main.impact_notice
				var trk: Label = main.trick_label
				chk(imp != null and trk != null, "V2_NODES")
				chk(is_equal_approx(imp.anchor_left, 0.5) and is_equal_approx(imp.anchor_right, 0.5), "V2_IMP_CENTERED")
				chk(is_equal_approx(trk.anchor_left, 0.5) and is_equal_approx(trk.anchor_right, 0.5), "V2_TRICK_CENTERED")
				chk(imp.offset_top >= 160.0 and trk.offset_top >= 160.0, "V2_BELOW_METERS top=%s/%s" % [str(imp.offset_top), str(trk.offset_top)])
				chk(trk.offset_top >= imp.offset_bottom - 1.0, "V2_NO_OVERLAP imp_b=%s trick_t=%s" % [str(imp.offset_bottom), str(trk.offset_top)])
				# --- V3: estela mas opaca ---
				var ring: Node = main.p1.get("_fx_ring")
				var alphas: Array[float] = []
				if ring != null:
					for c in ring.get_children():
						var mi := c as MeshInstance3D
						if mi != null:
							alphas.append((mi.material_override as StandardMaterial3D).albedo_color.a)
				chk(alphas.size() >= 6, "V3_SEGMENTS n=%d" % alphas.size())
				if alphas.size() >= 4:
					# R32: estela discreta, no debe tapar la blade.
					chk(alphas[0] <= 0.70 and alphas[0] > alphas[1] and alphas[1] > alphas[2], "V3_DISCREET alphas=%s" % str(alphas.slice(0, 4)))
				# --- J2: banda dorada en la barra ---
				var bar := main.get_node_or_null("UI/HUD/ChargeBar")
				var zone := bar.get_node_or_null("PerfectZone") if bar != null else null
				chk(zone != null, "J2_ZONE_NODE")
				if zone != null:
					chk(is_equal_approx(zone.anchor_left, main.PERFECT_CHARGE_MIN), "J2_ZONE_START %s" % str(zone.anchor_left))
					chk(is_equal_approx(zone.anchor_right, 1.0), "J2_ZONE_END")
				# --- J1: marcas de caida visibles y sensibles al angulo ---
				chk(main._landing_markers.size() == 2, "J1_MARKERS")
				main._update_arrow()
				var m1: MeshInstance3D = main._landing_markers[0]
				var m2: MeshInstance3D = main._landing_markers[1]
				chk(m1.visible and m2.visible, "J1_VISIBLE_READY")
				var a0: Vector3 = m1.position
				chk(a0.length() > 0.2 and a0.z < 0.0, "J1_P1_SIDE pos=%s" % str(a0))
				chk(m2.position.z > 0.2, "J1_P2_SIDE pos=%s" % str(m2.position))
				main.p1_aim_deg = 18.0
				main._update_arrow()
				var a1: Vector3 = m1.position
				chk(a1.distance_to(a0) > 0.05, "J1_AIM_MOVES d=%s" % str(a1.distance_to(a0)))
				main.p1_aim_deg = 0.0
				main._update_arrow()
				# La prediccion coincide con la fisica: el trompo cae cerca.
				step = 2
				f = 0
		2:
			if f == 4:
				main.gamepad.inject_axis(0, 4, 1.0)
				step = 3
				f = 0
		3:
			# A los 1,47 s la carga esta dentro de la banda dorada.
			if f == 88:
				var m1: MeshInstance3D = main._landing_markers[0]
				predicted = m1.position
				chk(m1.visible, "J1_MARKER_WHILE_CHARGING")
				# A carga llena el lanzamiento pasa del centro: la marca acompana.
				chk(predicted.z > 0.0 and predicted.length() > 0.2, "J1_PREDICT_SAVED %s" % str(predicted))
				main.gamepad.inject_axis(0, 4, 0.0)
			if main.state == main.State.LAUNCH:
				chk(main.p1_charge_quality == "PERFECTO", "J2_QUALITY %s" % main.p1_charge_quality)
				chk(is_equal_approx(main.p1_spin_bonus, main.PERFECT_SPIN_BONUS), "J2_BONUS %s" % str(main.p1_spin_bonus))
				step = 4
				f = 0
			elif f > 400:
				chk(false, "J2_NO_LAUNCH state=%s charge=%s" % [str(main.state), str(main.p1_charge_time)])
				step = 9
		4:
			if main.state == main.State.BATTLE and not bool(main.p1.get("_drop_pending")):
				# El giro inicial real lleva el +8 %.
				var pr: float = clampf(main.p1_power / 4.0, 0.0, 1.0)
				var expected: float = main.p1.spin_speed * lerpf(0.35, 1.25, pr) * main.p1.launcher_spin_mult * main.PERFECT_SPIN_BONUS
				var real := absf(main.p1.get_spin_speed())
				chk(absf(real - expected) / expected < 0.10, "J2_SPIN_APPLIED real=%.1f esperado=%.1f" % [real, expected])
				# El bonus se aplica tal cual sobre el giro ya lanzado.
				var before := absf(main.p1.desired_spin)
				main._apply_spin_bonus(main.p1, main.PERFECT_SPIN_BONUS)
				chk(is_equal_approx(absf(main.p1.desired_spin), before * main.PERFECT_SPIN_BONUS), "J2_BONUS_APPLIES")
				chk(is_equal_approx(absf(main.p1.last_spin_signed), absf(main.p1.desired_spin)), "J2_BONUS_SYNC")
				chk(not main._landing_markers[0].visible, "J1_HIDDEN_BATTLE")
				var landed := Vector3(main.p1.global_position.x, 0.0, main.p1.global_position.z)
				var wanted := Vector3(predicted.x, 0.0, predicted.z)
				# Los dos trompos chocan en el aire, asi que la caida real se
				# desvia un poco; la marca debe estar en la misma zona.
				chk(landed.distance_to(wanted) < 1.0, "J1_LANDS_ON_MARKER real=%s predicho=%s" % [str(landed), str(wanted)])
				main._reset_battle()
				step = 5
				f = 0
			elif f > 900:
				chk(false, "J2_NO_BATTLE")
				step = 9
		5:
			if f == 5:
				# Carga floja (0,3 s) -> FLOJO y sin bonus.
				main._pass_charge_key(_key(true), 1)
				step = 6
				f = 0
		6:
			if f == 18:
				main._pass_charge_key(_key(false), 1)
				chk(main.p1_charge_quality == "FLOJO", "J2_FLOJO %s" % main.p1_charge_quality)
				chk(is_equal_approx(main.p1_spin_bonus, 1.0), "J2_NO_BONUS")
				main._reset_battle()
				step = 7
				f = 0
		7:
			if f == 5:
				# Pasarse de la banda dorada -> PASADO y castigo.
				main._pass_charge_key(_key(true), 1)
				step = 8
				f = 0
		8:
			if f == 150:
				chk(main.p1_charge_time > main.CHARGE_TIME_MAX, "J2_OVER_TIME %s" % str(main.p1_charge_time))
				main._pass_charge_key(_key(false), 1)
				chk(main.p1_charge_quality == "PASADO", "J2_PASADO %s" % main.p1_charge_quality)
				chk(is_equal_approx(main.p1_spin_bonus, main.OVERCHARGE_SPIN_PENALTY), "J2_PENALTY")
				chk(main.p1_power <= main.MAX_POWER + 0.001, "J2_POWER_CLAMP %s" % str(main.p1_power))
				print("R29 TEST: ", "PASS" if ok else "FAIL")
				quit(0 if ok else 1)
				return true
	return false

func _key(pressed: bool) -> InputEventKey:
	var e := InputEventKey.new()
	e.keycode = KEY_LEFT
	e.pressed = pressed
	return e
