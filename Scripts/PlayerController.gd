extends CharacterBody2D

const MAX_SPEED = 100
const RUN_SPEED = 210

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D

# Variable para activar/desactivar el movimiento desde el NPC
var puede_moverse: bool = true

# Última animación de caminar usada (para saber hacia dónde mira en idle)
var last_walk_anim: String = "WalkLeft"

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
		_play_idle()
		velocity = Vector2.ZERO
		move_and_slide()
		return
	
	var input_vector = Vector2.ZERO
	input_vector.x = Input.get_action_strength("ui_right") - Input.get_action_strength("ui_left")
	input_vector.y = Input.get_action_strength("ui_down") - Input.get_action_strength("ui_up")
	input_vector = input_vector.normalized()
	
	if input_vector != Vector2.ZERO:
		var target_speed = MAX_SPEED
		var running = Input.is_physical_key_pressed(KEY_C)
		if running:
			target_speed = RUN_SPEED
		
		# Horizontal tiene prioridad en diagonales
		if input_vector.x != 0:
			last_walk_anim = "WalkLeft"
			sprite.flip_h = input_vector.x > 0
		elif input_vector.y < 0:
			last_walk_anim = "WalkUP"
			sprite.flip_h = false
		else:
			last_walk_anim = "WalkDown"
			sprite.flip_h = false
		
		sprite.speed_scale = 1.6 if running else 1.0
		sprite.play(last_walk_anim)
		velocity = input_vector * target_speed
	else:
		_play_idle()
		velocity = Vector2.ZERO
	
	move_and_slide()

func _play_idle():
	sprite.speed_scale = 1.0
	# WalkLeft -> IdleLeft, WalkUp -> IdleUp, etc.
	var idle_name = last_walk_anim.replace("Walk", "Idle")
	if sprite.sprite_frames.has_animation(idle_name):
		sprite.play(idle_name)
	else:
		# No hay idle para esa dirección: congela el primer fotograma del walk
		sprite.stop()
		sprite.animation = last_walk_anim
		sprite.frame = 0

func _on_area_2d_2_area_shape_entered(_area_rid: RID, _area: Area2D, _area_shape_index: int, _local_shape_index: int) -> void:
	pass
