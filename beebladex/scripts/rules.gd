class_name BeybladeRules
## Pure rules for a Beyblade X battle. The physics only reports finishes;
## this file decides points, ordering, draws and no-contact restarts.

const POINTS := {
	"SPIN": 1,
	"OVER": 2,
	"XTREEME": 3,
	"BURST": 2,
}

## Prototype rule: a bey that leaves without touching the opponent (own
## finish) gives the opponent 1 point.
const OWN_FINISH_POINTS := 1
const SIMULTANEOUS_EPS := 0.15

## Official type chart: attack beats stamina, stamina beats defense and
## defense beats attack. Balance (EQUILIBRIO) has no advantage either way.
const TYPE_BEATS := {
	"ATAQUE": "RESISTENCIA",
	"RESISTENCIA": "DEFENSA",
	"DEFENSA": "ATAQUE",
}
const TYPE_ADVANTAGE := 1.25
const TYPE_DISADVANTAGE := 0.80

static func type_multiplier(attacker: String, defender: String) -> float:
	if str(TYPE_BEATS.get(attacker, "")) == defender:
		return TYPE_ADVANTAGE
	if str(TYPE_BEATS.get(defender, "")) == attacker:
		return TYPE_DISADVANTAGE
	return 1.0

static func points_for(finish: String) -> int:
	return int(POINTS.get(finish, 0))

static func evaluate(p1: Dictionary, p2: Dictionary) -> Dictionary:
	var f1 := _active_finish(p1)
	var f2 := _active_finish(p2)

	if f1 == "" and f2 == "":
		return {"result": "CONTINUE", "winner": "", "finish": "", "points": 0}

	if f1 != "" and f2 != "":
		var t1 := float(p1.get("time", 0.0))
		var t2 := float(p2.get("time", 0.0))
		if absf(t1 - t2) <= SIMULTANEOUS_EPS:
			return {"result": "DRAW", "winner": "", "finish": "", "points": 0}
		if t1 < t2:
			return _win("P2", f1, p1)
		return _win("P1", f2, p2)

	if f1 != "":
		return _win("P2", f1, p1)
	return _win("P1", f2, p2)

static func _active_finish(d: Dictionary) -> String:
	var f := str(d.get("finish", "NONE"))
	if f == "NONE" or f == "":
		return ""
	if f == "SPIN" or f == "BURST":
		return f
	if bool(d.get("out_of_play", false)):
		return f
	return ""

static func _win(player: String, finish: String, defeated: Dictionary) -> Dictionary:
	if finish != "SPIN" and not bool(defeated.get("contacted", false)):
		return {"result": "WIN", "winner": player, "finish": "OWN", "points": OWN_FINISH_POINTS}
	return {"result": "WIN", "winner": player, "finish": finish, "points": points_for(finish)}
