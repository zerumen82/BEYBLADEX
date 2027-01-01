extends SceneTree
## R24: genera la miniatura de cada estadio (vista cenital ortografica real del
## estadio procedural) en ui/stadiums/st_<indice>.png.
##
## Uso (con ventana, el renderer dummy no sirve):
##   godot --path beebladex --script res://tools/gen_stadium_thumbs.gd

const StadiumDefs = preload("res://scripts/stadium.gd")
const OUT_DIR := "res://ui/stadiums/"
const SIZE := 160

var vp: SubViewport
var cam: Camera3D
var theme_index := -1
var stadium: Node3D
var frames := 0
var state := 0

func _initialize() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT_DIR))
	vp = SubViewport.new()
	vp.size = Vector2i(SIZE, SIZE)
	vp.transparent_bg = true
	vp.own_world_3d = true
	vp.msaa_3d = Viewport.MSAA_4X
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(vp)

	var env := WorldEnvironment.new()
	var e := Environment.new()
	e.background_mode = Environment.BG_COLOR
	e.background_color = Color(0, 0, 0, 0)
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = Color(0.75, 0.8, 0.95)
	e.ambient_light_energy = 0.75
	e.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.environment = e
	vp.add_child(env)

	var light := DirectionalLight3D.new()
	light.rotation_degrees = Vector3(-62.0, 34.0, 0.0)
	light.light_energy = 1.35
	vp.add_child(light)

	cam = Camera3D.new()
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	cam.rotation_degrees = Vector3(-90.0, 0.0, 0.0)
	cam.position = Vector3(0.0, 8.0, 0.0)
	cam.current = true
	vp.add_child(cam)

func _process(_delta: float) -> bool:
	frames += 1
	match state:
		0:
			_next_theme()
		1:
			if frames > 8:
				var img := vp.get_texture().get_image()
				var name := "%sst_%d.png" % [OUT_DIR, theme_index]
				var err := img.save_png(name)
				print("stadium thumb ", name, " -> ", err)
				stadium.queue_free()
				stadium = null
				_next_theme()
		2:
			print("stadium thumbs done")
			quit(0)
			return true
	return false

func _next_theme() -> void:
	theme_index += 1
	frames = 0
	if theme_index >= StadiumDefs.THEMES.size():
		state = 2
		return
	stadium = load("res://scenes/stadium.tscn").instantiate()
	stadium.theme = theme_index
	vp.add_child(stadium)
	# Encuadre: el cuadrado visible tapa la base completa (outer_x es el
	# semieje, no el radio de la huella: footprint_radius es la diagonal).
	var half: float = maxf(float(stadium.outer_x), float(stadium.outer_z))
	cam.size = half * 2.16
	state = 1
