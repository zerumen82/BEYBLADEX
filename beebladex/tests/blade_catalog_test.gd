extends SceneTree
## R33: coherencia del catalogo de blades (16, todas con modelo GLB real).
## Cada modelo tiene que tener miniatura real, bit valido, truco valido y un
## archivo de malla que exista de verdad. Ya no hay blades inventadas por
## codigo: todo lo que se juega existe como modelo.

const Bey = preload("res://scripts/beyblade.gd")
const TRICKS := ["smash", "guard", "drain", "dash", "ghost"]

func _initialize() -> void:
	var ok := true
	var main: Node = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	var models: Array = main.models
	print("  blades=", models.size())
	ok = ok and models.size() >= 17
	var names := {}
	var seen_bits := {}
	var trick_count := {}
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
		var thumb := str(m.get("thumb", ""))
		if thumb == "" or not ResourceLoader.exists(thumb):
			print("  FAIL miniatura ", tag, " -> ", thumb)
			ok = false
		var path := str(m.get("path", ""))
		if path.begins_with("proc://") or path == "" or not ResourceLoader.exists(path):
			print("  FAIL modelo inexistente ", tag, " -> ", path)
			ok = false
		var mass := float(m.get("mass_g", 0.0))
		if mass < 32.0 or mass > 70.0:
			print("  FAIL masa ", tag, " -> ", mass)
			ok = false
		var luck := int(m.get("luck", 0))
		if luck < 30 or luck > 80:
			print("  FAIL luck ", tag, " -> ", luck)
			ok = false
		for k in ["pro", "con"]:
			var txt := str(m.get(k, ""))
			if txt.length() < 8 or txt.length() > 96:
				print("  FAIL texto ", tag, " ", k, " (", txt.length(), ")")
				ok = false
	print("  bits=", seen_bits.keys(), " trucos=", trick_count)
	ok = ok and seen_bits.size() >= 6
	ok = ok and trick_count.size() == TRICKS.size()
	for tk in TRICKS:
		ok = ok and int(trick_count.get(tk, 0)) >= 1
	print("BLADE CATALOG TEST: %s (%d blades)" % ["PASS" if ok else "FAIL", models.size()])
	quit(0 if ok else 1)
