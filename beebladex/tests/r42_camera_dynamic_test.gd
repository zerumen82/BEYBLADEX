extends SceneTree
## R42: cámara viva en combate.
## - `set_battle_energy(1)` acerca la cámara de forma suave y `0` la devuelve.
## - main alimenta esa energía con la separación entre los dos trompos.

var main: Node
var f := 0
var ok := true
var near_dist := 0.0

func chk(cond: bool, tag: String) -> void:
	if not cond:
		ok = false
		print("  CHECK FAIL: ", tag)

func _process(_d: float) -> bool:
	if main == null:
		seed(1234)
		root.size = Vector2i(1280, 720)
		main = load("res://scenes/main.tscn").instantiate()
		root.add_child(main)
		return false
	f += 1
	if f == 3:
		var rig = main.camera_rig
		chk(rig.has_method("set_battle_energy"), "C42_FN")
		chk(rig.dynamic_zoom > 0.05, "C42_ZOOM_CFG")
		rig.set_preset("auto")
		rig.set_setup_mode(false)
		# Con energía 1 la cámara se acerca; con 0 vuelve a su distancia.
		rig.set_battle_energy(1.0)
		for i in 80:
			rig._process(0.05)
		near_dist = rig._distance
		var far0: float = (8.9 * rig._stadium_scale) * GameConfig.BATTLE_CAMERA_DISTANCE_FACTOR
		chk(near_dist < far0 * 0.93, "C42_NEAR (%f vs %f)" % [near_dist, far0])
		rig.set_battle_energy(0.0)
		for i in 80:
			rig._process(0.05)
		chk(rig._distance > near_dist + 0.3, "C42_BACK")
		chk(absf(rig._distance - far0) < 0.15, "C42_REST")
	if f == 6:
		# main: en combate con los trompos juntos la energía sube...
		main._start_match()
		main.state = main.State.BATTLE
		main.p1.global_position = Vector3(0.0, 0.05, 0.0)
		main.p2.global_position = Vector3(0.12, 0.05, 0.0)
	if f == 12:
		chk(main.camera_rig._energy > 0.6, "C42_MAIN_NEAR (%.2f)" % main.camera_rig._energy)
		# ...y con los trompos separados baja.
		main.p1.global_position = Vector3(-2.0, 0.05, -2.0)
		main.p2.global_position = Vector3(2.0, 0.05, 2.0)
	if f == 18:
		chk(main.camera_rig._energy < 0.2, "C42_MAIN_FAR (%.2f)" % main.camera_rig._energy)
		# Fuera de combate la energía vuelve a cero.
		main.state = main.State.SELECT
		main._process(0.016)
		chk(main.camera_rig._energy <= 0.01, "C42_IDLE")
		print("R42 CAMERA TEST: ", "PASS" if ok else "FAIL")
		quit(1 if not ok else 0)
		return true
	return false
