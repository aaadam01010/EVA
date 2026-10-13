extends Node2D

@export var player: Node2D # Arrastra a Vill aquí
@export var speed: float = 100.0 # Velocidad al caminar hacia él
@export var hand_offset: Vector2 = Vector2(-15, 0) # Dónde se coloca (a su lado)

var mode: String = "idle" # Puede ser "approach" (acercarse) o "follow" (seguir)

func _process(delta):
	if not player: return

	if mode == "approach":
		# 1. Caminar hacia la posición de la mano (no hacia el centro de Vill, para no superponerse)
		var target_pos = player.global_position + hand_offset
		global_position = global_position.move_toward(target_pos, speed * delta)
		
		# 2. Si está muy cerca (menos de 2 píxeles), se detiene
		if global_position.distance_to(target_pos) < 2.0:
			mode = "idle" # Se queda quieta esperando el siguiente comando
			print("✅ Amiga ha llegado al lado de Vill.")

	elif mode == "follow":
		# 3. Seguir a Vill constantemente (efecto de ir de la mano)
		var target_pos = player.global_position + hand_offset
		# Usamos una velocidad un poco más rápida para que no se quede atrás si Vill corre
		global_position = global_position.move_toward(target_pos, speed * 1.5 * delta)
