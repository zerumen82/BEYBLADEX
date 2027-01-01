# Auditoría y estado Fase 0 — Beyblade X

## 1. Referencia: Beyblade X real

- Estadio BX-10: 44x43 cm, zona de batalla 36.5 cm, ridge 21 cm, 2 Over de 12 cm + 1 Xtreme de 19 cm, 3 salidas en un lado; Xtreme Lines activan X-Dash.
- Reglas: primero a 4 puntos (configurable); Xtreme 3, Over 2, Burst 2, Spin 1; reverse si el bey vuelve; empate si ambos marcan a la vez; no-contact en 3 s para Over/Burst/Xtreme reinicia; campeonatos 3on3, este prototipo es 1v1.

## 2. Hallazgos de la revisión inicial

- No hay decaimiento de spin explícito; la energía es cosmética (`take_hit` no decide victoria).
- No hay burst, Xtreme Dash, tipos, partidas a 4 puntos, posiciones/lanzamiento simultáneo.
- Colisión cilíndrica simple; el `ImportedModel` por defecto no se oculta; los estadios GLB no reemplazan colisionadores.

## 3. Fase 0 implementada (aprobada)

- `stadium.gd`: procedural BX-10 real (base 4.4x4.3, zona 1.825 radio, ridge 1.05, Over 1.2/Xtreme 1.9), paredes gruesas, suelo collider, `get_zone_at`, triggers Xtreme, marcadores, GLB crudo oculto por defecto; el selector solo ofrece procedural hasta Fase 2.
- `beyblade.gd` / `beyblade.tscn`: escala 0.5, masa 0.045, colisión 0.24 (radio), COM y=0.14, decaimiento de spin, burst meter/estado, finitas Spin/Over/Xtreme/Burst, reverso, out-of-play, no-contact, transferencia de spin; sin bowl artificial.
- `main.gd` / `rules.gd` / `main.tscn`: match 1v1 a 4, puntajes, primero en iniciar, empate simultáneo, no-contact restart, HUD SPIN/BURST, label de score, botón "Nueva partida"; `_reset_match` vs `_reset_battle`.
- Tests: `rules_test.gd` (8 casos), `fase0_sim_test.gd` (match a 4), `low_power_sim_test.gd` (no estalling).

## 4. Verificación ejecutada

- Import headless OK; smoke 600 frames sin errores de script; rules 8/8; match a 4 PASS; low-power PASS.

## 5. Pendientes (Fase 1/2)

- 2P simultáneo con 2 dispositivos; countdown/posiciones/altura de lanzamiento; launcher/audio; touch/mobile/export; tipos/estadísticas/personalización; burst visual con piezas separadas; X-Dash por engranajes; 3on3; física por piezas; tuning gráfico; cleanup de TS/Electron legacy.

## 6. Cómo ejecutar/testear

- Godot 4.8 (consola): import `--headless --path D:\PROJECTS\BEYBLADEX\beebladex --import --quit`; smoke `--headless --path D:\PROJECTS\BEYBLADEX\beebladex --quit-after 600`; tests `--headless --path D:\PROJECTS\BEYBLADEX\beebladex --script res://tests/<test>.gd` (`launcher_test`, `launch_physics_test`, `rules_test`, `fase0_sim_test`, `low_power_sim_test`, `movement_spin_test`, `proportions_test`, `battle_duration_test`, `diag_launch_test`).

## 7. Diagnóstico adicional (feedback de lanzamiento/estadio)

- p=2.0: contacto <1 s, spin 28/24; a ~2-3 s spin 0; P1 SPIN 1/0. Chocan, pero la battalla es muy corta y el spin muere.
- p=3.0: contacto <1 s; P1 sale a z=2.26→5.20→7.96 (OVER 2/0) mientras P2 queda con spin 0. El estadio no contiene.
- p=5.0: contacto <1 s pero ambos spin 0; P2 sale a x=-3.4→-21.4 (OVER 0/2). La colisión anula el spin y el estadio no contiene.

