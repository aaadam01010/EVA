extends Node

# ==========================================
# 🎭 VARIABLES PRINCIPALES DE LA HISTORIA (VILL)
# ==========================================
var vill_took_pills: bool = false # Decisión crítica del Día 1
var bedroom_unlocked: bool = false
var desayuno_hecho: bool = false
var pills_decision_made: bool = false

# ==========================================
# 🧑 VARIABLES DE ESTADO DEL JUGADOR (VILL)
# ==========================================
# Nota: Se mantiene el prefijo "ben_" para no romper tus scripts de combate/UI existentes.
var ben_vida_maxima: int = 100
var ben_vida_actual: int = 100
var ben_ataque_base: int = 25
var ben_defensa_base: int = 5
var ben_defendiendo: bool = false

# ==========================================
# 📈 SISTEMA DE NIVELES Y EXPERIENCIA
# ==========================================
var xp_actual: int = 0
var xp_para_siguiente_nivel: int = 50
var nivel_actual: int = 1

func añadir_xp(cantidad: int):
	xp_actual += cantidad
	print("✅ +" + str(cantidad) + " XP | Total: " + str(xp_actual) + "/" + str(xp_para_siguiente_nivel))
	
	while xp_actual >= xp_para_siguiente_nivel:
		subir_de_nivel()

func subir_de_nivel():
	xp_actual -= xp_para_siguiente_nivel
	nivel_actual += 1
	
	ben_vida_maxima += 20
	ben_vida_actual = ben_vida_maxima
	ben_ataque_base += 5
	ben_defensa_base += 2
	
	xp_para_siguiente_nivel = int(xp_para_siguiente_nivel * 1.5)
	
	print("🎉 ¡NIVEL " + str(nivel_actual) + "!")
	print("   Vida: " + str(ben_vida_actual) + "/" + str(ben_vida_maxima))
	print("   Ataque: " + str(ben_ataque_base))
	print("   Defensa: " + str(ben_defensa_base))

# ==========================================
# 🎒 SISTEMA DE INVENTARIO
# ==========================================
var inventario: Dictionary = {
	"Refresco": 2,
	"Vendaje": 1
}

func añadir_objeto(nombre: String, cantidad: int = 1):
	if inventario.has(nombre):
		inventario[nombre] += cantidad
	else:
		inventario[nombre] = cantidad

func usar_objeto(nombre: String) -> bool:
	if inventario.has(nombre) and inventario[nombre] > 0:
		inventario[nombre] -= 1
		
		if nombre == "Refresco":
			ben_vida_actual += 30
		elif nombre == "Vendaje":
			ben_vida_actual += 15
			
		if ben_vida_actual > ben_vida_maxima:
			ben_vida_actual = ben_vida_maxima
			
		return true
	return false

# ==========================================
# 🐉 VARIABLES DE ESTADO DEL ENEMIGO Y COMBATE
# ==========================================
var enemigo_vida_maxima: int = 100
var enemigo_vida_actual: int = 100
var enemigo_nombre: String = ""
var enemigo_sprite_ruta: String = ""
var enemigo_ataque_base: int = 20
var escena_anterior: String = ""

func iniciar_batalla(nombre: String, vida: int, sprite: String, escena_actual: String):
	enemigo_nombre = nombre
	enemigo_vida_maxima = vida
	enemigo_vida_actual = vida
	enemigo_sprite_ruta = sprite
	escena_anterior = escena_actual
	ben_defendiendo = false 
	get_tree().call_deferred("change_scene_to_file", "res://Scenes/battle.tscn")

# ==========================================
# 🛡️ CONTROL DE INTERFAZ Y MENÚ
# ==========================================
var ui_bloquea_controles: bool = false
var modo_menu: String = "cargar" # "cargar" o "nueva"
var slot_actual: int = 1
var nombre_jugador: String = "Vill" # Actualizado a Vill
var historia_avanzada: String = "inicio"

# ==========================================
# 💾 SISTEMA DE GUARDADO JSON (MODERNO)
# ==========================================
const SAVE_PATH = "user://vill_savegame.json"

func save_game():
	var save_data = {
		"vill_took_pills": vill_took_pills,
		"current_scene": get_tree().current_scene.scene_file_path,
		"player_pos_x": get_tree().get_first_node_in_group("player").global_position.x,
		"player_pos_y": get_tree().get_first_node_in_group("player").global_position.y
	}
	
	var json_string = JSON.stringify(save_data, "\t")
	var file = FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	
	if file:
		file.store_string(json_string)
		file.close()
		print("💾 Partida guardada correctamente en: ", SAVE_PATH)
	else:
		print("❌ Error: No se pudo abrir el archivo para escribir.")

func load_game():
	if not FileAccess.file_exists(SAVE_PATH):
		print("⚠️ No se encontró partida guardada. Iniciando juego nuevo.")
		return
	
	var file = FileAccess.open(SAVE_PATH, FileAccess.READ)
	var json_string = file.get_as_text()
	file.close()
	
	var json = JSON.new()
	var parse_result = json.parse(json_string)
	
	if parse_result == OK:
		var save_data = json.data
		
		vill_took_pills = save_data.get("vill_took_pills", false)
		var scene_path = save_data.get("current_scene", "res://Scenes/Bedroom.tscn")
		var pos_x = save_data.get("player_pos_x", 0.0)
		var pos_y = save_data.get("player_pos_y", 0.0)
		
		print("📂 Partida cargada. ¿Tomó pastillas?: ", vill_took_pills)
		
		get_tree().change_scene_to_file(scene_path)
		
		# Guardamos la posición en las variables legacy para que el script del Player la lea en su _ready()
		Global.cargando_partida = true
		Global.posicion_guardada_x = pos_x
		Global.posicion_guardada_y = pos_y
	else:
		print("❌ Error al analizar JSON: ", json.get_error_message())

