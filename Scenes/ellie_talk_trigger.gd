extends Area2D

var ya_hablado: bool = false

func _ready():
	body_entered.connect(_on_body_entered)

func _on_body_entered(body):
	print("👀 Algo entró en el trigger: ", body.name)
	
	if (body.name == "Vill" or body.name == "Player") and not ya_hablado:
		var ellie = get_node_or_null("../Ellie")
		
		if ellie and ellie.visible:
			print("✅ ¡Ellie encontrada y visible! Iniciando diálogo...")
			ya_hablado = true
			
			if "puede_moverse" in body:
				body.puede_moverse = false
			
			Dialogic.start("Meeting_Ellie")
		else:
			print("️ Ellie no está visible o no la encuentro.")
