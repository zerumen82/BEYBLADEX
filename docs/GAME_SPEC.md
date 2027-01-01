# BEYBLADEX — Especificación del juego (exacta)

> Documento de referencia. Si algo cambia, se actualiza aquí primero.
>
> Nota 2026-12-28: las secciones 14-17 y 121+ pueden contener afirmaciones históricas desfasadas; el estado operativo está en `docs/STATUS.md` y `memory.md`.

## 1. Estado actual (real)

- Fecha: 2026-12-28
- Proyecto Godot 4.8 en `beebladex/` (Forward+, Jolt Physics configurado).
  - Config: `beebladex/project.godot` (nombre: `BEEBLADEX`, main scene: `res://scenes/main.tscn`).
- **Prototipo jugable en Fase 0/1 (playtest gráfico pendiente):**
  - Estadio procedural BX-10 escalado 1.4x (base 6.16x6.02, zona 5.12 de diámetro, ridge 2.94, paredes 0.56x0.31) con blades de 0.35 de diámetro (colisión 0.175); más rebotes (bey/paredes 0.85, bey-bey 0.7).
  - 2 Beyblades cargados desde modelos GLB, selector P1/P2 + 1P vs CPU / 2P local secuencial.
- Lanzador procedural realista fijo por teclado (←/→ cargar, soltar lanzar), poder 0.6-4.0, altura de lanzamiento 20 cm, ambos lanzan en 1P/CPU; 2P local secuencial. Se oculta al lanzar (`launched`) y cuando caen las hojas (burst/out-of-play), y reaparece al reiniciar la batalla. En `SELECT` va el menú/estado (blade, modo, marcador); en `READY_P1/P2` se oculta el menú y se muestra HUD con `ChargeBar`/`ChargeStatus` para cargar dentro de la arena; en `LAUNCH/BATTLE/RESULT`, HUD con energía/burst/marcador. En 1P “Iniciar partida” va a `READY_P1`; carga con ←/→ y sueltas para el 3-2-1/lanzamiento, y “Lanzar rápido” (2.5) es alternativa. En 2P va a READY y “Lanzar rápido”/teclado es secuencial (P1 y P2).
- Combate: spin/burst/zonas, own finish, tipos con tabla A/D/R, daño por atacante y potencia de lanzamiento (0.90-1.10), fin por SPIN/BURST/OVER/XTREEME, match a 4. Giro 900 con decay lento; daño/enganche con radius 2.5, multiplicador de lanzamiento 5.0 y tope de daño 2.4 para potencia ≥3.0 / 3.0 para <3.0; al bajar el spin de 2 durante 0.35 s el bey deja de forzar el eje y se tumba. El split de topes alarga 4/1-4/2 y mantiene 2/1 finito.
- Evidencia: suite headless verde (rules 16/16, battle_matrix 5/5 con 2/1 1422 2/0, 3/2 737 2/0, 4/3 520 0/3, 4/1 566 0/2, 4/2 391 2/0, launcher PASS, launcher_hide PASS, start_flow PASS (SELECT→READY HUD/charge→carga/soltar→3-2-1→BATTLE/lanzadores ocultos), collision_density 10 contactos, low_spin_fall PASS, low_power 2/0, fase0 P1 4/0 en 2, battle_duration 2/0, movement spin 932, launch_physics max ≤2.48, proportions PASS); import/smoke OK. Render `ui_shot.png` (menú) y `burst_shot.png` (combate+HUD+burst) regenerados (rojos 0/26 px, sin recuadros).
- **Pendiente:** playtest gráfico/sensación y tuning; 2P simultáneo, X-Dash completo, audio/mobile/export; física por piezas/3on3 (Fase 2).

## 2. Objetivo

Juego de combates de Beyblade en 3D, con sensación realista de lanzamiento y colisiones, jugable en PC y con posibilidad de exportación a móvil.

## 3. Plataforma y distribución

