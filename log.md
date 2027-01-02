## 2027-01-01 - R24: miniaturas de estadio en el menu principal

## 2027-01-02 - R44: rebote en el muro (sfx wall_hit + chispas)

- Cue wall_hit, senal wall_hit en beyblade con enfriamiento, chispas y empujon de camara. Suite 59/59.

## 2027-01-02 - R43: camara lenta en el lanzamiento

- start_slowmo(scale, ms) + 0.55x/480ms al lanzar (solo con ventana). Suite 58/58.

## 2027-01-02 - R42: camara viva (zoom dinamico al choque)

- dynamic_zoom + set_battle_energy + main alimentando con la separacion. Suite 57/57.

## 2027-01-02 - R41: realismo (sombra, desenfoque de giro, chispas, polvo)

- ContactShadow, SpinBlur, ImpactSparks, LandDust, bey_landed. Suite 56/56.

## 2027-01-02 - R40: camara con mando en combate

- zoom_by/orbit_by/cycle_preset + cruceta y stick derecho + teclas +/-. Suite 55/55.

## 2027-01-02 - R39: records persistentes (user://records.json)

- BattleRecords + record_round en _end_battle + panel Acerca de con top de blades. Suite 54/54.

## 2027-01-02 - R38: menu Acerca de + desinstalador registrado

- Fila about (8 filas), panel con version y creditos; Uninstall.exe y clave HKCU Uninstall. Suite 53/53.

## 2027-01-02 - R37: export Windows + instalador con icono

- Plantillas 4.8 instaladas, export_presets.cfg, rcedit, icono propio (PIL), instalador C# self-contained con payload gzip.
- build/BeybladeX.exe 271 MB, build/BeybladeX-Setup.exe 180 MB. Probados los dos.

## 2027-01-02 - R36: Phoenix Wing 9-60 GF (blade 17, modelada y horneada a .scn)

- Bit GF, 17 blades, miniatura 256x256. Suite 52/52.

## 2027-01-02 - R35: salidas reales por estadio; Beystadium (Hasbro) y Wide Xtreme BX-32

- over/xtreme zone cm por tema, cuarta salida en el Beystadium, two new themes (15 total). Suite 52/52.

## 2027-01-02 - R34: fuera blades inventadas; estadios blancos con X-Line verde (BX-10 real)

- 8 blades `proc://` eliminadas -> 16 blades con GLB real. Paleta del estadio oficial segun el BX-10 (blanco + Xtreme Line verde) y por defecto plastico claro. Suite 52/52.

## 2027-01-02 - R32: sin halos (se ven las blades) y estadio de plastico liso

- Estela 6 segmentos suaves, sin SpinBlur, aura mas tenue; grano del estadio fino (0,975) y suelo mate 0,74. Suite 52/52.

## 2027-01-02 - R31b: giro rapido casi toda la ronda (28 -> 11,6 Hz, sin arrastrarse)

- Curva 0,30+0,70*pow(ratio,0,6); halo y estela aguantan hasta el final. Suite 52/52.

## 2027-01-02 - R31: giro visible mas rapido arriba y mucho mas lento abajo

- Curva pow(ratio,1.85): 28 Hz al 100%, 14,5 al 70%, 5,1 al 40%, 1,4 al 20%. Estela y halo de borron modulados por el giro. Suite 52/52.

## 2027-01-02 - R30: marcador por rondas (1 punto por ronda ganada)

- `_end_battle` fuerza points = 1 cuando hay ganador; el final se sigue anunciando en el texto. Partida a 4. Suite 51/51.

## 2027-01-02 - R29: avisos centrados, estela visible, marca de caida, lanzamiento perfecto

- V2 avisos fuera de los medidores; V3 estela 10 segmentos opacos; J1 aro de caida con prediccion del vuelo; J2 banda dorada + PERFECTO/PASADO con +-8% de giro.
- Traza de marcador en partida.log con --traza-mando; diag_pad_flow.gd valida el flujo real de botones A.

## 2027-01-02 - R28b: comprobacion del marcador 2P y aviso al entrar en RESULT

- Partida 2P real (mando + teclado): P1 4-0 y PARTIDA GANADA, marcador correcto; matriz de los cinco finales correcta.
- `_end_battle` oculta el aviso «ULTIMA VUELTA» (se solapaba con el retrato). Test ajustado.

## 2027-01-02 - R28/R28b: mezcla de finales, avisos y lanzar con el mando

