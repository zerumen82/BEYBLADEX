extends SceneTree
## R26: miniaturas de las blades procedurales (vista 3/4 en SubViewport).
## Uso:
##   godot --path beebladex --fixed-fps 60 --script res://tools/gen_blade_thumbs.gd

const Proc = preload("res://scripts/proc_blade.gd")
const OUT_DIR := "res://ui/blades"

var kinds := []
var idx := 0
var vp: SubViewport
var frame := 0
var warmup := 0

func _initialize() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT_DIR))
	kinds = Proc.kinds()
	vp = SubViewport.new()
	vp.size = Vector2i(160, 160)
	vp.transparent_bg = true
	vp.own_world_3d = true
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(vp)
	var cam := Camera3D.new()
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	cam.size = 2.5
	cam.position = Vector3(2.0, 2.4, 2.0)
	cam.look_at_from_position(cam.position, Vector3(0.0, 0.08, 0.0))
	vp.add_child(cam)
	var key := DirectionalLight3D.new()
	key.rotation_degrees = Vector3(-50.0, -35.0, 0.0)
	key.light_energy = 1.25
	vp.add_child(key)
	var fill := DirectionalLight3D.new()
	fill.rotation_degrees = Vector3(-20.0, 145.0, 0.0)
	fill.light_color = Color(0.75, 0.85, 1.0)
	fill.light_energy = 0.6
	vp.add_child(fill)
	print("BLADE THUMBS: %d blades -> %s" % [kinds.size(), OUT_DIR])

func _process(_delta: float) -> bool:
	if idx >= kinds.size():
		return true
	if vp.get_child_count() == 3:
		var model := Proc.build(kinds[idx])
		if model == null:
			print("  SKIP ", kinds[idx])
			idx += 1
			return false
		vp.add_child(model)
		frame = 0
		warmup += 1
		return false
	frame += 1
	if frame < 6:
		return false
	var img := vp.get_texture().get_image()
	if img == null or img.get_width() == 0:
		print("  FAIL ", kinds[idx])
	else:
		img.save_png("%s/%s.png" % [OUT_DIR, kinds[idx]])
		print("  OK ", kinds[idx])
	var last := vp.get_child(vp.get_child_count() - 1)
	last.queue_free()
	idx += 1
	return false
