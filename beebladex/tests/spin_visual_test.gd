extends SceneTree
## Regresión de giro visual: 28 Hz por debajo del techo de 30 a
## 60 fps, suelo visible 0,30 (R31b), estela de 9 segmentos y fase de giro que
## avanza ~TAU*28 por segundo con potencia máxima.

var main: Node
var f := 0
var ok := true
var phases: PackedFloat32Array = []
var phase_sum := 0.0
var last_phase := 0.0
var measuring := false

func chk(cond: bool, tag: String) -> void:
	if not cond:
		ok = false
		print("  CHECK FAIL: ", tag)

func _process(_delta: float) -> bool:
	if main == null:
		seed(1234)
		root.size = Vector2i(1280, 720)
		main = load("res://scenes/main.tscn").instantiate()
		root.add_child(main)
		return false
	f += 1
	if f == 2:
		chk(abs(main.p1.visible_spin_hz - 28.0) < 0.001, "S_HZ")
		chk(main.p1.visible_spin_hz <= 30.0, "S_HZ_LIMIT")
		chk(abs(main.p1.spin_visual_floor - 0.30) < 0.001, "S_FLOOR")
		chk(main.p1._fx_ring != null and main.p1._fx_ring.get_child_count() >= 6, "S_TRAIL")
		chk(main.p1._aura != null, "S_AURA_EXISTS")
		main.state = main.State.BATTLE
		main.p1.launch(Vector3.BACK, 4.0)
		phases.clear()
		phase_sum = 0.0
		last_phase = main.p1._spin_phase
		measuring = true
	elif measuring and f <= 92:
		var p: float = main.p1._spin_phase
		var d: float = p - last_phase
		if d < -PI:
			d += TAU
		elif d > PI:
			d -= TAU
		phase_sum += d
		last_phase = p
		phases.append(p)
		if f == 92:
			var avg_hz: float = phase_sum / float(maxi(phases.size(), 1)) * 60.0 / TAU
			chk(absf(avg_hz - float(main.p1.visible_spin_hz)) / float(main.p1.visible_spin_hz) < 0.12, "S_PHASE_28HZ")
			print("  spin avg hz=", snappedf(avg_hz, 0.01), " target=", main.p1.visible_spin_hz, " frames=", phases.size())
	if f == 95:
		print("SPIN VISUAL TEST: ", "PASS" if ok else "FAIL")
		quit(1 if not ok else 0)
		return true
	return false
