extends Node2D

func _ready():
	# Aseguramos que el texto empiece invisible
	$ColorRect/Label.modulate.a = 0.0 
	
	var tween = create_tween()
	
	# 1. La pantalla se vuelve negra en 1.5 segundos
	tween.tween_property($ColorRect, "color:a", 1.0, 1.5)
	tween.tween_interval(0.5) # Pequeña pausa
	
	# 2. Mostramos el PRIMER texto
	tween.tween_callback(func(): $ColorRect/Label.text = "Vill came just in time for class.")
	tween.tween_property($ColorRect/Label, "modulate:a", 1.0, 1.0) # El texto aparece suavemente
	
	# 3. Esperamos 3 segundos para que se lea
	tween.tween_interval(3.0)
	
	# 4. Ocultamos el primer texto
	tween.tween_property($ColorRect/Label, "modulate:a", 0.0, 0.5) 
	tween.tween_interval(0.5) # Esperamos a que se desvanezca
	
	# 5. Mostramos el SEGUNDO texto
	tween.tween_callback(func(): $ColorRect/Label.text = "After a gruesome period of class...")
	tween.tween_property($ColorRect/Label, "modulate:a", 1.0, 1.0) # El texto aparece
	
	# 6. Esperamos 3 segundos
	tween.tween_interval(3.0)
	
	# 7. Ocultamos el segundo texto y aclaramos la pantalla
	tween.tween_property($ColorRect/Label, "modulate:a", 0.0, 0.5)
	tween.tween_interval(0.5)
	tween.tween_property($ColorRect, "color:a", 0.0, 1.5) # La pantalla vuelve a la normalidad
	
	# 8. Cambiamos a la escena del patio de la escuela
	tween.tween_callback(change_scene)

func change_scene():
	get_tree().change_scene_to_file("res://Scenes/SchoolYard.tscn")
