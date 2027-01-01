# BEYBLADEX — Historial de fases y mediciones

Cifras y decisiones de versiones anteriores. El estado vigente está en [STATUS.md](STATUS.md).

## Relevo 28 dic (escala 0,26 · desgaste 1,65 · 15/15)

**Punto de partida.** Godot 4.8, juego en `beebladex/`. El árbitro concede los puntos al rival del bey derrotado. El daño exige contacto entre colisionadores. El multiplicador de desgaste de giro está en 1,65 y mantiene el efecto de la resistencia de cada blade. La geometría del estadio alinea los tramos con el carril, abre las tres salidas y contiene rebotes con una guarda exterior translúcida de altura 2,0.

**Movimiento.** Diámetro visible 0,26 frente a 5,12 de pista (5,1 %). Velocidad de lanzamiento proporcional a potencia con factor 1,8. La componente tangencial depende del giro; la representación del modelo conserva la inclinación física y hace visibles el giro y el bamboleo. En seis segundos se midieron unas 17 vueltas visuales equivalentes y una inclinación máxima añadida de 6,5°. [Vídeo del combate a velocidad normal](../beebladex/combate.mp4).

**Pantalla.** Las salidas muestran 2–3–2 con el valor tomado de las reglas. El resultado aparece bajo el marcador y el centro queda libre para el combate y la cuenta atrás. La [captura de Godot a 1280 × 720](../beebladex/burst_shot.png) muestra P1 2–0 tras provocar un Burst de P2 después de contacto real.

**Verificación.** Importación y arranque de 600 frames correctos. Pasaron 15/15 scripts con aserciones a 60 FPS fijos, incluidas 19 reglas, cruce sin daño, impacto con daño y partida completa. Los cinco escenarios de la matriz terminaron por Spin entre 30,62 y 33,68 s desde lanzamiento. La contención registró un máximo absoluto de 2,41 unidades en X. El test de cambio de lado usa los botones del menú y comprueba el radio jugable en el aterrizaje. Reviewer: APPROVE sobre este incremento. Falta lint independiente; gdlint no está instalado.

**Para retomar.** Hacer un playtest con ambos lados y varios modelos. Revisar si se entiende el 2–3–2, si el final queda visible en movimiento y si se repite demasiado Spin. En la matriz los cinco resultados fueron P1 +1, y low_power terminó 1–0. Antes de retocar daño o geometría, comparar la distribución por modelo, lado y potencia. Siguen abiertos el X-Dash (falta el método de aceleración en el bey), la puntería y el rápido (entrega 4,0; se preveía 2,5). El resto de propuestas está en el [análisis de jugabilidad y gráficos](JUGABILIDAD_Y_GRAFICOS.md).

## Referencia real (Beyblade X)
- Estadio BX-10: 44x43 cm, zona de batalla 36.5 cm diámetro, ridge 21 cm, 2 Over de 12 cm + 1 Xtreme de 19 cm, 3 salidas en un lado; Xtreme Lines activan X-Dash.
- Reglas: primero a 4 puntos (configurable); Xtreme 3, Over 2, Burst 2, Spin 1; reverse si el bey vuelve; empate si ambos marcan a la vez; no-contact en 3 s para Over/Burst/Xtreme reinicia; campeonatos 3on3, este prototipo es 1v1.
- Lanzamiento real: ambos a la vez en “3,2,1 Go Shoot”, altura <=20 cm, posiciones fijas. El prototipo usa arrastre y 2P secuencial (pendiente).
- Piezas/types: Blade/Ratchet/Bit; tipo por Bit; Ataque > Stamina > Defensa > Ataque; Balance neutral. Peso real ~45 g total.

## Fase 0 implementada (headless-verificada)
- `stadium.gd`: procedural BX-10 real (base 4.4x4.3, zona 1.825 radio, ridge 1.05, Over/Xtreme, paredes gruesas, suelo collider, marcadores, triggers Xtreme). El GLB crudo se oculta por defecto; el selector solo ofrece procedural hasta Fase 2.
- `beyblade.gd` / `beyblade.tscn`: escala 0.5, masa 0.045, colisión 0.25/0.40/y=0.20, decaimiento de spin, burst meter/estado, finitas por zona/Spin/Burst, reverso, out-of-play, contacto/timeout, transferencia de spin; sin bowl artificial.
- `main.gd` / `rules.gd` / `main.tscn`: match 1v1 a 4, puntajes, primero en iniciar, empate simultáneo, no-contact restart, HUD SPIN/BURST, label de score, botón “Nueva partida”; `_reset_match` vs `_reset_battle`.
- Tests: `rules_test.gd` 8/8; `fase0_sim_test.gd` match a 4 PASS; `low_power_sim_test.gd` PASS (no estalling); import y smoke 600 frames sin errores de script.