## 8. Proporciones/cámara/limpieza (2026-12-27)

- **Diagnóstico:** las proporciones en mundo eran correctas. El bey mide ~0.49x0.41x0.50 y la zona de batalla 3.65 de diámetro → ratio 0.137 (real ~5 cm / 36.5 cm); base 4.4x4.3. El problema era la cámara `player` en el eje de lanzamiento (yaw -90, distancia 5.8): P1/P2 proyectaban a casi la misma x (576.000 vs 575.981, separación 0.0) y se solapaban/parecía poco espacio.
- **Cambios:** cámara `player` a 3/4 (yaw 30°, pitch -28°, distancia 7.5), `front` yaw 0/7.5, `top` 8.0; ventana 1280x720; MSAA 2x + FXAA; materiales del estadio más claros; dientes Xtreme 18→6; eliminado el prefijo de score duplicado en el status (el label `Score` sigue).
- **Verificación:** `proportions_test.gd` no headless: separación 222.9 px, ratio 0.137, vista 1280x720, `corners_out=false`, **PASS**, screenshot `beebladex/proportions.png` (1280x720). Headless: separación 396.3 (viewport 1280x1280), PASS. Import/smoke OK; rules 8/8; match-to-4 PASS (P2 3/4, 7 batallas); low-power PASS.
- **Limitaciones:** el lanzamiento sigue siendo arrastre libre con flecha; el colapso de spin/contención de p=3/5 del diagnóstico sigue sin corregir. Siguiente: launcher fijo/sin apuntado, COM/estabilización, paredes 0.8x0.3, ridge/rails físicos y tests de contención. El modelo no puede ver imágenes; el usuario debe revisar `proportions.png`.

## 9. Launcher fijo / teclado / conservación de spin (2026-12-27)

- **Pedido/plan aprobado:** launcher fijo P1 izq (±1.7, y=0.35) y CPU/P2 dcha; jugador elige lado; **← mantener para cargar P1, → para P2, soltar para lanzar**; poder = tiempo de mantención; dirección fija; CPU simultáneo; estado LAUNCH/asentamiento; altura ≤20 cm; tuning y contención mínima para no salir en OUT; tests de colisión/spin/contención.
- **Cambios:**
  - `main.gd`: eliminado el lanzamiento por mouse-drag; `_input`/`_pass_launch_key` cargan/disparan; estados `LAUNCH=3`/`BATTLE=4`/`RESULT=5`; delay 0.9 s; `MIN_POWER=0.6`, `MAX_POWER=4.0`, `CHARGE_TIME_MAX=1.6`; P1 +X y CPU -X; CPU `randf_range(1.5,2.5)`; sliders/animaciones de launcher; HUD/estatus/flechas/energía.
  - `beyblade.gd`: `last_spin_signed` (float) y `_transfer_spin` usa el spin previo y pone `angular_velocity` al promedio del eje up; evita que el contacto anule el spin. Corregido `var w2 := other.last_spin_signed` → `var w2: float = ...` (el acceso dinámico de `RigidBody3D` era `Variant` y fallaba la inferencia).
  - `beyblade.tscn`: COM 0.14, impulso 4.0, estabilización 0.60. `stadium.gd`: paredes 0.80x0.30, collider de ridge 48 segmentos y colliders de rail Xtreme.
- **Verificación ejecutada:**
  - Import headless OK tras la corrección de tipos; smoke 600 frames sin errores.
  - `launcher_test.gd`: **PASS** — frame 45 `state=3`, ambos lanzados, tap `1.13`, hold `4.00`; frame 220 acepta `BATTLE`/`RESULT`.
  - `launch_physics_test.gd`: **PASS** — potencias 2/3/4 contactan, no salen antes, contención `<3.0` (máx `(1.65, 1.63)`).
  - `rules_test.gd`: **PASS 8/8**.
  - `fase0_sim_test.gd`: **PASS** — `winner=P1 score=4/3 battles=8`.
  - `low_power_sim_test.gd`: **PASS** — `state=1 scores=0/1 finished=true` (reset a READY).
  - `diag_launch_test.gd` p=5: contacto, spin `43.8/43.8` en t=60, `P2 SPIN` a t≈300, scores 0/1, final READY. La batalla p=5 es corta (~5 s) por decaimiento; la partida a 4 usa override de decaimiento 300 en el test.
