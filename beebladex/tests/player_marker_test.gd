extends SceneTree
## Regresión del marcador de jugador (R22): cada peonza lleva un aro + etiqueta
## «P1»/«P2» (cian / naranja) que se ve solo cuando está en juego, queda plano
## en el suelo (no hereda la inclinación del cuerpo) y desaparece al hacer burst.

var main: Node
var f := 0
var step := 0
var ok := true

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
	if f < 3:
		return false
	match step:
		0:
			main.p1_select.selected = 0
			main.p2_select.selected = 0
			main._apply_models()
			main._start_match()
			step = 1
			f = 0
		1:
			if f < 8:
				return false
			var m1 := main.p1.get_node_or_null("PlayerMarker") as Node3D
			var m2 := main.p2.get_node_or_null("PlayerMarker") as Node3D
			chk(m1 != null, "M_P1_NODE")
			chk(m2 != null, "M_P2_NODE")
			if m1 == null or m2 == null:
				step = 9
				return false
			chk(m1.top_level, "M_P1_TOP_LEVEL")
			chk(m2.top_level, "M_P2_TOP_LEVEL")
			chk(not m1.visible, "M_P1_HIDDEN_IN_READY")
			chk(not m2.visible, "M_P2_HIDDEN_IN_READY")
			var t1 := m1.get_node_or_null("MarkerTag") as Label3D
			var t2 := m2.get_node_or_null("MarkerTag") as Label3D
			chk(t1 != null and t1.text == "P1", "M_P1_TAG")
			chk(t2 != null and t2.text == "P2", "M_P2_TAG")
			var r1 := m1.get_node_or_null("MarkerRing") as MeshInstance3D
			var r2 := m2.get_node_or_null("MarkerRing") as MeshInstance3D
			chk(r1 != null and r2 != null, "M_RINGS")
			if r1 != null and r2 != null:
				var c1: Color = (r1.material_override as StandardMaterial3D).albedo_color
				var c2: Color = (r2.material_override as StandardMaterial3D).albedo_color
				chk(c1.b > c1.r + 0.3, "M_P1_COLOR_CYAN %s" % c1)
				chk(c2.r > c2.b + 0.3, "M_P2_COLOR_ORANGE %s" % c2)
				chk(r1.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_OFF, "M_RING_NO_SHADOW")
			# Lanzar ambos: los marcadores aparecen planos bajo cada peonza.
			main.state = main.State.BATTLE
			main.p1.launch(Vector3.FORWARD, 3.0)
			main.p2.launch(Vector3.BACK, 2.6)
			step = 2
			f = 0
		2:
			if f < 6:
				return false
			var m1 := main.p1.get_node("PlayerMarker") as Node3D
			var m2 := main.p2.get_node("PlayerMarker") as Node3D
			chk(m1.visible, "M_P1_VISIBLE_IN_BATTLE")
			chk(m2.visible, "M_P2_VISIBLE_IN_BATTLE")
			# Plano y en el suelo: base identidad y altura 0 aunque el cuerpo gire.
			for pair in [[m1, main.p1], [m2, main.p2]]:
				var m: Node3D = pair[0]
				var bey: Node3D = pair[1]
				var g := m.global_transform
				chk(g.basis.is_equal_approx(Basis.IDENTITY), "M_UPRIGHT %s" % m.name)
				chk(absf(g.origin.y) < 0.001, "M_ON_GROUND y=%f" % g.origin.y)
				chk(absf(g.origin.x - bey.global_position.x) < 0.05 and absf(g.origin.z - bey.global_position.z) < 0.05, "M_FOLLOWS_BEY")
			# Burst: el marcador desaparece con la peonza.
			main.p2.call("_burst")
			step = 3
			f = 0
		3:
			if f < 4:
				return false
			var m2 := main.p2.get_node("PlayerMarker") as Node3D
			chk(not m2.visible, "M_HIDDEN_AFTER_BURST")
			step = 4
			f = 0
	return _finish()

func _finish() -> bool:
	if step == 4 and f >= 2:
		print("PLAYER MARKER TEST: %s" % ["PASS", "FAIL"][0 if ok else 1])
		quit(0 if ok else 1)
		return true
	return false
