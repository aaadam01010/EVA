extends Node2D

@export var player: Node2D # Arrastra a Vill aquí en el Inspector
@export var offset: Vector2 = Vector2(0, 15) # Detrás de Vill
var mode: String = "idle" # "idle", "follow", o "run"

func _process(delta):
	if mode != "idle" and player:
		var target_pos = player.global_position + offset
		var speed = 200.0
		
		if mode == "run":
			speed = 350.0
			
		global_position = global_position.move_toward(target_pos, speed * delta)
