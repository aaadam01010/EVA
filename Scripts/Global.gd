extends Node

# Variables de estado del enemigo
var enemigo_vida_maxima: int = 100
var enemigo_vida_actual: int = 100
var enemigo_nombre: String = ""
var enemigo_sprite_ruta: String = ""
#Variables de estado de Ben
# Estadísticas de Ben
var ben_vida_maxima: int = 100
var ben_vida_actual: int = 100
var ben_ataque_base: int = 25

# Referencia para volver al mapa
var escena_anterior: String = ""

# Función para preparar la batalla antes de cambiar de escena
func iniciar_batalla(nombre: String, vida: int, sprite: String, escena_actual: String):
	enemigo_nombre = nombre
	enemigo_vida_maxima = vida
	enemigo_vida_actual = vida
	enemigo_sprite_ruta = sprite
	escena_anterior = escena_actual
	get_tree().call_deferred("change_scene_to_file", "res://Scenes/battle.tscn")
