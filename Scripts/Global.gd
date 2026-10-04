extends Node

var vill_took_pills: bool = false
# ==========================================
# 📈 SISTEMA DE NIVELES Y EXPERIENCIA
# ==========================================
var xp_actual: int = 0
var xp_para_siguiente_nivel: int = 50  # Necesitas 50 XP para subir
var nivel_actual: int = 1

# ==========================================
# 🛡️ CONTROL DE INTERFAZ (Para evitar que la E abra cosas al escribir)
# ==========================================
var ui_bloquea_controles: bool = false 

# ==========================================
# 💾 VARIABLES AUXILIARES DE CARGA (Para guardar posición)
# ==========================================
var cargando_partida: bool = false
var posicion_guardada_x: float = 0.0
var posicion_guardada_y: float = 0.0

# ==========================================
# 🎮 CONTROL DEL MENÚ
# ==========================================
var modo_menu: String = "cargar" # "cargar" o "nueva"
var slot_actual: int = 1 # Slot donde se está jugando actualmente

# ==========================================
# 👤 DATOS DEL JUGADOR (para guardado)
# ==========================================
var nombre_jugador: String = "Ben"
var historia_avanzada: String = "inicio" 

# ==========================================
# 🐉 VARIABLES DE ESTADO DEL ENEMIGO
# ==========================================
var enemigo_vida_maxima: int = 100
var enemigo_vida_actual: int = 100
var enemigo_nombre: String = ""
var enemigo_sprite_ruta: String = ""
var enemigo_ataque_base: int = 20  

# ==========================================
# 🧑 VARIABLES DE ESTADO DE BEN (JUGADOR)
# ==========================================
var ben_vida_maxima: int = 100
var ben_vida_actual: int = 100
var ben_ataque_base: int = 25
var ben_defensa_base: int = 5      # <-- AÑADIDO: Ahora existe la defensa
var ben_defendiendo: bool = false  

# ==========================================
# 🗺️ CONTROL DE ESCENAS
# ==========================================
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
# 🎒 SISTEMA DE INVENTARIO SIMPLE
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
# 🎬 DATOS DE LA CUTSCENE INICIAL
# ==========================================
var cutscene_slides: Array = []
var ya_vio_cutscene: bool = false
var en_cutscene: bool = false 

func preparar_cutscene_inicial():
	cutscene_slides = [
		{
			"imagen": "res://Design/Cutscenes/New Piskel-1.png", # <-- CORREGIDO: Quitado el .png duplicado
			"texto": "1887."
		},
		{
			"imagen": "res://Design/Cutscenes/sc.png",
			"texto": "A professor tried to bring his daughter back from the dead."
		},
		{
			"imagen": "",
			"texto": "He failed."
		},
		{
			"imagen": "",
			"texto": "What he created instead... should not exist."
		},
		{
			"imagen": "",
			"texto": "..."
		},
		{
			"imagen": "",
			"texto": "137 years later."
		}
	]

# ==========================================
# 📈 FUNCIONES DE EXPERIENCIA Y NIVEL
# ==========================================
func añadir_xp(cantidad: int):
	xp_actual += cantidad
	print("✅ +" + str(cantidad) + " XP | Total: " + str(xp_actual) + "/" + str(xp_para_siguiente_nivel))
	
	# Comprobar si sube de nivel
	while xp_actual >= xp_para_siguiente_nivel:
		subir_de_nivel()

func subir_de_nivel():
	xp_actual -= xp_para_siguiente_nivel  # Restar la XP usada
	nivel_actual += 1
	
	# Mejorar stats al subir de nivel
	ben_vida_maxima += 20                 # +20 vida máxima por nivel
	ben_vida_actual = ben_vida_maxima     # Curar al subir de nivel
	ben_ataque_base += 5                  # +5 ataque por nivel (CORREGIDO)
	ben_defensa_base += 2                 # +2 defensa por nivel (CORREGIDO)
	
	# Aumentar la XP necesaria para el siguiente nivel (cada nivel requiere 50% más XP)
	xp_para_siguiente_nivel = int(xp_para_siguiente_nivel * 1.5)
	
	print("🎉 ¡NIVEL " + str(nivel_actual) + "!")
	print("   Vida: " + str(ben_vida_actual) + "/" + str(ben_vida_maxima))
	print("   Ataque: " + str(ben_ataque_base))
	print("   Defensa: " + str(ben_defensa_base))