## Limitaciones conocidas (Fase 1/2)
- 2P sigue siendo secuencial; falta lanzamiento simultáneo con 2 dispositivos.
- Sin countdown/posiciones/altura real de lanzamiento, launcher animado, audio, touch/mobile o export.
- Burst visual oculta el modelo; falta separar piezas/efectos. X-Dash es boost por trigger, no engranajes completos.
- Sin tipos/estadísticas/matchups, personalización, peso/inercia por modelo o 3on3.
- Alta potencia: muchos bursts y beys que salen muy lejos; ajustar paredes/velocidades/sensibilidad. La verificación gráfica y el tuning de sensación quedan para el usuario.
- Los estadios GLB siguen usando colisionadores procedurales (no se ofrecen en el selector).

## Estado final 2026-12-28
- Dimensiones: estadio 1.4x (outer 3.08x3.01, battle 2.56, ridge 1.47, Over 1.68, Xtreme 2.66, paredes 0.56x0.31), blade 0.35 (colisión/y 0.175), spawn 2.3, lanzador 2.6/base 0.45, cámara 9.0/fov 50.
- Lanzador: procedural (42 meshes) con slider, gatillo, chorro/anillo/luz de carga. Se oculta al lanzar (`launched`) y al caer las hojas (`is_burst`/`out_of_play`), y reaparece en `_reset_battle`. `tests/launcher_hide_test.gd` PASS (burst, reset y pantalla de combate).
- Verificación final: rules 16/16; launcher PASS; launcher_hide PASS (SELECT→READY HUD/charge→oculto al lanzar/reset); launch_physics max ≤2.48; proportions 0.068/1.60/0.057; low_power 2/0; movement spin 932; battle_duration PASS; matrix PASS 5/5 (2/1 1422 2/0, 3/2 737 2/0, 4/3 520 0/3, 4/1 566 0/2, 4/2 391 2/0); collision_density PASS (10 contactos reales en 3/2); low_spin_fall PASS; start_flow PASS (SELECT→READY HUD/charge→carga/soltar→3-2-1→BATTLE/lanzadores ocultos); fase0 P1 4/0 en 2; import/smoke OK; renders regenerados (rojos 0/26 px, sin recuadros).
- Limitaciones: 2/1 ~24 s; 4/2 ~6.5 s es el más rápido; 4/1 ~9.4 s, 3/2 ~12.3 s, 4/3 ~8.7 s; 1.0/1.0 y 0.8/0.8 siguen largos sin finalizar en 2400 frames. Release height 2.0 vs lanzador bajo; coherencia visual pendiente. Playtest gráfico pendiente.

## Feedback 2026-12-28 (menú/HUD, lanzador al lanzar, colisiones, spin a 0)
- **Pedido:** el menú de blade/estado debe ir en otra pantalla; en combate deben verse las barras de energía y el resto; el lanzador debe ocultarse al lanzar; más colisiones; al quedarse sin velocidad, dejar de girar y caer.
- **Cambios:**
  - `main.gd`: pantalla de menú/estado. En `SELECT` muestra `MenuBackdrop`+`Panel` (blade/modo/marcador) y oculta HUD; en `READY_P1/P2` oculta el panel/menú y muestra HUD con `ChargeBar`/`ChargeStatus` para cargar dentro de la arena; en `LAUNCH/BATTLE/RESULT` HUD con energía/burst/marcador. Arranque `SELECT`; 1P `_start_match()`→`READY_P1`; carga con ←/→ y suelta para 3-2-1/lanzamiento; “Lanzar rápido” (2.5) alternativa; 2P secuencial. `_reset_match()`→`SELECT`/marcador 0; `_update_ui_screen()` cambia de pantalla según estado. El botón Lanzar rápido está en el HUD/READY; Esc se eliminó (R = menú).
  - `main.gd`: `_launcher_hidden()` incluye `launched`; el lanzador desaparece al lanzar/caer y reaparece al resetear. Tests `launcher_hide_test` (SELECT→READY HUD/charge→burst oculto→reset→launch HUD) y `start_flow_test` (Iniciar→READY HUD/charge→←/soltar→3-2-1→BATTLE, lanzadores ocultos).
  - `beyblade.gd`: lanzamiento 5.5→5.0; daño con split: tope 2.4 para potencia ≥3.0 y 3.0 para <3.0, `power_factor` 0.90-1.10; alarga 4/1-4/2 y mantiene 2/1 finito. `_low_spin_time`/`_topple_axis`/topple spin<2; tests `collision_density_test` (10 contactos) y `low_spin_fall_test`.
