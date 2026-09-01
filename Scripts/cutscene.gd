extends CanvasLayer # <--- ESTA LÍNEA ES LA CLAVE, NO LA BORRES

@onready var imagen = $ImagenCutscene
@onready var label_texto = $CajaTexto/LabelTexto

var slides: Array = []
var slide_actual: int = 0
var tween_texto: Tween

func _ready():
	print("🚨 1. CUTSCENE _ready() EJECUTADO 🚨")
	get_tree().paused = false
	self.visible = true
	Global.en_cutscene = true
	
	slides = Global.cutscene_slides.duplicate()
	if slides.is_empty():
		_terminar_cutscene()
		return
		
	print("🚨 2. Mostrando slide 0 de ", slides.size(), " 🚨")
	_mostrar_slide(0)

func _input(event):
	if event.is_action_pressed("ui_accept"):
		# Si el texto aún se está escribiendo, saltar animación y mostrarlo completo
		if tween_texto and tween_texto.is_running():
			tween_texto.kill()
			label_texto.visible_ratio = 1.0
		else:
			_siguiente_slide()

func _mostrar_slide(indice: int):
	if indice >= slides.size():
		_terminar_cutscene()
		return
	
	slide_actual = indice
	var slide = slides[indice]
	
	if slide.has("imagen") and slide.imagen != "" and ResourceLoader.exists(slide.imagen):
		imagen.texture = load(slide.imagen)
		imagen.visible = true
		
		# ESCALADO AUTOMÁTICO
		var viewport_size = get_viewport().get_visible_rect().size
		var image_size = imagen.texture.get_size()
		var scale_factor = min(viewport_size.x / image_size.x, viewport_size.y / image_size.y) * 0.6
		imagen.scale = Vector2(scale_factor, scale_factor)
	else:
		imagen.visible = false
		
	label_texto.text = slide.texto
	_animar_texto()

func _animar_texto():
	# Cancelar animación anterior si existe
	if tween_texto:
		tween_texto.kill()
		
	label_texto.visible_ratio = 0.0
	
	# Calcula la duración total basada en 0.03 segundos por carácter
	var duracion = label_texto.text.length() * 0.03
	
	tween_texto = create_tween()
	tween_texto.tween_property(label_texto, "visible_ratio", 1.0, duracion)

func _siguiente_slide():
	_mostrar_slide(slide_actual + 1)

func _terminar_cutscene():
	print("🚨 3. CUTSCENE TERMINADA. CARGANDO EL MAPA... 🚨")
	Global.en_cutscene = false
	Global.ya_vio_cutscene = true
	get_tree().paused = false
	
	if has_node("/root/InventarioGlobal"):
		var inv = get_node("/root/InventarioGlobal")
		inv.visible = false
		inv.esta_abierto = false
		
	# Ruta directa fija (evita fallos de lectura en proyectos exportados)
	var ruta_mapa = "res://Scenes/Ben_Room.tscn"
			
	print("🚨 4. Cargando mapa: ", ruta_mapa, " 🚨")
	get_tree().change_scene_to_file(ruta_mapa)
	
