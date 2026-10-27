extends CharacterBody2D

const MAX_SPEED = 100
const RUN_SPEED = 210

@onready var animationPlayer = $AnimationPlayer
@onready var animationTree = $AnimationTree
@onready var animationState = animationTree.get("parameters/playback")

# Variable para activar/desactivar el movimiento desde el NPC
var puede_moverse: bool = true

func _ready():
	# Añadir al grupo "player" (necesario para el guardado)
	add_to_group("player")
	
	# Posicionar al cargar partida
	if Global.cargando_partida:
		global_position = Vector2(Global.posicion_guardada_x, Global.posicion_guardada_y)
		Global.cargando_partida = false
		print("📍 Jugador posicionado en carga: ", global_position)

func _physics_process(_delta):
	if get_tree().paused:
		return
	
	# Si no puede moverse: Idle y parada en seco
	if not puede_moverse:
		animationState.travel("Idle")
		velocity = Vector2.ZERO
		move_and_slide()
		return
	
	var input_vector = Vector2.ZERO
	input_vector.x = Input.get_action_strength("ui_right") - Input.get_action_strength("ui_left")
	input_vector.y = Input.get_action_strength("ui_down") - Input.get_action_strength("ui_up")
	input_vector = input_vector.normalized()
	
	if input_vector != Vector2.ZERO:
		animationTree.set("parameters/Idle/blend_position", input_vector)
		animationTree.set("parameters/Run/blend_position", input_vector)
		animationState.travel("Run")
		
		var target_speed = MAX_SPEED
		if Input.is_physical_key_pressed(KEY_C):
			target_speed = RUN_SPEED
		
		velocity = input_vector * target_speed
	else:
		animationState.travel("Idle")
		velocity = Vector2.ZERO
	
	move_and_slide()

func _on_area_2d_2_area_shape_entered(_area_rid: RID, _area: Area2D, _area_shape_index: int, _local_shape_index: int) -> void:
	pass
