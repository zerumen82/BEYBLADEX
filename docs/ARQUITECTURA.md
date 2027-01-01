# Arquitectura y mantenimiento

Actualizado: 2026-12-31. [STATUS.md](STATUS.md) es la fuente del estado y
verificación; [GUIA_DEL_JUEGO.md](GUIA_DEL_JUEGO.md) explica controles y reglas.

## Estructura activa

- `beebladex/project.godot`: configuración y escena principal.
- `beebladex/scenes/main.tscn` y `scripts/main.gd`: menú, estados `SELECT`,
  `READY_P1/P2`, `LAUNCH`, `BATTLE`, `RESULT`, interfaz, entrada, marcador,
  sonidos y coordinación de ronda/partida.
- `scenes/beyblade.tscn`, `scripts/beyblade.gd`: cuerpo físico, giro como
  energía, punta, contacto, daño de burst, trucos, impulso, defensa y FX.
- `scripts/stadium.gd`: catálogo de ocho temas, límites por ángulo, cuenco,
  malla, colisión, zonas y rasgos. `floor_height` gobierna superficie visual
  y colisión; desde la cresta el perfil queda plano y el cuenco tiende al
  centro (sin terrace ni banco exterior); las pistas mantienen formas y
  parámetros distintos.
- `scripts/rules.gd`: finales, puntos, empate y ventaja entre tipos.
- `scripts/config.gd`: parámetros compartidos de muerte rápida, defensa,
  pendiente del carril y cámara. Otros parámetros editables siguen en sus
  recursos, escenas o scripts correspondientes.
- `scripts/gamepad_input.gd`: lectura de dispositivos, traducción del
  DragonRise no reconocido, eventos y modo de inyección de pruebas.
- `scripts/audio.gd`: efectos sintetizados y carga en caché de
  `audio/victory.wav` y `audio/defeat.wav`, sintonías electrónicas de 3 s.
  Los archivos de continuación asociados no son recursos jugables.
- `scripts/camera_rig.gd`, `ui/score_board.gd`, `ui/battle_meter.gd`, `ui/blade_preview.gd` y
  `ui/splash_screen.gd`: cámara, marcador, fichas y pantalla de arranque.
- `tests/*_test.gd` y `tests/run_all.sh`: aceptación automatizada; `diag_*.gd`
  son diagnósticos. Los pasos con ventana no funcionan con renderer dummy.

## Física y flujo

La simulación física usa 120 Hz y contactos Jolt entre cuerpos. El giro no es
un eje físico completo: `desired_spin` representa energía de giro, con
decaimiento, transferencia y efectos de punta. El colisionador principal es
una esfera de radio 0,16 unidades y el modelo visual se ajusta a ella. Los
valores de masa, tipo de bit, recoil, ratchet y estadísticas se aplican al
escoger blade. El giro visual está desacoplado y limitado para evitar que el
muestreo de pantalla aparente reversión.

El jugador apunta y carga en preparación. Al soltar, se guarda potencia; en
2P se espera a ambos. La cuenta atrás lanza los dos cuerpos. Los contactos y
zonas alimentan reglas de finalización; el marcador suma puntos y la primera
persona con 4 gana. El impulso y la defensa comparten recarga por jugador y
descuentan giro; la defensa reduce daño de burst durante su ventana y tiene
una ventana más corta de defensa perfecta con contraimpulso. Cada barra
visualiza el giro, el riesgo de burst y la recarga del jugador que la
corresponde, sin inventar una vida.

## Mando y diagnóstico

Godot detecta el DragonRise VID 0079/PID 0006 sin perfil conocido. Su perfil
local traduce botones físicos al esquema de Godot. En una prueba física, los
botones impresos 1, 2, 3 y 4 emitieron índices crudos 0, 1, 2 y 3; por tanto
se traducen a X, Y, A y B. La cruceta utiliza índices 11–14; 6 y 7 se tratan
como gatillos digitales en este perfil. No extrapolar este perfil a otros
mandos sin probarlos. La interfaz traduce los rótulos al mando numerado.

Select/Back vuelve directamente al menú en preparación, cuenta atrás,
batalla y resultado. El probador se reserva a F1/Tab, y el diagnóstico
`tests/diag_pad_numbered.gd` registra la correspondencia física. Hay tests
por inyección, pero no prueban pulsaciones físicas: registrar el resultado de
la prueba del jugador por separado en `memory.md`.

## Verificación y límites

`tests/run_all.sh` ejecuta importación, smoke y scripts headless; `--render`
añade capturas y una prueba de lanzamiento en ventana. Consultar el archivo
para la lista realmente ejecutada; se excluyen diagnósticos y hay timeout por
paso cuando el comando está disponible. Con Windows sin WSL puede invocarse
`C:\Program Files\Git\bin\bash.exe` explícitamente. La captura
`hud_review.png` es evidencia visual estática, no prueba de sensación.

No se ha comprobado el lanzamiento y Select con el mando físico en esta última
versión, ni la sensación de balance con personas; algunas salidas de Godot
señalan recursos aún en uso al cerrar tests. Tampoco consta lint GDScript
independiente ni revisión independiente con APPROVE. No declarar el trabajo
terminado con esos puntos pendientes ni instalar herramientas sin aprobación.
No hay repositorio Git ni build npm aplicable al juego Godot en este entorno.
