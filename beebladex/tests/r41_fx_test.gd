extends SceneTree
## R41: realismo de giro/contacto.
## - anillo de desenfoque (SpinBlur) que gira con la fase de giro
## - sombra de contacto (ContactShadow) que sigue al trompo y se desvanece al
##   coger altura
## - chispas (ImpactSparks) y polvo de aterrizaje (LandDust)

var main: Node
var f := 0
var ok := true
var bey: Node = null

func chk(cond: bool, tag: String) -> void:
	if not cond:
		ok = false
		print("  CHECK FAIL: ", tag)

func _process(_d: float) -> bool:
	if main == null:
		seed(1234)
		root.size = Vector2i(1280, 720)
		main = load("res://scenes/main.tscn").instantiate()
		root.add_child(main)
		return false
	f += 1
	if f == 3:
		bey = main.p1
		chk(bey != null, "FX_BEY")
		var blur := bey.get_node_or_null("SpinBlur")
		var shadow := bey.get_node_or_null("ContactShadow")
		var sparks := bey.get_node_or_null("ImpactSparks")
		var dust := bey.get_node_or_null("LandDust")
		chk(blur != null, "FX_BLUR")
		chk(shadow != null, "FX_SHADOW")
		chk(sparks != null, "FX_SPARKS")
		chk(dust != null, "FX_DUST")
		chk(sparks is CPUParticles3D and (sparks as CPUParticles3D).one_shot, "FX_SPARKS_ONESHOT")
		chk(dust != null and not (dust as Node3D).visible, "FX_DUST_HIDDEN")
		# La sombra sigue al trompo sobre el cuenco.
		main._start_match()
		bey.launch(Vector3(0, 0, -1), 3.0)
		bey.global_position = Vector3(0.6, 0.05, -0.4)
		bey._update_shadow()
		var sp: Vector3 = (shadow as Node3D).global_position
		chk(absf(sp.x - 0.6) < 0.001 and absf(sp.z + 0.4) < 0.001, "FX_SHADOW_FOLLOW")
		var a_low: float = bey._shadow_mat.albedo_color.a
		bey.global_position = Vector3(0.6, 0.30, -0.4)
		bey._update_shadow()
		chk(bey._shadow_mat.albedo_color.a < a_low, "FX_SHADOW_FADES")
		# El desenfoque gira con la fase y se apaga con el giro agotado.
		bey.global_position = Vector3(0.6, 0.05, -0.4)
		bey._spin_phase = 1.0
		bey._update_blur(0.9, 0.9)
		chk(is_equal_approx((blur as Node3D).rotation.y, -1.0), "FX_BLUR_PHASE")
		chk((blur as Node3D).visible, "FX_BLUR_VISIBLE")
		bey._update_blur(0.0, 0.0)
		chk(not (blur as Node3D).visible, "FX_BLUR_HIDDEN")
		# Chispas: se disparan y quedan emitiendo un instante.
		bey.spark_burst(Vector3.ZERO, 1.0)
		chk((sparks as CPUParticles3D).emitting, "FX_SPARKS_FIRE")
		# El polvo aparece al aterrizar y se apaga solo.
		bey._spawn_dust()
		chk((dust as Node3D).visible, "FX_DUST_SHOWN")
		for i in 40:
			bey._update_dust(0.02)
		chk(not (dust as Node3D).visible, "FX_DUST_FADES")
		# El aterrizaje dispara la señal que hace sonar el golpe seco.
		chk(bey.has_signal("bey_landed"), "FX_LANDED_SIGNAL")
		print("R41 FX TEST: ", "PASS" if ok else "FAIL")
		quit(1 if not ok else 0)
		return true
	return false
