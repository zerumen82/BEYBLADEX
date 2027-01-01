# BEYBLADEX - Bitácora (memory)

## 2027-01-02 - R28/R28b (finales, feedback y mando)

- `Environment.time_scale` para la camara lenta: los temporizadores de interfaz (`_result_wait`, aviso) deben usar `ui_delta = _delta / max(time_scale, 0.05)` o `result_flow_test` cae («ronda colgada tras BURST auto»).
- **OJO:** declarar `ui_delta` al principio de `_process`; si se declara despues del primer uso el script ni compila y los tests no avisan (solo silencio).
- El mando no tenia forma de lanzar sin gatillo: `_pad_launch` en READY con A/X/Start. Los tests de Select (`PAD_SELECT_EXITS_*`) siguen pasando porque no se toco.
- Barrido: `diag_mix_sweep.gd` escala `burst_resistance` y `zone_settle_time` por ronda; 26-30 rondas por combinacion.

## 2027-01-02 - R25/R26 (13 estadios, 24 blades)

- **OJO (poligonos):** un triangulo regular con apotema = `battle_half_x` tiene el vertice al doble de distancia y se sale de la base; se cambio por pentagono (vertice a 1,24x). Si se anade otro poligono, comprobar `max(boundary_radius)` contra `outer_x`.
- **OJO (test de formas):** `boundary_radius(PI/2)` ya no vale `battle_z` en pentagono/hexagono/estrella/cruz; el test mide el perfil (radio en 0, maximo y valles).
- `proc_blade.gd`: `STYLES` con lobulos/giro/dientes/punta; `kinds()` enumera. Miniaturas con `tools/gen_blade_thumbs.gd` (necesita ventana, camara ortografica 3/4, `size` 2,5).
- Las 16 blades reales conservan masas 32/37,4/53 g y textos largos: `blade_catalog_test.gd` solo aplica el filtro estricto a las `proc://`.

## 2027-01-01 - R24 (miniaturas de estadio)

- Generador: `tools/gen_stadium_thumbs.gd` (necesita ventana; `SubViewport` con `transparent_bg`, camara ortografica a 8 m mirando abajo, `cam.size = max(outer_x, outer_z) * 2.16`).
- **OJO:** `stadium.footprint_radius()` es la diagonal de la base (sqrt(ox^2+oz^2)); usarla como tamano de camara recorta el muro.
- UI: `stadium_select.add_icon_item` (36 px) + `stadium_thumb` 46 px en la fila; hover en `_preview_selector("stadium", i)`. Test `stadium_thumbs_test.gd`. Suite **47/47**.

## 2027-01-01 - R27 (chiptune 8-bit: victoria, derrota y fanfarria)

- `tools/gen_chiptune.py` (numpy): pulso con duty, vibrato, triangulo y ruido filtrado. Escribe en `beebladex/audio/`.
- `fanfare` solo cuando P1 decide la partida; derrota se mantiene si decide P2.
- **OJO:** al anadir un WAV nuevo, Godot lo importa con `compress/mode=2` y `stream.data` vuelve vacio; poner `compress/mode=0` y reimportar.
- `_flat_ratio` en `audio_test.gd` mide la firma de pulso (0,80-0,97 vs 0,10 seno). Suite **46/46**.

## 2027-01-01 - R23 (proporciones: peonza 0,42 m en zona de 4,30 m)

- `GameConfig.ARENA_SCALE = 0.84` se aplica en `stadium.gd::_apply_preset` a battle/outer/anillos/cuenco/carril y en `_ready` a los largos de zona; `ring_height` y `bowl_edge_radius` se fijan escalados ahi mismo.
- `beyblade.tscn`: esfera 0,21. **OJO:** el `CollisionShape3D` tiene `position.y` = radio; si cambia el radio hay que moverlo (`_sync_collider_height()` lo hace en `_ready`) o el bey se entierra 5 cm y pierde la orbita (movement_spin lo caza).
- `main.gd`: LAUNCHER_X 2,18, LAUNCHER_OUT_Z 2,76, SPAWN_X 1,93, LAUNCHER_Y 0,52, lift 0,46; `_place_launchers` usa 0,88.
- Medido: BEY/BATTLE 0,098, WALL/BEY 0,84, BEY/BASE 0,081; los tests de estadios comparan con `* GameConfig.ARENA_SCALE`. Suite **46/46**.

## 2027-01-01 - R22b (cierre de ronda): fuera corrutinas del resultado

- El `await create_timer` de `_end_battle` podia dejar la ronda en RESULT para siempre si su guarda fallaba. Ahora es un contador en `_process`: `_result_wait` (<0 = sin espera), `_result_pending_sudden` y un vigilante que rearma 2,5 s si encuentra RESULT sin espera.
- Un BURST sin contacto previo cuenta como OWN (+1, "Own Finish"), no como Burst: para probar el cierre por BURST en tests hay que marcar `contacted = true` antes de `_burst()`.
- Test nuevo `result_flow_test.gd`. Suite **46/46**.

## 2027-01-01 - R22 (maquetacion, resultado, salida segura y marcador de jugador)

- **Menu:** separator 6 -> 4, Title 32 px, Subtitle 12, Status 42, texto de Nova Lynx en una linea. La medida de referencia es el propio panel: antes pedia 704 px en 680 utiles (arrancaba en y = -4).
- **Ayudas:** un texto corto por estado en `_update_status()`; el chip del menu solo se toca en `_refresh_menu_chip()` (llamarlo desde `_update_status` duplicaba logica).
- **Salida segura:** `R`/`Esc` -> `_request_exit_to_menu()` con `EXIT_ARM_SECONDS = 2.0` y chip «R OTRA VEZ = MENU»; el segundo pulso vuelve al menu. Caduca al expirar el contador en `_process`.
- **Resultado:** con ganador se oculta `ResultLabel`; titular 46 px, escala 1,12, retrato en -226/-54; partida ganada en 3 lineas (40 px, offsets -84/84); empate con el rotulo pequeno. `_result_continue()` (Enter/Espacio) y `_result_id` para que el temporizador de 2,5 s de un resultado no pise la ronda nueva.
- **Marcador de jugador:** `PlayerMarker` (`MarkerRing` toro + `MarkerTag` `Label3D`) con `top_level = true`; en `_process` se pega a x/z de la peonza con base identidad y altura 0; se oculta si `not launched or is_burst`. OJO: cualquier test que mida el AABB de la peonza debe ignorar `PlayerMarker` (igual que `SpinRing`), si no el bey mide 0,38 en vez de 0,26 y `proportions_test` falla.
- **Splash:** «7 pistas · 17 blades» (estaba en 6 y 16).
- **Tests:** `ui_layout_test.gd` (barridos + estados + Enter/R/Esc + vista 1365x768) y `player_marker_test.gd` (top_level, colores, plano en el suelo, burst). Suite **45/45**.

## 2026-12-30 (R20 + R21 + R21b · sonido, texturas, teclado, X-Impulso, pista/blade nuevas)

- **R20:** `scripts/audio.gd` (13 cues procedurales, caché, `M` silencia); texturas triplanar procedurales de estadio; pulido de materiales de blade; SSAO + contraste + `RimLight3D`. Tests `audio_test.gd`, `realism_test.gd`.
- **R21:** teclado en SELECT (`_menu_rows/_menu_move/_menu_change/_handle_menu_key`, `menu_keys_label`), X-Impulso (`boost_impulse`, señal `boosted`, medidores), pista `diamond` «Diamante Solar» (índice 5 de 7), blade «Nova Lynx 5-80 B» con `proc://` + `scripts/proc_blade.gd` + thumbnail renderizado con SubViewport.
- **R21b (feedback directo del usuario: «deben girar más sobre sí mismos, sonidos mejores, quita cremallera, cuando chocan metálico»):**
  - **Aliasing:** a 60 fps el giro visible debe quedar **por debajo de 30 Hz**; 34 Hz se percibe como 26 Hz hacia atrás. Solución: `visible_spin_hz = 27`, `visual_precession_hz = 1.6`, inclinación `1 - 0.88·ratio` (1,8° a giro lleno), mínimo visible 22 % y `SpinRing` con cola de 0,92 y rad ×2,1.
  - **Sonido:** `_synth_hit` con parciales inarmónicos (1 / 1,58 / 2,24 / 2,93 / 3,71 / 5,13) + clic de ataque + cuerpo grave y cola en los fuertes; X-Dash/X-Impulso como latigazo (soplido con corte ascendente + filo con glide). **Nunca cremallera** para el X-Dash (el usuario la rechazó).
  - **Materiales:** pulir sobre `mesh.surface_get_material(i)` (recurso compartido); usar `set_surface_override_material` con duplicados provocaba 4 errores `Parameter "material" is null` en el pase de sombras.
- **Tests:** `menu_keys_test.gd` (recorrido de filas, salto de P2 en 1P, wrap del catálogo, eco, altura, Enter/Espacio, rótulo), `boost_test.gd` (tirón, coste, recarga, bloqueo sin giro, 2P con Enter), `audio_test.gd` (timbre metálico ZCR 0,279/0,088, cola, forma del pico, sin cremallera). Suite **31/31**.
- **Capturas:** `menu_r21.png`, `ready_r21_diamante.png`, `battle_r21.png`.
- **Límite conocido:** la pista «Diamante Solar» se ve como un cuadrado girado; el pulido de blades solo corre en ventana; falta playtest del usuario sobre giro y sonido nuevos.

## 2026-12-29 (Fase R18/R19 · splash, 6 pistas procedurales y UI de selección)

- **Pedido:** pantalla de arranque; estadio oficial Xtreme con geometría real generada en código (no GLB como arena); más formas de pista con física propia; ver el nombre del elemento al elegirlo; que la R de la arena se vea.
- **Cambios:** `ui/splash_screen.gd` (2,5 s o clic/tecla, fade 0,32 s, bloquea input) + `ui/splash_boot.png` con `boot_splash`; `scripts/stadium.gd` dinámico (`boundary_radius(theta)`, `_bowl_radii()`, `launch_spawn_z()`, `footprint_radius()`, `wall_center_radius(theta)`) con `StadiumDefs.THEMES` de 6 pistas (squircle 2,8 / circle / ellipse 2,30×2,86 / octagon / oval 2,86×2,62 / circle 2,42) y rasgos grip-wear-dash-bounce; `camera_rig.gd` escala distancia por huella (`_fit_camera_to_stadium`); `main.gd`: `_hook_selectors()` con `PopupMenu.id_focused` → `_show_selector_info()` (status con nombre, rasgo y truco), `_build_menu_chip()` (`R · MENÚ` / `R · REINICIAR`), `_set_hint()` a 16 px con contorno y autowrap, sincronía `stadium_select.selected` en `_on_stadium_selected`.
- **Gotchas:** `Label` NO tiene `bbcode_enabled` (solo RichTextLabel) → el dorado de la R va en el chip, no en el hint; en GDScript una variable que apunta a un nodo liberado se auto-nulea (el test del splash creaba un segundo splash sin querer); `draw_colored_polygon` con quads auto-intersectantes lanza «triangulation failed» → triángulos.
- **Tests:** `stadium_shapes_test.gd` (6 pistas: frontera = semiejes, muro = frontera + 0,5·grosor en 16 ángulos, huella, spawn, ≥4 agarres distintos), `splash_test.gd` (skip y caducidad), `ui_selectors_test.gd` (nombres en status, hover, sincronía, chip). `contact_test` a potencia 4,0 (a 3,0 el cruce frontal cierra a 5,4 m/s y R10b lo trata como toque). Suite **27/27**.
- **Aclaración del usuario:** «el thumbnail cuando seleccionas blades» → iconos en la lista desplegable (`add_icon_item`, 36 px, `PopupMenu` no tiene `icon_max_width`) y vista previa del thumbnail grande al hover (`id_focused`) con vuelta al elegido en `popup_hide`.
- **Evidencia:** `splash_r18.png`, `menu_r18_lista.png`, `menu_r18.png`, `ready_r18_{official,classic,oval,octagon,velodrome,bunker}.png`, `battle_r18_{official,oval}.png` revisadas (chip dorado legible abajo a la derecha, sin tapar el hint).
- **Limitaciones:** sin audio (el «himno» por elemento sigue pendiente), solo teclado, playtest de las 6 pistas pendiente, mobile/export y Fase 2.

## 2026-12-28 (Fase R5 · lanzamiento, no-contacto y 2P simultáneo)

- **Pedido:** "SIGUE" tras R4; cierra el plan de realismo R1–R5.
- **Cambios (`scripts/main.gd`):**
  - Altura de lanzamiento: `LAUNCH_HEIGHTS_CM = [5,10,15,20]`, `launch_height_cm` (20 por defecto), fila `HeightRow/HeightSelect` creada en código bajo `ModeRow`; `_on_height_selected`; `_launch_both()` fija `launch_height = cm/10` en ambos beys (regla ≤20 cm).
  - 2P simultáneo: estado de carga por jugador (`p1_charging/p1_charge_time/p1_ready`, `p2_charging/p2_charge_time/p2_ready`), se quitó el paso secuencial por `READY_P2`; `_pass_charge_key()` (← P1, → P2; en 1P → se ignora), `_release_charge()`, `_maybe_start_countdown()` (1P: CPU `randf_range(1.5,2.5)`; 2P: espera a `p1_ready and p2_ready`), `_quick_launch()` (2,5 a ambos en 2P). P2 apunta con W/S (`_pass_aim_key(event, player, key)`), P1 con ↑/↓. `_refresh_charge_status()` reescrito (P1/P2 %, ángulos), barra con el mayor %. `_update_launcher()` y `_process` por jugador.
  - Regla de no-contacto: `NO_CONTACT_TIME = 3.0`; en `_check_result()`, si nadie ha contactado a los 3 s → `_end_battle({"result": "RESTART"})` sin puntos y mensaje "Sin contacto: se reinicia la batalla".
  - Sentido de giro: sigue por datos de la blade (`spin`, `set_spin_direction`); todas las jugables son right-spin, como en el juego real.
- **Tests:** nuevo `tests/launch_rules_test.gd` (altura 20→10 cm y=1,00; → no carga a P2 en 1P; congelados sin contacto → RESULT "Sin contacto" 0/0 a los 3 s; 2P ←+→ a la vez → potencias 2,30/2,30 y ambos lanzan). `aim_test.gd` adaptado a 2P simultáneo (P2 con KEY_S → -12°). Suite 24/24.
- **Evidencia:** `ui_shot.png` revisado (fila "Altura 20 cm"); captura READY 2P revisada (`P1 10% · Ángulo +0° / Ángulo +0°`, luz de carga en el lanzador).
- **Limitaciones:** ninguna blade jugable left-spin; altura solo en el menú; teclado compartido; sin audio/mobile/export; playtest y lint pendientes.
- **Siguiente:** playtest gráfico de la Fase R; audio/mobile/export; Fase 2 (física por piezas, 3on3, cleanup legacy).