- `beyblade.gd`: `BURST_RESIST_SCALE := 0.85`. Medido con `diag_finish_mix`: SPIN 87 % -> 56 %, BURST 7,7 % -> 38,5 %.
- `main.gd`: aviso «ULTIMA VUELTA» (20 % de giro, una vez por ronda), camara lenta de 0,45 s al decidirse con BURST/OVER/XTREEME y `ui_delta` real para la espera del resultado.
- `camera_rig.gd`: `punch()` (empujon en golpes fuertes y en el final) con decaimiento.
- `main.gd::_pad_launch`: en READY el mando lanza con A/X/Start (antes solo el gatillo, que el DragonRise no reporta siempre).
- Tests nuevos `finish_feedback_test.gd` y `pad_launch_test.gd`. Suite **50/50**.

## 2027-01-02 - R25/R26: 13 estadios y 24 blades

- Estadios 8-12: `pentagon`, `hexagon`, `box`, `star` (5 lobulos) y `cross` (4 brazos) en `stadium.gd::boundary_radius`; temas Pentagono Sello, Hexagono Prisma, Caja Fuerte, Estrella Nova y Cruz Grieta.
- Blades 18-24: `proc_blade.gd` con tabla `STYLES` (lobulos, giro, dientes, punta) y 7 modelos nuevos; `tools/gen_blade_thumbs.gd` genera las 8 miniaturas procedurales.
- Tests: `blade_catalog_test.gd` nuevo; `stadium_shapes_test` valida poligonos/lobulos por perfil; `stadium_hyperion_test` a 13. Suite **48/48**.

- `tools/gen_stadium_thumbs.gd`: SubViewport ortografico cenital por estadio -> `ui/stadiums/st_<i>.png` (160 px).
- `main.gd`: iconos en `stadium_select` y `StadiumThumb` de 46 px junto al selector; se actualiza al elegir y al pasar por la lista.
- Test `stadium_thumbs_test.gd`; suite **47/47**.


## 2027-01-01 - R27: melodias 8-bit (pulso, triangulo y ruido)

- `tools/gen_chiptune.py` regenera `audio/victory.wav` (2,6 s), `audio/defeat.wav` (2,3 s) y `audio/fanfare.wav` (3,2 s, nueva).
- `audio.gd`: cue `fanfare` (16 cues). `main.gd`: P1 decide la partida -> `fanfare`; P2 decide -> se queda `defeat`.
- Tests: `_flat_ratio` (0,80 / 0,97 / 0,81 frente a 0,10 de un seno) y `melody_trigger_test` con `fanfare`.
- **Gotcha:** WAV nuevos importados con `compress/mode=2` (QOA) dejan `stream.data` vacio en los tests de forma; hay que poner `compress/mode=0`.


## 2027-01-01 - R23: la peonza se hace grande y el estadio se estrecha

- `GameConfig.ARENA_SCALE = 0.84` en `stadium.gd::_apply_preset` (lados, muro, cuenco, carril y zonas) y colisionador 0,16 -> 0,21 en `beyblade.tscn`; `main.gd` reescala lanzadores y spawn; `launch_spawn_z` con 0,36 de margen.
- **Gotcha:** al subir el radio, la esfera del `CollisionShape3D` (position.y fija 0,16) se enterraba y el trompo dejaba de orbitar; se corrige con `_sync_collider_height()`.
- BEY/BATTLE 0,051 -> **0,098**; WALL/BEY 1,31 -> 0,84; objetivos de `proportions_test.gd` actualizados a lo medido; tests de estadios comparan con las cotas escaladas.
- Suite **46/46**.


## 2027-01-01 - R22b: el resultado ya no depende de una corrutina

- **Bug del usuario:** «cuando termina algun combate a veces si estalla se queda colgado».
- **Causa:** `_end_battle` esperaba 2,5 s con `await get_tree().create_timer(...)` y solo reiniciaba si `my_result == _result_id and state == RESULT and not match_over`; si la guarda fallaba, no habia temporizador que rescatase la ronda.
- **Arreglo:** espera contada en `_process` (`_result_wait`, `_result_pending_sudden`) con vigilante que rearma 2,5 s si falta; `_result_continue`, `_reset_battle` y `_end_battle` desarman/arman la espera de forma explicita.
- **Test:** `result_flow_test.gd` (BURST auto, BURST+Enter, espera perdida, partida ganada por BURST, BURST doble, muerte subita). Suite **46/46**.


