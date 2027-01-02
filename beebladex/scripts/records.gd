extends RefCounted
class_name BattleRecords
## R39: registro de combates del jugador, guardado en user://records.json.
##
## Guarda por blade: victorias, combates jugados, racha actual y mejor racha.
## Y en global: rondas jugadas y ganadas por P1 / P2.
## El archivo vive en user:// (= %APPDATA%/Godot/app_userdata/<proyecto>/ en
## Windows) y se escribe en cada ronda decidida, así que sobrevive entre
## sesiones y entre versiones del juego.

const DEFAULT_PATH := "user://records.json"
const VERSION := 1

var path: String = DEFAULT_PATH
var battles: int = 0
var p1_wins: int = 0
var p2_wins: int = 0
## nombre de blade -> {"wins": int, "battles": int, "streak": int, "best": int}
var blades: Dictionary = {}

func _init(file_path: String = DEFAULT_PATH) -> void:
	path = file_path

## Carga el archivo (si no existe o está roto, deja los valores a cero).
func load_records() -> bool:
	blades.clear()
	battles = 0
	p1_wins = 0
	p2_wins = 0
	if not FileAccess.file_exists(path):
		return false
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null:
		return false
	var raw := f.get_as_text()
	f.close()
	var json := JSON.new()
	if json.parse(raw) != OK:
		return false
	var parsed = json.data
	if typeof(parsed) != TYPE_DICTIONARY:
		return false
	var d: Dictionary = parsed
	battles = int(d.get("battles", 0))
	p1_wins = int(d.get("p1_wins", 0))
	p2_wins = int(d.get("p2_wins", 0))
	var tb = d.get("blades", {})
	if typeof(tb) == TYPE_DICTIONARY:
		for key in (tb as Dictionary).keys():
			var e = (tb as Dictionary)[key]
			if typeof(e) != TYPE_DICTIONARY:
				continue
			blades[str(key)] = {
				"wins": int((e as Dictionary).get("wins", 0)),
				"battles": int((e as Dictionary).get("battles", 0)),
				"streak": int((e as Dictionary).get("streak", 0)),
				"best": int((e as Dictionary).get("best", 0)),
			}
	return true

## Escribe el archivo en disco.
func save_records() -> bool:
	var d := {
		"version": VERSION,
		"battles": battles,
		"p1_wins": p1_wins,
		"p2_wins": p2_wins,
		"blades": blades,
	}
	var f := FileAccess.open(path, FileAccess.WRITE)
	if f == null:
		return false
	f.store_string(JSON.stringify(d, "\t"))
	f.close()
	return true

func _entry(name: String) -> Dictionary:
	if not blades.has(name):
		blades[name] = {"wins": 0, "battles": 0, "streak": 0, "best": 0}
	return blades[name]

## Anota una ronda decidida. `side` es "P1" o "P2".
func record_round(winner_blade: String, loser_blade: String, side: String) -> void:
	battles += 1
	if side == "P1":
		p1_wins += 1
	elif side == "P2":
		p2_wins += 1
	if winner_blade != "":
		var w := _entry(winner_blade)
		w["wins"] = int(w["wins"]) + 1
		w["battles"] = int(w["battles"]) + 1
		w["streak"] = int(w["streak"]) + 1
		w["best"] = maxi(int(w["best"]), int(w["streak"]))
	if loser_blade != "" and loser_blade != winner_blade:
		var l := _entry(loser_blade)
		l["battles"] = int(l["battles"]) + 1
		l["streak"] = 0

func wins_of(name: String) -> int:
	return int(blades.get(name, {}).get("wins", 0))

func battles_of(name: String) -> int:
	return int(blades.get(name, {}).get("battles", 0))

func best_streak_of(name: String) -> int:
	return int(blades.get(name, {}).get("best", 0))

## "4V/6" -> texto corto para la ficha de la blade (vacío si no hay datos).
func blade_tag(name: String) -> String:
	var b := battles_of(name)
	if b <= 0:
		return ""
	return "%dV/%d" % [wins_of(name), b]

## Lista de blades ordenadas por victorias (para el panel de récords).
func ranking(limit: int = 3) -> Array:
	var arr: Array = []
	for key in blades.keys():
		var e: Dictionary = blades[key]
		if int(e.get("battles", 0)) <= 0:
			continue
		arr.append({"name": key, "wins": int(e["wins"]), "battles": int(e["battles"]), "best": int(e["best"])})
	arr.sort_custom(func(a, b):
		if a["wins"] != b["wins"]:
			return a["wins"] > b["wins"]
		return a["battles"] > b["battles"])
	if limit > 0 and arr.size() > limit:
		arr.resize(limit)
	return arr

## Líneas de récords para el panel «Acerca de».
func summary_lines(limit: int = 2) -> Array:
	if battles <= 0:
		return ["Récords: aún no hay rondas jugadas"]
	var lines: Array = ["Récords: %d rondas · P1 %d - P2 %d" % [battles, p1_wins, p2_wins]]
	for i in ranking(limit).size():
		var r: Dictionary = ranking(limit)[i]
		lines.append("%d. %s — %dV/%d (mejor racha %d)" % [i + 1, str(r["name"]), int(r["wins"]), int(r["battles"]), int(r["best"])])
	return lines

func reset() -> void:
	battles = 0
	p1_wins = 0
	p2_wins = 0
	blades.clear()
