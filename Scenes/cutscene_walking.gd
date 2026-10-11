extends Node2D

# These variables will appear in your Inspector so you can tweak them per cutscene!
@export var scroll_speed: float = 100.0
@export var background_width: float = 1024.0 # Change this to the exact pixel width of your ground image

var is_walking: bool = true

func _ready():
	# 1. Make sure this scene's camera is the active one
	if has_node("Camera2D"):
		$Camera2D.current = true
		
	# 2. Center the camera between Vill and Ellie
	if has_node("Vill") and has_node("Ellie"):
		var midpoint = ($Vill.global_position + $Ellie.global_position) / 2
		$Camera2D.global_position = midpoint

func _process(delta):
	# Only move if the variable is true
	if is_walking:
		if has_node("ParallaxBackground/ParallaxLayer/Ground"):
			var ground = $ParallaxBackground/ParallaxLayer/Ground
			
			# Move the ground left to simulate walking right
			ground.position.x -= scroll_speed * delta
			
			# Infinite Loop: If it moves past its own width, reset it to 0
			if ground.position.x <= -background_width:
				ground.position.x = 0

# This function will be called directly by Dialogic to stop the scene
func stop_walking_sequence():
	is_walking = false
	print("⏹️ Walking stopped!")