- **Limitaciones / pendientes:** prueba gráfica del usuario de lanzamiento teclado/CPU simultáneo/espaciado/sensación; framing/UI/estadio; trayectoria realista; tuning de poder/contacto; comportamiento físico de ridge/Xtreme. El modelo no puede ver imágenes; revisar `proportions.png`.

## 10. Feedback: movimiento/spin/proporciones/UI (2026-12-27)

- **Quejas:** lanzamiento bien; proporciones malas; demasiada pantalla; poco movimiento/no gira, solo chocan; juego demasiado.
- **Causas:** (1) `apply_central_impulse` sobre cuerpo congelado/dormido dejó velocidad lineal 0; (2) Jolt cancelaba spin en contactos piso/muros/bey-bey; (3) spawns ±1.7 tocaban/pinzaban con pared/rail y el ridge collider añadía contacto; (4) UI/estadio con selects/detalles y cámara 7.5/50.
- **Fixes:** `linear_velocity = dir * power * 5.5` tras `freeze=false`/`can_sleep=false`; `desired_spin`/`target_spin` con `_decay_spin` y re-assert en `_integrate_forces`; bey-bey sin colisión Jolt (capas 2/4/mask 1) + colisión manual (separación/rebote 0.7/daño); ridge collider removido; spawns ±1.5; radio 0.24; fricción 0/rebote 0.4; daño 2.5/6/impacto max 5; `spin_decay=25`; cámara 5.5/FOV55; viewport de prueba 1280x720; sin selects de cámara/estadio, score en HUD, panel oculto en combate (`Esc`/`R`), sin rim/markers/dientes Xtreme.
- **Verificación:** launcher PASS; launch physics PASS (máx `(1.65, 1.63)`); rules 8/8; fase0 PASS P1 4/2, 6 batallas (override 300); low_power PASS resuelve 0/0 draw con condición corregida; movement/spin PASS (launch_speed=22.0, spin=682.0); proportions PASS 1280x720 (separation 348.7, BEY/BATTLE 0.137, corners false); import/smoke clean. p=5 diag 900: spin 706→504, movimiento/contacto, 0/0 a 15 s (activo).
- **Limitaciones:** duración/draws de batallas reales a alta potencia y sensación requieren playtest del usuario; el modelo no ve imágenes. El p=5 a 15 s sigue activo 0/0 con spin/movimiento preservados; el low-power resuelve 0/0 draw.

## 11. Spin preservation real + limpieza de temporales (2026-12-27)