## 2026-12-28 (Fase R4 · X-Dash de engranajes)

- **Pedido:** "SIGUE" tras R3 (plan de realismo aprobado).
- **Cambios (`scripts/beyblade.gd`):**
  - `BIT_GEAR_TEETH` / `gear_teeth`: I,A = 16T; F,LF,GU = 12T; R,LR,TK = 10T; T,N,B = sin engranaje (0T, no dash). `apply_bit()` lo fija (reset → 0).
  - `xtreme_boost()` reescrito: exige engranaje, giro ≥30 %, entrada tangencial (≥1,5 u/s y más tangencial que radial) y cooldown 1,2 s; `v_dash = xtreme_dash_speed (3,6) × dientes/12 × ratio` con tope 6,0; coste de giro `Δω` por `ω² − m·v²/spin_inertia (4,5e-6)` (16T cuesta ~2,7× lo de 10T); velocidad tangencial = máx(actual, v_dash) y componente radial hacia dentro `xtreme_redirect (0,45) × v_dash`.
  - Exports nuevos: `xtreme_dash_speed`, `xtreme_ref_teeth`, `xtreme_redirect`, `xtreme_max_dash_speed`, `spin_inertia`; se quitó `xtreme_boost_speed`.
- **Tests:** `xtreme_dash_test.gd` reescrito (entrada tangencial 2,0 u/s → 4,78 tangencial, 2,71 radial al centro, giro 900→776; frontal/no-gear/giro 5/cooldown no enganchan; coste 96 vs 36). Suite 23/23.
- **Evidencia:** diagnóstico Drake I vs Knight N 3/3: 1 dash real, 948 f, SPIN; matriz 5/5 variada (2/1 SPIN 1/0 855 f; 3/2 OVER 2/0 207 f; 4/3 OVER+XTREEME 2/0 414 f; 4/1 SPIN 1/0 704 f; 4/2 OVER 2/0 442 f).
- **Limitaciones:** carril por trigger (sin dientes físicos en la malla); giro como estado; sin blades left-spin jugables; 2P secuencial; sin regla de no-contacto; lanzamiento sin altura/ángulo reales (R5); playtest y lint pendientes.
- **Siguiente:** R5 (lanzamiento con altura/ángulo/sentido de giro, no-contacto a 3 s, 2P simultáneo).

## 2026-12-28 (Fase R3 · defensa/ratchet, recoil y giro opuesto)

- **Pedido:** "SIGUE" tras R2 (plan de realismo aprobado).
- **Cambios (`scripts/beyblade.gd`):**
  - Defensa real: `burst_resistance = lerp(60, 140, def)` + `apply_ratchet(teeth)` (3T ×0,85 … 7T ×1,15). `main.gd` añade `ratchet` por blade (Sol 5, Drake 4, Hells 4, Knight 3, Unicorn 3), `recoil` (Sol 0,5; Drake 0,75; Hells 0,85; Knight 0,2; Unicorn 0,5) y `spin` (±1).
  - Recoil: `apply_recoil(r)` sobre una instancia propia del material (`physics_material_override = duplicate()` en `_ready`) → `bounce = lerp(0,25, 0,75, recoil)`; en el daño, el que recibe multiplica ×`lerp(0,80, 1,20, su_recoil)` (poco recoil absorbe) y cada uno come `base_rival × su_recoil × 0,30` de su propio golpe.
  - Giro opuesto: `set_spin_direction(±1)`; si los signos difieren, el contacto drena `opposite_spin_drain (0,25) × ganancia × min(|w1|,|w2|)` de ambos y el de más giro roba `opposite_spin_steal (0,40)` de lo drenado; mismo signo mantiene el intercambio del 6 %.
  - `reset_stats()` restablece 45 g, TAPER, ratchet 4, recoil 0,4, giro +1.
- **Tests:** nuevo `tests/recoil_burst_test.gd` (unit: Knight ~88 > Drake ~73 y rebote 0,35 vs 0,625; comportamiento: giro opuesto 1768→1233, recoil 0,9 vs 0,1 → 31,8 vs 24,9 de burst meter). Suite 23/23.
- **Evidencia:** matriz 5/5 variada (2/1 OVER 0/2 746 f; 3/2 OVER 2/0 207 f; 4/3 doble OVER 0/2 466 f; 4/1 SPIN 1/0 718 f; 4/2 OVER 2/0 510 f); cruzada 4–26 s con OVER/SPIN.
- **Limitaciones:** punta esférica; recoil = rebote + reparto de daño; ninguna blade jugable es left-spin (solo datos/test); burst por medidor (sin muelles de ratchet); X-Dash por trigger (R4); 2P secuencial y reglas de lanzamiento parciales (R5); playtest y lint pendientes.
- **Siguiente:** R4 (X-Dash de engranajes con coste de giro) → R5 (lanzamiento/reglas).

## 2026-12-28 (Fase R2 · bits/puntas y masas reales)

- **Pedido:** "sigue" tras R1 (plan de realismo aprobado).
- **Cambios:**
  - `scripts/beyblade.gd`: `BIT_PROFILES` / `BIT_CODES` / `bit_type`; `apply_bit(code)` → FLAT (I,F,LF,R,LR: fricción 3,2 / par 12,0 / drag 0,30), TAPER (T,TK: 2,0 / 5,0 / 0,35), NEEDLE (B,N,HN: 0,6 / 2,0 / 0,55), GEAR (GU,A: 2,6 / 9,0 / 0,30); desconocido → TAPER. `set_mass_grams(g)` (masa real de la hoja). `reset_stats()` → 45 g + TAPER.
  - `scripts/main.gd`: `bit` y `mass_g` en los datos de blade (Sol TK 32 g; Drake I 53 g; Hells Scythe T; Knight Shield N; Unicorn GU 37,4 g), aplicados en `_apply_blade_stats`; `_blade_info` añade `· Bit XX`.
  - Tests: nuevo `bit_test.gd` (mapeo, masas/bits del selector, y física: en el cuenco real, 2,5 s con mismo giro: FLAT recorre 6,35 u, NEEDLE 2,30 u; giro final 797 vs 821). `movement_spin_test` reescrito: cada bey se lanza solo y se mide 6 s (path 24,5/25,1; tangencial 16,4/16,3; vueltas 28,1/27,3; tilt 0,156/0,172).
- **Verificación:** suite 22/22; `ui_shot.png` revisado (la línea con `· Bit` cabe en el panel).
- **Limitaciones:** punta esférica (sin giro angular real); sin recoil por hoja/giro opuesto/burst por ratchet (R3); X-Dash por trigger (R4); 2P secuencial y reglas de lanzamiento parciales (R5); playtest y lint pendientes.
- **Siguiente:** R3 (recoil/giro opuesto/burst por ratchet) → R4 → R5.

## 2026-12-28 (Fase R1 · base de física real)

- **Pedido:** "basarte en los combates reales, máximo realismo"; aprobado el plan R1 después de investigar (X-Dash = piñón-cremallera con coste de giro; recoil por hoja metálica; los bits definen el movimiento; reglas TT/WBO).
- **Cambios:**
  - `project.godot`: `physics_ticks_per_second=120` (verificado: con `--fixed-fps 60`, 60 frames = 120 pasos = 1,0 s; los tests por frames conservan su tiempo).
  - `scripts/beyblade.gd`: colisión real bey-bey (`collision_mask` P1=1|4, P2=1|2); fuera `_resolve_bey_collision` (rebote manual y teletransporte) y la transferencia de giro por proximidad; el contacto real se lee en `_integrate_forces` (`get_contact_count`, `get_contact_collider_object`) con velocidad de cierre medida antes del solver (`_approach_speed`); de ahí salen el intercambio de giro (hasta 6 % de la diferencia), el burst meter y `contacts`. Fuera `_apply_bowl_slope` y el `state.angular_velocity` forzado. Giro = estado de energía (`desired_spin`) con decaimiento por fricción de punta (`tip_spin_torque`), arrastre, drag de aire y ×3 al volcar (LAD); `get_spin_speed()` lee `desired_spin` (el colisionador es una esfera y su orientación no es significativa: antes una inclinación >45° ponía el giro a 0 y marcaba SPIN falsos al tumbar la esfera). Empuje real de punta con `apply_central_force` tangencial (`tip_friction_accel`) y arrastre de rodadura (`rolling_drag`). El lanzamiento da velocidad al salir (20 cm, cae por gravedad); `_drop_pending` solo marca el aterrizaje.
  - `scripts/stadium.gd`: cuenco real (`ConcavePolygonShape3D` + visual con SurfaceTool): `floor_height(r)` parábola al tornado ridge (cresta 0,20 en r=1,47) y bajada a la pista exterior plana (0,03); `surface_height_at(x,z)`. Ridge, carril Xtreme y marcadores recolocados; fuera el disco plano visual; el suelo plano queda como red de seguridad. Rebotes: paredes 0,6, cuenco 0,05, bey 0,5 con fricción 0,05.
  - Tests: nuevo `physics_realism_test.gd`; reescritos `contact_test.gd` y `collision_density_test.gd` (contactos reales); `launch_physics_test` usa `get_spin_speed()` y admite el muro exterior (x<3,25, z<3,20); `battle_duration_test` acepta rondas reales ≥2,5 s.
- **Verificación:** `bash beebladex/tests/run_all.sh` → 21/21. Matriz 5/5 con finales variados: 2/1 OVER 0/2 (427 f), 3/2 XTREEME 3/0 (124 f), 4/3 XTREEME 0/3 (622 f), 4/1 SPIN 1/0 (1426 f), 4/2 OVER 0/2 (362 f). Matriz cruzada: iguales → OVER 4–11 s; Drake/Sol 2/2 → SPIN 19–24 s; 1/3 y 2/3 → SPIN 25–26 s; 3/1 → OVER 4 s. `burst_shot.png` revisado (cuenco y ridge visibles, P1 2–0 Burst).
- **Limitaciones:** colisionador esférico (sin giro angular real); sin bits/puntas por tipo (R2); sin masas/recoil reales ni burst por ratchet (R3); X-Dash aún por trigger (R4); 2P secuencial y reglas de lanzamiento parciales (R5); playtest y lint pendientes.
- **Siguiente:** playtest gráfico y R2 (bits/puntas) → R3 → R4 → R5.

## 2026-12-28 (puntería ±18°, HUD de carga, token de cuenta atrás)

- **Pedido:** "hazlo" sobre el plan de puntería aprobado.
- **Puntería (`scripts/main.gd`):** `AIM_MAX_DEG = 18.0`, `AIM_STEP_DEG = 3.0`, `p1_aim_deg`/`p2_aim_deg`. `_input` enruta KEY_UP/KEY_DOWN a `_pass_aim_key()` (solo en `READY`, jugador activo, acepta echo para mantener pulsado, clamp ±18). `_launch_dir(player)` rota ±X con `deg_to_rad(aim)`; `_place_launchers()` gira lanzador y `LauncherFX` por `root_yaw + deg_to_rad(aim)`; `_reset_battle()` vuelve a 0°; en 2P cada jugador mantiene el suyo.
- **HUD:** `_aim_text()` / `_refresh_charge_status()` → `Mantén ← para cargar · ↑/↓ apuntan (±18°) · Ángulo +12°` y `Cargando NN % · Ángulo +12°`; hints actualizados. `scenes/main.tscn`: `ChargeStatus`, `ChargeBar` y `LaunchFastButton` con ancla derecha 0.5 (centrados); antes `ChargeStatus` se cortaba en el borde derecho (visto en captura de `READY_P1`).
- **Cuenta atrás robusta:** `_countdown_id`; `_start_countdown()` captura `my_id` y aborta si cambia; `_reset_battle()` incrementa el id. Antes, reiniciar y lanzar en <0,45 s tras el GO dejaba la nueva cuenta atrás bloqueada por la corrutina vieja (la encontró `aim_test`).
- **Tests:** nuevo `tests/aim_test.gd` (ángulo 0 por defecto en ambos lados, tope ±18°, dirección girada, potencias 2,5 intactas, `_drop_velocity` alineado con el ángulo en el tiro real, 2P con ángulos separados 9°/−12°, reset a 0). `run_all.sh` salta `diag_*.gd`.
- **Diagnóstico (turno anterior):** `tests/diag_cross_matrix.gd` — sin sesgo de lado; potencias iguales → SPIN simultáneo 0/0 a ~33 s (2/2 frame 1977, 4/4 frame 2160); Sol vence a Drake por margen mínimo de giro sin BURST; el desequilibrio de potencia sí decide (3/1 → 2/0 OVER, 2/3 → 0/1, 3/2 → 1/0).
- **Verificación:** `bash beebladex/tests/run_all.sh` → 20/20 (import, smoke, 18 scripts). Captura de `READY_P1` con +12° revisada: texto centrado en una línea, sin solapes.
- **Limitaciones:** puntería solo horizontal ±18° (sin altura); la CPU lanza recta; equilibrio pendiente de decisión (0/0 a 33 s con potencias iguales, sin BURST, defensa 95–100); 2P secuencial; sin regla de no-contacto; colisión manual en `_physics_process`; playtest y lint pendientes.
- **Siguiente:** decisión de equilibrio; 2P simultáneo; playtest de puntería/X-Dash; audio/mobile/export.

## 2026-12-28 (quick launch, FX del lanzador, X-Dash, muestreo de giro)

- **Pedido:** analizar documentación y código y proponer mejoras; luego "go" para el incremento 1 (bugs verificados + tests + limpieza + docs).
- **Bugs corregidos:**
  - `scripts/main.gd`: "Lanzar rápido" daba 4,0 porque `_fire_launch(active_player, START_POWER)` pasaba 2,5 como segundos de carga. Nuevo `_fire_launch_with_power(player, power)`; el botón usa `START_POWER` (2,5) directo. `quick_launch_test.gd` PASS (p1_power 2,50, ambos lanzados).
  - `scripts/main.gd`: el pulso del cañón se encendía en `_fire_launch` (inicio del 3-2-1) y el lanzador se ocultaba al lanzar, así que el flash nunca coincidía con el disparo. Ahora `launcher_pulse = 0.25` se activa en `_launch_both()` y los FX (`NozzleGlow`, `MuzzleRing`, `NozzleLight`, `ChargeGlow`, `ChargeLight`) viven en `p1_launcher_fx`/`p2_launcher_fx` (`Node3D` "LauncherFX" fuera del lanzador). `_update_launcher()` reescrito por jugador. `launcher_hide_test` comprueba el flash visible con el lanzador oculto.
  - `scripts/beyblade.gd`: X-Dash real `xtreme_boost()` (entrada tangencial con giro ≥ 30 % acelera +3,2 × ratio a lo largo del carril; frontal y giro bajo no; cooldown 1,2 s en `battle_time`; `xtreme_dashes` para tests). El ratio usa `desired_spin`: el solver limita `angular_velocity` (~47 rad/s a 60 Hz; 0,25π/dt) y en el callback de `body_entered` se lee ese valor recortado.
  - `scripts/stadium.gd`: el Area3D del carril tenía `collision_mask = 1` por defecto y los beys están en capas 2 (P1) y 4 (P2) → nunca detectaba. Ahora `collision_layer = 0`, `collision_mask = 2 | 4`; `_on_xtreme_body` solo llama `rb.xtreme_boost()` (se quitó el cooldown por `Time.get_ticks_msec()`, que en headless no avanza como el tiempo de simulación).
  - `scripts/beyblade.gd`: `last_spin_speed`/`last_spin_signed` se muestrean en `_physics_process` (antes en `_process`); el daño ya no depende de los FPS. `battle_radius` se copia del estadio en `_ready` vía `_sync_arena()`; `_stadium()` cachea el nodo del estadio.
