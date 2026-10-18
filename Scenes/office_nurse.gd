extends Area2D

var ya_entro: bool = false

func _ready():
	body_entered.connect(_on_body_entered)

func _on_body_entered(body):
	# Comprobamos que sea Vill y que no hayamos entrado ya
	if (body.name == "Player" or body.name == "Vill") and not ya_entro:
		ya_entro = true
		
		print("🏥 ¡Han llegado a la enfermería!")
		
		# 1. Ocultar el texto de objetivo (¡Queda muy limpio!)
		var label = get_node_or_null("/root/SchoolYard/CanvasLayer/ObjectiveLabel")
		if label:
			label.visible = false
			
		# 2. Congelar a Vill un momento para dar dramatismo
		if "puede_moverse" in body:
			body.puede_moverse = false
			
		# 3. Esperar 1 segundo y cambiar de escena
		await get_tree().create_timer(1.0).timeout
		
		# 4. Llamar a Global para cambiar a la enfermería
		var global_node = get_node("/root/Global")
		if global_node:
			global_node.go_to_nurse_office()
