extends Area2D

# Esto te permitirá elegir en el Inspector si es el Fregadero o el Armario
@export_enum("Water", "Bandages") var interact_type: String 

var player_nearby: bool = false

func _ready():
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)

func _on_body_entered(body):
	if body.name == "Vill" or body.name == "Player":
		player_nearby = true

func _on_body_exited(body):
	if body.name == "Vill" or body.name == "Player":
		player_nearby = false

func _input(event):
	# Si el jugador está cerca y pulsa la tecla de interactuar (E, Enter o Espacio)
	if player_nearby and event.is_action_pressed("ui_accept"):
		
		# Buscamos el nodo raíz de la escena (Asegúrate de que tu nodo raíz se llame "NurseOffice")
		var manager = get_node("/root/NurseOffice")
		
		if manager:
			if interact_type == "Water":
				manager.get_water()
			elif interact_type == "Bandages":
				manager.get_bandages()
		else:
			print("❌ Error: No encuentro el nodo raíz. ¿Se llama 'NurseOffice'?")