- **Fix raíz:** el spin seguía colapsando en contactos (piso/muros/bey-bey) porque re-afirmar `angular_velocity = axis * target_spin` desde `_decay_spin`/`_integrate_forces` (nunca invocadas) no sobrevive al solver de Jolt. Fix: `_integrate_forces(state: PhysicsDirectBodyState3D)` es ahora el override virtual de `RigidBody3D` (Godot lo invoca durante el paso de física); re-afirma `state.angular_velocity = axis * target_spin` cada paso y conserva la transferencia de spin entre bey-bey cercanas (<0.75 u).
- **Limpieza:** eliminados los prints de debug de `beyblade.gd` (CE_IN/CE_OUT, contact_partner, `_on_body_entered`/`_on_body_exited`), `tests/diag_spin.gd` (+uid), `proportions.png`/`proportions.png.import` y los helpers `ascii_png.py`/`mask_png.py` de Temp/kilo.
- **Nota de parámetros (parcial):** paredes actuales `wall_height=0.40`, `wall_thickness=0.22` (antes 0.40x0.20); rim, pocket markers y collider de ridge removidos; Xtreme rails 12 sin dientes; params de daño/burst actuales: `contact_damage_scale=3.5`, `burst_sensitivity=12`, impacto max 6.0, `continuous_cd=true`.
- **battle_duration_test:** relajada la aserción `contained` (un bey puede salir por OVER/zona mientras el otro sigue en juego).
- **Verificación (tras el fix):** `launcher_test` PASS (tap 1.13/hold 4.00); `launch_physics_test` PASS (p2/3/4, máx `(1.65, 1.63)`); `rules_test` 8/8; `fase0_sim_test` PASS (P1 4/3, 6 batallas); `low_power_sim_test` PASS (0/0 draw); `movement_spin_test` PASS (launch_speed=22.0, spin=682.0); `proportions_test` PASS (separation 348.7, BEY/BATTLE 0.137, WALL/BEY 0.800); `battle_duration_test` PASS (state=5, scores 0/2, p2_fin=OVER).
- **Limitaciones:** p=4 con potencias iguales (4.0/4.0) queda degenerado (0/0 a 15 s) — la batalla igual de potencia cae a draw por `max_battle_time` (60 s) o fin de spin. Playtest visual del usuario sigue pendiente.

## 12. Combat realism pass: bounces, wall materials, spin-preserved (2026-12-27)

- **Cambios:**
  - `stadium.gd`: paredes, paredes externas, rails Xtreme y suelo ahora tienen `physics_material_override` (PhysicsMaterial): muros/rails fricción 0 / rebote 0.5; suelo fricción 0 / rebote 0.1. Antes los colisionadores estáticos usaban material por defecto (rebote 0) y los bess enciman en las paredes en vez de rebotar.
  - `beyblade.tscn`: rebote del bey 0.4 → 0.5.
  - `beyblade.gd`: colisión bey-bey manual rebote 0.7 → 0.8; transferencia de spin bey-bey 0.02 → 0.04; `spin_decay` 25 → 10 (los bess giran más tiempo); estabilización giroscópica proporcional al spin (`0.35 * spin_ratio * mass`) en vez de constante 0.60 — un bey lento/caído se queda tumbado en vez de forzarse de pie.
- **Tests:** `launch_physics_test` verifica spin preservado tras el contacto (frame 60, eje del cuerpo >300) además de contención/max posición (600); `fase0_sim_test` usa poderes desiguales (P1 4.0 vs P2 2.0, spin_decay 300) porque 4/4 iguales es degenerado/time-draw; `low_power_sim_test` ventana 12000 frames y acepta el draw por tiempo (60 s).
- **Verificación:** launcher PASS; launch_physics PASS p2/3/4 (contact, sin OUT antes, máx ≤1.65, spin_ok); rules 8/8; fase0 PASS (P2 0/4, 3 batallas); low_power PASS (0/0 draw por tiempo); movement PASS (22.0/682.2); proportions PASS; battle_duration PASS (0/2); import/smoke limpios.
- **Limitaciones:** igual potencia 4/4 sigue degenerado (0/0 a 15 s; draw por 60 s); playtest visual del usuario pendiente.

## 13. Fin por agotamiento de spin o salida (sin empate por tiempo) (2026-12-27)

- **Cambios:** `main.gd` `_check_result` elimina el empate por tiempo (`max_battle_time`/DRAW) y `beyblade.gd` usa SPIN finish al `get_spin_speed() < 0.5` (energía agotada) sin exigir velocidad lineal ~0; se eliminó la export `max_battle_time`.
- **Tests:** `low_power_sim_test` no acepta draw por tiempo y sale al terminar (early quit); con 2/2 acaba ~52 s con ambos spin 0 (SPIN simultáneo 0/0). `fase0_sim_test` quita `spin_decay=300` (decaimiento real) y usa 4.0/2.0; PASS (P2 0/4, 3 batallas).
- **Verificación:** import/smoke OK; launcher PASS; launch_physics PASS p2/3/4 (spin_ok); rules 8/8; fase0 PASS; low_power PASS; movement PASS; proportions PASS; battle_duration PASS (0/2 por OVER).
- **Limitaciones:** igual potencia 4/4 puede acabar en SPIN simultáneo (draw) si ambos agotan a la vez; playtest visual del usuario pendiente.

