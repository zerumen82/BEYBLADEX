extends SceneTree
## Regresión del Estadio Hyperion 95 (R23): octavo tema, forma elipse grande,
## huella 95×92 conceptual, base elevada, anillo de aceleración, 12 LEDs y
## que sea el estadio por defecto del menú.

const StadiumDefs = preload("res://scripts/stadium.gd")

var inst: Node
var main: Node
var f := 0
var ok := true

func chk(cond: bool, tag: String) -> void:
	if not cond:
		ok = false
		print("  CHECK FAIL: ", tag)

func _process(_delta: float) -> bool:
	if f == 0:
		seed(1234)
		inst = load("res://scenes/stadium.tscn").instantiate()
		inst.theme = 7
		root.add_child(inst)
		f = 1
		return false
	f += 1
	if f == 2:
		var t: Dictionary = StadiumDefs.THEMES[7]
		chk(StadiumDefs.THEMES.size() == 15, "H_COUNT")
		chk(inst.shape_kind == str(t["shape"]), "H_SHAPE")
		chk(inst.is_hyperion, "H_FLAG")
		chk(absf(float(inst.boundary_radius(0.0)) - float(t["battle_x"]) * GameConfig.ARENA_SCALE) < 0.02, "H_X")
		chk(absf(float(inst.boundary_radius(PI * 0.5)) - float(t["battle_z"]) * GameConfig.ARENA_SCALE) < 0.02, "H_Z")
		var fp := sqrt(float(t["outer_x"]) * float(t["outer_x"]) + float(t["outer_z"]) * float(t["outer_z"])) * GameConfig.ARENA_SCALE
		chk(absf(float(inst.footprint_radius()) - fp) < 0.001, "H_FOOTPRINT")
		chk(inst.launch_spawn_z() < inst.boundary_radius(PI * 0.5), "H_SPAWN")
		chk(inst.get_node_or_null("HyperionBase") != null, "H_BASE")
		chk(inst.get_node_or_null("HyperionTrim") != null, "H_TRIM")
		chk(inst.get_node_or_null("HyperionAccelRing") != null, "H_RING")
		var leds := 0
		for c in inst.get_children():
			if str(c.name).begins_with("HyperionLED_"):
				leds += 1
		chk(leds == 12, "H_LEDS")
		chk(float(t["grip"]) > 0.9 and float(t["grip"]) < 1.3, "H_GRIP")
		chk(float(t["bounce"]) > 0.7 and float(t["bounce"]) < 1.2, "H_BOUNCE")
		inst.queue_free()
		inst = null
	if f == 4:
		seed(1234)
		root.size = Vector2i(1280, 720)
		main = load("res://scenes/main.tscn").instantiate()
		root.add_child(main)
		return false
	if f == 6:
		chk(main.stadium_select != null and int(main.stadium_select.selected) == 7, "H_DEFAULT_SELECT")
		chk(main.stadium_node != null and "Hyperion" in str(main.stadium_node.get_theme()["name"]), "H_DEFAULT_THEME")
		print("  stadium=", main.stadium_node.get_theme()["name"], " footprint=", snappedf(float(main.stadium_node.footprint_radius()), 0.01))
	if f == 8:
		print("STADIUM HYPERION TEST: ", "PASS" if ok else "FAIL")
		quit(1 if not ok else 0)
		return true
	return false
