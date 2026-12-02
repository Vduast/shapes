# SHAPES

Juego educativo 2D para niños desarrollado con **Godot Engine 4.7 (GDScript)**. Un slime con un globo de pensamiento **pide una figura** (círculo, cuadrado, triángulo, estrella o corazón) y, según el nivel, también un **color**. El jugador arrastra la figura hasta el slime; en los niveles avanzados primero tiene que **pintarla con botes de pintura de colores primarios y mezclarlos** (rojo + amarillo = naranja, etc.), y puede **borrar** las figuras que le sobren con un borrador que se arrastra como un bote. Está pensado para niños que aún no leen: el juego va **prácticamente sin texto** (solo el título y los números de nivel; menús, avisos y ayudas son iconos y dibujos) y una mano fantasma enseña cada jugada. Todo el dibujo del juego es **procedural**: salvo el logo de Godot de la pantalla de inicio no hay una sola imagen; cada figura, el slime (**con ojos y boca que cambian de cara según lo que pasa**), los botes, el borrador, los globos, los iconos, el menú y los efectos se dibujan con **shaders** (campos de distancia con signo, SDF) sobre `ColorRect`.

---

## Tabla de contenidos

1. [Descripción general](#descripción-general)
2. [Cómo se juega](#cómo-se-juega)
3. [Tecnología utilizada](#tecnología-utilizada)
4. [Estructura del proyecto](#estructura-del-proyecto)
5. [Configuración del proyecto (project.godot)](#configuración-del-proyecto-projectgodot)
6. [Arquitectura y flujo del juego](#arquitectura-y-flujo-del-juego)
7. [Sistema de colores y niveles (GameData)](#sistema-de-colores-y-niveles-gamedata)
8. [Documentación de scripts y funciones](#documentación-de-scripts-y-funciones)
   - [game_data.gd](#game_datagd)
   - [main.gd](#maingd)
   - [monster.gd](#monstergd)
   - [slime_face.gd](#slime_facegd)
   - [tutorial_ghost.gd](#tutorial_ghostgd)
   - [shape.gd](#shapegd)
   - [shape_tray.gd](#shape_traygd)
   - [paint_bucket.gd](#paint_bucketgd)
   - [color_palette.gd](#color_palettegd)
   - [eraser.gd](#erasergd)
   - [request_bubble.gd](#request_bubblegd)
   - [paint_burst.gd](#paint_burstgd)
   - [paint_drop.gd](#paint_dropgd)
   - [hud.gd](#hudgd)
   - [confirm_dialog.gd](#confirm_dialoggd)
   - [scene_manager.gd](#scene_managergd)
   - [splash.gd](#splashgd)
   - [main_menu.gd](#main_menugd)
   - [menu_slime.gd](#menu_slimegd)
   - [cream_button.gd](#cream_buttongd)
   - [animated_title.gd](#animated_titlegd)
   - [icons.gd](#iconsgd)
   - [screen_fit.gd](#screen_fitgd)
   - [safe_area.gd](#safe_areagd)
   - [background.gd](#backgroundgd)
   - [level_select.gd](#level_selectgd)
   - [save_data.gd](#save_datagd)
   - [sound_manager.gd](#sound_managergd)
9. [Escenas: cómo funciona cada una](#escenas-cómo-funciona-cada-una)
10. [Shaders y efectos visuales](#shaders-y-efectos-visuales)
11. [Técnicas de animación usadas](#técnicas-de-animación-usadas)

---

## Descripción general

SHAPES es un juego de arrastrar y soltar con **catorce niveles** progresivos (formas, colores primarios, mezclas una por una, un nivel de descanso sin pintura, marrón, rachas de color, estrellas y corazones, un nivel relámpago, un "todo junto" y un nivel final sin fin). Arranca con una **pantalla de inicio** (el slime se come el logo de Godot) y sigue un **menú principal** animado. Todas las pantallas viven dentro de una escena raíz persistente (`SceneManager`) que las intercambia con una **transición de iris y una pantalla de carga**, sin pasar nunca por una escena vacía:

- Un **slime** (`Monster`) en el centro de la pantalla muestra en un globo de pensamiento la figura (y el color) que quiere comer. Tiene **cara** (ojos y boca dibujados por shader) que cambia según lo que ocurre: se emociona cuando le acercas una figura, mastica y se pone feliz al comer, festeja al subir de nivel, se entristece si rechaza, se sorprende si lo tocan en el menú y se duerme si pasa mucho rato sin actividad. Parpadea y sigue el ratón con la mirada.
- Una **bandeja** (`ShapeTray`) en la parte inferior ofrece solo las figuras que pide el nivel actual (3 en el nivel 1, las 5 desde el nivel 2 y solo estrella y corazón en el nivel 11): al sacar una, la bandeja repone otra igual. Las figuras de la bandeja **reaccionan al pasar el ratón** (crecen, se menean y se iluminan).
- Una **paleta** (`Palette`) a la derecha con 3 botes de pintura (rojo, amarillo, azul) y un bote blanco con brillos de "Limpiar". Se activa a partir del nivel 3 (y se oculta en el nivel 7, *Descanso*).
- Un **borrador** (`Eraser`) a la izquierda que **se agarra y se arrastra como un bote**: al llevarlo sobre una figura suelta esta se resalta y el borrador "restriega"; al soltarlo la figura desaparece con un puf y el borrador regresa solo a su lugar.
- Un **menú de niveles** (`level_select.tscn`) que se arma solo a partir de `GameData.STAGES` y un **guardado** (`SaveData`) del nivel más alto alcanzado y de los aciertos del nivel en curso: el botón *Jugar* retoma donde te quedaste y los niveles se desbloquean al llegar a ellos.
- **Interfaz sin texto**: botones, avisos y ayudas usan iconos (jugar, niveles, ayuda, salir, sonido, atrás, casa, palomita, tache, basura, candado, estrella…) dibujados por un solo shader (`icon.gdshader`, clase `Icons`).
- **Sonido 100 % procedural** (clase `Sound` + `SoundManager`): efectos y música en bucle generados por código, con soporte para reemplazarlos o ampliarlos con tus propios archivos (el proyecto ya incluye `Menu.ogg` y `Game.ogg`; ver [sound_manager.gd](#sound_managergd)).
- Una **mano fantasma** (`TutorialGhost`) que, al empezar cada nivel, muestra sin palabras cómo cumplir lo que pide el slime (ver [tutorial_ghost.gd](#tutorial_ghostgd)).
- Un **HUD** con una estrella con el número de nivel, una fila de **bolitas** que se llenan con los aciertos, los botones **Menú** (casa, pide confirmación antes de salir) y **Sonido** (bocina) y un letrero grande con el número de cada nivel nuevo.
- **Adaptación a cualquier pantalla** (`ScreenFit`, `SafeArea`, `Background`): la cámara se aleja si la ventana es más chica que 1280×720, el fondo cubre toda el área visible, la paleta y el borrador se pegan a los bordes en pantallas anchas y se respetan las muescas de los celulares.
- Mucho "juice" (sensación de gelatina): resortes que inclinan y estiran las figuras al moverlas, gotas de pintura que escurren, estallidos de chispas y un slime que respira, se agita y se aplasta al comer.

> **Nota de arquitectura:** el proyecto no usa texturas ni sprites (salvo el logo de Godot de la pantalla de inicio). Cada `ColorRect` lleva un `ShaderMaterial` que calcula la forma con matemáticas en el fragmento. Los datos del juego (colores, niveles, peticiones) viven en una clase estática, `GameData`, que no es un nodo ni un autoload: se usa como `GameData.STAGES`, `GameData.mask_to_color(...)`, etc. desde cualquier script. Lo mismo ocurre con `Sound`, `SaveData`, `Icons`, `ScreenFit` y `SafeArea`.

---

## Cómo se juega

| Nivel | Nombre | Qué pide el slime | Paleta | Aciertos para pasar |
|---|---|---|---|---|
| 1 | Formas | Solo la forma (círculo, cuadrado o triángulo), cualquier color | No | 5 |
| 2 | Nuevas formas | Las 5 formas (llegan la estrella y el corazón, que salen más seguido), cualquier color | No | 6 |
| 3 | Colores primarios | Forma (las 5) + color primario (rojo, amarillo o azul); de vez en cuando (20 %) basta la forma | Sí | 7 |
| 4 | Naranja | Forma + naranja (rojo + amarillo), que sale la mitad de las veces; el resto repasa los primarios | Sí | 7 |
| 5 | Verde | Forma + verde (amarillo + azul), con repaso de lo anterior | Sí | 7 |
| 6 | Morado | Forma + morado (azul + rojo), con repaso de lo anterior | Sí | 7 |
| 7 | Descanso | Solo la forma, sin pintura y sin tutorial: un respiro rápido | No | 5 |
| 8 | Solo Mezclas | Forma + naranja, verde o morado (70 % de las veces); el resto, primarios | Sí | 7 |
| 9 | Marrón | Forma + marrón (los tres primarios) en el 40 %; el resto repasa todos los colores | Sí | 6 |
| 10 | Racha de color | Forma + color; el 60 % de las veces repite el color anterior con otra forma (un mismo bote sirve para varias figuras seguidas). Sin tutorial | Sí | 8 |
| 11 | Estrellas y corazones | Solo estrella o corazón, en cualquiera de los 7 colores | Sí | 7 |
| 12 | Relámpago | Las 5 formas + primarios y mezclas; casi la mitad de las peticiones (45 %) piden solo la forma. Sin tutorial | Sí | 8 |
| 13 | ¡Todo junto! | Las 5 formas + los 7 colores (con marrón), con rachas ocasionales | Sí | 10 |
| 14 | Maestro de colores | Igual que el 13, sin fin | Sí | ∞ (las bolitas del HUD se llenan y reinician cada 7 aciertos) |

Los porcentajes salen de los campos opcionales de cada nivel (`focus_*`, `any_chance`, `keep_color_chance`); ver [Sistema de colores y niveles](#sistema-de-colores-y-niveles-gamedata).

1. Mira lo que pide el globo del slime y toma la figura de la bandeja (se ilumina y se menea al pasar el ratón por encima; el cursor cambia a manita).
2. Si pide un color: arrastra un **bote de pintura** sobre una figura suelta para pintarla (los colores se **mezclan**). El bote regresa solo a su lugar.
3. Arrastra la figura hasta el slime y suéltala encima. Si coincide, se la come y cambia de color; si no, la rechaza y la figura sale despedida.
4. Para borrar una figura o repintarla desde cero: arrastra el **borrador** (a la izquierda) sobre ella y suéltalo, o usa el bote **Limpiar** (blanco con brillos; vuelve la figura a blanco).
5. Las figuras sueltas desaparecen solas tras 45 s sin tocarlas (parpadean durante los últimos 6 s).
6. **Tutorial fantasma:** al empezar cada nivel (excepto los niveles 7, 10 y 12, que lo desactivan) aparece una mano translúcida que repite 3 veces la jugada: toma la figura que pide el slime de la bandeja, la lleva a una "mesa" en el centro, la **pinta** arrastrando sobre ella los botes que hagan falta (la figura fantasma cambia de color, así se ve cómo se mezcla) y se la lleva al slime; una guía de puntitos marca el camino. Desaparece con el primer clic del jugador y vuelve a salir como ayuda si pasan 10 s sin hacer clic.
7. **Niveles y progreso:** el juego guarda el nivel más alto que alcanzas y los aciertos del nivel en curso. En el menú, **Jugar** (el triángulo verde) retoma ahí y **Niveles** abre una cuadrícula con una tarjeta por nivel: los ya superados llevan una ★, el actual brilla y los demás aparecen con un candado. Los niveles nuevos que añadas a `GameData` aparecen solos. El botón de la basura (con confirmación) borra el progreso y vuelve a empezar.
8. Para volver al menú, pulsa el botón **Menú** (la casa, arriba a la izquierda bajo el marcador) o **Esc**: aparece una ventana de confirmación con una casa grande, una **palomita** (salir) y un **tache** (seguir jugando). Esc, el tache o un clic fuera de la ventana cancelan. El progreso ya está guardado, así que al volver *Jugar* retoma en el nivel alcanzado.
9. El botón de la **bocina** (junto al de Menú y en el menú principal) silencia o reactiva el sonido y la vibración.
10. La pantalla de inicio se salta con un toque, clic o tecla.

---

## Tecnología utilizada

| Componente | Detalle |
|---|---|
| Motor | Godot Engine 4.7 (renderer Forward+) |
| Lenguaje | GDScript |
| Dibujo | Shaders `canvas_item` sobre `ColorRect` (SDF analíticos: sin texturas ni sprites), incluidos la cara del slime y todos los iconos de los menús. La única imagen es `art/godot_logo.svg` de la pantalla de inicio |
| Interacción | `Area2D` con `input_pickable` para agarrar figuras, botes y borrador; el soltado de una figura sobre el slime se calcula por distancia (grupo `drop_target`); `get_overlapping_areas()` para el resaltado de los botes y del borrador |
| Animación | `Tween` + resortes subamortiguados calculados a mano en `_process` |
| Cambio de pantallas | `SceneManager` (escena raíz `app.tscn`): instancia la pantalla nueva y quita la vieja dentro del mismo árbol, con transición de iris y pantalla de carga (carga en un hilo con `ResourceLoader.load_threaded_*`) |
| Pantallas | `ScreenFit` (cámara con zoom ≤ 1), `Background` (fondo que cubre todo el área visible) y `SafeArea` (muescas y esquinas de celulares) |
| Plugins de editor | `script-ide` (solo editor, no forma parte del juego) |
| Alcance | Sin red y sin autoloads. El sonido es procedural, con música propia opcional (`audio/music/Menu.ogg` y `Game.ogg`) |
| Exportación | `export_presets.cfg` con un preset **Android** (APK arm64-v8a, `all_resources`, modo inmersivo activado, vibración) |

---

## Estructura del proyecto

```
shapes/
├── scenes/                  # Escenas (.tscn)
│   ├── app.tscn             #   Escena raíz y de arranque (SceneManager): contiene la pantalla activa
│   ├── splash.tscn          #   Pantalla de inicio (la primera que muestra SceneManager): logo de Godot + slime
│   ├── main_menu.tscn       #   Menú principal
│   ├── level_select.tscn    #   Menú de niveles (tarjetas creadas desde GameData.STAGES)
│   ├── menu_slime.tscn      #   Slime del menú y de la pantalla de inicio (cambia de color, te mira, reacciona)
│   ├── cream_button.tscn    #   Botón crema reutilizable (texto o icono; menú, HUD y diálogo)
│   ├── confirm_dialog.tscn  #   Ventana de confirmación con iconos (casa / apagado / basura + palomita y tache)
│   ├── tutorial_ghost.tscn  #   Mano fantasma del tutorial (figura y bote fantasma incluidos)
│   ├── main.tscn            #   Escena del juego: ensambla todo
│   ├── background.tscn      #   Fondo animado (ColorRect + shader)
│   ├── monster.tscn         #   Slime que pide y come figuras
│   ├── request_bubble.tscn  #   Globo de pensamiento con la figura pedida
│   ├── shape.tscn           #   Figura arrastrable (plantilla de la bandeja y figuras sueltas)
│   ├── shape_tray.tscn      #   Bandeja que ofrece y repone las figuras del nivel
│   ├── color_palette.tscn   #   Tabla de pintor con los 4 botes
│   ├── paint_bucket.tscn    #   Bote de pintura individual
│   ├── eraser.tscn          #   Borrador arrastrable
│   ├── hud.tscn             #   Interfaz (marcador, botones Menú y Sonido, diálogo)
│   ├── paint_burst.tscn     #   Efecto: anillo + chispas
│   └── paint_drop.tscn      #   Efecto: gota de pintura
├── scripts/                 # Lógica en GDScript (29 archivos): un .gd por escena + clases auxiliares
│                            #   (game_data, slime_face, save_data, sound, sound_manager, scene_manager, icons, screen_fit, safe_area)
├── shaders/                 # 16 shaders .gdshader (todo el arte del juego)
├── art/                     # godot_logo.svg (solo lo usa la pantalla de inicio)
├── audio/                   # (opcional) tus propios sonidos y música; ver audio/README.md
│   └── music/               #   Menu.ogg y Game.ogg: música propia que reemplaza a la procedural
├── addons/script-ide/       # Plugin de editor (no afecta al juego)
├── fonts/                   # Tipografía BadComic (Regular e Italic) usada en botones, menús y diálogos
├── export_presets.cfg       # Preset de exportación a Android
├── icon.svg / Shapesicon.svg  # Iconos del proyecto
└── project.godot            # Configuración del proyecto
```

> Los archivos `*.uid` que acompañan a scripts y shaders los genera Godot 4.4+ para rastrear recursos; no se editan a mano. La carpeta `.godot/` es caché del editor (ya está en `.gitignore`) y no debe subirse al repositorio.
>
> Los `main.tscn*.tmp` y `main_menu.tscn*.tmp` que aparecen en `scenes/` son temporales que Godot deja al guardar; no forman parte del juego y pueden borrarse. Lo mismo vale para la captura de pantalla `Captura de pantalla 2026-10-27 124031.png` de la raíz y la copia de `Shapesicon.svg` en `scripts/`: ningún script ni escena las usa.

---

## Configuración del proyecto (project.godot)

| Parámetro | Valor |
|---|---|
| Nombre de la aplicación | `Shapes` |
| Escena principal | `res://scenes/app.tscn` (`SceneManager`; es la única escena que el motor carga y nunca se descarga). Muestra primero `splash.tscn`; de ahí pasa a `main_menu.tscn`, y **Jugar** / **Niveles** piden `main.tscn` / `level_select.tscn` al `SceneManager`, con transición |
| Pantalla de arranque del motor | `boot_splash/bg_color` negro y `boot_splash/show_image = false` (el motor no muestra imagen; la pantalla de inicio propia es `splash.tscn`) |
| Guardado | `user://shapes_save.cfg` (ConfigFile) |
| Botón Atrás (Android) | `application/config/quit_on_go_back = false`: el juego lo atiende él (`NOTIFICATION_WM_GO_BACK_REQUEST`) en el juego, el menú y el menú de niveles |
| Permisos de Android | `permissions/vibrate = true` en `export_presets.cfg` (necesario para la vibración) |
| Versión de Godot | `4.7` (Forward Plus) |
| Resolución base | `1280 x 720` |
| Modo de estiramiento | `canvas_items`, aspecto `expand` (la interfaz se escala con la ventana y, si es más ancha o más alta que 16:9, muestra espacio extra en vez de barras negras; `ScreenFit` aleja la cámara si la ventana es más chica que la resolución base) |
| Orientación (Android) | `window/handheld/orientation = 4` (horizontal por sensor: se puede girar a cualquiera de los dos lados horizontales) |
| Compresión de texturas | `textures/vram_compression/import_etc2_astc = true` (importa texturas en ETC2/ASTC para Android) |
| Plugin de editor habilitado | `script-ide` |
| Motor de física 3D | `Jolt Physics` (no se usa: el juego es 2D) |
| Driver de renderizado (Windows) | `d3d12` |
| Color de limpieza | `rendering/environment/defaults/default_clear_color` = morado oscuro del juego (`0.10, 0.08, 0.20`), el mismo `COVER_COLOR` del `SceneManager`. Si algún frame no dibuja nada, se ve este color y **no** el gris por defecto de Godot |

El proyecto **no define autoloads, grupos globales ni acciones de entrada propias** (el `SceneManager` es la escena principal, no un autoload). El sonido se usa a través de la clase estática `Sound` (`scripts/sound.gd`), que crea sola el nodo `SoundManager` y los buses de audio `Music` y `SFX` en tiempo de ejecución. El input del juego es de ratón (o toque) y se procesa dentro de cada `Area2D`; la única tecla usada es `ui_cancel` (Esc), una acción que Godot ya trae: en el juego pide volver al menú, en el menú cierra "Cómo jugar" o pide confirmar la salida, en el menú de niveles vuelve al menú y en el diálogo de confirmación cancela. En la pantalla de inicio, cualquier tecla, clic o toque la salta.

---

## Arquitectura y flujo del juego

### Cambio de escenas (SceneManager)

El juego no usa `get_tree().change_scene_to_file()`: ese método destruye la escena actual y monta la siguiente, y entre una y otra el árbol queda sin escena. En su lugar la escena principal es `app.tscn`, un `Node` con el script `scene_manager.gd` (`SceneManager`) que **nunca se descarga**:

```
App (Node, scene_manager.gd)        escena principal del proyecto
├── Content (Node)                  aquí vive UNA pantalla a la vez: Splash, MainMenu, LevelSelect o Main
│   └── <pantalla activa>
└── CanvasLayer (capa 100)          creado por código; por encima de todo
    ├── ColorRect (iris)            transition.gdshader: círculo que se cierra y se abre
    ├── ColorRect (fondo sólido)    color del juego, opaco; visible solo mientras dura la carga
    └── Control (pantalla de carga) slime que rebota + bolitas de progreso (progress_dots.gdshader)
```

Cada pantalla pide el cambio con `SceneManager.change_scene(ruta, min_loading)` y el administrador hace, en orden:

1. **Cierra el iris** (0.38 s) y bloquea el input del viewport (`set_disable_input`), para que no se pulse nada en la pantalla que sale. Antes de animarlo se le pasa al shader el tamaño real de la pantalla (`_prepare_iris`).
2. **Pantalla de carga**: al terminar de cerrarse el iris se enciende un **fondo sólido** del color del juego y encima aparece el slime rebotando (al instante, sin fundido) y las bolitas.
3. **Se quita la escena vieja** del árbol (`remove_child`): deja de procesarse y de dibujarse, así que el celular dedica todo al hilo de carga. Se guarda aparte por si la nueva falla. La escena nueva se carga en un hilo y las bolitas se llenan con el progreso real de `ResourceLoader.load_threaded_get_status()` (sin pasarse del tiempo mínimo `min_loading`, para que no parpadee si la escena carga al instante).
4. **Instancia la nueva y borra la vieja**: se instancia la escena, se hace `queue_free()` de la vieja y se agrega la nueva a `Content`. Si la nueva no se pudo cargar, se vuelve a poner la anterior (error en consola) en vez de dejar la pantalla vacía.
5. **Calentamiento y apertura**: la escena nueva dibuja `WARMUP_FRAMES` (4) frames tapada (cámara, fondo y el primer dibujo de sus shaders, que en celular es lo que más tarda). Entonces se quita el fondo sólido, se **abre el iris** (0.45 s) y se devuelve el input.

Notas:
- Como la escena activa ya no es `get_tree().current_scene` (ese es `App`), el código que necesita "la escena actual" usa `SceneManager.current` (p. ej. `PaintBucket._spawn_drop`).
- Si una escena se ejecuta sola desde el editor (F6) no existe `SceneManager`: `change_scene()` cae a `get_tree().change_scene_to_file()` y todo sigue funcionando (sin transición).
- **Al cerrar el juego** (*Salir* del menú, Esc o botón Atrás de Android → palomita) se usa `SceneManager.quit_game()`: el mismo iris y la pantalla de carga se convierten en una despedida con el slime, en vez de cerrar de golpe.
- **Android (pasar a `Main`):** `main.tscn` es la escena más pesada (monstruo, paleta, bandeja, borrador, HUD, tutorial, varios shaders grandes). Instanciarla y dibujarla por primera vez bloquea el hilo principal, y la escena vieja seguía dibujándose debajo mientras tanto. Ahora la vieja se quita antes de cargar, hay un frame limpio antes y después de la carga, y el primer dibujo de `Main` ocurre durante los frames de calentamiento, tapado.
- **Por qué había un fondo gris:** el gris es el color de limpieza por defecto de Godot y se ve cuando un frame no dibuja nada. Para que no pase, hay tres capas de protección: el fondo sólido de la pantalla de carga (no depende del shader del iris), el color de limpieza del motor cambiado al morado del juego (`RenderingServer.set_default_clear_color` en `_ready` y el ajuste del proyecto) y el tamaño del iris actualizado justo antes de cada uso.
- Quien llama a `change_scene()` no debe esperar nada: el administrador ignora peticiones nuevas mientras hay una transición en curso (`SceneManager.is_changing()`).

### Árbol de la escena principal

```
Main (Node2D, main.gd)
├── Background          (ColorRect + background.gdshader + background.gd)
├── Monster             (Area2D, monster.gd)        pos (610, 229)
│   ├── Collision       (círculo r=140)
│   ├── Body            (ColorRect 340×340 + monster.gdshader)
│   ├── AbsorbPoint     (Marker2D en (0, 20))
│   └── RequestBubble   (Node2D, request_bubble.gd) pos (-205, -57)
├── Palette             (Node2D, color_palette.gd)  pos (1150, 136)
│   ├── Board           (tabla de madera, palette_board.gdshader)
│   └── Red / Yellow / Blue / Clean   (instancias de PaintBucket, cada 130 px hacia abajo)
├── ShapeTray           (Node2D, shape_tray.gd)     pos (640, 620)
│   └── Board           (tablero, tray.gdshader)
├── Eraser              (Area2D, eraser.gd)         pos (93, 287)  arrastrable
├── TutorialGhost       (Node2D, tutorial_ghost.gd, z_index 30)  oculto hasta que Main lo lanza
├── HUD                 (CanvasLayer, hud.gd)
│   ├── ScoreLabel / HintLabel (oculto) / MenuButton (CreamButton con icono de casa)
│   ├── (por código) estrella del marcador, bolitas de progreso, botón de sonido y letrero de nivel
│   └── ConfirmDialog   (Control, confirm_dialog.gd)  oculto hasta pedir salir
└── Camera2D                                        pos (643, 360), zoom ajustado por ScreenFit
```

### Ciclo de una jugada

0. El motor carga `app.tscn` (`SceneManager`), que instancia `splash.tscn` (`Splash`): aparece el logo de Godot, el slime se lo come y salta de felicidad; cualquier clic, toque o tecla la salta. Luego `Splash` pide el menú a `SceneManager.change_scene()` y la transición (iris + pantalla de carga) cambia la pantalla. Desde el menú, **Jugar** (`MainMenu._on_play`) deja en `SaveData.pending_stage` el nivel más alto alcanzado, desliza el panel, hace que el slime reaccione y pide `main.tscn`. **Niveles** pide `level_select.tscn`, donde elegir una tarjeta deja ese nivel en `pending_stage` y también pide `main.tscn`.
1. `Main._ready()` toma el nivel de partida de `SaveData.pending_stage` (o del export `start_stage` si no hay), recupera los aciertos guardados de ese nivel, arranca la música `game`, activa el orden de picking del viewport, conecta `Monster.food_accepted` y `Monster.request_changed`, acomoda la pantalla (`_fit_to_screen`) y aplica el nivel inicial (incluida la bandeja, con `tray.set_allowed_shapes()`).
2. El `Monster` elige una petición al azar con `GameData.random_request()` y la muestra en su `RequestBubble`.
3. Al pasar el ratón sobre una plantilla de la bandeja, esta reacciona (hover). El jugador la saca: al moverla más de 8 px deja de ser plantilla y emite `left_tray`; la `ShapeTray` crea una nueva del mismo tipo.
4. (Niveles 3+) El jugador arrastra un `PaintBucket` sobre la figura. Al soltarlo, el bote llama a `shape.paint(mask)`: el color se **mezcla con OR de bits** y se anima una onda de color. El bote **Limpiar** (`mask = 0`) deja la figura en blanco.
5. Al soltar la figura, `Shape._end_drag()` la coloca bajo el dedo/cursor y busca, **por distancia**, qué destino del grupo `drop_target` tiene debajo (`Shape._drop_targets()`). Hoy el único destino es el slime: `Monster.try_eat(shape)`.
6. Si el slime la acepta: se la come (mastica y se pone feliz), cambia de color, emite `food_accepted` y `Main` suma progreso y lo guarda (`SaveData.save_progress`). Si el progreso alcanza la meta del nivel, sube de nivel (se guarda con `SaveData.unlock_stage`, letrero con el número, confeti, paleta con animación y el slime festeja con `celebrate()`). Si la rechaza, pone cara triste.
7. Al terminar de comer, el slime pide otra cosa distinta de la anterior (y mira de reojo hacia su globo). Si el nivel acaba de empezar y tiene tutorial, `Main` espera 0.8 s (1.6 s tras subir de nivel) y lanza `ghost.play(...)` con esa petición.
8. El tutorial se corta con el primer clic del jugador o cuando el slime come; si pasan 10 s sin clics, `Main` lo repite como ayuda.
9. Para borrar una figura suelta, el jugador agarra el `Eraser` y lo suelta sobre ella: `Eraser._end_drag()` busca la figura pintable más cercana (a menos de 95 px) y le llama `vanish()`; después el borrador regresa a su lugar.
10. En cualquier momento, **Esc** o el botón **Menú** llaman a `HUD.request_exit()`, que abre el diálogo de confirmación; solo si se pulsa la **palomita** se cambia a `main_menu.tscn`.

### Comunicación entre escenas

Las escenas se hablan por **señales hacia arriba** y **llamadas a métodos hacia abajo**. Además, para no acoplar clases, se usa *duck typing*: cada objeto pregunta `has_method("...")` sobre lo que tiene encima en lugar de comprobar su tipo.

| Quién pregunta | Método que busca (`has_method`) | Qué descubre |
|---|---|---|
| `Monster._process` | `get_eaten` | Hay una figura encima → se emociona (`excite` y cara `EXCITED`) |
| `Eraser._find_target` y `PaintBucket._find_target` | `can_paint` | Figuras sueltas cercanas (imán y resaltado) |
| `Shape._end_drag` | `try_eat` / `erase_shape` | Soltó la figura sobre el slime (`erase_shape` queda soportado por si otro destino lo implementa; el borrador actual no lo usa) |

| Señal | Emisor | Receptor |
|---|---|---|
| `food_accepted(shape_type, mask)` | `Monster` | `Main._on_food_accepted` (avanza progreso y niveles) |
| `food_rejected(shape_type, mask)` | `Monster` | *(nadie conectado; la cara triste la pone el propio `Monster`)* |
| `left_tray(shape)` | `Shape` | `ShapeTray._on_shape_left` (repone la figura, con `bind(type)`) |
| `request_changed(shape_type, mask)` | `Monster` | `Main._on_request_changed` (programa el tutorial del nivel) |
| `finished` | `TutorialGhost` | *(nadie conectado)* |
| `confirmed` / `cancelled` | `ConfirmDialog` | `HUD`, `MainMenu` y `LevelSelect` (`confirmed` → volver al menú, salir o borrar progreso, según quién la abrió; `cancelled` no necesita receptor) |
| `poked` | `MenuSlime` | `MainMenu` (`title.jump`: el título hace su ola de saltos) |
| `pressed` | `CreamButton` | Quien instancia el botón (menús, HUD, diálogo y tarjetas de niveles) |

Entre escenas distintas se comparte estado con **variables estáticas**, sin autoloads: `SaveData.pending_stage` (nivel elegido en el menú) y `SceneManager.current` (la pantalla activa).

### Picking del ratón

`Main._ready()` activa en el viewport `physics_object_picking_sort = true` y `physics_object_picking_first_only = true`: cuando varias `Area2D` pickable se solapan bajo el cursor, **solo la de más arriba** recibe el `_input_event`. Por eso una figura que se arrastra (con `z_index = 10` y movida al final de la lista de hijos) siempre gana sobre el resto, y los botes y el borrador (`z_index = 20` al arrastrarlos) ganan sobre las figuras. El `Monster` tiene `input_pickable = false`: no recibe clics, solo sirve de zona de destino. Las figuras, los botes de pintura y el borrador sí son pickables: son lo que el jugador agarra.

---

## Sistema de colores y niveles (GameData)

Los colores son una **máscara de bits** (rojo = 1, amarillo = 2, azul = 4). Pintar mezcla con OR (`color_mask |= brush_mask`), así las mezclas salen solas:

| Máscara | Binario | Nombre | Color (RGB 0–1) | Cómo se obtiene |
|---|---|---|---|---|
| 0 | `000` | Blanco | (0.93, 0.93, 0.93) | Figura sin pintar o limpiada |
| 1 | `001` | Rojo | (0.90, 0.12, 0.12) | Primario |
| 2 | `010` | Amarillo | (1.00, 0.85, 0.10) | Primario |
| 4 | `100` | Azul | (0.15, 0.30, 0.95) | Primario |
| 3 | `011` | Naranja | (1.00, 0.50, 0.05) | Rojo + Amarillo |
| 6 | `110` | Verde | (0.10, 0.70, 0.25) | Amarillo + Azul |
| 5 | `101` | Morado | (0.58, 0.15, 0.78) | Azul + Rojo |
| 7 | `111` | Marrón | (0.38, 0.24, 0.12) | Los tres primarios |

`ANY_COLOR = -1` es el valor especial de `wanted_mask` que significa "el slime acepta cualquier color; solo importa la forma". El marrón (7) se pide en los niveles 9, 11, 13 y 14.

**Definición de niveles (`STAGES`):**

| Campo | Significado |
|---|---|
| `name` | Nombre del nivel (de referencia: el juego solo muestra el número) |
| `hint` | Pista escrita del nivel (de referencia para quien edita; hoy no se muestra, porque `HUD.set_hint()` no hace nada) |
| `shapes` | Tipos de figura que puede pedir (índices de `ShapeType`: 0 círculo, 1 cuadrado, 2 triángulo, 3 estrella, 4 corazón). **También define qué figuras ofrece la bandeja** en ese nivel |
| `masks` | Colores que puede pedir (vacío = cualquier color) |
| `goal` | Aciertos para pasar al siguiente nivel (`0` = nivel final, infinito; solo el último debe tenerlo) |
| `palette` | Si se muestran los botes de pintura |

**Campos opcionales** (los lee `GameData.random_request()`, para que un nivel sea una mezcla que cambia de petición en petición y no "pinta todo del mismo color"):

| Campo | Significado |
|---|---|
| `tutorial` | `false` desactiva la mano fantasma al empezar el nivel (por defecto está activa). Lo usan los niveles 7, 10 y 12 |
| `focus_shapes` | Formas "protagonistas" del nivel: suben su probabilidad de salir (p. ej. la estrella y el corazón en el nivel 2) |
| `focus_masks` | Colores protagonistas del nivel (p. ej. el naranja en el nivel 4); el resto de `masks` sale como repaso de lo aprendido |
| `focus_weight` | Probabilidad (0 a 1) de que una petición use un protagonista. Por defecto 0.5 |
| `any_chance` | Probabilidad (0 a 1) de una petición "relámpago": solo la forma, el slime acepta cualquier color (incluso sin pintar) |
| `keep_color_chance` | Probabilidad (0 a 1) de **repetir el color de la petición anterior** con otra forma (rachas: un mismo bote sirve para pintar varias figuras seguidas) |

**Cómo se elige una petición** (`GameData.random_request`):
1. **Forma:** con probabilidad `focus_weight` sale una de `focus_shapes`; si no, cualquiera de `shapes`.
2. **Color:** si el nivel no tiene `masks`, es `ANY_COLOR`. Si tiene, primero se prueba la **racha**: si el color anterior está en `masks` (y no era blanco), con probabilidad `keep_color_chance` se repite ese color con otra forma. Si no hay racha, con probabilidad `any_chance` es una petición relámpago (`ANY_COLOR`); si no, con probabilidad `focus_weight` sale un color de `focus_masks` y si no, cualquiera de `masks`.
3. **Sin repetir:** en los primeros 10 intentos (de 16) se exige una forma distinta y un color distinto (salvo en una racha); en los últimos solo que no sea exactamente la misma petición.

**Para añadir un nivel** basta con agregar otro diccionario con los seis campos básicos a `STAGES` antes del último (el que tiene `goal: 0`), más los opcionales que quieras. `Main`, `Monster`, la bandeja, el HUD (bolitas de progreso), el menú de niveles y el guardado (`SaveData`) leen la lista, así que no hay que tocar nada más: el nivel nuevo aparece bloqueado en el menú de niveles hasta que el jugador llegue a él. Ojo: el progreso guardado apunta **por número de nivel**, así que añadir niveles en medio cambia a qué nivel apunta lo ya guardado. En `Main` el export `start_stage` permite empezar directamente en cualquier nivel para probarlo (0 = primero).

---

## Documentación de scripts y funciones

### `game_data.gd`
**Clase:** `GameData` — **Hereda de:** `RefCounted`. Repositorio estático de datos y reglas del juego; no se instancia.

**Enum y constantes**
- `ShapeType { CIRCLE, SQUARE, TRIANGLE, STAR, HEART }` — los 5 tipos de figura (coinciden con el `shape_type` de `shape.gdshader`).
- `RED = 1`, `YELLOW = 2`, `BLUE = 4`, `ANY_COLOR = -1`.
- `COLORS` / `NAMES` — diccionarios `máscara → Color` y `máscara → nombre en español`.
- `STAGES` — array con la configuración de los **14 niveles** (ver tabla de "Cómo se juega" y los campos opcionales de la sección anterior).

| Función | Descripción |
|---|---|
| `mask_to_color(mask)` | Devuelve el `Color` de una máscara; si no existe, el blanco (`COLORS[0]`). |
| `mask_to_name(mask)` | Devuelve el nombre en español de la máscara, o `"?"`. |
| `random_request(stage, last = {})` | Elige una petición `{shape, mask}` al azar según el nivel (con `clampi` sobre el índice) y sus campos opcionales (`focus_*`, `any_chance`, `keep_color_chance`; ver arriba). Hace hasta **16 intentos** para no repetir la petición anterior (`last`); si no lo logra, se queda con la última. |
| `_pick(pool, focus, weight)` | Elige de `pool`; con probabilidad `weight` elige de `focus` (si no está vacío). |

---

### `main.gd`
**Hereda de:** `Node2D` — Director del juego: progreso, niveles y celebración.

**Calidad de vida:** la pantalla no se apaga mientras se juega (`DisplayServer.screen_set_keep_on`), el botón Atrás de Android pide volver al menú, y al continuar un nivel se recuperan sus aciertos guardados.

**Exportados:** `tutorial` (activa o desactiva la mano fantasma) y `start_stage` — nivel con el que empieza (0 = primero, tope `GameData.STAGES.size() - 1`); útil para probar un nivel directamente desde el Inspector.

**Variables:** `stage` (nivel actual), `progress` (aciertos en el nivel). Referencias a `$Monster`, `$Palette`, `$HUD`, `$ShapeTray` y `$TutorialGhost`.

| Función | Descripción |
|---|---|
| `_ready()` | Llama a `randomize()`, activa el orden y el "solo el primero" del picking del viewport, conecta `monster.food_accepted` y `monster.request_changed`, toma el nivel de `SaveData.pending_stage` (o de `start_stage`, limitado con `clampi`), recupera sus aciertos con `SaveData.saved_progress` (si ya había llegado a la meta, empieza de 0), mantiene la pantalla encendida, arranca la música `game`, guarda las posiciones originales de la paleta y el borrador, acomoda la pantalla y aplica el nivel inicial. |
| `_input(event)` | Un clic izquierdo cancela el tutorial que estaba por salir y reinicia el contador de ayuda. |
| `_process(delta)` | Cuenta regresiva del tutorial (`_tutorial_wait`) y, si el jugador lleva `HELP_AFTER` = 10 s sin clics, lo repite como ayuda. No corre con el diálogo de confirmación abierto. |
| `_play_tutorial()` | Llama a `ghost.play(monster.wanted_shape, monster.wanted_mask, tray, palette, absorb_point)`. Si el slime está comiendo o hay un clic presionado, espera 0.4 s. |
| `_on_request_changed(...)` | Con la primera petición de un nivel, programa el tutorial (`TUTORIAL_FIRST_DELAY` 0.8 s / `TUTORIAL_STAGE_DELAY` 1.6 s). |
| `_notification(what)` | Con `NOTIFICATION_WM_GO_BACK_REQUEST` (botón Atrás de Android) llama a `hud.handle_back()`. |
| `_exit_tree()` | Devuelve el comportamiento normal de la pantalla (`screen_set_keep_on(false)`). |
| `_fit_to_screen()` | Al iniciar y cada vez que cambia el tamaño de la ventana: aleja la cámara si hace falta (`ScreenFit.fit_camera`), calcula el espacio extra a lo ancho (`ScreenFit.visible_world`) y pega la paleta a la derecha y el borrador a la izquierda (`Eraser.set_home`), dejando el margen de las muescas (`SafeArea.insets`). |
| `_unhandled_input(event)` | Con `ui_cancel` (Esc) llama a `hud.request_exit()`, que abre la confirmación. Si el diálogo ya está abierto, este Esc nunca llega aquí: el diálogo lo consume antes para cancelar. |
| `_apply_stage(celebrate)` | Configura el nivel actual: detiene la mano, decide si este nivel lleva tutorial (`tutorial` y el campo `"tutorial"` del nivel), `monster.set_stage(stage, not celebrate)`, `palette.set_enabled(cfg.palette, celebrate)`, `tray.set_allowed_shapes(cfg.shapes, celebrate)`, `hud.set_hint(...)` y el progreso. Con `celebrate = true` (cambio de nivel) además llama a `monster.celebrate()` (el slime festeja con la cara grande al terminar de comer), muestra el letrero con el número del nivel sobre una estrella y lanza el confeti. En un cambio de nivel el slime **no** cambia de petición al instante: la nueva llega cuando termina de comer. |
| `_update_hud()` | Envía al HUD nivel, aciertos y meta. |
| `_on_food_accepted(...)` | Detiene el tutorial, suma 1 al progreso y lo guarda (`SaveData.save_progress`). Si la meta es mayor que 0, se alcanzó y no es el último nivel, sube de nivel, reinicia el progreso y desbloquea el nuevo nivel (`SaveData.unlock_stage`); si no, solo actualiza el HUD. |
| `_confetti()` | Instancia 6 `PaintBurst` en círculo (radio 170 px) alrededor del slime, uno por cada color [rojo, amarillo, azul, naranja, verde, morado], con escala 1.3. |

---

### `monster.gd`
**Clase:** `Monster` — **Hereda de:** `Area2D`. El slime: pide, acepta/rechaza figuras y se anima a través de su shader.

**Señales:** `food_accepted(shape_type, mask)`, `food_rejected(shape_type, mask)` y `request_changed(shape_type, mask)` (el slime pidió algo nuevo; la usa `Main` para el tutorial).

**Exportado:** `start_color` (por defecto `Color(0.35, 0.75, 0.85)`) — color inicial del cuerpo.

**Constante:** `SLEEP_AFTER = 14.0` (segundos sin actividad para que le dé sueño).

**Estado:** `wanted_shape`, `wanted_mask`, `stage`; internos `_excite`, `_squish`, `_busy`, `_hovering`, `_cheer`, `_idle_time`, `_last_mouse`, `_current_color`, `_last_request` y `_face` (su `SlimeFace`).

| Función | Descripción |
|---|---|
| `_ready()` | Duplica el material del cuerpo (para que cada slime tenga el suyo), aplica `start_color`, crea su `SlimeFace` con ese material y hace la primera petición. |
| `_process(delta)` | Si no está ocupado, detecta con `get_overlapping_areas()` si hay una figura encima (`has_method("get_eaten")`) y suaviza `_excite` hacia 1 o 0 (`lerp` exponencial, factor 10). Cada frame envía `excite` y `squish` al shader y actualiza la **cara**: la cara de fondo es `EXCITED` con una figura encima, `SLEEPY` tras `SLEEP_AFTER` s sin actividad (ni figuras ni movimiento del ratón) o `IDLE` en los demás casos, y mira hacia el ratón. |
| `set_stage(value, refresh)` | Cambia el nivel; con `refresh = true` pide algo nuevo de inmediato. |
| `is_busy()` | `true` mientras come o rechaza una figura. |
| `get_drop_radius()` | Radio (el de su colisión, 140) dentro del cual acepta figuras; el slime está en el grupo `drop_target`. |
| `celebrate()` | La llama `Main` al subir de nivel: marca `_cheer` para que el bocado actual termine con la cara `CHEER` en vez de `HAPPY`. |
| `new_request()` | Despierta al slime (`_idle_time = 0`), le hace mirar de reojo hacia el globo 1.2 s (`glance`), pide una petición con `GameData.random_request(stage, _last_request)` y la muestra en el globo. Si acepta cualquier color, la figura del globo se dibuja en blanco. |
| `try_eat(shape)` | Punto de entrada que llama la figura al soltarse encima. Si está ocupado devuelve `false`. Compara forma y color (`ANY_COLOR` ignora el color). Acepta (`_accept`) o rechaza (`_reject`) y devuelve el resultado. |
| `_accept(shape)` | Se marca ocupado, ordena a la figura volar al `AbsorbPoint` (`get_eaten`), cambia de color si la figura estaba pintada (una figura blanca no cambia el color del slime), emite `food_accepted` (ahí `Main` puede llamar a `celebrate()`), reproduce la secuencia de cara **masticar (0.45 s) → feliz (1.0 s)** —o **→ festejo (1.7 s)** si subió de nivel— y anima: `_excite` a 1 y bajando en 0.7 s, y `_squish` 1.0 → −0.6 → 0 (aplasta, estira y rebote elástico). Suena `eat` y, 0.42 s después, el jingle `happy` (o `levelup` si subió de nivel). Al final (~0.87 s) llama a `_finish_eating()`. |
| `_finish_eating()` | Libera el estado ocupado y pide una nueva petición (ya con el nivel nuevo, si cambió). |
| `_reject(shape)` | Pone cara **triste** 1.1 s, emite `food_rejected` y suena `reject` y hace un gesto de "no" con `_squish` (0.8 → −0.5 → 0, ~0.46 s) mientras está ocupado. |
| `_change_color(to)` | Interpola el color del cuerpo del color actual al nuevo en 0.5 s con `tween_method`. |
| `_set_body_color(c)` | Escribe el uniform `body_color` del shader. |

---

### `slime_face.gd`
**Clase:** `SlimeFace` — **Hereda de:** `RefCounted`. La **cara** del slime (ojos y boca). El dibujo lo hace `monster.gdshader`; esta clase solo decide qué cara poner y la anima. La comparten `Monster` (juego) y `MenuSlime` (menú): cada uno crea la suya con `SlimeFace.new(material)` (el material ya duplicado) y la actualiza cada frame.

**Estados de ánimo (`Mood`)** — cada uno es un conjunto de valores para los uniforms de cara del shader (`PRESETS`):

| Mood | Cuándo aparece | Cara |
|---|---|---|
| `IDLE` | De fondo, sin nada especial | Ojos ovalados abiertos y boquita sonriente |
| `EXCITED` | Una figura arrastrada encima del slime (juego) o el ratón cerca (menú) | Ojos más grandes y **brillantes**, boca enorme en "D" con lengua, mejillas |
| `EATING` | Los primeros 0.45 s tras aceptar una figura | Ojos felices `^ ^` y boca que **abre y cierra** (mastica) |
| `HAPPY` | Después de masticar (1 s) | Ojos felices, bocota con lengua, mejillas rosadas y destellos |
| `CHEER` | Después de masticar el bocado que sube de nivel (1.7 s) | Boca abierta al máximo, mejillas a tope y **destellos** girando alrededor |
| `SAD` | Al rechazar una figura (1.1 s) | Ojos enormes y llorosos, cejas caídas, boca de puchero y **lágrimas** que caen |
| `SURPRISED` | Al tocar al slime del menú (0.35 s, luego `HAPPY`) | Ojos gigantes y boca en "o" |
| `SLEEPY` | 14 s sin actividad en el juego | Ojos casi cerrados y boquita en "o" |

**API**

| Función | Descripción |
|---|---|
| `_init(material)` | Guarda el `ShaderMaterial` y parte de la cara `IDLE`. |
| `update(delta, base_mood, look_dir)` | Se llama cada frame. Elige la cara (un gesto temporal pisa a `base_mood`), acerca cada parámetro a su objetivo con suavizado exponencial (`RATE = 12`), suaviza la mirada, dispara el **parpadeo** (cada 2–5 s al azar, 0.16 s) y escribe todo en el shader. En `EATING` suma a `mouth_open` un seno rápido (`0.3 · sin(t · 22)`) para masticar. |
| `play(sequence)` | Reproduce gestos en orden, cada uno `[mood, segundos]`; p. ej. `[[EATING, 0.45], [HAPPY, 1.0]]`. Al terminar vuelve a la cara de fondo. Una secuencia nueva reemplaza a la anterior. |
| `glance(dir, seconds)` | Fuerza la mirada hacia `dir` (−1..1) durante unos segundos, sin importar el ratón (el slime mira hacia su globo al pedir). |

**Parámetros del shader que controla** (mismos nombres en `PRESETS` y en `monster.gdshader`): `eye_open`, `eye_happy`, `eye_size`, `shine`, `brow`, `mouth_curve`, `mouth_open`, `mouth_width`, `blush`, `tears` y `sparkle`; además `blink` y `look`, que calcula `update()` aparte.

**Para añadir una cara nueva:** agrega un valor al enum `Mood`, su entrada en `PRESETS` con los once parámetros y úsala con `play()` o como `base_mood`.

---

### `tutorial_ghost.gd`
**Clase:** `TutorialGhost` — **Hereda de:** `Node2D` (`z_index` 30, oculto al inicio). Tutorial visual para niños que aún no leen: una **mano fantasma** demuestra la jugada del nivel. No conoce el juego; `Main` le pasa lo que necesita.

**Señal:** `finished` (terminó o se detuvo). **Exportados:** `loops` (3 repeticiones) y `move_time` (0.85 s por traslado).

**Una vuelta de la demostración** (línea de tiempo de un solo `Tween` con `set_loops`):
1. La mano aparece junto a la figura pedida en la bandeja, se cierra en puño y la agarra (se crea una **figura fantasma** translúcida con el mismo `shape.gdshader`).
2. Si el slime pide **cualquier color**: la lleva directo a su boca. Si pide un **color**: la lleva a una "mesa de trabajo" entre la bandeja y el slime y, por cada color primario de la máscara (rojo 1, amarillo 2, azul 4), va al bote, lo arrastra (un **bote fantasma**) sobre la figura y la pinta: estallido de pintura y la figura cambia de color con la misma onda del juego. Así el naranja se ve como *rojo, luego amarillo*; el marrón, como los tres.
3. Recoge la figura ya pintada y se la lleva al slime, que "se la come" (la figura se encoge y hay un estallido blanco). La mano se desvanece y vuelve a empezar.

Una **guía de puntitos** (`_draw`) marca los caminos y los puntos "corren" hacia el destino.

| Función | Descripción |
|---|---|
| `play(shape_type, mask, tray, palette, target)` | Calcula las posiciones con `tray.slot_position()` y `palette.bucket_position()`, arma la guía y lanza la línea de tiempo. `mask <= 0` = sin pintar. |
| `stop(immediate)` | Detiene todo; con fundido de 0.25 s o de golpe. Emite `finished`. |
| `is_playing()` | `true` mientras la demostración corre. |
| `_input(event)` | Un clic izquierdo del jugador la detiene. |
| `_process(delta)` | Hace que la figura/bote fantasma siga a la mano y que esta se balancee. |
| `_build(...)` | Construye la línea de tiempo (pasos 1 a 3 de arriba). |

**Quién la lanza:** `Main` (ver `_play_tutorial`). Sale al llegar la primera petición de cada nivel, se corta con el primer clic o cuando el slime come, y reaparece como ayuda tras 10 s sin clics. Con `tutorial = false` en `Main` se desactiva por completo, y con `"tutorial": false` en un nivel de `GameData` solo en ese nivel (lo usan *Descanso*, *Racha de color* y *Relámpago*).

---

### `shape.gd`
**Clase:** `Shape` — **Hereda de:** `Area2D`. La figura arrastrable. Es el script más complejo: arrastre, pintura, ciclo de vida, el efecto gelatina y el feedback de hover.

**Señal:** `left_tray(shape)` — se emite cuando una plantilla sale de la bandeja.

**Constantes:** `BURST` (escena del estallido), `WARNING_TIME = 6.0` (segundos de parpadeo antes de desaparecer) y `DROP_RADIUS = 52.0` (radio de la figura para saber si cae sobre el slime; coincide con su colisión).

**Exportados:** `shape_type` (enum: Círculo, Cuadrado, Triángulo, Estrella, Corazón), `lifetime` (45 s; 0 = nunca desaparece) y `jelly` (0 = rígida, 1 = normal, 2 = exagerada).

**Estado:** `color_mask` (0–7), `is_template` (`true` mientras está en la bandeja: no se puede pintar). Internos de arrastre (`_dragging`, `_moved`, `_vanishing`, `_grab_offset`, `_press_mouse`), de gelatina (`_sway`, `_stretch`, `_lift`, `_tremor` con sus velocidades) y de hover (`_hovered`, `_hover`).

**API pública (la usan otras escenas)**

| Función | Descripción |
|---|---|
| `setup(type, mask = 0)` | Fija tipo y color; refresca el visual si el nodo ya está listo (la bandeja la llama antes de añadirla al árbol). |
| `is_dragging()` | `true` si se está arrastrando. |
| `can_paint()` | `true` si no es plantilla y no está desapareciendo (lo consultan el bote de pintura y el borrador). |
| `set_highlight(value)` | Activa el uniform `selected` (contorno blanco) cuando un bote o el borrador está cerca. |
| `paint(brush_mask)` | `0` = limpia a blanco; si no, mezcla con OR. Guarda el color anterior en `old_color`, anima `wave` 0 → 1 en 0.4 s (la onda de color), lanza un `PaintBurst`, y da un "golpe": escala 1.25 y giro aleatorio de ±0.3 rad que se recuperan con `TRANS_BACK` / `TRANS_ELASTIC`. |
| `vanish()` | Desaparece con "puf": estallido del color actual, encoge a 0 y gira 180° en 0.35 s, y se libera. Lo llaman el borrador y el fin de la vida útil. |
| `get_eaten(target)` | Lo llama el slime al aceptarla: vuela hasta `target` mientras se encoge (0.25 s) y se libera. |

**Funciones internas**

| Función | Descripción |
|---|---|
| `_ready()` | Duplica el material, centra el pivote del visual, guarda su posición base y conecta las señales `mouse_entered` / `mouse_exited` del `Area2D`. |
| `_refresh()` | Envía tipo y color al shader (`shape_type`, `fill_color`, `old_color`, `wave = 1`). |
| `_input_event(...)` / `_input(event)` | Pulsar sobre la figura inicia el arrastre; soltar el botón izquierdo en cualquier parte lo termina (por eso va en `_input`, para no perder el "soltar" si el cursor se sale). |
| `_process(delta)` | Actualiza la gelatina. Si se arrastra: tras mover **más de 8 px** deja de ser plantilla y emite `left_tray`; sigue al ratón con retraso suave (`lerp` exponencial, factor 24), limitada a la pantalla menos 50 px de margen. Si está suelta: cuenta `_idle`, parpadea (alpha 0.5–1) los últimos 6 s y llama a `vanish()` al agotarse. |
| `_update_jelly(delta)` | Calcula la velocidad real de la figura y mueve **solo el dibujo** (`visual`) con 3 resortes subamortiguados: inclinación (según velocidad X), estiramiento (horizontal vs. vertical) y "levantada" (crece al agarrarla), más un temblor sinusoidal que se apaga tras soltarla. También gestiona el **hover**: suaviza `_hover` hacia 1 solo si el cursor está encima de una plantilla que no se arrastra (`lerp` exponencial, factor 14), lo envía al shader, sube el objetivo de `_lift` (`0.10 × _hover`), añade un meneo suave (`0.06 · _hover · sin(t)` rad) y eleva el dibujo 8 px (`bob`). Ver [Técnicas de animación](#técnicas-de-animación-usadas). |
| `_on_mouse_entered()` / `_on_mouse_exited()` | Marcan `_hovered`. Al entrar sobre una plantilla (no desapareciendo) el cursor cambia a manita (`CURSOR_POINTING_HAND`); al salir vuelve a flecha. |
| `_exit_tree()` | Si la figura se libera con el cursor encima (por ejemplo al sacarla de la bandeja y desaparecer), restaura el cursor a flecha para que no se quede la manita. |
| `_start_drag()` | Guarda el desplazamiento entre el cursor y el centro, sube `z_index` a 10, da un saltito y se mueve al final de la lista de hijos (se dibuja por encima). |
| `_end_drag()` | Si solo fue un clic (sin mover) no hace nada. Si se movió: golpecito de gelatina, **se coloca justo bajo el dedo/cursor** y revisa los destinos (`_drop_targets()`: nodos del grupo `drop_target` cuya distancia sea menor a `get_drop_radius() + DROP_RADIUS`, del más cercano al más lejano). El primero con `try_eat` (el slime, hoy el único destino) la ofrece; si la rechaza la empuja lejos (`_push_away`); un destino con `erase_shape` la borraría (el borrador actual no lo es: se arrastra él, ver [eraser.gd](#erasergd)). Se hace por distancia y no con `get_overlapping_areas()` porque las áreas de física se actualizan un frame tarde y fallaban al soltar rápido con el dedo. |
| `_visible_rect()` | Área visible en coordenadas del mundo (`get_canvas_transform().affine_inverse() * get_viewport_rect()`). La usa el arrastre para limitar la figura a la pantalla: con `get_viewport_rect()` a secas, en pantallas anchas había zonas inalcanzables y la figura podía salir por la derecha. |
| `_process` (arrastrando) | Además, si pasan 0.2 s y el botón ya no está presionado (el sistema canceló el toque), suelta la figura sola. |
| `_push_away(center)` | Si el slime la rechaza, la lanza 240 px en dirección contraria al slime (limitada a pantalla) con `TRANS_BACK`. |
| `_touch()` | Reinicia el temporizador de vida y restaura el alpha. |
| `_spawn_burst(color)` | Instancia un `PaintBurst` en la posición de la figura. |
| `_kill_tween()` | Detiene el `Tween` activo para que no se pisen animaciones. |

---

### `shape_tray.gd`
**Clase:** `ShapeTray` — **Hereda de:** `Node2D`. Ofrece las figuras plantilla **del nivel actual** y las repone al sacarlas. Ya no crea figuras por su cuenta: es `Main` quien le indica cuáles con `set_allowed_shapes()`. Su tablero (`Board`, dibujado por `tray.gdshader`) crece o se encoge según cuántas figuras ofrezca el nivel.

**Exportados:** `shape_scene` (`PackedScene` de `shape.tscn`), `spacing` (160 px entre figuras; `slot_position(type)` devuelve la posición global de la casilla de un tipo, para el tutorial), `board_height` y `board_side` (medidas del tablero), `shape_lifetime` (45 s; se pasa a cada figura).

**Estado:** `_allowed` (tipos permitidos en el nivel, ordenados) y `_templates` (diccionario `tipo → figura plantilla` que hay ahora en la bandeja).

| Función | Descripción |
|---|---|
| `set_allowed_shapes(types, animate = true)` | Define qué figuras ofrece la bandeja. Quita las plantillas cuyo tipo ya no está permitido (con `vanish()` si `animate`, o `queue_free()` si no), crea las que faltan y reacomoda todas. `Main` la llama en cada cambio de nivel con `cfg["shapes"]`. |
| `_slot_x(type)` | Posición X de un tipo según su índice dentro de `_allowed`: `(i - (n - 1) / 2) * spacing`, de modo que la bandeja siempre queda centrada. |
| `_layout(animate)` | Mueve cada plantilla a su casilla; con `animate`, deslizándolas en 0.3 s (`TRANS_BACK`). |
| `_spawn(type, animate)` | Instancia una figura, la coloca en su casilla, le asigna `lifetime`, la configura con `setup(type, 0)`, conecta su señal `left_tray` con `bind(type)`, la registra en `_templates` y, si `animate`, la hace aparecer escalando de 0 a 1 en 0.3 s (`TRANS_BACK`). |
| `_on_shape_left(_shape, type)` | Cuando el jugador saca una plantilla, la quita de `_templates` y repone una nueva del mismo tipo **solo si ese tipo sigue permitido**. |

> Con `animate = false` (arranque del juego) las figuras aparecen directamente; en una subida de nivel, las nuevas entran con animación y las existentes se deslizan para quedar centradas. Las figuras que el jugador ya sacó de la bandeja no se tocan.

---

### `paint_bucket.gd`
**Clase:** `PaintBucket` — **Hereda de:** `Area2D`. Bote de pintura arrastrable que pinta la figura más cercana al soltarse.

**Exportados:** `mask` (1 = rojo, 2 = amarillo, 4 = azul, 0 = limpiar) y `trail_spacing` (16 px entre gota y gota de la estela).

**Estado:** `home_position` (se guarda en `_ready` desde su posición en el editor, a donde vuelve), `_dragging`, `_returning`, `_highlighted` (figura resaltada) y los resortes `_sway` y `_lift`.

| Función | Descripción |
|---|---|
| `_ready()` | Duplica el material y lo configura con el shader de figuras: `shape_type = 0` (círculo) con el color del bote. Oculta su `Label` (el juego no muestra texto: el color se reconoce a simple vista) y, si es el bote blanco de `mask = 0` (**Limpiar**), le pone encima un icono de brillos (`Icons.SPARKLE`). |
| `_input_event(...)` / `_input(event)` | Pulsar inicia el arrastre (`z_index = 20`, saltito, contorno blanco y cancela el tween de regreso); soltar lo termina. |
| `_process(delta)` | Mientras se arrastra: busca el objetivo, sigue al ratón con **efecto imán** (si hay objetivo cercano, el destino se desplaza un 30 % hacia él), gestiona el resaltado y suelta una gotita cada 0.12 s aunque esté quieto. Siempre que se mueve (arrastrando o regresando) deja una **estela** de gotas cada `trail_spacing` px con velocidad contraria al movimiento. Inclinación y "crecer" con resortes. |
| `_find_target()` | Devuelve la figura pintable (`can_paint()`) solapada más cercana, a menos de **70 px**, o `null`. |
| `_set_highlight(shape, value)` | Resalta/quita el resalte de una figura con protección ante nodos liberados (`is_instance_valid`). |
| `_process` (arrastrando) | Igual que `Shape`: si el botón ya no está presionado tras 0.2 s (toque cancelado), suelta el bote solo. |
| `_end_drag()` | Quita resalte, si hay objetivo llama `target.paint(mask)`, lanza una **salpicadura** de 10 gotas en todas direcciones y regresa al lugar de origen con `TRANS_BACK` en 0.3 s. |
| `_spawn_drop(pos, velocity, size, life)` | Instancia un `PaintDrop` en la escena activa (`SceneManager.current`), con el color del bote. |

---

### `color_palette.gd`
**Hereda de:** `Node2D`. Contenedor de los 4 botes; controla su visibilidad, expone `bucket_position(mask)` (posición global en reposo de cada bote, para el tutorial) y ajusta la tabla de madera (`Board`, `palette_board.gdshader`) a donde estén los botes.

| Función | Descripción |
|---|---|
| `set_enabled(value, animate = true)` | Muestra u oculta la paleta. Cada hijo `Area2D` activa o desactiva `input_pickable` (oculto = tampoco se puede agarrar). Al mostrarla con `animate`, cada bote entra escalando de 0 a 1 en 0.45 s (`TRANS_BACK`) con un desfase de 0.12 s entre botes; sin `animate`, aparece directamente. |

---

### `eraser.gd`
**Clase:** `Eraser` — **Hereda de:** `Area2D`. Borrador **arrastrable**, igual que los botes de pintura: se agarra, se lleva encima de una figura suelta y al soltarlo la borra con un "puf"; después regresa solo a su lugar. No pertenece al grupo `drop_target`.

**Constante:** `REACH = 95.0` — distancia máxima (px) entre el borrador y el centro de la figura para poder borrarla.

**Estado:** `home_position` (a donde regresa), `_dragging`, `_returning`, `_highlighted` (figura resaltada), `_hovered` / `_hover`, los resortes `_sway` y `_lift` y `_scrub` (0–1: qué tanto "restriega" porque está sobre una figura).

| Función | Descripción |
|---|---|
| `_ready()` | Duplica el material de su `Visual`, centra el pivote, guarda `home_position` y conecta `mouse_entered` / `mouse_exited` (cursor de manita al pasar encima). |
| `set_home(pos)` | La llama `Main` al acomodar la pantalla (el lugar de reposo depende del ancho visible). Si el borrador no se está arrastrando ni regresando, también lo mueve ahí. |
| `is_dragging()` | `true` mientras se arrastra. |
| `_input_event(...)` / `_input(event)` | Pulsar inicia el arrastre (`z_index = 20`, saltito, sonido `pick` grave y cancela el tween de regreso); soltar el botón izquierdo en cualquier parte lo termina. |
| `_process(delta)` | Mientras se arrastra: si el botón ya no está presionado tras 0.2 s (el sistema canceló el toque), se suelta solo; busca la figura objetivo, sigue al ratón con **efecto imán** (el destino se desplaza un 30 % hacia la figura), limitado al área visible menos 50 px (suavizado exponencial, `k = 30`), y resalta la figura con `set_highlight`. Siempre: suaviza `_hover` y `_scrub` (`k = 14` y `12`), envía `hover = max(_hover, _scrub)` al shader (se ilumina y su contorno se vuelve blanco), inclina y "levanta" el dibujo con resortes (`lift` 0.2 al arrastrar, `0.1 × _hover` en reposo) y, encima de una figura, lo hace **restregar** de lado a lado (giro senoidal de ±0.16 rad × `_scrub`). |
| `_find_target()` | Devuelve la figura suelta (`can_paint()`) solapada más cercana, a menos de `REACH`, o `null`. Las plantillas de la bandeja no se pueden borrar. |
| `_set_highlight(shape, value)` | Resalta o quita el resalte de una figura, con protección ante nodos liberados (`is_instance_valid`). |
| `_end_drag()` | Quita el resalte; si hay figura al alcance, le llama `vanish()` y da un meneo de goma (`_lift_vel` y `_sway_vel`); regresa a `home_position` con `TRANS_BACK` en 0.3 s. |

---

### `request_bubble.gd`
**Clase:** `RequestBubble` — **Hereda de:** `Node2D`. Globo que muestra la figura y el color que pide el slime.

| Función | Descripción |
|---|---|
| `_ready()` | Duplica el material de `Item` (el dibujo de la figura dentro del globo). |
| `show_request(shape_type, mask)` | Pone `shape_type` y `fill_color` en el shader de la figura y reproduce una animación de aparición: escala 0 → 1 en 0.4 s (`TRANS_BACK`). |

---

### `paint_burst.gd`
**Hereda de:** `Node2D`. Estallido de anillo y chispas de un solo uso.

| Función | Descripción |
|---|---|
| `play(color)` | Duplica el material, asigna `burst_color` (el color aclarado un 15 %), anima el uniform `progress` de 0 a 1 en 0.6 s con `tween_method` y se libera al terminar (`queue_free`). Lo usan `Shape` (al pintar o desaparecer) y `Main` (confeti de subida de nivel). |

---

### `paint_drop.gd`
**Hereda de:** `Node2D`. Gota de pintura con física simple; se destruye sola.

| Función | Descripción |
|---|---|
| `launch(color, size, velocity, life = 0.6)` | Duplica el material, asigna `drop_color`, fija la escala base (`size / 40`, porque el `Rect` mide 40 px) y guarda la velocidad inicial y la vida. |
| `_process(delta)` | Avanza la edad. Aplica **gravedad** (+700 px/s² en Y) y **fricción** (`exp(-2.5·delta)`), mueve la gota, la encoge con `(1 − t²)` y la desvanece con alpha `1 − t`. Se libera cuando `t ≥ 1`. |

---

### `hud.gd`
**Clase:** `HUD` — **Hereda de:** `CanvasLayer`. Interfaz superpuesta y **sin texto** (los niños aún no leen): marcador, botones **Menú** (casa) y **Sonido** (bocina), letrero de nivel nuevo y diálogo de confirmación. `hud.tscn` solo trae `ScoreLabel`, `HintLabel`, `MenuButton` y `ConfirmDialog`; lo demás se crea por código en `_ready()` y todo se coloca anclado arriba a la izquierda con `_place()`.

**Distribución** (en unidades del diseño 1280×720): estrella con el número de nivel 80×80 en (20, 12); fila de bolitas desde (112, 22) con 48 px por bolita; botón Menú 76×76 en (24, 104) y botón de Sonido 76×76 en (112, 104). Están arriba porque abajo estorbaban a la bandeja de figuras, que se ensancha con cada nivel.

| Función | Descripción |
|---|---|
| `_ready()` | Conecta el botón **Menú** (`request_exit`) y el `confirmed` del diálogo (`_go_to_menu`). Crea **por código**: el letrero de nivel (`Label` fuente 96, blanco con contorno morado oscuro de 14 px, con una estrella `Icons.STAR` de 230 px detrás), la insignia del marcador (estrella `Icons.STAR` detrás del número, que va en azul oscuro, fuente 34), las **bolitas** de progreso (`ColorRect` con `progress_dots.gdshader`) y el botón de sonido (`CreamButton`, 76×76). Pone el icono de casa al botón Menú. Guarda las posiciones originales (`_base`) para volver a aplicar el área segura. |
| `_place(c, x, y, w, h)` | Ancla un control arriba a la izquierda con esa posición y tamaño. |
| `_fit_screen()` | Repite `_fit_banner()` y suma el margen de muescas y esquinas del celular (`SafeArea.insets`) a todo lo guardado en `_base`. Se llama al iniciar y cuando cambia el tamaño de la ventana. |
| `_fit_banner()` | El letrero ocupa todo el ancho visible (alto 120, centrado en y = 215 + la mitad del alto extra de la pantalla). |
| `set_progress(level, done, goal)` | Pone el número en `ScoreLabel` y actualiza las bolitas: `count = goal` (7 si es el nivel final, `goal = 0`) y `filled = done` (`done % 7` en el nivel final, donde se reinician); cambia el tamaño del control (48 px por bolita) y vuelve a aplicar el área segura. |
| `set_hint(text)` | No hace nada: se conserva por compatibilidad (el juego no muestra texto de pistas). |
| `show_banner(text)` | Muestra el letrero (solo el número del nivel sobre la estrella): alpha 1, escala 0.4 → 1 en 0.4 s (`TRANS_BACK`), se mantiene 1.6 s y se desvanece en 0.5 s. |
| `request_exit()` | Abre el diálogo de confirmación con el icono de la casa (`confirm.ask(Icons.HOME)`). Lo llaman el botón **Menú** y `Main` al pulsar Esc. **No** cambia de escena por sí mismo. |
| `handle_back()` | Botón Atrás de Android: cancela el aviso si está abierto; si no, llama a `request_exit()`. |
| `is_dialog_open()` | `true` si la ventana de confirmación está abierta (el tutorial se pausa). |
| `_on_sound_pressed()` / `_refresh_sound_button()` | El botón de bocina alterna el silencio general con `Sound.toggle_mute()` (también silencia la vibración) y cambia su icono entre bocina y bocina tachada. |
| `_go_to_menu()` | Solo se ejecuta cuando el jugador confirma (`confirmed`): pide `res://scenes/main_menu.tscn` a `SceneManager` (con transición). |

---

### `confirm_dialog.gd`
**Clase:** `ConfirmDialog` — **Hereda de:** `Control`. Ventana de confirmación **sin texto**, con el estilo del menú (panel crema de `menu_panel.gdshader` + dos `CreamButton` con icono: **palomita** = sí y **tache** = no). Arriba lleva un dibujo grande (150 px, `Icons.make`) de lo que se pregunta: la casa (volver al menú), el símbolo de apagado (salir del juego) o el bote de basura (borrar progreso). Es un `Control` de pantalla completa: bloquea los clics hacia lo de abajo mientras está abierta (el panel y la propia raíz tienen `mouse_filter` en *stop*) y oscurece el fondo con un `ColorRect` (`Dim`). Lo usan el `HUD`, el menú principal y el menú de niveles.

**Señales:** `confirmed` (palomita), `cancelled` (tache, Esc o clic fuera del panel).

| Función | Descripción |
|---|---|
| `_ready()` | Se oculta, pasa el tamaño del panel al shader (`rect_size`), centra su pivote, crea el icono grande (por defecto la casa) y conecta los dos botones a `_answer(true/false)`. |
| `ask(icon = Icons.HOME)` | Cambia el dibujo grande por `icon`, muestra el diálogo y suena `pop`. Aparece con un fundido de 0.15 s y el panel crece de 0.7 a 1 con `TRANS_BACK`. Si ya está abierto no hace nada. |
| `is_open()` | `true` si está visible. |
| `cancel()` | Lo cierra como si se hubiera pulsado el tache (lo usa el botón Atrás de Android). |
| `_gui_input(event)` | Un clic izquierdo sobre el fondo (fuera del panel) cancela. |
| `_unhandled_input(event)` | Con Esc y el diálogo abierto, consume el evento (`set_input_as_handled`) y cancela; así el Esc de `Main` no lo vuelve a abrir. |
| `_answer(accepted)` | Cierra con un fundido de 0.12 s y emite `confirmed` o `cancelled`. |
| `_kill_tween()` | Detiene el `Tween` activo para que no se pisen animaciones. |

> No pausa el árbol: mientras está abierto, las figuras sueltas siguen con su cuenta regresiva de 45 s. Si prefieres congelar el juego, pon `get_tree().paused = true` en `ask()` y `process_mode = PROCESS_MODE_ALWAYS` en la escena (y devuélvelo en `_answer()`).

---

### `scene_manager.gd`
**Clase:** `SceneManager` — **Hereda de:** `Node`. Escena raíz persistente (`app.tscn`) que muestra una pantalla a la vez y las cambia con transición y pantalla de carga. Ver [Cambio de escenas](#cambio-de-escenas-scenemanager) para el flujo completo.

**Exportado:** `first_scene` (por defecto `res://scenes/splash.tscn`) — la pantalla con la que arranca el juego (entra directa, sin transición).

**Constantes:** `CLOSE_TIME` (0.38 s), `OPEN_TIME` (0.45 s), `MIN_LOADING` (0.45 s, tiempo mínimo de pantalla de carga por defecto), `COVER_COLOR` (el morado oscuro del fondo del juego; también es el color de limpieza del motor y del fondo sólido de la carga), `DOT_COUNT` (6 bolitas), `DOT_SIZE` (48 px) y `WARMUP_FRAMES` (4, frames que la escena nueva dibuja tapada antes de abrir el iris).

**Variables estáticas:** `instance` (la instancia viva; `null` si el juego se lanzó desde otra escena) y `current` (la pantalla activa, que sustituye a `get_tree().current_scene`).

| Función | Descripción |
|---|---|
| `change_scene(path, min_loading = MIN_LOADING)` | *(estática)* Cambia a la escena `path` con transición y pantalla de carga. Si no hay `SceneManager` (escena lanzada sola desde el editor), usa `get_tree().change_scene_to_file()`. |
| `quit_game()` | *(estática)* Cierra el juego con una **animación de despedida**: la música se apaga, el iris se cierra, el slime rebota (`BYE_TIME` = 1.1 s) con el jingle `happy`, se encoge hasta desaparecer con un destello (`Icons.SPARKLE`) y el sonido `pop`, y entonces llama a `get_tree().quit()`. Sin `SceneManager` cierra directo. |
| `_quit()` | La secuencia de despedida de arriba (reutiliza la pantalla de carga sin las bolitas). Bloquea el input mientras dura. |
| `is_changing()` | *(estática)* `true` mientras hay una transición en curso (cambio de escena o despedida). |
| `_ready()` | Guarda `instance`, pone `COVER_COLOR` como color de limpieza del motor (`RenderingServer.set_default_clear_color`), crea el nodo `Content`, arma la capa de transición por código (`_build_overlay`) e instancia `first_scene` como hija de `Content`. |
| `_build_overlay()` | Crea un `CanvasLayer` (capa 100) con el iris (`ColorRect` + `transition.gdshader`, que ignora el ratón salvo durante la transición), un `ColorRect` de **fondo sólido** (`_backdrop`, oculto hasta que se necesita) y la pantalla de carga: un `Icons.SLIME` de 150 px y una fila de bolitas (`progress_dots.gdshader`), sin texto. |
| `_process(delta)` | Con la pantalla de carga visible, hace rebotar el slime (`|sin(t · 4.5)|`, 56 px) y lo aplasta al caer, con el pivote en sus pies. |
| `_change(path, min_loading)` | Corre la secuencia: cierra el iris, pone el fondo sólido y la carga, **quita la escena vieja del árbol**, carga la nueva en un hilo (`_load`), la instancia y borra la vieja (si falla, restaura la vieja), espera `WARMUP_FRAMES` frames tapada, quita el fondo sólido y abre el iris. Ignora la petición si ya hay un cambio en curso. |
| `_load(path, min_loading)` | Pide la carga en un hilo (`ResourceLoader.load_threaded_request`), llena las bolitas con `min(progreso real, tiempo / min_loading)` y termina cuando la escena está lista **y** pasó el tiempo mínimo. Si la carga en hilo falla, usa `load()`. |
| `_animate_iris(from, to, time, ease)` | Anima el uniform `progress` del iris con `tween_method` (`TRANS_CUBIC`). |
| `_set_loading_visible(value, fade = true)` | Muestra u oculta la pantalla de carga; con `fade` el cambio es un fundido de 0.15 s (al mostrarla en `_change` se usa `fade = false`: aparece de golpe). Guarda el `Tween` y cancela el anterior, para que dos fundidos no peleen por el mismo alfa. |
| `_prepare_iris()` | Pasa al shader el tamaño real de la pantalla (`get_visible_rect().size`), pone `progress` en 0, muestra el iris y le activa el bloqueo del ratón. La usan `_change` y `_quit`. |

---

### `splash.gd`
**Clase:** `Splash` — **Hereda de:** `Node2D`. Pantalla de inicio (la primera que muestra `SceneManager`): sale el logo de Godot, llega el slime y se lo "come", salta de felicidad y pasa al menú. Un clic, toque o tecla la salta (pasados 0.3 s).

**Secuencia** (`_play()`, con `await` y temporizadores):
1. La pantalla se aclara desde negro (0.45 s) y aparece el logo de Godot (`art/godot_logo.svg`) con rebote (`TRANS_BACK`) y un pop; se queda meciéndose arriba.
2. Llega el slime (el de `menu_slime.tscn`, a escala 0.8, con `TRANS_ELASTIC`) abajo en (640, 470).
3. El slime salta hacia el logo y este se hunde dentro de él: suena `eat`, estalla un `PaintBurst` azul Godot (`478cbf`) y el slime hace `poke()`.
4. Salta de felicidad (`happy`, rebote) y, 1.1 s después, `_go()` pide el menú a `SceneManager` (la transición de iris la pone el administrador; la pantalla ya no se funde a negro por su cuenta).

**Exportado:** `LOGO_HEIGHT` (alto del logo; 200 por defecto y 300 en `splash.tscn`). **Constantes:** `MENU_SCENE`, `LOGO_PATH`, `GODOT_BLUE`, `LOGO_POS` (640, 235), `SLIME_POS` (640, 470) y `SLIME_SCALE` (0.8). El logo se carga con `load()` y no con `preload()`: si falta el archivo, la pantalla sigue sin él.

| Función | Descripción |
|---|---|
| `_ready()` | Ajusta la cámara con `ScreenFit.fit_camera` (y de nuevo al cambiar el tamaño de la ventana), carga el logo, deja logo y slime con escala 0, pone el fundido en negro y lanza `_play()`. |
| `_process(delta)` | Con el logo ya en su lugar (`_logo_idle`), lo hace flotar y girar con senos. |
| `_input(event)` | Salta la pantalla con un clic, tecla o toque (si ya pasaron 0.3 s y no está saliendo). |
| `_play()` | La secuencia de arriba; cada paso comprueba `_going` para detenerse si se saltó. |
| `_go()` | Marca `_going` y llama a `SceneManager.change_scene(MENU_SCENE, 0.3)`. |
---

### `main_menu.gd`
**Hereda de:** `Node2D`. Menú principal (se llega a él desde la pantalla de inicio, vía `SceneManager`): panel semitransparente a la izquierda (título animado *SHAPES* + botones con **icono**) y el slime del menú a la derecha, rodeado de figuras que flotan. Los botones son: **Jugar** (triángulo verde, el grande; retoma en el nivel más alto alcanzado), **Niveles** (cuadrícula), **Cómo jugar** (interrogación), **Salir** (apagado) y un interruptor de **Sonido** (bocina) que usa `Sound.toggle_mute()`.

| Función | Descripción |
|---|---|
| `_ready()` | Ajusta la cámara, pasa el tamaño del panel a su shader, crea las figuras decorativas, conecta los botones y la señal `poked` del slime (`title.jump`), arma la pantalla de ayuda, pone el icono de sonido, arranca la música `menu` y reproduce la entrada: el panel se desliza desde la izquierda (0.7 s) y el slime "salta" a escena (escala 0 → 1.35 con `TRANS_ELASTIC`). |
| `_process(delta)` | Mece las figuras decorativas (posición, giro y escala con senos desfasados por figura). |
| `_unhandled_input(event)` | Esc cierra "Cómo jugar" o, desde el menú, pregunta si salir. |
| `_ask_quit()` | Abre el diálogo de confirmación con el icono de apagado (`Icons.QUIT`); la palomita llama a `SceneManager.quit_game()` (despedida animada y luego cierra el juego) y el tache lo cancela. |
| `_build_decor()` | Crea un `ColorRect` con `shape.gdshader` por cada entrada de `DECOR` (tipo, máscara de color, posición y tamaño). |
| `_build_help()` | Arma "Cómo jugar" **en dibujos** (sin texto), tres filas `[cosa] → [resultado]` con la flecha `Icons.ARROW`: una estrella → el slime (se la das de comer); un círculo rojo → un triángulo rojo (el bote pinta la figura); el borrador → un corazón tachado (se borra). Usa `_help_shape()` y `_help_eraser()` para dibujar las piezas con los mismos shaders del juego. |
| `_show_help(value)` | Alterna entre los botones y las instrucciones. |
| `_notification(what)` | Botón Atrás de Android: cancela el diálogo si está abierto, cierra "Cómo jugar" o, desde el menú, pregunta si salir. |
| `_refresh_sound_label()` / `_on_sound_toggle()` | Cambian el silencio general y el icono (bocina / bocina tachada). |
| `_on_levels()` | Desliza el panel hacia afuera (0.35 s) y pide `level_select.tscn` a `SceneManager` (carga mínima de 0.3 s). |
| `_on_play()` | Suena `whoosh`, deja en `SaveData.pending_stage` el nivel más alto alcanzado, hace reaccionar al slime y al título, desliza el panel hacia afuera y a los 0.7 s pide `main.tscn` a `SceneManager` (pantalla de carga mínima de 0.6 s, por ser la escena más pesada). |
| `_fit_camera()` | Aleja la cámara si la pantalla es más chica que 1280×720 para que no se recorte el menú. |

---

### `menu_slime.gd`
**Hereda de:** `Node2D`. Slime del menú: reutiliza `monster.gdshader` y `SlimeFace`.

**Señal:** `poked` (lo tocó el jugador). **Exportados:** `change_interval` (1.8 s entre colores), `change_duration` (0.9 s de transición) y `click_radius` (150 px).

| Función | Descripción |
|---|---|
| `_process(delta)` | Cada `change_interval` cambia de color (nunca repite el anterior); se emociona cuando el ratón está cerca y actualiza su **cara**: `EXCITED` con el ratón cerca, `IDLE` si no, y siempre mira hacia el ratón. |
| `poke()` | Lo llama un clic cercano (y el botón **Jugar**): se aplasta, cambia de color de golpe, suelta un `PaintBurst`, pone cara **sorprendido (0.35 s) → feliz (1.1 s)** y emite `poked`. |

---

### `cream_button.gd`
**Clase:** `CreamButton` — **Hereda de:** `ColorRect`. Botón crema dibujado por `menu_button.gdshader` con texto azul oscuro **o con un icono** (ver [icons.gd](#iconsgd)). Emite `pressed` al soltar el clic izquierdo con el ratón encima. Crece con el hover, se hunde al presionar y "tiembla" suave. Suena `hover` al pasar el ratón y `click` al presionar. El texto usa la fuente `fonts/BadComic-Regular.otf` (asignada en el `Label` de `cream_button.tscn`). Lo usan el menú, el menú de niveles (una tarjeta por nivel), el HUD y el diálogo de confirmación.

**Exportados:**
- `text` y `font_size` — el texto del botón (se ve solo si no hay icono).
- `icon` — número de icono de `Icons` (−1 = sin icono: se muestra `text`). Con icono, el `Label` se oculta y el script crea un `ColorRect` hijo con `icon.gdshader`, cuadrado, de ~70 % del lado corto del botón, centrado y acompañando a la cara del botón cuando se hunde (`_apply_icon()` / `_layout_icon()`).
- `icon_tint` — color del contorno del icono (azul oscuro por defecto).
- `disabled` — el botón se ve apagado y no emite `pressed`; al intentar presionarlo tiembla y suena `locked`.
- `emphasized` — el botón se ve "iluminado" y respira (para destacar una opción, p. ej. el nivel actual).

El botón puede ser tan chico como un icono de 76×76 (botones del HUD) o tan grande como el *Jugar* del menú (380×130).

---

### `animated_title.gd`
**Clase:** `AnimatedTitle` — **Hereda de:** `Control`. Título con un `Label` por letra: cada una flota, se inclina y "respira" con su propio desfase, y cada `jump_interval` s (o al llamar a `jump()`) todo el título hace una ola de saltos con aplastamiento y estiramiento. `title_letter.gdshader` recolorea el relleno de cada letra con colores que cambian.

---

### `icons.gd`
**Clase:** `Icons` — **Hereda de:** `RefCounted`. Fachada estática de los iconos de los menús, que dibuja `icon.gdshader` (un solo shader para todos). Sus constantes son los números de icono del shader:

| Constante | Nº | Dibujo |
|---|---|---|
| `PLAY` | 0 | Triángulo verde |
| `LEVELS` | 1 | Cuadrícula 3×3 con el cuadro central dorado |
| `HELP` | 2 | Signo de interrogación |
| `QUIT` | 3 | Símbolo de apagado |
| `SOUND_ON` | 4 | Bocina con ondas |
| `SOUND_OFF` | 5 | Bocina con una X roja |
| `BACK` | 6 | Flecha a la izquierda |
| `HOME` | 7 | Casa |
| `CHECK` | 8 | Palomita verde |
| `CROSS` | 9 | Tache rojo |
| `TRASH` | 10 | Bote de basura |
| `LOCK` | 11 | Candado |
| `STAR` | 12 | Estrella dorada |
| `ARROW` | 13 | Flecha a la derecha (se mece sola) |
| `SLIME` | 14 | Slime contento |
| `SPARKLE` | 15 | Brillos (los del bote Limpiar) |

También define `SHADER` (el shader precargado) y `NAVY` (azul oscuro, el color de contorno por defecto).

| Función | Descripción |
|---|---|
| `apply(rect, icon, tint = NAVY)` | Pone (o cambia) el icono de un `ColorRect`: si no tiene `ShaderMaterial`, le crea uno con `icon.gdshader`, y fija los uniforms `icon` y `tint`. |
| `make(icon, size, tint = NAVY)` | Crea un `ColorRect` cuadrado con el icono ya dibujado y `mouse_filter` en *ignore* (no recibe clics). |

**Quién los usa:** `CreamButton` (propiedad `icon`), el `HUD` (estrellas, casa y bocina), `ConfirmDialog` (dibujo grande), `MainMenu` (pantalla "Cómo jugar"), `LevelSelect` (cabecera, estrellas y candados) y `PaintBucket` (brillos del bote Limpiar).

---

### `screen_fit.gd`
**Clase:** `ScreenFit` — **Hereda de:** `RefCounted`. Ajuste de pantalla. El juego está diseñado para 1280×720 (16:9); con cualquier otra proporción (celular 20:9, laptop 16:10, ventana angosta…) hay que garantizar que el área de diseño completa **siempre se vea** (se aleja la cámara) y que el espacio sobrante se reparta de forma ordenada (cada escena pega cosas a los bordes reales con `visible_world()`).

**Constante:** `DESIGN = Vector2(1280, 720)`.

| Función | Descripción |
|---|---|
| `zoom_for(viewport_size)` | Zoom que necesita la cámara para que quepa el área de diseño: `min(ancho / 1280, alto / 720, 1)`. Nunca acerca (máximo 1). |
| `fit_camera(cam, viewport)` | Aplica ese zoom a la `Camera2D` de la escena actual. La usan `Main`, `Splash`, `MainMenu` y `LevelSelect` al iniciar y cada vez que cambia el tamaño de la ventana. |
| `visible_world(cam, viewport)` | Área visible en coordenadas del mundo, tomando en cuenta posición y zoom de la cámara. Siempre es igual o mayor que 1280×720. |

---

### `safe_area.gd`
**Clase:** `SafeArea` — **Hereda de:** `RefCounted`. `SafeArea.insets(viewport)` devuelve un `Vector4(izquierda, arriba, derecha, abajo)` con los márgenes (en unidades del juego, máximo 160) que hay que dejar para no quedar bajo la muesca, las esquinas redondeadas o la barra de gestos, a partir de `DisplayServer.get_display_safe_area()`. En escritorio devuelve ceros. Lo usan `Main` (paleta y borrador) y el `HUD` (marcador y botones de Menú y Sonido).

---

### `background.gd`
**Clase:** `Background` — **Hereda de:** `ColorRect`. Fondo que siempre cubre **toda** la pantalla: el diseño es de 1280×720 y, con `stretch/aspect = expand`, los celulares más anchos muestran espacio extra a los lados.

| Función | Descripción |
|---|---|
| `_ready()` | Duplica el material (para que cada escena tenga el suyo) y se ajusta por primera vez. |
| `_process(delta)` | Llama a `_fit()` cada frame. |
| `_fit()` | Calcula el área visible en coordenadas del mundo (`get_canvas_transform().affine_inverse() * get_viewport_rect()`, así funciona con o sin `Camera2D`); si cambió, pone la `position` y el `size` del nodo ahí y le pasa al shader `rect_pos` y `rect_size`, para que el dibujo no se estire. |

---

### `level_select.gd`
**Hereda de:** `Node2D`. Menú de niveles. Una cuadrícula de 3 columnas con scroll (rueda del ratón) con **una tarjeta (`CreamButton` de 270×100) por cada entrada de `GameData.STAGES`**, creada en `_build_cards()`: por eso al añadir un nivel a `GameData` aparece aquí sin tocar nada más. La cabecera no es un título: `_ready()` pone un dibujo de cuadrícula (`Icons.LEVELS`, 92 px) arriba del panel.

| Tarjeta | Aspecto |
|---|---|
| Nivel ya superado (`SaveData.is_completed`) | El número (fuente 52) y una estrella dorada (`Icons.STAR`) a la derecha |
| Nivel actual (el más alto alcanzado) | El número, con brillo que respira (`emphasized`) |
| Nivel bloqueado | Un candado (`Icons.LOCK`), apagada y sin respuesta (`disabled`: al pulsarla tiembla y suena `locked`) |

| Función | Descripción |
|---|---|
| `_ready()` | Ajusta la cámara (`ScreenFit`), conecta *Atrás*, *Borrar progreso* (basura) y el diálogo de confirmación, pone la cabecera, construye las tarjetas, arranca la música `menu` y anima la entrada del panel (crece de 0.9 a 1 con fundido). |
| `_build_cards()` | Borra y vuelve a crear las tarjetas. Usan `mouse_filter = PASS` para que la rueda del ratón llegue al scroll. |
| `_scroll_to_current()` | Tras construir las tarjetas hace scroll hasta el nivel actual (`ensure_control_visible`), útil cuando hay muchos niveles. |
| `_play_stage(index)` | Deja el nivel en `SaveData.pending_stage`, suena `whoosh`, hace una salida con fundido y pide `main.tscn` a `SceneManager`. |
| `_go_back()` | Vuelve al menú principal (`SceneManager.change_scene`). |
| `_ask_reset()` / `_reset()` | Pide confirmación con el icono de la basura (`confirm.ask(Icons.TRASH)`) y, si se acepta, llama a `SaveData.reset_progress()` y reconstruye las tarjetas. |
| `_unhandled_input(event)` | Esc vuelve al menú principal (si el diálogo de borrar está abierto, él atiende el Esc). |
| `_notification(what)` | Botón Atrás de Android: cierra el diálogo de borrar si está abierto; si no, vuelve al menú. |
| `_fit_camera()` | Aleja la cámara si la pantalla es más chica que 1280×720 para que no se recorte el menú. |

---

### `save_data.gd`
**Clase:** `SaveData` — **Hereda de:** `RefCounted`. Guardado en `user://shapes_save.cfg` (un `ConfigFile`). Todo es **estático**: no se instancia ni es autoload.

| Miembro | Descripción |
|---|---|
| `pending_stage` | (variable estática) Nivel elegido en el menú para la próxima partida; `-1` = ninguno. `Main` lo lee en `_ready()` y lo limpia. |
| `unlocked_stage()` | Índice (desde 0) del nivel más alto alcanzado, siempre dentro de `GameData.STAGES` (si borras niveles, se ajusta solo). |
| `unlock_stage(index)` | Lo sube (y guarda) si es mayor al actual; `Main` lo llama al subir de nivel. |
| `saved_progress(stage)` / `save_progress(stage, count)` | Aciertos guardados dentro del nivel `stage` (0 si lo guardado es de otro nivel). `Main` los guarda con cada acierto y los recupera al continuar. |
| `is_unlocked(i)` / `is_completed(i)` | Un nivel está desbloqueado si `i <= unlocked_stage()` y completado si `i < unlocked_stage()` (el último, al ser infinito, nunca). |
| `reset_progress()` | Borra el progreso y conserva los ajustes. |
| `get_setting(key, default)` / `set_setting(key, value)` | Ajustes guardados (`muted`, `music_volume`, `sfx_volume`, `haptics`). |

> Se guarda **el nivel alcanzado** y los **aciertos dentro del nivel en curso**: al pulsar *Jugar* se retoma exactamente donde se quedó (si eliges otro nivel en el menú de niveles, empieza desde 0). En Windows el archivo queda en `%APPDATA%\Godot\app_userdata\Shapes\` (en el editor: *Proyecto → Abrir carpeta de datos de usuario*).

---

### `sound_manager.gd`
**Clases:** `Sound` (`sound.gd`, fachada estática que usa el resto del juego) y `SoundManager` (`sound_manager.gd`, **Hereda de:** `Node`, el motor). `Sound` crea un `SoundManager` la primera vez que se usa y lo cuelga de la raíz del árbol (con `call_deferred`, porque puede llamarse mientras la raíz monta la escena), así sobrevive a los cambios de escena y **no hace falta registrar ningún autoload**. Antes de que el nodo esté listo (el primer instante del juego) los efectos se ignoran y la música pedida queda pendiente y arranca sola. Todo el sonido del juego, **sin archivos de audio**: se sintetiza por código y se guarda en caché. Crea los buses `Music` y `SFX` y un grupo de 10 `AudioStreamPlayer` para los efectos (10 a la vez).

**Efectos procedurales.** Cada efecto de la constante `SFX` es una lista de *capas* que se suman: `at` (inicio en s), `dur`, `f0`/`f1` (frecuencia inicial y final → barrido), `wave` (`SINE`, `TRI`, `SQUARE`, `SAW`, `NOISE`), `amp`, `atk`, `dec` (caída exponencial), `rel`, `vib_hz`/`vib` (vibrato) y `noise` (mezcla de ruido). `_render_layer()` genera la onda muestra por muestra y `_to_wav()` la convierte en un `AudioStreamWAV` de 16 bits a 22 050 Hz (con `tanh` como limitador). Se sintetizan una sola vez (en el arranque, un efecto por frame) y quedan en caché.

| Efecto | Dónde suena |
|---|---|
| `click` / `hover` / `locked` | Botones (`CreamButton`): presionar, pasar el ratón, intentar abrir algo bloqueado |
| `pick` / `drop` | Agarrar una figura / soltarla; `pick` agudo al agarrar un bote de pintura |
| `paint` | Pintar una figura |
| `eat` → `happy` / `levelup` | El slime come (ñam) y, 0.42 s después, jingle de alegría o de subida de nivel. La pantalla de inicio usa `eat` y `happy` cuando el slime se come el logo |
| `reject` | El slime rechaza una figura |
| `pop` | Figura que desaparece, tocar al slime del menú, abrir el diálogo de confirmación y aparecer el logo en la pantalla de inicio |
| `whoosh` | Al pulsar Jugar y al elegir un nivel |
| `sparkle` | *(disponible, sin usar)* |

La mano fantasma del tutorial usa `pick`, `paint` y `eat` a −10 dB para no confundir con los sonidos reales.

**Música en bucle.** La constante `MUSIC` define las pistas `menu` (calmada, tipo caja de música) y `game` (más movida, con batería): compases de 4 tiempos con acordes, bajo, arpegio, melodía y percusión. `_compose()` las renderiza **en un hilo** (`WorkerThreadPool`) al arrancar el juego, y el `AudioStreamWAV` resultante tiene `loop_mode = LOOP_FORWARD`; las notas que pasan del final se enrollan al principio para que el bucle no tenga corte. `play_music()` cambia de pista con un fundido.

**Poner tu propia música o sonidos** (ver también `audio/README.md`):
- `audio/music/menu.ogg|mp3|wav` o `audio/music/game.ogg…` reemplazan las pistas procedurales y se ponen **en bucle solas** (`_loopable()` activa el bucle en una copia del stream).
- `audio/sfx/<nombre>.ogg|mp3|wav` reemplaza al efecto procedural con ese nombre.
- El proyecto ya incluye `audio/music/Menu.ogg` y `audio/music/Game.ogg`, así que hoy la música que suena es esa y no la procedural (los efectos siguen siendo procedurales).
- La búsqueda **no distingue mayúsculas** (Android sí las distingue en sus archivos) y al arrancar imprime en consola si cada pista usa un archivo propio o la procedural (`adb logcat -s godot` en Android).
- **Para exportar:** los archivos deben estar **importados** (Godot convierte al importar, no al exportar: mira que tengan su `.import`), y el preset debe usar *Exportar todos los recursos del proyecto* o tener marcados los de `audio/`.
- Cualquier pista nueva: `Sound.play_music("nombre")` busca `audio/music/nombre.*`; o directamente `Sound.play_music_stream(un_AudioStream)`.

| Función | Descripción |
|---|---|
| `play(sfx, pitch = 1.0, volume_db = 0.0)` | Reproduce un efecto. En celulares también vibra con algunos (`HAPTICS`: `pick`, `drop`, `paint`, `eat`, `reject`, `levelup`, `locked`); los sonidos suaves (< −6 dB) y el silencio general no vibran. |
| `set_haptics(value)` | Activa o desactiva la vibración (se guarda). |
| `play_varied(sfx, spread = 0.06, volume_db = 0.0)` | Igual, con el tono un poco al azar (suena menos repetitivo). |
| `register_sfx(name, layers)` | Añade o reemplaza un efecto procedural con el formato de `SFX`. |
| `register_stream(name, stream)` | Usa un `AudioStream` tuyo como efecto. |
| `play_music(track)` / `play_music_stream(stream, id)` / `stop_music(fade)` | Música en bucle. Pedir la pista que ya suena no hace nada. |
| `set_music_volume(v)` / `set_sfx_volume(v)` | Volumen lineal 0–1 por bus; se guarda en `SaveData`. |
| `set_muted(v)` / `toggle_mute()` / `is_muted()` | Silencio general (bus `Master`); se guarda. El menú principal y el HUD tienen un botón de bocina para esto. |

---

## Escenas: cómo funciona cada una

Todas las escenas con material propio usan `resource_local_to_scene = true` **y además** duplican el material en `_ready()`/`launch()`. Así, cada instancia tiene sus propios uniforms (si compartieran material, pintar una figura pintaría todas).

### `app.tscn` — escena raíz
`Node` (`scene_manager.gd`, `first_scene = splash.tscn`) sin hijos en el editor: `SceneManager` crea en `_ready()` el nodo `Content` (donde instancia las pantallas) y la capa de transición. Es la escena principal del proyecto.

### `splash.tscn` — pantalla de inicio
Escena de arranque (`Node2D`, `splash.gd`). Instancia `Background` y `Slime` (`menu_slime.tscn`, en (640, 470)); un `Logo` (`Sprite2D` en (640, 235), sin textura: el script la carga de `art/godot_logo.svg`), un `Fade` (`CanvasLayer`, capa 50) con un `Black` (`ColorRect` negro de pantalla completa que ignora el ratón) y una `Camera2D` en (640, 360).

### `main_menu.tscn` — menú principal
`Node2D` (`main_menu.gd`). Instancia `Background` y `Slime` (`menu_slime.tscn`, en (905, 420), escala 1.35), un nodo `Decor` donde el script crea las figuras que flotan y un `Panel` (`ColorRect` de 500×580 con `menu_panel.gdshader`) con el `Title` (`animated_title.gd`), los `Buttons` (`PlayButton` de 380×130 y `LevelsButton`, `HelpButton` y `QuitButton` de 178×100, todos `CreamButton` con icono), el `SoundButton` (178×100, interruptor de sonido) y el bloque `Help` (los dibujos de "Cómo jugar" en `Pictos` + un `BackButton`), que se alterna con los botones. Además una `ConfirmLayer` (`CanvasLayer`) con un `ConfirmDialog` (para confirmar *Salir*) y una `Camera2D` en (640, 360).

### `menu_slime.tscn` — slime del menú
`Node2D` (`menu_slime.gd`) con un solo `Body` (`ColorRect` 340×340 con `monster.gdshader`). Sin colisión: la detección del ratón es por distancia.

### `cream_button.tscn` — botón crema
`ColorRect` (`cream_button.gd`, 380×80 por defecto, cursor de manita) con `menu_button.gdshader` (material local a la escena) y un `Label` hijo centrado que lleva el texto. Si se le asigna un `icon`, el script crea por código un `ColorRect` hijo con `icon.gdshader` y oculta el `Label`.

### `confirm_dialog.tscn` — confirmación
`Control` de pantalla completa (`confirm_dialog.gd`, oculto al inicio) con `Dim` (`ColorRect` oscuro que no captura el ratón; el clic lo recibe la raíz) y `Panel` (600×340, `menu_panel.gdshader` casi opaco, centrado por anclas) que contiene un `Buttons` (`HBoxContainer`) con `YesButton` (icono de palomita) y `NoButton` (icono de tache), de 248×84 (instancias de `cream_button.tscn`). El dibujo grande de arriba lo crea el script. Está instanciada dentro de `hud.tscn`, `main_menu.tscn` y `level_select.tscn`.

### `level_select.tscn` — menú de niveles
`Node2D` (`level_select.gd`) con `Background`, un `Panel` (`menu_panel.gdshader`, 1000×620) que contiene un `Scroll` (`ScrollContainer` → `Margin` → `Grid` de 3 columnas, vacío en el editor: las tarjetas las crea el script), `BackButton` (flecha atrás) y `ResetButton` (basura), ambos `CreamButton` con icono; una `ConfirmLayer` (`CanvasLayer`, capa 10) con una instancia de `confirm_dialog.tscn` y una `Camera2D`. El dibujo de cabecera lo agrega el script.

### `tutorial_ghost.tscn` — mano fantasma
`Node2D` (`tutorial_ghost.gd`) con tres nodos `Node2D` que llevan un `ColorRect` (`Body`, con `mouse_filter` en *ignore*): `ShapeGhost` (128×128, `shape.gdshader`, 75 % opaco), `BucketGhost` (90×90, `shape.gdshader`, 80 %) y `Hand` (220×220, `ghost_hand.gdshader`). El origen de `Hand` es la punta del dedo al señalar y el centro del puño al agarrar.

### `main.tscn` — escena principal del juego
Nodo raíz `Main` (`Node2D`, `main.gd`). Instancia `Background`, `Monster` (610, 229), `Palette` (1150, 136), `ShapeTray` (640, 620), `Eraser` (93, 287), `TutorialGhost` y `HUD`, más una `Camera2D` en (643, 360). Es la única escena que conoce a todas las demás: conecta el slime con el progreso y reparte los cambios de nivel. La bandeja se llena desde `Main`: con 3 figuras (nivel 1) quedan en x = 480, 640 y 800; con 5 (todos los niveles menos el 1 y el 11) en x = 320, 480, 640, 800 y 960; y con 2 (nivel 11, estrella y corazón) en x = 560 y 720. En pantallas más anchas que 16:9, `Main._fit_to_screen()` mueve la paleta y el borrador hacia los bordes.

### `background.tscn` — fondo
Un solo `ColorRect` (1280×720 en el editor) con `background.gdshader`, el script `background.gd` y `mouse_filter = IGNORE` para no bloquear clics. El script lo **agranda cada frame para cubrir toda el área visible** (`get_canvas_transform().affine_inverse() * get_viewport_rect()`, así funciona con o sin `Camera2D`) y le pasa al shader su posición y tamaño (`rect_pos`, `rect_size`) para que el dibujo —degradado ondulante, puntos que titilan y un piso oscuro desde el 80 % de la altura del diseño— no se estire en pantallas más anchas.

### `monster.tscn` — slime
`Area2D` (`monster.gd`, `input_pickable = false`) con:
- `Collision`: círculo de radio 140 — zona donde la figura "cuenta" como soltada sobre el slime.
- `Body`: `ColorRect` de 340×340 con `monster.gdshader` (el slime entero se dibuja aquí, **incluida la cara**; no hay nodos aparte para los ojos ni la boca).
- `AbsorbPoint`: `Marker2D` en (0, 20), hacia donde vuela la figura al ser comida.
- `RequestBubble`: instancia del globo, a la izquierda y un poco arriba (−205, −57).

### `request_bubble.tscn` — globo de petición
`Node2D` (`request_bubble.gd`) con dos `ColorRect`: `Bg` (200×200, `bubble.gdshader`) dibuja el globo con sus dos circulitos de cola, e `Item` (100×100, `shape.gdshader`) dibuja la figura pedida encima, reutilizando el mismo shader que las figuras reales.

### `shape.tscn` — figura
`Area2D` (`shape.gd`) con `Collision` (círculo r=52) y `Visual` (`ColorRect` de 128×128 con `shape.gdshader`). El script mueve y deforma `Visual` (no el `Area2D`), de modo que la zona de colisión se mantiene estable aunque el dibujo se estire y se incline. La misma escena sirve para las plantillas de la bandeja y para las figuras sueltas: lo único que cambia es `is_template`. El hover (cursor de manita, brillo y halo) solo se aplica a las plantillas.

### `shape_tray.tscn` — bandeja
`Node2D` (`shape_tray.gd`) con un `Board` (`ColorRect` + `tray.gdshader`) y sin figuras al inicio: `Main` la llena llamando a `set_allowed_shapes()` con las figuras del nivel. Su `shape_scene` apunta a `shape.tscn`.

### `paint_bucket.tscn` — bote de pintura
`Area2D` (`paint_bucket.gd`) con `Collision` (círculo r=45), `Visual` (`ColorRect` de 90×90 con **el mismo `shape.gdshader`** dibujando un círculo del color del bote) y `Label` (nombre del color, debajo; el script lo oculta porque el juego no muestra texto). Su `Area2D` es pickable (a diferencia del slime y el borrador): es lo que el jugador agarra.

### `color_palette.tscn` — paleta
`Node2D` (`color_palette.gd`) con el tablero `Board` (`palette_board.gdshader`) y 4 instancias de `PaintBucket`, separadas 130 px en vertical: `Red` (mask 1), `Yellow` (2), `Blue` (4) y `Clean` (0).

### `eraser.tscn` — borrador
`Area2D` (`eraser.gd`, `input_pickable = true`) con `Collision` (círculo r=60) y `Visual` (`ColorRect` de 130×130 con `eraser.gdshader`). No lleva rótulo: se reconoce por su dibujo. Se agarra y se arrastra como un bote; su posición de reposo la fija `Main` con `set_home()`.

### `hud.tscn` — interfaz
`CanvasLayer` (`hud.gd`) con `ScoreLabel` (el número del nivel, centrado sobre la estrella), `HintLabel` (oculto y sin uso: el juego no muestra texto de pistas), `MenuButton` (`CreamButton` con el icono de la casa; su posición definitiva la fija el script, arriba a la izquierda) y `ConfirmDialog` (instancia de `confirm_dialog.tscn`). La estrella del marcador, las bolitas de progreso, el botón de sonido y el letrero de nivel se agregan por código en `_ready()`. Como es un `CanvasLayer`, no le afecta la cámara.

### `paint_burst.tscn` — estallido
`Node2D` (`paint_burst.gd`, `z_index = 5`) con un `ColorRect` de 260×260 y `paint_burst.gdshader`. Se instancia, se reproduce y se libera solo.

### `paint_drop.tscn` — gota
`Node2D` (`paint_drop.gd`, `z_index = 15`: por encima de las figuras y por debajo de un bote arrastrado, `z_index = 20`) con un `ColorRect` de 40×40 y `paint_drop.gdshader`. Se instancia, se lanza con `launch()` y se libera sola.

---

## Shaders y efectos visuales

Todos son `shader_type canvas_item`. La mayoría usa **campos de distancia con signo (SDF)**: una función que, para cada píxel, devuelve la distancia al borde de una figura (negativa dentro, positiva fuera). Con ella se obtiene el relleno (`1 - smoothstep(-aa, aa, d)`), el contorno (el mismo SDF desplazado) y el antialiasing automático (`aa = max(fwidth(d), 0.002)`) sin necesidad de texturas.

| Shader | Usado por | Propósito |
|---|---|---|
| `background.gdshader` | `background.tscn` | Fondo morado animado con degradado, puntos titilantes y piso; se dibuja en coordenadas del diseño 1280×720 y se extiende a cualquier tamaño de pantalla. |
| `shape.gdshader` | `shape.tscn`, `paint_bucket.tscn`, `request_bubble.tscn` (`Item`), las figuras decorativas y los dibujos de ayuda del menú y la mano fantasma | Dibuja las 5 figuras con contorno, brillo, onda de pintura, resaltado y hover. |
| `monster.gdshader` | `monster.tscn`, `menu_slime.tscn` | El slime: silueta orgánica, respiración, aplastamiento, sombra y **cara** (ojos, boca, mejillas). |
| `bubble.gdshader` | `request_bubble.tscn` (`Bg`) | Globo de pensamiento. |
| `eraser.gdshader` | `eraser.tscn` | Goma rosa y azul inclinada con resalte al arrastrarla sobre una figura o pasar el ratón. |
| `paint_burst.gdshader` | `paint_burst.tscn` | Anillo expansivo + 10 chispas romboidales. |
| `paint_drop.gdshader` | `paint_drop.tscn` | Gota esférica con brillo. |
| `ghost_hand.gdshader` | `tutorial_ghost.tscn` (`Hand`) | Mano fantasma translúcida con brazo que se desvanece. `grab` mezcla la pose que señala con el puño. |
| `tray.gdshader` | `shape_tray.tscn` (`Board`) | Bandeja lila con un hueco por figura; crece con el número de casillas. |
| `palette_board.gdshader` | `color_palette.tscn` (`Board`) | Tabla de pintor de madera con un hueco por bote y el agujero del pulgar. |
| `menu_panel.gdshader` | `main_menu.tscn`, `level_select.tscn` y `confirm_dialog.tscn` (`Panel`) | Panel crema con borde, costura punteada, puntitos y sombra. |
| `menu_button.gdshader` | `cream_button.tscn` | Botón crema con grosor, brillo en el hover y hundimiento al presionar. |
| `title_letter.gdshader` | `animated_title.gd` (una por letra) | Recolorea el relleno de cada letra del título con colores cambiantes. |
| `icon.gdshader` | `icons.gd` (botones, HUD, diálogos, menús) | Los 16 iconos de la interfaz, dibujados con SDF. |
| `progress_dots.gdshader` | `hud.gd`, `scene_manager.gd` | Fila de bolitas que se llenan (doradas): aciertos del nivel y progreso de la pantalla de carga. |
| `transition.gdshader` | `scene_manager.gd` | Iris: círculo que se cierra y se abre tapando la pantalla con el color de fondo. |

### `background.gdshader`
**Uniforms:** `color_a` (morado oscuro `0.10, 0.08, 0.20`), `color_b` (morado medio `0.24, 0.13, 0.40`), `rect_pos` y `rect_size` (los fija `background.gd`: esquina y tamaño del rectángulo en el mundo). El shader calcula un `uv` de diseño `(rect_pos + UV * rect_size) / (1280, 720)`, que vale 0..1 dentro del área original y sigue fuera de ella, así que degradado, puntos y piso se ven igual que siempre y simplemente continúan en el espacio extra.
1. **Degradado ondulante:** mezcla `color_a` → `color_b` según `UV.y`, perturbado por `0.05 * sin(UV.x * 6 + TIME * 0.5)`, de modo que la frontera de color "respira".
2. **Puntos que titilan:** divide la pantalla en una cuadrícula de 16×9 celdas; en el centro de cada una dibuja un puntito (`smoothstep` sobre la distancia al centro) cuyo brillo oscila con `sin(TIME + id.x * 3.1 + id.y * 1.7)`: la fase depende de la celda, así que no parpadean todos a la vez. Aportan un 5 % de luz.
3. **Piso:** desde `UV.y = 0.80` mezcla el color hacia `color_a * 0.55` con un corte casi duro (`smoothstep(0.80, 0.81, ...)`).

### `shape.gdshader`
**Tamaños:** el círculo mide 0.80 de diámetro, el cuadrado 0.72 y el triángulo 0.80 de lado (`sd_triangle(q + vec2(0.0, 0.05), 0.40)`, ajustado para que no se vea más chico que las demás figuras).

**Uniforms:** `shape_type` (0 círculo, 1 cuadrado, 2 triángulo, 3 estrella, 4 corazón), `fill_color`, `old_color`, `wave` (0–1), `outline_color`, `outline` (grosor, 0.045), `selected` (0–1), `hover` (0–1; lo anima `shape.gd`).
- **SDFs:** `sd_circle`, `sd_box` (cuadrado con esquinas redondeadas, radio 0.06), `sd_triangle`, `sd_star5` (estrella de 5 puntas) y `sd_heart`, estas tres basadas en las fórmulas de Inigo Quilez. Las coordenadas se voltean en Y (`q = (p.x, -p.y)`) para que las figuras queden derechas, y cada una se desplaza/escala para quedar centrada y del mismo tamaño visual.
- **Onda de color:** el color nuevo se revela como un círculo que crece desde el centro: `reach = wave * 0.8`; el píxel muestra `fill_color` si está dentro del radio y `old_color` si no, con un borde suave de 0.1 (`smoothstep`). Con `wave >= 1.0` se salta el cálculo y muestra `fill_color` directo.
- **Contorno:** `inner` es el mismo SDF desplazado `outline` hacia dentro; la franja entre `inner` y la silueta es el contorno. Con `selected = 1`, el contorno se vuelve blanco (resaltado cuando un bote está cerca); el hover lo aclara hasta un 80 % (`max(selected, hover * 0.8)`).
- **Brillo:** una mancha de luz suave arriba a la izquierda (`shine`) suma 0.14 al color; además, un **destello** triangular durante la pintura (`0.35 * (1 - abs(wave * 2 - 1))`, máximo cuando `wave = 0.5`).
- **Hover:** con `hover > 0` el relleno se ilumina un 10 % y aparece un **halo blanco** justo fuera de la silueta (`glow = hover * 0.5 * (1 - smoothstep(0, 0.06, max(d, 0)))`, el mismo SDF visto desde fuera). El alfa final es `max(alpha, glow)` y el color se mezcla con blanco solo en proporción al halo (`alpha / max(a2, 0.001)`), para no ensuciar el antialiasing de los bordes cuando `hover = 0`.
- Se reutiliza tal cual para los botes de pintura (siempre `shape_type = 0`) y para la figura dentro del globo.

### `monster.gdshader`
**Uniforms:** `body_color`, `excite` (0–1: se agita), `squish` (−1 estirado … 1 aplastado), `idle_squish` (0.05) e `idle_speed` (2.4).
- **Silueta:** `slime_sd` une dos elipses (una angosta arriba, una ancha abajo) con `smin` (mínimo suave, `k = 0.5`) para dar forma de gominola con la punta redondeada y recorta la base con `smax` contra la línea del piso `FLOOR_Y = 0.64` (`k = 0.12`) para que el fondo quede plano. `ell_sd` es una aproximación barata del SDF de una elipse.
- **Squish que conserva el volumen:** `sy = clamp(1 − 0.32·squish + idle, 0.6, 1.4)` y `sx = 1 / sqrt(sy)`. La transformación está **anclada al piso** (`FLOOR_Y`), así el slime se aplasta contra el suelo sin despegarse. El latido constante `idle` es `idle_squish · sin(TIME · idle_speed)` y se suma un temblor rápido (`0.06 · excite · sin(TIME · 10)`); además la silueta ondula horizontalmente con `excite`.
- **Capas:** contorno claro (`d − 0.045`), borde (`rim`, el color mezclado un 42 % con blanco), relleno interior (más pequeño y desplazado, con degradado de arriba a abajo) y un **puntito blanco con halo** arriba como brillo.
- **Sombra:** una elipse suave en el piso, con alfa 0.25 y ancho proporcional a `sx`, que se compone con premultiplicación manual de alfa al final.
- **Cara:** se dibuja encima del relleno, en las mismas coordenadas deformadas `q`, así que **se aplasta y se estira junto con el cuerpo**. La controla `slime_face.gd` con estos uniforms (todos con un valor por defecto que equivale a la cara `IDLE`):

| Uniform | Rango | Efecto |
|---|---|---|
| `eye_open` | 0–1 | 0 = ojo reducido a una rayita (cerrado); 1 = ojo ovalado abierto. |
| `eye_happy` | 0–1 | Mezcla hacia el ojo feliz en arco `^`. |
| `eye_size` | ≈1–1.45 | Escala de los ojos. |
| `shine` | ≈1–2 | Tamaño de los brillos del ojo (alto = ojos llorosos/brillantes). |
| `brow` | −1 a 1 | Inclina el párpado: −1 triste (cae el lado externo), +1 enojado (cae el interno). |
| `blink` | 0–1 | Parpadeo; multiplica a `eye_open`. |
| `look` | vec2 | Desplaza ojos, mejillas y boca hacia donde mira. |
| `mouth_curve` | −1 a 1 | −1 ceño, 0 recta, 1 sonrisa. |
| `mouth_open` | 0–1 | 0 = línea; más = se abre entre dos curvas (aparece el interior rojo y, bien abierta, la lengua). |
| `mouth_width` | ≈0.45–1.15 | Ancho (0.45 da la "o" de sorpresa). |
| `blush` | 0–1 | Opacidad de las mejillas rosadas. |
| `tears` | 0–1 | Opacidad de las lágrimas (dos gotas que nacen bajo los ojos, caen y se desvanecen). |
| `sparkle` | 0–1 | Opacidad de tres destellos de cuatro puntas que titilan alrededor del slime (se dibujan en `p`, fuera del cuerpo, y no se deforman). |

  - **Colores de la cara:** ojos y boca son una versión oscura del color del cuerpo (`body_color × 0.26`, como en Slime Rancher); si el cuerpo ya es oscuro (p. ej. marrón) se acercan a un casi negro según su luminancia. La lengua es el color del cuerpo aclarado un 30 %.
  - `eye_face(e, side)` devuelve la máscara del ojo y la de sus brillos: un óvalo vertical (`ell_sd`) que se aplana al cerrar, recortado por un plano inclinado (`brow`) y mezclado con un arco (distancia a una parábola) según `eye_happy`; los brillos son un punto blanco grande arriba a la izquierda (crece con `shine`) y uno chico abajo a la derecha.
  - `tear_drop(e, side, ph)` dibuja una gota que sube su `t = fract(TIME · 0.7 + ph)` hacia abajo y se encoge y desvanece.
  - `star4(p, r)` es el destello de cuatro puntas (curva tipo astroide).
  - `mouth_face(m)` calcula la distancia a un **segmento curvo** (la parábola `top` entre las comisuras) que se estira hasta una segunda curva `bot` al abrir la boca, formando una "D": el borde de arriba se aplana al abrir (`mix(0.09, 0.045, mouth_open)`) y el de abajo es redondo. El grosor de la línea es el radio restado a esa distancia; la lengua es una elipse en el fondo recortada por el interior de la boca.
- Todos los colores salen de `body_color` (aclarado para el borde y el fondo pálido, oscurecido un 10 % para la parte inferior), por eso al cambiar de color solo hay que tocar un uniform.

### `bubble.gdshader`
**Uniforms:** `bubble_color` (blanco), `outline_color` (morado casi negro).
Un rectángulo redondeado centrado en (0, −0.12) con semitamaño (0.34, 0.22) y radio 0.12, más dos círculos pequeños (r = 0.07 y 0.045) abajo a la derecha que forman la cola del globo (hacia el slime). Se combinan con `min` (unión de SDF). El contorno se logra con un segundo `smoothstep` desplazado 0.02.

### `eraser.gdshader`
**Uniform:** `hover` (0–1; lo envía `eraser.gd`: el mayor entre el hover del ratón y el "restregado" sobre una figura).
Un rectángulo redondeado rotado −0.4 rad (la rotación se aplica a las coordenadas, no al nodo). Se divide en dos bandas verticales (rosa a la izquierda, azul a la derecha, corte en `q.x = 0.10`) separadas por una línea blanca fina; una luz suave en la parte superior le da volumen. Con `hover` sube un 25 % hacia blanco y el contorno pasa de morado oscuro a blanco.

### `paint_burst.gdshader`
**Uniforms:** `progress` (0–1, lo anima `paint_burst.gd`), `burst_color`.
- **Easing:** `e = 1 − (1 − progress)³` (salida cúbica) para que la expansión sea rápida al inicio y frene.
- **Anillo:** radio de 0.4 a 0.9, con grosor y opacidad que se reducen con `fade = 1 − progress`.
- **Chispas:** un bucle de 10 rombos (distancia L1: `|dx| + |dy|`), colocados cada 36° (`0.6283` rad) con un desfase de 0.3 rad; se alejan del centro con `e` y se encogen con `fade`. Se alternan entre blanco y `burst_color` según la paridad del índice (`mod(fi, 2.0)`), y la distancia final alterna también (0.65 / 0.85).

### `paint_drop.gdshader`
**Uniform:** `drop_color`.
Un círculo de radio 0.38 con un degradado radial (más oscuro, ×0.78, hacia el borde) y un brillo blanco pequeño arriba a la izquierda, en (−0.12, −0.12), que lo hace parecer una gota de pintura brillante.


### `icon.gdshader`
**Uniforms:** `icon` (entero 0–15: elige el dibujo; ver la tabla de [icons.gd](#iconsgd)) y `tint` (color del contorno o trazo principal; azul oscuro por defecto).
Un solo shader dibuja los 16 iconos de los menús con SDF; `fragment()` elige el icono con una cadena de `if (icon == N)`. Funciones auxiliares: `sd_box` / `sd_rbox` (caja con esquinas redondeadas), `sd_seg` (segmento con grosor), `sd_tri` (triángulo), `sd_star` (estrella de *n* puntas, de Inigo Quilez), `sparkle` (destello), `speaker` (la bocina, compartida por los iconos de sonido), `layer` (pinta una capa encima de lo que ya hay) y `filled` (forma con contorno `tint` y relleno de color). Los colores fijos (`C_GREEN`, `C_RED`, `C_YELLOW`, `C_PURPLE`, `C_SKY`, `C_WHITE`) dan el verde de la palomita y del *Jugar*, el rojo del tache, el dorado de las estrellas, etc. La flecha (13) se mece sola con `TIME`.

### `progress_dots.gdshader`
**Uniforms:** `rect_size` (tamaño del `ColorRect`, lo pasa `hud.gd`), `count` (cuántas bolitas), `filled` (cuántas están llenas) y `outline_color` (blanco).
Divide el rectángulo en `count` celdas iguales y dibuja en cada una un círculo (radio = lo que quepa menos 3 px) con contorno de 4 px. Las primeras `filled` son **doradas** con un brillito arriba a la izquierda y opacidad completa; las demás son morado oscuro y un poco translúcidas (0.9). Es el indicador de aciertos del HUD: al subir de nivel, `count` cambia a la meta del nuevo nivel.

### `transition.gdshader`
**Uniforms:** `progress` (0 = todo visible, 1 = todo tapado; lo anima `scene_manager.gd`), `rect_size` (tamaño real del `ColorRect`, que sigue a la ventana), `center` (centro del iris, por defecto el centro de la pantalla), `cover_color` (morado oscuro del fondo), `ring_color` (dorado) y `ring_width` (10 px).
Calcula el radio del "hueco" como `(1 − progress) · max_r`, donde `max_r` es la distancia del centro a la esquina más lejana, de modo que con `progress = 0` el hueco cubre toda la pantalla y con `1` se cierra del todo. La distancia con signo al borde del círculo (`d`, positiva fuera del hueco) da el alfa tapado (`smoothstep` con antialiasing por `fwidth`) y una franja dorada de `ring_width` px justo dentro de la zona tapada; el aro se apaga entre `progress` 0.85 y 1 para no dejar un punto al cerrarse. Con `progress ≥ 0.999` el alfa se fuerza a 1: sin eso quedaba un agujero de ~1 px en el centro (ahí `d ≈ 0` y el `smoothstep` da 0.5).
---

## Técnicas de animación usadas

**Suavizado exponencial (independiente de los FPS).** En lugar de `lerp(a, b, 0.2)`, se usa `lerp(a, b, 1.0 − exp(−k · delta))`: da el mismo resultado visual a 30 o a 144 FPS. Se usa en el seguimiento del ratón (`k = 24` en figuras, `30` en botes y borrador), en `excite` del slime (`k = 10`), en el hover del borrador (`k = 14`) y en el hover de las figuras de la bandeja (`k = 14`).

**Resortes subamortiguados.** Para la sensación de gelatina, `Shape`, `PaintBucket` y `Eraser` integran a mano (Euler semiimplícito):

```
vel += ((objetivo − valor) * rigidez − vel * amortiguación) * dt
valor += vel * dt
```

| Resorte | Rigidez | Amortiguación | Objetivo |
|---|---|---|---|
| Inclinación (`_sway`) | 170 | 7 | proporcional a la velocidad en X (máx. ±0.45 rad en figuras, ±0.5 en botes y borrador) |
| Estiramiento (`_stretch`, solo figuras) | 190 | 8 | proporcional a `|vx| − |vy|` (máx. ±0.2) |
| Levantada (`_lift`) | 220 | 12 | 0.12 al arrastrar figuras, `0.10 × _hover` sobre una plantilla, 0.25 con botes, 0.2 con el borrador, 0 en reposo |

Como la amortiguación es baja respecto a la rigidez, el valor **sobrepasa y oscila** antes de asentarse: ese temblor es la gelatina. Los golpes (al agarrar, soltar o pintar) se aplican sumando impulsos directamente a `*_vel`. `dt` se limita a `0.033` para que un salto de frame no haga explotar el resorte. Estos resortes solo modifican el `ColorRect` visual, nunca el `Area2D`, así la colisión no se deforma.

**Hover.** El feedback de las plantillas combina tres cosas sobre el mismo `visual`: el resorte `_lift` (crece con rebote), un meneo senoidal pequeño y un salto vertical de 8 px, todos escalados por `_hover` (0–1, suavizado exponencial). En el shader, `_hover` ilumina la figura y dibuja el halo. Al soltar el cursor, `_hover` baja a 0 y el resorte hace que la figura regrese con el mismo rebote.

**Caras por parámetros continuos.** La cara no cambia de dibujo: cada estado de ánimo (`SlimeFace.Mood`) es una tabla de ocho números y cada frame los uniforms se acercan a ella con el mismo suavizado exponencial (`k = 12`). Por eso al pasar de *excitado* a *feliz* los ojos se curvan y la boca se abre gradualmente en vez de saltar. Los gestos temporales se encadenan con `play([[mood, segundos], ...])` y el parpadeo y la mirada son capas aparte (`blink`, `look`) que se suman a cualquier estado.

**Tweens.** Se usan para animaciones de un solo disparo: apariciones con `TRANS_BACK` (rebote al entrar), sacudidas con `TRANS_ELASTIC`, y `tween_method` para animar uniforms de shaders (`wave`, `progress`, `body_color`).
