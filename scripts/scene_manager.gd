class_name SceneManager
extends Node
## Administrador de escenas. Es la escena raíz del juego (scenes/app.tscn) y NUNCA se
## descarga: en vez de usar get_tree().change_scene_to_file() (que destruye la escena actual
## y monta la siguiente), cada pantalla del juego (splash, menú, niveles, partida) se
## instancia como hija de `Content`, y al cambiar se quita la anterior y se pone la nueva en
## el mismo frame, sin que exista nunca un árbol sin escena.
##
## Cada cambio (`SceneManager.change_scene(ruta)`) hace:
##   1. Cierra un iris (shaders/transition.gdshader) que tapa la pantalla.
##   2. Muestra la pantalla de carga (slime que rebota + bolitas de progreso) mientras la
##      escena nueva se carga en un hilo (ResourceLoader.load_threaded_*).
##   3. Quita la escena vieja e instancia la nueva en el mismo frame.
##   4. Abre el iris para revelar la escena nueva.
## Mientras dura, el viewport ignora el input (no se pueden dar clics a la escena que sale).
##
## Si una escena se ejecuta sola desde el editor (F6) no hay SceneManager: change_scene()
## cae a get_tree().change_scene_to_file(), así que todo sigue funcionando.

## Primera escena que se muestra al arrancar
@export_file("*.tscn") var first_scene := "res://scenes/splash.tscn"

const IRIS_SHADER := preload("res://shaders/transition.gdshader")
const DOTS_SHADER := preload("res://shaders/progress_dots.gdshader")
const COVER_COLOR := Color(0.10, 0.08, 0.20)   # el color_a del fondo del juego
const CLOSE_TIME := 0.38
const OPEN_TIME := 0.45
## Tiempo mínimo (s) que se ve la pantalla de carga, para que no parpadee si la escena carga al instante
const MIN_LOADING := 0.45
const DOT_COUNT := 6
const DOT_SIZE := 48.0
const SLIME_SIZE := 150.0
## Cuánto rebota el slime (s) en la despedida antes de desaparecer
const BYE_TIME := 1.1

## La instancia viva (null si el juego se lanzó desde otra escena)
static var instance: SceneManager = null
## La escena que se está mostrando ahora (sustituye a get_tree().current_scene)
static var current: Node = null

var _content: Node
var _iris: ColorRect
var _iris_mat: ShaderMaterial
var _loading: Control
var _slime: ColorRect
var _dots: ColorRect
var _dots_mat: ShaderMaterial
var _busy := false
var _bounce := true   # el slime de la pantalla de carga rebota (se apaga en la despedida)
var _t := 0.0


## Cambia a la escena `path` con transición y pantalla de carga.
## min_loading = segundos mínimos de pantalla de carga.
static func change_scene(path: String, min_loading: float = MIN_LOADING) -> void:
	if instance == null or not is_instance_valid(instance):
		(Engine.get_main_loop() as SceneTree).change_scene_to_file(path)
		return
	instance._change(path, min_loading)


## Cierra el juego con una animación de despedida (iris + el slime se despide y desaparece).
## Sin SceneManager (escena lanzada sola desde el editor) cierra directo.
static func quit_game() -> void:
	if instance == null or not is_instance_valid(instance):
		(Engine.get_main_loop() as SceneTree).quit()
		return
	instance._quit()


## true mientras hay una transición en curso
static func is_changing() -> bool:
	return instance != null and instance._busy


func _ready() -> void:
	instance = self
	process_mode = Node.PROCESS_MODE_ALWAYS
	_content = Node.new()
	_content.name = "Content"
	add_child(_content)
	_build_overlay()

	# La primera escena entra directa (ella misma se anima desde negro)
	var packed := load(first_scene) as PackedScene
	_content.add_child(packed.instantiate())
	current = _content.get_child(0)


func _exit_tree() -> void:
	if instance == self:
		instance = null
		current = null