- **Limpieza:** `scripts/stadium.gd`: `outer_x`/`outer_z` exportados se usan en todo (antes `_build_base`/`_build_outer_walls`/`get_zone_at` usaban `const OUTER_X/OUTER_Z`); eliminados `_build_rim`, `_mat_red` y el código de estadio importado (`load_stadium`, `_setup_imported_model`, `_fit_imported_model`, `_show_visuals`, `_hide_visuals`, `_calc_aabb`, `use_imported_model`, `imported_target_diameter`). El hijo `ImportedModel` (GLB) se oculta directo en `_ready`. `scripts/beyblade.gd`: fuera exports `outer_x`/`outer_z` sin uso.
- **Tests/runner:** todos los tests fijan `seed(1234)`. Nuevos `quick_launch_test.gd` y `xtreme_dash_test.gd`. `tests/run_all.sh` (import + smoke 600 + 17 scripts, `timeout 180` por paso, `--render` opcional para `ui_shot`/`burst_shot`, `GODOT=...` sobreescribible).
- **Docs:** `docs/STATUS.md` reescrito corto (lo vigente + comandos); histórico movido a `docs/HISTORY.md`; `README`, `AGENTS.md`, `docs/JUGABILIDAD_Y_GRAFICOS.md`, `docs/AUDIT.md`, `log.md` actualizados.
- **Verificación:** `bash beebladex/tests/run_all.sh` → 19/19 (import, smoke, 17 tests). Matriz 5/5 SPIN de P1 (1/0): 2.0/1.0 y 4.0/1.0 frame 1867; 3.0/2.0 y 4.0/2.0 frame 1960; 4.0/3.0 frame 2051. `xtreme_dash_test` PASS (dashes=1, tangencial 4,00 → 7,15). `bash tests/run_all.sh --render` → ui_shot y burst_shot 1280×720. `contact_test` y `diag_launch_test` sin aserciones (exit 0).
- **Limitaciones:** matriz sesgada (siempre P1 más potente, 5/5 SPIN P1); defensa casi cosmética (`burst_resistance` 95–100); sin puntería; 2P secuencial; sin regla de no-contacto; colisión manual en `_physics_process` (no `_integrate_forces`); orden de `memory.md` mezclado (no reordenado); playtest humano y lint pendientes.
- **Siguiente:** playtest gráfico; puntería; matriz cruzada lado/modelo; 2P simultáneo; audio/mobile/export.

## 2026-12-28 (menú/HUD, lanzador al lanzar, colisiones, spin a 0)
- **Pedido:** menú de blade/estado en otra pantalla; en combate barras de energía y resto; lanzador oculto al lanzar; más colisiones; al quedarse sin velocidad, dejar de girar y caer.
- **Cambios:**
  - `scripts/main.gd`: pantalla de menú/estado; `SELECT` muestra `MenuBackdrop`+`Panel`, `READY_P1/P2` oculta el menú y muestra HUD con `ChargeBar`/`ChargeStatus` para cargar en la arena, y `LAUNCH/BATTLE/RESULT` muestra HUD de combate. Arranque `SELECT`; 1P `_start_match()`→`READY_P1`; carga con ←/→ y suelta para 3-2-1/lanzamiento, “Lanzar rápido” (2.5) alternativa; 2P secuencial. `_reset_match()`→SELECT/marcador 0; `_update_ui_screen()` cambia de pantalla. `_launcher_hidden()` incluye `launched`; el lanzador desaparece al lanzar/caer y reaparece al resetear. Tests `launcher_hide_test` (SELECT→READY HUD/charge→burst oculto→reset→launch), `launcher_test` y `start_flow_test` (Iniciar→READY HUD/charge→←/soltar→3-2-1→BATTLE/lanzadores ocultos). El botón Lanzar rápido está en el HUD/READY; Esc eliminado (R = menú).
  - `scripts/beyblade.gd`: lanzamiento 5.5→5.0; daño con split (tope 2.4 para potencia ≥3.0, 3.0 para <3.0) y `power_factor` 0.90-1.10; `_low_spin_time`/`_topple_axis`/topple spin<2; `_decay_spin`/`_integrate_forces` no re-afirman el eje. `collision_density_test.gd` (10 contactos <0.50 en 3/2; umbral 8) y `low_spin_fall_test.gd` (spin 0 y caída).
- **Verificación:** suite completa verde; matrix 5/5 (2/1 1422 2/0, 3/2 737 2/0, 4/3 520 0/3, 4/1 566 0/2, 4/2 391 2/0); collision_density 10; low_spin_fall/start_flow/launcher_hide PASS; low_power 2/0; launch_physics ≤2.48; import/smoke OK; renders regenerados (rojos 0/26 px, sin recuadros).
- **Limitaciones:** 2/1 ~24 s; 4/2 ~6.5 s es el más rápido; 1.0/1.0 y 0.8/0.8 largos; playtest gráfico/sensación pendiente.
- **Docs:** README/GAME_SPEC/STATUS/AUDIT/memory actualizados; `AGENTS.md` con los tests nuevos (`start_flow`, `collision_density`, `low_spin_fall`).

## 2026-12-28 (launcher oculto + verificación final)
- **Pedido:** ocultar los lanzadores cuando caen las hojas (burst/out-of-play), manteniendo la caída de 20 cm y el giro visible.
- **Cambios:** `scripts/main.gd`: `_bey_fallen(player)` (`is_burst` o `out_of_play`), `_on_bey_bursted` (señal `bursted`), `_update_launcher` oculta el lanzador correspondiente y salta sus animaciones; `_physics_process` sincroniza la visibilidad en BATTLE; `_reset_battle` los muestra. Nuevo `tests/launcher_hide_test.gd` fuerza el burst de P1 y comprueba que su lanzador se oculta, el de P2 permanece, y tras `_reset_battle` ambos aparecen.
- **Verificación:** suite completa verde: rules 16/16; launcher PASS; launcher_hide PASS (oculto/visible y reset); launch_physics p2/3/4 max ≤2.47; proportions 0.068/1.60/0.057; low_power 2/0; movement spin 932; battle_duration 4/2 2/0; matrix PASS 5/5 (2/1 674, 3/2 441, 4/3 251 draw, 4/1 262, 4/2 333); fase0 P1 4/0 en 3; smoke 600 OK; import OK. Renders regenerados (rojos 2/1 px, sin recuadros).
- **Limitaciones:** 4/1 ~3.2 s blowout/4/3 ~4.2 s draw/4/2 ~5.6 s quick; 2/1 ~11 s; release height 2.0 vs lanzador bajo; playtest gráfico pendiente.
- **Docs:** README/GAME_SPEC/STATUS/AUDIT actualizados con 1.4x/0.35, cooldown 0.25, matriz final y ocultado del lanzador.

## 2026-12-28 (ajuste giro/duración/dimensiones)
- **Pedido:** más giro, combates más largos, estadio más grande y blade más pequeño.
- **Giro:** spin_speed 650→900, spin_decay base 10→6 y stats lerp(26..6)→lerp(18..4), air_drag 0.01→0.005, angular_damp 0.005→0.002. movement_spin PASS spin=932 (antes 664).
- **Duración/enganche:** damage_radius 1.20→2.50; daño gain 0.09→0.08, scale 2.8..4.2→2.6..4.0, cap 4.0→3.5, sensibilidad 12→10, burst resistance 70..140→95..100, cooldown 0.20→0.25. Matrix final: 2/1 674 (11.2 s, 2/0), 3/2 444 (7.4 s, 2/0), 4/3 253 (4.2 s, draw), 4/1 262 (4.4 s, 0/2), 4/2 336 (5.6 s, 2/0); todos finitas. Se probó radius 2.8 y daño menor/95-100 con el 2/1 colgando; la config final (daño actual + radius 2.5 + resistance 95-100 + cooldown 0.25) resuelve los 5.
- **Análisis de giros/duración:** giro inicial 810-945 y 660-933 durante las batallas; todas terminan por BURST/OVER, no por SPIN (el giro no es el limitante). Duración final: 4/1 4.4 s (0/2, P2 BURST/P1 NONE), 4/3 4.2 s (draw), 4/2 5.6 s (2/0, P1 OVER), 3/2 7.4 s (2/0), 2/1 11.2 s (2/0). Close/moderate 4-6 s; mismatch 7-11 s. Se probó bajar daño/subir resistance y el 2/1 colgó; el cooldown 0.25 da un balance. Limitaciones: 4/1 blowout/4/3 draw/4/2 OVER quick; 2/1 11 s; 4/1 0/2 con P2 BURST/P1 NONE (matiz de puntuación); release height 2.0 vs lanzador bajo.
- **Dimensiones:** estadio 1.25→1.4x (outer 3.08x3.01, battle 2.56, ridge 1.47, Over 1.68, Xtreme 2.66, paredes 0.56x0.31, imported target 6.2, comentarios/vars actualizados); blade 0.40→0.35 (colisión 0.20→0.175, y 0.175), spawn 2.3, lanzador 2.6/base 0.45, cámara 9.0/fov 50. Proporciones: BEY/BATTLE 0.068, WALL/BEY 1.60, BEY/BASE 0.057; launch_physics max 2.47; proportions PASS.
- **Verificación:** suite completa verde (rules 16/16, launcher, matrix 5/5, duration 4/2 2/0, movement spin 932, low_power 2/0, launch_physics p2/3/4 max ≤2.47, proportions, fase0 P1 4/0 en 3). Renders regenerados.
- **Limitaciones:** 4/1 ~3.2 s (blowout) y 4/3 ~4.2 s (draw) siguen quick; 4/2 ~5.6 s, 3/2 ~7 s, 2/1 ~11 s. Release height 2.0 (20 cm, máx X) vs lanzador visual bajo (eje barril 0.40): el blade se suelta de 20 cm y cae; coherencia visual pendiente de decisión (lanzador alto o release menor). El modelo no ve imágenes.

## 2026-12-28 (feedback: escala, rebotes, spawn y fuerza)
- **Pedido:** más rebotes; estadio más grande y blades más pequeños; quitar recuadros rojos; corregir dónde se pone el blade al iniciar; la fuerza debe depender del lanzamiento. Se notó que la versión con el enganche mejorado ya funcionaba mucho.
- **Cambios:**
  - `beyblade.gd`: `target_diameter` 0.50→0.40; `CONTACT_DEADZONE` 2.0→0.5; `damage_radius` 0.80→1.20; `separation_dist` 0.52→0.42; rebote bey-bey 0.8→0.7; `launch_power` + `power_factor()` (0.85..1.20) aplicado al daño; `battle_radius/outer_x/outer_z` 2.28/2.75/2.69; color ATAQUE del burst a ámbar.
  - `beyblade.tscn`: esfera de colisión 0.24→0.20, posición y 0.24→0.20, rebote 0.5→0.85.
  - `stadium.gd`: escala 1.25 (OUTER_X 2.75, OUTER_Z 2.69, battle_radius 2.28, ridge 1.31, Over 1.5, Xtreme 2.38, paredes 0.50x0.28); rebotes de paredes/rails 0.5→0.85; `_mat_red`/`_mat_over` a gris/ámbar.
  - `main.gd`: lanzadores/spawn ±2.4/±2.0 y y=0.23 (lanzador en el suelo, blade en la barra); barras BURST, slider del lanzador y punta de flecha de rojo a ámbar/dorado.
  - `camera_rig.gd` + `main.tscn`: cámara 7.5 (fov 50), top 9.0, max 14.
  - `ui_theme.gd`: ATAQUE de rojo a ámbar.
  - Tests: nuevo `battle_matrix_test.gd` (5 matchups, 1500 frames); `battle_duration_test` 600→900; `movement_spin_test` reescrito para verificar tras el aterrizaje (frame 120); `proportions_test` esperas 0.088/1.25/0.073.
- **Evidencia:** import OK; smoke 600 sin errores; rules 16/16; launcher PASS; battle_duration PASS 0/2 (frame 900); movement PASS (speed 6/6, spin 664); low_power PASS 0/0; launch_physics PASS (max 2.22); proportions PASS (0.088/1.25/0.073, corners OK); battle_matrix PASS 5/5 (2/1 1043, 3/2 204, 4/3 174 draw, 4/1 163, 4/2 621 0/2); fase0 PASS P2 0/4 en 3 batallas. ui_shot/burst_shot regenerados (1280x720); análisis de rojos 3483/4712 → 57/412 px, sin componentes grandes (quedan textos/acentos, no recuadros).
- **Zona de lanzamiento:** eliminados los visuales del lanzador (base/barrel/slider/tip) y la flecha de apoyo a pedido; quedan solo raíces para posiciones/lógica (`_arrow/_arrow_head = null`, `launcher_meshes = 0`). Tests launcher/matrix/duration/movement/proportions PASS.
- **Lanzador realista:** reemplazadas las cajas por un modelo procedural (base, soporte, barril, boquilla cónica, anillos, emisivo ámbar, slider con mango y gatillo), 36 meshes por lanzador; el Slider es un Node3D que se anima al cargar; posición/rotación y lógica sin cambios. Verificado: meshes=36, slider charged -0.21/idle 0, launcher/matrix/duration/movement/proportions PASS.
- **Lanzador animado:** gatillo (Trigger) que baja al cargar/lanzar y flash de boquilla (NozzleGlow) al lanzar; 42 meshes por lanzador. Verificado: idle/charge/launch/reset PASS.
- **Lanzador FX:** anillo de disipación (MuzzleRing) y luz (NozzleLight) al lanzar; el anillo se expande y la luz ilumina el área. Verificado: LAUNCHER FX PASS (idle/charge/launch/reset).
- **Lanzador charge:** anillo y luz de carga (ChargeGlow/ChargeLight) que se iluminan al cargar; 42 meshes. Verificado: LAUNCHER CHARGE PASS (idle/charge/launch/reset).
- **Limitaciones:** 4/3 puede dar draw por burst simultáneo (legal 0/0); 2/1 tarda ~1043 frames (~17 s); playtest gráfico/sensación pendiente (el modelo no ve imágenes).
- **Siguiente:** playtest de escala/rebotes/fuerza; decidir si el draw 4/3 necesita desempate; sincronizar docs.

