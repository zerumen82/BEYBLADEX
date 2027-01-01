extends SceneTree
## R31: el giro visible es mucho mas rapido al principio y cae mucho mas
## conforme se agota. Mide el Hz real que aplica el trompo en varios puntos
## de la reserva y comprueba que la estela y el halo acompanan.

var main: Node
var ok := true
var f := 0
var step := 0
var marks: Array = []

func chk(c: bool, name: String) -> void:
	if not c:
		ok = false
		print("  CHECK FAIL: ", name)

func sample(ratio: float) -> float:
	var b = main.p1
	var base: float = b.spin_speed
	b.desired_spin = signf(b.desired_spin if absf(b.desired_spin) > 0.01 else 1.0) * base * ratio
	b._process(1.0 / 60.0)
	return b.visible_hz

func _process(_d: float) -> bool:
	if main == null:
		seed(31)
		root.size = Vector2i(1280, 720)
		main = load("res://scenes/main.tscn").instantiate()
		root.add_child(main)
		return false
	if main.splash != null:
		main.splash.skip()
		main.splash.visible = false
	f += 1
	if step == 0:
		if f == 4:
			main.mode_select.selected = 0
			main._apply_models()
			main._start_match()
			main._quick_launch()
			step = 1
			f = 0
	elif step == 1:
		if main.state == main.State.BATTLE and f > 30:
			var b = main.p1
			b.spin_decay = 0.0
			var hz_full := sample(1.0)
			var hz_70 := sample(0.70)
			var hz_40 := sample(0.40)
			var hz_20 := sample(0.20)
			var hz_05 := sample(0.05)
			print("  hz 100%%=%.1f 70%%=%.1f 40%%=%.1f 20%%=%.1f 5%%=%.1f" % [hz_full, hz_70, hz_40, hz_20, hz_05])
			chk(hz_full >= main.p1.visible_spin_hz * 0.95, "V31_FULL_FAST %.1f" % hz_full)
			chk(hz_70 > hz_full * 0.75, "V31_70_FAST %.1f vs %.1f" % [hz_70, hz_full])
			chk(hz_40 > hz_full * 0.55, "V31_40_FAST %.1f" % hz_40)
			# Pero si se nota que se cansa: al 20 % ya no va a tope...
			chk(hz_20 < hz_full * 0.70, "V31_20_LOSES %.1f" % hz_20)
			# ...y al final nunca se arrastra.
			chk(hz_05 > hz_full * 0.30, "V31_05_NOT_CRAWL %.1f" % hz_05)
			# Estela y halo siguen al giro.
			b.desired_spin = signf(b.desired_spin) * b.spin_speed * 1.0
			b._process(1.0 / 60.0)
			var a_full: float = b._fx_trail_mats[0].albedo_color.a
			var blur_on: bool = b._fx_blur != null and b._fx_blur.visible
			chk(a_full > 0.85, "V31_TRAIL_BRIGHT %.2f" % a_full)
			chk(blur_on, "V31_BLUR_ON")
			b.desired_spin = signf(b.desired_spin) * b.spin_speed * 0.20
			b._process(1.0 / 60.0)
			chk(b._fx_blur.visible, "V31_BLUR_LATE")
			b.desired_spin = signf(b.desired_spin) * b.spin_speed * 0.06
			b._process(1.0 / 60.0)
			var a_low: float = b._fx_trail_mats[0].albedo_color.a
			chk(a_low < a_full * 0.75, "V31_TRAIL_FADES %.2f vs %.2f" % [a_low, a_full])
			chk(not b._fx_blur.visible, "V31_BLUR_OFF")
			# Nada de esto pasa del limite de aliasing.
			chk(b.visible_hz <= main.p1.visible_spin_hz + 0.01, "V31_UNDER_CAP %.1f" % b.visible_hz)
			print("R31 TEST: ", "PASS" if ok else "FAIL")
			quit(0 if ok else 1)
			return true
		elif f > 900:
			print("  CHECK FAIL: no llega a BATTLE")
			quit(1)
			return true
	return false
