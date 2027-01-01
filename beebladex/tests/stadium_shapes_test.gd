extends SceneTree
## Regresión de formas de estadio (R18/R19): los 8 estadios procedurales
## construyen geometría coherente (frontera, muro, huella, spawn) y cada tema
## trae sus rasgos físicos.

const StadiumDefs = preload("res://scripts/stadium.gd")

var ok := true
var index := 0
var inst: Node = null
var frames := 0

func _process(_delta: float) -> bool:
	if inst == null:
		if index >= StadiumDefs.THEMES.size():
			_finish()
			return true
		seed(1234)
		inst = load("res://scenes/stadium.tscn").instantiate()
		inst.theme = index
		root.add_child(inst)
		frames = 0
		return false
	frames += 1
	if frames < 2:
		return false

	var t: Dictionary = StadiumDefs.THEMES[index]
	var tag := str(t["name"])
	ok = ok and tag != ""
	ok = ok and t.has("trait") and t.has("desc")
	ok = ok and t.has("grip") and t.has("wear") and t.has("dash") and t.has("bounce")
	ok = ok and inst.shape_kind == str(t["shape"])
	ok = ok and str(inst.get_theme()["name"]) == tag
	if str(t["shape"]) in ["star", "cross", "pentagon", "hexagon", "triangle"]:
		# R25: formas con lobulos (estrella de 5 picos, cruz de 4 brazos): el
		# perfil no vale battle_x en los ejes; se mide el maximo y un valle.
		var rmax := 0.0
		var rmin := 99.0
		for k in 96:
			var rr: float = float(inst.boundary_radius(float(k) / 96.0 * TAU))
			rmax = maxf(rmax, rr)
			rmin = minf(rmin, rr)
		var tgt := maxf(float(t["battle_x"]), float(t["battle_z"])) * GameConfig.ARENA_SCALE
		# Poligonos: el apotema es battle_x (radio en theta = 0) y el vertice
		# queda hasta 1,45 veces mas lejos. Lobulos (estrella/cruz): el maximo
		# es battle_x y hay valles claros.
		ok = ok and absf(float(inst.boundary_radius(0.0)) - tgt) < 0.03
		if str(t["shape"]) in ["star", "cross"]:
			ok = ok and absf(rmax - tgt) < 0.03 and rmin < rmax * 0.88
		else:
			ok = ok and rmax <= tgt * 1.45 and rmin > 0.9 * tgt
	else:
		ok = ok and absf(float(inst.boundary_radius(0.0)) - float(t["battle_x"]) * GameConfig.ARENA_SCALE) < 0.02
		ok = ok and absf(float(inst.boundary_radius(PI * 0.5)) - float(t["battle_z"]) * GameConfig.ARENA_SCALE) < 0.02
	for k in 16:
		var a := float(k) / 16.0 * TAU
		var br: float = float(inst.boundary_radius(a))
		ok = ok and br > 1.0 and br < 10.0
		ok = ok and absf(inst.wall_center_radius(a) - (br + inst.wall_thickness * 0.5)) < 0.001
		var previous := 0.0
		for n in range(1, 33):
			var h: float = inst.floor_height(br * n / 32.0, cos(a), sin(a))
			ok = ok and h > previous
			previous = h
	var fp := sqrt(float(t["outer_x"]) * float(t["outer_x"]) + float(t["outer_z"]) * float(t["outer_z"])) * GameConfig.ARENA_SCALE
	ok = ok and absf(float(inst.footprint_radius()) - fp) < 0.001
	var sz: float = float(inst.launch_spawn_z())
	ok = ok and sz >= 0.8 and sz < inst.boundary_radius(PI * 0.5)
	ok = ok and inst.get_zone_at(0.0, 0.0) == 0
	ok = ok and float(t["grip"]) > 0.9 and float(t["grip"]) < 1.3
	ok = ok and float(t["bounce"]) > 0.7 and float(t["bounce"]) < 1.2
	print("stadium %d (%s): shape=%s boundary(x=%.2f,z=%.2f) footprint=%.2f spawn_z=%.2f" % [
		index, tag, inst.shape_kind, inst.boundary_radius(0.0), inst.boundary_radius(PI * 0.5),
		inst.footprint_radius(), sz
	])
	inst.queue_free()
	inst = null
	index += 1
	return false

func _finish() -> void:
	var grips: Array = []
	for th in StadiumDefs.THEMES:
		var g := float(th["grip"])
		if not grips.has(g):
			grips.append(g)
	ok = ok and grips.size() >= 4
	ok = ok and bool(StadiumDefs.THEMES[0]["official"])
	print("STADIUM SHAPES TEST: %s (%d estadios, %d agarres distintos)" % ["PASS" if ok else "FAIL", StadiumDefs.THEMES.size(), grips.size()])
	quit(0 if ok else 1)
