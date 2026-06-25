extends Area2D

@export var timeline_name: String = ""

var jugador_cerca: bool = false
var jugador_ref: CharacterBody2D = null

func _ready():
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)

func _process(_delta):
	if jugador_cerca and Input.is_action_just_pressed("ui_accept"):
		if jugador_ref and jugador_ref.puede_moverse and timeline_name != "":
			iniciar_charla()

func _on_body_entered(body):
	if "puede_moverse" in body:
		jugador_cerca = true
		jugador_ref = body

func _on_body_exited(body):
	if body == jugador_ref:
		jugador_cerca = false
		jugador_ref = null

func iniciar_charla():
	jugador_ref.puede_moverse = false
	Dialogic.Styles.load_style("Estilo_Eva")
	if not Dialogic.timeline_ended.is_connected(_on_charla_terminada):
		Dialogic.timeline_ended.connect(_on_charla_terminada)
	Dialogic.start(timeline_name)

func _on_charla_terminada():
	if Dialogic.timeline_ended.is_connected(_on_charla_terminada):
		Dialogic.timeline_ended.disconnect(_on_charla_terminada)
	if jugador_ref:
		jugador_ref.puede_moverse = true
