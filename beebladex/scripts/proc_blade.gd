extends RefCounted
## Generador de modelos 3D procedurales para blades inventadas (R21).
## Sin GLB: la malla se construye en código (alas en aspa, aro, chip, trinquete
## y bit). El resultado se pasa por el mismo camino que un GLB: beyblade.gd lo
## escala y lo centra sobre su collider.

## R26: tabla de estilos; cada blade inventada cambia lobulos, giro, colores,
## dientes del trinquete y tipo de punta.
const STYLES := {
	"nova_lynx": {"lobes": 4, "twist": 0.40, "teeth": 10, "bit": "ball",
		"steel": Color(0.90, 0.95, 1.0), "dark": Color(0.46, 0.55, 0.68),
		"glow": Color(0.10, 0.48, 0.58), "glow_e": Color(0.20, 0.92, 1.0),
		"gold": Color(1.0, 0.80, 0.28), "gold_e": Color(1.0, 0.62, 0.16)},
	"tigre_solar": {"lobes": 3, "twist": 0.22, "teeth": 8, "bit": "flat",
		"steel": Color(1.0, 0.86, 0.42), "dark": Color(0.72, 0.48, 0.16),
		"glow": Color(0.86, 0.44, 0.06), "glow_e": Color(1.0, 0.72, 0.18),
		"gold": Color(1.0, 0.86, 0.36), "gold_e": Color(1.0, 0.60, 0.10)},
	"grifo_alado": {"lobes": 5, "twist": 0.52, "teeth": 11, "bit": "taper",
		"steel": Color(0.88, 0.92, 0.98), "dark": Color(0.34, 0.44, 0.62),
		"glow": Color(0.22, 0.32, 0.86), "glow_e": Color(0.42, 0.58, 1.0),
		"gold": Color(1.0, 0.82, 0.34), "gold_e": Color(1.0, 0.66, 0.18)},
	"tiburon_abisal": {"lobes": 4, "twist": 0.70, "teeth": 9, "bit": "needle",
		"steel": Color(0.56, 0.74, 0.86), "dark": Color(0.16, 0.34, 0.48),
		"glow": Color(0.06, 0.56, 0.66), "glow_e": Color(0.24, 0.96, 1.0),
		"gold": Color(0.72, 0.94, 1.0), "gold_e": Color(0.24, 0.80, 1.0)},
	"escorpion_rojo": {"lobes": 2, "twist": 0.14, "teeth": 6, "bit": "needle",
		"steel": Color(0.92, 0.42, 0.34), "dark": Color(0.46, 0.10, 0.10),
		"glow": Color(0.86, 0.14, 0.08), "glow_e": Color(1.0, 0.26, 0.10),
		"gold": Color(1.0, 0.62, 0.22), "gold_e": Color(1.0, 0.36, 0.08)},
	"fenix_carmesi": {"lobes": 6, "twist": 0.80, "teeth": 12, "bit": "taper",
		"steel": Color(1.0, 0.88, 0.72), "dark": Color(0.66, 0.20, 0.12),
		"glow": Color(0.90, 0.30, 0.10), "glow_e": Color(1.0, 0.54, 0.16),
		"gold": Color(1.0, 0.86, 0.40), "gold_e": Color(1.0, 0.66, 0.14)},
	"dragon_hielo": {"lobes": 5, "twist": 0.34, "teeth": 13, "bit": "ball",
		"steel": Color(0.78, 0.94, 1.0), "dark": Color(0.22, 0.42, 0.58),
		"glow": Color(0.36, 0.74, 0.90), "glow_e": Color(0.56, 0.94, 1.0),
		"gold": Color(0.86, 0.96, 1.0), "gold_e": Color(0.40, 0.86, 1.0)},
	"furia_cosmica": {"lobes": 8, "twist": 0.60, "teeth": 14, "bit": "flat",
		"steel": Color(0.80, 0.72, 0.98), "dark": Color(0.28, 0.14, 0.48),
		"glow": Color(0.42, 0.18, 0.86), "glow_e": Color(0.82, 0.42, 1.0),
		"gold": Color(0.98, 0.84, 0.42), "gold_e": Color(1.0, 0.64, 0.24)},
}