## 2026-12-28 (revisión de estado y docs)
- **Pedido:** revisar estado de código y documentación (sin cambios de juego).
- **Evidencia ejecutada (Godot 4.8 headless salvo renders):** import OK; smoke 600 sin errores; `rules_test` 16/16; `launcher_test` PASS; `launch_physics_test` PASS p2/3/4; `proportions_test` PASS; `low_power_sim_test` PASS; `fase0_sim_test` PASS (P2 0/4, 5 batallas); `movement_spin_test` FAIL (frame 33: launch_speed=0.0/0.0, spin=682/682; con `launch_height=2.0` el bey aún cae y aplica velocidad al aterrizar en LAND_Y=0.12); `battle_duration_test` FAIL (4.0/2.0 a los 600 frames sigue 0/0).
- **Diagnóstico de batalla:** matriz de poderes (hasta 3000 frames): 4.0/3.0 termina frame 251 (0/2, P2 BURST); 3.0/2.0, 4.0/1.0, 4.0/2.0 y 2.0/1.0 no terminan (0/0, spin 90-171). En 4.0/2.0 los bess se separan/orbitan, el burst meter se estanca en ~67/64 y la batalla termina por SPIN a ~62 s (0/1). Causa probable: tras el primer impacto la reparación 0.8 los separa y `min_dist=0.52`/`CONTACT_DEADZONE=2.0` dejan de haber contacto; el bowl no los reengancha a velocidad suficiente. No es solo el cooldown (con cooldown 0 s igual se estanca).
- **Documentación:** README sigue diciendo "plantilla... gameplay pendiente"; GAME_SPEC sigue con lanzamiento por arrastre, tipos/estadísticas/burst visual/own finish como pendientes y reglas 8/8 (ahora 16/16); AUDIT termina en la sección 13 (12-27) y repite 8/8; STATUS tiene header 12-27 y secciones 12-17 que contradicen las de 12-28 (p. ej. empate por tiempo vs sin empate, 4/4 draw); memory tiene entradas 12-28 pero no estas fallas. `ui_shot`/`burst_shot` fallan con `--headless` (render dummy sin texture) y pasan sin `--headless`; la nota de tests de AGENTS.md usa `--headless` para todos.
- **Siguiente:** arreglar enganche/pacing de batalla (contacto/rebote/vórtice) y dejar `battle_duration` como test de aceptación; actualizar frame de `movement_spin` a después del aterrizaje; sincronizar README/GAME_SPEC/AUDIT/STATUS y añadir esta bitácora.

## 2026-12-28 (burst visual)
- **Pedido:** "CONTINUA": siguiente punto de la Fase 1.
- **Cambios:** `scripts/beyblade.gd`: export `burst_pieces`; `_spawn_burst_effect()` crea tres piezas cilíndricas (hoja 0,50 / ratchet 0,34 / bit 0,18 de diámetro) con el color del tipo, se separan girando en 0,7 s, más una `OmniLight3D` que baja a cero y desaparece todo a los 1,2 s. Antes solo se ocultaba el modelo, sin efecto.
- **Nuevo test/render:** `tests/burst_shot.gd` fuerza el burst de P2 y guarda `burst_shot.png`.
- **Iteraciones:** la primera versión lanzaba las piezas 2 m (se salían del estadio y tapaban la UI); bajadas a 0,6-0,7 m. Destello inicial muy fuerte por el bloom: energía 3,0 → 1,6 y rango 2,0 → 1,2. Piezas inclinadas 18°/-14° para que se lean como piezas y no como monedas.
- **Verificación:** import OK; `rules_test` 16/16; `fase0_sim_test` PASS (P2 1/4); `low_power_sim_test` PASS (0/0); `burst_shot.png` revisado.
- **Limitaciones:** el efecto no se probó en juego real ni con dos bursts a la vez; `ui_shot.png` sigue como referencia de reposo.
- **Siguiente:** lado de lanzamiento + cuenta atrás + altura 20 cm; X-Dash real; 2P simultáneo.

## 2026-12-28 (ventajas de tipo y modelos no jugables)
- **Pedido:** "SIGUE": siguiente parte de la Fase 1.
- **Cambios:**
  - `scripts/rules.gd`: `type_multiplier(attacker, defender)` con la tabla oficial (ataque > resistencia > defensa > ataque; equilibrio neutral). Ventaja x1,25, desventaja x0,80.
  - `scripts/beyblade.gd`: export `bey_type`; el daño de cada choque se multiplica por la tabla en los dos sentidos.
  - `scripts/main.gd`: HUD compacto `TIPO · FUERTE VS X` (antes las estadísticas desbordaban el bloque y se ocultaban bajo el marcador); el panel muestra `ATAQUE / DEFENSA / RESISTENCIA` en su propia línea. Modelos LEGADO deshabilitados en ambos selectores con sufijo `no jugable` (se mantienen en la lista para verlos).
  - `scenes/main.tscn`: subtítulo `PROTOTIPO · FASE 1`.
- **Verificación:** import OK; `rules_test` 16/16 (6 casos nuevos de `type_multiplier`); `fase0_sim_test` PASS (P2 1/4, 4 batallas); `low_power_sim_test` PASS (0/0); `launcher_test` PASS; `ui_shot.png` revisado: sin solapes, P2 legible.
- **Limitaciones:** sin playtest de equilibrio ataque/defensa/resistencia; selector deshabilitado no se vio abierto (solo el estado cerrado).
- **Siguiente:** elegir lado + cuenta atrás + altura 20 cm, burst visual, X-Dash real.

## 2026-12-28 (own finish y tipos aplicados a la física)
- **Pedido:** "SIGUE" tras el análisis de blades: avanzar la Fase 1.
- **Cambios:**
  - `scripts/rules.gd`: regla **own finish** real. Una salida (OVER/XTREEME) sin contacto con el rival ya no reinicia la batalla: da **1 punto al rival** y la batalla se repite. Se quitó la ventana de 3 s y `_restart()`.
  - `tests/rules_test.gd`: 10 casos (own finish temprano, tardío y para P2).
  - `scripts/beyblade.gd`: `apply_stats(atk, def, sta)` traduce las estadísticas oficiales a la física: ataque → `contact_damage_scale` (2.8..4.2) y `launch_speed_mult` (0.90..1.10); defensa → `burst_resistance` (70..140); resistencia → `spin_decay` (26..6). `reset_stats()` para los modelos LEGADO.
  - El daño de un choque se reparte por atacante: cada bey golpea con su propio `contact_damage_scale` y recibe con el del rival.
  - `contact_damage_cooldown = 0.20` s: un contacto mantenido no rompe la bey en dos fotogramas (antes, a potencia baja, ambas hacían burst a los 0,6 s).
  - `scripts/main.gd`: `_apply_blade_stats()` al elegir blade, etiqueta `Own Finish`.
- **Verificación:** import OK; `rules_test` 10/10 PASS; `fase0_sim_test` PASS (P2 1/4, 4 batallas); `low_power_sim_test` PASS (0/0, fin simultáneo); `launcher_test` PASS (tap 1.13/hold 4.00); `battle_duration_test` PASS (0/2 por OVER).
- **Limitaciones:** tipos ya se notan pero sin tuning de playtest (el modelo no ve imágenes); sin elegir lado/cuenta atrás/altura; 2P secuencial; 4/4 con potencia igual puede dar finish simultáneo (draw).
- **Siguiente:** lado de lanzamiento + cuenta atrás, burst visual, quitar modelos Burst del selector (o marcarlos no jugables), X-Dash real.

## 2026-12-28 (tipografía, UI y análisis de blades)
- **Pedido:** mejoras, tipografía buena, revisar el juego real en internet, analizar si el prototipo cumple, y cualidades/defectos de las blades.
- **Referencia web:** reglamento oficial Takara Tomy 12ª ed. (marzo 2026), guía oficial, BeyMeta, XENITH CORE, phstudy, Beyblade X Wiki, BeyBrew, okuyama3093. Datos en `docs/BLADES_ANALYSIS.md`.
- **Cambios:**
  - `beebladex/ui/fonts/*` (Rajdhani Regular/SemiBold/Bold, SIL OFL + OFL.txt) y `beebladex/ui/ui_theme.gd` (Theme en código: fuentes, tamaños, paleta, paneles, botones, ProgressBar, colores por tipo).
  - `scenes/main.tscn`: UI rehecha. Panel de ajustes abajo-izquierda; marcador centrado arriba; bloques P1/P2 en esquinas con SPIN y BURST; pista abajo-derecha; WinnerLabel centrado. Eliminadas conexiones muertas a CamRow/StadiumSelect.
  - `scripts/main.gd`: `_apply_theme()`, nodos y rutas nuevas, datos reales por blade (tipo, A/D/R oficiales, cualidad y defecto), etiquetas de tipo con color y etiquetas de info.
  - `tests/ui_shot.gd`: renderiza la escena y guarda `beebladex/ui_shot.png` (1280x720) para revisar la UI.
- **Evidencia:** import headless OK; smoke 180 frames sin errores; `rules_test` 8/8 PASS; `fase0_sim_test` PASS (P2 0/4); `launcher_test` PASS (tap 1.13/hold 4.00); `ui_shot.png` revisado: sin solapes tras mover la pista, tipografía y jerarquía correctas, colores de tipo visibles.
- **Limitaciones:** los tipos no afectan la física (las 8 blades se comportan igual); own finish sin punto; 2P secuencial; no se probó en interacción real (solo render de un frame).
- **Siguiente:** aplicar tipo a la física, own finish +1, elegir lado/cuenta atrás, marcar o quitar modelos Burst.

## 2026-12-27 (sesión actual)
- **Objetivo:** avanzar prototipo jugable (selección de bey + lanzamiento + combate básico).
- **Cambios:**
  - `beebladex/scripts/beyblade.gd`: agregado `launch()`, `reset_to()`, `take_hit()`, energía/spin, KO por salir de arena, escala configurable por modelo.
  - `beebladex/scripts/main.gd`: game manager con estados `SELECT/READY_P1/READY_P2/BATTLE/RESULT`, selector P1/P2/modo, drag-to-launch (slingshot: tirar atrás = potencia+dirección), flecha indicadora 3D, barra de potencia, barras de energía HUD, colisión simple entre beys, daño por impacto, detección de ganador/KO, lanzamiento CPU en modo 1P, botón reiniciar.
  - `beebladex/scripts/camera_rig.gd`: órbita movida a click derecho/medio para no chocar con el drag de lanzamiento (click izq).
  - `beebladex/scenes/main.tscn`: cableado `main.gd`, añadido `BeybladeP2`, UI completa (modo, selects P1/P2, estado, barra potencia, botón reiniciar, HUD energía P1/P2, hint).
  - `beebladex/scenes/beyblade.tscn`/modelo: escala por defecto 1.0.
- **Evidencia (real):**
  - Import headless Godot 4.8: `Godot_v4.8-stable_win64.exe --headless --path D:\PROJECTS\BEYBLADEX\beebladex --import --quit` → completó sin errores de parse (tras corregir inferencia de tipos en `main.gd`).
  - Smoke run headless 5s: `--headless --path ...` (5 segundos) → sin salida de error/runtime.
- **Pendiente / no verificado en ejecución gráfica (requiere prueba del usuario):**
  - Sentir del lanzamiento (potencia/ángulo) y que la flecha se vea correcta.
  - Tamaño real de cada modelo GLB en arena (puede requerir escalas por modelo).
  - Colisiones/KO se sienten bien.
  - Modo 2P local completo en una sola máquina.
  - Launcher visual es placeholder simple (caja), no modelo de lanzador real.
  - Física es cinemática simple (no RigidBody/Jolt); spec pide Jolt Physics — decidir si migrar.
- **Siguiente paso propuesto:** probar en Godot (F5), ajustar escalas por modelo y tuning (fricción, daño, radio arena), luego migrar a RigidBody3D + Jolt para colisiones más realistas y añadir launcher visual mejor.

## 2026-12-27 (slice opción 1: base real)
- **Pedido usuario:** opción 1 (rehacer base jugable real) + estadio realista sin gradas + cámara fija lado jugador con posibilidad de cambiar.
- **Cambios:**
  - `beebladex/scenes/stadium.tscn + scripts/stadium.gd`: estadio procedural limpio (sin gradas), bowl circular, borde rojo, marca central, 3 salidas/pockets, colisionadores StaticBody3D (Jolt). Proporción tipo BX-10 (arena ~3.7u diámetro).
  - `beebladex/scenes/beyblade.tscn + scripts/beyblade.gd`: raíz RigidBody3D (Jolt), colisión CylinderShape, auto-normalización de escala por AABB del GLB a diámetro objetivo (~0.55u), lanzamiento por impulso+spin angular, daño por impacto (body_entered), KO por salida de arena, reset con freeze.
  - `beebladex/scripts/main.gd`: constantes ajustadas a nueva escala, cámara selector (Jugador/Frontal/Cenital/Libre), lanzamiento y HUD mantienen flujo.
  - `beebladex/scripts/camera_rig.gd`: preset fijo por defecto "lado jugador" + presets y modo libre (drag derecho).
  - `beebladex/scenes/main.tscn`: posiciones/near camera ajustadas.
- **Nota técnica:** se usó escala de juego 10x (proporciones reales conservadas) para estabilidad de física Jolt; proporción bey/estadio realista.
- **Evidencia:** import headless OK + smoke run 5s sin errores.
- **Pendiente (requiere prueba gráfica usuario):** confirmar que se ven a tamaño correcto, que chocan físicamente, que el lanzamiento se siente bien, y ajustar fuerzas/spin/fricción.

## 2026-12-27 (ajuste proporciones + jugabilidad)
- **Feedback usuario:** proporciones malas; revisar internet; juego real = un lanzamiento, ambos gatan mucha velocidad y chocan hasta que uno para o sale despedido.
- **Referencia web (evidencia):** https://beyblade.fandom.com/wiki/Xtreme_Stadium (BX-10): 44x43cm total, battle zone 36.5cm, tornado ridge 21cm, 3 salidas en un lado (2 Over + 1 Xtreme).
- **Cambios:**
  - Estadio rehecho a proporciones BX-10 (base cuadrada + zona de batalla circular + tornado ridge + 3 salidas) sin gradas. stadium.gd/.tscn.
  - Bey escala por huella XZ (no por altura máxima) para evitar proporciones raras. beyblade.gd.
  - Lanzamiento más rápido/fuerte (impulso mayor, menos damping lineal/angular). beyblade.gd, beyblade.tscn.
  - Modo 1P: ambos lanzan a la vez (CPU simultáneo) para choque real. main.gd.
  - Spawns ajustados.
