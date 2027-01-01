extends SceneTree

## R4: Xtreme Dash is a rack-and-pinion engagement. A tangential entry with
## spin engages the rail: the top is driven at the pinion pitch speed (more
## gear teeth = faster dash), pays the dash kinetic energy out of its spin and
## is redirected toward the centre. Frontal hits, no-gear bits, low spin and
## a second dash inside the cooldown do not engage.

const RAIL_ANGLE := PI * 0.5
## Inside the rail trigger box (radius 2.265..2.815) but clear of the wall
## inner face (2.56) and rail collider (2.50..2.58) once the bey radius
## (0.13) is added.
const TEST_RADIUS := 2.0

var main: Node
var frame := 0
var ok := true
var spin_before := 0.0
var spin_after := 0.0
var peak_tangential := 0.0
var max_inward := 0.0
var tangent := Vector2.ZERO
var radial := Vector2.ZERO

func _process(_delta: float) -> bool:
	if main == null:
		seed(1234)
		main = load("res://scenes/main.tscn").instantiate()
		root.add_child(main)
		return false
	frame += 1
	if frame == 30:
		main.state = main.State.BATTLE
		main.p1.apply_bit("I")
		main.p1.launch(Vector3.BACK, 3.0)
	elif frame == 31:
		radial = Vector2(cos(RAIL_ANGLE), sin(RAIL_ANGLE))
		tangent = Vector2(-radial.y, radial.x)
		var sx := radial.x * TEST_RADIUS
		var sz := radial.y * TEST_RADIUS
		main.p1.global_position = Vector3(sx, main.stadium_node.surface_height_at(sx, sz) + 0.02, sz)
		main.p1._drop_pending = false
		var v := tangent * 2.0
		main.p1.linear_velocity = Vector3(v.x, 0.0, v.y)
		main.p1.desired_spin = main.p1.spin_speed
		spin_before = absf(main.p1.desired_spin)
	elif frame >= 32 and frame <= 70:
		var vel := Vector2(main.p1.linear_velocity.x, main.p1.linear_velocity.z)
		peak_tangential = maxf(peak_tangential, absf(vel.dot(tangent)))
		max_inward = maxf(max_inward, -vel.dot(radial))
	elif frame == 72:
		spin_after = absf(main.p1.desired_spin)
		var p = main.p1
		ok = ok and p.gear_teeth == 16
		ok = ok and p.xtreme_dashes == 1
		ok = ok and peak_tangential > 4.3
		ok = ok and max_inward > 0.5
		ok = ok and spin_after < spin_before - 30.0
		# Direct checks at radius 2.36 on the +x axis (radial (1,0), tangent (0,1)).
		p.global_position = Vector3(TEST_RADIUS, 0.2, 0.0)
		p._xtreme_boost_time = -100.0
		p.apply_bit("I")
		p.linear_velocity = Vector3(4.0, 0.0, 0.0)  # frontal
		p.desired_spin = 900.0
		var frontal: bool = p.xtreme_boost()
		p._xtreme_boost_time = -100.0
		p.apply_bit("N")  # needle: no Xtreme gear
		p.linear_velocity = Vector3(0.0, 0.0, 2.0)
		p.desired_spin = 900.0
		var no_gear: bool = p.xtreme_boost()
		p._xtreme_boost_time = -100.0
		p.apply_bit("I")
		p.desired_spin = 5.0  # almost dead spin
		var low_spin: bool = p.xtreme_boost()
		p._xtreme_boost_time = -100.0
		p.linear_velocity = Vector3(0.0, 0.0, 2.0)
		p.desired_spin = 900.0
		var hit16: bool = p.xtreme_boost()
		var spin16 := absf(p.desired_spin)
		var second: bool = p.xtreme_boost()  # inside the cooldown
		p._xtreme_boost_time = -100.0
		p.apply_bit("TK")  # 10T pinion
		p.linear_velocity = Vector3(0.0, 0.0, 2.0)
		p.desired_spin = 900.0
		var hit10: bool = p.xtreme_boost()
		var spin10 := absf(p.desired_spin)
		var loss16 := 900.0 - spin16
		var loss10 := 900.0 - spin10
		ok = ok and not frontal and not no_gear and not low_spin
		ok = ok and hit16 and not second and hit10
		ok = ok and loss16 > loss10 * 1.8
		print("XTREME DASH TEST: %s dashes=%d peak_tangential=%.2f inward=%.2f spin %.0f->%.0f cost16=%.0f cost10=%.0f frontal=%s no_gear=%s low_spin=%s cooldown_blocked=%s" % [
			"PASS" if ok else "FAIL", p.xtreme_dashes, peak_tangential, max_inward, spin_before, spin_after,
			loss16, loss10, frontal, no_gear, low_spin, not second
		])
		quit(0 if ok else 1)
	return false
