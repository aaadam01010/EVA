extends CharacterBody2D

@export var target: Node2D # Aquí arrastraremos a Vill
@export var offset: Vector2 = Vector2(-20, 0) # La distancia de la mano (ajustable)
var is_following: bool = false

func _physics_process(delta):
	if is_following and target:
		# Calculamos la posición ideal (Vill + el espacio de la mano)
		var target_position = target.global_position + offset
		
		# La movemos hacia esa posición de forma suave pero rápida
		global_position = global_position.move_toward(target_position, 300 * delta)
