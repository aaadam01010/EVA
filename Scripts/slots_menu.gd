extends Control

@onready var label_titulo = $Label
@onready var btn_volver = $Button
@onready var slots_container = $ScrollContainer/ScrollContainer

var popup_texto_actual = null
var popup_confirmar_actual = null
var slot_pendiente: int = -1
var esta_cargando: bool = false

func _ready():
	print("🎮 SlotsMenu cargado. Modo: ", Global.modo_menu)
	
	if btn_volver:
		btn_volver.pressed.connect(_on_volver_pressed)
	
	if label_titulo:
		if Global.modo_menu == "nueva":
			label_titulo.text = "NUEVA PARTIDA"
		else:
			label_titulo.text = "CARGAR PARTIDA"
	
	_generar_slots()

func _generar_slots():
	for child in slots_container.get_children():
		child.queue_free()
	
	for i in range(1, SaveSystem.MAX_SLOTS + 1):
		var slot_info = SaveSystem.obtener_info_slot(i)
		var boton_slot = _crear_boton_slot(i, slot_info)
		slots_container.add_child(boton_slot)

func _crear_boton_slot(slot: int, info: Dictionary) -> Button:
	var boton = Button.new()
	boton.custom_minimum_size = Vector2(650, 100)
	
	if info.vacio:
		boton.text = "SLOT " + str(slot) + "\n[VACÍO]"
	else:
		var nombre_partida = info.nombre_partida
		var nombre_jugador = info.nombre_jugador
		var fecha = info.fecha_guardado
		var vida = str(info.vida_actual) + "/" + str(info.vida_maxima)
		
		boton.text = "SLOT " + str(slot) + ": " + nombre_partida + "\n" + \
					 "Jugador: " + nombre_jugador + " | Vida: " + vida + "\n" + \
					 "Guardado: " + fecha
	
	boton.pressed.connect(_on_slot_pressed.bind(slot, info.vacio))
	return boton

func _on_slot_pressed(slot: int, esta_vacio: bool):
	if esta_cargando:
		return
		
	print("🎯 Slot ", slot, " seleccionado. ¿Vacío? ", esta_vacio, " | Modo: ", Global.modo_menu)
	
	if Global.modo_menu == "cargar":
		if esta_vacio:
			print("⚠️ No se puede cargar un slot vacío")
		else:
			esta_cargando = true
			print("📂 Cargando partida del slot ", slot)
			Global.slot_actual = slot
			SaveSystem.cargar_partida(slot)
	
	elif Global.modo_menu == "nueva":
		if esta_vacio:
			slot_pendiente = slot
			_mostrar_popup_texto("Escribe un nombre para tu partida:")
		else:
			slot_pendiente = slot
			_mostrar_popup_confirmacion("El SLOT " + str(slot) + " ya tiene una partida.\n¿Quieres sobrescribirla?")

func _mostrar_popup_texto(pregunta: String):
	var escena_popup = load("res://Scenes/PopupTexto.tscn").instantiate()
	add_child(escena_popup)
	escena_popup.configurar(pregunta)
	escena_popup.texto_confirmado.connect(_on_nombre_partida_confirmado)
	escena_popup.cancelado.connect(_on_popup_cancelado)
	popup_texto_actual = escena_popup

func _mostrar_popup_confirmacion(mensaje: String):
	var escena_popup = load("res://Scenes/PopupConfirmar.tscn").instantiate()
	add_child(escena_popup)
	escena_popup.configurar(mensaje)
	escena_popup.confirmado.connect(_on_confirmar_sobrescribir)
	escena_popup.cancelado.connect(_on_popup_cancelado)
	popup_confirmar_actual = escena_popup

func _on_nombre_partida_confirmado(nombre: String):
	print("✅ Nombre confirmado: ", nombre)
	
	if slot_pendiente == -1:
		return
	
	print("⚙️ 1. Inicializando variables globales...")
	Global.nombre_jugador = "Ben"
	Global.ben_vida_actual = Global.ben_vida_maxima
	Global.historia_avanzada = "inicio"
	Global.inventario = {"Refresco": 2, "Vendaje": 1}
	Global.slot_actual = slot_pendiente
	Global.ya_vio_cutscene = false
	
	print("⚙️ 2. Guardando partida...")
	SaveSystem.guardar_partida(slot_pendiente, nombre)
	
	print("⚙️ 3. Preparando datos de la cutscene en Global...")
	Global.preparar_cutscene_inicial()
	
	print("⚙️ 4. Intentando cambiar a la escena de la Cutscene...")
	
	# ⚠️ IMPORTANTE: Verifica en tu panel de "Sistema de Archivos" (abajo a la izquierda) 
	# dónde guardaste realmente Cutscene.tscn. 
	# Si está en la raíz, cambia esto a: "res://Cutscene.tscn"
	var ruta_cutscene = "res://Scenes/Cutscene.tscn"
	print("⚙️ 5. Ruta objetivo: ", ruta_cutscene)
	
	get_tree().change_scene_to_file(ruta_cutscene)
	
	print("⚙️ 6. Comando de cambio de escena enviado. Si no ves la cutscene, la ruta del paso 5 es incorrecta.")
func _on_confirmar_sobrescribir():
	print("🗑️ Confirmando sobrescritura del slot ", slot_pendiente)
	SaveSystem.borrar_partida(slot_pendiente)
	_mostrar_popup_texto("Escribe un nombre para tu nueva partida:")

func _on_popup_cancelado():
	print("❌ Popup cancelado")
	slot_pendiente = -1

func _on_volver_pressed():
	print("↩️ Volviendo al menú principal")
	get_tree().change_scene_to_file("res://Scenes/MainMenu.tscn")