## 2027-01-01 - R22: maquetacion del menu, resultado limpio, salida con confirmacion y marcador de jugador

- **Pedido:** tras el analisis de mejoras, arreglar los defectos de UI medidos (panel de 704 px en 680 utiles con el titulo cortado, ResultLabel partido en dos lineas bajo el retrato, ayudas repetidas y R que salia de la ronda al primer roce) y distinguir de un vistazo que peonza es de cada jugador.
- **Menu:** separation 6 -> 4; Title 38 -> 32 px; Subtitle 13 -> 12 px; Status 46 -> 42 px; pro/con de Nova Lynx en una linea. Medido: ningun control sale de 1280x720 ni de 1365x768.
- **Ayudas:** `_update_status()` reescrita con un texto por estado (arreglada la errata «bess»), chip del menu solo en `_refresh_menu_chip()`.
- **Salida segura:** `_request_exit_to_menu()` arma 2 s (`EXIT_ARM_SECONDS`) con chip «R OTRA VEZ = MENU»; el segundo pulso ejecuta.
- **Resultado:** `ResultLabel` oculto con ganador, titular 46 px + escala 1,12, retrato a -226/-54, partida ganada en 3 lineas y empate con rotulo de una linea; `_result_continue()` con Enter/Espacio y guarda `_result_id` contra el temporizador viejo de 2,5 s.
- **Marcador de jugador:** `PlayerMarker` en `beyblade.gd` (toro + `Label3D` «P1»/«P2», cian/naranja, `top_level`, plano en el suelo, oculto al hacer burst). `proportions_test.gd` lo excluye como `SpinRing`.
- **Splash:** «7 pistas · 17 blades».
- **Tests:** nuevos `ui_layout_test.gd` y `player_marker_test.gd`. Suite **45/45**.


## 2026-12-30 · R21 + R21b: teclado, X-Impulso, pista y blade nuevas, giro visible y sonido metálico

- **R21:** menú por teclado (↑↓ fila, ←→ valor, Enter jugar, fila dorada, rótulo `MenuKeys`), X-Impulso en combate (Espacio P1 / Enter P2 en 2P, 2,4 m/s hacia el rival, 12 % de giro, recarga 2,5 s, medidor), pista 7 «Diamante Solar» (rombo, rebote +12 %) y blade 17 inventada «Nova Lynx 5-80 B» (malla procedural `scripts/proc_blade.gd` vía `proc://`, thumbnail `ui/blades/nova_lynx.png`).
- **R21b (playtest):** el usuario pide más giro sobre sí mismas, mejores sonidos, quitar la cremallera e impactos metálicos. Giro visible 34 -> 27 Hz (34 Hz se veía al revés por aliasing a 60 fps), precesión visual 1,6, inclinación 1,8° a giro lleno, aro de giro más largo y brillante; impactos con parciales inarmónicos y clic de ataque; X-Dash y X-Impulso como latigazo (soplido + filo con glide), sin `_ratchet`.
- **Arreglo:** pulido de materiales sobre el material del recurso (sin `surface_override_material` duplicado) -> 0 errores `Parameter "material" is null` en ventana.
- **Tests:** nuevos `menu_keys_test.gd`, `boost_test.gd`; `audio_test.gd` con ZCR/cola/forma. Suite **31/31**.


## 2026-12-28 · Deuda abierta del primer incremento

- Recuperar una duración jugable con contacto físico real. En la matriz a 60 FPS fijos cuatro parejas siguen activas tras 2400 frames. La opción de desgaste de giro requiere decisión de diseño y playtest.
- Actualizar la prueba de cambio de lado al flujo SELECT → Iniciar; actualmente comprueba la posición antes del inicio. La prueba de densidad cuenta frames de proximidad.
- Reconciliar la potencia del lanzamiento rápido (4,0 observada, 2,5 prevista). Implementación gráfica y del carril pendientes según docs/JUGABILIDAD_Y_GRAFICOS.md.


## 2026-12-28 · Actualización tras el ajuste de giro

- Resueltos duración, cambio de lado, contención, señalización de salidas y posición del resultado. Suite a 60 FPS fijos: 15/15.
- Abierto: cinco Spin de P1 en cinco enfrentamientos de la matriz. Comparar resultado al intercambiar lado/modelo y observar combates completos antes de tocar daño. La prueba de densidad sigue midiendo frames de proximidad.
- Continúan pendientes la potencia del botón rápido, el enganche del carril, puntería, playtest humano y lint independiente. Comandos y captura en docs/STATUS.md.