- **Plataforma principal:** PC (Windows), ejecutable instalable (`.exe`).
- **No navegador como objetivo principal**.
- **Móvil:** posibilidad de exportación (Android) más adelante; los controles deben contemplar touch.
- Motor: **Godot 4.x** (proyecto actual en 4.8).

## 4. Modos de juego

- **1 jugador vs CPU**.
- **2 jugadores local** (mismo dispositivo/PC).
- (Futuro opcional, no comprometido): torneo/campeonato.

## 5. Vista y cámara

- **No** solo vista cenital (desde arriba).
- Vista de combate con **inclinación** (ángulo 3/4) que permita ver el estadio y los Beyblades.
- Cámara **controlable** por el usuario (rotar/orbitar para ver desde distintos ángulos).
- El estadio debe ser visible y legible durante el combate.

## 6. Estadio

- Estadio 3D tipo Beyblade: plato central + paredes/bordes curvos que contengan a los Beyblades.
- Dos posiciones de lanzamiento (Jugador 1 / Jugador 2 o Jugador / CPU).
- Centro marcado.

## 7. Lanzamiento (mecánica central, realista)

Antes del combate, el lanzamiento debe sentirse realista:

- Se ve el **lanzador** (representación visual del launcher).
- El jugador **arrastra** un control (drag) para cargar el lanzamiento.
- El arrastre tiene comportamiento de **resorte/contrarresistencia**: tirar hacia atrás carga potencia.
- Al **soltar**, el Beyblade se lanza.
- Parámetros del lanzamiento:
  - **Potencia**: proporcional a la distancia de arrastre.
  - **Dirección/ángulo**: determinada por la dirección del arrastre.
- Feedback visual: indicador de potencia y dirección durante el arrastre.

## 8. Beyblade (modelo de juego)

Cada Beyblade tiene (mínimo):
- Componentes visuales: Energy Ring/Layer, Frame/Disc, Blade/Tip (representación 3D simplificada).
- **Spin** (velocidad de rotación): disminuye con el tiempo por fricción.
- **Energía/vida**: disminuye por impactos y por desgaste; llega a 0 = derrota.
- Atributos por tipo (ej. ataque/defensa/resistencia) que afectan daño y estabilidad.

## 9. Combate y física

- Física 3D real (Jolt Physics).
- Colisiones entre Beyblades con transferencia de energía/daño.
- Condiciones de victoria:
  - El Beyblade rival se queda sin energía/spin.
  - El Beyblade rival sale del estadio (knock-out).
- Resultado de ronda visible (ganador/perdedor) y opción de reiniciar.

## 10. Interfaz (UI/HUD)

- Selector de modo: 1P vs CPU / 2P local.
- Durante combate: barras/valores de energía y spin por jugador.
- Estado de partida ("Listo", "¡Lanza!", "Combate", "Ganador").
- Botones/controles táctiles equivalentes para móvil.

## 11. Estructura prevista del proyecto (Godot)

```
beebladex/
  project.godot
  scenes/
    main.tscn
    stadium.tscn
    beyblade.tscn
    ui.tscn
  scripts/
    game_manager.gd
    launcher.gd
    beyblade.gd
    camera_rig.gd
  assets/
    models/
    materials/
    audio/
```

## 12. Fuera de alcance (por ahora)

- Multijugador online.
- Tienda/monetización.
- Físicas de destrucción de piezas reales/licencias de marcas.
- Port a consolas.

## 13. Criterio de "hecho" para el primer prototipo jugable

- Se puede abrir el proyecto en Godot y ejecutar la escena principal.
- Se ve el estadio 3D y dos Beyblades.
- El jugador puede lanzar con arrastre (potencia + dirección).
- Los Beyblades chocan, pierden energía/spin y hay un ganador.
- Funciona en PC; controles pensados para poder adaptarse a móvil.

## 14. Estado de implementación (Fase 0, 2026-12-27)