func _process(delta: float) -> void:
	if not _loading.visible or not _bounce:
		return
	_t += delta
	# El slime de la pantalla de carga rebota y se aplasta al caer
	var b := absf(sin(_t * 4.5))
	_slime.position.y = _slime.get_meta("base_y") - b * 56.0
	_slime.scale = Vector2(1.0 + (1.0 - b) * 0.14, 1.0 - (1.0 - b) * 0.14)


## Capa por encima de todo: el iris y la pantalla de carga (por código, sin escena)
func _build_overlay() -> void:
	var layer := CanvasLayer.new()
	layer.layer = 100
	add_child(layer)

	_iris = ColorRect.new()
	_iris.set_anchors_preset(Control.PRESET_FULL_RECT)
	_iris.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_iris_mat = ShaderMaterial.new()
	_iris_mat.shader = IRIS_SHADER
	_iris_mat.set_shader_parameter("cover_color", COVER_COLOR)
	_iris.material = _iris_mat
	_iris.visible = false
	_iris.resized.connect(func(): _iris_mat.set_shader_parameter("rect_size", _iris.size))
	layer.add_child(_iris)

	# Pantalla de carga: sin texto (los niños aún no leen). Slime que rebota + bolitas
	_loading = Control.new()
	_loading.set_anchors_preset(Control.PRESET_FULL_RECT)
	_loading.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_loading.visible = false
	layer.add_child(_loading)

	var box := CenterContainer.new()
	box.set_anchors_preset(Control.PRESET_FULL_RECT)
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_loading.add_child(box)

	var col := VBoxContainer.new()
	col.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_theme_constant_override("separation", 40)
	col.alignment = BoxContainer.ALIGNMENT_CENTER
	box.add_child(col)

	# Hueco para el slime (el rebote lo hace _process sobre este contenedor)
	var slot := Control.new()
	slot.custom_minimum_size = Vector2(SLIME_SIZE, SLIME_SIZE + 60.0)
	slot.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_child(slot)
	_slime = Icons.make(Icons.SLIME, SLIME_SIZE, Color(1, 1, 1))
	_slime.position = Vector2(0.0, 60.0)
	_slime.pivot_offset = Vector2(SLIME_SIZE / 2.0, SLIME_SIZE)
	_slime.set_meta("base_y", 60.0)
	slot.add_child(_slime)

	_dots = ColorRect.new()
	_dots.custom_minimum_size = Vector2(DOT_COUNT * DOT_SIZE, DOT_SIZE)
	_dots.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_dots_mat = ShaderMaterial.new()
	_dots_mat.shader = DOTS_SHADER
	_dots_mat.set_shader_parameter("count", float(DOT_COUNT))
	_dots_mat.set_shader_parameter("rect_size", Vector2(DOT_COUNT * DOT_SIZE, DOT_SIZE))
	_dots.material = _dots_mat
	col.add_child(_dots)


func _set_iris(v: float) -> void:
	_iris_mat.set_shader_parameter("progress", v)


func _animate_iris(from: float, to: float, time: float, ease_type: Tween.EaseType) -> void:
	var t := create_tween()
	t.tween_method(_set_iris, from, to, time).set_trans(Tween.TRANS_CUBIC).set_ease(ease_type)
	await t.finished


func _set_loading_visible(value: bool) -> void:
	if value:
		_t = 0.0
		_loading.modulate.a = 0.0
		_loading.visible = true
		create_tween().tween_property(_loading, "modulate:a", 1.0, 0.15)
	else:
		var t := create_tween()
		t.tween_property(_loading, "modulate:a", 0.0, 0.15)
		await t.finished
		_loading.visible = false


