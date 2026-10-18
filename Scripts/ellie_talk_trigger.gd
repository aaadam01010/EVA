extends Area2D

var ya_hablado: bool = false

func _ready():
	body_entered.connect(_on_body_entered)

func _on_body_entered(body):
	if (body.name == "Vill" or body.name == "Player") and not ya_hablado:
		# Comprobamos que Ellie ya haya aparecido (para que no hable con el aire)
		var ellie = get_node_or_null("../../Ellie")
		if ellie and ellie.visible:
			ya_hablado = true
			if "puede_moverse" in body:
				body.puede_moverse = false # Congela a Vill para hablar
			
			# Inicia el timeline de la conversación
			Dialogic.start("Ellie_Talk")
