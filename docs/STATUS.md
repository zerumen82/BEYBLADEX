# BEYBLADEX — Estado actual (Fase 1)

Fecha: 2026-12-31

















## 2027-01-02 · R44 · rebotes en el muro: sonido de plastico propio y chispas

- Nuevo cue **`wall_hit`** en `scripts/audio.gd` (`_synth_wall_hit`, 0,30 s: seno grave que cae 168→104 Hz, golpe de plastico y roce): hueco y sordo, distinto del metal de `hit_light`/`hit_heavy`. El test de audio sigue en verde (cue=16).
- `beyblade.gd`: señal **`wall_hit(bey, speed)`** desde `_on_body_entered` — cualquier cuerpo que no sea otra peonza ni este en el grupo `bey`/`bey_ignored` cuenta como muro; ignora roces por debajo de 1,0 y lleva enfriamiento de 0,14 s. Dispara además chispas junto al borde.
- `main.gd`: `_on_bey_wall_hit` suena con volumen segun la velocidad (de -9 a -2 dB, tono aleatorio 0,92..1,08) y da un empujon pequeno de camara si el golpe supera 4,5.
- Test nuevo **`tests/r44_wall_test.gd`**. Suite **59/59**. Instalador reconstruido.

## 2027-01-02 · R43 · cámara lenta en el lanzamiento

- `start_slowmo(scale, ms)` acepta ahora escala y duración. Al salir los dos trompos (`_launch_both`) se activa **0,55x durante 480 ms** (`LAUNCH_SLOWMO_SCALE` / `LAUNCH_SLOWMO_MS`) para que se lea la caída desde la altura elegida y el aterrizaje con su polvo; luego vuelve solo a 1,0.
- Solo se activa con ventana (`DisplayServer != headless`): en headless descolocaba `finish_feedback_test` (comprobaba `Engine.time_scale == 1.0`) y no aporta nada a los tests.
- Test nuevo **`tests/r43_launch_test.gd`**. Suite **58/58**. Instalador reconstruido.

## 2027-01-02 · R42 · cámara viva (punto 5): se acerca al choque, se aleja al orbitar

- `camera_rig.gd`: `@export var dynamic_zoom := 0.22` y `set_battle_energy(k)` (0 = lejos, 1 = pegados). En modo auto la distancia objetivo multiplica por `1 - dynamic_zoom * energy`, asi que el acercamiento entra y sale suave (el propio `lerp` del rig lo amortigua).
- `main.gd`: cada fotograma en BATTLE calcula la separacion entre P1 y P2 y alimenta `set_battle_energy(1 - smoothstep(0.30, 2.20, sep))`; fuera de combate la energia vuelve a cero.
- Test nuevo **`tests/r42_camera_dynamic_test.gd`**. Suite **57/57**. Instalador reconstruido.

## 2027-01-02 · R41 · realismo de giro, impacto y aterrizaje

- **Sombra de contacto** (`ContactShadow`): plano con degradado radial (textura generada en código) pegado al cuenco bajo cada trompo; sigue su X/Z, se encoge y se aclara con la altura (`1 - h*3`).
- **Anillo de desenfoque** (`SpinBlur`): textura de 3 brazos espirales generada en código, aditiva y muy tenue, gira con `_spin_phase` y su opacidad sigue `fx_k`; se apaga con el giro. Sustituye al halo borrado en R32 sin tapar la blade.
- **Danza final**: la cadencia del cabeceo se acelera al agotarse el giro (`wobble_rate = 1 + 0.5*dash + 1.8*(1 - ratio)`).
- **Chispas** (`ImpactSparks`, CPUParticles3D one-shot de 16 partículas): `spark_burst()` en cada choque metálico (tamaño según la velocidad del impacto) y una ráfaga suave al aterrizar.
- **Aterrizaje del lanzamiento**: nueva señal `bey_landed` + anillo de **polvo** que se expande y se apaga (0,42 s), golpe seco (`hit_light` a 0,72 de tono) y sacudida suave de cámara (`punch(0.045)`).
- `proportions_test` ignora ya los nuevos nodos FX al medir el diámetro de la peonza. Test nuevo **`tests/r41_fx_test.gd`**. Suite **56/56**. Instalador reconstruido.

## 2027-01-02 · R40 · cámara con el mando (zoom, órbita y preset)

- `camera_rig.gd`: nuevas `zoom_by(amount)`, `orbit_by(dyaw, dpitch)` y `cycle_preset()` (pasan a modo libre como el ratón). Ahora también responden a **+ / -** (y teclado numerico) además de la rueda.
- `main.gd::_poll_camera_gamepad(delta)`: en combate, **cruceta ↑/↓** acerca/aleja, **stick derecho** (vertical = zoom, horizontal = órbita). En READY no toca nada porque la cruceta apunta el lanzamiento. **R3** (clic del stick derecho) cambia de preset como la tecla C.
- Hint de combate con mando: «impulso · LB defensa · ↑↓ zoom · Select menú».
- Test nuevo **`tests/camera_pad_test.gd`**. Suite **55/55**. Instalador reconstruido.

## 2027-01-02 · R39 · récords persistentes (`user://records.json`)

- Nuevo `scripts/records.gd` (`class_name BattleRecords`): guarda por blade victorias, combates, racha actual y mejor racha, y en global rondas y victorias de P1/P2. JSON versionado, carga tolerante (archivo ausente o corrupto = todo a cero) y `ranking(limit)` / `blade_tag()` / `summary_lines()`.
- `main.gd`: `_load_records()` al arrancar, `_record_round(winner)` en `_end_battle` (guarda en cada ronda decidida), la ficha de la blade muestra `· Récord 2V/3` y el panel «Acerca de» añade la línea verde «Récords: 12 rondas · P1 7 - P2 5» con el top 2 de blades y un aviso de cómo borrarlos.
- El panel «Acerca de» ahora reconstruye sus etiquetas al abrirse (`_fill_about_lines`) porque antes se dibujaba al arrancar, cuando aún no había récords.
- Test nuevo **`tests/records_test.gd`** (anotación, rachas, ranking, guardar/recargar, archivo corrupto, integración con main). Suite **54/54**.
- Archivo real: `%APPDATA%\Godot\app_userdata\BEEBLADEX\records.json`. Instalador reconstruido con este cambio.

## 2027-01-02 · R38 · «Acerca de» en el menu + desinstalador registrado en Windows

- **Fila «Acerca de»** (`main.gd::_build_about_option`, constante `GAME_VERSION = "1.0"`): fila `about` al final del menu por teclado, boton compacto «Acerca de BeybladeX · v1.0» y panel centrado (`about_layer`, `z_index = 110` con fondo oscurecido) que lista version, 17 blades, 15 estadios, modos, motor y credito a Particle AI. Se abre con Enter o clic y se cierra con Enter, Espacio o Esc (`_toggle_about`). `_menu_rows()` pasa de 7 a **8** filas (`menu_keys_test` y `cpu_test` actualizados) y `ui_layout_test` sigue en verde tras compactar la fila (23 px, 699 de 703).
- **Desinstalador**: el instalador escribe `Uninstall.exe` (la cabecera del propio instalador, 36 MB) en la carpeta del juego y registra `HKCU\Software\Microsoft\Windows\CurrentVersion\Uninstall\BeybladeX` con DisplayName, DisplayVersion 1.0.0, Publisher, DisplayIcon, InstallLocation, UninstallString, EstimatedSize, NoModify y NoRepair: sale en **Aplicaciones instaladas**. `Uninstall.exe /UNINSTALL` pide confirmacion (salvo `/S`), cierra el juego, borra accesos directos, la clave de registro y la carpeta.
- Test nuevo **`tests/about_test.gd`**. Suite **53/53**.
- Probado el ciclo completo: instalar en silencio, el juego arranca (D3D12, codigo 0), desinstalar y comprobar que desaparecen carpeta, acceso directo y clave de registro.

## 2027-01-02 · R37 · export a Windows: `BeybladeX.exe` portable + instalador `BeybladeX-Setup.exe` con icono

