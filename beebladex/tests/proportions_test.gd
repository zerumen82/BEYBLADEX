extends SceneTree

var main: Node
var frames := 0

func _process(_delta: float) -> bool:
	if main == null:
		seed(1234)
		root.size = Vector2i(1280, 720)
		main = load("res://scenes/main.tscn").instantiate()
		root.add_child(main)
		return false
	frames += 1
	if frames == 2:
		# Proporciones del estadio oficial; el Hyperion es una huella más grande.
		main.stadium_select.selected = 0
		main._on_stadium_selected(0)
	if frames < 120:
		return false
	var cam := main.get_node("CameraRig/Camera3D") as Camera3D
	var p1: Node3D = main.p1
	var p2: Node3D = main.p2
	var stad: Node3D = main.stadium_node
	print("CAM pos=%s rot=%s fov=%s" % [cam.global_position, cam.global_rotation, cam.fov])
	print("STAD battle=%.3f wall=%.3f outer=%.3fx%.3f" % [stad.battle_radius, stad.wall_radius, stad.outer_x, stad.outer_z])
	var c1 := _aabb(p1)
	var c2 := _aabb(p2)
	var p1_center := p1.global_position + c1.position + c1.size * 0.5
	var p2_center := p2.global_position + c2.position + c2.size * 0.5
	print("P1 model size=%s center=%s" % [c1.size, p1_center])
	print("P2 model size=%s center=%s" % [c2.size, p2_center])
	var screen_p1 := cam.unproject_position(p1_center)
	var screen_p2 := cam.unproject_position(p2_center)
	print("screen center=%s p1=%s p2=%s" % [cam.unproject_position(Vector3.ZERO), screen_p1, screen_p2])
	var separation: float = absf(screen_p1.x - screen_p2.x)
	print("SCREEN_SEPARATION=%.1f" % separation)
	var battle_d: float = stad.battle_radius * 2.0
	var bey_d: float = maxf(c1.size.x, c1.size.z)
	var ratio: float = bey_d / battle_d
	# R23: la peonza crece a 0,42 m de diametro y el estadio baja un 16 %
	# (GameConfig.ARENA_SCALE), asi que el ratio sube de 0,051 a ~0,098.
	print("BEY/BATTLE=%.3f (target ~0.098)" % ratio)
	var wall_ratio: float = stad.wall_height / bey_d
	var base_ratio: float = bey_d / (maxf(stad.outer_x, stad.outer_z) * 2.0)
	print("WALL/BEY=%.3f BEY/BASE=%.3f (wall %.2fx%.2f, base %.2fx%.2f, zone %.2f, bey %.2f)" % [
		wall_ratio, base_ratio, stad.wall_height, stad.wall_thickness,
		stad.outer_x, stad.outer_z, battle_d, bey_d
	])
	# R23: antes 0,0625 con un colisionador de 0,32; ahora la peonza mide 0,42
	# en una zona de 4,30 (muy cerca del 0,12 de Beyblade X real).
	var ok: bool = separation > 120.0 and absf(ratio - 0.098) < 0.012
	# R7: el muro debe medir como la peonza mas o menos (0,9 en Beyblade X).
	# R23: con la peonza nueva queda en 0,84 (antes 1,31 con la peonza de 0,26).
	ok = ok and absf(wall_ratio - 0.84) < 0.18 and absf(base_ratio - 0.081) < 0.015
	var vp_size: Vector2i = root.get_visible_rect().size
	print("VIEW=%dx%d" % [vp_size.x, vp_size.y])
	var corners := [
		Vector3(-stad.outer_x, 0.0, -stad.outer_z),
		Vector3(stad.outer_x, 0.0, -stad.outer_z),
		Vector3(-stad.outer_x, 0.0, stad.outer_z),
		Vector3(stad.outer_x, 0.0, stad.outer_z),
	]
	var outside := false
	for corner in corners:
		var sp := cam.unproject_position(corner)
		if sp.x < 0.0 or sp.x > float(vp_size.x) or sp.y < 0.0 or sp.y > float(vp_size.y):
			outside = true
			print("CORNER OUT %s -> %s" % [corner, sp])
	print("CORNERS_OUT=%s" % outside)
	ok = ok and not outside
	var img: Image
	if DisplayServer.get_name() != "headless":
		img = root.get_texture().get_image()
	if img != null and img.get_width() > 0 and img.get_height() > 0:
		var path := "D:/PROJECTS/BEYBLADEX/beebladex/proportions.png"
		var err := img.save_png(path)
		print("SCREENSHOT %s err=%s size=%sx%s" % [path, err, img.get_width(), img.get_height()])
	else:
		print("NO SCREENSHOT (headless)")
	print("PROPORTIONS TEST: %s" % ["PASS", "FAIL"][0 if ok else 1])
	quit(0 if ok else 1)
	return false

func _aabb(node: Node) -> AABB:
	var found := false
	var result := AABB()
	if node is MeshInstance3D:
		var mi := node as MeshInstance3D
		result = mi.transform * mi.get_aabb()
		found = true
	for c in node.get_children():
		# R8: el SpinRing es un FX de velocidad, no la pala: no cuenta para
		# medir el diametro real del bey. R22: el PlayerMarker (aro + etiqueta
		# de jugador) y la R23 aura tampoco son parte de la peonza.
		# R41: el desenfoque de giro, la sombra de contacto, el polvo y las
		# chispas tambien son FX y no parte del cuerpo de la peonza.
		if c.name == "SpinRing" or c.name == "PlayerMarker" or str(c.name).begins_with("Aura") 				or c.name == "SpinBlur" or c.name == "ContactShadow" 				or c.name == "LandDust" or c.name == "ImpactSparks":
			continue
		var ca := _aabb(c)
		if ca.size != Vector3.ZERO:
			if c is Node3D:
				ca = (c as Node3D).transform * ca
			if not found:
				result = ca
				found = true
			else:
				result = result.merge(ca)
	return result
