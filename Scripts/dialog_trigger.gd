extends Area2D

@export var timeline_name: String = "" # Aquí escribes el nombre del Timeline
var ya_activado: bool = false # Para que no se repita si vuelve a entrar

func _ready():
	body_entered.connect(_on_body_entered)

func _on_body_entered(body):
	# Verifica que sea Vill y que no se haya activado ya
	if (body.name == "Player" or body.name == "Vill") and not ya_activado:
		ya_activado = true
		
		if timeline_name != "":
			# Inicia el diálogo
			Dialogic.start(timeline_name)
