extends SceneTree
## R36: miniatura de una blade a partir de su modelo guardado (.scn/.glb).
## Uso: godot --path beebladex --fixed-fps 60 --script res://tools/gen_blade_thumb_one.gd

var vp: SubViewport
var frame := 0
var done := false

func _initialize() -> void:
	vp = SubViewport.new()
	vp.size = Vector2i(256, 256)
	vp.transparent_bg = true
	vp.own_world_3d = true
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(vp)
	var env := WorldEnvironment.new()
	var e := Environment.new()
	e.background_mode = Environment.BG_CLEAR_COLOR
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = Color(0.72, 0.78, 0.88)
	e.ambient_light_energy = 1.4
	env.environment = e
	vp.add_child(env)
	var cam := Camera3D.new()
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	cam.size = 2.1
	cam.position = Vector3(2.0, 2.4, 2.0)
	cam.look_at_from_position(cam.position, Vector3(0.0, 0.08, 0.0))
	vp.add_child(cam)
	var key := DirectionalLight3D.new()
	key.rotation_degrees = Vector3(-50.0, -35.0, 0.0)
	key.light_energy = 2.0
	vp.add_child(key)
	var fill := DirectionalLight3D.new()
	fill.rotation_degrees = Vector3(-20.0, 145.0, 0.0)
	fill.light_color = Color(0.75, 0.85, 1.0)
	fill.light_energy = 1.0
	vp.add_child(fill)
	var model: Node3D = load("res://assets/models/phoenix_wing.scn").instantiate() as Node3D
	vp.add_child(model)

func _process(_d: float) -> bool:
	if done:
		return true
	frame += 1
	if frame == 12:
		var img := vp.get_texture().get_image()
		var err := img.save_png("res://ui/blades/phoenix_wing.png")
		print("THUMB phoenix_wing: ", "OK" if err == OK else str(err))
		done = true
		quit(0)
		return true
	return false