static func kinds() -> Array:
	return STYLES.keys()

static func build(kind: String) -> Node3D:
	if STYLES.has(kind):
		return _build_styled(kind, STYLES[kind])
	return null

static func _mat(albedo: Color, metallic: float, roughness: float, emission: Color = Color(0, 0, 0, 0), energy: float = 0.0) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = albedo
	m.metallic = metallic
	m.roughness = roughness
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	if energy > 0.0:
		m.emission_enabled = true
		m.emission = emission
		m.emission_energy_multiplier = energy
	return m

## Polígono de ala: `lobes` lóbulos (4 = aspa) con giro suave.
static func _wing_polygon(lobes: int, r_in: float, r_out: float, twist: float, steps: int = 96) -> PackedVector2Array:
	var pts := PackedVector2Array()
	for i in steps:
		var a := TAU * float(i) / float(steps)
		var lobe: float = pow(absf(cos(float(lobes) * 0.5 * (a + twist))), 2.4)
		var r: float = r_in + (r_out - r_in) * lobe
		pts.append(Vector2(cos(a) * r, sin(a) * r))
	return pts

static func _circle_polygon(radius: float, steps: int = 40) -> PackedVector2Array:
	var pts := PackedVector2Array()
	for i in steps:
		var a := TAU * float(i) / float(steps)
		pts.append(Vector2(cos(a) * radius, sin(a) * radius))
	return pts

## Prisma a partir de un polígono 2D (x, z). Normales explícitas para que la
## luz no dependa del sentido de las caras (el material no hace culling).
static func _prism(poly: PackedVector2Array, y_bottom: float, y_top: float, mat: Material, mesh_name: String) -> MeshInstance3D:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var tril := Geometry2D.triangulate_polygon(poly)
	var up := Vector3.UP
	var down := Vector3.DOWN
	for i in range(0, tril.size(), 3):
		var a: Vector2 = poly[tril[i]]
		var b: Vector2 = poly[tril[i + 1]]
		var c: Vector2 = poly[tril[i + 2]]
		# Tapa superior (normal hacia arriba) y tapa inferior (hacia abajo).
		for v in [[a, c, b, up], [a, b, c, down]]:
			for p in [v[0], v[1], v[2]]:
				st.set_normal(v[3])
				st.add_vertex(Vector3(p.x, y_top if v[3].y > 0.0 else y_bottom, p.y))
	var n := poly.size()
	for i in n:
		var p := poly[i]
		var q := poly[(i + 1) % n]
		var edge := q - p
		var n2 := Vector2(edge.y, -edge.x)
		if n2.length() < 0.0001:
			continue
		n2 = n2.normalized()
		if n2.dot((p + q) * 0.5) < 0.0:
			n2 = -n2
		var side_n := Vector3(n2.x, 0.0, n2.y)
		var A := Vector3(p.x, y_bottom, p.y)
		var B := Vector3(q.x, y_bottom, q.y)
		var C := Vector3(q.x, y_top, q.y)
		var D := Vector3(p.x, y_top, p.y)
		for v in [A, B, C, A, C, D]:
			st.set_normal(side_n)
			st.add_vertex(v)
	var mi := MeshInstance3D.new()
	mi.name = mesh_name
	mi.mesh = st.commit()
	mi.material_override = mat
	return mi

