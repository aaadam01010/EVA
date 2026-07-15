extends Area2D

func _on_body_entered(body):
	if body.name == "Player": 
		Global.iniciar_batalla(
			"Lamine", 
			150, 
			"res://Combat/Diseño/ENEMYTEST.png", 
			get_tree().current_scene.scene_file_path
		)
