extends Node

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
var en_cutscene: bool = false # El interruptor que añadimos antes

func preparar_cutscene_inicial():
	print("📝 Función preparar_cutscene_inicial ejecutándose...")
	cutscene_slides = [
		{
			"imagen": "", 
			"texto": "Año 1887. En algún lugar de Europa, un hombre obsesionado con la vida eterna comenzó sus experimentos."
		},
		{
			"imagen": "", 
			"texto": "Se llamaba Antoine. Nadie recuerda su apellido."
		},
		{
			"imagen": "", 
			"texto": "Sus diarios hablan de 'la fórmula'. De 'los materiales correctos'. De 'el precio a pagar'."
		},
		{
			"imagen": "", 
			"texto": "Nunca se supo si lo logró."
		},
		{
			"imagen": "", 
			"texto": "Pero algo salió del laboratorio aquella noche. Algo que no debió salir."
		},
		{
			"imagen": "", 
			"texto": "..."
		},
		{
			"imagen": "", 
			"texto": "137 años después, tú despiertas en una ciudad que no reconoces."
		}
	]
	print("✅ Cutscene preparada con ", cutscene_slides.size(), " slides.")
