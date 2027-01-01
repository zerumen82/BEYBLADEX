# AGENTS.md

**Repository:** BEYBLADEX  
**Path:** D:\PROJECTS\BEYBLADEX  
**Status:** Prototipo jugable Godot 4.8, 24 blades y trece estadios. El colisionador actual tiene diámetro 0,32; hay mando y teclado, carga por mantener/soltar, marcador unificado, impulso y defensa, y melodías electrónicas de 3 s. El mando DragonRise físico usa botones 1–4 y Select para volver al menú; la validación física completa del lanzamiento y Select sigue pendiente. Estado verificado en `docs/STATUS.md`; guía en `docs/GUIA_DEL_JUEGO.md`, arquitectura en `docs/ARQUITECTURA.md` y propuestas en `docs/MEJORAS_JUGABILIDAD.md`.

Los incrementos R siguientes son **históricos**: sus cifras y controles pueden haber cambiado; prevalece el estado vigente anterior y `docs/STATUS.md`.

- R2: bits/puntas + masas reales (FLAT/TAPER/NEEDLE/GEAR, 32/53/37,4 g)
- R3: defensa 60–140 + ratchet, recoil por hoja, giro opuesto
- R4: X-Dash piñón-cremallera por dientes del bit con coste de giro y redirección al centro
- R5: altura de lanzamiento 5–20 cm en el menú, 2P simultáneo ←/→ con P2 apuntando con W/S
- R6: cuenco real: cuenco central + cresta baja + carril peraltado con asimetría, Xtreme Line en el carril a r 1,53–2,38, sin reinicio por no-contacto
- R7: giro visible 10 Hz, orbit_speed 3,2, lanzamiento 1,3/potencia, jugadores en Z con salidas a un costado, winding del cuenco corregido y estadio iluminado con anillos, marcas y luces
- R9: blade más rápido (orbit 4,8 y suelo de giro), saltos 1–3 cm, contactos 12–60/ronda con atracción mutua y righting reforzado. Suite 24/24.
- R10: giro 26 Hz con estela de 5 segmentos; ganador grande con blade + FX 3D; potencia ampliada (spin 0,35–1,25, carrera 0,65–1,15, velocidad 0,80–1,10, daño 0,75–1,35); 4 temas de estadio con selector (mismo cuenco/física); suite 24/24.
- R10b: primer toque < 6,0 de cierre sin daño/giro; ≥ 6,0 pelea real. Suite 24/24.
- R10c: giro visual 28 Hz y estela de 7 segmentos; 30 Hz es el límite de 60 fps. Suite 24/24.
- R10d: centro plano sin plato/marcador elevado; placa integrada y cresta 0,02. El lane no se subió. Suite 24/24.
- R8: giro visible 22 Hz (precesión física 2,4 y visual 2,8) con FX SpinRing asimétrico; pista lisa parecida al original (128 segmentos, borde claro, línea Xtreme continua, foso exterior visible, medallón central); muro 0,40x0,19. Suite 24/24.
- R14/R15: miniaturas reales de los 5 blades en menú (68 px) y HUD (48 px), tipografía reescalada, 3 tipos de lanzador con cuerpo/color/números propios (Estándar, Turbo ×1,12 y giro ×1,06, Precisión ±24°), miniaturas de lanzador en el menú y retrato 172×172 del ganador con glow. Suite 24/24.
- R16: catálogo de 16 blades jugables (stats, bit, masa, suerte y truco), factor suerte 0,80–1,20 con crítico, 5 tipos de truco (`smash`/`guard`/`drain`/`dash`/`ghost`) y rasgos físicos por estadio (agarre, desgaste, X-Dash, rebote). Suite 24/24.
Resultados vigentes en docs/STATUS.md; playtest gráfico, audio/mobile/export y Fase 2 quedan pendientes.
- R18/R19: splash animado de arranque (`ui/splash_screen.gd`, 2,5 s o clic/tecla, `boot_splash` nativo), estadio oficial BX-10 Xtreme **procedural** (squircle 2.8, cuenco 0,07, muro 0,42) y **6 pistas** con forma y física propias (Oficial, Clásico, Óvalo Coliseo, Octágono Fortaleza, Velódromo, Búnker) con `boundary_radius(theta)`, cámara escalada por huella (`footprint_radius`) y spawn por pista; en el menú el **status muestra el nombre del elemento** al listar estadio/lanzador/blade (hover del `PopupMenu.id_focused`) y en la arena hay **chip dorado «R · MENÚ» / «R · REINICIAR»**. Tests nuevos: `stadium_shapes_test.gd`, `splash_test.gd`, `ui_selectors_test.gd`. Suite 27/27.
- R20: **SFX procedurales** (`scripts/audio.gd`, 13 efectos sintetizados a 22.050 Hz mono, caché, sin música/himnos; M = silencio; bucle de giro que sigue al trompo más rápido) y **texturas/realismo** (texturas procedurales triplanar de estadio con normal+rugosidad, pulido de materiales de blade con rim/specular, SSAO, ajuste de contraste y RimLight3D). Tests nuevos `audio_test.gd`, `realism_test.gd`.
- R21: **menú por teclado** (↑↓ fila, ←→ valor, Enter/Espacio jugar, fila resaltada y rótulo de teclas), **X-Impulso** en combate (Espacio P1 / Enter P2 en 2P: 2,4 m/s hacia el rival, cuesta 12 % del giro, recarga 2,5 s, medidor y destello), **pista 7 «Diamante Solar»** (rombo, rebote +12 %) y **blade 17 «Nova Lynx 5-80 B»** (malla generada en código con `scripts/proc_blade.gd` vía `proc://`, thumbnail `ui/blades/nova_lynx.png`). R21b tras playtest: giro visible 27 Hz (34 Hz se veía al revés por aliasing a 60 fps), precesión visual 1,6 y aro de giro más marcado; impactos metálicos (parciales inarmónicos) y X-Dash/X-Impulso como latigazo (se quita la cremallera). Tests nuevos `menu_keys_test.gd`, `boost_test.gd`.