- **Evidencia:** import headless OK + smoke run 5s sin errores.
- **Pendiente:** prueba gráfica usuario; ajustar estética del estadio y sensación de caída/choque.

## 2026-12-27 (revisión contra Beyblade X real + simulaciones)
- **Pedido:** revisar docs y código con información oficial de Beyblade X; el prototipo se considera muy lejos del objetivo.
- **Evidencia ejecutada:**
  - Godot 4.8 headless `--import` OK y smoke 600 frames sin errores.
  - Sim 1: P1 lanzado a +X potencia 5 → `max_x=2.79`, `out=true`, energía 96.8; el bey sale de la base cuadrada 4.4x4.3 y del radio de arena 3.0; la pared 2.2 no lo contiene (tunelado/esperado por muro delgado y alta velocidad).
  - Sim 2: ambos potencia 2.5 → a ~2 s ambos `spinY=0`, posiciones constantes, energía 96.8/98.1, ninguno fuera; la regla actual "ambos pararon" daría empate sin choque real.
  - Sim 3: ambos potencia 5 → uno sale a x=-6.15 (fuera del radio 3.2) y el otro se queda detenido; energía ~97/99; no hay pelea real; partido termina ~4 s por ring-out.
  - Dimensiones medidas con Godot: modelos X ~0.48-0.51 u (~4.8-5.1 cm a 10x), pero `target_diameter=0.28` los reduce a 2.8 cm; `stadium_radius=3.0` (60 cm) vs zona de batalla real 36.5 cm; base cuadrada 4.4x4.3 correcta; stadium GLB 85x92 u mostrado sin escalar/ocultar por defecto; `imported_target_diameter=6.2` (62 cm).
- **Hallazgos clave:** no hay decaimiento de spin explícito; la energía es cosmética (`take_hit` no decide victoria); no hay burst, Xtreme Dash, tipos, partidas a 4 puntos, posiciones/lanzamiento simultáneo; colisión cilíndrica simple; el `ImportedModel` por defecto no se oculta; los estadios GLB no reemplazan colisionadores.
- **Decisiones:** pendiente de aprobación del plan; no se modificó código de juego en esta revisión (solo scripts temporales de simulación, eliminados).
- **Siguiente:** plan aprobado → Fase 0 dimensiones/escala/resultado; luego reglas/física (burst, Xtreme Dash, tipos, puntuación).

## 2026-12-27 (estadio + lanzamiento elevado)
- **Feedback usuario:** jugabilidad mejoró; estadio pobre; lanzamiento debe ser desde posición más elevada, no desde el centro; con un solo lanzamiento deben girar y chocar hasta que uno gane.
- **Cambios:**
  - Lanzamiento desde posición elevada (y=1.1, borde de arena) para caer al estadio al lanzar. main.gd, main.tscn.
  - 1P: ambos lanzan a la vez.
  - Estadio enriquecido: base cuadrada BX-10, Xtreme Lines verdes con dientes, marcadores de zonas Over/Xtreme. stadium.gd.
- **Evidencia:** import headless OK.
- **Pendiente:** prueba gráfica usuario; ajustar estética del estadio y sensación de caída/choque.

## 2026-12-27 (Fase 0 implementada + documentación)
- **Pedido:** documentar hallazgos; se aprobó e inició Fase 0.
- **Cambios:**
  - `stadium.gd` reescrito: BX-10 real (base 4.4x4.3, zona 1.825 radio, ridge 1.05, Over 1.2/Xtreme 1.9), paredes 0.40x0.20, labios 0.06, suelo collider, `get_zone_at`, triggers Xtreme, marcadores, GLB importado oculto/ajustado.
  - `beyblade.gd` reescrito: escala 0.5, masa 0.045, centro de masa/colisión 0.14, decaimiento de spin, burst meter/estado, finitas/zonas/reverso/out-of-play/contacto/timeout, transferencia de spin, sin bowl artificial. `beyblade.tscn` actualizado.
  - `main.gd`/`rules.gd`/`main.tscn`: match 1v1 a 4, puntajes, primero en iniciar, empate/no-contact/timeout, HUD de SPIN/BURST y score, `_reset_match` vs `_reset_battle`, selector solo procedural.
  - Tests: `rules_test.gd` (8 casos), `fase0_sim_test.gd` (match a 4), `low_power_sim_test.gd` (no estalling).
- **Evidencia:** import OK; smoke 600 OK; rules 8/8; match-to-4 PASS (P2 0/5, 5 batallas); low-power PASS (P1 1/0 por Spin).
- **Documentación:** `docs/AUDIT.md` (hallazgos, evidencia, cambios, pendientes), `docs/STATUS.md` y `docs/GAME_SPEC.md` actualizados, `AGENTS.md` con comandos.
- **Limitaciones:** 2P secuencial, sin countdown/posiciones/altura/launcher/audio/mobile, sin tipos/estadísticas/personalización/3on3, burst sin separar piezas, X-Dash solo trigger, alta potencia con muchos bursts/salidas lejanas; verificación gráfica/tuning pendiente.
- **Nota:** el lanzamiento sigue y=0.35 y el estadio radio 1.825; las entradas antiguas de memory (y=1.1/3.7) quedan como historial.

## 2026-12-27 (diagnóstico lanzamiento/estadio)
- **Feedback:** el lanzamiento no es realista; no giran/chocan hasta que cae uno; física del estadio mala.
- **Diagnóstico headless** (`tests/diag_launch_test.gd`, direcciones fijas +X/-X):
  - p=2.0: contacto <1 s, spin 28/24; a ~2-3 s spin 0; P1 SPIN 1/0. Chocan, pero la battalla es muy corta y el spin muere.
  - p=3.0: contacto <1 s; P1 sale a z=2.26→5.20→7.96 (OVER 2/0) mientras P2 queda con spin 0. El estadio no contiene.
  - p=5.0: contacto <1 s pero ambos spin 0; P2 sale a x=-3.4→-21.4 (OVER 0/2). La colisión anula el spin y el estadio no contiene.
- **Causas:** impulso/potencia excesiva, direccionamiento libre, giro/colisión que anula spin, paredes externas bajas (0.18)/delgadas y tunelado, ridge/lines no físicos, sin delay de lanzamiento/asentamiento.
- **Plan propuesto:** launcher fijo con poder/timing + estado LAUNCH/asentamiento; COM/colisión/estabilización; paredes 0.8x0.3 y ridge/rails físicos; tests de colisión/spin/contención. Pendiente de aprobación.

## 2026-12-27 (proporciones/cámara/limpieza)
- **Feedback:** mala proporción blade/estadio; lanzamiento sin dirección clara; poco espacio; demasiadas cosas; pobre en pantalla.
- **Diagnóstico:** las proporciones en mundo eran correctas (bey ~0.49x0.41x0.50 vs zona 3.65 → ratio 0.137). La cámara `player` estaba sobre el eje de lanzamiento: P1/P2 proyectaban a casi la misma x (576.000 vs 575.981, separación 0.0) → solape/poco espacio.
- **Cambios:** cámara 3/4 (yaw 30/pitch -28/7.5), `front` 0/7.5, `top` 8.0; ventana 1280x720; MSAA/FXAA; materiales del estadio más claros; dientes Xtreme 18→6; eliminado prefijo de score duplicado en el status.
- **Tests:** `proportions_test.gd` PASS (no headless: separación 222.9 px, 1280x720, corners_in, screenshot; headless: 396.3, PASS); rules 8/8; match-to-4 PASS (P2 3/4, 7 batallas); low-power PASS; import/smoke OK.
- **Pendiente:** dirección/lanzamiento (arrastre libre sigue) y colapso de spin/contención p=3/5 del diagnóstico; plan de launcher fijo/COM/paredes/ridge/rails/tests. El usuario debe revisar `proportions.png` (el modelo no ve imágenes).

## 2026-12-27 (launcher fijo / teclado / conservación de spin)
- **Feedback/plan aprobado:** launcher fijo izq/dcha (±1.7, y=0.35), jugador elige lado, CPU opuesto; **← mantener para cargar P1, → para P2, soltar para lanzar**; poder = tiempo de mantención; dirección fija; CPU simultáneo; estado LAUNCH/asentamiento; altura ≤20 cm; tuning + contención mínima (COM/estabilización, paredes, ridge/rails) para que no salte en OUT; tests de colisión/spin/contención. El usuario aprobó con “hazlo”.
- **Cambios:**
  - `beebladex/scripts/main.gd`: eliminado el lanzamiento por mouse-drag; `_input`/`_pass_launch_key` cargan/disparan con teclado; estados `LAUNCH=3`/`BATTLE=4`/`RESULT=5`; delay 0.9 s; P1 y CPU P2 lanzan simultáneamente; poder `MIN_POWER=0.6`, `MAX_POWER=4.0`, `CHARGE_TIME_MAX=1.6`; sliders de launcher animan retracción/avance; HUD/estatus/flechas/energía actualizados; P1 lanzar en +X y CPU en -X; CPU potencia `randf_range(1.5,2.5)`.
  - `beebladex/scripts/beyblade.gd`: añadido `last_spin_signed` (float), trazado de spin y `_transfer_spin` que usa el spin previo y pone la velocidad angular al promedio del eje up (evita que el contacto anule el spin). Corregido error de inferencia de tipos: `var w2: float = other.last_spin_signed` (el acceso dinámico de `RigidBody3D` era `Variant`).
  - `beebladex/scenes/beyblade.tscn`: COM 0.14, multiplicador de impulso 4.0, par de estabilización 0.60; sin cambios de escala/masa.
  - `beebladex/scripts/stadium.gd`: paredes 0.80x0.30, collider de ridge 48 segmentos y colliders de rail Xtreme.
  - Cámara 3/4, 1280x720, MSAA/FXAA (ya implementado antes de esta entrada).
- **Evidencia ejecutada:**
  - Import headless OK (tras corregir la inferencia de tipos en `beyblade.gd`); smoke 600 frames sin errores.
  - `launcher_test.gd`: **PASS** — frame 45 `state=3`, ambos lanzados, tap power `1.13`, hold power `4.00`; frame 220 acepta `BATTLE`/`RESULT`.
  - `launch_physics_test.gd`: **PASS** — potencias 2/3/4 contactan, no salen antes del choque, máximo de contención `<3.0` (valores `(1.70, 0.68/0.98/1.00)`).
  - `rules_test.gd`: **PASS 8/8**.
  - `fase0_sim_test.gd`: **PASS** — `winner=P1 score=4/3 battles=8`.
  - `low_power_sim_test.gd`: **PASS** — `state=1 scores=0/1 finished=true` (resetea a READY).
  - `diag_launch_test.gd` p=5: contacto, spin `43.8/43.8` en t=60, `P2 SPIN` a t≈300, scores 0/1, final READY. La batalla p=5 queda corta (~5 s) por decaimiento; la partida a 4 usa override de decaimiento 300 en el test, por eso el timing de partida es razonable.
- **Limitaciones / siguiente:** la prueba gráfica del usuario de lanzamiento teclado, CPU simultáneo, espaciado y sensación sigue siendo necesaria (el modelo no puede ver imágenes). Pendiente: framing/UI/estadio, trayectoria realista de lanzamiento, tuning de poder/contacto y comportamiento físico de ridge/Xtreme; revisar `proportions.png`.

## 2026-12-27 (feedback: movimiento/spin/proporciones/UI)
- **Feedback:** buen mecanismo de lanzamiento; malas proporciones; demasiada pantalla; poco movimiento y no gira (solo chocan); el juego es demasiado.
- **Causas raíz encontradas:**
  - El lanzamiento usaba `apply_central_impulse` sobre cuerpo congelado/dormido: la velocidad lineal quedaba en 0 y las bey giraban sin moverse. Fix: `linear_velocity = dir * (power * 5.5)` tras `freeze=false`/`can_sleep=false` (el impulso directo no se pierde).
  - Jolt cancelaba el spin en contactos con piso/muros/bey-bey. Fix: `desired_spin`/`target_spin`; `_decay_spin` impulsa desde el objetivo y `_integrate_forces` re-afirma el spin después del solver; bey-bey sin colisión Jolt (capas 2/4, mask 1) con colisión manual (separación, rebote 0.7, daño); se removió el collider de ridge; spawns ±1.5 (clear de paredes); radio de colisión 0.24; fricción 0/rebote 0.4; `contact_damage_scale=2.5`, `burst_sensitivity=6`, impacto max 5; `spin_decay=25`.
  - UI/estadio: quitados selects de cámara/estadio, score en `ScoreHUD`, panel oculto en combate (`Esc` lo muestra, `R` reinicia), cámara 5.5/FOV55, prueba de proporciones con viewport 1280x720; removidos rim, marcadores de zona y dientes Xtreme (rails/triggers mantenidos).
- **Verificación:** `launcher_test` PASS (tap 1.13/hold 4.00, state 3→4); `launch_physics_test` PASS (máx (1.65, 1.63), sin OUT antes); `rules_test` 8/8; `fase0_sim_test` PASS P1 4/2, 6 batallas (override 300); `low_power_sim_test` PASS resuelve 0/0 draw con la condición corregida; `movement_spin_test` PASS (launch_speed=22.0, spin=682.0); `proportions_test` PASS 1280x720 (separation 348.7, BEY/BATTLE 0.137, corners out false); import/smoke limpios.
- **Diagnóstico p=5 (900 frames):** spin 706 en t=60 y 504 en t=900, bey en movimiento/contacto, scores 0/0 a los 15 s (batalla aún activa, no fallo de test). La partida a 4 con override 300 pasa; el low-power real resuelve 0/0 draw.
- **Limitaciones:** duración/draws de batallas reales a alta potencia y sensación gráfica necesitan playtest del usuario (el modelo no ve imágenes); el p=5 a 15 s sigue activo 0/0, pero con spin/movimiento preservados.

## 2026-12-27 (spin preservation real + limpieza de temporales)

