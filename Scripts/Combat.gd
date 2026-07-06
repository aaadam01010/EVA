extends Control

@onready var sprite_enemigo = $Container/Enemytest
@onready var barra_vida = $PLAYERPANEL/HBoxContainer/ProgressBar

# IMPORTANTE: Si tus botones no están dentro de un contenedor, 
# cambia esto por referencias directas a tus botones (@onready var btn_atacar = $ButtonAtacar...)
@onready var botones_contenedor = $ActionPanel/Actions 

var timeline_inicio = "Inicio_Batalla_Amalgama" 

func _ready():
	# Esto borra el sprite estático y carga el que le pasaste en el script del mapa
	$Container/Enemytest.texture = load(Global.enemigo_sprite_ruta)
	# 1. Autoconfiguración visual con los datos del Global
	sprite_enemigo.texture = load(Global.enemigo_sprite_ruta)
	barra_vida.max_value = Global.enemigo_vida_maxima
	barra_vida.value = Global.enemigo_vida_actual
	
	# 2. Arrancar el texto dinámico usando Dialogic
	Dialogic.start(timeline_inicio)

func _process(_delta):
	# Ocultamos los botones mientras Dialogic esté hablando
	if Dialogic.current_timeline != null:
		botones_contenedor.hide()
	else:
		botones_contenedor.show()

# --- FUNCIONES DE LOS BOTONES ---

func _on_button_atacar_pressed():
	# Ahora el daño depende de lo fuerte que sea Ben en el Global
	Global.enemigo_vida_actual -= Global.ben_ataque_base
	
	# Actualizamos la barra visualmente
	barra_vida.value = Global.enemigo_vida_actual
	
	# Comprobamos si el amalgama murió
	if Global.enemigo_vida_actual <= 0:
		finalizar_combate()

func _on_button_huir_pressed():
	finalizar_combate()

func finalizar_combate():
	# Volvemos al mapa usando la ruta que el Global guardó
	if Global.escena_anterior != "":
		get_tree().change_scene_to_file(Global.escena_anterior)
	else:
		print("Error: No se guardó la escena anterior en el Global.")

func _on_run_pressed() -> void:
	pass # Replace with function body.
