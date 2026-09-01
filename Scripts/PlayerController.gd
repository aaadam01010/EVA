extends CharacterBody2D

const ACC = 500
const MAX_SPEED = 100
const FRICTION = 500

@onready var animationPlayer = $AnimationPlayer
@onready var animationTree = $AnimationTree
@onready var animationState = animationTree.get("parameters/playback")

# Variable para activar/desactivar el movimiento desde el NPC
var puede_moverse: bool = true

func _ready():
	# ✅ 1. AÑADIR AL GRUPO "player" (CRUCIAL PARA QUE EL GUARDADO LO ENCUENTRE)
	add_to_group("player")
	
	# ✅ 2. POSICIONAR AL CARGAR PARTIDA
	if Global.cargando_partida:
		global_position = Vector2(Global.posicion_guardada_x, Global.posicion_guardada_y)
		Global.cargando_partida = false
		print("📍 Jugador posicionado en carga: ", global_position)	
	# Si venimos de cargar una partida, nos movemos a la posición guardada
	if Global.cargando_partida:
		global_position = Vector2(Global.posicion_guardada_x, Global.posicion_guardada_y)
		Global.cargando_partida = false # Reseteamos la bandera
		print("📍 Jugador posicionado en carga: ", global_position)

func _physics_process(delta):
	# Si no puede moverse, frena al personaje, pone animación de Idle y sale del proceso
	if not puede_moverse:
		animationState.travel("Idle")
		velocity = velocity.move_toward(Vector2.ZERO, FRICTION * delta)
		#move_and_slide()
		return # Detiene la ejecución aquí para ignorar los inputs de abajo
	
	var input_vector = Vector2.ZERO
	input_vector.x = Input.get_action_strength("ui_right") - Input.get_action_strength("ui_left")
	input_vector.y = Input.get_action_strength("ui_down") - Input.get_action_strength("ui_up")
	input_vector = input_vector.normalized()
	
	if input_vector != Vector2.ZERO:
		animationTree.set("parameters/Idle/blend_position", input_vector)
		animationTree.set("parameters/Run/blend_position", input_vector)
		animationState.travel("Run")
		velocity = velocity.move_toward(input_vector * MAX_SPEED, ACC * delta)
	else:
		animationState.travel("Idle")
		velocity = velocity.move_toward(Vector2.ZERO, FRICTION * delta)
	
	move_and_slide()


func _on_area_2d_2_area_shape_entered(_area_rid: RID, _area: Area2D, _area_shape_index: int, _local_shape_index: int) -> void:
	pass