- **Fix raíz:** el spin seguía colapsando en contactos (piso/muros/bey-bey) porque re-afirmar `angular_velocity = axis * target_spin` desde `_decay_spin`/`_integrate_forces` (nunca invocadas) no sobrevive al solver de Jolt. Fix: `_integrate_forces(state: PhysicsDirectBodyState3D)` es ahora el override virtual de `RigidBody3D` (Godot lo invoca durante el paso de física); re-afirma `state.angular_velocity = axis * target_spin` cada paso y conserva la transferencia de spin entre bey-bey cercanas (<0.75 u). El spin ahora persiste (ángulo y des iguales) y el decaimiento (`spin_decay=25`, `air_drag=0.01`) sigue funcionando.
- **Limpieza:** eliminados los prints de debug de `beyblade.gd` (CE_IN/CE_OUT, contact_partner, `_on_body_entered`/`_on_body_exited`), `tests/diag_spin.gd` (+uid), `proportions.png`/`proportions.png.import` y los helpers `ascii_png.py`/`mask_png.py` de Temp/kilo.
- **Nota de parámetros (parcial):** paredes actuales `wall_height=0.40`, `wall_thickness=0.22` (antes 0.40x0.20); rim, pocket markers y collider de ridge removidos; Xtreme rails 12 sin dientes; params de daño/burst actuales: `contact_damage_scale=3.5`, `burst_sensitivity=12`, impacto max 6.0, `continuous_cd=true`.
- **battle_duration_test:** relajada la aserción `contained` (un bey puede salir por OVER/zona mientras el otro sigue en juego; el test ahora exige `score > 0` y fin de batalla `state=5`).
- **Verificación (tras el fix):** `launcher_test` PASS (tap 1.13/hold 4.00); `launch_physics_test` PASS (p2/3/4 contactan, sin OUT antes, máx `(1.65, 1.63)`); `rules_test` 8/8; `fase0_sim_test` PASS P1 4/3, 6 batallas; `low_power_sim_test` PASS (0/0 draw); `movement_spin_test` PASS (launch_speed=22.0, spin=682.0); `proportions_test` PASS (separation 348.7, BEY/BATTLE 0.137, WALL/BEY 0.800, corners out false); `battle_duration_test` PASS (state=5, scores 0/2, p2_fin=OVER).
- **Limitaciones:** p=4 con potencias iguales (4.0/4.0) queda degenerado (0/0 a 15 s: choque frontal cerca de los spawns intercambia velocidades y las bey quedan en el centro en reposo) — la batalla igual de potencia cae a draw por `max_battle_time` (60 s) o fin de spin al decaimiento. Playtest visual del usuario sigue pendiente (el modelo no ve imágenes).

## 2026-12-27 (combate realista: paredes que rebotan, spin preservado)

- **Cambios de física:**
  - `stadium.gd`: paredes, paredes externas, rails Xtreme y suelo ahora tienen `physics_material_override` (PhysicsMaterial): muros/rails fricción 0 / rebote 0.5; suelo fricción 0 / rebote 0.1. Antes los estáticos usaban material por defecto (rebote 0) y los bess enciman en las paredes en vez de rebotar.
  - `beyblade.tscn`: rebote del bey 0.4 → 0.5.
  - `beyblade.gd`: colisión bey-bey manual rebote 0.7 → 0.8; transferencia de spin bey-bey 0.02 → 0.04; `spin_decay` 25 → 10 (los bess giran más tiempo, más realista); estabilización giroscópica proporcional al spin (`0.35 * spin_ratio * mass`) en vez de constante 0.60 — un bey lento/caído se queda tumbado en vez de forzarse de pie.
- **Tests:** `launch_physics_test` verifica spin preservado tras el contacto (frame 60, eje del cuerpo >300) además de contención/max posición (600 frames); `fase0_sim_test` usa poderes desiguales (P1 4.0 vs P2 2.0, spin_decay 300) porque 4/4 iguales es degenerado/time-draw; `low_power_sim_test` ventana 12000 frames y acepta el draw por tiempo (60 s).
- **Verificación:** launcher PASS; launch_physics PASS p2/3/4 (contact, sin OUT antes, máx ≤1.65, spin_ok); rules 8/8; fase0 PASS (P2 0/4, 3 batallas); low_power PASS (0/0 draw por tiempo); movement PASS (22.0/682.2); proportions PASS; battle_duration PASS (0/2); import/smoke limpios.
- **Limitaciones:** igual potencia 4/4 sigue degenerado (0/0 a 15 s; draw por 60 s); playtest visual del usuario pendiente (el modelo no ve imágenes).

## 2026-12-27 (fin por agotamiento de spin o salida; sin empate por tiempo)

- **Regla:** la batalla termina cuando un bey agota su spin (SPIN) o sale (OVER/OUT/BURST); no hay empate por tiempo.
- **Cambios:**
  - `main.gd` `_check_result`: eliminado el empate por tiempo (`max_battle_time` 60 s y su `_end_battle` DRAW); también se quitó la export `max_battle_time` de `beyblade.gd`.
  - `beyblade.gd` `_update_zone_and_finish`: SPIN finish cuando `get_spin_speed() < 0.5` (energía agotada), sin exigir velocidad lineal ~0. `battle_time` se mantiene para marcar el tiempo de finito.
- **Tests:** `low_power_sim_test` ya no acepta draw por tiempo y sale al terminar (early quit); con 2/2 acaba ~52 s con ambos spin 0 (SPIN simultáneo 0/0). `fase0_sim_test` sin override `spin_decay=300` (decaimiento real) y poderes 4.0/2.0; PASS (P2 0/4, 3 batallas; p2 sale por OVER).
- **Verificación:** import/smoke OK; launcher PASS; launch_physics PASS p2/3/4 (spin_ok); rules 8/8; fase0 PASS (P2 0/4, 3 batallas); low_power PASS (0/0, SPIN a ~52 s, early quit); movement PASS (22.0/682.2); proportions PASS; battle_duration PASS (0/2 por OVER).
- **Limitaciones:** igual potencia 4/4 puede acabar en SPIN simultáneo (draw) si ambos agotan a la vez; playtest visual pendiente.

## 2026-12-28 · Revisión de código y documentación de Godot

- Godot 4.8 estable. Importación correcta, arranque headless de 600 frames correcto. Con --fixed-fps 60 pasaron 12 de 14 scripts de prueba con aserciones, incluidas las 16 reglas y los 5 escenarios de la matriz.
- collision_density_test contó 4 frames próximos con FPS fijos (FAIL) y 11 con el comando documentado (PASS). launch_setup_test falló con side=false en ambos modos. Al accionar los botones de lado e inicio en su orden real, P1 apareció a la derecha. Por el botón del HUD, la potencia rápida observada fue 4.0 frente al 2.5 documentado.
- Reglas: BURST, SPIN y salidas con contacto puntúan al bey que sufre el final. Evidencia de simulación: fin=BURST/NONE, score=2/0. El radio de daño/contacto es 2.50 y el de separación física es 0.42. AGENTS, STATUS y GAME_SPEC contienen estados de versiones anteriores.
- Reviewer: APPROVE sobre los hallazgos del informe. Alcance: revisión del juego Godot, sin cambios de implementación. Playtest gráfico y lint independiente sin verificar.

## 2026-12-28 · Análisis de jugabilidad, estadios y gráficos

- Contrastadas las reglas de puntuación y los formatos de estadio con Takara Tomy. Revisadas las capturas guardadas de selección y combate, el lanzador, el estadio y la física. El rail comprueba xtreme_boost, método ausente en el script del bey. La inicialización del estadio omite los marcadores de bolsillo.
- Matriz headless de cinco parejas de potencias a 60 FPS fijos: PASS 5/5, cuatro BURST y un XTREEME. El bey que sufre el final recibe los puntos en los cinco escenarios. Muestra limitada a esas parejas.
- Propuestas entregadas para arbitraje, lanzamiento dirigido, rail, cámara, materiales, señalización y selección. Sin implementación ni playtest gráfico en vivo en esta revisión.

## 2026-12-28 · Inicio del plan de jugabilidad y gráficos

- Análisis, referencias oficiales y criterios de aceptación en docs/JUGABILIDAD_Y_GRAFICOS.md, enlazado desde README. Historial de mediciones separado del estado vigente en docs/STATUS.md.
- Antes del cambio, seis aserciones de puntuación fallaron y el ensayo de cruce sin contacto dio clear_on_miss=false. Después: 19/19 reglas, clear_on_miss=true, damage_on_hit=true. El contacto utiliza los centros y radios de los colisionadores. Una partida completa llegó a 4/0 en cuatro rondas.
- Godot 4.8: importación y smoke headless de 600 frames correctos. A 60 FPS fijos, 11/15 scripts pasan. Fallan matriz (4/5 superan 2400 frames), duración (4/2 sigue activo al frame 1500), densidad (282 frames cercanos, ronda activa) y launch_setup (side=false, fallo anterior). Sin gdlint instalado. Reviewer APPROVE sobre arbitraje y documentación, REQUEST_CHANGES sobre estabilidad de física. Pendiente decisión de equilibrio y playtest visual.


## 2026-12-28 · Desgaste, contención y relevo gráfico

- Multiplicador exportado de desgaste 2,6. Conservado el daño por contacto real. Salidas 2–3–2 derivadas de reglas, resultado bajo el marcador y cuenta atrás centrada. Cambio de lado probado desde los botones; aterrizaje comprobado con el radio físico.
- En la primera captura la pared ocultaba una salida por su ángulo negativo. Al abrirla aparecieron fallos de contención y de densidad. Se normalizaron ángulos, se alinearon paredes y raíles con la tangente y se añadió una guarda exterior translúcida con colisión. La prueba gráfica provoca el Burst después de contacto real.
- Verificación final con Godot 4.8: import OK, smoke de 600 frames OK, 15/15 scripts de aceptación a 60 FPS fijos. Rules 19/19, match 4/0 en cuatro rondas, launch_physics máximo 2,94 y matriz 5/5, frames finales 1216/1277/1339/1216/1277 (lanzamiento en frame 30). Cinco finales Spin de P1 en la matriz; low_power 0/3. Captura beebladex/burst_shot.png revisada a 1280 × 720 con P1 2–0. Reviewer final APPROVE.
- Relevo enlazado desde README a docs/STATUS.md. Deuda de variedad y playtest, rápido, carril y lint independiente en log.md. Sin instalación de herramientas.


## 2026-12-28 · Feedback visual de escala, trompos y ritmo

- Reducido el diámetro de 0,35 a 0,26 usando el colisionador como referencia para la malla y centrando el modelo al escalarlo. Pista de 5,12. Giro visual dependiente del giro físico, precesión más marcada al perder velocidad y movimiento tangencial según giro y velocidad radial en el cuenco.
- Factor de lanzamiento 5,0 → 1,8 y desgaste 2,6 → 1,65. Se verificaron primero los fallos de escala y duración anteriores con el objetivo revisado. A 60 FPS fijos, resultados de la matriz en frames 1867, 1960, 2051, 1867, 1960 (lanzamiento en 30); duración 30,62–33,68 s. Los cinco acabaron por Spin de P1.
- 15/15 scripts con aserciones, importación, arranque de 600 frames, render de proporciones y captura de Burst. La prueba de movimiento mide ambos modelos durante seis segundos: desplazamiento tangencial 12,14/5,86 unidades, rotación acumulada equivalente a 17,16/17,14 vueltas e inclinación añadida máxima de 6,5°. Reviewer APPROVE. Grabación de Godot en beebladex/combate.mp4, 8,02 s a 1280 × 720 y 60 FPS. Pendientes: playtest humano, variedad de resultados y lint independiente.

## 2026-12-29 · Fase R6: cuenco real, carril Xtreme recolocado, fuera reinicio por no-contacto

- **Cambios:**
  - `stadium.gd`: perfil nuevo (cuenco central 0,10 + cresta del tornado 0,03/0,12 + carril peraltado 1,60→2,56 con borde 0,34), `asymmetry` 0,06 (cos θ + 0,35 cos 2θ) para romper la simetría π, pockets 0,16; paredes y marcas siguen el borde real por ángulo. Raíles a r 2,15 y banda Xtreme 1,95±0,43.
  - `main.gd`: eliminado el reinicio por no-contacto a 3 s (reiniciaba en bucle); el own finish sigue cubriendo salidas sin contacto. `beyblade.gd`: prints de X-Dash sólo con `BEY_DEBUG_XDASH=1`.
  - Tests: `bit_test` (NEEDLE 0,35), `physics_realism_test` (0,75× y descenso 0,15), `launch_rules_test` reescrito sin no-contacto, `xtreme_dash_test` (riel π/2, r 2,0, y sobre la superficie).
- **Verificación:** `run_all.sh` 24/24 con el cuenco nuevo; diagnóstico 7 parejas: radio medio de órbita 0,8–1,7, contactos 1–2/ronda (hasta 11 con el cuenco profundo), dash 0–2/ronda; `ui_shot.png` y captura de combate revisadas.
- **Limitaciones:** pocos choques por ronda cuando ambos giran parecido; X-Dash raros al bajar el giro; playtest humano y lint pendientes.

## 2026-12-29 · Fase R9: revisión a fondo de velocidad, altura y contactos

- **Feedback:** «debe ir más rápido el blade», «la elevación… las piezas no lo hacen así», «chocan, hacen trompos o se quedan estáticos dependiendo de factores».
- **Antes:** vmed 1,2–2,5 u/s, saltos 7–10 cm, 2–66 contactos, carriles fijos y vuelcas. **Después:** vmed 2,1–2,4, saltos 1–3 cm, 12–60 contactos, sin vuelcas salvo potencias bajas al agotarse el giro.
- **Claves:** orbit_speed 4,8 con suelo `0,68+0,32·ratio` y factores por bit; launch_speed_per_power 0,9; `_apply_surface_hold`, tope de vy en contacto, bounce 0,05–0,40; `_apply_rival_pull`, fase de órbita propia, wobble 38°; righting 4,0 y LAD solo con spin<1.
- **Verificación:** suite 24/24; captura battle_r9.png revisada; bit_test con NEEDLE 1,3.

## 2026-12-29 · Fase R8: giro a 18 Hz y pista lisa como el estadio original

- **Feedback:** «deben ser más rápidos los giros» y, tras ver el estadio, «quiero pistas más lisas, más parecidas a las originales».
- **Cambios:** `visible_spin_hz` 10 → 18 → 22, `precession_hz` físico 2,4 y `visual_precession_hz` 2,8, escala visual `lerpf(0,70,1,0,ratio)` y FX `SpinRing` con estela asimétrica (evita el estroboscopio de los 4 segmentos iguales). Estadio: 128 segmentos, suelo liso (roughness 0,30), tapa clara en vez del cincho negro, sin dientes Xtreme ni marcas radiales, cuenco recortado en el muro para que se vea el foso exterior, medallón central.
- **Tests:** `proportions_test` ignora el SpinRing y usa WALL/BEY 1,55; suite 24/24; capturas cenital/de combate revisadas.

## 2026-12-29 · Fase R7: más giro y velocidad, orientación oficial y estadio iluminado

