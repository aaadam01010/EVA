extends Node2D

func _ready():
	$CanvasLayer/Label.modulate.a = 0.0 
	var tween = create_tween()
	tween.tween_property($ColorRect, "color:a", 1.0, 1.5)
	tween.tween_interval(0.5)
	tween.tween_callback(func(): $CanvasLayer/Label.text = "School was over. Vill went back to class, thinking about the girl all day...")
	tween.tween_property($CanvasLayer/Label, "modulate:a", 1.0, 1.0)
	tween.tween_interval(4.0) # Read time
	tween.tween_property($CanvasLayer/Label, "modulate:a", 0.0, 1.0)
	tween.tween_interval(0.5)
	tween.tween_property($ColorRect, "color:a", 0.0, 1.5)
	tween.tween_callback(change_scene)

func change_scene():
	get_tree().change_scene_to_file("res://Scenes/thanks_screen.tscn") # We will build this next!
