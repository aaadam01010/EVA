extends Area2D

@export_file("Living_Room.tscn") var siguiente_escena: String


func _on_body_entered(body: Node2D) -> void:
		print("Colisión detectada con: ", body.name)
		if body.name == "Player":
			change_scene()
func change_scene():
	print("Cambiando a: ", siguiente_escena)
	get_tree().change_scene_to_file(siguiente_escena)