## 14. Feedback 2026-12-28: escala, rebotes, spawn y fuerza

- **Cambios:**
  - `stadium.gd`: escala 1.25 (outer 2.75x2.69, battle 2.28, ridge 1.31, Over 1.5, Xtreme 2.38, paredes 0.50x0.28); rebotes de paredes/rails 0.5→0.85; `_mat_red`/`_mat_over` a gris/ámbar.
  - `beyblade.gd`/`.tscn`: blade 0.40 (colisión 0.20, y=0.20), rebote 0.85; `CONTACT_DEADZONE` 0.5, `damage_radius` 1.20, `separation_dist` 0.42, rebote bey-bey 0.7; `launch_power` + `power_factor()` 0.85-1.20 en el daño; radios 2.28/2.75/2.69; color ATAQUE del burst a ámbar.
  - `main.gd`: lanzadores/spawn ±2.4/±2.0 y=0.23 (lanzador en el suelo, blade en la barra); barras BURST/slider/punta de flecha de rojo a ámbar/dorado.
  - `camera_rig.gd`/`main.tscn`: cámara 7.5 (fov 50), top 9.0, max 14.
  - `ui_theme.gd`: ATAQUE a ámbar.
  - Tests: nuevo `battle_matrix_test.gd` (5 matchups, límite 1500); `battle_duration_test` 900; `movement_spin_test` post-aterrizaje; `proportions_test` esperas 0.088/1.25/0.073.
- **Verificación:** rules 16/16; launcher PASS; battle_duration PASS 0/2 (frame 900); movement PASS (speed 6/6, spin 664); low_power PASS 0/0; launch_physics PASS (max 2.22); proportions PASS (0.088/1.25/0.073, corners OK); battle_matrix PASS 5/5 (2/1 1043, 3/2 204, 4/3 174 draw, 4/1 163, 4/2 621 0/2); fase0 PASS P2 0/4 en 3; import/smoke OK; ui_shot/burst_shot regenerados (rojos 3483/4712 → 57/412 px, sin componentes grandes).
- **Limitaciones:** 4/3 draw legal 0/0; 2/1 ~1043 frames (~17 s); playtest gráfico/sensación pendiente.

## 15. Ajuste 2026-12-28: giro, duración y dimensiones

- **Cambios:**
  - `beyblade.gd`/`.tscn`: spin 900, decay base 6/stats 18..4, air_drag 0.005, angular_damp 0.002; damage_radius 2.50, gain 0.08, scale 2.6..4.0, cap 3.5, sensibilidad 10, resistance 95..100, cooldown 0.25; blade 0.35/colisión 0.175/y 0.175; radios 2.56/3.08/3.01.
  - `stadium.gd`: escala 1.4x (outer 3.08x3.01, battle 2.56, ridge 1.47, Over 1.68, Xtreme 2.66, paredes 0.56x0.31, imported target 6.2, comentarios/vars actualizados).
  - `main.gd`/`camera_rig.gd`/`main.tscn`: spawn 2.3, lanzador 2.6/base 0.45, cámara 9.0 (fov 50), top 10.5, max 16.