- R22 (maquetación y mando visible): el **menú entra entero en 1280×720** (separación 4, título 32 px, estado 42 px, texto de Nova Lynx en una línea), **ayudas de una línea** por estado, **R/Esc con confirmación** de 2 s («R OTRA VEZ = MENÚ»), **resultado sin texto duplicado** (titular 46 px con escala 1,12, retrato a la izquierda y Enter/Espacio para seguir con `_result_continue()` y contador `_result_id`), **marcador de jugador** (`PlayerMarker`: aro + «P1»/«P2», cian/naranja, plano en el suelo, oculto al hacer burst) y splash a «7 pistas · 17 blades». Tests nuevos `ui_layout_test.gd`, `player_marker_test.gd`; suite 45/45.
- R28: `BURST_RESIST_SCALE 0,85` (SPIN 87 % → 56 %, BURST 7,7 % → 38,5 % medido con `tests/diag_finish_mix.gd`), aviso «ÚLTIMA VUELTA» al 20 % de giro, empujón de cámara en golpes fuertes y cámara lenta de 0,45 s al decidirse la ronda. R28b: en READY el **mando lanza con A/X/Start** (`_pad_launch`), porque el gatillo del DragonRise no siempre llega y la ronda 2P se quedaba esperando. Tests `finish_feedback_test.gd`, `pad_launch_test.gd`. Suite 50/50.

- R25/R26: **13 estadios** (`boundary_radius` admite `pentagon`, `hexagon`, `box`, `star` de 5 lóbulos y `cross` de 4 brazos; temas 8–12 con paleta y rasgos propios) y **24 blades** (7 nuevas procedurales desde la tabla `STYLES` de `scripts/proc_blade.gd`: lóbulos, giro, dientes y punta; miniaturas con `tools/gen_blade_thumbs.gd`). Test nuevo `blade_catalog_test.gd`; `stadium_shapes_test` valida polígonos/lóbulos por perfil. Suite 48/48.

