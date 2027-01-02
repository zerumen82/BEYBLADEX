extends SceneTree
## R44: rebote en el muro — sonido propio y chispas.
## El cuerpo que no es peonza dispara `wall_hit` una vez por choque (con
## enfriamiento) y el audio tiene el cue "wall_hit" distinto del metal.

const AudioBank = preload("res://scripts/audio.gd")

var main: Node
var f := 0
var ok := true
var hits := 0

func chk(cond: bool, tag: String) -> void:
	if not cond:
		ok = false
		print("  CHECK FAIL: ", tag)

func _on_hit(bey: Node, speed: float) -> void:
	hits += 1

func _process(_d: float) -> bool:
	if main == null:
		seed(1234)
		root.size = Vector2i(1280, 720)
		main = load("res://scenes/main.tscn").instantiate()
		root.add_child(main)
		return false
	f += 1
	if f == 3:
		var bey: Node = main.p1
		chk(bey.has_signal("wall_hit"), "W44_SIGNAL")
		chk(bey.body_entered.is_connected(bey._on_body_entered), "W44_CONNECTED")
		var st := AudioBank.get_stream("wall_hit")
		chk(st != null, "W44_SFX")
		var metal := AudioBank.get_stream("hit_heavy")
		chk(st != null and metal != null and st.data.size() != metal.data.size(), "W44_SFX_DISTINCT")
		# Un cuerpo cualquiera (no peonza) cuenta como muro.
		bey.launch(Vector3(0, 0, -1), 3.0)
		bey.battle_time = 2.0
		bey.linear_velocity = Vector3(4.0, 0.0, 0.0)
		bey.wall_hit.connect(_on_hit)
		var wall := StaticBody3D.new()
		root.add_child(wall)
		bey._on_body_entered(wall)
		chk(hits == 1, "W44_FIRES")
		# Enfriamiento: un segundo toque inmediato no repite.
		bey._on_body_entered(wall)
		chk(hits == 1, "W44_COOLDOWN")
		# Otra peonza no cuenta como muro.
		bey._last_wall_hit_time = -10.0
		var other = main.p2
		bey._on_body_entered(other)
		chk(hits == 1, "W44_IGNORES_BEY")
		# Muy lento tampoco suena.
		bey.linear_velocity = Vector3(0.3, 0.0, 0.0)
		bey._last_wall_hit_time = -10.0
		bey._on_body_entered(wall)
		chk(hits == 1, "W44_SILENT_SLOW")
		print("R44 WALL TEST: ", "PASS" if ok else "FAIL")
		quit(1 if not ok else 0)
		return true
	return false
