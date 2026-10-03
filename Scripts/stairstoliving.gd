extends Area2D

# Make sure this path is 100% correct!
var siguiente_escena: String = "res://Scenes/Living_Room.tscn" 

func _ready():
	# Connect the signal automatically
	if not body_entered.is_connected(_on_body_entered):
		body_entered.connect(_on_body_entered)

func _on_body_entered(body: Node2D) -> void:
	# This print will show up in the Output console at the bottom
	print(" Area2D touched by: ", body.name)
	
	# Check if the body is the player. 
	# It checks for "Player", "Vill", OR if it's a CharacterBody2D (which your player is)
	if body.name == "Player" or body.name == "Vill" or body is CharacterBody2D:
		change_scene()

func change_scene():
	print("✅ Changing scene to: ", siguiente_escena)
	get_tree().call_deferred("change_scene_to_file", siguiente_escena)
