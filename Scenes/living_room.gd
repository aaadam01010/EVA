extends Area2D

@export var timeline_name: String = ""
var ya_activado: bool = false

func _ready():
	body_entered.connect(_on_body_entered)

func _on_body_entered(body):
	if (body.name == "Player" or body.name == "Vill") and not ya_activado:
		ya_activado = true
		
		# 1. PAUSAR EL JUEGO INMEDIATAMENTE
		get_tree().paused = true
		
		# 2. INICIAR EL DIÁLOGO
		Dialogic.start(timeline_name)
		
		# 3. DESPAUSAR CUANDO EL DIÁLOGO TERMINE
		Dialogic.timeline_ended.connect(func():
			get_tree().paused = false
		);