- **Verificación:** suite completa verde; matrix 5/5 (2/1 1422 2/0, 3/2 737 2/0, 4/3 520 0/3, 4/1 566 0/2, 4/2 391 2/0); collision_density 10; low_spin_fall/start_flow/launcher_hide PASS; low_power 2/0; launch_physics ≤2.48; renders regenerados sin recuadros grandes.
- **Limitaciones:** 2/1 ~24 s; 4/2 ~6.5 s es el más rápido; 1.0/1.0 y 0.8/0.8 largos; playtest gráfico/sensación pendiente.

## Launcher fijo / teclado (2026-12-27)
- Launcher fijo P1 izq (±1.7, y=0.35) y CPU/P2 dcha; jugador elige lado; **← mantener para cargar P1, → para P2, soltar para lanzar**; poder = tiempo de mantención (`MIN_POWER=0.6`, `MAX_POWER=4.0`, `CHARGE_TIME_MAX=1.6`, delay 0.9 s); dirección fija; CPU simultáneo (`randf_range(1.5,2.5)`).
- `main.gd`: eliminado el lanzamiento por mouse-drag; estados `LAUNCH=3`/`BATTLE=4`/`RESULT=5`; sliders/animaciones de launcher; HUD/estatus/flechas/energía; P1 +X, CPU -X.
- `beyblade.gd`: `last_spin_signed` y `_transfer_spin` conservan el spin previo y ponen la velocidad angular al promedio del eje up; corregida la inferencia de tipos (`var w2: float = other.last_spin_signed`) para que el script compile.
- `beyblade.tscn`: COM 0.14, multiplicador de impulso 4.0, par de estabilización 0.60. `stadium.gd`: paredes 0.80x0.30, collider de ridge 48 segmentos y colliders de rail Xtreme.
- Verificación: import OK; smoke 600 OK; `launcher_test` PASS (frame 45 `state=3`, ambos lanzados, tap 1.13, hold 4.00, frame 220 acepta BATTLE/RESULT); `launch_physics_test` PASS (p2/3/4 contactan, no salen antes, contención `<3.0`; máximo `(1.70, 1.00)`); rules 8/8; `fase0_sim_test` PASS (P1 4/3, 8 batallas); `low_power_sim_test` PASS (0/1 finished y reset READY); `diag_launch_test` p=5 muestra spin `43.8/43.8` en t=60, P2 SPIN a t≈300, scores 0/1, final READY.
- Limitaciones: p=5 termina en ~5 s por decaimiento de spin; la prueba gráfica del usuario (lanzamiento, CPU simultáneo, espaciado, sensación) y el framing/UI/estadio/trayectoria quedan pendientes. El modelo no puede ver imágenes; revisar `proportions.png`.

## Fix de feedback: movimiento/spin/proporciones/UI (2026-12-27)
- Lanzamiento: `linear_velocity` directo (`dir * power * 5.5`) tras descongelar; el impulso anterior se perdía en cuerpo dormido/congelado.
- Spin: `desired_spin`/`target_spin`; `_decay_spin` desde el objetivo y `_integrate_forces` re-afirma tras Jolt; bey-bey sin colisión Jolt (capas 2/4/mask 1) + colisión manual (rebote 0.7/daño); ridge collider removido; spawns ±1.5; radio 0.24; fricción 0/rebote 0.4; daño 2.5/6/impacto max 5; `spin_decay=25`.
- UI/estadio: sin selects de cámara/estadio, score en HUD, panel oculto en combate (`Esc`/`R`), cámara 5.5/FOV55, viewport de prueba 1280x720, sin rim/markers/dientes Xtreme.
- Tests: launcher PASS; launch physics PASS (máx (1.65, 1.63)); rules 8/8; fase0 PASS P1 4/2, 6 batallas (override 300); low_power PASS resuelve 0/0 draw (condición corregida); movement/spin PASS (launch_speed=22.0, spin=682.0); proportions PASS 1280x720 (separation 348.7, ratio 0.137, corners false); p=5 diag 900: spin 706→504, movimiento/contacto, 0/0 a 15 s (activo).
- Siguiente: playtest visual del usuario de duración/draws de batallas reales, sensación y UI; el modelo no ve imágenes.