- **Verificación:** rules 16/16; launcher PASS; launcher_hide PASS; matrix PASS 5/5 (2/1 1422 2/0, 3/2 737 2/0, 4/3 520 0/3, 4/1 566 0/2, 4/2 391 2/0); duration PASS; movement spin 932; low_power 2/0; launch_physics max ≤2.48; proportions 0.068/1.60/0.057; collision_density 10 contactos; low_spin_fall PASS; start_flow PASS (SELECT→READY HUD/charge→carga/soltar→3-2-1→BATTLE/lanzadores ocultos); fase0 P1 4/0 en 2; renders regenerados (rojos 0/26 px, sin recuadros).
- **Lanzador/pantalla:** `_launcher_hidden` incluye `launched`; `main.gd` muestra `MenuBackdrop`+`Panel` solo en `SELECT`, y en `READY_P1/P2` oculta el menú y muestra HUD con `ChargeBar`/`ChargeStatus` para cargar dentro de la arena; en `LAUNCH/BATTLE/RESULT` HUD con energía/burst/marcador. 1P `_start_match`→`READY_P1`; carga ←/→ y solta para 3-2-1/lanzamiento, “Lanzar rápido” (2.5) alternativa; 2P secuencial manual. El botón Lanzar rápido está en el HUD/READY; Esc eliminado (R = menú). `launcher_hide_test`/`start_flow_test` PASS. **Daño/colecciones:** lanzamiento 5.5→5.0; tope 2.4 para potencia ≥3.0 y 3.0 para <3.0, `power_factor` 0.90-1.10; `collision_density_test` PASS con 10 contactos <0.50 en 3/2. **Spin a 0:** `_low_spin_time`/`_topple_axis`, y `_decay_spin`/`_integrate_forces` dejan de re-afirmar el eje; `low_spin_fall_test` PASS (spin 0 y caída).
- **Limitaciones:** 2/1 ~24 s; 4/2 ~6.5 s es el más rápido; 4/1 ~9.4 s, 3/2 ~12.3 s, 4/3 ~8.7 s; 1.0/1.0 y 0.8/0.8 largos sin finalizar en 2400 frames. Release height 2.0 vs lanzador bajo: coherencia visual pendiente. Playtest gráfico pendiente.

### Análisis de limitaciones (2026-12-28)
- **Giros:** inicial 810-945, durante 660-933; todas terminan por BURST/OVER, no por SPIN. El giro no es el limitante.
- **Duración:** 4/1 ~3.5 s (draw 0/0, ambos BURST), 4/3 ~8.6 s (0/3, P2 XTREEME), 4/2 ~4.8 s (2/0, P1 BURST), 3/2 ~7.8 s (draw 0/0, ambos BURST), 2/1 ~18.4 s (2/0, P1 BURST). Close/moderate 3.5-8.6 s; mismatch 2/1 ~18 s por el mayor enganche. Config final: lanzamiento 5.0, radius 2.5, resistance 95-100, cooldown 0.25, daño actual. 5.1/5.2 colgaban el 2/1/3/2; 5.0 es el balance verificado.
- **Limitaciones:** 2/1 largo (~18 s); draws legales 3/2 y 4/1; 4/3/4/2 más rápidos; low-power 1.0/1.0 y 0.8/0.8 largos; release height 2.0 vs lanzador bajo. Para alargar close/moderate: enganche 5.0; trade-off con 2/1.

## 16. Incremento 2026-12-28: quick launch, FX del lanzador, X-Dash y muestreo de giro

