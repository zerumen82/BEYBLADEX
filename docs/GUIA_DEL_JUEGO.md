# Guía de BEYBLADEX

Actualizada: 2026-12-31. Esta guía describe el prototipo Godot actual. Las
ideas todavía no implementadas están en [MEJORAS_JUGABILIDAD.md](MEJORAS_JUGABILIDAD.md).
Las mediciones y limitaciones de cada cambio están en [STATUS.md](STATUS.md).

## Objetivo y preparación

En el menú se eligen 1P contra CPU o 2P, los blades, lanzador, estadio y
altura. En 1P se puede elegir el blade del rival y la dificultad Fácil, Normal
o Difícil. En P2 está seleccionado **Rival aleatorio** por defecto. Si eliges un blade concreto, jugarás contra él. En aleatorio se sortea al iniciar cada partida un blade jugable distinto del tuyo. El rival se mantiene entre rondas. En 2P, la fila Entrada permite teclado compartido, teclado más
mando, dos mandos o mando compartido. La primera persona que alcanza **4
puntos** gana la partida. En una ronda ambos blades se lanzan tras la cuenta
atrás. Los 17 modelos y sus valores figuran en [CATALOGO.md](CATALOGO.md).

## Mando DragonRise numerado

El mando conectado de esta máquina es DragonRise VID 0079/PID 0006. Sus
botones impresos se comprobaron físicamente: **1 = X, 2 = Y, 3 = A y 4 = B**
en la numeración interna normalizada de Godot. Las letras son una referencia
técnica; en la interfaz de este mando se muestran números.

| Situación | Control |
| --- | --- |
| Menú | Cruceta o stick: cambiar fila/valor; **3**: empezar. |
| Preparación 1P o mando dedicado | Apuntar con cruceta o stick; mantener y soltar un gatillo para cargar y lanzar. |
| Combate 1P o mando dedicado | **3**: X-Impulso; **LB**: defensa. |
| Salir de preparación, cuenta atrás, combate o resultado | **Select** vuelve al menú con una pulsación. |
| Resultado | **3**: continuar. |

En **mando compartido** P1 carga con **gatillo izquierdo** y P2 con
**gatillo derecho**; en combate **3** impulsa P1 y **1** impulsa P2;
LB defiende P1 y RB defiende P2. Ambos deben soltar la carga para que empiece
la cuenta atrás. Los modos con un mando y un teclado asignan el segundo
jugador según la fila Entrada. La navegación del menú y la identificación
1–4 se han probado físicamente; la carga y la salida con Select de la última
versión siguen pendientes de confirmación física.

En otros mandos se usan los nombres normalizados A/B/X/Y de Godot. El
probador técnico de entradas se abre y cierra con F1/Tab; no se abre con
Select ni aparece durante una partida normal.

## Teclado y ratón

En el menú, ↑/↓ cambian de fila y ←/→ cambian el valor; Enter/Espacio inicia
desde las filas de selección y alterna el modo en su fila. El ratón también
puede elegir los controles del menú. P1 apunta con ↑/↓ y mantiene ← para
cargar: **soltar** confirma su lanzamiento. En 2P, P2 apunta con W/S y carga
con →. Espacio ofrece lanzamiento rápido con potencia predeterminada.

Durante el combate, Espacio da X-Impulso a P1 y Q activa su defensa; en 2P
Enter y P corresponden a P2. C cambia la cámara, la rueda la acerca o aleja,
M silencia y R/Esc vuelve al menú con dos pulsaciones. En resultado Enter
continúa sin esperar al final de la melodía.

## Lectura del combate

P1 se identifica con cian y P2 con naranja. Cada jugador tiene una barra de giro junto al marcador superior. El texto bajo cada barra indica el riesgo de burst y la recarga. ROCE, IMPACTO y GOLPE FUERTE clasifican
la velocidad de cierre del contacto.

El X-Impulso aplica un tirón hacia el rival, cuesta el 12 % del giro y tiene
2,5 s de recarga. La defensa dura 0,9 s, cuesta el 8 % del giro y reduce a la
mitad el daño de burst recibido mientras está activa. Si un impacto con
velocidad de cierre de al menos 6 llega en los primeros 0,18 s, la defensa
perfecta deja pasar el 25 % de ese daño y empuja ligeramente al rival. Un
roce no activa el contraimpulso. **Comparten recarga**:
hay que elegir ataque o defensa. No garantizan una remontada. El X-Dash del
carril es otra mecánica y depende de la entrada y del giro disponible.

| Final de ronda | Puntos para el rival |
| --- | ---: |
| Spin: el blade pierde su giro | 1 |
| Over: salida por zona Over | 2 |
| Burst: se rompe | 2 |
| Xtreme: salida por zona Xtreme | 3 |
| Salida propia sin haber contactado | 1 |

Finales casi simultáneos pueden dar empate sin puntos. El juego incluye una
resolución de muerte rápida para determinados empates de giro. Las
ventajas de tipo son ataque sobre resistencia, resistencia sobre defensa y
defensa sobre ataque; equilibrio es neutro. Estadísticas, bit, masa, ratchet,+suerte, truco y rasgos del estadio influyen en la simulación.

## Estadios, audio y límites actuales

Hay ocho pistas con distintas formas y rasgos: BX-10 Xtreme, BX-10 Clásico,
Óvalo Coliseo, Octágono Fortaleza, Velódromo, Diamante Solar, Búnker y
Hyperion 95. Sus cuencos tienden al centro: sin terrace ni banco exterior,
el perfil desciende hacia el centro; mantienen sus diferencias de forma,
agarre, desgaste, X-Dash y rebote.

Los efectos de combate son procedurales. Las sintonías electrónicas de
victoria y derrota son archivos instrumentales originales de 3 s. Una ronda
avanza automáticamente cuando termina la sintonía; se puede continuar antes.
En 2P el audio de victoria o derrota se presenta desde la perspectiva de P1.

La física usa Jolt para contactos y un estado de energía para el giro; la
colisión principal del blade es esférica. El aspecto y la sensación requieren
playtest humano, igual que el lanzamiento y Select del mando físico tras el
último cambio. No se ha certificado una simulación física completa ni una
escala exacta de cada pieza real.

## Desarrollar y comprobar

Proyecto: `beebladex/`; ejecutable Godot 4.8 console: ruta documentada en
`AGENTS.md`. La suite es `bash beebladex/tests/run_all.sh` y añade capturas
con `--render`; en Windows puede usarse el Bash de Git si WSL no arranca.
Los scripts `diag_*.gd` son diagnósticos y no forman parte de la suite. No se
instalan herramientas ni paquetes sin autorización. Consultar [STATUS.md](STATUS.md)
y [memory.md](../memory.md) para resultados reales, fallos y pendientes.