### Tras el playtest de escala y ritmo

La revisión de escala, giro visible y órbitas está implementada. La nueva matriz dura 30,62–33,68 s. Persiste la concentración de resultados Spin de P1; verificar otros emparejamientos y lados. Clip y evidencia en docs/STATUS.md.


## 2026-12-28 · Cierre del incremento 1 (quick launch, FX, X-Dash, docs)

- Cerrados: "Lanzar rápido" entrega 2,5 (`quick_launch_test`); flash del lanzador sale con el disparo real (`launcher_hide_test`); X-Dash operativo con Area3D en capas 2|4 y `xtreme_boost()` (`xtreme_dash_test`); giro muestreado en física; radio de pista con una sola fuente (estadio → bey); `outer_x/outer_z` del estadio con uso real; código muerto del estadio importado y `_build_rim` eliminado.
- Tests deterministas con `seed(1234)` y runner único `beebladex/tests/run_all.sh` (19/19). `docs/STATUS.md` corto + `docs/HISTORY.md` con el histórico.
- Abierto: matriz sesgada (5/5 SPIN de P1, siempre P1 más potente; falta matriz cruzada lado/modelo), defensa con rango 95–100 casi cosmética, puntería, 2P simultáneo, regla de no-contacto, colisión manual en `_physics_process` en vez de `_integrate_forces`, playtest humano, lint independiente (gdlint no instalado), orden de `memory.md`.


## 2026-12-28 · Diagnóstico de matriz cruzada (lado, modelo, potencia)

- `tests/diag_cross_matrix.gd` (12 escenarios, semilla 1234, 2400 frames): sin sesgo de lado (espejos idénticos); potencias iguales → SPIN simultáneo 0/0 a ~33 s (2/2 frame 1977, 4/4 frame 2160); Sol/Sol, Drake/Sol y Sol/Drake dan el mismo resultado en ambos lados y por margen mínimo de giro, sin BURST; el desequilibrio de potencia sí decide (3/1 → 2/0 OVER, 2/3 → 0/1, 3/2 → 1/0).
- Abierto: con potencias iguales la ronda es larga y acaba en empate; los BURST casi no ocurren y la defensa (resistencia a burst 95–100) no pesa; falta decisión de diseño sobre daño/burst antes de tocar la física.


## 2026-12-28 · Puntería implementada

- Resuelto: puntería horizontal ±18° con ↑/↓ en `READY` (`aim_test` PASS; `main.gd`, `main.tscn` con el bloque de carga centrado); cuenta atrás con token `_countdown_id` para que un reset cancele la corrutina pendiente.
- Abierto: equilibrio con potencias iguales (SPIN 0/0 a ~33 s, sin BURST, defensa 95–100; decisión de diseño pendiente), altura de lanzamiento (sin control), CPU sin puntería, 2P secuencial, regla de no-contacto, colisión manual fuera de `_integrate_forces`, playtest humano, lint independiente.


## 2026-12-28 · Fase R1 (base de física real) implementada

- Hecho: cuenco real (trimesh), contactos bey-bey de Jolt con lectura de impacto antes del solver, fuera rebote/teletransporte manuales y fuerzas guionizadas, giro como estado de energía con decaimiento por fricción de punta/LAD, física a 120 Hz, `physics_realism_test` nuevo y suite 21/21; matriz con finales variados (OVER/XTREME/SPIN, 2–26 s).
- Abierto (Fase R): R2 bits/puntas (flat/ball/needle: fricción, altura, flower pattern), R3 masas reales por blade (32/53/37,4 g), recoil, giro opuesto left/right y burst por ratchet con rango amplio de defensa, R4 X-Dash de engranajes con coste de giro, R5 lanzamiento (altura/ángulo/sentido de giro), regla de no-contacto y 2P simultáneo. Playtest gráfico y lint pendientes.


## 2026-12-28 · Fase R2 (bits/puntas y masas reales) implementada

