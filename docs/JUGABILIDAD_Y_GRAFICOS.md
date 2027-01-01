# BEYBLADEX · Jugabilidad, estadios y dirección gráfica

El [relevo vigente](STATUS.md) indica qué propuestas están implementadas y las pruebas de esta versión.

## Cómo se juega

En el prototipo se eligen modo, lado y beys. P1 mantiene ← para cargar y suelta para confirmar. La CPU elige su potencia. En 2P ambos cargan a la vez (P1 ←, P2 →). Los dos beys salen juntos tras la cuenta atrás. El lanzamiento apunta hacia el lado contrario. La carga cambia la fuerza y ↑/↓ giran el lanzamiento ±18° (implementado, `aim_test`), suficiente para buscar el centro o el carril.

El duelo de referencia se gana al alcanzar cuatro puntos. Si el rival deja de girar primero, se obtiene un punto (Spin). Si se desmonta, dos (Burst). Si entra por completo en una zona Over y no regresa, dos. En la zona Xtreme, tres. Una vuelta al área de combate mientras sigue girando cancela esa salida. El prototipo conserva una regla propia para finales sin contacto, denominada OWN. [Reglamento de Takara Tomy, pág. 2](https://beyblade.takaratomy.co.jp/beyblade-x/_image/regulation_en.pdf#page=2)

## Qué aporta el estadio

| Referencia | Decisión de juego | Propuesta para el proyecto |
|---|---|---|
| BX-10, duelo | Orientar el ataque hacia una de las dos salidas Over o la Xtreme. La punta puede engranar con el carril y acelerar. | Pulir el estadio actual. El jugador debería identificar los valores de las tres salidas antes de lanzar y provocar un enganche de forma repetible. |
| BX-32 Wide, tres participantes | Un tercer bey cambia el ángulo del siguiente encuentro. | Evaluar una arena propia más ancha cuando exista un modo de tres participantes. El formato de torneo 3on3 utiliza un bey por jugador y ronda. |
| Infinity, planta alargada | La distancia entre extremos cambia dónde se cruzan dos trayectorias. | Ensayar una segunda pista original con pasadas largas y comparar sus encuentros con los de la pista de duelo. |

Fuentes de referencia: [BX-10](https://beyblade.takaratomy.co.jp/beyblade-x/lineup/bx10.html), [BX-32](https://beyblade.takaratomy.co.jp/beyblade-x/lineup/bx32.html), [plantas y formatos](https://beyblade.takaratomy.co.jp/beyblade-x/_image/regulation_en.pdf), [mecanismo del carril](https://beyblade.takaratomy.co.jp/beyblade-x/manual/UX-04_manual.pdf#page=7).

## Jugabilidad propuesta

| Intervención | Motivo en el prototipo | Criterio de aceptación |
|---|---|---|
| Arbitraje y contacto | La matriz inicial premiaba al bey que sufría el final en los cinco casos. El daño se aplicaba hasta a 2,50 unidades entre centros. | Si P2 pierde por Burst, P1 obtiene dos puntos. Un cruce separado conserva ambas barras y el estado de contacto. Un choque frontal real produce daño. Verificar también duración y partidas a cuatro puntos. |
| Puntería | Implementado: ↑/↓ giran ±18° en pasos de 3° sin cambiar la potencia; el botón rápido entrega 2,5 (`aim_test`, `quick_launch_test`). | Con el mismo bey y potencia, poder dirigir un tiro al centro y otro hacia el borde. Comprobar la potencia real del botón. |
| Enganche del carril | Implementado: `xtreme_boost()` en el bey y `collision_mask = 2 \| 4` en el Area3D del carril, banda en el carril peraltado (r 1,53–2,38); `xtreme_dash_test` cubre tangencial, frontal y giro bajo. | La entrada tangencial con suficiente giro produce una aceleración visible. La entrada frontal rebota. Ensayar ambos tiros en entrenamiento. |
| Cuenco y choques | Implementado en R6: cuenco central poco profundo, cresta de tornado baja, carril peraltado (el radio de órbita depende de la velocidad) y asimetría para romper la simetría π. | Dos lanzamientos iguales deben chocar más de una vez en la ronda y ninguno debe quedarse clavado contra la pared. Medido: 1–2 choques por ronda; falta el playtest. |
| Identidad de los tipos | La ficha promete comportamientos específicos que cuesta reconocer en combate. | A igual lanzamiento, ataque alcanza antes el borde, defensa se desplaza menos tras el golpe y resistencia conserva el giro más tiempo. Comparar trayectorias y actualizar las fichas con los efectos medidos. |

## Mejoras gráficas propuestas

La revisión usa las [capturas del menú](../beebladex/ui_shot.png) y [del combate](../beebladex/burst_shot.png), a 1280 × 720. La sensación de cámara requiere una sesión en movimiento.

| Elemento | Cambio propuesto | Qué comprobar en pantalla |
|---|---|---|
| Cámara | Elevar ligeramente el ángulo y acercar el encuadre. | Ambos beys y las tres salidas visibles, incluida la trayectoria junto a la pared delantera. |
| Materiales y salidas | Suelo satinado claro, pared más oscura, sombra de contacto y marcas de forma distinta con valores 2, 3 y 2. Activar la señalización de bolsillos desde el montaje del estadio. | Un jugador nuevo identifica la salida de tres puntos y distingue el aterrizaje. |
| Identidad y efectos | Marcas de forma y color por jugador, estela breve para el carril y destello en el impacto. | Seguir un bey en un cruce y reconocer el instante de aceleración. |
| Resultado y HUD | Situar el resultado junto al marcador, dejar visible el último golpe y alinear las barras de giro y Burst. | El texto identifica quién ganó y cuántos puntos obtuvo sin tapar la zona del choque. |
| Selección | Mostrar el modelo en la mitad derecha con iluminación lateral y una diferencia de manejo comprobada. | El jugador reconoce su elección y puede explicar qué lanzamiento quiere intentar. |

## Prueba jugable propuesta

Repetir tres rondas en el mismo estadio. Buscar un Spin, una salida lateral y un ataque desde el carril. Registrar potencia, dirección, contacto, final, ganador y puntos. Pedir al jugador que cuente qué ocurrió antes de leer el marcador. Para la duración, comparar las mismas parejas de potencia a 60 FPS fijos. El conteo de fotogramas de proximidad no permite saber cuántos impactos distintos ocurrieron.

La ejecución de cada cambio y sus resultados se registran en la [bitácora](../memory.md).

### R10 (presentación y estadios)

- **Giro:** `visible_spin_hz` 26 Hz con estela `SpinRing` de 5 segmentos; la precesión física (2,4 Hz) no se toca para no romper el combate. La prueba es visual: que se lea más rápido y sin detención.
- **Ganador:** `WinnerLabel` a 62 px con «¡GANA <blade>!» + fin (+ puntos), pop y un FX 3D dorado sobre el bey. La captura `beebladex/result_r10.png` ya lo muestra.
- **Potencia:** spin 0,35–1,25 ×, carrera 0,65–1,15 ×, salida 0,80–1,10 × y daño 0,75–1,35 ×. Un lanzamiento debil se nota sin volverse inservible.
- **Estadios:** `beebladex/stadium.gd` define 4 temas con el mismo cuenco y física; el menú los elige con el selector «Estadio» y reconstruye el escenario. Los GLB reales de otras generaciones quedan como referencia futura, no como arena física.

### R11/R12 (centro plano, giro realista y lanzador)

- **Centro:** `bowl_depth` 0,06 y `ridge_bump` 0,015. Alturas medidas: centro 0,000; r 0,50 → 0,010; r 1,00 → 0,040; cresta r 1,47 → 0,102; carril r 1,95 → 0,105. El centro no tiene plataforma; `CenterMark` es un disco dorado de radio 0,22 que sobresale 3 mm y se ve claramente desde la cámara de juego.
- **Giro:** a giro lleno 28 Hz; al bajar el giro la velocidad visual cae con `0,12 + 0,88·ratio` y se detiene por debajo del 3,5 %. La estela `SpinRing` usa 7 segmentos, radio 1,95× el blade, alpha 0,85 y glow 3,0.
- **Cámara:** vista de jugador a distancia 8,4 y pitch -30°; las cuatro esquinas del estadio siguen dentro de pantalla.
- **Lanzador:** `Grip` con cuerpo metálico, almohadilla de goma y cresta de acero; `LoadingPin` se desliza 0,10 con la carga; `PowerLED` crece con la carga.
- **Suelo:** tema clásico más contrastado (floor 0,46/0,50/0,56, wall 0,62/0,66/0,74, luces 1,8/1,6) para que los blades y la estela destaquen.
- **Capturas:** `beebladex/stadium_top_r11.png`, `beebladex/launcher_charging_r12.png`, `beebladex/battle_r12c.png`.

### R13 (anillo tornado pintado)

- Eliminado el toro `TornadoRidge` y su relieve; `ridge_bump = 0.0`.
- El anillo que rodea el centro es una línea dorada plana (`_bowl_ring`, radio 1,57, 6 mm de lift) que sigue la superficie del cuenco.
- Perfil continuo: centro 0,000; r 1,47 0,060; r 1,60 0,030; r 1,95 0,105; r 2,56 0,591.
- Capturas: `beebladex/stadium_flat_r13.png`, `beebladex/battle_r13.png`.

### R14/R15 (miniaturas, tipografía, lanzadores y retrato del ganador)

- **Miniaturas de blades:** PNG 384×384 transparente en `beebladex/ui/blades/` para los 5 modelos jugables; 68 px en el menú (P1/P2) y 48 px en el HUD, con borde del color del tipo.
- **Tipografía:** título 38, subtítulo 13 cian, etiquetas de fila 14 mayúsculas, nombres 22, tipos 15, descripciones 15 más claras, pista 15 y estado de carga 18 bold; panel del menú 580×680.
- **Lanzadores:** selector con 3 tipos que cambian cuerpo, luces y números reales: Estándar (×1,00 potencia / ×1,00 giro / ±18°), Turbo (×1,12 / ×1,06 / ±15°, rojo con rejillas y escape), Precisión (×0,95 / ×1,00 / ±24°, cian con raíl y mira). `launcher_spin_mult` en `beyblade.gd`, multiplicador de potencia en `_launch_both()` y tope de puntería en `_aim_max_deg()`.
- **Miniaturas de lanzadores:** `beebladex/ui/launchers/{standard,turbo,precision}.png` a 68 px en la fila Lanzador, con borde del color del tipo.
- **Ganador:** retrato de 172×172 sobre el banner «¡GANA <blade>!», con borde/glow del color del ganador y pop 0,72 → 1,0; oculto al reiniciar o en la cuenta atrás.
- **Capturas:** `beebladex/menu_r15.png`, `beebladex/battle_r14.png`, `beebladex/winner_r15.png`. Suite 24/24.


### R16 (catálogo, suerte, trucos y estadios con carácter)

- **Catálogo:** 16 blades jugables (5 de X + 11 clásicos/nuevos) con estadísticas, bit, masa, ratchet, suerte, truco y miniatura. Modelos que venían de pie se tumban con `model_tilt_degrees` (`tilt` en el catálogo).
- **Suerte:** `luck` 40–70 por blade; `luck_factor` 0,80–1,20 por ronda con RNG propio; visible en el HUD (`SUERTE 62 (+4 %)`). Aumenta crítico (4,5 % × factor, +25 % daño) y probabilidad de truco.
- **Trucos:** `smash` (+30 % daño), `guard` (-50 % daño recibido), `drain` (roba 6 % de giro), `dash` (impulso al centro), `ghost` (esquiva 35 %). Se activan desde el segundo contacto y se anuncian en el centro.
- **Estadios:** `BX-10 clasico` neutro; `Burst azul` agarre +15 %; `Metal rojo` rebote +35 %/desgaste +10 %; `Noche X` X-Dash +30 %/desgaste -10 %. El rasgo se ve en el menú y bajo el marcador.
- **Capturas:** `beebladex/menu_r16.png`, `beebladex/battle_r16.png`, `beebladex/trick_r16.png`. Suite 24/24.


## Fase R17 · lanzadores, cámara y marcador

- **Lanzadores:** salen de la pista: se sostienen fuera del borde (`z = ±3.28`, `x = ±1.05`, altura 0.62 + hasta 0.22 según la altura de lanzamiento), inclinados -7°, apuntando al punto de salida y con luz/franjas de acento. Visibles en READY/LAUNCH; ocultos en combate.
- **Estadio:** sin números de puntos (2/3) en el borde; solo bandas planas.
- **Cámara automática por defecto:** lado de P1 (`set_player_side`), pitch -47° y distancia 9.6 en preparación (para ver al bey de P1 sobre el borde), -32° y 8.9 en combate con seguimiento suave del centro de los beys. `C` cicla auto/jugador/cenital/frontal; ratón derecho o rueda → libre.
- **Marcador:** `ui/score_board.gd` dibuja una hoja de beyblade (ala cian P1, ala naranja P2, rotor dorado giratorio) con los nombres de las blades y marcador 46 px; el HUD de esquinas y el banner de victoria usan el nombre, no P1/P2.
- **Suelo:** roughness 0.58 / metallic 0.02 / metallic_specular 0.25 para quitar el brillo especular blanco del centro.

### R18/R19 (splash, 6 pistas y UI de selección)

- **Splash:** `ui/splash_screen.gd` se muestra una vez al arrancar (2,5 s o primer clic/tecla) con logo, rotor girando y barra; no vuelve al pulsar `R`.
- **Pistas:** 6 formas con física propia; el BX-10 Xtreme oficial es procedural (squircle 2,8, cuenco 0,07, muro 0,42, cresta 0,0 solo pintada). `boundary_radius(theta)` define muro, colisión, spawn y encuadre de cámara.
- **Menú:** al abrir o pasar el ratón por una lista (`Estadio`, `Lanzador`, blade P1/P2) el status muestra el nombre y el rasgo del elemento; las listas de blades y lanzador llevan el thumbnail (icono 36 px) y el marco grande previsualiza el resaltado.
- **Arena:** chip dorado `R · MENÚ` abajo a la derecha (`R · REINICIAR` en el resultado) y hint de 16 px con contorno.
- **Capturas:** `beebladex/splash_r18.png`, `beebladex/ready_r18_*.png`, `beebladex/battle_r18_official.png`. Suite 27/27.