## Corrección de proporciones/cámara/limpieza (2026-12-27)
- Las proporciones en mundo eran correctas (bey 0.49x0.41x0.50 vs zona 3.65 → 0.137). El problema era la cámara sobre el eje de lanzamiento: P1/P2 proyectaban a la misma x (576.000 vs 575.981).
- Cámara 3/4 (yaw 30/pitch -28/7.5), ventana 1280x720, MSAA 2x + FXAA, materiales más claros, dientes Xtreme 18→6, score duplicado en el status eliminado.
- `proportions_test.gd` PASS (no headless: separación 222.9 px, 1280x720, corners_in, screenshot; headless: 396.3). Rules 8/8; match-to-4 PASS (P2 3/4, 7 batallas); low-power PASS; import/smoke OK.
- Pendiente: dirección/lanzamiento y colapso de spin/contención p=3/5; plan de launcher fijo/COM/paredes/ridge/rails/tests. El usuario debe revisar `proportions.png`.

## Spin preservation real + limpieza (2026-12-27)
- Fix raíz: el spin seguía colapsando en contactos (piso/muros/bey-bey). `_integrate_forces(state: PhysicsDirectBodyState3D)` es ahora el override virtual de `RigidBody3D` (invocado por Godot durante el paso de física) y re-afirma `state.angular_velocity = axis * target_spin` cada paso; conserva la transferencia de spin entre bey-bey cercanas (<0.75 u). El spin persiste y el decaimiento (`spin_decay=25`) sigue funcionando.
- Limpieza: eliminados los prints de debug de `beyblade.gd` (CE_IN/CE_OUT, contact_partner, body_entered/exit), `tests/diag_spin.gd` (+uid), `proportions.png`/`proportions.png.import` y helpers `ascii_png.py`/`mask_png.py` de Temp/kilo.
- `battle_duration_test` relajada: la aserción `contained` se quitó (un bey puede salir por OVER/zona mientras el otro sigue en juego).
- Parámetros actuales: paredes `wall_height=0.40`, `wall_thickness=0.22`; rim/pocket/ridge-collider removidos; Xtreme rails 12 sin dientes; daño/burst: `contact_damage_scale=3.5`, `burst_sensitivity=12`, impacto max 6.0, `continuous_cd=true`.
- Verificación: launcher PASS (tap 1.13/hold 4.00); launch physics PASS (p2/3/4, máx `(1.65, 1.63)`); rules 8/8; fase0 PASS (P1 4/3, 6 batallas); low_power PASS (0/0 draw); movement/spin PASS (launch_speed=22.0, spin=682.0); proportions PASS (separation 348.7, BEY/BATTLE 0.137, WALL/BEY 0.800); battle_duration PASS (state=5, scores 0/2, p2_fin=OVER). p=4 con potencias iguales (4.0/4.0) queda degenerado (0/0 a 15 s) — la batalla igual de potencia cae a draw por `max_battle_time` (60 s) o fin de spin.
- Siguiente: playtest visual del usuario (el modelo no ve imágenes).

