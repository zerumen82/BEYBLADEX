extends SceneTree

const Rules = preload("res://scripts/rules.gd")

func _process(_delta: float) -> bool:
	var failures := 0
	failures += _expect("P1 stops first", Rules.evaluate(_data("SPIN", 2.0, true, 5.0), _data("NONE", 0.0, false, 5.0)), "WIN", "P2", 1)
	failures += _expect("P2 bursts first", Rules.evaluate(_data("NONE", 0.0, false, 5.0), _data("BURST", 1.0, true, 5.0)), "WIN", "P1", 2)
	failures += _expect("simultaneous spin draws", Rules.evaluate(_data("SPIN", 2.0, true, 5.0), _data("SPIN", 2.05, true, 5.0)), "DRAW", "", 0)
	failures += _expect("P1 exits first", Rules.evaluate(_data("OVER", 2.0, true, 5.0, true), _data("SPIN", 3.0, true, 5.0)), "WIN", "P2", 2)
	failures += _expect("P1 stops before P2 exits", Rules.evaluate(_data("SPIN", 1.0, true, 5.0), _data("OVER", 3.0, true, 5.0, true)), "WIN", "P2", 1)
	failures += _expect("unscored zone continues", Rules.evaluate(_data("OVER", 2.0, true, 5.0, false), _data("NONE", 0.0, false, 5.0)), "CONTINUE", "", 0)
	failures += _expect("own finish early gives rival 1", Rules.evaluate(_data("OVER", 1.0, false, 2.0, true), _data("NONE", 0.0, false, 5.0)), "WIN", "P2", 1)
	failures += _expect("own finish late gives rival 1", Rules.evaluate(_data("OVER", 9.0, false, 20.0, true), _data("NONE", 0.0, false, 20.0)), "WIN", "P2", 1)
	failures += _expect("own finish for P2 gives P1 1", Rules.evaluate(_data("NONE", 0.0, true, 5.0), _data("XTREEME", 2.0, false, 5.0, true)), "WIN", "P1", 1)
	failures += _expect("P1 stops without contact", Rules.evaluate(_data("SPIN", 1.0, false, 2.0), _data("NONE", 0.0, false, 5.0)), "WIN", "P2", 1)

	failures += _expect("P2 exits Xtreme", Rules.evaluate(_data("NONE", 0.0, true, 5.0), _data("XTREEME", 1.0, true, 5.0, true)), "WIN", "P1", 3)
	failures += _expect("two simultaneous own exits draw", Rules.evaluate(_data("OVER", 1.0, false, 5.0, true), _data("OVER", 1.0, false, 5.0, true)), "DRAW", "", 0)
	failures += _expect("earlier spin precedes later own exit", Rules.evaluate(_data("SPIN", 1.0, false, 5.0), _data("OVER", 2.0, false, 5.0, true)), "WIN", "P2", 1)

	failures += _expect_mult("attack beats stamina", Rules.type_multiplier("ATAQUE", "RESISTENCIA"), 1.25)
	failures += _expect_mult("stamina beats defense", Rules.type_multiplier("RESISTENCIA", "DEFENSA"), 1.25)
	failures += _expect_mult("defense beats attack", Rules.type_multiplier("DEFENSA", "ATAQUE"), 1.25)
	failures += _expect_mult("attack loses to defense", Rules.type_multiplier("ATAQUE", "DEFENSA"), 0.80)
	failures += _expect_mult("balance is neutral", Rules.type_multiplier("EQUILIBRIO", "ATAQUE"), 1.0)
	failures += _expect_mult("balance takes nothing", Rules.type_multiplier("DEFENSA", "EQUILIBRIO"), 1.0)

	if failures == 0:
		print("RULES TEST: PASS (19 cases)")
		quit(0)
	else:
		print("RULES TEST: FAIL (%d cases)" % failures)
		quit(1)
	return true

func _data(finish: String, time: float, contacted: bool, battle_time: float, out_of_play: bool = false) -> Dictionary:
	return {
		"finish": finish,
		"time": time,
		"contacted": contacted,
		"battle_time": battle_time,
		"out_of_play": out_of_play,
	}

func _expect_mult(name: String, value: float, expected: float) -> int:
	if absf(value - expected) > 0.001:
		print("FAIL: %s -> %.2f" % [name, value])
		return 1
	print("PASS: %s" % name)
	return 0

func _expect(name: String, result: Dictionary, expected_result: String, expected_winner: String, expected_points: int) -> int:
	var ok := str(result.get("result", "")) == expected_result
	ok = ok and str(result.get("winner", "")) == expected_winner
	ok = ok and int(result.get("points", -1)) == expected_points
	if not ok:
		print("FAIL: %s -> %s" % [name, result])
		return 1
	print("PASS: %s" % name)
	return 0