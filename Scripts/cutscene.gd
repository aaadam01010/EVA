extends CanvasLayer # <--- ESTA LÍNEA ES LA CLAVE, NO LA BORRES

@onready var imagen = $ImagenCutscene
@onready var label_texto = $CajaTexto/LabelTexto

var slides: Array = []
var slide_actual: int = 0
var texto_completo: String = ""
var caracteres_mostrados: int = 0
var escribiendo: bool = false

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
		if escribiendo:
			label_texto.text = texto_completo
			escribiendo = false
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
		
		# ESCALADO AUTOMÁTICO: Ajusta la imagen para que ocupe bien la pantalla
		var viewport_size = get_viewport().get_visible_rect().size
		var image_size = imagen.texture.get_size()
		var scale_factor = min(viewport_size.x / image_size.x, viewport_size.y / image_size.y) *  0.6
		imagen.scale = Vector2(scale_factor, scale_factor)
	else:
		imagen.visible = false
		
	texto_completo = slide.texto
	caracteres_mostrados = 0
	label_texto.text = ""
	escribiendo = true
	
	_escribir_texto()

func _escribir_texto():
	if caracteres_mostrados < texto_completo.length():
		caracteres_mostrados += 1
		label_texto.text = texto_completo.substr(0, caracteres_mostrados)
		get_tree().create_timer(0.03).timeout.connect(_escribir_texto)
	else:
		escribiendo = false

func _siguiente_slide():
	_mostrar_slide(slide_actual + 1)

func _terminar_cutscene():
	print("🚨 3. CUTSCENE TERMINADA. BUSCANDO EL MAPA... 🚨")
	Global.en_cutscene = false
	Global.ya_vio_cutscene = true
	get_tree().paused = false
	
	if has_node("/root/InventarioGlobal"):
		var inv = get_node("/root/InventarioGlobal")
		inv.visible = false
		inv.esta_abierto = false
		
	# Búsqueda específica: buscamos "mainscene" para evitar que cargue el MainMenu
	var dir = DirAccess.open("res://Scenes")
	var ruta_mapa = "res://Scenes/MainScene.tscn" # Valor por defecto seguro
	
	if dir:
		dir.list_dir_begin()
		var archivo = dir.get_next()
		while archivo != "":
			if archivo.to_lower().contains("mainscene") and archivo.ends_with(".tscn"):
				ruta_mapa = "res://Scenes/" + archivo
				break
			archivo = dir.get_next()
			
	print("🚨 4. Cargando mapa encontrado: ", ruta_mapa, " 🚨")
	get_tree().change_scene_to_file(ruta_mapa)