- Implementado: estadio procedural BX-10 con dimensiones/zonas/triggers Xtreme; beys con escala/masa/colisión real-ish, decaimiento de spin, burst meter/estado, finitas Spin/Over/Xtreme/Burst, reverso, out-of-play, no-contact y transferencia de spin; match 1v1 a 4 puntos con HUD de SPIN/BURST y score.
- Verificado headless: reglas 8/8, match a 4 PASS, low-power PASS (no estalling), import/smoke sin errores de script.
- Pendiente (Fase 1/2): 2P simultáneo, countdown/posiciones/altura de lanzamiento, launcher/audio, touch/mobile/export, tipos/estadísticas/personalización, burst visual con piezas separadas, X-Dash por engranajes, 3on3, física por piezas, tuning gráfico y cleanup de TS/Electron legacy.
- Detalle y evidencia: [AUDIT.md](AUDIT.md).

## 15. Estado actual (2026-12-27, spin preservation)

- Spin preservado: `_integrate_forces(state: PhysicsDirectBodyState3D)` re-afirma el spin por paso (`state.angular_velocity = axis * target_spin`) y conserva la transferencia de spin entre bey-bey cercanas; el decaimiento (`spin_decay=25`) sigue activo.
- Limpieza: sin prints de debug en `beyblade.gd`; temporales de diagnóstico eliminados (`tests/diag_spin.gd`, `proportions.png`).
- `battle_duration_test` relajada (un bey puede salir por OVER/zona; el test exige score > 0 y fin de batalla).
- Parámetros actuales: paredes 0.56x0.31, rim/pocket/ridge-collider removidos, Xtreme rails 12 sin dientes, daño/burst `contact_damage_scale=3.5`, `burst_sensitivity=12`, impacto max 6.0, `continuous_cd=true`.
- Limitaciones: p=4 con potencias iguales (4.0/4.0) queda degenerado (0/0 a 15 s); la batalla igual de potencia cae a draw por `max_battle_time` (60 s) o fin de spin. Playtest visual del usuario pendiente.

## 16. Estado actual (2026-12-27, combat realism)

- Paredes, paredes externas, rails Xtreme y suelo tienen `physics_material_override` (muros/rails fricción 0 / rebote 0.5; suelo fricción 0 / rebote 0.1); bey rebote 0.5; bey-bey rebote 0.8; transferencia de spin 0.04; `spin_decay=10`; estabilización giroscópica proporcional al spin (0.35) — un bey lento/caído se queda tumbado en vez de forzarse de pie.
- `launch_physics_test` verifica spin preservado tras el contacto (frame 60, eje del cuerpo >300) además de contención/max posición (600); `fase0_sim_test` usa poderes desiguales 4.0/2.0 (spin_decay 300) y pasa (P2 0/4, 3 batallas); `low_power_sim_test` ventana 12000 y acepta el draw por tiempo (60 s).
- Limitaciones: igual potencia 4/4 degenerado (0/0 a 15 s; draw por 60 s); playtest visual del usuario pendiente.

## 17. Estado actual (2026-12-27, fin por SPIN/salida)

- La batalla termina cuando un bey agota su spin (SPIN) o sale (OVER/OUT/BURST); sin empate por tiempo. `main.gd` quita el draw por `max_battle_time`; `beyblade.gd` marca SPIN al spin<0.5 (energía agotada) sin exigir velocidad ~0, y se eliminó `max_battle_time`.
- `low_power_sim_test` no acepta draw por tiempo y sale al terminar (early quit); con 2/2 acaba ~52 s con ambos spin 0 (SPIN simultáneo 0/0). `fase0_sim_test` usa decaimiento real (sin override `spin_decay=300`) y poderes 4.0/2.0; PASS (P2 0/4, 3 batallas).
- Limitaciones: igual potencia 4/4 puede acabar en SPIN simultáneo (draw) si ambos agotan a la vez; playtest visual del usuario pendiente.
