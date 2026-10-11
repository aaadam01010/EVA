extends Area2D

var ya_activado: bool = false
var jugador_ref: Node = null

func _ready():
	body_entered.connect(_on_body_entered)

func _on_body_entered(body):
	# Comprobamos si es el jugador y si la habitación está desbloqueada
	if (body.name == "Player" or body.name == "Vill" or body.is_in_group("player")) and not ya_activado:
		
		if Global.bedroom_unlocked == true:
			ya_activado = true
			jugador_ref = body # Guardamos referencia a Vill
			
			# 1. Bloquear SOLO el movimiento de Vill (SIN pausar el juego entero)
			if "puede_moverse" in jugador_ref:
				jugador_ref.puede_moverse = false
			
			# 2. Iniciar el diálogo
			Dialogic.start("Bedroom_Return")
			
			# 3. Cuando el diálogo termine, volvemos a permitir que Vill se mueva
			Dialogic.timeline_ended.connect(func():
				if jugador_ref and "puede_moverse" in jugador_ref:
					jugador_ref.puede_moverse = true
			);
