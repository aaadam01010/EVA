extends Area2D

@export var timeline_name: String = "" 
var jugador_ref: Node = null
var ya_activado: bool = false

func _ready():
	body_entered.connect(_on_body_entered)

func _on_body_entered(body):
	if (body.name == "Player" or body.name == "Vill" or body.is_in_group("player")) and not ya_activado:
		ya_activado = true
		jugador_ref = body 
		
		if timeline_name != "":
			# Bloquear movimiento
			if "puede_moverse" in jugador_ref:
				jugador_ref.puede_moverse = false
			
			# Iniciar diálogo
			Dialogic.start(timeline_name)
			
			# NOTA: No necesitamos desbloquear el movimiento aquí porque 
			# el propio timeline cambiará de escena al terminar.
