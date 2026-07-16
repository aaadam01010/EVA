extends Node

# Ruta donde se guardarán los archivos (user:// es la carpeta del usuario)
const SAVE_PATH = "user://save_slot_"
const MAX_SLOTS = 3 # Número máximo de partidas guardadas

# Datos que se guardarán
var datos_guardado: Dictionary = {}

# ==========================================
# FUNCIÓN PARA GUARDAR
# ==========================================
func guardar_partida(slot: int):
	print("Guardando partida en slot ", slot, "...")
	
	# Recopilar todos los datos actuales del juego
	datos_guardado = {
		"slot": slot,
		"nombre_jugador": Global.nombre_jugador,
		"vida_actual": Global.ben_vida_actual,
		"vida_maxima": Global.ben_vida_maxima,
		"posicion_x": _obtener_posicion_jugador().x,
		"posicion_y": _obtener_posicion_jugador().y,
		"escena_actual": get_tree().current_scene.scene_file_path,
		"historia_avanzada": Global.historia_avanzada,
		"inventario": Global.inventario.duplicate() # .duplicate() para copiar el diccionario
	}
	
	# Convertir el diccionario a texto JSON
	var json_texto = JSON.stringify(datos_guardado, "\t") # "\t" para que se vea bonito
	
	# Crear el archivo
	var archivo = FileAccess.open(SAVE_PATH + str(slot) + ".json", FileAccess.WRITE)
	
	if archivo:
		archivo.store_string(json_texto)
		print("✅ Partida guardada correctamente en slot ", slot)
	else:
		print("❌ Error al guardar la partida")

# ==========================================
# FUNCIÓN PARA CARGAR
# ==========================================
func cargar_partida(slot: int) -> bool:
	print("📂 Cargando partida del slot ", slot, "...")
	
	var ruta_archivo = SAVE_PATH + str(slot) + ".json"
	
	# Verificar si el archivo existe
	if not FileAccess.file_exists(ruta_archivo):
		print("⚠️ No existe partida guardada en slot ", slot)
		return false
	
	# Leer el archivo
	var archivo = FileAccess.open(ruta_archivo, FileAccess.READ)
	var json_texto = archivo.get_as_text()
	
	# Convertir el texto JSON a diccionario
	var json = JSON.new()
	var error = json.parse(json_texto)
	
	if error != OK:
		print("❌ Error al leer el archivo de guardado")
		return false
	
	datos_guardado = json.data
	
	# Aplicar los datos cargados al juego
	_aplicar_datos_guardados()
	
	print("✅ Partida cargada correctamente")
	return true

# ==========================================
# APLICAR LOS DATOS CARGADOS
# ==========================================
func _aplicar_datos_guardados():
	# Restaurar nombre del jugador
	Global.nombre_jugador = datos_guardado.get("nombre_jugador", "Ben")
	
	# Restaurar vida
	Global.ben_vida_actual = datos_guardado.get("vida_actual", 100)
	Global.ben_vida_maxima = datos_guardado.get("vida_maxima", 100)
	
	# Restaurar historia
	Global.historia_avanzada = datos_guardado.get("historia_avanzada", "inicio")
	
	# Restaurar inventario
	Global.inventario = datos_guardado.get("inventario", {})
	
	# Cambiar a la escena donde estaba el jugador
	var escena = datos_guardado.get("escena_actual", "res://Scenes/main.tscn")
	get_tree().change_scene_to_file(escena)
	
	# NOTA: La posición del jugador se aplicará en el _ready() de la escena del jugador
	# (porque necesitamos esperar a que la escena cargue completamente)

# ==========================================
# OBTENER POSICIÓN DEL JUGADOR
# ==========================================
func _obtener_posicion_jugador() -> Vector2:
	var jugador = get_tree().get_first_node_in_group("player")
	if jugador:
		return jugador.global_position
	return Vector2.ZERO

# ==========================================
# VERIFICAR SI EXISTE UNA PARTIDA
# ==========================================
func existe_partida(slot: int) -> bool:
	return FileAccess.file_exists(SAVE_PATH + str(slot) + ".json")

# ==========================================
# BORRAR UNA PARTIDA
# ==========================================
func borrar_partida(slot: int):
	var ruta_archivo = SAVE_PATH + str(slot) + ".json"
	if FileAccess.file_exists(ruta_archivo):
		DirAccess.remove_absolute(ruta_archivo)
		print("🗑️ Partida del slot ", slot, " borrada")
