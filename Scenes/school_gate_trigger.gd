extends Area2D

var ya_activado: bool = false
var jugador_ref: Node = null

func _ready():
	body_entered.connect(_on_body_entered)

func _on_body_entered(body):
	# Comprobamos que sea Vill y que no se haya activado ya
	if (body.name == "Player" or body.name == "Vill") and not ya_activado:
		ya_activado = true
		jugador_ref = body
		
		# 1. Bloquear el movimiento de Vill
		if "puede_moverse" in jugador_ref:
			jugador_ref.puede_moverse = false
			
		# 2. Iniciar el diálogo de despedida
		Dialogic.start("School_Goodbye")
		
		# 3. Desbloquear al jugador cuando termine el diálogo
		# (Nota: como el propio diálogo cambiará de escena, esto es solo por seguridad)
		Dialogic.timeline_ended.connect(func():
			if jugador_ref and "puede_moverse" in jugador_ref:
				jugador_ref.puede_moverse = true
		)