## Combat realism pass (2026-12-27)
- Paredes, paredes externas, rails Xtreme y suelo ahora tienen `physics_material_override` (muros/rails fricción 0 / rebote 0.5; suelo fricción 0 / rebote 0.1); bey rebote 0.5; bey-bey rebote 0.8; transferencia de spin 0.04; `spin_decay=10`; estabilización giroscópica proporcional al spin (0.35) — un bey lento/caído se queda tumbado en vez de forzarse de pie.
- `launch_physics_test` verifica spin preservado tras el contacto (frame 60, eje del cuerpo >300) además de contención/max posición (600); `fase0_sim_test` usa poderes desiguales 4.0/2.0 (spin_decay 300) y pasa (P2 0/4, 3 batallas); `low_power_sim_test` ventana 12000 y acepta el draw por tiempo (60 s).
- Suite completa verde: launcher, launch_physics (p2/3/4 con spin_ok), rules 8/8, fase0, low_power, movement (22.0/682.2), proportions, battle_duration (0/2), import/smoke. Limitación: igual potencia 4/4 degenerado (0/0, draw por 60 s); playtest visual pendiente.

## Fin por agotamiento de spin o salida (sin empate por tiempo) (2026-12-27)
- `main.gd` quita el empate por tiempo (`max_battle_time`/DRAW) y `beyblade.gd` usa SPIN finish al spin<0.5 (energía agotada) sin exigir velocidad ~0; se eliminó `max_battle_time`.
- `low_power_sim_test` no acepta draw por tiempo y sale al terminar (early quit); con 2/2 acaba ~52 s con ambos spin 0 (SPIN simultáneo 0/0). `fase0_sim_test` quita `spin_decay=300` (decaimiento real) y usa 4.0/2.0; PASS (P2 0/4, 3 batallas).
- Suite verde: import/smoke, launcher, launch_physics (p2/3/4 spin_ok), rules 8/8, fase0, low_power, movement, proportions, battle_duration (0/2 por OVER). Limitación: 4/4 iguales puede dar SPIN simultáneo (draw); playtest visual pendiente.

## Tipografía/UI y datos de blades (2026-12-28)
- Tema en código `beebladex/ui/ui_theme.gd` con fuente Rajdhani (OFL) y paleta oscura con acentos cian. UI rehecha: panel de ajustes abajo-izquierda, marcador centrado arriba, SPIN/BURST por jugador en las esquinas, pista abajo-derecha.
- `main.gd`: cada blade tiene tipo, estadísticas oficiales (A/D/R), una cualidad y un defecto visibles en el selector y el HUD. Tipos: Sol Eclipse (equilibrio), Drake Brave (ataque), Hells Scythe (equilibrio), Knight Shield (defensa), Unicorn Delta (equilibrio); los 3 modelos Burst/Metal se marcan como LEGADO.
- Sin cambios de física: los tipos aún no cambian el combate. Análisis completo y comparación de reglas en `docs/BLADES_ANALYSIS.md`.
- Verificación: import OK, smoke 180 frames OK, rules 8/8, fase0 PASS, launcher PASS, render `beebladex/ui_shot.png` revisado.

## Own finish y tipos en la física (2026-12-28)
- `rules.gd`: own finish real. Una salida OVER/XTREEME sin contacto con el rival da 1 punto al rival y la batalla se repite (antes reiniciaba sin punto, solo en los primeros 3 s).
- `beyblade.gd`: `apply_stats(atk, def, sta)` lleva las estadísticas oficiales a la física: ataque = golpes más duros (`contact_damage_scale` 2.8..4.2) y lanzamiento algo más rápido (0.90..1.10); defensa = más resistencia a burst (70..140); resistencia = menos pérdida de giro (`spin_decay` 26..6). Los modelos LEGADO usan `reset_stats()`.
- El daño se reparte por atacante (cada bey golpea con su ataque) y `contact_damage_cooldown = 0.20` s evita bursts instantáneos por contacto mantenido.
- Verificación: import OK; `rules_test` 10/10; `fase0_sim_test` PASS (P2 1/4, 4 batallas); `low_power_sim_test` PASS (0/0); `launcher_test` PASS; `battle_duration_test` PASS (0/2).

## Ventajas de tipo y modelos no jugables (2026-12-28)
- `rules.gd`: tabla oficial de tipos (`type_multiplier`): ataque > resistencia > defensa > ataque; equilibrio neutral. Daño x1,25 con ventaja y x0,80 en contra, aplicado por atacante en el choque.
- `beyblade.gd`: `bey_type` y uso de la tabla al repartir el daño.
- `main.gd`: HUD muestra `TIPO · FUERTE VS X`; el panel muestra las estadísticas. Los 3 modelos Burst/Metal aparecen deshabilitados con `no jugable`.
- Verificación: `rules_test` 16/16; `fase0_sim_test` PASS (P2 1/4); `launcher_test` PASS; render `ui_shot.png` revisado (sin solapes).

