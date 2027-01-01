extends SceneTree
## R26: coherencia del catalogo de blades (24). Cada modelo tiene que tener
## miniatura real, bit valido, truco valido, textos cortos y, si es procedural,
## una malla generada en codigo.

const ProcBlade = preload("res://scripts/proc_blade.gd")
const Bey = preload("res://scripts/beyblade.gd")
const TRICKS := ["smash", "guard", "drain", "dash", "ghost"]
const MAX_TEXT := 64

func _initialize() -> void:
	var ok := true
	var main: Node = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	var models: Array = main.models
	print("  blades=", models.size())
	ok = ok and models.size() >= 24
	var names := {}
	var seen_bits := {}
	var trick_count := {}
	var proc_count := 0
	for i in models.size():
		var m: Dictionary = models[i]
		var tag := "M[%d] %s" % [i, str(m.get("name", "?"))]
		var nm := str(m.get("name", ""))
		ok = ok and nm != "" and not names.has(nm)
		if names.has(nm):
			print("  FAIL nombre repetido ", nm)
		names[nm] = true
		var bit := str(m.get("bit", ""))
		if not Bey.BIT_CODES.has(bit):
			print("  FAIL bit desconocido ", tag, " -> ", bit)
			ok = false
		seen_bits[bit] = true
		var kind := str(m.get("trick_kind", ""))
		if kind not in TRICKS:
			print("  FAIL trick_kind ", tag, " -> ", kind)
			ok = false
		trick_count[kind] = int(trick_count.get(kind, 0)) + 1
		# Las 16 blades reales conservan sus masas y textos de catalogo
		# (32/37,4/53 g); las inventadas (proc://) si pasan el filtro estricto.
		var proc: bool = str(m.get("path", "")).begins_with("proc://")
		if proc:
			var ch := float(m.get("trick_chance", 0.0))
			if ch <= 0.0 or ch > 0.30:
				print("  FAIL trick_chance ", tag, " -> ", ch)
				ok = false
			var mass := float(m.get("mass_g", 0.0))
			if mass < 45.0 or mass > 55.0:
				print("  FAIL masa ", tag, " -> ", mass)
				ok = false
			var total := int(m.get("atk", 0)) + int(m.get("def", 0)) + int(m.get("sta", 0))
			if total < 110 or total > 150:
				print("  FAIL reparto de stats ", tag, " -> ", total)
				ok = false
			var luck := int(m.get("luck", 0))
			if luck < 30 or luck > 80:
				print("  FAIL luck ", tag, " -> ", luck)
				ok = false
			for k in ["pro", "con"]:
				var txt := str(m.get(k, ""))
				if txt.length() < 8 or txt.length() > MAX_TEXT:
					print("  FAIL texto ", tag, " ", k, " (", txt.length(), ")")
					ok = false
		var thumb := str(m.get("thumb", ""))
		if thumb == "" or not ResourceLoader.exists(thumb):
			print("  FAIL miniatura ", tag, " -> ", thumb)
			ok = false
		else:
			var tex: Texture2D = load(thumb)
			if tex == null or tex.get_width() < 64 or tex.get_height() < 64:
				print("  FAIL tamano de miniatura ", tag)
				ok = false
		var path := str(m.get("path", ""))
		if path.begins_with("proc://"):
			proc_count += 1
			var node: Node3D = ProcBlade.build(path.trim_prefix("proc://"))
			if node == null:
				print("  FAIL malla procedural ", tag, " -> ", path)
				ok = false
			else:
				if node.get_child_count() < 8:
					print("  FAIL malla pobre ", tag, " (", node.get_child_count(), " piezas)")
					ok = false
				node.free()
	print("  bits=", seen_bits.keys(), " trucos=", trick_count, " proc=", proc_count)
	ok = ok and proc_count >= 8
	ok = ok and seen_bits.size() >= 6
	ok = ok and trick_count.size() == TRICKS.size()
	for tk in TRICKS:
		ok = ok and int(trick_count.get(tk, 0)) >= 1
	print("BLADE CATALOG TEST: %s (%d blades, %d procedurales)" % ["PASS" if ok else "FAIL", models.size(), proc_count])
	quit(0 if ok else 1)