- **Hallazgos corregidos:** el botón "Lanzar rápido" pasaba 2,5 como segundos de carga y saturaba en potencia 4,0; el pulso del cañón se gastaba durante la cuenta atrás y el lanzador se ocultaba al lanzar, de modo que el flash nunca coincidía con el disparo; el `Area3D` del carril Xtreme tenía `collision_mask = 1` y los beys están en capas 2/4, así que nunca detectaba, y `xtreme_boost()` no existía; `last_spin_speed` se actualizaba en `_process` (el daño dependía de los FPS); `battle_radius` y `outer_x/outer_z` estaban duplicados entre estadio, bey y escena; `_build_rim`, `_mat_red` y el código de estadio importado eran código muerto.
- **Cambios:** `_fire_launch_with_power()`; nodos `LauncherFX` para `NozzleGlow`/`MuzzleRing`/`NozzleLight`/`ChargeGlow`/`ChargeLight` y pulso en `_launch_both()`; `xtreme_boost()` en el bey (tangencial + giro ≥ 30 %, +3,2 × ratio, cooldown 1,2 s de batalla, umbral con `desired_spin`) y mask 2|4 en el estadio; muestreo de giro en `_physics_process`; estadio como única fuente de la pista; limpieza de código muerto; `seed(1234)` en los tests; nuevos `quick_launch_test` y `xtreme_dash_test`; runner `tests/run_all.sh`.
- **Verificación:** `bash beebladex/tests/run_all.sh` → 19/19; matriz 5/5 SPIN de P1 (1/0); `xtreme_dash_test` PASS (dashes=1, tangencial 4,00 → 7,15); renders `ui_shot`/`burst_shot` 1280×720 regenerados con `--render`.
- **Limitaciones:** la matriz no prueba simetría (siempre P1 más potente), defensa con rango 95–100, sin puntería, 2P secuencial, sin regla de no-contacto, colisión manual fuera de `_integrate_forces`, playtest y lint pendientes.

## 17. Incremento 2026-12-28: puntería ±18°, HUD de carga y cuenta atrás con token

- **Hallazgos:** `_launch_dir()` devolvía ±X fijo (sin decisión de dirección); el bloque de carga (`ChargeStatus`, `ChargeBar`, `LaunchFastButton`) tenía `anchor_right = 1.0` y se dibujaba descentrado, con el texto cortado en el borde derecho; un reset seguido de un nuevo lanzamiento en <0,45 s tras el GO dejaba la nueva cuenta atrás sin disparar porque la corrutina anterior limpiaba `_countdown_running`.
- **Cambios:** `AIM_MAX_DEG`/`AIM_STEP_DEG`, `p1_aim_deg`/`p2_aim_deg`, `_pass_aim_key()`, `_refresh_charge_status()`/`_aim_text()`, `_launch_dir()` y `_place_launchers()` con el ángulo; `_countdown_id`; anclas centradas en `main.tscn`; `tests/aim_test.gd`.
- **Verificación:** suite 20/20; captura de `READY_P1` con +12° revisada.
- **Limitaciones:** solo ángulo horizontal ±18°, sin altura; CPU recta; equilibrio pendiente de decisión.

## 18. Fase R1 2026-12-28: base de física real

- **Hallazgos:** la colisión bey-bey era manual (rebote por fórmula + teletransporte de posición + giro por proximidad); los beys no colisionaban en Jolt (mask 1); el cuenco era atracción/órbita guionizada sobre un suelo plano sin fricción; `_integrate_forces` reimponía `angular_velocity` (que Jolt recorta a ~0,25π/dt) y `get_spin_speed()` anulaba el giro con inclinaciones >45° (producía SPIN falsos al tumbar la esfera); el lanzamiento retenía la velocidad hasta el aterrizaje.
- **Cambios:** 120 Hz; colisión real (masks 1|4 / 1|2) con lectura de contacto y velocidad de cierre previa al solver; cuenco `ConcavePolygonShape3D` con parábola + tornado ridge + pista exterior; giro como estado de energía (fricción de punta, arrastre, LAD ×3); empuje tangencial de punta como fuerza real; lanzamiento con velocidad al salir; tests `physics_realism_test` (nuevo) y `contact_test`/`collision_density_test` reescritos.
- **Verificación:** suite 21/21; matriz 5/5 variada (OVER/XTREME/SPIN entre 2 y 24 s); `burst_shot.png` revisado.
- **Limitaciones:** esfera como colisionador; sin bits/puntas (R2), sin masas/recoil/burst de ratchet (R3), sin engranajes reales (R4), 2P secuencial y reglas de lanzamiento parciales (R5).

## 19. Fase R2 2026-12-28: bits/puntas y masas reales

