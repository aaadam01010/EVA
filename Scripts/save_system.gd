extends Node

const SAVE_PATH = "user://save_slot_"
const MAX_SLOTS = 10

var datos_guardado: Dictionary = {}

func guardar_partida(slot: int, nombre_partida: String = ""):
	print("💾 Guardando partida en slot ", slot, "...")
	
	if nombre_partida == "":
		if existe_partida(slot):
			var datos_existentes = _leer_datos_slot(slot)
			nombre_partida = datos_existentes.get("nombre_partida", "Partida " + str(slot))
		else:
			nombre_partida = "Partida " + str(slot)
	
	datos_guardado = {
		"slot": slot,
		"nombre_partida": nombre_partida,
		"nombre_jugador": Global.nombre_jugador,
		"vida_actual": Global.ben_vida_actual,
		"vida_maxima": Global.ben_vida_maxima,
		"posicion_x": _obtener_posicion_jugador().x,
		"posicion_y": _obtener_posicion_jugador().y,
		"escena_actual": get_tree().current_scene.scene_file_path,
		"historia_avanzada": Global.historia_avanzada,
		"inventario": Global.inventario.duplicate(),
		"fecha_guardado": Time.get_datetime_string_from_system()
	}
	
	var json_texto = JSON.stringify(datos_guardado, "\t")
	var archivo = FileAccess.open(SAVE_PATH + str(slot) + ".json", FileAccess.WRITE)
	
	if archivo:
		archivo.store_string(json_texto)
		print("✅ Partida guardada: ", nombre_partida)
	else:
		print("❌ Error al guardar la partida")

func cargar_partida(slot: int) -> bool:
	print("📂 Cargando partida del slot ", slot, "...")
	
	if not existe_partida(slot):
		print("⚠️ No existe partida guardada en slot ", slot)
		return false
	
	datos_guardado = _leer_datos_slot(slot)
	_aplicar_datos_guardados()
	
	print("✅ Partida cargada correctamente")
	return true

func _leer_datos_slot(slot: int) -> Dictionary:
	var ruta_archivo = SAVE_PATH + str(slot) + ".json"
	if not FileAccess.file_exists(ruta_archivo):
		return {}
	
	var archivo = FileAccess.open(ruta_archivo, FileAccess.READ)
	var json_texto = archivo.get_as_text()
	
	var json = JSON.new()
	var error = json.parse(json_texto)
	if error != OK:
		return {}
	
	return json.data

func obtener_info_slot(slot: int) -> Dictionary:
	if not existe_partida(slot):
		return {"vacio": true}
	
	var datos = _leer_datos_slot(slot)
	return {
		"vacio": false,
		"nombre_partida": datos.get("nombre_partida", "Sin nombre"),
		"nombre_jugador": datos.get("nombre_jugador", "Ben"),
		"historia_avanzada": datos.get("historia_avanzada", "inicio"),
		"fecha_guardado": datos.get("fecha_guardado", "Fecha desconocida"),
		"vida_actual": datos.get("vida_actual", 100),
		"vida_maxima": datos.get("vida_maxima", 100)
	}

func _aplicar_datos_guardados():
	Global.nombre_jugador = datos_guardado.get("nombre_jugador", "Ben")
	Global.ben_vida_actual = datos_guardado.get("vida_actual", 100)
	Global.ben_vida_maxima = datos_guardado.get("vida_maxima", 100)
	Global.historia_avanzada = datos_guardado.get("historia_avanzada", "inicio")
	Global.inventario = datos_guardado.get("inventario", {})
	
	Global.posicion_guardada_x = datos_guardado.get("posicion_x", 0.0)
	Global.posicion_guardada_y = datos_guardado.get("posicion_y", 0.0)
	
	# Cambiado a Ben_Room.tscn como escena predeterminada
	var escena = datos_guardado.get("escena_actual", "res://Scenes/Ben_Room.tscn")
	
	# Blindaje contra escenas de menú
	if "Menu" in escena or "Slots" in escena or "MainMenu" in escena:
		print("⚠️ Guardado en menú detectado. Forzando carga al mapa principal.")
		# Cambiado también aquí para reorientar a la nueva escena
		escena = "res://Scenes/Ben_Room.tscn"
		
	Global.cargando_partida = true
	
	print("🔄 Teletransportando a: ", escena)
	get_tree().change_scene_to_file(escena)

func _obtener_posicion_jugador() -> Vector2:
	var jugador = get_tree().get_first_node_in_group("player")
	if jugador:
		return jugador.global_position
	return Vector2.ZERO

func existe_partida(slot: int) -> bool:
	return FileAccess.file_exists(SAVE_PATH + str(slot) + ".json")

func borrar_partida(slot: int):
	var ruta_archivo = SAVE_PATH + str(slot) + ".json"
	if FileAccess.file_exists(ruta_archivo):
		DirAccess.remove_absolute(ruta_archivo)
		print("🗑️ Partida del slot ", slot, " borrada")