## Burst visual (2026-12-28)
- `beyblade.gd`: al hacer burst el bey desaparece y salen tres piezas (hoja, ratchet, bit) que se separan girando, más un destello de luz del color del tipo (`BURST_COLORS`). Son decorativas: no tocan la física ni el resultado.
- `tests/burst_shot.gd` fuerza un burst y guarda `burst_shot.png`. Revisado: las tres piezas se ven separadas junto al punto del burst.
- Verificación: `rules_test` 16/16, `fase0_sim_test` PASS (P2 1/4), `low_power_sim_test` PASS (0/0).

## Siguiente
Fase 1: elegir lado de lanzamiento, cuenta atrás y altura, burst visual, X-Dash completo, 2P simultáneo, audio/mobile/export. Fase 2: física por piezas, 3on3, cleanup legacy/docs.

## Feedback 2026-12-28 (escala, rebotes, spawn y fuerza)
- **Pedido:** más rebotes; estadio más grande y blades más pequeños; quitar recuadros rojos; corregir dónde se pone el blade al iniciar; la fuerza debe depender del lanzamiento. Se notó que la versión con el enganche mejorado ya funcionaba mucho.
- **Cambios:**
  - `beyblade.gd`: `target_diameter` 0.50→0.40; `CONTACT_DEADZONE` 2.0→0.5; `damage_radius` 0.80→1.20; `separation_dist` 0.52→0.42; rebote bey-bey 0.8→0.7; `launch_power` + `power_factor()` (0.85..1.20) en el daño; radios de estadio 2.28/2.75/2.69; color ATAQUE del burst a ámbar.
  - `beyblade.tscn`: colisión 0.20, y=0.20, rebote 0.85.
  - `stadium.gd`: escala 1.25 (outer 2.75x2.69, battle 2.28, ridge 1.31, Over 1.5, Xtreme 2.38, paredes 0.50x0.28); rebotes 0.85; colores rojos a gris/ámbar.
  - `main.gd`: lanzadores/spawn ±2.4/±2.0 y=0.23 (lanzador en el suelo, blade en la barra); barras BURST/slider/punta de flecha de rojo a ámbar/dorado.
  - `camera_rig.gd`/`main.tscn`: cámara 7.5 (fov 50), top 9.0, max 14.
  - `ui_theme.gd`: ATAQUE a ámbar.
  - Tests: nuevo `battle_matrix_test.gd` (5 matchups, 1500 frames); `battle_duration_test` 900; `movement_spin_test` post-aterrizaje (frame 120); `proportions_test` esperas 0.088/1.25/0.073.
- **Evidencia:** suite headless verde: rules 16/16; launcher PASS; battle_duration PASS 0/2 (frame 900); movement PASS (speed 6/6, spin 664); low_power PASS 0/0; launch_physics PASS (max 2.22); proportions PASS (0.088/1.25/0.073, corners OK); battle_matrix PASS 5/5 (2/1 1043, 3/2 204, 4/3 174 draw, 4/1 163, 4/2 621 0/2); fase0 PASS P2 0/4 en 3 batallas. ui_shot/burst_shot regenerados; análisis de rojos 3483/4712 → 57/412 px, sin componentes grandes (quedan textos/acentos, no recuadros).
- **Zona de lanzamiento:** eliminados los visuales del lanzador (base/barrel/slider/tip) y la flecha de apoyo a pedido; quedan solo raíces para posiciones/lógica (`_arrow/_arrow_head = null`, `launcher_meshes = 0`). Tests launcher/matrix/duration/movement/proportions PASS.
- **Lanzador realista:** reemplazadas las cajas por un modelo procedural (base, soporte, barril, boquilla cónica, anillos, emisivo ámbar, slider con mango y gatillo), 36 meshes por lanzador; el Slider es un Node3D que se anima al cargar; posición/rotación y lógica sin cambios. Verificado: meshes=36, slider charged -0.21/idle 0, launcher/matrix/duration/movement/proportions PASS.
- **Lanzador animado:** gatillo (Trigger) que baja al cargar/lanzar y flash de boquilla (NozzleGlow) al lanzar; 42 meshes por lanzador. Verificado: idle/charge/launch/reset PASS.
- **Lanzador FX:** anillo de disipación (MuzzleRing) y luz (NozzleLight) al lanzar; el anillo se expande y la luz ilumina el área. Verificado: LAUNCHER FX PASS (idle/charge/launch/reset).
- **Lanzador charge:** anillo y luz de carga (ChargeGlow/ChargeLight) que se iluminan al cargar; 42 meshes. Verificado: LAUNCHER CHARGE PASS (idle/charge/launch/reset).
- **Limitaciones:** 4/3 puede dar draw por burst simultáneo (legal 0/0); 2/1 tarda ~1043 frames (~17 s); playtest gráfico/sensación pendiente (el modelo no ve imágenes).
- **Siguiente:** playtest de escala/rebotes/fuerza; decidir si el draw 4/3 necesita desempate; sync docs. (Esto sustituye al bloque "Siguiente" anterior.)