## Initialization / Setup

- Godot 4.8 stable (console): `C:\Users\INdaHouse\Desktop\Godot_v4.8-stable_win64_console.exe`.
- Proyecto de juego: `beebladex/` (open with Godot 4.8).
- No hay build/typecheck/npm para el juego. El proyecto raíz tiene un prototipo TS/Electron legacy; no se usa para el juego actual (archive/cleanup en Fase 2).
- No hay repo git inicializado en este workspace.

## Development Workflow

- Editar `beebladex/scripts/*.gd`, `beebladex/scenes/*.tscn`, `beebladex/tests/*.gd`.
- Import/check:
  ```bat
  "C:\Users\INdaHouse\Desktop\Godot_v4.8-stable_win64_console.exe" --headless --path D:\PROJECTS\BEYBLADEX\beebladex --import --quit
  ```
- Smoke 10 s:
  ```bat
  "C:\Users\INdaHouse\Desktop\Godot_v4.8-stable_win64_console.exe" --headless --path D:\PROJECTS\BEYBLADEX\beebladex --quit-after 600
  ```
- Tests (suite completa: import + smoke + 41 scripts headless, incluyendo `gamepad_test`; `launch_input` también pasa headless y va en `--render` como `launch_input_window`, con `timeout` por paso):
  ```bat
  bash beebladex/tests/run_all.sh            # headless
  bash beebladex/tests/run_all.sh --render   # añade ui_shot y burst_shot con ventana
  ```
  `run_all.sh` acepta `GODOT=/ruta/a/godot` y salta `diag_*.gd` (solo trazas; `diag_cross_matrix.gd` imprime la matriz cruzada lado/modelo/potencia). Un test suelto:
  ```bat
  "C:\Users\INdaHouse\Desktop\Godot_v4.8-stable_win64_console.exe" --headless --path D:\PROJECTS\BEYBLADEX\beebladex --fixed-fps 60 --script res://tests/xtreme_dash_test.gd
  ```
- Scripts de aceptación incluyen `rules`, `contact`, `launch_setup`, `launcher`, `start_flow`, `quick_launch`, `aim`, `collision_density`, `battle_matrix`, `movement_spin`, `launch_physics`, `xtreme_dash`, `physics_realism`, `bit`, `recoil_burst`, `proportions`, `gamepad`, `guard_damage`, `menu_keys`, `cpu`, `splash`, audio y UI. Consultar `tests/run_all.sh` para la enumeración real; los diagnósticos `diag_*` no son aceptación.
- Los tests de render (`ui_shot`, `burst_shot`) necesitan ventana (sin `--headless`); en headless fallan por el renderer dummy.
- La simulación headless no sustituye la prueba gráfica; el usuario debe ver proporción, sensación y UI.
- No commitear sin pedirlo. No instalar paquetes sin aprobación.

## What to Expect Next

- Fase R completada (R1–R5). Siguiente: playtest gráfico, audio/mobile/export y Fase 2 (física por piezas, 3on3, cleanup legacy).
- Fase 2: física por piezas, 3on3, cleanup legacy y docs.
- Ver `docs/STATUS.md` (estado vigente), `docs/HISTORY.md` (mediciones anteriores), `docs/AUDIT.md` (hallazgos) y `memory.md` (bitácora).- R11/R12: centro plano con dorado a ras (radio 0,22, 3 mm), cuenco 0,06 y cresta 0,015; giro visual con caída progresiva y parada < 3,5 %; estela de 7 segmentos a 1,95×; cámara 8,4/-30°; lanzador con agarre, pin deslizante y LED; tema clásico con más contraste. Suite 24/24.
- R13: anillo tornado solo pintado (sin toro ni `ridge_bump`, `ridge_bump = 0.0`), una línea dorada plana en r 1,57 y pista continua 0,060→0,030; centro dorado 0,22 a 3 mm. Suite 24/24.
