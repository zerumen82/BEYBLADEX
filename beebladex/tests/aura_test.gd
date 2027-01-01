extends SceneTree
## Regresión de la aura del jugador (R23): shell/aro/luz por color, visibilidad
## solo en combate con giro, posición del aro en el suelo y sin tocar colisión.

var main: Node
var f := 0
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
	if f == 2:
		chk(main.p1._aura != null, "A_EXISTS")
		chk(main.p1._aura_color == Color(0.20, 0.85, 1.0), "A_P1_COLOR")
		chk(main.p2._aura_color == Color(1.0, 0.62, 0.25), "A_P2_COLOR")
		chk(main.p1._aura_shell != null and main.p1._aura_ring != null and main.p1._aura_light != null, "A_PARTS")
		chk(main.p1.collision_layer == 2 and main.p1.collision_mask == (1 | 4), "A_COLLISION_P1")
		chk(main.p2.collision_layer == 4 and main.p2.collision_mask == (1 | 2), "A_COLLISION_P2")
		chk(not main.p1._aura.visible, "A_HIDDEN_SELECT")
		main.state = main.State.BATTLE
		main.p1.launch(Vector3.BACK, 4.0)
	if f == 5:
		chk(main.p1._aura.visible, "A_VISIBLE")
		chk(main.p1._aura_light.visible, "A_LIGHT_VISIBLE")
		var floor_y: float = main.p1._aura.global_position.y + main.p1._aura_ring.position.y
		chk(absf(floor_y - 0.02) < 0.05, "A_RING_FLOOR")
		main.p1.is_burst = true
		main.p1._update_aura()
		chk(not main.p1._aura.visible, "A_HIDDEN_BURST")
		main.p1.is_burst = false
		main.p1.out_of_play = true
		main.p1._update_aura()
		chk(not main.p1._aura.visible, "A_HIDDEN_OUT")
		main.p1.out_of_play = false
		main.p1._update_aura()
		chk(main.p1._aura.visible, "A_BACK")
	if f == 7:
		print("AURA TEST: ", "PASS" if ok else "FAIL")
		quit(1 if not ok else 0)
		return true
	return false
