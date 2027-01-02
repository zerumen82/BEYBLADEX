extends SceneTree
## R39: registro de récords persistentes.
## 1) BattleRecords: anotar rondas, rachas, ranking y guardar/cargar el JSON.
## 2) Integración en main: al decidirse una ronda se anota y se guarda.

var ok := true
var main: Node
var f := 0
var rec: BattleRecords

func chk(cond: bool, tag: String) -> void:
	if not cond:
		ok = false
		print("  CHECK FAIL: ", tag)

func _process(_d: float) -> bool:
	if rec == null:
		var p := "user://_records_test.json"
		if FileAccess.file_exists(p):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(p))
		rec = BattleRecords.new(p)
		chk(rec.load_records() == false, "R_EMPTY_LOAD")
		chk(rec.battles == 0, "R_EMPTY_BATTLES")
		rec.record_round("Sol Eclipse", "Tigre", "P1")
		rec.record_round("Sol Eclipse", "Tigre", "P1")
		rec.record_round("Tigre", "Sol Eclipse", "P2")
		chk(rec.battles == 3, "R_BATTLES")
		chk(rec.p1_wins == 2 and rec.p2_wins == 1, "R_SIDES")
		chk(rec.wins_of("Sol Eclipse") == 2, "R_WINS")
		chk(rec.battles_of("Sol Eclipse") == 3, "R_PLAYED")
		chk(rec.best_streak_of("Sol Eclipse") == 2, "R_BEST_STREAK")
		chk(rec.blade_tag("Sol Eclipse") == "2V/3", "R_TAG")
		chk(rec.blade_tag("Nadie") == "", "R_TAG_EMPTY")
		var rank := rec.ranking(3)
		chk(rank.size() == 2 and str(rank[0]["name"]) == "Sol Eclipse", "R_RANKING")
		chk(str(rec.summary_lines(2)[0]).contains("3 rondas"), "R_SUMMARY")
		chk(rec.save_records(), "R_SAVE")
		# recargar en una instancia nueva
		var rec2 := BattleRecords.new("user://_records_test.json")
		chk(rec2.load_records(), "R_RELOAD")
		chk(rec2.battles == 3 and rec2.wins_of("Sol Eclipse") == 2, "R_RELOAD_DATA")
		chk(rec2.best_streak_of("Sol Eclipse") == 2, "R_RELOAD_STREAK")
		DirAccess.remove_absolute(ProjectSettings.globalize_path("user://_records_test.json"))
		# archivo corrupto -> no explota y deja todo a cero
		var bad := "user://_records_bad.json"
		var fh := FileAccess.open(bad, FileAccess.WRITE)
		fh.store_string("no soy json")
		fh.close()
		var rec3 := BattleRecords.new(bad)
		chk(rec3.load_records() == false and rec3.battles == 0, "R_BAD_FILE")
		DirAccess.remove_absolute(ProjectSettings.globalize_path(bad))
		# integración con main
		seed(1234)
		root.size = Vector2i(1280, 720)
		main = load("res://scenes/main.tscn").instantiate()
		root.add_child(main)
		return false
	f += 1
	if f == 2:
		chk(main.records != null, "R_MAIN_RECORDS")
		chk(main.records.path == BattleRecords.DEFAULT_PATH, "R_MAIN_PATH")
		main.records.blades.clear()
		main.records.battles = 0
		main.records.p1_wins = 0
		main.records.p2_wins = 0
		var before: int = main.records.battles
		main._record_round("P1")
		chk(main.records.battles == before + 1, "R_MAIN_COUNT")
		var p1_name := str(main.models[main.p1_select.selected].get("name", ""))
		chk(main.records.wins_of(p1_name) >= 1, "R_MAIN_BLADE")
		chk(FileAccess.file_exists(main.records.path), "R_MAIN_SAVED")
		# la ficha de la blade muestra el récord
		var line: String = main._blade_line(main.models[main.p1_select.selected], "P1")
		chk(line.contains("Récord"), "R_LINE_TAG")
		# el panel «Acerca de» incluye la línea de récords
		var txt := ""
		for l in main._about_lines():
			txt += str(l) + "\n"
		chk(txt.contains("Récords"), "R_ABOUT_LINE")
		# limpiar el archivo real del jugador para no dejar basura del test
		DirAccess.remove_absolute(ProjectSettings.globalize_path(main.records.path))
		print("RECORDS TEST: ", "PASS" if ok else "FAIL")
		quit(1 if not ok else 0)
		return true
	return false