func _change(path: String, min_loading: float) -> void:
	if _busy:
		return
	_busy = true
	_bounce = true
	_dots.visible = true
	_slime.scale = Vector2.ONE
	get_viewport().set_disable_input(true)   # nada de clics a la escena que se va

	# 1) Se cierra el iris
	_set_iris(0.0)
	_iris.visible = true
	_iris.mouse_filter = Control.MOUSE_FILTER_STOP
	await _animate_iris(0.0, 1.0, CLOSE_TIME, Tween.EASE_IN)

	# 2) Pantalla de carga mientras la escena nueva se carga en un hilo
	_set_loading_visible(true)
	_dots_mat.set_shader_parameter("filled", 0.0)
	var packed: PackedScene = await _load(path, min_loading)

	# 3) Se quita la escena vieja y se instancia la nueva, en el mismo frame
	var old := current
	var scene: Node = null
	if packed != null:
		scene = packed.instantiate()
	if is_instance_valid(old):
		_content.remove_child(old)
		old.queue_free()
	if scene != null:
		_content.add_child(scene)
		current = scene
	else:
		push_error("SceneManager: no se pudo cargar " + path)
		current = null

	# La escena nueva dibuja un par de frames tapada (acomoda cámara, fondo, etc.)
	await get_tree().process_frame
	await get_tree().process_frame

	# 4) Se abre el iris
	Sound.play("whoosh", 1.2, -6.0)
	_set_loading_visible(false)
	await _animate_iris(1.0, 0.0, OPEN_TIME, Tween.EASE_OUT)
	_iris.visible = false
	_iris.mouse_filter = Control.MOUSE_FILTER_IGNORE
	get_viewport().set_disable_input(false)
	_busy = false


## Despedida: la música se apaga, se cierra el iris, el slime rebota, se encoge con un destello
## y recién entonces se cierra el juego.
func _quit() -> void:
	if _busy:
		return
	_busy = true
	get_viewport().set_disable_input(true)
	Sound.stop_music(0.9)

	_set_iris(0.0)
	_iris.visible = true
	_iris.mouse_filter = Control.MOUSE_FILTER_STOP
	await _animate_iris(0.0, 1.0, CLOSE_TIME + 0.1, Tween.EASE_IN)

	_dots.visible = false          # no hay nada que cargar: solo el slime
	_bounce = true
	_set_loading_visible(true)
	Sound.play("happy")
	await get_tree().create_timer(BYE_TIME).timeout

	# Se encoge hasta desaparecer (el pivote está en sus pies) con un destello
	_bounce = false
	Sound.play("pop")
	var sparkle := Icons.make(Icons.SPARKLE, 240.0, Color(1, 1, 1))
	sparkle.pivot_offset = sparkle.size / 2.0
	sparkle.position = _slime.get_global_rect().get_center() - sparkle.size / 2.0
	sparkle.scale = Vector2.ONE * 0.2
	_loading.add_child(sparkle)
	var t := create_tween().set_parallel(true)
	t.tween_property(_slime, "scale", Vector2.ZERO, 0.4) \
		.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)
	t.tween_property(sparkle, "scale", Vector2.ONE * 1.3, 0.5).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	t.tween_property(sparkle, "modulate:a", 0.0, 0.5).set_delay(0.15)
	await t.finished
	await get_tree().create_timer(0.2).timeout
	get_tree().quit()


## Carga la escena en un hilo y actualiza las bolitas. Dura al menos `min_loading` segundos.
func _load(path: String, min_loading: float) -> PackedScene:
	var use_thread := ResourceLoader.load_threaded_request(path) == OK
	var t0 := Time.get_ticks_msec()
	var progress := []
	while true:
		var elapsed := float(Time.get_ticks_msec() - t0) / 1000.0
		var real := 1.0
		var done := true
		if use_thread:
			var status := ResourceLoader.load_threaded_get_status(path, progress)
			if status == ResourceLoader.THREAD_LOAD_FAILED or status == ResourceLoader.THREAD_LOAD_INVALID_RESOURCE:
				use_thread = false   # se intenta cargar normal más abajo
			else:
				real = progress[0] if progress.size() > 0 else 0.0
				done = status == ResourceLoader.THREAD_LOAD_LOADED
		# Las bolitas avanzan con lo que se haya cargado, sin pasarse del tiempo mínimo
		var shown := minf(real, elapsed / maxf(min_loading, 0.01))
		_dots_mat.set_shader_parameter("filled", shown * DOT_COUNT)
		if done and elapsed >= min_loading:
			break
		await get_tree().process_frame
	_dots_mat.set_shader_parameter("filled", float(DOT_COUNT))
	if use_thread:
		return ResourceLoader.load_threaded_get(path) as PackedScene
	return load(path) as PackedScene
