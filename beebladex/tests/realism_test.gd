extends SceneTree
## Regresión de realismo (R20):
##  · el estadio lleva texturas procedurales de grano (albedo + normales +
##    rugosidad) en triplanar, generadas una vez y cacheadas
##  · las blades reciben luz de borde y más especular sobre su material
##  · la escena tiene SSAO, ajuste de contraste y una luz de borde

const StadiumDefs = preload("res://scripts/stadium.gd")

var main: Node
var f := 0
var ok := true
var glb_cache: Node3D = null

func chk(cond: bool, tag: String) -> void:
	if not cond:
		ok = false
		print("  CHECK FAIL: ", tag)

func _process(_delta: float) -> bool:
	if main == null:
		seed(1234)
		root.size = Vector2i(1280, 720)
		main = load("res://scenes/main.tscn").instantiate()
		root.add_child(main)
		return false
	f += 1
	if f == 2:
		# --- texturas procedurales del estadio ---
		var d: Dictionary = StadiumDefs.detail_textures()
		chk(d.has("albedo") and d.has("normal") and d.has("rough"), "R_TEX_KEYS")
		for k in ["albedo", "normal", "rough"]:
			var t: Texture2D = d[k]
			chk(t != null and t.get_width() == 128 and t.get_height() == 128, "R_TEX_SIZE_" + k)
		chk(StadiumDefs.detail_textures() == d, "R_TEX_CACHE")
		var bowl: MeshInstance3D = main.stadium_node.get_node_or_null("BowlVisual")
		chk(bowl != null, "R_BOWL")
		if bowl != null:
			var m := bowl.material_override as StandardMaterial3D
			chk(m != null, "R_BOWL_MAT")
			if m != null:
				chk(m.albedo_texture != null, "R_BOWL_ALBEDO")
				chk(m.normal_enabled and m.normal_texture != null, "R_BOWL_NORMAL")
				chk(m.roughness_texture != null, "R_BOWL_ROUGH")
				chk(m.uv1_triplanar and m.uv1_world_triplanar, "R_BOWL_TRIPLANAR")
				chk(m.uv1_scale.x > 0.0, "R_BOWL_UVSCALE")
				chk(m.metallic_specular <= 0.3, "R_BOWL_NO_GLARE")

		# --- pulido de materiales de la blade ---
		glb_cache = load("res://assets/models/beyblade_x_-_sol_eclipse_d_5-70_tk.glb").instantiate() as Node3D
		chk(glb_cache != null, "R_GLB")
		if glb_cache != null:
			main.p1._polish_model_materials(glb_cache)
			var tuned := 0
			var rim_ok := 0
			var stack: Array = [glb_cache]
			while not stack.is_empty():
				var n: Node = stack.pop_back()
				if n is MeshInstance3D:
					var mi := n as MeshInstance3D
					for i in mi.mesh.get_surface_count():
						var ov := mi.mesh.surface_get_material(i)
						if ov is BaseMaterial3D:
							tuned += 1
							var bm := ov as BaseMaterial3D
							if bm.rim_enabled and bm.rim >= 0.3 and bm.metallic_specular >= 0.5:
								rim_ok += 1
				for c in n.get_children():
					stack.append(c)
			chk(tuned >= 10, "R_BLADE_TUNED")
			chk(rim_ok == tuned, "R_BLADE_RIM")
			print("  blade surfaces=", tuned, " rim=", rim_ok)

		# --- ambiente y luces ---
		var we: WorldEnvironment = main.get_node_or_null("WorldEnvironment")
		chk(we != null and we.environment != null, "R_ENV")
		if we != null and we.environment != null:
			var env := we.environment
			chk(env.ssao_enabled, "R_SSAO")
			chk(env.adjustment_enabled and env.adjustment_contrast > 1.0, "R_ADJUST")
		var sun: DirectionalLight3D = main.get_node_or_null("DirectionalLight3D")
		chk(sun != null and sun.shadow_blur > 0.0, "R_SHADOW_BLUR")
		var rim: DirectionalLight3D = main.get_node_or_null("RimLight3D")
		chk(rim != null and rim.light_energy > 0.2 and rim.light_energy < 0.8, "R_RIMLIGHT")
		if rim != null:
			chk(not rim.shadow_enabled, "R_RIM_NO_SHADOW")
	if f == 4:
		print("REALISM TEST: ", "PASS" if ok else "FAIL")
		quit(1 if not ok else 0)
		return true
	return false