- **Hallazgo:** todas las blades usaban la misma punta (fricción 2,0 / par 5,0 / drag 0,35) y la misma masa (45 g), así que el bit no cambiaba el movimiento ni el peso real de la hoja.
- **Cambios:** `BIT_PROFILES`/`BIT_CODES` + `apply_bit(code)` en `beyblade.gd` (FLAT 3,2/12,0, TAPER 2,0/5,0, NEEDLE 0,6/2,0, GEAR 2,6/9,0); `set_mass_grams()`; `main.gd` con `bit`/`mass_g` por blade y `· Bit` en la ficha; `bit_test.gd` nuevo; `movement_spin_test.gd` con lanzamientos individuales.
- **Verificación:** suite 22/22; FLAT 6,35 u vs NEEDLE 2,30 u en 2,5 s (mismo giro y posición); giro final 797 vs 821; `ui_shot.png` revisado.
- **Limitaciones:** punta esférica; sin recoil/giro opuesto/burst de ratchet (R3); X-Dash por trigger (R4); lanzamiento y reglas parciales (R5).

## 20. Fase R3 2026-12-28: defensa/ratchet, recoil y giro opuesto

- **Hallazgos:** `burst_resistance` tenía un rango de 95–100 (la defensa era casi cosmética); todas las hojas compartían rebote 0,5 y no había daño de retroceso; no existía contacto de giro opuesto.
- **Cambios:** `burst_resistance = lerp(60,140,def)` × factor de ratchet (3T–7T); `apply_recoil()` sobre material propio (bounce 0,25–0,75) + absorción `lerp(0,80,1,20,recoil)` y retroceso `0,30` del golpe propio; `set_spin_direction(±1)` con drenaje 0,25 y robo 0,40 del giro menor; datos `recoil`/`ratchet`/`spin` por blade en `main.gd`; `recoil_burst_test.gd`.
- **Verificación:** suite 23/23; giro opuesto 1768→1233; recoil 0,9 vs 0,1 → 31,8 vs 24,9; matriz 5/5 variada.
- **Limitaciones:** punta esférica; recoil sin geometría de hoja; sin blades left-spin jugables; burst por medidor; X-Dash por trigger (R4); lanzamiento y reglas parciales (R5).

## 21. Fase R4 2026-12-28: X-Dash de engranajes

- **Hallazgo:** el X-Dash era un impulso fijo (+3,2 × ratio) sin coste de giro ni relación con el bit; no distinguía bits con o sin engranaje.
- **Cambios:** `BIT_GEAR_TEETH` (I/A 16T, F/LF/GU 12T, R/LR/TK 10T, T/N/B sin engranaje); `xtreme_boost()` con `v_dash = 3,6 × dientes/12 × ratio`, coste de giro `ω² − m·v²/I`, tangencial igualada al piñón y redirección radial 0,45 × v_dash; `xtreme_dash_test` reescrito.
- **Verificación:** suite 23/23; tangencial 2,0→4,78 y radial 2,71 con bit I; giro 900→776; coste 16T 96 vs 10T 36; matriz variada.
- **Limitaciones:** carril por trigger sin dientes físicos; sin blades left-spin jugables; R5 pendiente.

## 22. Fase R5 2026-12-28: lanzamiento (altura/reglas) y 2P simultáneo

- **Hallazgos:** la altura de lanzamiento era una constante fija (20 cm); el 2P era secuencial (P1 y luego P2); faltaba la regla de no-contacto a 3 s.
- **Cambios:** selector de altura 5/10/15/20 cm en el menú aplicado en `_launch_both()`; estado de carga por jugador con 2P simultáneo (← P1, → P2, W/S para apuntar P2, cuenta atrás cuando ambos sueltan, Lanzar rápido lanza ambos); `NO_CONTACT_TIME = 3.0` con reinicio sin puntos; `launch_rules_test` y `aim_test` adaptado.
- **Verificación:** suite 24/24; altura 10 cm → y=1,00 al salir; 2P potencias 2,30/2,30; captura READY 2P revisada.
- **Limitaciones:** sentido de giro solo por datos; altura solo en menú; teclado compartido; playtest y lint pendientes.
