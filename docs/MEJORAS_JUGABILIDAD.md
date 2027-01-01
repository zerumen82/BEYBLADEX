# Propuestas para combates más emocionantes

Actualizado: 2026-12-31. Se indica qué tiene una primera implementación y qué
sigue como propuesta. Todas necesitan pruebas con jugadores. La defensa, el
X-Impulso, los trucos y el X-Dash ya existen.

1. **Defensa con ventana de precisión — base implementada.** Una defensa activada justo antes del
   impacto reduce más el daño y provoca un pequeño contraataque.
   Mantener coste y recarga para que no sea una protección permanente. Medir
   aciertos y asegurar que también sea útil con mandos de distinta latencia.
   La ventana actual es de 0,18 s; falta playtest y ajuste.
2. **Recuperación al borde.** Una maniobra limitada por ronda podría orientar
   el blade hacia dentro cuando está a punto de salir, pagando giro. Debe
   exigir anticipación y no impedir todas las salidas. Medir cuántas salidas
   se salvan y cuántas remontadas reales produce.
3. **Habilidades por tipo.** Ataque podría elegir una embestida, defensa un
   anclaje, resistencia una conservación breve y equilibrio una maniobra
   flexible. Usar recargas y costes visibles; comprobar que no haya una
   habilidad dominante para todas las pistas.
4. **Trucos comprensibles.** Mostrar qué ha activado cada truco y su efecto
   inmediato; evaluar reducir la influencia de la suerte o dar más señales
   previas. Comparar partidas con semillas repetidas para separar habilidad
   de azar.
5. **Más tensión al final — base implementada.** Marcar punto de partida, giro bajo y riesgo de
   burst con color, sonido y vibración opcional, sin tapar la pista. Probar
   que el aviso se entienda también sin audio y sin depender solo del color.
   Ya se muestra texto para giro bajo y peligro de burst en la barra.
6. **Impactos con consecuencias visibles — base implementada.** Distinguir roces, golpes fuertes,
   rebotes y pérdidas de giro con FX breves y sonidos diferentes. Medir que
   la información siga legible durante choques consecutivos y no penalice FPS.
   Ya se clasifica la velocidad del contacto con un aviso y dos sonidos.
7. **Rival con intención reconocible.** Mostrar si la CPU busca centro,
   carril o defensa; ajustar reacción e impulso por dificultad sin cambiar
   reglas físicas. Medir victorias y duración con varias parejas de blades.
8. **Identidad de los estadios.** Diferenciar rutas, riesgos y oportunidades
   de rebote con geometría verificable y señales visibles. Comparar por pista
   contactos, salidas, duración y variedad de ganadores; evitar que aumentar
   choques elimine el valor del lanzamiento.
9. **Elecciones entre rondas.** Permitir cambiar altura, ángulo o estrategia
   antes de la siguiente ronda, manteniendo el marcador. Especificar si se
   permite cambiar blade o lanzador antes de tocar balance o interfaz.
10. **Repetición corta del final.** Enseñar el último contacto o salida con
    una repetición que se pueda saltar. Evitar repetir una jugada equivocada
    y mantener el marcador y el ganador visibles.
11. **Mejor información del mando.** Permitir reasignar botones, guardar
    perfiles y mostrar controles según el dispositivo; validar desconexión y
    reconexión. La identificación física de 1–4 no sustituye un playtest de
    todas las acciones ni un sistema de reasignación.
12. **Datos de balance y pruebas de juego.** Registrar duración, contactos,
    victorias, tipos de final, uso de maniobras y remontadas en pruebas
    locales reproducibles. Complementar métricas con partidas humanas: pedir
    a cada jugador que explique quién ganó y qué decisión cambió la ronda.

La primera combinación aprobada —ventana de defensa, avisos de riesgo y
lectura de impactos— tiene una implementación inicial; aún debe probarse con
jugadores. Las demás propuestas no están implementadas.