- Hecho: perfiles físicos por bit (FLAT/TAPER/NEEDLE/GEAR) aplicados desde el código del bit de cada blade; masas reales por hoja (32/53/37,4 g); ficha del selector con `· Bit`; `bit_test` nuevo (patrón flor 6,35 u vs 2,30 u del needle, más giro conservado); `movement_spin_test` adaptado a lanzamientos individuales; suite 22/22; `ui_shot.png` revisado.
- Abierto: R3 recoil por hoja/giro opuesto left-right/burst por ratchet (rango de defensa amplio), R4 X-Dash de engranajes con coste de giro, R5 lanzamiento (altura/ángulo/sentido) y reglas (no-contacto, 2P simultáneo). Playtest gráfico y lint pendientes.


## 2026-12-28 · Fase R3 (defensa/ratchet, recoil, giro opuesto) implementada

- Hecho: `burst_resistance` 60–140 + factor por dientes de ratchet; recoil por hoja = rebote físico real del material + absorción/retroceso en el burst; giro opuesto left/right con drenaje y robo de giro; `recoil_burst_test` nuevo; suite 23/23; matriz y cruzada con finales variados (OVER/SPIN, 4–26 s).
- Abierto: R4 X-Dash de engranajes (v = ω·r, coste de giro, redirección al centro, frontal no engancha), R5 lanzamiento (altura/ángulo/sentido de giro), regla de no-contacto, 2P simultáneo, playtest gráfico y lint.


## 2026-12-28 · Fase R4 (X-Dash de engranajes) implementada

- Hecho: dientes de piñón por bit (16T/12T/10T/sin engranaje), `v_dash` proporcional a dientes y giro, coste de giro por energía ½mv² (16T ~2,7× el de 10T), redirección radial al centro, frontal/sin-engranaje/giro bajo/cooldown no enganchan; `xtreme_dash_test` reescrito; suite 23/23; dash real observado en diagnóstico y matriz variada.
- Abierto: R5 lanzamiento (altura/ángulo/sentido de giro), regla de no-contacto a 3 s, 2P simultáneo, audio/mobile/export, playtest gráfico y lint.


## 2026-12-28 · Fase R5 (lanzamiento/reglas y 2P simultáneo) implementada — Fase R completa

- Hecho: altura de lanzamiento 5–20 cm en el menú (≤20 cm), 2P simultáneo (←/→ cargan a la vez, cuenta atrás al soltar ambos, P2 apunta con W/S, Lanzar rápido lanza ambos), regla de no-contacto a 3 s (reinicio sin puntos), `launch_rules_test` nuevo y `aim_test` adaptado; suite 24/24; capturas `ui_shot` y READY 2P revisadas.
- Abierto: playtest gráfico de toda la Fase R; audio/mobile/export; Fase 2 (física por piezas, 3on3, cleanup legacy); lint independiente (gdlint no instalado); sin blades left-spin jugables.
- R6 (cuenco real y carril Xtreme recolocado) implementada: perfil de cuenco con carril peraltado y asimetría, banda Xtreme en r 1,53–2,38, fuera el reinicio por no-contacto, tests adaptados, suite 24/24; pendiente playtest gráfico.
- R7 (sensación de velocidad/giro, orientación oficial Z y estadio iluminado con color): giro visible 10 Hz, orbit_speed 3,2, lanzamiento 1,3/potencia, salidas a un costado, winding del cuenco corregido, materiales/anillos/luces; suite 24/24; pendiente playtest.
- R8: giro visible 22 Hz (precesión física 2,4 y visual 2,8) con FX SpinRing asimétrico; pista lisa parecida al original (128 segmentos, borde claro sin cincho negro, sin dientes Xtreme ni marcas radiales, foso exterior visible y medallón central); muro 0,40x0,19; proportions_test ajustado; suite 24/24.
- R9: blade más rápido (orbit 4,8, suelo de giro, factores por bit), saltos 1–3 cm (surface hold + tope vy + bounce bajo), contactos 12–60/ronda (atracción mutua, fase propia, wobble 38°) y righting 4,0; suite 24/24.
- 2026-12-29 · Fase R10: giro 26 Hz con estela más larga, banner «¡GANA <blade>!» a 62 px + FX 3D, potencia ampliada (spin 0,35–1,25, carrera 0,65–1,15, velocidad 0,80–1,10, daño 0,75–1,35) y 4 temas de estadio con selector (misma geometría/física). Suite 24/24; capturas stadium_r10/result_r10 revisadas.
- 2026-12-29 · Fase R10: giro 26 Hz con estela de 5 segmentos, banner «¡GANA <blade>!» a 62 px + FX 3D, potencia ampliada (spin 0,35–1,25, carrera 0,65–1,15, velocidad 0,80–1,10, daño 0,75–1,35) y 4 temas de estadio con selector (misma geometría/física). Suite 24/24; captura stadium_r10 revisada.
- 2026-12-29 · R10b: primer choque con cierre < 6,0 es toque (sin daño/giro); ≥ 6,0 daño completo y puede cerrar. P2 2,3 toque, P3 6,5 y P4 8,5 completos. Suite 24/24.
- 2026-12-29 · R10c: giro visual 28 Hz (límite legible a 60 fps) y estela de 7 segmentos; física/precesión intactas. Suite 24/24.
- 2026-12-29 · R10d: centro plano (quitado plato/marcador dorado, placa 2 mm bajo el suelo, cresta 0,02). El lane no se subió. Suite 24/24.

