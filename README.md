# BEYBLADEX

Prototipo jugable de combate de blades en Godot 4.8. El proyecto activo está en `beebladex/`; el código web/TypeScript de la raíz es legado.

## Jugar

Abre `beebladex/project.godot` con Godot 4.8 y ejecuta el proyecto. Elige modo, blades, lanzador, estadio y altura. En preparación, apunta, mantén la carga y suéltala para lanzar. El primer jugador que alcanza 4 puntos gana.

En el mando DragonRise numerado, la cruceta o el stick navegan, **3** inicia, los botones frontales o gatillos cargan y sueltan el lanzamiento, y **Select** vuelve al menú. En combate, **3/1** da impulso y **LB/RB** activa defensa. Hay diferencias en 2P con mando compartido; consulta la guía completa. La navegación y los números se comprobaron físicamente; la carga y Select de la última versión siguen pendientes de confirmación física.

En teclado, ↑/↓ y ←/→ navegan el menú; ← carga para P1 y soltar lanza. En combate Espacio da impulso y Q defiende. R/Esc vuelve al menú con dos pulsaciones. Consulta [la guía de juego](docs/GUIA_DEL_JUEGO.md) para 2P, reglas, puntuación, controles y límites.

## Documentación

- [Guía del juego y controles](docs/GUIA_DEL_JUEGO.md).
- [Propuestas de jugabilidad y emoción en combate](docs/MEJORAS_JUGABILIDAD.md).
- [Arquitectura, física y mantenimiento](docs/ARQUITECTURA.md).
- [Catálogo de los 17 blades](docs/CATALOGO.md).
- [Estado vigente y verificación](docs/STATUS.md) y [bitácora](memory.md).
- [Historial](docs/HISTORY.md), [auditoría](docs/AUDIT.md), [especificación](docs/GAME_SPEC.md) y [análisis previo](docs/JUGABILIDAD_Y_GRAFICOS.md). Los documentos históricos pueden describir versiones anteriores; prevalece STATUS.md.

## Comprobaciones

```bash
bash beebladex/tests/run_all.sh            # importación, smoke y pruebas headless
bash beebladex/tests/run_all.sh --render   # añade pruebas con ventana
```

En esta máquina el ejecutable Godot se indica en [AGENTS.md](AGENTS.md) y la alternativa de Bash en [arquitectura](docs/ARQUITECTURA.md). Los diagnósticos `diag_*.gd` no forman parte de la suite. No hay build npm para el juego Godot ni se deben instalar paquetes sin autorización.
