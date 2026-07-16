extends Node

# ==========================================
# DATOS DEL JUGADOR (para guardado)
# ==========================================
var nombre_jugador: String = "Ben"
var historia_avanzada: String = "inicio" # Esto lo usaremos para saber en qué parte de la histori

# ==========================================
# VARIABLES DE ESTADO DEL ENEMIGO
# ==========================================
var enemigo_vida_maxima: int = 100
var enemigo_vida_actual: int = 100
var enemigo_nombre: String = ""
var enemigo_sprite_ruta: String = ""
var enemigo_ataque_base: int = 20  # <-- NUEVO: Cuánto daño hace el enemigo por defecto

# ==========================================
# VARIABLES DE ESTADO DE BEN (JUGADOR)
# ==========================================
var ben_vida_maxima: int = 100
var ben_vida_actual: int = 100
var ben_ataque_base: int = 25
var ben_defendiendo: bool = false  # <-- NUEVO: Recuerda si Ben usó "Defender" este turno

# ==========================================
# CONTROL DE ESCENAS
# ==========================================
var escena_anterior: String = ""

# Función para preparar la batalla antes de cambiar de escena
func iniciar_batalla(nombre: String, vida: int, sprite: String, escena_actual: String):
	enemigo_nombre = nombre
	enemigo_vida_maxima = vida
	enemigo_vida_actual = vida
	enemigo_sprite_ruta = sprite
	escena_anterior = escena_actual
	
	# Reiniciamos el estado de defensa al entrar en una nueva batalla
	ben_defendiendo = false 
	
	# Cambiamos a la escena de combate
	get_tree().call_deferred("change_scene_to_file", "res://Scenes/battle.tscn")
	
# ==========================================
# SISTEMA DE INVENTARIO SIMPLE
# ==========================================
# Diccionario donde la clave es el nombre del objeto y el valor es la cantidad
var inventario: Dictionary = {
	"Refresco": 2,      # Cura 30 HP
	"Vendaje": 1        # Cura 15 HP
}

# Función para añadir objetos (útil para cuando recolectes en el mapa)
func añadir_objeto(nombre: String, cantidad: int = 1):
	if inventario.has(nombre):
		inventario[nombre] += cantidad
	else:
		inventario[nombre] = cantidad

# Función para usar un objeto. Devuelve 'true' si se usó, 'false' si no había.
func usar_objeto(nombre: String) -> bool:
	if inventario.has(nombre) and inventario[nombre] > 0:
		inventario[nombre] -= 1
		
		# Lógica de curación
		if nombre == "Refresco":
			ben_vida_actual += 30
		elif nombre == "Vendaje":
			ben_vida_actual += 15
			
		# Evitar que la vida supere el máximo
		if ben_vida_actual > ben_vida_maxima:
			ben_vida_actual = ben_vida_maxima
			
		return true
	return false
