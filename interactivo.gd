extends Area2D

# En el inspector escribirás aquí el nombre exacto de tu diálogo de Dialogic
@export var timeline_name: String = "Presentacion"

var jugador_cerca: bool = false
var jugador_ref: CharacterBody2D = null

func _ready():
	# Conectamos las señales del propio Area2D para detectar cuerpos
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)

func _process(_delta):
	# Si Ben está dentro del círculo y pulsas Enter (ui_accept)
	if jugador_cerca and Input.is_action_just_pressed("ui_accept"):
		# Solo se activa si Ben no está hablando ya con otra cosa
		if jugador_ref and jugador_ref.puede_moverse:
			iniciar_charla_estilo_undertale()

func _on_body_entered(body):
	# Comprobamos si el cuerpo que entra tiene la variable que añadimos en su script
	if "puede_moverse" in body:
		jugador_cerca = true
		jugador_ref = body

func _on_body_exited(body):
	if body == jugador_ref:
		jugador_cerca = false
		jugador_ref = null

func iniciar_charla_estilo_undertale():
	# 1. Congelamos a Ben en su sitio (se activa automáticamente su animación Idle)
	jugador_ref.puede_moverse = false
	
	# 2. Dialogic creará el TextBox abajo en tu pantalla actual (SIN CAMBIAR DE ESCENA)
	Dialogic.start(timeline_name)
	
	# 3. Nos quedamos escuchando a Dialogic para saber cuándo terminas de leer
	Dialogic.timeline_ended.connect(_on_charla_terminada)

func _on_charla_terminada():
	# Desconectamos la señal para evitar errores o duplicados en el futuro
	Dialogic.timeline_ended.disconnect(_on_charla_terminada)
	
	# 4. El cuadro de texto se cierra y le devolvemos el movimiento a Ben en caliente
	if jugador_ref:
		jugador_ref.puede_moverse = true
