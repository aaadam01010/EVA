extends Area2D

@export var timeline_name: String = "" 
var jugador_ref: Node = null

func _ready():
	body_entered.connect(_on_body_entered)

func _on_body_entered(body):
	# 1. COMPROBACIÓN: Si NO ha tomado la decisión de las pastillas, no hacer nada.
	if Global.pills_decision_made == false:
		return

	# 2. Si ya tomó la decisión y es el jugador, iniciar el diálogo de salida.
	if (body.name == "Player" or body.name == "Vill" or body.is_in_group("player")):
		jugador_ref = body 
		
		if timeline_name != "":
			# Bloquear movimiento
			if "puede_moverse" in jugador_ref:
				jugador_ref.puede_moverse = false
			
			# Iniciar diálogo
			Dialogic.start(timeline_name)
			
			# Al terminar, desbloquear
			Dialogic.timeline_ended.connect(func():
				if jugador_ref and "puede_moverse" in jugador_ref:
					jugador_ref.puede_moverse = true
			);
