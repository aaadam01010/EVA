extends Area2D

func _on_body_entered(body):
	if body.name == "Player": # O la variable que uses para detectar al jugador
		# Aquí le pasamos los datos: Nombre, Vida, Ruta del Sprite, y la escena actual
		Global.iniciar_batalla(
			"Lamine", 
			150, 
			"res://Combat/Diseño/ENEMYTEST.png", 
			get_tree().current_scene.scene_file_path
		)
