# Beyblade X: blades, reglas y análisis del prototipo

Fecha: 2026-12-28

## 1. Qué es un Beyblade X (fuentes)

- Tres piezas: **hoja (blade)**, **trinquete (ratchet)** y **punta (bit)**. El tipo lo marca la hoja y la punta.
- Cuatro tipos: **Ataque**, **Defensa**, **Resistencia** y **Equilibrio**.
  - Ataque gana a Resistencia, Resistencia gana a Defensa, Defensa gana a Ataque. Equilibrio no domina a nadie.
  - Fuente: Takara Tomy, guía de inicio y páginas de producto; resumen de tipos en BeyMeta y XENITH CORE.
- Reglas: primero a **4 puntos**. Spin 1, Over 2, Burst 2, Xtreme 3.
  - Lanzamiento simultáneo en "3, 2, 1, Go Shoot", desde **20 cm o menos**.
  - Posición de lanzamiento (izquierda, derecha, centro) se decide antes y no se cambia.
  - Si el bey sale sin tocar al rival ("own finish"), el rival gana 1 punto y se repite.
  - Si un bey vuelve a la zona de combate, el finish se **anula** (reverse).
  - Fuente: reglamento oficial Takara Tomy, 12.ª edición (marzo 2026); SEQ y WBO para los términos.
- Estadio Xtreme: base casi cuadrada, casi toda cubierta, **Xtreme Line** con dientes, 2 Over y 1 Xtreme.
  - El bit lleva engranajes: al morder la Xtreme Line el bey acelera (**X-Dash**).
  - Fuente: Takara Tomy, reglamento; wiki de la serie.

## 2. Cualidades y defectos de cada blade (datos oficiales)

Estadísticas en la escala oficial (Ataque / Defensa / Resistencia). Se refieren a la hoja, no a la punta.

| Blade | Tipo | A / D / R | Cualidades | Defectos |
|---|---|---|---|---|
| Sol Eclipse D 5-70 TK | Equilibrio | 47 / 33 / 20 | Hoja reversible: modo Upper para atacar, modo Smash para defender. 8 modos con el bit. Se adapta. | Solo 32 g. No gana en ninguna estadística. Hay que elegir modo antes de lanzar. |
| Drake Brave G 4-70 I | Ataque | 82 / 24 / 19 | El ataque más alto. 53 g. Hojas altas (upper) y punta Ignition con 16 dientes: X-Dash rápido. | Resistencia 19. Muy alto (90). Si el primer golpe falla, pierde giro. Se sale fácil si se lanza plano. |
| Hells Scythe 4-60 T | Equilibrio | 35 / 40 / 40 | Cuatro hojas de golpe para desequilibrar. Buen giro para un tipo mixto. | No destaca en nada. Contra un especialista en su terreno, pierde. |
| Knight Shield 3-80 N | Defensa | 20 / 55 / 25 | Seis hojas que absorben el impacto. Contraataca con rebote alto. Aguanta la salida. | Ataque 20. Si no contraataca, no puntúa. "Defensa" no significa que no haga burst. |
| Unicorn Delta PO 3-60 GU | Equilibrio | 15 / 15 / 10 (hoja) | Hoja asimétrica: un punto de ataque fuerte y el resto desvía. Tres estilos según el over-blade. | Depende de la puntería: si no pega con el punto fuerte, no hace daño. 37,4 g. |
| Genesis Valtryek | — (serie Burst) | — | Modelo clásico y vistoso. | No es Beyblade X. No se puede mezclar con piezas X. |
| Victory Valkyrie | — (serie Burst) | — | Modelo clásico ligero. | No es Beyblade X. |
| Gravity Destroyer | — (serie Metal) | — | Modelo reconocible. | No es Beyblade X. |

Fuentes: base de datos phstudy (piezas y estadísticas), página oficial CX-09, wiki Beyblade X (DrakeBrave), BeyBrew (Hells Scythe, Knight Shield), okuyama3093 (Unicorn Delta).

