extends Area2D

@export var timeline_name: String = "" 
var jugador_ref: Node = null

func _ready():
	body_entered.connect(_on_body_entered)

func _on_body_entered(body):
	# 1. COMPROBACIÓN: Si el desayuno ya se hizo, no hagas NADA y sal de la función.
	if Global.desayuno_hecho == true:
		return

	# Comprobamos si es el jugador
	if (body.name == "Player" or body.name == "Vill" or body.is_in_group("player")):
		jugador_ref = body 
		
		if timeline_name != "":
			# Bloquear el movimiento
			if "puede_moverse" in jugador_ref:
				jugador_ref.puede_moverse = false
			
			# Iniciar el diálogo
			Dialogic.start(timeline_name)
			
			# Cuando termine, desbloquear y marcar que ya se hizo
			Dialogic.timeline_ended.connect(func():
				if jugador_ref and "puede_moverse" in jugador_ref:
					jugador_ref.puede_moverse = true
				
				# ¡IMPORTANTE! Marcar que el desayuno ya ocurrió para que no se repita
				Global.desayuno_hecho = true 
			);