## Ajuste 2026-12-28 (giro, duración, dimensiones)
- **Pedido:** más giro, combates más largos, estadio más grande y blade más pequeño.
- **Cambios:**
  - `beyblade.gd`: spin_speed 650→900, spin_decay base 10→6 y stats lerp(26..6)→lerp(18..4), air_drag 0.01→0.005, damage_radius 1.20→2.50, gain 0.09→0.08, scale 2.8..4.0→2.6..4.0, cap 4.0→3.5, sensibilidad 12→10, burst resistance 70..140→95..100, cooldown 0.20→0.25; blade 0.40→0.35, radios 2.56/3.08/3.01.
  - `beyblade.tscn`: colisión 0.20→0.175, y 0.175, angular_damp 0.005→0.002.
  - `stadium.gd`: escala 1.4x (outer 3.08x3.01, battle 2.56, ridge 1.47, Over 1.68, Xtreme 2.66, paredes 0.56x0.31, imported target 6.2, comentarios/vars actualizados).
  - `main.gd`/`camera_rig.gd`/`main.tscn`: spawn 2.3, lanzador 2.6/base 0.45, cámara 9.0 (fov 50), top 10.5, max 16.
- **Verificación:** rules 16/16; launcher PASS; launcher_hide PASS; battle_matrix PASS 5/5 (2/1 674 2/0, 3/2 441 2/0, 4/3 251 draw, 4/1 262 0/2, 4/2 333 2/0); battle_duration PASS 4/2 2/0; movement PASS spin 932; low_power PASS 2/0; launch_physics PASS max ≤2.47; proportions PASS (0.068/1.60/0.057, corners OK); fase0 PASS P1 4/0 en 3; import/smoke OK; renders regenerados.
- **Limitaciones:** 4/1 ~3.2 s (blowout) y 4/3 ~4.2 s (draw) siguen quick; 4/2 ~5.6 s, 3/2 ~7 s, 2/1 ~11 s. Se probó radius 2.8 y daño menor/95-100, pero el 2/1 colgó; se mantuvo la config actual. Release height 2.0 (20 cm, máx X) vs lanzador visual bajo (eje 0.40): coherencia visual pendiente. Playtest gráfico pendiente (el modelo no ve imágenes).

### Análisis de limitaciones (2026-12-28)
- **Giros:** inicial 810-945 y durante 660-933; todas las batallas terminan por BURST/OVER, no por SPIN. El giro no es el limitante; si se sigue viendo lento, revisar el eje/modelo visual, no subir más el spin.
- **Duración:** 4/1 4.4 s (0/2, P2 BURST/P1 NONE), 4/3 4.2 s (draw), 4/2 5.6 s (2/0, P1 OVER), 3/2 7.4 s (2/0), 2/1 11.2 s (2/0). Close/moderate 4-6 s; mismatch 7-11 s. Config final: radius 2.5, resistance 95-100, cooldown 0.25, daño actual. Se probó bajar daño/subir resistance y el 2/1 colgó; el cooldown 0.25 da un balance.
- **Limitaciones:** 4/1 blowout/4/3 draw/4/2 OVER quick; 2/1 largo; 4/1 0/2 con ambos BURST (matiz de puntuación); release height 2.0 vs lanzador bajo. Para alargar los close/moderate haría falta resistencia/tiempo dependiente del poder; el análisis muestra el trade-off con el 2/1.