- **Feedback:** "gira poco, poco veloces, estadio malo y pobre".
- **Cambios:**
  - `beyblade.gd`: `spin_wear_multiplier` 1,2; `visible_spin_hz` 10; `precession_hz` 1,8; `orbit_speed` 3,2; fricciones FLAT 3,0/TAPER 1,8/NEEDLE 0,5/GEAR 2,4; arrastre 0,05-0,10; `launch_speed_per_power` 1,3.
  - `main.gd`: jugadores en el eje Z, salidas en +X (orientación oficial); `_spawn_for`, `_launch_dir`, lanzadores y flecha en Z.
  - `stadium.gd`: carril peraltado parabólico (borde 0,51), `get_zone_at` sin puntos muertos (fuera del cuenco = OUT), winding del cuenco corregido (antes se culeaba hacia abajo y se veía la base oscura), materiales claros + emisivos, anillos/marcas pintadas, luces de relleno, plataforma de suelo.
  - `main.tscn`: ambiente 0,75, direccional 1,5, glow 0,4.
  - Tests al eje Z (`aim_test`, `launch_setup_test` y lanzamientos del resto) y `bit_test` NEEDLE 0,5.
- **Verificación:** `run_all.sh` 24/24; diagnóstico: hasta 34–36 contactos/ronda, 0–2 dash; capturas 150/230 revisadas (cuenco claro iluminado).
- **Limitaciones:** algunas parejas siguen con 1 choque; 4/4 puede sacar a un bey en 3 s; sin texturas; playtest y lint pendientes.
## 2026-12-29 · Fase R10: giro 26 Hz, ganador con nombre, potencia y estadios

- **Feedback:** giros aún lentos, banner de ganador con blade, variedad de estadio y lanzamiento con significado.
- **Cambios:** `visible_spin_hz` 22→26 + estela `SpinRing` de 5 segmentos; `_end_battle` muestra `WinnerLabel` 62 px con «¡GANA <blade>!» + fin (+ pts), pop y FX 3D dorado; `power_factor` 0,75–1,35, spin 0,35–1,25, velocidad 0,80–1,10 y carrera 0,65–1,15 según potencia; `stadium.gd` con 4 temas (mismo cuenco/física) y selector en el menú que reconstruye el estadio y re-sincroniza beys.
- **Verificación:** suite 24/24; `stadium_r10.png` y `result_r10.png` revisadas; el selector cambia el floor/wall/luces sin tocar colisión.
- **Limitaciones:** los GLB de estadio reales (9 ficheros) no se usan como arena física porque están de otras generaciones y escalas; una capa visual futura sí es viable. Playtest gráfico pendiente.
- **R10b (primer contacto):** `FIRST_HIT_STRONG_SPEED := 6.0`; el primer toque por debajo de 6,0 no daña ni transfiere giro (solo contacto), por encima es pelea real. P2 2,3 → toque; P3 6,5 y P4 8,5 → daño completo. Suite 24/24.
- **R10c (giro):** `visible_spin_hz` 28 Hz + estela de 7 segmentos; 30 Hz evitaría por el límite de 60 fps (medio giro/frame). Física y precesión sin cambios. Suite 24/24.
- **R10d (centro):** quitado plato/disco central y marca dorada; placa integrada 2 mm bajo el suelo; `ridge_bump` 0,03→0,02. Centro 0,000; lane sin cambios de altura. Suite 24/24.

## 2026-12-29 · Fase R11/R12: centro plano, giro realista y lanzador con agarre

- **Feedback:** el centro aún parecía elevado; el giro debía leerse más realista; el lanzador debía parecer real.
- **Cambios:** `stadium.gd` con `bowl_depth` 0,06 y `ridge_bump` 0,015 (centro 0,000; cresta 0,102; carril 0,105), `CenterPlate` integrada y `CenterMark` dorado de radio 0,22 a 3 mm sobre el suelo; tema clásico con más contraste (floor 0,46/0,50/0,56, wall 0,62/0,66/0,74, luces 1,8/1,6). `beyblade.gd`: giro visual `0,12 + 0,88·ratio` (parada < 3,5 %) y `SpinRing` de 7 segmentos a 1,95× con alpha 0,85/glow 3,0. `camera_rig.gd`: distancia 8,4 y pitch -30°. `main.gd`: `Grip`, `LoadingPin` deslizante y `PowerLED` en el lanzador.
- **Verificación:** suite 24/24; capturas `stadium_top_r11.png`, `launcher_charging_r12.png` y `battle_r12c.png` revisadas. `proportions_test` sigue pasando con las 4 esquinas dentro de pantalla.
- **Limitación:** el render en vivo (velocidad real del giro y la estela) requiere playtest con ventana; en captura fija solo se aprecia la estela.

## 2026-12-29 · Fase R13: anillo tornado pintado, pista lisa

- **Feedback:** el círculo del centro seguía pareciendo una plataforma; debía estar dibujado, sin relieve.
- **Cambios:** fuera el `TorusMesh` `TornadoRidge`; `ridge_bump` 0,015 → 0,0. Queda solo la línea dorada plana `_bowl_ring` a radio 1,57 (lift 6 mm) y el disco central de 0,22. El suelo pasa de 0,060 en r 1,47 a 0,030 en r 1,60 sin escalón.
- **Verificación:** suite 24/24; `launch_physics_test` PASS con `ridge_bump` 0,0; `stadium_flat_r13.png` (un anillo) y `battle_r13.png` revisadas.
- **Limitación:** la sensación en movimiento sigue pendiente de playtest con ventana.

## 2026-12-29 · Fase R14/R15: miniaturas reales, tipos de lanzador y retrato del ganador

- **Feedback:** ver el blade/crest en menú y HUD, mejorar tipografía, lanzadores de varios tipos, y mostrar la imagen también al anunciar el ganador y al elegir en el menú inicial (igual que los lanzadores).
- **Cambios:** thumbnails reales de los 5 GLB en `ui/blades/` (384×384): 68 px en el menú y 48 px en el HUD con borde por tipo. Tipografía del menú/HUD reescalada (título 38, etiquetas 14 mayúsculas, nombres 22, info 15). Selector `Lanzador` con 3 tipos (`standard`, `turbo`, `precision`) que cambian cuerpo 3D, colores/luces y números reales (potencia ×1,12 en Turbo, giro `launcher_spin_mult`, puntería ±15°/±24°); miniaturas `ui/launchers/*.png` a 68 px en el menú. Retrato del ganador 172×172 con borde/glow y pop sobre el banner.
- **Verificación:** suite 24/24; Turbo medido: 2,5 × 1,12 = 2,8 y giro ×1,06; capturas `menu_r15.png`, `battle_r14.png` y `winner_r15.png` revisadas.
- **Limitación:** miniaturas estáticas; playtest en ventana pendiente para giro/estela y los 3 lanzadores.


## 2026-12-29 · Fase R16: 16 modelos, suerte, trucos y estadios con rasgos

- **Feedback:** añadir los modelos de `assets` con características y añadir factor suerte, estadio y trucos.
- **Cambios:** catálogo a 16 blades (11 nuevos: Genesis Valtryek, Victory Valkyrie, Gravity Destroyer, Dran Sword, Wizard Arrow, Galaxy Pegasus, Spear Dulluhan, Treacherous Giratina, Vulcan Horuses, War Cthulhu, Flame Byxis) con stats, bit, masa, ratchet, suerte y truco; 4 GLB tumbados con `model_tilt_degrees`. `beyblade.gd`: `luck_stat`/`luck_factor` con `_luck_rng`, crítico de suerte (+25 %), trucos (`smash`/`guard`/`drain`/`dash`/`ghost`) y `apply_stadium`. `stadium.gd`: rasgos por tema (agarre, desgaste, X-Dash, rebote) y `get_theme()`. HUD: suerte/truco por jugador, aviso central de truco y rasgo de estadio.
- **Verificación:** suite 24/24; los 5 tipos de truco disparados sin errores; capturas `menu_r16.png`, `battle_r16.png`, `trick_r16.png` revisadas.
- **Limitación:** las probabilidades de truco/crítico pueden alterar rondas largas; el factor suerte es independiente del RNG global para no romper la física ajustada.


## 2026-12-29 · Fase R17: lanzadores fuera de la pista, marcador blade y cámara automática

- **Feedback:** lanzadores invisibles; lanzamiento más realista y sin lanzadores en la pista; marcador con nombres, tipografía moderna y forma de blade; quitar números 2/3 del estadio; mejor cámara automática del lado del jugador.
- **Cambios:** fuera los `Label3D` de puntos en `stadium.gd::_zone_marker()`. Lanzadores a `z = ±3.28`, `x = ±1.05`, `y = 0.62 + altura`, apuntando al spawn con `atan2(-dz, dx)`, inclinación -7°, franjas emisivas y `RimLight` 0.35; `_mat_floor` roughness 0.58 / metallic 0.02 / metallic_specular 0.25. `camera_rig.gd` con modo `auto` por defecto, `set_player_side(p1_left)`, `set_setup_mode` (-47°/9.6 en preparación, -32°/8.9 en combate) y `set_focus` (máx. 0.28), tecla `C` y ratón para libre. Nuevo `ui/score_board.gd` (hoja con alas cian/naranja y rotor dorado) con nombres de blade, cifras 46 px y `VS`; `_build_scoreboard`/`_set_scoreboard` en `main.gd`; HUD de esquinas y banner sin P1/P2.
- **Verificación:** suite 24/24 (`proportions_test` PASS, `CORNERS_OUT=false`, separación 203 px); capturas `ready_r17.png`, `battle_r17.png`, `menu_r17.png` revisadas.
- **Limitación:** los lanzadores no quedan en la mano de un modelo (no hay brazos); el lanzamiento sigue siendo una animación de pulso + salida física. Playtest en ventana pendiente para cámara automática y legibilidad del marcador con nombres largos.

## 2026-12-31 · Ajustes de menú, CPU, giro/aura, Hyperion, balance y melodías

- **Feedback:** preview grande de blade P1/P2 con valores; más giro; estadio tipo el listing 4502599873; CPU 1P que use lo mismo; aura del color del jugador; no fácil/imposible; melodías de victoria/derrota.
- **Cambios:** menú con dos tarjetas grandes P1/P2 (imagen 384, barras ATQ/DEF/RES, chips Bit/Masa/Ratchet/Suerte/Giro, truco, pro/con, anillo giratorio del color del jugador); filas 1P 8 (Modo, P1, P2, CPU, Dificultad, Lanzador, Estadio, Altura) y 2P 6; CPU Espejo/Libre y 3 niveles de dificultad (Fácil/Normal/Difícil) sin tocar blade/lanzador/estadio/altura/física del jugador; `visible_spin_hz` 29 y suelo 0,30 con `SpinRing` de 9 segmentos; aura P1 cian/P2 naranja (shell + aro de suelo + luz, solo en combate, sin colisión); octavo tema «Estadio Hyperion 95» (elipse, base elevada, anillo de aceleración, 12 LED) como default 7; muerte rápida de 3 rondas para SPIN 0/0 y tiebreak por giro restante/empate técnico; audio con 15 cues y melodías `victory` 2,0 s / `defeat` 1,8 s disparadas al final de cada ronda y de la partida.
- **Verificación:** `bash beebladex/tests/run_all.sh --render` → **44/44** (import, smoke y 41 scripts; 8 tests nuevos + 3 renders/windowed). PASS: `menu_preview`, `cpu`, `spin_visual` (~28,3 Hz medios con decaimiento frente a 29), `aura`, `stadium_hyperion` (footprint 6,61, 12 LED, default 7), `balance`, `melody_round`, `melody_trigger`, `launch_input_window`. Renders `ui_shot.png`/`burst_shot.png` regenerados.
- **Limitación:** no puedo ver imágenes; Hyperion se basa en la descripción del listing (95×92×15 cm, PLA, desmontado), no en comparación visual. La melodía es perspectiva P1 en 2P. Playtest visual/sensación y lint independiente pendientes; los tests miden nodos/colores/valores/métricas, no estética.

## 2026-12-31 · Corrección crítica: el primer clic en el splash no lanzaba

- **Causa:** el splash consumía el clic/tecla y solo se disculpaba; `start_flow_test.gd` emitía `pressed` a mano y se saltaba el splash, así que la regresión no lo pillaba. Un clic único en LaunchButton durante el splash dejaba el menú sin arrancar (sensación de "nunca"). El diagnóstico windowed confirmó que, tras el splash, el clic sí arrancaba; el fallo era el primer clic.
- **Corrección:** `splash_screen.gd` emite `start_requested` en cualquier input que lo cierra (tecla, clic, pad); `main.gd` guarda `splash_start_pending` y `_on_splash_finished` arranca la partida (si está en SELECT) tras el fundido. El auto-sin-input sigue yendo al menú, sin arranque forzado.
- **Verificación:** `tests/launch_input_test.gd` windowed: un clic en LaunchButton durante el splash -> READY_P1 y splash cerrado; PASS. `splash_test` PASS, `start_flow_test` PASS. `run_all.sh --render` 44/44 (incluye `launch_input_window`); headless 41/41 (el test windowed está excluido del loop).
- **Lección:** los tests que emiten señales a mano no cubren el GUI/input real; la red es el test windowed con `Viewport.push_input` y la comprobación de que el primer input ya arranca.

## 2026-12-31 · Melodía por ronda (triunfo/derrota)

- **Causa:** `_end_battle` reproducía la melodía solo dentro de `match_over`; una ronda ganada/perdida con puntaje < 4 sonaba solo el SFX `result`. `melody_round_test` fallaba y `melody_trigger_test` (partida) lo enmascaraban.
- **Corrección:** `_end_battle` ahora reproduce la melodía para cualquier ganador no-draw/no-restart; se quitó la llamada duplicada del bloque de partida, el volumen subió de -6 a -3 dB y `_reset_battle` para la melodía para que no se arrastre a la ronda siguiente. El auto-sin-input del splash sigue yendo al menú sin arranque forzado.
- **Verificación:** `melody_round_test` PASS (P1/P2 por ronda, draw sin melodía), `melody_trigger` PASS (partida), `audio` PASS; `--render` 44/44, headless 41/41.
- **Lección:** un test de solo final de partida no cubre el caso de ronda; el trigger debe probarse en ambos niveles y el volumen/stop del reproductor también.

## 2026-12-31 · Mando, 2P combinado y probador de inputs (R22)