- 2026-12-29 · R11/R12: centro plano con dorado a ras (radio 0,22, 3 mm), cresta 0,015 y cuenco 0,06; giro visual con caída progresiva y parada < 3,5 %; `SpinRing` 7 segmentos a 1,95×; cámara 8,4/-30°; lanzador con `Grip`, `LoadingPin` deslizante y `PowerLED`; tema clásico con más contraste y luces 1,8/1,6. Suite 24/24; capturas `stadium_top_r11.png`, `launcher_charging_r12.png`, `battle_r12c.png`.

- 2026-12-29 · R13: anillo tornado solo pintado (fuera toro de 2 cm y `ridge_bump` 0,0); una sola línea dorada plana a radio 1,57; centro 0,060→0,030 sin escalón. Suite 24/24; capturas `stadium_flat_r13.png` y `battle_r13.png`.

- 2026-12-29 · R14/R15: miniaturas reales de blades (menú 68 px y HUD 48 px), tipografía reescalada, 3 tipos de lanzador con cuerpo/color/números propios (Estándar, Turbo ×1,12 y Precisión ±24°), miniaturas de lanzador en el menú y retrato 172×172 del ganador con glow. Suite 24/24; capturas `menu_r15.png`, `battle_r14.png`, `winner_r15.png`.

- 2026-12-29 · R16: 16 blades jugables (11 nuevos con stats, bit, masa, suerte y truco), modelos de pie tumbados, factor suerte 0,80–1,20 con crítico, 5 tipos de truco con aviso central y rasgos físicos por estadio (agarre/desgaste/X-Dash/rebote). Suite 24/24; capturas `menu_r16.png`, `battle_r16.png`, `trick_r16.png`.

- 2026-12-29 · R17: lanzadores fuera de la pista (z ±3.28, x ±1.05, luz y franjas), sin números 2/3 en el estadio, marcador blade (`ui/score_board.gd`) con nombres de blade y cifra 46 px, cámara automática del lado de P1 (-47°/9.6 en preparación, -32°/8.9 en combate, foco suave, C cicla), suelo sin deslumbramiento. Suite 24/24; capturas `ready_r17.png`, `battle_r17.png`, `menu_r17.png`.

- 2026-12-29 · R18/R19: splash animado (2,5 s o clic/tecla) con `boot_splash` nativo; estadio oficial BX-10 Xtreme generado en código (squircle 2,8, huella 3,08×3,01, cuenco 0,07, muro 0,42) y 6 pistas con forma/física propias (Oficial, Clásico, Óvalo Coliseo, Octágono Fortaleza, Velódromo, Búnker) con `boundary_radius(theta)`, colisión de muro por forma y cámara escalada por huella; nombre del elemento en el status al listar estadio/lanzador/blade (hover `id_focused`); chip dorado «R · MENÚ» / «R · REINICIAR» en la arena. Tests nuevos `stadium_shapes_test`, `splash_test`, `ui_selectors_test`; `contact_test` a potencia 4,0 (R10b: el cruce a 3,0 cae en 5,4 m/s, umbral 6,0). Thumbnail en las listas: OptionButton con icono de 36 px (blades y lanzador) y vista previa del marco grande al pasar por la lista (vuelve al cerrar). Layout del menú: Status con 46 px reservados y separación del VBox 8→6. Suite 27/27; capturas `splash_r18.png`, `menu_r18.png`, `menu_r18_estadio.png`, `ready_r18_*.png` (6), `battle_r18_official.png`, `battle_r18_oval.png`.