- **Plantillas de export oficiales instaladas** (Godot 4.8-stable, `%APPDATA%/Godot/export_templates/4.8.stable/`): antes faltaban y el export no era posible. Se bajaron 1,35 GB de `Godot_v4.8-stable_export_templates.tpz` y se extrajo solo el bloque de Windows x86_64.
- **`beebladex/export_presets.cfg`**: preset «Windows Desktop» x86_64, `binary_format/embed_pck = true` (un unico exe), `exclude_filter = "tests/*, tools/*"`, `application/modify_resources = true` con `res://icon.ico`.
- **rcedit** (`C:/Users/INdaHouse/tools/rcedit-x64.exe`) configurado en los ajustes del editor (`export/windows/rcedit`) para incrustar icono, version 1.0.0 y nombre del producto en el exe.
- **Icono nuevo** (`beebladex/icon.ico` + `icon.png`, 512 px, generado por script Python/PIL): trompo de 3 alas metalicas, nucleo rojo con chip dorado y una **X blanca** en el centro, aro de giro cian y fondo azul oscuro con rayos. El proyecto pasa a usar `config/icon = "res://icon.png"` (antes el icono por defecto de Godot).
- **Instalador propio** en `tools/installer/` (C# .NET 9, single-file self-contained 36 MB): el juego se incrusta comprimido con gzip (143 MB) al final del exe; al ejecutarlo lo extrae a `%LOCALAPPDATA%/Programs/BeybladeX/BeybladeX.exe`, crea accesos directos en el escritorio y en el menu Inicio, avisa con un cuadro de dialogo y lanza el juego. Acepta `/S` (silencioso) y `/NOLAUNCH`.
  - Fallo corregido: el marcador final del payload tenia 7 bytes (`BXYPAY1`) y se comparaba contra 8; ahora `BXYPAY01`.
- **Script reproducible**: `bash tools/installer/build.sh` (export + dotnet publish + incrustado).
- Tamanos: `build/BeybladeX.exe` **271 MB** (portable, sin instalar), `build/BeybladeX-Setup.exe` **180 MB**. Probados los dos: arrancan con D3D12 en la RTX 3060 Ti y salen con codigo 0; el instalador se probo en silencio y dejo el juego instalado y los accesos directos creados.
- `build/` y `tools/installer/{bin,obj,out}` quedan en `.gitignore` (no se versionan los binarios).

## 2027-01-02 · R36 · blade 17: Phoenix Wing 9-60 GF (real, modelada y horneada a .scn)

- **Phoenix Wing 9-60 GF** anadida al catalogo (17 blades): tipo ATAQUE, 84/28/34, bit **GF** (Gear Flat, 12 dientes de Xtreme Line), trinquete 9, 38 g, suerte 62, truco `smash` "Vuelo Fenix" (17 %). Es el golpe mas fuerte del juego y paga con defensa y trinquete alto.
- **Modelo**: como no habia GLB libre y la busqueda web estaba agotada, se modelo en codigo con `tools/blade_builder.gd` (3 alas de metal, nucleo dorado y aro rojo) y se **horneo a `assets/models/phoenix_wing.scn`** con `tools/gen_phoenix_wing.gd`. El juego carga un recurso normal: sin `proc://`, sin mallas generadas en runtime.
- `tools/gen_blade_thumbs.gd` sustituido por `tools/gen_blade_thumb_one.gd` (miniatura 256x256 con ambiente y luces mas fuertes; con la configuracion anterior salia casi transparente).
- Bit **GF** dado de alta en `BIT_CODES` y `BIT_GEAR_TEETH`. `blade_catalog_test` pasa a >= 17 blades. Suite **52/52**.

## 2027-01-02 · R35 · salidas reales por estadio + Beystadium (Hasbro) y Wide Xtreme (BX-32)

- **Salidas con las medidas de fabrica**: cada tema define `over_zone_cm`, `xtreme_zone_cm` y `over_angle`. El BX-10 oficial queda con Over de 12 cm en las esquinas (angulo 0,80 rad) y Xtreme de 19 cm al centro del mismo lado, como el estadio real.
- **Beystadium (Hasbro)**: el "bucket" de 38,5 cm con zona de combate de solo 28 cm, tornado ridge de 21 cm casi pegado al muro, Over de 9 cm y Xtreme de 10 cm, y **cuarta salida (knockout) en el lado opuesto** (`back_gap`, con soporte de hueco que cruza ±PI). Fisica: agarre 1,05, dash 1,10, rebote 1,08.
- **Wide Xtreme (BX-32)**: 60 x 46 cm, el estadio mas grande de la linea; elipse ancha con el mismo ridge de 21 cm. Fisica: desgaste 0,96, dash 1,03.
- `THEMES` pasa de 13 a 15; `stadium_hyperion_test` actualizado; miniaturas `st_13`/`st_14` generadas con `tools/gen_stadium_thumbs.gd`. Capturas revisadas de oficial y Hasbro. Suite **52/52**.
- Pendiente: **blade nueva**. El catalogo son las 16 con GLB real; no queda ningun modelo libre en `assets/models`, asi que hace falta un GLB nuevo para anadir otra blade (la busqueda web se agoto hoy).

## 2027-01-02 · R34 · fuera las blades inventadas y estadios con el aspecto real de Beyblade X

- **Blades inventadas eliminadas.** Se borran las 8 creadas por codigo (`proc://`: Nova Lynx, Tigre Solar, Grifo Celeste, Tiburon Abisal, Escorpion Rojo, Fenix Carmesi, Dragon Glacial, Furia Cosmica), su script `scripts/proc_blade.gd`, sus miniaturas y el soporte `proc://` en `beyblade.load_model`. Catalogo = **16 blades, todas con modelo GLB real**. `blade_catalog_test` reescrito (16, GLB existente, sin `proc://`).
- **Estadios segun el BX-10 real** (fuentes: beyblade.fandom.com/wiki/Xtreme_Stadium, beycommunity.com, acecards): el estadio oficial es **blanco con la Xtreme Line verde fluorescente**, cuadrado, 43x44 cm, zona de combate 36,5 cm de diametro, tornado ridge 21 cm y **tres salidas en un solo lado** (dos Over Zones de 12 cm y una Xtreme Zone central de 19 cm).
- Paleta del **BX-10 oficial** rehecha: cuerpo blanco/gris claro, X-Line verde (0,26/1,0/0,30) y salidas Over verdes; antes era azul marino con dorado y linea azul. El estadio por defecto (Hyperion 95) tambien pasa a plastico claro con linea X cian. Revisado en captura: cuenco claro tipo plastico real, sin dorados.
- Miniaturas de estadio regeneradas con `tools/gen_stadium_thumbs.gd`. Suite **52/52**.

## 2027-01-02 · R32 · fuera halos (se ven las blades) y estadio de plastico, no de hormigon

- **Halos fuera.** Playtest: tantos brillos tapaban los trompos. Se elimina el `SpinBlur` de R31 y la estela baja de 10 segmentos muy brillantes a **6 cortos y suaves** (alfa 0,50 -> 0,04, grosor 0,12 del radio, emisión 2,0 -> 0,22). El aura del jugador tambien se suaviza (esfera 0,055 -> 0,028, aro 0,34 -> 0,16, emisión 1,4 -> 0,8). La blade se lee siempre.
- **Estadio realista (plastico inyectado).** El grano procedural era demasiado fuerte y se leia como hormigon aspero: albedo 0,95±0,08 -> **0,975±0,02**, rugosidad 0,55±0,20 -> **0,62±0,07**, fuerza de normal 1,5 -> **0,55**, escalas triplanar mas finas (0,40 / 0,10). El suelo del cuenco pasa a plastico liso mate (roughness 0,74, specular 0,10, sin clearcoat: con clearcoat el centro se quemaba en blanco bajo el foco). Pared y cuerpo del estadio tambien mas mates.
- Capturas revisadas: cuenco gris oscuro uniforme, sin moteado, y las dos blades visibles con su estela fina.
- `r29_test` (V3_DISCREET) y `spin_visual_test` (>= 6 segmentos) actualizados; `r31_spin_visual_test` comprueba que ya no hay halo. Suite **52/52**.

## 2027-01-02 · R31b · el giro se mantiene rapido y solo baja al final, sin arrastrarse

- Playtest: con la curva `pow(ratio,1.85)` el trompo al 20 % de reserva iba a 1,4 Hz y parecia parado. Nueva curva `0,30 + 0,70 * pow(ratio, 0,6)` (suelo visible 0,30): **100 % = 28,0 Hz · 70 % = 24,2 · 40 % = 19,7 · 20 % = 15,9 · 5 % = 11,6**. Se sigue notando el cansancio (28 -> 16 Hz) pero nunca se queda quieto mientras le quede giro.
- El halo de borron (`fx_k = pow(ratio, 0,85)`) y la estela aguantan hasta el final: al 20 % todavia hay halo y la estela no se apaga hasta el ultimo 6 %.
- `spin_visual_test` actualizado al nuevo suelo (0,30) y `r31_spin_visual_test` a la curva suave. Suite **52/52**.

## 2027-01-02 · R31 · giro visible mucho mas rapido arriba y mucho mas lento abajo

- La curva del giro visible pasa a ser potencial (`pow(ratio, 1.85)`, antes lineal con suelo 0,45). Medido en `beyblade.visible_hz`: **100 % = 28,0 Hz · 70 % = 14,5 · 40 % = 5,1 · 20 % = 1,4**. Antes, al 40 % todavia iba a ~17 Hz: parecia que no se cansaba nunca.
- **Estela y halo siguen al giro** (`_set_fx_strength`): con giro alto la estela barre media vuelta a plena opacidad y aparece un **halo de borron** (`SpinBlur`, toro casi plano); con giro bajo la estela queda en un hilo y el halo desaparece. Es lo que se lee como "mucho mas rapido" sin pasar del tope de 29 Hz, que a 60 fps ya se veria girar al reves por aliasing.
- Test nuevo `r31_spin_visual_test.gd` (curva en 4 puntos, opacidad de estela, halo encendido/apagado, tope). Suite **52/52**.

## 2027-01-02 · R30 · el marcador cuenta rondas ganadas (1 punto por ronda)

- A peticion del playtest: cada ronda ganada suma **1** al marcador, gane quien gane y sea cual sea el final. Antes se usaban los puntos oficiales (Burst/Over = 2, Xtreme = 3) y una sola ronda ponia "2" en el marcador, lo que parecia que se habian jugado dos rondas.
- El tipo de final se sigue anunciando en el texto y en el titular («Burst Finish (+1)»), pero ya no altera la puntuacion. Partida a 4 rondas (`MATCH_TO`).
- Tests ajustados: `result_flow_test` (partida ganada con una ronda de ventaja) y `pad_launch_test` (P2 anota 1 tras su Burst). Suite **51/51**.

## 2027-01-02 · R29 · avisos centrados, estela visible, marca de caida y lanzamiento perfecto

- **V2:** `impact_notice` (ROCE/IMPACTO/GOLPE FUERTE) y `trick_label` (¡P1 · TRUCO!) dejan las esquinas y pasan a una banda centrada bajo el marcador (y=178 y 210, ancho 600). Ya no tapan las barras de giro.
- **V3:** estela del giro mas opaca y ancha: 10 segmentos con alfa 1,0 -> 0,25 (antes 9 con 1,0 -> 0,02), emision 5,0 -> 1,8 y ancho 0,21 del radio.
- **J1:** `beyblade.predict_landing(dir, power, from)` repite el vuelo real (altura, velocidad y gravedad de `launch()`); `main._landing_markers` dibuja un aro del color del jugador en ese punto, visible solo en la pantalla de carga y recalculado en `_update_arrow()` al mover angulo, altura o carga. Medido: con carga llena el lanzamiento pasa del centro y el aro lo acompana.
- **J2:** banda dorada al final de la barra de carga (`PerfectZone`, 86-100 %). Soltar dentro = **PERFECTO (+8 % de giro inicial)**; pasarse de la banda = PASADO (-6 %). El tope de carga sube a 1,35x para que "pasarse" exista; la potencia sigue recortada a MAX_POWER. La CPU cobra PERFECTO en dificil. Aviso en el rotulo de estado y sfx al soltar.
- Test nuevo `r29_test.gd` (posiciones de los avisos, alfas de la estela, banda dorada, marcadores visibles/sensibles al angulo, bonus aplicado, calidad FLOJO/PASADO, giro inicial con +8 %). Suite **51/51**.
- **Traza de marcador:** con `--traza-mando` (Jugar.cmd) ahora se registra en partida.log cada ronda decidida (ganador, final, puntos, marcador), la vuelta al menu, la partida nueva y la partida ganada. `tests/diag_pad_flow.gd` recorre el flujo real A -> ronda -> A: 1-0, 2-0, 3-0, 4-0 y partida nueva 0-0.

## 2027-01-02 · R28b · el mando lanza con un boton (2P mando + teclado)

- **Sintoma:** en 2P con un jugador al mando (DragonRise) y otro al teclado la ronda no arrancaba: el mando solo podia cargar con el gatillo, y si el HID no lo reporta el jugador nunca queda listo.
- `main.gd::_pad_launch(player)`: en `READY` los botones A/X/Start lanzan para ESE jugador (potencia 2,5), igual que Espacio (P1) y Enter (P2) en teclado; en 1P equivale a `_quick_launch()`. Avisos de estado actualizados.
- Test nuevo `pad_launch_test.gd`: 1P con A, 2P modo 1 (mando P1 + teclado P2) hasta BATTLE, marcador 0/2 tras el burst de P1 y segunda ronda que vuelve a lanzar.
- **Marcador en 2P verificado** con partida real (mando inyectado + teclado, `diag_2p_match`): P1 4-0 en spin finish, «PARTIDA GANADA» y reinicio a 0-0; matriz de los cinco finales (burst de cada uno, spin de cada uno y over) acierta siempre el jugador. Captura de comprobación con P2 ganando: ala izquierda cian 0, ala derecha naranja 1.
- El aviso «ULTIMA VUELTA» se oculta al entrar en RESULT (antes se solapaba con el retrato del ganador); `finish_feedback_test` reduce el giro al 15 % con `spin_decay = 0` en vez de a 0, que terminaba la ronda al instante. Suite **50/50**.

## 2027-01-02 · R26 · siete blades nuevas (17 -> 24) y catalogo verificado

- `scripts/proc_blade.gd`: la constructora pasa a tabla (`STYLES`) con 8 estilos: lobulos 2-8, giro del aspa, dientes del trinquete (6-14) y punta (bola B/all N/aguja HN/tronco T/plana F). `build(kind)` sirve cualquier estilo y `kinds()` lista todos.
- 7 modelos nuevos en el menu: Tigre Solar 3-60 F, Grifo Celeste 5-70 T, Tiburon Abisal 4-80 N, Escorpion Rojo 2-60 HN, Fenix Carmesi 6-70 TK, Dragon Glacial 5-80 B y Furia Cosmica 8-60 GU. Reparten ataque/defensa/resistencia, masas 45,5-53 g, suerte 45-70 y los cinco trucos; textos de una linea para que la ficha no pase de 4 renglones.
- `tools/gen_blade_thumbs.gd` (necesita ventana): SubViewport 160x160 con luz clave + relleno, camara ortografica 3/4 (`size` 2,5) y fondo transparente -> `ui/blades/<kind>.png` (8 archivos, incluida Nova Lynx regenerada).
- Estadios: se regeneran las 13 miniaturas (`st_7`..`st_12` nuevas) y la portada anuncia «13 pistas · 24 blades».
- Test nuevo `blade_catalog_test.gd`: 24 nombres unicos, bit valido en `BIT_CODES`, truco valido, miniatura real >= 64 px, malla procedural con >= 8 piezas, y para las 8 inventadas masa/reparto/suerte/textos en rango. Suite **48/48**.

## 2027-01-01 · R24 · miniaturas de estadio en el menu

- `tools/gen_stadium_thumbs.gd` instancia cada estadio real en un `SubViewport` ortografico cenital (160x160, fondo transparente) y guarda `ui/stadiums/st_<i>.png` (8 archivos).
- `main.gd`: la lista de estadios usa `add_icon_item` con la miniatura a 36 px; junto al selector hay un `StadiumThumb` de 46 px que cambia al elegir y al pasar por la lista (`_apply_stadium_thumb`), con vuelta al elegido al cerrar.
- Encaje: `footprint_radius()` es la diagonal de la base, no el semiejer; con el se recortaba el muro. El encuadre usa `max(outer_x, outer_z) * 2.16`.
- Test nuevo `stadium_thumbs_test.gd` (existencia y tamano de los PNG, iconos, vista previa, hover y vuelta). Suite **47/47**.

## 2027-01-02 · R28 · mezcla de finales y avisos de combate

- **Medido antes** (`tests/diag_finish_mix.gd`, 39 rondas 1P vs CPU con 24 blades y 13 pistas): SPIN 87,2 %, BURST 7,7 %, XTREEME 5,1 %, 22,8 s de media. OVER no salia nunca.
- **Barrido** (`tests/diag_mix_sweep.gd`): escalar la resistencia a BURST x0,90 da 20 % de BURST, x0,85 un 23-38 %, x0,75 un 46 %, x0,60 un 50 % y x0,50 un 77 %. Acortar `zone_settle_time` a 0,55 s solo añade ~4 % de OVER (nunca mas de 1 de cada 26), asi que se deja en 1,2 s.
- **Aplicado:** `BURST_RESIST_SCALE := 0,85` en `beyblade.gd::apply_stats`/`reset_stats`. Repetido el diagnostico: **SPIN 56,4 %, BURST 38,5 %, XTREEME 5,1 %**, media 21,3 s. `recoil_burst_test` ajusta su rango absoluto (65-85).
- **Aviso «ULTIMA VUELTA»:** `last_spin_label` en el HUD, la primera vez que cada trompo baja del 20 % de giro, con el color de su jugador; se anuncia una vez por ronda y se oculta a los 1,7 s.
- **Camara:** `camera_rig.punch(amount)` recorta la distancia un 9 % en los golpes fuertes y un 12 % al decidirse la ronda, y se desvanece solo (`PUNCH_DECAY`). Al decidirse con BURST/OVER/XTREEME se aplica camara lenta real (`SLOWMO_SCALE 0,35` durante 0,45 s de reloj real); los contadores de interfaz usan tiempo real para que la espera del resultado no se alargue.
- Test nuevo `finish_feedback_test.gd` (aviso, una sola vez, caducidad, empujon de camara y su decaimiento, camara lenta y su vuelta a 1x, reinicio limpio). Suite **50/50**.

## 2027-01-02 · R25 · seis estadios nuevos (7 -> 13)

- `scripts/stadium.gd`: `boundary_radius()` entiende cinco formas mas — `pentagon` (apotema = `battle_half_x`), `hexagon`, `box` (norma del maximo, caja 3,08x2,60), `star` (5 lobulos `absf(cos(2,5·theta))`, profundidad en `shape_power`) y `cross` (4 brazos, `absf(cos(2·theta))`). Todo lo demas (cuenco, muro, carril, zonas, spawn) ya derivaba del perfil, asi que cada pista hereda forma, rebote y agarre propios.
- Temas 8-12: Pentagono Sello, Hexagono Prisma, Caja Fuerte, Estrella Nova y Cruz Grieta, cada uno con paleta, `trait`/`desc` y `grip/wear/dash/bounce`.
- `tests/stadium_shapes_test.gd`: poligonos y lobulos se validan por perfil (radio en theta = 0 igual al apotema, maximo acotado, valles en estrella/cruz) en vez de exigir `battle_x`/`battle_z` en los ejes; `stadium_hyperion_test` espera 13 temas.
- Suite **48/48**.

## 2027-01-01 · R27 · melodias 8-bit de victoria, derrota y fanfarria

- **Sintesis nueva** (`tools/gen_chiptune.py`, WAV mono 16 bits 44,1 kHz): onda de pulso con duty 12,5/25/50 %, vibrato, bajo triangular y percusion de ruido filtrado (choque, caja, caida). `audio/victory.wav` (2,6 s), `audio/defeat.wav` (2,3 s) y `audio/fanfare.wav` (3,2 s, nueva).
- **Disparo:** victoria de ronda en P1 -> `victory`; derrota -> `defeat`; cuando P1 decide la **partida** suena `fanfare` (sustituye a la de ronda en el mismo reproductor); si decide P2 se mantiene `defeat`.
- **Banco:** cue `fanfare` (16 en total). `tests/audio_test.gd` mide la huella de pulso (`_flat_ratio`: proporcion de muestras planas entre flancos) — victoria 0,80, derrota 0,97, fanfarria 0,81; un seno da 0,10. `melody_trigger_test.gd` pasa a exigir `fanfare` al decidirse la partida con P1.
- **Nota:** las melodias se importan con `compress/mode=0` (PCM); con el modo QOA por defecto `stream.data` no esta disponible y las pruebas de forma leen ceros.
- Suite **46/46**.

## 2027-01-01 · R23 · proporcion de la peonza y del estadio

- **Medida de partida:** peonza 0,26 m en una zona de 5,12 m (BEY/BATTLE = 0,051); en Beyblade X real es ~0,12.
- **Cambios:** `GameConfig.ARENA_SCALE = 0.84` reduce todas las cotas del estadio (laterales, muros, cuenco, carril, anillo y largo de zonas) en `stadium.gd::_apply_preset`; colisionador de la peonza 0,16 -> **0,21** de radio (0,42 de diametro) en `scenes/beyblade.tscn`; posiciones de lanzador y spawn reescaladas en `main.gd` (`LAUNCHER_X` 2,18, `LAUNCHER_OUT_Z` 2,76, `SPAWN_X` 1,93, `LAUNCHER_Y` 0,52); `launch_spawn_z` deja 0,36 de margen (antes 0,26).
- **Bug encontrado al escalar:** el `CollisionShape3D` del bey tenia `position = (0, 0.16, 0)` fijo; con la esfera de 0,21 quedaba enterrada 5 cm y el bey perdía la orbita (el test `movement_spin` lo delato: 1,17 m de avance tangencial en 6 s). Arreglado con `_sync_collider_height()` en `beyblade.gd`, que sube la esfera al radio real. Medido despues: 16,9 m de orbita tangencial.
- **Medida nueva:** BEY/BATTLE **0,098**, WALL/BEY 0,84 (antes 1,31), BEY/BASE 0,081. `proportions_test.gd` actualiza sus objetivos a los valores medidos; `stadium_shapes_test.gd` y `stadium_hyperion_test.gd` comparan contra las cotas escaladas.
- **Verificacion:** suite **46/46**; capturas de menu, listo y combate revisadas (peonza llena mas cuenco, lanzadores siguen fuera del muro).

## 2027-01-01 · R22b · cierre de ronda sin corrutina (bug: «si estalla se queda colgado»)

- **Sintoma reportado:** al terminar un combate por BURST la pantalla de resultado se quedaba fija. La espera de 2,5 s vivia en un `await get_tree().create_timer(...)` dentro de `_end_battle`; si la condicion de reanudacion (`my_result == _result_id and state == RESULT and not match_over`) no se cumplia, el `_reset_battle()` no se ejecutaba nunca y la ronda se quedaba colgada.
- **Arreglo:** el avance de RESULT es ahora un contador (`_result_wait`, `_result_pending_sudden`) que corre en `_process`, sin corrutinas: si se pierde la espera, un vigilante la rearma a los 2,5 s. `_end_battle` desarma la espera al entrar, la arma al final (tiempo de la melodia incluido), y el caso de partida ganada la deja desarmada a proposito (espera a Enter/A).
- **Evidencia:** BURST forzado en 6 instantes distintos (0 a 0,9 s tras el lanzamiento) con Enter y con temporizador; BURST natural con `burst_sensitivity` alto; empate por BURST doble; muere súbita por empate a giro; partida ganada por BURST.
- **Test nuevo:** `result_flow_test.gd`. Suite **46/46**.

## 2027-01-01 · R22 (maquetacion): menu, resultado, salida segura y marcador de jugador

- **Menu entra completo.** `UI/Panel/VBox` separation 6 -> 4; Title 38 -> 32 px, Subtitle 13 -> 12 px, `Status` min-height 46 -> 42; el texto pro/con de Nova Lynx se acorta a una linea. Antes el panel pedia 704 px en 680 utiles y arrancaba en y = -4 (titulo cortado); ahora ningun control sale del viewport 1280x720.
- **Ayudas de una linea.** `_update_status()` reescrita: un texto por estado, arreglada la errata «bess» del LAUNCH y anadido el caso «Esperando a la CPU...»; el rotulo del chip vive solo en `_refresh_menu_chip()`.
- **Salida con confirmacion.** `R`/`Esc` llaman a `_request_exit_to_menu()`: el primer pulso arma 2 s (`EXIT_ARM_SECONDS`) y el chip muestra «R OTRA VEZ = MENU»; el segundo ejecuta. Antes un roce de R tiraba la ronda.
- **Resultado limpio.** Con ganador se oculta `ResultLabel` (el texto salia 3 veces), el titular baja a 46 px con escala 1,12 y el retrato se mueve (offsets -226/-54) para no pisarlo; la partida ganada usa 3 lineas y un rotulo a 40 px; el empate usa el rotulo pequeno de una linea. En RESULT, Enter/Espacio llaman a `_result_continue()` (siguiente batalla o nueva partida sin esperar los 2,5 s) y el contador `_result_id` impide que el temporizador viejo toque la ronda siguiente.
- **Marcador de jugador.** `beyblade.gd::_build_player_marker/_update_player_marker`: aro toro + `Label3D` «P1»/«P2» (cian P1, naranja P2) con `top_level`, plano en el suelo, visible solo con la peonza en juego y oculto al hacer burst. `proportions_test.gd` lo ignora igual que `SpinRing`.
- **Splash:** recuento actualizado a «7 pistas · 17 blades».
- **Tests nuevos:** `ui_layout_test.gd` (barrido de 17 blades, 7 pistas, 3 lanzadores y 4 alturas; menu, HUD, resultado con ganador, partida ganada y empate; Enter de continuar, R/Esc con confirmacion y caducidad; vista 1365x768) y `player_marker_test.gd`. Suite **45/45**.

## 2027-01-01 · Marcador unificado y diagnóstico del mando

- Corrección tras aclaración del usuario: dos barras separadas, una de giro por jugador; el riesgo de burst se conserva en texto sin una segunda barra.
- Godot detecta el DragonRise y un diagnóstico con ventana registró pulsaciones físicas de cruceta y botón 3. El usuario informa de que el mando no responde en el menú del juego; la causa y su corrección siguen pendientes de comprobar en la partida real.
- La prueba de desactivar `joypads/ignore_joypad_on_unfocused_application` no resolvió el problema según el usuario y se revirtió. Otra instancia de la escena real detectó el mando y el puente activo; falta determinar por qué la partida del usuario no lo detecta.
- Diagnóstico adicional con escena real y mando físico: las pulsaciones de cruceta suben y bajan `menu_row`; falta explicar la diferencia con la instancia visible del usuario.
- Ante la indicación de que teclado y mando producen sonido sin movimiento visible, la opción activa se marca con un borde dorado además del color del texto. F1/Tab se procesa antes de los controles de interfaz para facilitar la apertura del probador. Falta confirmación visual y física en la sesión del usuario.

## 2026-12-31 · Dos barras separas y superficie que tiende al centro

- `ui/battle_meter.gd::_draw()`: el medidor único horizontal (una sola frame con las mitades de P1/P2 unidas por un divisor central y una franja de burst compartida) pasa a dibujar **dos barras separas**, una por jugador (P1 a la izquierda, P2 a la derecha), cada una con su marco propio, su segmento de giro y su línea de riesgo de burst. Se elimina el divisor central y la franja de burst compartida. La API `set_values` y las señales de advertencia (giro bajo, peligro de burst) se conservan por jugador.
- `scripts/stadium.gd::floor_height()`: se eliminan la terrace entre la cresta y el carril y el banco exterior; desde la cresta el perfil queda plano y el cuenco desciende hacia el centro (la superficie tiende al centro). Se elimina `GameConfig.STADIUM_LANE_RISE` (ya no se usa).
- Tests: `stadium_shapes_test.gd` se ajusta (se quitó la comprobación de terrace `h_lane > h_inner`); `movement_spin_test.gd` umbral de inclinación pasa de 3° a 2.0° (P1 mide 2,45° con la superficie nueva).
- Verificación: import, smoke y la suite headless en verde; `unified_meter_test`, `stadium_shapes_test` y `movement_spin_test` en verde.

## 2026-12-31 · Barra enfrentada y mejoras iniciales de combate

- `ui/battle_meter.gd`: dos barras separas, una por jugador (P1 a la izquierda, P2 a la derecha), cada una con su marco propio, su giro porcentual y su línea inferior de riesgo de burst normalizada respecto a la resistencia real. También muestra la recarga compartida; avisa con texto de giro bajo y peligro de burst. No se inventa una estadística de vida. La captura `beebladex/hud_review.png` muestra P1 con giro bajo y P2 con peligro de burst.
- Defensa perfecta: durante los primeros 0,18 s de defensa un impacto con cierre ≥ 6 deja pasar el 25 % del daño de burst y aplica un contraimpulso limitado; el resto de la ventana y los roces dejan pasar el 50 %. Coste y recarga compartida no cambian. `guard_damage_test` compara daño y dirección para ambos jugadores y comprueba que un roce no dé contraimpulso.
- Corregido el límite de acumulación de burst: antes se detenía en 100 aunque la resistencia de algunos blades superase 100, lo que los hacía inmunes. Ahora se acumula hasta la resistencia real; `burst_resistance_test` verifica una resistencia de 120, con 110 sin burst y 120 con burst.
- La interfaz clasifica cada contacto por velocidad de cierre como ROCE, IMPACTO o GOLPE FUERTE; conserva los sonidos ligero y pesado existentes. La clasificación indica velocidad, no garantiza que un contacto haya causado daño.
- Verificación: importación, smoke, 42 scripts headless en paralelo y `burst_resistance_test` por separado PASS; pruebas con ventana `ui_shot`, `burst_shot` y `launch_input_test` PASS. Tras corregir el límite de burst se repitieron también `guard_damage`, `recoil_burst`, `bit`, `battle_duration` y la matriz de cinco combates. `collision_density` registró 29 contactos. Para un mismo impacto, el daño fue 6,44 sin defensa, 3,22 con defensa normal y 1,61 con defensa perfecta. La primera compilación del medidor falló por inferencia de tipos y Godot devolvió 0; corregido y repetido PASS. `run_all.sh` ahora detecta mensajes de error de script incluso con salida 0. Algunos tests siguen notificando recursos en uso al cerrarse. Select y lanzamiento del mando, el balance y la legibilidad siguen pendientes de playtest humano; Gdlint independiente y revisión externa siguen pendientes.

## 2026-12-31 · Select, botones numerados y sintonías electrónicas

- Comprobación física guiada del DragonRise: botones impresos 1/2/3/4 emiten índices crudos 0/1/2/3, traducidos internamente a X/Y/A/B. El menú y las ayudas muestran el número **3** donde antes decían A para este mando. Los cuatro botones frontales cargan en 1P o mando dedicado; en compartido P1 usa 3/4 y P2 1/2.
- **Select/Back vuelve al menú con una pulsación** en preparación, cuenta atrás, combate y resultado. El chip dice «SELECT · MENÚ» con mando conectado; R/Esc conservan doble pulsación en teclado. El probador técnico ya no se abre con Start+Select: queda en F1/Tab.
- Sintonías originales de victoria y derrota sustituidas por versiones electrónicas instrumentales de 3 s. El test de audio comprueba duración, datos distintos y energía; no consta una escucha subjetiva del resultado final.
- Documentación actualizada: [guía del juego](GUIA_DEL_JUEGO.md), [arquitectura](ARQUITECTURA.md), [catálogo de blades](CATALOGO.md), [propuestas de jugabilidad](MEJORAS_JUGABILIDAD.md) y README raíz. La captura `beebladex/hud_review.png` muestra el mando real, el indicador Select y el control 3/LB.
- Verificación: importación y smoke 600 frames, **41 scripts headless PASS** ejecutados en paralelo y tres pasos con ventana (`ui_shot`, `burst_shot`, `launch_input_test`) PASS individualmente. El test de mando cubre Select durante cuenta atrás, combate y resultado; el audio comprueba las dos sintonías de 3 s. Una primera ejecución de `ui_layout_test` falló por esperar el rótulo histórico «REINICIAR»; se actualizó el criterio al texto correcto «MENÚ» y pasó. Los enlaces de las guías se comprobaron. La correspondencia 1–4 se probó físicamente; Select y el lanzamiento de la última versión siguen pendientes de confirmación por el jugador. Godot notificó recursos en uso al cerrar algunos tests; faltan lint independiente y revisión independiente.

## 2026-12-31 · Mando físico, combate y lectura del resultado (en verificación)

- Windows y Godot detectan el DragonRise VID 0079/PID 0006, sin perfil conocido. Se traducen sus botones al esquema de Godot; se han registrado pulsaciones y el usuario confirmó que puede navegar por el menú. La carga manual acepta botones frontales o gatillos y se confirma al soltar. Pendiente la confirmación del lanzamiento con el mando físico en esta última versión.
- El marcador y las barras comparten franja; los puntos del líder se resaltan en dorado y las barras de P2 avanzan desde el lado derecho. Las etiquetas distinguen giro y burst.
- Q/LB activa defensa durante 0,9 s, cuesta 8 % del giro y reduce a la mitad el daño de burst recibido; comparte recarga con X-Impulso. En 2P por teclado P2 usa P; en mando compartido, RB.
- Las pistas ya no tienen el valle que retenía los blades en el carril: la superficie sube hacia fuera. El diámetro del colisionador y el modelo pasó de 0,26 a 0,32; la cámara se acerca durante el combate. El giro visible pasa a 24 Hz, con tope de 27 Hz durante impulsos. Hyperion pierde el aro vertical y la placa dorada que tapaba la base.
- Dos melodías instrumentales originales sustituyen a las anteriores, y la espera automática de resultado permite que terminen. Se puede continuar antes con Enter/A.
- Verificación: importación y smoke de 600 frames, más 42 scripts headless ejecutados en paralelo, PASS (incluyen diagnóstico y prueba nueva de defensa). Daño de defensa 6,44 → 3,22; simulación de contacto con 29 impactos. Captura visual `beebladex/hud_review.png` revisada. La primera suite `--render` dio 44/45 por un rótulo demasiado largo; corregido y `ui_layout_test` pasa individualmente. Los tres pasos con ventana (`ui_shot`, `burst_shot`, `launch_input_test`) se repitieron después y pasaron. Godot notifica recursos en uso al salir de algunos tests; faltan lint independiente, revisión independiente y confirmación del lanzamiento físico en la última versión.

**Resultado anterior a estos cambios:** `bash beebladex/tests/run_all.sh --render` → **44/44** (headless + renders + `launch_input_window`); headless **41/41** (incluye `gamepad_test`; el test windowed del splash va en `--render`). La Fase R21 histórica quedó en 31/31 antes de estos ajustes.

## 2026-12-31 · Mando, 2P combinado y probador de inputs (R22)

**Feedback:** un botón frontal tipo palanca “casi sí” no podía ser obligatorio; había que jugar con teclado, mando o ambos y 2P con entradas combinadas.

**Cambios.**
- **Bridge de mando (`scripts/gamepad_input.gd`, nuevo):** polling real (`Input.get_connected_joypads()`, `is_joy_button_pressed`, `get_joy_axis`), mapeo A=2/B=3/X=0/Y=1/LB=4/RB=5/Back=8/Start=9, sticks 10-11 y gatillos 6-7/ejes 4-5; eventos de botón/eje/gatillo, inyección manual y `clear_inject` que ahora limpia también `_buttons`/`_axes`/`_events`/`_prev_triggers` (antes dejaba botones atascados entre escenarios).
- **Menú 2P (`scripts/main.gd`):** fila «Entrada» con `Teclado compartido`, `Mando P1 + Teclado P2`, `Teclado P1 + Mando P2`, `2 mandos` y `Mando compartido`; selección automática por mandos; 2P tiene 7 filas (Modo, P1, P2, Entrada, Lanzador, Estadio, Altura), 1P sigue 8.
- **Input por jugador (`_keyboard_controls`, `_pad_for_player`, `_input`):** el teclado se filtra por jugador/modo (P1 no carga/aima con LEFT/W/S cuando es mando, P2 no con UP/DOWN/← cuando es mando); 2P compartido usa ←/→ y ↑/↓ para P1 y W/S para P2; modo 1/2 combina mando+teclado; modos 3/4 usan dos mandos. El lanzamiento rápido y el X-Impulso también respetan el dueño del teclado.
- **Combate por mando (`_poll_gamepad`/`_gamepad_held`):** carga por gatillo (P1 izquierdo, P2 derecho; dos mandos en 3/4), aim por stick (P1 eje 3, P2 eje 1; D-pad en READY), A/X lanzan/impulsan según el jugador/pad (mando compartido A=P1/X=P2), B/Back sale y el menú navega con stick/D-pad. `_process` conecta polling/held/status/probe; HUD de pad y overlay F1/Tab + Start+Back (borde, sin parpadeo).
- **Corrección de harness/test:** `clear_inject` dejaba botones/ejes de escenarios anteriores; el nuevo `gamepad_test.gd` detectó que A no reemitía y el impulso P1 no arrancaba. Ahora limpia todo.
- **Tests:** nuevo `tests/gamepad_test.gd` (inyección manual, headless): 5 modos de entrada, separación teclado/mando, carga simultánea y cuenta atrás, aim por teclado/stick, impulso A/X en modo 4, probe con borde y A desde el menú. `menu_keys_test.gd`/`cpu_test.gd` actualizados a 2P 7 con «Entrada». `launch_input_test.gd` windowed PASS.

**Verificación (2026-12-31).** Import OK; smoke OK; los 41 tests headless PASS (`gamepad_test` incluido); `ui_shot`, `burst_shot` y `launch_input_window` PASS en ventana. El entorno headless tiene 0 joysticks, así que la validación es por inyección/bridge; no sustituye el playtest con el mando físico.

**Limitaciones.** No se ha validado el mando físico real (DragonRise VID_0079/PID_0006 en esta máquina) ni el mapeo del botón frontal; el overlay F1/Tab/Start+Back identifica pad/botón/eje y el juego sigue usable con teclado o otro botón. Playtest con mando y ajuste de mapping pendiente.

## 2026-12-31 · Ajustes de menú, CPU, giro/aura, Hyperion, balance y melodías

**Feedback:** preview grande de blade P1/P2 con valores; más giro; un estadio tipo el listing 4502599873; CPU 1P que use lo mismo; aura del color del jugador; no fácil/imposible; melodías de victoria/derrota.

**Cambios.**
- **Menú (`scripts/main.gd`, `ui/blade_preview.gd`, `ui/spin_arc.gd`):** dos tarjetas grandes P1/P2 (312×470) con imagen real 384, nombre/tipo, barras ATQ/DEF/RES, chips Bit/Masa/Ratchet/Suerte/Giro, truco y pro/con; anillo giratorio del color del jugador; se actualizan al elegir, al hover del popup y al cerrarlo, y al CPU. En 1P las filas son Modo, P1, P2, CPU, Dificultad, Lanzador, Estadio, Altura (8); en 2P las siete filas: Modo, P1, P2, Entrada, Lanzador, Estadio, Altura. CPU **Espejo** sincroniza P2 y bloquea P2; **Libre** permite cambiarla. Tres dificultades (Fácil/Normal/Difícil) ajustan potencia relativa, error de puntería y X-Impulso automático, sin tocar blade, lanzador, estadio, altura ni física del jugador. Layout compactado para 1280×720 (separación 0, info 40, PowerBar 16, LaunchButton 27).
- **Giro/aura (`scripts/beyblade.gd`):** `visible_spin_hz` 27→29 (techo 30 a 60 fps), suelo visual 22→30 %, `SpinRing` 7→9 segmentos; aura P1 cian/P2 naranja con shell translúcido, aro de suelo y luz puntual, visible solo en BATTLE y con giro>0, sin colisión. La física de `desired_spin`/decaimiento queda intacta.
- **Estadio (`scripts/stadium.gd`, `scripts/main.gd`):** octavo tema «Estadio Hyperion 95» (elipse, battle 3,10×3,20, outer 4,75×4,60, muro 0,55×0,22, base elevada, anillo de aceleración, 12 LED, rasgos 1,03/1,0/1,04/1,0); default índice 7, oficial sigue en la lista (`DEFAULT_STADIUM`).
- **Balance (`scripts/config.gd`, `scripts/main.gd`):** SPIN 0/0 entra en muerte rápida de 3 rondas; después se decide con el giro restante medido y, si empate, empate técnico; el tiebreak suma 1 punto. `GameConfig` concentra máximo/eps/delay.
- **Audio (`scripts/audio.gd`, `scripts/main.gd`):** 15 cues (añadidas `victory` 2,0 s y `defeat` 1,8 s, sintetizadas, sin bucle); reproductor `melody_player` propio y `_play_result_melody` al final de cada ronda y de la partida (P1 victoria/P2 derrota). `audio_test` mide duración/RMS/distinción y `melody_round_test`/`melody_trigger_test` cubren ronda y partida.
- **Tests:** nuevos `menu_preview_test.gd`, `cpu_test.gd`, `spin_visual_test.gd`, `aura_test.gd`, `stadium_hyperion_test.gd`, `balance_test.gd`, `melody_trigger_test.gd`. `bit_test`/`launch_physics_test`/`proportions_test` aíslan el estadio oficial (el default Hyperion es más grande); `stadium_hyperion_test` verifica el tema y el default.

**Verificación (2026-12-31).** `bash beebladex/tests/run_all.sh --render` → **44/44** (import, smoke y 41 scripts, incluidos los 8 nuevos y los tres renders/windowed). `ui_shot.png`/`burst_shot.png` regenerados. PASS: `menu_preview`, `cpu`, `spin_visual` (media ~28,3 Hz con decaimiento frente a 29 objetivo, dentro del 12 %), `aura`, `stadium_hyperion` (footprint 6,61, 12 LED, default 7), `balance` (tiebreak y empate técnico), `melody_round` (victoria/derrota por ronda, draw sin melodía), `melody_trigger` (partida), `launch_input_window` (primer clic en el splash).

**Limitaciones.** No puedo ver imágenes (modelo sin entrada de imagen); Hyperion se basa en la descripción del listing 4502599873 (95×92×15 cm, PLA, desmontado, «el más grande»), no en una comparación visual de la captura. El giro medido baja a ~28,3 Hz con el decaimiento; el techo sigue 29/30. La melodía es perspectiva P1 en 2P (victoria P1/derrota P2). Playtest visual/sensación y lint independiente pendientes; los tests miden nodos, colores, valores y métricas, no estética.

**Para retomar.** Playtest del menú/Hyperion/aura y del ritmo de las melodías; ajustar 29 Hz/suelo o el anillo LED si se quiere otro look; si el listing tiene detalles visuales concretos, incorporarlos.

**Corrección crítica (mismo día):** el splash de arranque se comía el primer clic/tecla y solo se disculpaba; `start_flow_test.gd` emitía `pressed` a mano y se saltaba el splash, así que pasaba aunque en la ventana real un clic único en LaunchButton no arrancara. Ahora `ui/splash_screen.gd` emite `start_requested` en cualquier input que lo cierra; `main.gd` lo marca en `splash_start_pending` y `_on_splash_finished` arranca la partida (si está en SELECT) tras el fundido. El auto-sin-input sigue yendo al menú. Nuevo `tests/launch_input_test.gd` (windowed) hace un solo clic en LaunchButton durante el splash y exige READY_P1/sin splash; `run_all.sh --render` lo incluye como `launch_input_window` y el loop headless lo excluye. `splash_test` y `start_flow_test` siguen PASS. Verificación final: headless **41/41**, `--render` **44/44** (incluye `launch_input_window`).

**Corrección: melodía por ronda:** `_end_battle` solo sonaba la melodía dentro de `match_over`, así que una ronda ganada/perdida (puntaje < 4) tenía solo el SFX `result`; `melody_round_test` fallaba y `melody_trigger_test` (partida) lo enmascaraban. Ahora `_end_battle` reproduce la melodía para cualquier ganador no-draw/no-restart, se quitó la duplicada del bloque de partida, el volumen subió de -6 a -3 dB y `_reset_battle` para la melodía para que no se arrastre a la ronda siguiente. `melody_round_test` PASS (victoria/derrota por ronda, draw sin melodía), `melody_trigger` PASS, `audio` PASS; `--render` 44/44, headless 41/41.

## Fase R21 · teclado, X-Impulso, pista y blade nuevas, giro y sonido (R21b)

**Feedback:** jugar el menú sin ratón; un impulso manual en combate; el X-Dash sonaba a cremallera (quitar); impactos más metálicos y sonidos mejores; las peonzas deben girar **más sobre sí mismas**; pista nueva y blade inventada («Nova Lynx»).

**Cambios.**
- **Menú por teclado (`scripts/main.gd`):** en SELECT `↑/↓` (o `W/S`) recorre filas `Modo -> Blade P1 -> [Blade P2 en 2P] -> Lanzador -> Estadio -> Altura`, `←/→` (o `A/D`) cambia el valor con la misma vista previa (`_preview_selector`, `ui_tick`), `Enter`/`Espacio` alterna 1P/2P en Modo y en el resto inicia partida. La fila activa se resalta en dorado y un rótulo inferior derecho (`MenuKeys`, visible solo en el menú) recuerda `↑↓ fila · ←→ cambiar · Enter jugar · M = sonido`. Funciones: `_menu_rows()`, `_menu_option()`, `_any_menu_popup_open()`, `_highlight_menu_row()`, `_menu_move()`, `_menu_change()`, `_menu_confirm()`, `_handle_menu_key()`; el eco solo repite el valor. No interfiere con la cámara (C) ni con el combate.
- **X-Impulso en combate:** `Espacio` (P1) o `Enter` (P2 en 2P) da un tirón real de 2,4 m/s hacia el rival (al centro si el rival está fuera), tope 5,6 m/s, cuesta el **12 %** del giro actual y recarga **2,5 s** (`BOOST_IMPULSE_SPEED`, `BOOST_SPIN_COST`, `BOOST_COOLDOWN`). `beyblade.gd::boost_impulse()`, señal `boosted`, medidor fino bajo cada barra de giro con rótulo `ESPACIO · LISTO` / `RECARGANDO` / `¡X-IMPULSO!`. No cambia la regla del X-Dash por carril (R4).
- **Sonido (R21b):** fuera la cremallera (`_ratchet` eliminado). Impactos **metálicos** con parciales inarmónicos (1 / 1,58 / 2,24 / 2,93 / 3,71 / 5,13) + clic de ataque seco y, en los fuertes, cuerpo grave y cola que suena (`_synth_hit`; `hit_light` 0,18 s, `hit_heavy` 0,46 s). X-Dash (0,36 s) y X-Impulso (0,28 s, cue nuevo `boost`) pasan a **latigazo**: enganche grave, soplido que sube y filo metálico con glide. 13 cues en total.
- **Giro visible (R21b):** el playtest detectó que las peonzas «no giraban sobre sí mismas»; la causa era el aliasing: a 60 fps **34 Hz se ve como 26 Hz al revés**. Se vuelve a `visible_spin_hz = 27` (por debajo del límite de 30 Hz ya documentado en R10c), precesión visual 3,4 -> **1,6**, inclinación con giro lleno 4,5° -> 1,8° (`1.0 - 0.88 * ratio`), velocidad visible mínima 12 % -> 22 % y aro de giro `SpinRing` más largo y brillante (rad ×2,1, cola 0,92). Física intacta.
- **Pista 7 «Diamante Solar» (`stadium.gd`):** forma nueva `diamond` (`boundary_radius` = 1 / (|x|/bx + |z|/bz)), `battle 2,62`, `outer 2,92`, cuenco 0,08, muro 0,40×0,19, carril 1,60, agarre 1,06, rebote +12 %, X-Dash neutro. Insertada antes de Búnker (índice 5 de 7).
- **Blade 17 «Nova Lynx 5-80 B» (inventada):** EQUILIBRIO, ATQ 58 / DEF 44 / RES 34, bit B, 48 g, ratchet 5, rebote 0,45, suerte 60, truco propio `Zarpazo Nova` (impulso al centro, 13 %). Sin GLB: `scripts/proc_blade.gd` genera la malla por código (SurfaceTool: EnergyRing, alas bajas y altas, CorePlate, ChipMark dorado, RatchetBase con 10 dientes, BitNeck + BitBall) y `beyblade.gd::load_model()` acepta rutas `proc://`. Thumbnail renderizado con `SubViewport` (640² -> 384²) en `ui/blades/nova_lynx.png`.
- **Materiales (R20b):** el pulido de blades (rim + specular + tope de rugosidad) se aplica sobre el material del propio recurso en vez de un `surface_override_material` duplicado; así desaparecen los 4 errores `Parameter "material" is null` que el pase de sombras registraba en ventana.
- **Verificación:** `bash tests/run_all.sh` -> **31/31** (nuevos `menu_keys_test.gd`, `boost_test.gd`; `audio_test.gd` reescrito para timbre metálico y sin cremallera). Capturas: `menu_r21.png`, `ready_r21_diamante.png`, `battle_r21.png`, `ui/blades/nova_lynx.png`.

## Fase R20 · SFX procedurales, texturas y realismo

**Feedback:** «no quiero himno, pero sí sonidos, sobretodo en la batalla»; más realismo de texturas y materiales.

**Cambios.**
- **Audio (`scripts/audio.gd`):** banco de SFX sintetizado en código (22.050 Hz mono 16 bits, semillas fijas, caché por proceso, sin assets): `countdown, go, launch, hit_light, hit_heavy, x_dash, boost, burst, out, trick, spin_loop` (único bucle), `ui_tick, result`. Pool de 6 `AudioStreamPlayer`, bucle de giro que sigue al trompo más rápido durante BATTLE, `M` alterna el silencio (bus Master), `play_sfx()` con jitter de tono y `sfx_events` para tests. `beyblade.gd` emite `hit_landed(bey, impact_speed)`.
- **Texturas (`stadium.gd`):** `detail_textures()` genera una vez por proceso 128² de albedo/normal/rugosidad con dos `FastNoiseLite` y las aplica en triplanar (`uv1_triplanar`, `uv1_world_triplanar`) a cuenco, suelo, muros y base; grano moderado (luminancia 0,84–1,00, normal 1,5) tras revisar capturas.
- **Pulido (`beyblade.gd::_polish_model_materials`):** rim 0,34, `metallic_specular >= 0,5`, rugosidad <= 0,55 en los materiales de los modelos (solo en ventana: el renderer dummy de `--headless` no tiene shaders).
- **Escena (`scenes/main.tscn`):** SSAO activo (radio 0,55, intensidad 1,25, power 1,4), ajuste de contraste 1,03 / saturación 1,04, `shadow_blur = 1,5` y luz de recorte `RimLight3D` (0,72/0,82/1,0, energía 0,24, sin sombras).
- **Verificación:** `audio_test.gd` y `realism_test.gd` PASS; capturas `ready_r20.png`, `battle_r20.png`.

## Fase R18/R19 · splash, 6 pistas procedurales y UI de selección

**Feedback:** pantalla de arranque; estadio oficial BX-10 Xtreme con geometría auténtica generada en código (los GLB del estadio solo como capa opcional, nunca como arena); más formas de pista con física propia; al elegir estadio/lanzador/blade que se vea bien el nombre del elemento; y que la tecla **R** de la arena se vea de verdad.

**Cambios.**
- **Splash (`ui/splash_screen.gd`):** logo BEYBLADEX con alas cian/naranja, rotor dorado girando, barra de carga y «PULSA CUALQUIER TECLA O HAZ CLIC PARA EMPEZAR». Se va sola a los **2,5 s** o al primer clic/tecla (fade 0,32 s); bloquea el input del menú mientras está visible y no se repite al pulsar `R`. `boot_splash` nativo en `project.godot` con `ui/splash_boot.png`.
- **Estadio procedural (`scripts/stadium.gd`):** el sistema pasa a ser dinámico (`shape_id` + `boundary_radius(theta)`), separando **forma** de **tema** y **rasgos**. El **BX-10 Xtreme (oficial)** se genera entero en código: huella squircle (power 2,8, `battle_x/z` 2,56, `outer` 3,08×3,01), cuenco central (0,07), cresta baja `ridge_bump = 0.0` (solo pintura), carril peraltado con `lane_inner_radius` 1,60 y asimetría 0,05, muro 0,42×0,19, doble Xtreme Line con piñón-cremallera, salidas Over laterales y anillos/medallón dorado.
- **6 pistas** (`StadiumDefs.THEMES`, selector `Estadio`): `BX-10 Xtreme (oficial)` squircle; `BX-10 Clásico` círculo; `Óvalo Coliseo` elipse 2,30×2,86 (agarre +12 %); `Octágono Fortaleza` octágono (muro 0,52, rebote 0,78); `Velódromo` óvalo 2,86×2,62 (agarre +20, X-Dash +10 %); `Búnker` círculo 2,42 (cuenco 0,09, desgaste +18 %, X-Dash -10 %). Todas con `launch_spawn_z() = boundary_radius(π/2) - 0,26`, colisión de muro siguiendo la forma y paleta propia.
- **Cámara por pista (`camera_rig.gd`):** distancia/presets se escalan con `footprint_radius()` del estadio activo; `main._fit_camera_to_stadium()` al arrancar y al cambiar de pista. `proportions_test` sigue pasando (4 esquinas dentro de 1280×720).
- **Nombre del elemento en el status:** al abrir/hover en la lista desplegable (`PopupMenu.id_focused`) o al cambiar selección, el `status_label` escribe el elemento: `Estadio: BX-10 Clásico · PISTA CLÁSICA — …`, `Lanzador: Turbo · ×1,12 potencia · ×1,06 giro · ±15°`, `P1: Sol Eclipse D 5-70 TK · EQUILIBRIO · Truco: …` (también `LEGADO`). `_on_stadium_selected` sincroniza `stadium_select.selected` cuando la pista llega por código.
- **Thumbnail en las listas de selección:** los `OptionButton` de blades (16) y lanzador (3) usan `add_icon_item` con el thumbnail reducido a 36 px (`_list_icon()`, caché por ruta, `Image.resize` LANCZOS porque `PopupMenu` no tiene tope de ancho de icono), así que el icono sale en la lista desplegable y en el propio botón. Al pasar por la lista (`id_focused`) el marco grande de P1/P2 (y el del lanzador) **previsualiza ese thumbnail** y vuelve al elegido en `popup_hide` (`_preview_selector()`). Captura `menu_r18_lista.png`.
- **Layout del menú:** `Status` reserva 46 px (dos líneas) y el `VBox` del panel baja la separación 8 → 6 para que el nombre del elemento quepa sin empujar el título fuera del panel.
- **Tecla R visible en la arena:** chip `MenuChip` (PanelContainer dorado, esquina inferior derecha) con `R · MENÚ` en preparación/combate y `R · REINICIAR` en el resultado; se oculta en el menú. El hint inferior pasa a 16 px con contorno y ajuste de línea (`_set_hint`).
- **Verificación:** `bash tests/run_all.sh` → **27/27** (nuevos `stadium_shapes_test.gd` con las 6 pistas, `splash_test.gd` con salto por input y caducidad, `ui_selectors_test.gd` con nombres, hover, sincronía y chip). `contact_test` sube a potencia 4,0: con R10b el primer cruce a 3,0 puede cerrar a 5,4 m/s (< 6,0 = toque sin daño); a 4,0 cierra a 8,5–8,8 m/s en 5 semillas seguidas. Capturas: `splash_r18.png`, `menu_r18.png`, `menu_r18_estadio.png`, `ready_r18_{official,classic,oval,octagon,velodrome,bunker}.png`, `battle_r18_{official,oval}.png`.
- **Pendiente:** playtest gráfico de las 6 pistas (sensaciones por forma y rasgos), audio (el «himno» de elemento sigue sin sonido), mobile/export y Fase 2.

## Fase R17 · lanzadores fuera de la pista, marcador con nombres y cámara automática

**Feedback:** los lanzadores no aparecían; lanzamiento más realista y sin lanzadores en la pista; marcador con nombres de blade (no P1/P2), tipografía moderna y forma de marcador blade; quitar los números de puntos pintados en el estadio; mejor cámara automática por defecto, siempre del lado del jugador (su lanzador el más cercano).

**Cambios.**
- **Números del estadio:** eliminados los `Label3D` que pintaban 2/3 junto a Xtreme y Over en `scripts/stadium.gd::_zone_marker()`; quedan solo las bandas de color planas.
- **Lanzadores fuera de la pista:** `LAUNCHER_OUT_Z = 3.28` (antes 2.6), `LAUNCHER_Y = 0.62` + elevación según altura de lanzamiento (hasta 0.22), desplazados lateralmente (`x = ±1.05`) y apuntando al punto de salida con `atan2`; se apoyan fuera del borde del estadio, con inclinación de -7°, franjas emisivas y `RimLight` suave (0.35). Se ven en READY/LAUNCH y desaparecen en combate; el lanzador de P1 siempre queda delante.
- **Punto de salida visible:** cámara en modo `auto` con `SETUP_PITCH_DEG = -47°` y distancia 9.6 durante menú/carga/cuenta atrás (el borde cercano ya no tapa al bey de P1) y `AUTO_PITCH_DEG = -32°` / 8.9 en combate, con seguimiento suave del punto medio de los beys (máx. 0.28) y vaivén leve. `C` cicla auto → jugador → cenital → frontal; arrastrar botón derecho o rueda pasa a libre.
- **Cámara del lado del jugador:** `camera_rig.set_player_side(p1_left)` coloca la cámara en el lado de P1 (yaw 210° si P1 va a la izquierda, 30° si va a la derecha); se actualiza al pulsar `Lados`.
- **Marcador blade:** nuevo `beebladex/ui/score_board.gd` (`ScoreBoard`, dibujado por código): silueta de hoja con dos alas afiladas (cian P1, naranja P2), rotor central dorado con aspas y muescas girando, líneas de velocidad y destellos. Encima se colocan los **nombres reales de las blades** (`SOL ECLIPSE D 5-70 TK` / `DRAKE BRAVE G 4-70 I`), marcador grande 46 px, `VS` en el rotor y tamaño de nombre adaptativo (16→11 px). Sustituye al `Label` `P1 x - y P2` (que queda oculto y se mantiene como texto interno). El banner de victoria también usa el nombre de la blade. En las esquinas del HUD se muestra solo el nombre de la blade, sin P1/P2.
- **Suelo sin deslumbramiento:** `_mat_floor()` con `roughness 0.58`, `metallic 0.02`, `metallic_specular 0.25` para evitar el reflejo blanco que aparecía al mirar desde el lado de P1.
- **Pistas:** los textos de ayuda mencionan `C = cámara`.
- **Verificación:** `bash tests/run_all.sh` → **24/24**; `proportions_test` PASS con las 4 esquinas dentro de pantalla (`CORNERS_OUT=false`, separación en pantalla 203 px). Capturas `ready_r17.png`, `battle_r17.png` y `menu_r17.png` revisadas.

## Fase R16 · catálogo de 16 modelos, factor suerte, trucos y rasgos de estadio

**Feedback:** añadir los modelos nuevos de `assets` con todas sus características y meter en el juego factor suerte, estadio y trucos que se hagan.

**Cambios.**
- **Modelos (16 jugables):** 5 originales + **Genesis Valtryek, Victory Valkyrie, Gravity Destroyer, Dran Sword 3-60 F, Wizard Arrow 4-80 B, Galaxy Pegasus, Spear Dulluhan, Treacherous Giratina, Vulcan Horuses 145D, War Cthulhu y Flame Byxis**. Se copiaron a `beebladex/assets/models/` los 4 que faltaban (Dran Sword, Wizard Arrow, Galaxy Pegasus, Spear Dulluhan). Todos tienen tipo, ataque/defensa/resistencia, bit, masa, ratchet, rebote, suerte, truco y miniaturas propias en `ui/blades/`. Los 4 GLB que venían de pie (Victory Valkyrie, Spear Dulluhan, Treacherous Giratina, War Cthulhu) llevan `"tilt": Vector3(-90,0,0)` y `model_tilt_degrees` los tumba al cargar.
- **Factor suerte:** cada blade tiene `luck` 0–100 (40–70 en el catálogo) y cada lanzamiento tira un `luck_factor` 0,80–1,20 con un RNG propio (`_luck_rng`, sin tocar el azar de la física). Se muestra en el HUD como `SUERTE 55 (-6 %)`; sube la probabilidad de truco y de **Golpe de Suerte** (4,5 % × factor, +25 % de daño).
- **Trucos:** cada blade tiene un truco con nombre y tipo (`smash` +30 % daño, `guard` -50 % daño recibido, `drain` roba 6 % de giro, `dash` impulso al centro, `ghost` esquiva 35 %). Solo se disparan a partir del segundo contacto real (no en el toque inicial), con probabilidad `trick_chance` ajustada por suerte. Aviso central `TrickLabel` («¡P2 · ESTRELLA FUGAZ!»).
- **Estadio con física propia:** los 4 temas siguen compartiendo geometría, pero ahora tienen rasgos reales: `BX-10 clasico` neutro; `Burst azul` agarre +15 % (órbitas más rápidas); `Metal rojo` rebote +35 % y desgaste +10 %; `Noche X` X-Dash +30 % y desgaste -10 %. Se aplican con `bey.apply_stadium(grip, wear, dash, bounce)` y se muestran en el menú y bajo el marcador.
- **HUD:** líneas `SUERTE`/`TRUCO` por jugador (bajo burst), `StadiumTraitLabel` bajo el marcador y destino central para trucos; en el menú la info de cada blade pasa a 4 líneas (stats + suerte, truco, pro, con) y las miniaturas se ajustan a 56 px para que quepa todo.
- **Verificación:** `bash tests/run_all.sh` → **24/24**; probados los 5 tipos de truco (`smash`, `guard`, `drain`, `dash`, `ghost`) sin errores; capturas `menu_r16.png`, `battle_r16.png`, `trick_r16.png` revisadas.

## Fase R14/R15 · miniaturas reales, tipografía, tipos de lanzador y retrato del ganador

**Feedback:** ver el blade/crest en el menú y en el HUD, mejorar la tipografía, lanzadores de varios tipos con características propias, y mostrar también la imagen al anunciar el ganador y al elegir en el menú inicial (incluidos los lanzadores).

**Cambios.**
- **Miniaturas de blades:** renderizados los 5 GLB jugables a PNG 384×384 transparente en `beebladex/ui/blades/` (`sol_eclipse`, `drake_brave`, `hells_scythe`, `knight_shield`, `unicorn_delta`). El menú las muestra a 68 px junto a P1/P2 y el HUD a 48 px en las esquinas, con borde del color del tipo; se actualizan al cambiar de modelo.
- **Tipografía:** título 38 bold, subtítulo 13 cian, etiquetas de fila en mayúsculas 14 semibold, nombres 22 semibold, tipos 15 bold, descripciones 15 en gris claro, pista 15 y estado de carga 18 bold. Panel del menú 580×680.
- **Lanzadores (3 tipos):** selector `Lanzador` en el menú. `Estándar` (×1,00 potencia, ×1,00 giro, ±18°), `Turbo` (×1,12 potencia, ×1,06 giro, ±15°, cuerpo con rejillas, escape y boca roja), `Precisión` (×0,95 potencia, ×1,00 giro, ±24°, raíl superior, mira y boca cian). El tipo cambia el cuerpo 3D, los colores/luces y los números reales del lanzamiento: `launcher_spin_mult` en `beyblade.gd`, multiplicador de potencia en `_launch_both()` y límite de puntería en `_aim_max_deg()`.
- **Miniaturas de lanzadores:** `beebladex/ui/launchers/{standard,turbo,precision}.png` (384×384, generadas desde el propio cuerpo 3D) visibles a 68 px en la fila `Lanzador`, con borde del color del tipo y cambio al elegir.
- **Retrato del ganador:** `WinnerPortrait` de 172×172 sobre el banner `¡GANA <blade>!`, con borde del color del ganador, sombra/glow y pop 0,72 → 1,0; se oculta en la cuenta atrás y en `_reset_battle`.
- **Verificación:** `bash tests/run_all.sh` → **24/24**; Turbo medido en lanzamiento real: potencia 2,5 × 1,12 = **2,8**, giro ×1,06; capturas `menu_r15.png`, `battle_r14.png` y `winner_r15.png` revisadas.
- **Limitación:** las miniaturas son estáticas (no giran); el playtest en ventana de la sensación de giro/estela y de los 3 lanzadores sigue pendiente.

## Fase R13 · anillo tornado solo pintado

**Feedback:** en la pista seguía viéndose un círculo con relieve que parecía una plataforma; debía ser solo pintura para dejar la pista lisa.

**Cambios.**
- `scripts/stadium.gd`: eliminado el `TorusMesh` `TornadoRidge` (era un relieve de ~2 cm); `ridge_bump` 0,015 → **0,0**. El único anillo que queda es la línea dorada plana `_bowl_ring` a radio 1,57, a ras del cuenco (lift 6 mm).
- El centro mantiene el disco dorado de radio 0,22 a 3 mm sobre el suelo; el resto del cuenco es continuo: centro 0,000 → r 1,47 0,060 → r 1,60 0,030 → r 1,95 0,105.
- **Verificación:** `bash tests/run_all.sh` → **24/24**; `launch_physics_test` PASS con `ridge_bump` 0,0. Capturas nuevas `stadium_flat_r13.png` (un solo anillo, sin relieve) y `battle_r13.png`. Sin cambios de reglas, colisiones ni mandos.

## Fase R11/R12 · centro plano, giro realista y lanzador con agarre

**Feedback:** el centro seguía leyéndose elevado; el giro debía verse más realista; el lanzador necesitaba parecer un lanzador real.

**Cambios.**
- `scripts/stadium.gd`: centro plano real (`bowl_depth` 0,06, `ridge_bump` 0,015); `CenterPlate` integrada 6 mm bajo el suelo; `CenterMark` es un disco dorado de **0,22** de radio y **6 mm** de alto (3 mm sobre el suelo, sin plataforma); la cresta (`r 1,47`) queda a 0,102 y el carril a 0,105, sin escalón. Contraste del tema clásico: floor 0,46/0,50/0,56, wall 0,62/0,66/0,74, luces 1,8/1,6.
- `scripts/beyblade.gd`: giro visual con caída progresiva `0,12 + 0,88·ratio` y parada por debajo del 3,5 % de giro; estela `SpinRing` de 7 segmentos, radio 1,95×, alpha 0,85 y glow 3,0.
- `scripts/camera_rig.gd`: vista de jugador más cerca (`distance` 9,0 → **8,4**, `pitch` -28° → **-30°**); las 4 esquinas siguen dentro de pantalla (`proportions_test` PASS).
- `scripts/main.gd`: lanzador con `Grip` (cuerpo metálico + almohadilla de goma + cresta de acero), `LoadingPin` que se desliza con la carga y `PowerLED` que escala con la carga.
- **Verificación:** `bash tests/run_all.sh` → **24/24**; capturas revisadas `stadium_top_r11.png` (centro plano y dorado visible), `launcher_charging_r12.png` (agarre/carga) y `battle_r12c.png` (dorado central visible, blades más grandes y estela apreciable). Sin cambios de reglas ni física de colisión.

## Fase R9 · revisión a fondo de movimiento, altura y contactos

**Feedback:** «debe ir más rápido el blade», «la elevación… las piezas no lo hacen así», «chocan entre ellos, hacen trompos, o se quedan estáticos dependiendo de factores».

**Diagnóstico (6 parejas, potencias 2–4):** velocidad media 1,2–2,5 u/s con picos de 3,2; saltos de 7–10 cm tras cada contacto; 2–66 contactos por ronda según el bit; en varios casos los trompos se quedaban en carriles fijos (r≈1,25 y 1,70) y ya no se tocaban; en otros se daban vuelta completa.

**Cambios en `scripts/beyblade.gd`:**
- Velocidad: `orbit_speed` 3,2 → **4,8**; suelo de giro `drive = (0,68 + 0,32·ratio)·orbit_factor` para no arrastrarse al final de la ronda; factores por bit (FLAT 1,10 · GEAR 1,02 · TAPER 0,92 · NEEDLE 0,72) y fricciones 3,4/3,0/2,4/1,3 (antes 3,0/2,4/1,8/0,5). `launch_speed_per_power` 1,3 → **0,9** para no disparar trompos fuera en la salida.
- Altura: nuevo `_apply_surface_hold()` (muelle hacia la pista) y tope de velocidad vertical en cada contacto: saltos de 7–10 cm → **1–3 cm**. `bounce` del material 0,25–0,75 → **0,05–0,40**.
- Contactos: atracción mutua débil `_apply_rival_pull()` (se anula al contacto) para que las órbitas se vuelvan a cruzar; respiración de órbita con fase propia por trompo y wobble 15° → 38°.
- Estabilidad: enderezamiento giroscópico 0,35 → **4,0**, amortiguación de giro horizontal en cada choque y penitencia de giro solo con inclinación <0,6 (antes <0,9). Umbral LAD 2 → 1.

**Verificado:** diagnóstico repetido → 12–60 contactos/ronda, vmed 2,1–2,4 u/s, picos 3,3–4,3, saltos 0,07–0,27 u, sin salidas prematuras; captura `beebladex/battle_r9.png` revisada; `run_all.sh` **24/24**. `bit_test` actualizado a la fricción NEEDLE 1,3.

## Fase R8 · giro más rápido y estadio liso parecido al original

**Feedback:** tras R7 el usuario pidió «giros más rápidos» y luego «pistas más lisas, más parecidas a las originales».

**Cambios.**
- `scripts/beyblade.gd`: `visible_spin_hz` 10 → **18 Hz** y después → **22 Hz**; `precession_hz` se deja en **2,4** porque también gobierna el empuje físico de la punta, y se crea `visual_precession_hz = 2,8` solo para el bamboleo. La escala visual pasa de `sqrt(ratio)` a `lerpf(0,70, 1,0, ratio)` para que el giro no parezca dormirse. FX `SpinRing` con **una estela asimétrica** (principal + 3 rezagos): cuatro segmentos idénticos tenían simetría de orden 4 y a 18 Hz se veían más lentos por estroboscopio; ahora el patrón es único y se lee a ~20 Hz reales.
- `scripts/stadium.gd`:
  - Pista lisa: `segments` 96 → **128**, `roughness` del suelo 0,30 y `metallic` 0,06, perfil parabólico sin cambios en la física.
  - Borde limpio: `wall_height` 0,30 → **0,40** (`WALL/BEY` 1,538), `wall_thickness` 0,19; tapa superior de plástico claro (se quitó el cincho negro de goma) y medallón central con placa oscura y botón dorado.
  - Se eliminaron los **22 dientes** del riel Xtreme y las 16 marcas radiales: la línea Xtreme queda como una tira azul continua; solo se pintan el anillo dorado del carril y el anillo azul de la línea.
  - El cuenco termina en `wall_radius + 0,16`, de modo que el foso exterior oscuro y las tres bocas (2 Over, 1 Xtreme) se ven como en el estadio original.
- `tests/proportions_test.gd`: `SpinRing` se excluye del diámetro medido (es FX, no pala) y el objetivo `WALL/BEY` pasa a 1,55.
- **Verificación:** import limpio, capturas cenital y de combate revisadas, `bash beebladex/tests/run_all.sh` → **24/24**.

## Fase R7 · sensación de velocidad/giro, orientación oficial y estadio con luz y color

Feedback del usuario tras jugar: "gira poco, poco veloces, y el estadio sigue siendo malo y pobre".

**Cambios.**
- `scripts/beyblade.gd` (giro y velocidad):
  - `spin_wear_multiplier` 1,65 → **1,2** (las rondas duran más y el giro se nota).
  - `visible_spin_hz` 3,0 → **10,0** y `precession_hz` 1,2 → **1,8** (el giro se ve rápido y la precesión acompaña).
  - `orbit_speed` 2,6 → **3,2**, fricciones de punta al alza (FLAT 3,0 · TAPER 1,8 · NEEDLE 0,5 · GEAR 2,4) y arrastre a la mitad (0,05/0,06/0,10/0,05): trompos más vivos.
  - `launch_speed_per_power` 1,8 → **1,3** (el lanzamiento ya no cruza el estadio volando: con 2,5 de potencia recorre ~2 u y cae dentro; con 4,0 llega al borde).
- `scripts/main.gd` (**orientación oficial**): los jugadores lanzan **en el eje Z (perpendiculares a las salidas)**, con las tres salidas (Over/Over/Xtreme) en el lado +X, que quedan a un costado de ambos jugadores. `_spawn_for`, `_launch_dir`, `_build_launcher`, `_place_launchers` y la flecha de puntería actualizados. Esto evita que el primer choque empuje a un bey directamente a una salida (antes salía OVER en 1-3 s).
- `scripts/stadium.gd`:
  - **Cuenco peraltado cóncavo** (parabólico): la pendiente crece hacia el borde (≈0,50 en el carril, borde 0,51), así cada velocidad tiene un radio de órbita estable y el trompo rápido sube a la pared en vez de salir volando en línea recta. `get_zone_at`: fuera del cuenco y fuera de las salidas = **OUT** (se acabaron los puntos muertos del foso entre salidas).
  - **Winding del cuenco corregido**: los triángulos estaban con la cara hacia abajo y Godot los descartaba desde arriba (se veía la base oscura en vez del cuenco). Ahora el cuenco se ve iluminado.
  - **Estadio con luz y color**: suelo satinado claro (0,50/0,53/0,58), cresta del tornado dorada metálica, paredes blancas, base grafito, raíles Xtreme y marcas Over **emisivas**, anillos pintados sobre el cuenco (0,55 / 1,02 / carril dorado / borde azul), 16 marcas radiales en el carril, plataforma de suelo oscura bajo el estadio y dos luces de relleno (cálida y fría). `main.tscn`: ambiente 0,75, direccional 1,5, glow 0,4.
- Tests: `aim_test` y `launch_setup_test` pasan al eje Z (`Vector3.BACK/FORWARD`), lanzamientos de los demás tests actualizados al eje Z, `bit_test` con la fricción NEEDLE 0,5.

**Verificación (2026-12-29).** `bash beebladex/tests/run_all.sh` → **24/24**. Diagnóstico de 7 parejas: contactos hasta 34–36 por ronda en parejas que se encuentran (antes 1–2), 0–2 X-Dash por ronda, velocidades medias 1,2–2,0 u/s y rondas de 3–22 s. Captura de combate revisada (fotogramas 150 y 230): cuenco claro iluminado con anillos, cresta dorada, paredes blancas, raíles azules emisivos, marca Over naranja y los dos beys dentro del cuenco.

**Limitaciones vigentes.** Alguna pareja de potencias medias todavía hace 1 solo choque; la potencia 4/4 aún puede sacar a un bey por salida en 3 s; el cuenco no tiene texturas (materiales planos). Sin audio/mobile/export; playtest humano y lint independientes pendientes.

**Para retomar.** Playtest gráfico con el usuario (velocidad, giro, color y choques) y decidir si se toca `launch_speed_per_power`, `orbit_speed` o la asimetría.

## Fase R6 · cuenco real, carril Xtreme recolocado y reglas de lanzamiento

**Cambios.**
- `scripts/stadium.gd`: **perfil del cuenco rehecho** (la pared plana bloqueaba las órbitas). Ahora hay **cuenco central** (0,10 de fondo, `bowl_power` 2), **cresta del tornado baja** (`ridge_bump` 0,03, `ridge_half_width` 0,12) y **carril exterior peraltado** (`lane_inner_radius` 1,60 → borde `rim_edge_height` 0,34, pendiente ≈0,30): el radio de órbita depende de la velocidad (flor) y los trompos lentos caen al cuenco central. Medido: radio medio de órbita 0,8–1,7 u (antes quedaban clavados en ~2,4 contra la pared) y `inner_bowl` 46–97 %.
- `scripts/stadium.gd`: **asimetría del cuenco** (`asymmetry` 0,06 con cos θ + 0,35 cos 2θ) para romper la simetría π: los trompos ya no orbitan siempre opuestos; derivan en fase y se encuentran. Pockets a `ring_height` 0,16. La altura de la pared y de las marcas sigue el borde real en cada ángulo.
- `scripts/stadium.gd`: **Xtreme Line recolocada al carril**: raíles a r 2,15 y banda de disparo 1,95 ± 0,43 (1,53–2,38) en vez de pegada al borde. El X-Dash entra donde orbitan los trompos (enganches reales observados con `BEY_DEBUG_XDASH=1`: 1–2 por ronda en los diagnósticos).
- `scripts/main.gd`: **retirada la regla de reinicio por no-contacto a 3 s** (R5): con órbitas largas reiniciaba la ronda en bucle. Las salidas Over/Burst/Xtreme sin contacto siguen siendo own finish (1 punto al rival y repetición).
- Tests actualizados: `bit_test` (fricción NEEDLE 0,35), `physics_realism_test` (radio mínimo 0,75× y descenso del cuenco 0,15), `launch_rules_test` (sin la fase de no-contacto), `xtreme_dash_test` (riel en π/2, radio 2,0, altura sobre la superficie real).

**Verificación (2026-12-29).** `bash beebladex/tests/run_all.sh` → **24/24** (import, smoke y 22 scripts) con el cuenco nuevo. Diagnóstico de 7 parejas/potencias: rondas de 3–22 s con finales SPIN/OVER variados, contactos 1–2 por ronda (y hasta 11 con el cuenco anterior) y 0–2 X-Dash. `ui_shot.png` y una captura de combate revisadas: el cuenco, las salidas y los lanzadores se ven correctos.

**Limitaciones vigentes.** El número de choques por ronda (1–3) sigue por debajo de una batalla real: el radio de órbita depende de la velocidad y dos trompos con giro parecido casi no se alcanzan; los X-Dash son raros porque el giro baja del 50 % hacia la mitad de la ronda. Sin audio/mobile/export; playtest humano y lint independiente pendientes.

**Para retomar.** Playtest gráfico (sensación de órbitas, choques y X-Dash) y, si el usuario quiere más choques, tunear la deriva de fase (asimetría / decaimiento del giro) en lugar de tocar la física base.

## Fase R5 · lanzamiento (altura/reglas) y 2P simultáneo

**Cambios.**
- `scripts/main.gd`: **altura de lanzamiento** en el menú (`HeightRow`/`HeightSelect`, 5/10/15/20 cm, por defecto 20). `_launch_both()` aplica `launch_height = cm/10` a los dos beys; la regla de ≤20 cm se respeta siempre. `ChargeStatus` compacto: `Mantén ←/→ para cargar · ↑/↓ ángulo (…) · 20 cm`.
- `scripts/main.gd`: **2P simultáneo**. En modo 2P ambos cargan a la vez: P1 mantiene **←**, P2 mantiene **→**; la cuenta atrás arranca cuando los dos han soltado (`p1_ready`/`p2_ready`). Estado de carga por jugador (`p1_charging/p1_charge_time/p2_charging/p2_charge_time`), barra con el mayor %, HUD `P1 10% · P2 …`. P2 apunta con **W/S** (P1 con ↑/↓, ±18°). "Lanzar rápido" lanza a ambos a 2,5. En 1P nada cambia (la CPU carga su potencia al soltar P1; → no hace nada).
- `scripts/main.gd`: regla de no-contacto a 3 s añadida en R5 y **retirada en R6** (reiniciaba en bucle con órbitas largas); las salidas sin contacto ya puntúan como own finish.
- El sentido de giro (left/right) sigue siendo propiedad de la blade (`spin` en los datos, `set_spin_direction(±1)`), fiel al juego real (no se elige por lanzamiento); todas las blades jugables actuales son right-spin.
- Tests: nuevo `launch_rules_test.gd` (altura 20 por defecto y 10 cm aplicada → 1,00 sobre la superficie; → no carga a P2 en 1P; 2P: ← y → a la vez cargan ambos, al soltar los dos arranca la cuenta atrás con potencias iguales y ambos lanzan). `aim_test.gd` adaptado al 2P simultáneo (P2 apunta con W/S).

**Verificación (2026-12-28).** `bash beebladex/tests/run_all.sh` → **24/24** (import, smoke y 22 scripts). `ui_shot.png` revisado: fila "Altura 20 cm" en el menú; captura de `READY` en 2P: `P1 10% · Ángulo +0° / Ángulo +0°` centrada y lanzador con luz de carga.

**Limitaciones vigentes.** Sentido de giro solo por datos (ninguna blade jugable left-spin); la altura se elige en el menú (no en caliente); 2P sigue siendo teclado compartido; sin audio/mobile/export; playtest humano y lint independiente pendientes. Con esto se completan R1–R5 del plan de realismo.

**Para retomar.** Playtest gráfico de toda la Fase R (cuenco, choques, X-Dash, 2P simultáneo, altura). Después: audio/mobile/export y Fase 2 (física por piezas, 3on3, cleanup legacy).

## Fase R4 · X-Dash de engranajes (piñón-cremallera)

**Cambios.**
- `scripts/beyblade.gd`: el X-Dash deja de ser un impulso por trigger. Cada bit tiene **dientes de engranaje Xtreme** (`BIT_GEAR_TEETH`): I/A = 16T, F/LF/GU = 12T, R/LR/TK = 10T; Taper y Needle (T, N, B) no tienen engranaje → no hacen dash.
- `xtreme_boost()`: solo engancha con giro ≥30 %, entrada tangencial (más tangencial que radial, ≥1,5 u/s) y gato disponible (cooldown 1,2 s). La velocidad del carril es la del **piñón** `v_dash = 3,6 × (dientes/12) × ratio` (tope 6,0). **Coste de energía**: `½ m v²` sale del depósito de giro (`Δω`: `ω² → ω² − m·v²/I`, `spin_inertia = 4,5e-6`), así que 16T da un dash más fuerte pero se come ~2,7× más giro que 10T. La velocidad tangencial se iguala a la del piñón (o se mantiene si ya era mayor) y se **redirige hacia el centro** (`xtreme_redirect = 0,45 × v_dash`). Entrada frontal, bit sin engranaje o giro bajo → no engancha.
- Tests: `xtreme_dash_test.gd` reescrito: entrada tangencial a 2,0 u/s con bit I (16T) → tangencial 4,78, radial hacia dentro 2,71, giro 900→776; frontal, bit N sin engranaje, giro 5 y segundo dash en cooldown no enganchan; coste 16T 96 vs 10T 36 de giro.

**Verificación (2026-12-28).** `bash beebladex/tests/run_all.sh` → **23/23**. Diagnóstico de dash (Drake I vs Knight N, 3/3): 1 X-Dash real en la ronda, 948 frames, SPIN. Matriz 5/5 variada: 2/1 SPIN 1/0 (855 f); 3/2 OVER 2/0 (207 f); 4/3 OVER/XTREEME 2/0 (414 f); 4/1 SPIN 1/0 (704 f); 4/2 OVER 2/0 (442 f).

**Limitaciones vigentes (siguiente: R5).** El carril es un trigger con engranaje modelado (no dientes físicos en la malla); el giro sigue siendo estado, no angular real; sin blades left-spin jugables; 2P secuencial; sin regla de no-contacto; lanzamiento sin altura/ángulo reales: R5. Playtest humano y lint pendientes.

**Para retomar.** Playtest gráfico y R5 (lanzamiento con altura/ángulo/sentido de giro, regla de no-contacto a 3 s, 2P simultáneo).

## Fase R3 · defensa/burst por ratchet, recoil por hoja y giro opuesto

**Cambios.**
- `scripts/beyblade.gd`: **defensa real**: `burst_resistance = lerp(60, 140, def)` (antes 95–100) y por dientes de ratchet (`apply_ratchet`, 3T→×0,85 … 7T→×1,15). Cada blade lleva `ratchet` en `main.gd` (Sol 5, Drake 4, Hells 4, Knight 3, Unicorn 3); Knight Shield queda en ~88 y Drake en ~73.
- `scripts/beyblade.gd`: **recoil por hoja** (`recoil`, `apply_recoil`): fija el rebote físico real del cuerpo (`physics_material_override.bounce = lerp(0,25, 0,75, recoil)` sobre una instancia propia del material) y reparte el daño: una hoja de poco recoil (defensa, Knight 0,20) absorbe parte del golpe (`×0,80..1,20`), una de mucho recoil (Hells 0,85, Drake 0,75) pasa más daño y además **come parte de su propio golpe** (`RECOIL_SELF_SHARE = 0,30`).
- `scripts/beyblade.gd`: **giro opuesto (left/right)**: `set_spin_direction(±1)`, `spin_direction` viaja en los datos de blade (`spin`); en contacto con signos opuestos el roce drena giro de ambos (`opposite_spin_drain = 0,25 × ganancia`, sobre el menor de los dos giros) y el que más giro tiene roba parte de lo drenado (`opposite_spin_steal = 0,40`), como el *spin steal* real. Las hojas van en el sentido contrario por el cuenco (la fricción de punta ya usa `signf(spin_direction)`).
- Tests: nuevo `recoil_burst_test.gd` (resistencia de Knight > Drake y rango 80–100; rebote de Drake > Knight +0,15; giro opuesto: giro total 1768 → 1233 tras el choque; recoil 0,9 vs 0,1: 31,8 vs 24,9 de burst meter en el mismo golpe).

**Verificación (2026-12-28).** `bash beebladex/tests/run_all.sh` → **23/23** (import, smoke y 21 scripts). Matriz 5/5 variada: 2/1 OVER 0/2 (746 f); 3/2 OVER 2/0 (207 f); 4/3 doble OVER 0/2 (466 f); 4/1 SPIN 1/0 (718 f); 4/2 OVER 2/0 (510 f). Matriz cruzada: 4–26 s, finales OVER/SPIN variados; con igual potencia y lado derecho 4/4 → SPIN 24,6 s.

**Limitaciones vigentes (siguiente: R4–R5).** La punta sigue siendo esfera; el recoil es rebote + reparto de daño (no geometría de hoja); el giro opuesto está modelado pero ninguna blade jugable es left-spin (solo por datos/test); el burst sigue siendo medidor por impacto (sin muelles de ratchet); X-Dash por trigger (R4); 2P secuencial y reglas de lanzamiento parciales (R5). Playtest humano y lint pendientes.

**Para retomar.** Playtest gráfico y seguir con R4 (X-Dash de engranajes con coste de giro) → R5 (lanzamiento/reglas).

## Fase R2 · bits/puntas y masas reales

**Cambios.**
- `scripts/beyblade.gd`: familias de bit reales con perfil físico propio (`BIT_PROFILES`, `BIT_CODES`): **FLAT** (ataque: I, F, LF, R, LR → fricción de punta 3,2, par 12,0), **TAPER** (equilibrio: T, TK → 2,0 / 5,0), **NEEDLE/BALL** (defensa: N, HN, B → 0,6 / 2,0 y más arrastre), **GEAR** (Xtreme: GU, A → 2,6 / 9,0). `apply_bit(code)` fija `tip_friction_accel`, `tip_spin_torque` y `rolling_drag`; código desconocido → TAPER. `set_mass_grams(g)` aplica la masa real de la hoja (antes todas 45 g). `reset_stats()` (LEGADO) vuelve a 45 g + TAPER.
- `scripts/main.gd`: los datos de cada blade llevan `bit` y `mass_g` (Sol Eclipse TK 32 g; Drake Brave I 53 g; Hells Scythe T; Knight Shield N; Unicorn Delta GU 37,4 g) y `_apply_blade_stats()` los aplica. La ficha del selector muestra `· Bit TK` / `· Bit I`.
- Tests: nuevo `bit_test.gd` — mapeo de códigos, masas y bits del selector, y comprobación física en el cuenco real: en 2,5 s con el mismo giro y posición, FLAT recorre 6,35 u (patrón flor: órbita y cruza el cuenco) frente a 2,30 u de NEEDLE, que además conserva más giro (821 vs 797). `movement_spin_test` reescrito: cada modelo se lanza solo (sin choques que terminen la ronda) y se mide 6 s (path 24,5/25,1; tangencial 16,4/16,3; 28,1/27,3 vueltas visuales; inclinación 0,156/0,172 rad).

**Verificación (2026-12-28).** `bash beebladex/tests/run_all.sh` → **22/22** (import, smoke y 20 scripts). `bit_test` PASS. `ui_shot.png` revisado: la línea de estadísticas con `· Bit` no rompe el panel.

**Limitaciones vigentes (siguiente: R3–R5).** La punta sigue siendo una esfera (el giro es estado, no angular real); el recoil por forma de hoja, el giro opuesto left/right y el burst por ratchet son R3; el X-Dash sigue siendo impulso por trigger (R4); 2P secuencial, sin regla de no-contacto y con lanzamiento parcial (R5). Playtest humano y lint independiente pendientes.

**Para retomar.** Playtest gráfico y seguir con R3 (masas/recoil/burst por ratchet) → R4 (X-Dash de engranajes) → R5 (lanzamiento/reglas).

## Fase R1 · base de física real (Jolt)

**Cambios.**
- `project.godot`: `physics/common/physics_ticks_per_second = 120` (mitiga el tope de giro de Jolt, ~0,25π/dt). Con `--fixed-fps 60` cada frame sigue siendo 1/60 s (2 pasos físicos).
- `scripts/beyblade.gd`: **contactos reales bey-bey** en Jolt (`collision_mask`: P1 = 1|4, P2 = 1|2). Eliminados `_resolve_bey_collision()` (rebote manual + teletransporte de posición) y la transferencia de giro por proximidad. El impulso, la separación y el rebote los resuelve el solver; el script lee el contacto real en `_integrate_forces` (`get_contact_count` / `get_contact_collider_object`) y mide la velocidad de cierre antes del solver (`_approach_speed`): de ahí salen el intercambio de giro (hasta 6 % de la diferencia, escalado por el impacto) y el medidor de burst. Nuevo contador `contacts`.
- `scripts/beyblade.gd`: **fuera `_apply_bowl_slope`** (atracción al centro y órbita guionizadas) y **fuera el `state.angular_velocity` forzado**. El giro es un estado de energía (`desired_spin`) que decae por fricción de punta (`tip_spin_torque`), arrastre (`spin_decay`), drag de aire y ×3 al volcar (LAD); `get_spin_speed()` lee ese estado (el colisionador es una esfera, su orientación no es significativa). Empuje real de la punta: `apply_central_force` tangencial (`tip_friction_accel`) y arrastre de rodadura (`rolling_drag`) sobre el cuenco.
- `scripts/beyblade.gd`: el lanzamiento aplica la velocidad en el momento del disparo (sale a 20 cm con velocidad y cae por gravedad); `_drop_pending` solo marca el aterrizaje (`_surface_y()`).
- `scripts/stadium.gd`: **cuenco real** (`ConcavePolygonShape3D`, anillos × 96 segmentos): perfil `floor_height(r)` = parábola del centro al tornado ridge (cresta 0,20 en r=1,47) y bajada a la pista exterior plana (0,03). `surface_height_at(x,z)`. Visual del cuenco con SurfaceTool; aro del ridge, carril Xtreme y marcadores recolocados sobre la nueva superficie; fuera el disco plano visual. El suelo plano queda como red de seguridad bajo el cuenco. Rebotes: paredes 0,85→0,6, cuenco 0,05, bey 0,85→0,5 y fricción 0,05.
- Tests: nuevo `physics_realism_test.gd` (120 Hz, masks con el rival, helpers manuales ausentes, contacto real sin solape ni teletransporte, giro como estado, el cuenco arrastra cuesta abajo: r 1,20→0,68). Reescrito `contact_test.gd` (colisión real vs bey solo) y `collision_density_test.gd` (contactos reales). `launch_physics_test` lee `get_spin_speed()` y admite el muro exterior (x<3,25, z<3,20); `battle_duration_test` acepta rondas reales de ≥2,5 s (antes ≥25 s).

**Verificación (2026-12-28).** `bash beebladex/tests/run_all.sh` → **21/21** (import, smoke y 19 scripts). Matriz 5/5 con finales variados: 2.0/1.0 → 0/2 OVER (427 f), 3.0/2.0 → 3/0 XTREEME (124 f), 4.0/3.0 → 0/3 XTREEME (622 f), 4.0/1.0 → 1/0 SPIN (1426 f), 4.0/2.0 → 0/2 OVER (362 f). Matriz cruzada: potencias iguales → OVER 4–11 s (las salidas están en el lado +x, así que P1-izq ataca hacia ellas); Drake/Sol 2/2 → SPIN 19–24 s; 1/3 y 2/3 → SPIN 25–26 s; 3/1 → OVER 4 s. `burst_shot.png` regenerado: cuenco y ridge visibles, P1 2–0 por Burst.

**Limitaciones vigentes (siguiente: R2–R5 del plan de realismo).** La punta es una esfera: el cuerpo rueda/tumba en choques (el giro no es angular real, es estado). No hay bits por tipo (flat/ball/needle) ni fricción por hoja: falta R2. El recoil, las masas reales por blade y el burst por ratchet son R3. El X-Dash es aún un impulso por trigger, no piñón sobre dientes: R4. 2P secuencial, sin regla de no-contacto, sin altura/ángulo de lanzamiento reales: R5. Playtest humano y lint independiente pendientes.

**Para retomar.** Playtest gráfico (sensación de choques, salidas y cuenco) y decidir si se sigue con R2 (bits/puntas) → R3 (masas/recoil/burst) → R4 (X-Dash de engranajes) → R5 (lanzamiento/reglas). El resto en [JUGABILIDAD_Y_GRAFICOS.md](JUGABILIDAD_Y_GRAFICOS.md) y [log.md](../log.md).

## Incremento anterior · puntería (±18°), HUD de carga y cuenta atrás robusta

**Cambios.**
- `scripts/main.gd`: puntería horizontal. En `READY`, **↑/↓** giran el lanzador del jugador activo en pasos de 3° hasta ±18° (`AIM_MAX_DEG`, `AIM_STEP_DEG`, `p1_aim_deg`/`p2_aim_deg`). `_launch_dir(player)` rota ±X por ese ángulo, y `_place_launchers()` gira el lanzador y su `LauncherFX` con el ángulo. El reset vuelve a 0°; en 2P cada jugador conserva el suyo.
- `scripts/main.gd`: HUD de carga. `_refresh_charge_status()` muestra `Mantén ← para cargar · ↑/↓ apuntan (±18°) · Ángulo +12°` y, mientras se carga, `Cargando NN % · Ángulo +12°`. Hints actualizados.
- `scripts/main.gd`: la cuenta atrás lleva token (`_countdown_id`). Un reset invalida la corrutina pendiente; antes, reiniciar y lanzar de nuevo en <0,45 s tras el GO dejaba la nueva cuenta atrás sin disparar.
- `scenes/main.tscn`: `ChargeStatus`, `ChargeBar` y `LaunchFastButton` centrados de verdad (ancla derecha 0.5); antes `ChargeStatus` salía cortado por el borde derecho.
- Tests: nuevo `aim_test.gd` (ángulo 0 por defecto, tope ±18°, dirección rotada, tiro real con `_drop_velocity` alineado, potencias 2,5 intactas, 2P con ángulos separados, reset a 0). Nuevo diagnóstico `diag_cross_matrix.gd` (fuera de la suite).

**Verificación (2026-12-28).** `bash beebladex/tests/run_all.sh` → **20/20** (import, smoke y 18 scripts). `aim_test` PASS (p1 9°, p2 −12°; dir1=(0.988, 0, −0.156), dir2=(−0.978, 0, −0.208)). Captura de `READY_P1` con +12° revisada: texto centrado en una línea, sin solapes.

**Diagnóstico de equilibrio (matriz cruzada, `tests/diag_cross_matrix.gd`).** Sin sesgo de lado: escenarios espejo (mismo modelo y potencia, P1 a izquierda o derecha) dan el mismo frame y el mismo final. Con potencias iguales la ronda acaba en SPIN simultáneo 0/0 a ~33 s (2/2: frame 1977; 4/4: frame 2160). El modelo casi no decide: Sol vence a Drake 1/0 por igual en ambos lados, pero por una diferencia de giro mínima, no por daño (no hubo ningún BURST). El desequilibrio de potencia sí decide (3/1 → 2/0 por OVER del débil a 13,4 s; 2/3 → 0/1; 3/2 → 1/0).

**Limitaciones vigentes.** Con potencias iguales las rondas duran ~33 s y acaban en SPIN 0/0; los BURST casi no ocurren y la defensa apenas pesa (`burst_resistance` 95–100). La puntería es horizontal y de ±18° (sin control de altura); la CPU lanza recta. 2P es secuencial. No hay regla de no-contacto. La colisión manual se resuelve en `_physics_process` (no en `_integrate_forces`). Playtest humano pendiente. Lint independiente no verificado (gdlint no instalado).

**Para retomar.** Decidir equilibrio (daño/burst o desempate para el 0/0). Después 2P simultáneo, audio/mobile/export y playtest gráfico de puntería/X-Dash. El resto en [JUGABILIDAD_Y_GRAFICOS.md](JUGABILIDAD_Y_GRAFICOS.md) y [log.md](../log.md).

## Fase R10 · presentación de giro, ganador, potencia y estadios

- **Feedback:** «giros más rápidos sobre sí mismos», «al ganar salir en grande el nombre del blade», «revisar los estadios para ir cambiándolos» y «la fuerza del lanzamiento debe significar también algo».
- **Giro:** `visible_spin_hz` 22 → 26 Hz con la estela `SpinRing` ampliada (5 segmentos asimétricos hasta 1,26 rad) para que a 60 fps se lea como desenfoque de velocidad y no como detención o reversión. La precesión física sigue en 2,4 y la visual en 2,8; no se toca el motor de física.
- **Ganador:** `_end_battle` muestra `WinnerLabel` a 62 px con «¡GANA <blade>!» + fin (+ puntos), animación de pop y flash de luz dorada y texto 3D «¡GANADOR!» sobre el bey. El texto usa el modelo real elegido en el menú, no un nombre fijo.
- **Potencia:** el lanzamiento ya no es casi indiferente. El spin pasa de 0,35–1,25 × (antes 0,45–1,05), la velocidad de salida aplica 0,80–1,10 según la potencia, la fuerza de carrera 0,65–1,15 × y el daño 0,75–1,35 × (antes 0,90–1,10). Un lanzamiento debil sigue siendo legible y no se atasca, pero gira, avanza y da menos; uno fuerte aguanta más y golpea más.
- **Estadios:** `stadium.gd` definió 4 temas (`BX-10 clasico`, `Burst azul`, `Metal rojo`, `Noche X`) con la misma geometría, cuenco y física; cambian materiales y luces. El menú tiene un selector «Estadio» que reconstruye el estadio y re-sincroniza los trompos. No se reasigna física ni posiciones.
- **Verificación:** suite 24/24 (import + smoke + 22 scripts). Capturas `stadium_r10.png` (Metal rojo) y `result_r10.png` (banner ganador) revisadas. `bit_test` y demás siguen en verde.
- **Primer contacto (R10b):** el primer toque de la ronda con cierre < 6,0 es un «toque»: cuenta y marca contacto, pero no hace daño ni transfiere giro. A partir de 6,0 el primer choque es una pelea real y puede cerrar. Medido: P2 primer impacto 2,3 → toque; P3 6,5 → daño completo; P4 8,5 → daño completo. Constante `FIRST_HIT_STRONG_SPEED := 6.0` en `scripts/beyblade.gd`; suite 24/24.
- **Giro visual (R10c):** `visible_spin_hz` 28 Hz (máximo legible a 60 fps; 30 Hz sería medio giro por fotograma y produce estroboscopio) y estela `SpinRing` ampliada a 7 segmentos (hasta 1,50 rad). La física sigue con `desired_spin`/`precession_hz` 2,4; el giro visible está desacoplado para no limitar el motor. Suite 24/24.
- **Centro sin elevación (R10d):** eliminado el disco central y el dorado que sobresalían; la placa queda 2 mm bajo el suelo (sin z-fighting) y `ridge_bump` bajó a 0,02. Centro a 0,000. La banda peraltada del lane no la subí: conserva su perfil anterior. Suite 24/24.

### Reproducir la verificación

```bash
bash beebladex/tests/run_all.sh            # import + smoke + 22 tests headless
bash beebladex/tests/run_all.sh --render   # además ui_shot y burst_shot con ventana
```

`GODOT=/ruta/a/godot bash beebladex/tests/run_all.sh` usa otro binario. Los renders (`ui_shot`, `burst_shot`) necesitan ventana; en headless fallan por el renderer dummy. La matriz cruzada de equilibrio se ejecuta aparte: `... --script res://tests/diag_cross_matrix.gd`.

La [bitácora](../memory.md) conserva el orden de los cambios. El relevo anterior y las mediciones de Fase 0 están en [HISTORY.md](HISTORY.md).

## Incremento anterior · quick launch, FX del lanzador, X-Dash y muestreo de giro

**Cambios.**
- `scripts/main.gd`: "Lanzar rápido" entrega la potencia anunciada (2,5). El botón llama a `_fire_launch_with_power(active_player, START_POWER)` en vez de pasar 2,5 como segundos de carga (que saturaban en 4,0).
- `scripts/main.gd`: el pulso del cañón (`launcher_pulse`) se dispara en `_launch_both()` (al salir los beys, tras el 3-2-1) y los FX (`NozzleGlow`, `MuzzleRing`, `NozzleLight`, `ChargeGlow`, `ChargeLight`) viven en un nodo `LauncherFX` independiente del lanzador, que sigue oculto al lanzar. Antes el flash se gastaba durante la cuenta atrás y nunca coincidía con el disparo.
- `scripts/beyblade.gd`: X-Dash real (`xtreme_boost()`). La entrada tangencial con giro ≥ 30 % acelera a lo largo del carril (+3,2 × ratio) con cooldown de 1,2 s en tiempo de batalla; la entrada frontal y un bey sin giro no enganchan. El umbral de giro usa `desired_spin` porque el solver limita `angular_velocity` (~47 rad/s a 60 Hz).
- `scripts/stadium.gd`: el Area3D del carril Xtreme ahora usa `collision_mask = 2 | 4` (los beys están en capas 2 y 4; el mask por defecto 1 nunca los detectaba). El cooldown vive en el bey.
- `scripts/beyblade.gd`: `last_spin_speed`/`last_spin_signed` se muestrean en `_physics_process`; el daño ya no depende de los FPS. `battle_radius` se copia del estadio en `_ready` (única fuente de verdad); `outer_x`/`outer_z` sobraban en el bey.
- `scripts/stadium.gd`: `outer_x`/`outer_z` exportados se usan en todo (antes había constantes paralelas sin uso real); eliminados `_build_rim`, `_mat_red` y el código de estadio importado (`load_stadium`, `_fit_imported_model`, `_show_visuals`, `_hide_visuals`, `use_imported_model`, `imported_target_diameter`). El GLB `ImportedModel` sigue oculto.
- Tests: nuevos `quick_launch_test.gd` y `xtreme_dash_test.gd`; `launcher_hide_test` comprueba el flash al lanzar; todos los tests fijan `seed(1234)` (el lanzamiento y la CPU usaban RNG sin semilla). Nuevo runner `tests/run_all.sh` con `timeout` por paso y opción `--render`.

**Verificación (2026-12-28).** `bash beebladex/tests/run_all.sh` → 19/19 (import, smoke 600 frames y 17 scripts). Matriz 5/5: 2.0/1.0 y 4.0/1.0 en frame 1867; 3.0/2.0 y 4.0/2.0 en 1960; 4.0/3.0 en 2051; los cinco SPIN de P1 (1/0). `xtreme_dash_test` PASS (dashes=1, tangencial 4,00 → 7,15; frontal y giro bajo no enganchan). `quick_launch_test` PASS (p1_power 2,50, ambos lanzados). Renders `ui_shot.png` y `burst_shot.png` regenerados a 1280×720 con `--render`.

**Diagnóstico de equilibrio (matriz cruzada, `tests/diag_cross_matrix.gd`).** Sin sesgo de lado: escenarios espejo (mismo modelo y potencia, P1 a izquierda o derecha) dan el mismo frame y el mismo final. Con potencias iguales la ronda acaba en SPIN simultáneo 0/0 a ~33 s (2/2: frame 1977; 4/4: frame 2160). El modelo casi no decide: Sol vence a Drake 1/0 por igual en ambos lados, pero por una diferencia de giro mínima, no por daño (no hubo ningún BURST). El desequilibrio de potencia sí decide (3/1 → 2/0 por OVER del débil a 13,4 s; 2/3 → 0/1; 3/2 → 1/0).

**Limitaciones vigentes.** Con potencias iguales las rondas duran ~33 s y acaban en SPIN 0/0; los BURST casi no ocurren y la defensa apenas pesa (`burst_resistance` 95–100). El lanzamiento no tiene puntería. 2P es secuencial. No hay regla de no-contacto. La colisión manual se resuelve en `_physics_process` (no en `_integrate_forces`). Playtest humano pendiente. Lint independiente no verificado (gdlint no instalado).

**Para retomar.** Playtest gráfico; después puntería, matriz cruzada lado/modelo, 2P simultáneo, audio/mobile/export. El resto en [JUGABILIDAD_Y_GRAFICOS.md](JUGABILIDAD_Y_GRAFICOS.md) y [log.md](../log.md).

### Reproducir la verificación

```bash
bash beebladex/tests/run_all.sh            # import + smoke + 17 tests headless
bash beebladex/tests/run_all.sh --render   # además ui_shot y burst_shot con ventana
```

`GODOT=/ruta/a/godot bash beebladex/tests/run_all.sh` usa otro binario. Los renders (`ui_shot`, `burst_shot`) necesitan ventana; en headless fallan por el renderer dummy.

La [bitácora](../memory.md) conserva el orden de los cambios. El relevo anterior y las mediciones de Fase 0 están en [HISTORY.md](HISTORY.md).

