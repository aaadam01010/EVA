extends Node2D

@onready var textbox = $TEXTBOX/Label

# Tu lista de textos reales para la batalla
var dialogos = ["AMALGAM1 appears!", "Choose your strategy"]
var dialogos = ["AMALGAM1 appears!", "Choose your
 strategy"]
var frase_actual = 0

func _ready() -> void:
	# Muestra el primer texto ("AMALGAM1 appears!") al iniciar
	textbox.text = ["frase_actual"]
	textbox.text = dialogos[frase_actual]

func _input(event: InputEvent) -> void:
	# Al pulsar Enter o Espacio
	if event.is_action_pressed("ui_accept"):
		frase_actual += 1
		
		# Si todavía hay una frase siguiente, la muestra
		if frase_actual < dialogos.size():
			textbox.text = dialogos[frase_actual]
		else:
			# Si ya se pasaron todos los textos, limpia el cuadro
			textbox.text = ""
			# Aquí puedes poner el código para que aparezcan tus botones de RUN, ATTACK, DEFEND
		
	