## 3. Análisis: ¿cumple el prototipo?

### Cumple
- Partida a 4 puntos con los puntos correctos: Spin 1, Over 2, Xtreme 3, Burst 2 (`rules.gd`).
- Fin por giro agotado, salida o burst. gana el primero que termina; empate si es simultáneo.
- Zonas Over y Xtreme con anillo de asentamiento, y anulación si el bey vuelve a la zona de combate.
- Own finish: si un bey sale sin tocar al rival, el rival gana 1 punto y la batalla se repite.
- Estadio procedural con medidas BX-10 (base 4,4 x 4,3; zona 3,65 de diámetro).
- Lanzamiento simultáneo en 1P y controles de carga por tecla. Cámara 3/4 y HUD de giro y burst.

### No cumple (defectos)
1. **Altura y posición de lanzamiento**: sale a 20 cm fijos y no hay elección de lado ni sorteo.
2. **X-Dash**: es un boost por zona. No hay engranajes del bit ni aceleración real en la Xtreme Line.
3. **Burst visual**: al hacer burst se oculta el modelo. No se separan las piezas.
4. **Beyblades de otras series**: hay 3 modelos Burst/Metal en el selector. No son Beyblade X y confunden.
5. **2P**: sigue siendo secuencial, no simultáneo real con dos mandos.
6. **Choque frontal con potencia igual**: puede acabar en empate de giro sin pelea.
7. **Tipos sin tuning**: ya cambian la física (ver abajo), pero falta el ajuste fino de playtest.

### Comparación de reglas (resumen)

| Regla real | Prototipo |
|---|---|
| 4 puntos, Spin 1 / Over 2 / Burst 2 / Xtreme 3 | Sí |
| Fin por giro, salida o burst | Sí |
| Reverse si el bey vuelve | Sí |
| Own finish: 1 punto al rival y repetir | Sí |
| Lanzamiento a ≤ 20 cm, posición fija | Altura fija, sin elegir lado |
| Lanzamiento simultáneo con cuenta atrás | Simultáneo en 1P; 2P secuencial |
| X-Dash por engranajes en la Xtreme Line | Boost por trigger |
| Tipos con ventaja y desventaja | Sí: estadísticas y tabla de tipos |

## 4. Qué se cambió en esta sesión

- Tipografía: fuente **Rajdhani** (SIL OFL) para todo el HUD y los menús, con tamaños y jerarquía por nivel.
- Interfaz: panel de ajustes abajo a la izquierda; marcador centrado arriba; SPIN y BURST separados por jugador en las esquinas; pista abajo al centro.
- Datos de blades: nombre completo, tipo en color, estadísticas oficiales, y una línea de cualidad y otra de defecto por blade.

### Ya implementado (Fase 1, primera parte)

- **Own finish:** salir sin contacto da 1 punto al rival y repite la batalla (`rules.gd`).
- **Tipos en la física:** `apply_stats()` traduce A/D/R a golpe, lanzamiento, burst y pérdida de giro (`beyblade.gd`). Cada bey golpea con su ataque y recibe con el del rival.
- **Golpes con ventana:** `contact_damage_cooldown` de 0,20 s evita que un contacto mantenido haga burst en dos fotogramas.
- **Ventajas de tipo:** ataque > resistencia > defensa > ataque; equilibrio neutral. Con ventaja el daño sube un 25 % y en contra baja un 20 % (`Rules.type_multiplier`).
- **Modelos de otras series:** aparecen en el selector pero deshabilitados y marcados `no jugable`.

## 5. Siguiente paso propuesto (Fase 1)

1. Elegir lado de lanzamiento y cuenta atrás con altura de 20 cm.
2. Quitar los modelos Burst del selector o marcarlos como "no jugable".
3. Burst visual: separar las piezas al romper.
4. Tabla de ventajas por tipo (ataque > resistencia > defensa > ataque) además de las estadísticas.
5. X-Dash real con engranajes en la Xtreme Line.
