extends Control

func _on_button_pressed(): # Este es el de Atacar
	print("Atacando...")

func _on_button_2_pressed(): # Este es el de Huir
	get_tree().change_scene_to_file("res://Scenes/MainScene.tscn")