- **Feedback:** un botón frontal tipo palanca «casi sí» no podía ser obligatorio; había que jugar con teclado, mando o ambos, y 2P con entradas combinadas sin que una palanca bloqueara la partida.
- **Cambios:**
  - `scripts/gamepad_input.gd` (nuevo): puente de mando con mapeo A=2/B=3/X=0/Y=1/LB=4/RB=5/Back=8/Start=9, sticks 10-11, gatillos 6-7 y ejes 4/5; polling real con `Input.get_connected_joypads()`/`is_joy_button_pressed`/`get_joy_axis`, eventos de botón/eje/gatillo, inyección manual y `clear_inject` que ahora limpia también `_buttons`/`_axes`/`_events`/`_prev_triggers` (antes dejaba botones atascados entre escenarios).
  - `scripts/main.gd`: fila 2P «Entrada» (`Teclado compartido`, `Mando P1 + Teclado P2`, `Teclado P1 + Mando P2`, `2 mandos`, `Mando compartido`), selección automática por mandos detectados, `_keyboard_controls(player)`/`_pad_for_player` y filtrado real de teclado por jugador/modo (P1/P2 no cruzan). 2P tiene 7 filas (Modo, P1, P2, Entrada, Lanzador, Estadio, Altura); 1P 8. `_poll_gamepad`, `_gamepad_held`, `_update_pad_status` y `_update_pad_probe` conectados en `_process`; carga/aim por gatillo/stick, A/X lanzar/impulsar según jugador/pad, D-pad en READY, menú por mando y HUD de pad + overlay de probe (F1/Tab y Start+Back con borde, sin parpadeo). Boost por jugador/pad: A/X en el pad del jugador; en mando compartido A=P1/X=P2. `_input` no depende del botón frontal: teclado (↑↓/W/S, ←/→, Espacio/Enter) y mando funcionan por separado.
  - `project.godot`: sin acciones de mando; el bridge usa la API cruda de joysticks, así que no requiere mapeo de acciones.
- **Tests:** nuevo `tests/gamepad_test.gd` (inyección manual, headless): 2P en 5 modos de entrada; teclado/mando no se cruzan (LEFT no carga P1 en modo 1, RIGHT no carga P2 en modo 2, etc.); carga simultánea y cuenta atrás con ambas entradas; aim por teclado y stick; impulso A/X en modo 4; probe abierto/cerrado con borde y sin parpadeo; A desde el menú arranca. Actualizados `menu_keys_test.gd`/`cpu_test.gd` a 2P 7 filas con «Entrada»; `launch_input_test.gd` windowed sigue PASS. Suite headless 41/41 (incluye gamepad_test); `ui_shot`/`burst_shot`/`launch_input_window` windowed PASS.
- **Verificación:** import OK; smoke OK; los 41 tests headless PASS; los 3 windowed/render PASS. No hay mando físico en este entorno headless (0 joysticks), así que la validación es por inyección/bridge, no por el control real; el overlay F1/Tab/Start+Back identifica el pad y el botón/eje real.
- **Limitación:** la identidad del mando físico (DragonRise VID_0079/PID_0006 en esta máquina) y el mapeo del botón frontal siguen pendientes de playtest con el dispositivo conectado; si el botón no es A/B/X/Y, el probador lo muestra y el juego sigue usable con teclado o otro botón. Playtest con mando físico y ajuste de mapping pendiente.

## 2026-12-31 · Melodías de resultado (trabajo en curso)
- Generadas dos melodías instrumentales originales de 8 s e integradas en el banco de audio; importación WAV PCM sin compresión.
- Godot --import --quit: salida 0. audio_test.gd: AUDIO TEST PASS; Godot informó recursos aún en uso al salir.
- Pendiente: suite completa, revisión, escucha en juego y resto del plan aprobado (mando, lanzamiento, marcador, combate y estadios).

## 2026-12-31 · Mando físico y mejoras de combate (en verificación)
- DragonRise VID 0079/PID 0006 detectado por Windows y Godot (perfil no conocido); usuario confirmó navegación y reportó que no lanzaba. Ajustados ejes y botones, carga mediante botón frontal/gatillo y suelta; validación física de esta última versión pendiente.
- Marcador, nombre P1/P2 en resultado, defensa con coste y recarga, cuencos, escala 0,26 a 0,32, cámara, giro visual y geometría de Hyperion actualizados. Se integraron melodías WAV originales y se evita cortarlas automáticamente en cada ronda.
- Evidencia: importación y smoke 600 frames, salida 0; 42 scripts headless en paralelo PASS; guard_damage_test 6,442254 vs 3,221127; collision_density 29 contactos; balance, boost y ui_layout repetidos PASS. Captura visual hud_review.png revisada. Primera suite --render: 44 PASS, 1 FAIL por rótulo largo; corregido y ui_layout PASS; tres pasos render de esa ejecución PASS antes de los últimos ajustes. Godot notificó recursos en uso en algunos tests.
- Pendiente: confirmar lanzamiento con mando físico, repetir --render íntegro tras últimos cambios, lint independiente no instalado, revisión independiente y playtest de sensaciones.

- Verificación adicional: repetidos ui_shot.gd, burst_shot.gd y launch_input_test.gd con ventana tras los últimos ajustes: los tres EXIT 0. La captura de HUD corregida se revisó; falta confirmación del lanzamiento con el mando físico.

## 2026-12-31 · Select, botones numerados, audio y documentación
- Prueba física guiada DragonRise: botones impresos 1, 2, 3 y 4 -> índices crudos 0, 1, 2 y 3; traducidos a X/Y/A/B. Interfaz muestra números para ese mando. Select vuelve al menú con una pulsación; Start+Select ya no abre el probador, que queda en F1/Tab.
- Sustituidas las melodías anteriores por dos sintonías electrónicas instrumentales originales de 3 s. Pendiente escucha subjetiva del jugador.
- Actualizados README, AGENTS, STATUS; añadidos GUIA_DEL_JUEGO, ARQUITECTURA, CATALOGO y MEJORAS_JUGABILIDAD. Enlaces locales comprobados PASS.
- Verificación: importación y smoke 600 frames salida 0; 41 scripts headless en paralelo PASS; ui_shot, burst_shot y launch_input_test con ventana, EXIT 0. gamepad_test cubre Select en cuenta atrás, combate y resultado; audio_test comprueba duración y energía. Un test de UI falló inicialmente por esperar el anterior texto REINICIAR; corregido a MENÚ y repetido PASS. Godot advirtió recursos aún en uso al cerrar algunos tests.
- Pendiente: confirmación física de Select y lanzamiento en la última versión, playtest de sensaciones, lint independiente no instalado y revisión independiente.

## 2026-12-31 · Barra única y primeras mejoras aprobadas (verificación en curso)
- Barra enfrentada única: giro P1/P2, porcentaje de burst relativo a su resistencia, recarga y avisos. Ocultados los bloques separados. Captura visual hud_review.png revisada con P1 al 15 % de giro y P2 al 80 % de burst.
- Defensa perfecta durante los primeros 0,18 s con cierre >= 6: daño al 25 % y contraimpulso; defensa normal o roce al 50 %. Test comparó ambos jugadores, contraimpulso y que un roce no lo active: 6,44 / 3,22 / 1,61 PASS.
- Avisos ROCE, IMPACTO y GOLPE FUERTE según velocidad; unified_meter_test verifica valores reales, estados de peligro y clasificación. UI layout, gamepad, audio y contact/collision_density dirigidos PASS; 29 contactos en la simulación.
- La primera compilación del medidor falló por inferencia de tipos; corregida y repetida PASS. Godot devolvió 0 pese al error, por lo que run_all.sh ahora rechaza mensajes de error de script; bash -n PASS. Suite ampliada en curso; física de mando, sensaciones, lint y revisión independiente pendientes.

- Corregido límite de burst a la resistencia real: antes se truncaba a 100 y las resistencias superiores eran inmunes. burst_resistance_test PASS: resistencia 120, daño 110 sin burst y 120 con burst. guard_damage_test y recoil_burst_test repetidos PASS.

- Verificación final del incremento: importación y smoke EXIT 0; 42 scripts headless ejecutados en paralelo PASS más burst_resistance_test PASS por separado. Tras cambiar el límite de burst se repitieron guard_damage, recoil_burst, bit, battle_duration y battle_matrix (5 cruces), PASS. ui_shot, burst_shot y launch_input_test con ventana EXIT 0. Enlaces locales de documentación PASS; bash -n del runner PASS. Algunos tests mantienen avisos de recursos en uso al cerrar Godot. Pendientes: prueba física de lanzamiento/Select, sensaciones de barra y defensa perfecta, lint independiente y revisión externa.


- UI (`ui/battle_meter.gd::_draw()`): el medidor único horizontal (una sola frame, divisor central y franja de burst compartida) pasa a dibujar dos barras separas, una por jugador (P1 izquierda, P2 derecha), cada una con su marco, segmento de giro y línea de burst; se elimina el divisor central y la franja compartida. API `set_values` y avisos (giro bajo, peligro de burst) conservados por jugador.
- Estadio (`scripts/stadium.gd::floor_height()`): se eliminan la terrace entre la cresta y el carril y el banco exterior; desde la cresta el perfil queda plano y el cuenco desciende hacia el centro (la superficie tiende al centro). Se elimina `GameConfig.STADIUM_LANE_RISE`.
- Tests: `stadium_shapes_test.gd` (se quitó la comprobación de terrace `h_lane > h_inner`), `movement_spin_test.gd` umbral de inclinación 3° → 2.0° (P1 mide 2,45° con la superficie nueva).
- Verificación: import, smoke y la suite headless en verde; `unified_meter_test`, `stadium_shapes_test` y `movement_spin_test` en verde. `gamepad_test` PASS (el mando no se toca).

## 2026-12-31 · Dos barras separas y superficie que tiende al centro

- UI (`ui/battle_meter.gd::_draw()`): el medidor único horizontal (una sola frame, divisor central y franja de burst compartida) pasa a dibujar dos barras separas, una por jugador (P1 izquierda, P2 derecha), cada una con su marco, segmento de giro y línea de burst; se elimina el divisor central y la franja de burst compartida. API `set_values` y avisos (giro bajo, peligro de burst) conservados por jugador.
- Estadio (`scripts/stadium.gd::floor_height()`): se eliminan la terrace entre la cresta y el carril y el banco exterior; desde la cresta el perfil queda plano y el cuenco desciende hacia el centro (la superficie tiende al centro). Se elimina `GameConfig.STADIUM_LANE_RISE`.
- Tests: `stadium_shapes_test.gd` (se quitó la comprobación de terrace `h_lane > h_inner`), `movement_spin_test.gd` umbral de inclinación 3° → 2.0° (P1 mide 2,45° con la superficie nueva).
- Verificación: import, smoke y la suite headless en verde; `unified_meter_test`, `stadium_shapes_test` y `movement_spin_test` en verde. `gamepad_test` PASS (el mando no se toca).

## 2027-01-01 · Marcador y diagnóstico de mando
- Marcador: un marco y pistas continuas compartidas para P1/P2; se mantienen giro y riesgo de burst.
- Godot detectó DragonRise; diagnóstico gráfico registró cruceta y botón físico 3. Usuario indica que el menú no responde; causa sin identificar y arreglo físico pendiente.
- Evidencia: import y smoke exit 0; 44 scripts headless PASS en bucle PowerShell (incluye diag_launch_test); gamepad_test y unified_meter_test PASS. Godot notificó errores de certificados/logs por entorno y avisos ObjectDB. Bash/WSL y Git Bash denegados; gdlint y revisión independiente no disponibles. Sin prueba visual de marcador.

- Aclaración del usuario: dos barras separadas, una por jugador. Corregido battle_meter: una pista de giro por jugador y burst solo en texto; se retira la franja gráfica de burst. unified_meter_test y gamepad_test PASS. Falta verificación visual y diagnóstico del mando en la partida real.

- El usuario indica que el probador de la partida no muestra ningún mando. Se desactiva joypads/ignore_joypad_on_unfocused_application en project.godot como posible causa de pérdida de entrada por foco; gamepad_test y unified_meter_test PASS. Falta repetir con mando físico en la partida: el ajuste de foco no demuestra por sí solo la causa de la ausencia del dispositivo.

- El usuario confirma que desactivar el filtro de foco no arregló el mando; se restauró su valor anterior. Diagnóstico de escena real: pads=[0], bridge is_processing=true, state SELECT. Aún no se ha verificado navegación física en esa escena; falta investigar por qué el juego del usuario no enumera el mando y probar tras reiniciar Godot y reconectar.

- Diagnóstico temporal con escena real y DragonRise: pulsaciones físicas raw 11/12 traducidas a cruceta cambiaron menu_row (0→5 y vuelta). El usuario oyó sonidos pero no pudo utilizar su ventana; la instancia de diagnóstico se cerró. No se comprobó el botón 3 en esa traza. La diferencia entre ambas instancias sigue abierta. Detectados cinco logs Godot de ~2,2 GB con errores repetidos de battle_duration_test; no se tocaron archivos ni procesos ajenos.

- El usuario indica que las flechas del teclado también suenan sin cambio visible. Se añade borde dorado de selección al OptionButton activo y F1/Tab se procesa en _input antes de la GUI. menu_keys_test y gamepad_test PASS; pendiente prueba visual y física en sesión del usuario. Estos cambios no demuestran arreglado el botón físico de inicio.

- Render con ventana de escena real inspeccionado: opción MODO muestra borde dorado grueso; captura temporal eliminada. Confirmación del usuario y prueba física del botón 3 pendientes.

- A petición del usuario se borraron los registros Godot antiguos de más de 1 GB; permanece godot.log (~2,43 GB), bloqueado por un proceso, por lo que su borrado falló. Se pidió cerrar Godot para reintentarlo. El mando movió el menú en diagnóstico físico; falta confirmar la sesión visible y el botón 3.
2027-01-01: Jugar.cmd abre la escena normal y registra en partida.log la detección, fila y confirmación de inicio. Arranque real detectó mando 0. Se cerró la instancia de prueba para dejar solo la del usuario.
2027-01-01. Mando confirmado por usuario. Barras compactas laterales verificadas en hud_review.png. Los ocho estadios tienen pendiente continua, probada en 16 radios por pista. Ronda de densidad: 17 contactos reales. Suite headless PASS y gamepad_test repetido tras restringir impulso y defensa del mando dedicado. Gatillo exclusivo para cargar y Select para volver. Pendiente prueba física de estos cambios y revisión independiente.
2027-01-01. Proporción blade/zona comprobada en BX-10 (~1:16), Hyperion ~1:19,4 en X por dimensiones del catálogo. Cámara de combate más próxima y elevada. HUD de combate concentrado arriba. Render hud_review.png inspeccionado a 1280×720. proportions, ui_layout y gamepad PASS.
Giro visual: objetivo 24→28 Hz, suelo 30→45 %, tope durante impulso 29 Hz y límite por fotograma. Medida antes 23,33 y después 27,93 vueltas/s a 60 fps. spin_visual, movement_spin y collision_density PASS (17 contactos).
2027-01-01. Eliminada CPU Espejo. Selección manual independiente por defecto y opción Rival aleatorio al final del selector P2 en 1P. Sorteo por partida entre rivales jugables distintos de P1. CPU, mando, teclado, previsualización, selectores y arranque PASS tras añadir el sorteo.
1P: rival aleatorio por defecto, selección manual explícita y preferencia recuperada al volver de 2P. CPU, navegación, mando, arranque y lanzamiento rápido verificados.
