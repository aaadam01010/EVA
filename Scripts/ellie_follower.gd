extends Node2D

@export var player: Node2D # Drag Vill here in the Inspector
@export var offset: Vector2 = Vector2(0, 15) # Slightly behind him
var mode: String = "idle" # "idle", "follow", or "run"

func _process(delta):
	if mode != "idle" and player:
		var target_pos = player.global_position + offset
		var speed = 200.0
		
		if mode == "run":
			speed = 350.0 # She runs faster when he grabs her hand
			
		global_position = global_position.move_toward(target_pos, speed * delta)
