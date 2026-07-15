extends CanvasLayer

var esta_abierto = false

@onready var label_hp = $ColorRect/Panel/VBoxContainer/Label
@onready var lista_objetos = $ColorRect/Panel/VBoxContainer/ItemList

func _ready():
	# CRUCIAL: Este nodo SIEMPRE procesa, incluso si el juego está pausado
	process_mode = Node.PROCESS_MODE_ALWAYS
	
	# Iniciar oculto (por si acaso)
	visible = false
	
	# Configuración visual del ItemList
	lista_objetos.select_mode = ItemList.SELECT_SINGLE
	lista_objetos.allow_reselect = true
	lista_objetos.custom_minimum_size = Vector2(300, 150)

func _input(event):
	# Este print nos dirá si el inventario está "vivo" y escuchando
	if event.is_action_pressed("abrir_inventario"):
		print("INVENTARIO GLOBAL: Tecla E detectada")
		toggle_inventario()
		
	elif event.is_action_pressed("ui_accept") and esta_abierto:
		usar_objeto_seleccionado()
		
	elif event.is_action_pressed("ui_cancel") and esta_abierto:
		print("INVENTARIO GLOBAL: Cerrando con X/Escape")
		toggle_inventario()

func toggle_inventario():
	print("INVENTARIO: Cambiando estado. Antes era: ", esta_abierto)
	esta_abierto = !esta_abierto
	visible = esta_abierto
	
	if esta_abierto:
		actualizar_ui()
		get_tree().paused = true
		lista_objetos.grab_focus() # Darle el foco al teclado
	else:
		get_tree().paused = false
		
		# Si venimos del combate, avisar que el jugador terminó su acción
		if get_node_or_null("/root/CombatScene"):
			var combate = get_node("/root/CombatScene")
			combate.jugador_uso_objeto()

func actualizar_ui():
	label_hp.text = "BEN   LV 1   HP " + str(Global.ben_vida_actual) + " / " + str(Global.ben_vida_maxima)
	lista_objetos.clear()
	
	var hay_objetos = false
	for objeto in Global.inventario:
		var cantidad = Global.inventario[objeto]
		if cantidad > 0:
			lista_objetos.add_item(objeto + " x" + str(cantidad))
			hay_objetos = true
			
	if not hay_objetos:
		lista_objetos.add_item("(Vacío)")
		lista_objetos.set_item_disabled(0, true)
	else:
		lista_objetos.select(0) # Seleccionar el primero por defecto

func usar_objeto_seleccionado():
	var indices = lista_objetos.get_selected_items()
	if indices.is_empty(): return
		
	var indice = indices[0]
	var texto_objeto = lista_objetos.get_item_text(indice)
	var nombre_objeto = texto_objeto.split(" x")[0]
	
	if nombre_objeto == "(Vacío)": return

	if Global.usar_objeto(nombre_objeto):
		print("Usaste: ", nombre_objeto)
		actualizar_ui() # Refrescar la vida y cantidades al instante