# ==========================================
# 💾 VARIABLES LEGACY DE CARGA (Compatibilidad con tu script de Player)
# ==========================================
var cargando_partida: bool = false
var posicion_guardada_x: float = 0.0
var posicion_guardada_y: float = 0.0

func salir_de_casa():
	# ⚠️ Asegúrate de que la ruta sea la correcta de tu escena exterior
	get_tree().change_scene_to_file("res://Scenes/Arraystown.tscn") 
func start_friend_following():
	# Busca a la amiga en la escena actual. 
	# ⚠️ IMPORTANTE: Asegúrate de que tu nodo de la amiga se llame EXACTAMENTE "Friend" en el árbol de la escena.
	var friend_node = get_node_or_null("/root/Outside/Friend")
	
	if friend_node:
		friend_node.is_following = true
		print("✅ ¡La amiga ha empezado a seguir a Vill!")
	else:
		print("❌ Error: No encuentro el nodo 'Friend'. Revisa el nombre en el árbol de la escena.")
func friend_approach():
	var friend = get_node_or_null("/root/Outside/Friend") # Ajusta la ruta si tu nodo raíz no se llama Outside
	if friend:
		friend.mode = "approach"
		print("🚶♀️ La amiga empieza a caminar hacia Vill...")

func friend_grab_hand():
	var friend = get_node_or_null("/root/Outside/Friend")
	if friend:
		friend.mode = "follow"
		print("🤝 ¡Se han dado la mano!")

func unlock_player():
	# Busca al jugador en la escena actual y lo desbloquea
	var player = get_node_or_null("/root/Outside/Player") # Cambia "Player" por el nombre real de tu nodo de Vill
	if player and "puede_moverse" in player:
		player.puede_moverse = true
		print("🔓 Jugador desbloqueado desde Global!")
		
func enter_school():
	# Simple fade-to-black transition
	get_tree().change_scene_to_file("res://Scenes/School_Transition.tscn")
	
func go_to_school_transition():
	print("🎬 Cambiando a la escena de transición de la escuela...")
	get_tree().change_scene_to_file("res://Scenes/School_Transition.tscn")

func ellie_start_following():
	var ellie = get_node_or_null("/root/SchoolYard/Ellie") # Ajusta la ruta si tu escena raíz se llama diferente
	if ellie:
		ellie.mode = "follow"
		print("♀️ Ellie empieza a seguir a Vill por detrás.")

func ellie_start_walking():
	var ellie = get_node_or_null("/root/SchoolYard/Ellie")
	if ellie:
		ellie.mode = "follow"
		print("🚶 Ellie starts walking with Vill.")

func ellie_stop_walking():
	var ellie = get_node_or_null("/root/SchoolYard/Ellie")
	if ellie:
		ellie.mode = "idle"
		print("✋ Ellie stops walking and grabs his arm.")

func ellie_start_running():
	var ellie = get_node_or_null("/root/SchoolYard/Ellie")
	if ellie:
		ellie.mode = "run"
		print("🏃 Ellie starts running with Vill!")

# 1. Función para la caminata automática (Cinemática)
func start_cutscene_walk():
	var vill = get_node_or_null("/root/SchoolYard/Player") # Cambia "Player" por "Vill" si tu nodo se llama así
	var ellie = get_node_or_null("/root/SchoolYard/Ellie")
	var target = get_node_or_null("/root/SchoolYard/WalkTarget")
	
	if vill and ellie and target:
		var tween = get_tree().create_tween()
		# Caminata de 4 segundos
		tween.tween_property(vill, "global_position", target.global_position, 4.0)
		tween.parallel().tween_property(ellie, "global_position", target.global_position + Vector2(0, 15), 4.0)

func unlock_player_and_show_objective():
	var vill = get_node_or_null("/root/SchoolYard/Player")
	var ellie = get_node_or_null("/root/SchoolYard/Ellie")
	
	# 1. Desbloquear a Vill
	if vill and "puede_moverse" in vill:
		vill.puede_moverse = true
		print(" ¡Jugador desbloqueado!")
		
	# 2. ¡CLAVE! Decirle a Ellie que empiece a correr detrás de él
	if ellie:
		ellie.mode = "run" 
		print("🏃 ¡Ellie empieza a correr detrás de Vill!")

	# 3. Activar el Label (Buscamos por el nombre exacto)
	# ⚠️ IMPORTANTE: Cambia "ObjectiveLabel" por el nombre EXACTO que tenga tu Label en el árbol de la escena.
	var objective = get_node_or_null("/root/SchoolYard/CanvasLayer/ObjectiveLabel")
	
	if objective:
		objective.visible = true
		print("✅ ¡Texto de objetivo activado!")
	else:
		print("❌ ERROR: No encuentro el Label. Revisa que se llame 'ObjectiveLabel' y esté dentro de CanvasLayer.")

func go_to_nurse_office():
	print(" Transición a la enfermería...")
	get_tree().change_scene_to_file("res://Scenes/Nurse_Office.tscn")
	

func nurse_enters_room():
	var current_scene = get_tree().current_scene
	if current_scene and current_scene.has_method("nurse_enters_room"):
		current_scene.nurse_enters_room()

func go_to_time_skip():
	print(" Cambiando a la transición de la tarde...")
	# Make sure this path matches your actual transition scene file!
	get_tree().change_scene_to_file("res://Scenes/Time_Skip_Transition.tscn") 
