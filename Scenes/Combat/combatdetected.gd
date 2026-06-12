extends Area2D

func _on_body_entered(body):
	
	if body.name == "Player":
		print("El jugador ha penetrado el area") 
		get_tree().call_deferred("change_scene_to_file", "res://Scenes/Combat/Combat.tscn")