static func _build_styled(kind: String, cfg: Dictionary) -> Node3D:
	var root := Node3D.new()
	root.name = "%sModel" % kind.to_pascal_case()
	var lobes: int = int(cfg.get("lobes", 4))
	var twist: float = float(cfg.get("twist", 0.40))
	var teeth: int = int(cfg.get("teeth", 10))
	var steel := _mat(cfg["steel"], 0.28, 0.26)
	var steel_dark := _mat(cfg["dark"], 0.28, 0.32)
	var glow := _mat(cfg["glow"], 0.30, 0.30, cfg["glow_e"], 2.4)
	var gold := _mat(cfg["gold"], 0.35, 0.26, cfg["gold_e"], 0.9)
	var ratchet := _mat(Color(0.24, 0.27, 0.33), 0.30, 0.42)
	var bit := _mat(Color(0.90, 0.92, 0.96), 0.30, 0.28)

	# Aro de energía (debajo de las alas, asoma entre los lóbulos).
	root.add_child(_prism(_circle_polygon(0.72, 48), 0.045, 0.115, glow, "EnergyRing"))
	# Alas bajas en aspa (lobulos con giro) y capa alta más clara.
	root.add_child(_prism(_wing_polygon(lobes, 0.54, 1.0, twist), 0.10, 0.235, steel_dark, "Wings"))
	root.add_child(_prism(_wing_polygon(lobes, 0.46, 0.84, twist + 0.26), 0.215, 0.300, steel, "WingsUpper"))
	# Placa central metálica.
	root.add_child(_prism(_circle_polygon(0.46, 40), 0.26, 0.330, steel_dark, "CorePlate"))
	# Chip dorado con marca.
	root.add_child(_prism(_circle_polygon(0.30, 32), 0.315, 0.368, gold, "GoldChip"))
	var mark := _prism(_wing_polygon(maxi(lobes, 3), 0.10, 0.26, 0.0, 48), 0.362, 0.386, gold, "ChipMark")
	root.add_child(mark)
	# Corona / trinquete con dientes.
	var base := _prism(_circle_polygon(0.52, 36), 0.0, 0.09, ratchet, "RatchetBase")
	root.add_child(base)
	for i in teeth:
		var a := TAU * float(i) / float(teeth)
		var tooth := MeshInstance3D.new()
		tooth.name = "Tooth%d" % i
		var box := BoxMesh.new()
		box.size = Vector3(0.10, 0.07, 0.16)
		tooth.mesh = box
		tooth.material_override = ratchet
		tooth.position = Vector3(cos(a) * 0.48, 0.03, sin(a) * 0.48)
		tooth.rotation.y = -a
		root.add_child(tooth)
	# Punta: bola (B), aguja (N), tronco (T) o plana (F).
	var bit_kind: String = str(cfg.get("bit", "ball"))
	var neck := MeshInstance3D.new()
	neck.name = "BitNeck"
	var ncyl := CylinderMesh.new()
	ncyl.top_radius = 0.17
	ncyl.bottom_radius = 0.10
	ncyl.height = 0.10
	ncyl.radial_segments = 24
	neck.mesh = ncyl
	neck.material_override = bit
	neck.position = Vector3(0.0, -0.03, 0.0)
	root.add_child(neck)
	if bit_kind == "ball":
		var ball := MeshInstance3D.new()
		ball.name = "BitBall"
		var sph := SphereMesh.new()
		sph.radius = 0.11
		sph.height = 0.22
		sph.radial_segments = 24
		sph.rings = 12
		ball.mesh = sph
		ball.material_override = bit
		ball.position = Vector3(0.0, -0.12, 0.0)
		root.add_child(ball)
	else:
		var tip := MeshInstance3D.new()
		tip.name = "BitTip"
		var cyl := CylinderMesh.new()
		match bit_kind:
			"needle":
				cyl.top_radius = 0.13
				cyl.bottom_radius = 0.03
				cyl.height = 0.26
			"taper":
				cyl.top_radius = 0.14
				cyl.bottom_radius = 0.07
				cyl.height = 0.16
			_:
				cyl.top_radius = 0.16
				cyl.bottom_radius = 0.15
				cyl.height = 0.09
		cyl.radial_segments = 20
		tip.mesh = cyl
		tip.material_override = bit
		tip.position = Vector3(0.0, -0.09, 0.0)
		root.add_child(tip)
	return root
