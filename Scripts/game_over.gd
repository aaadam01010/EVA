extends Control

func _ready():
	# Conectar las señales de los botones
	$VBoxContainer/ButtonRetry.pressed.connect(_on_reintentar_pressed)
	$VBoxContainer/ButtonMenu.pressed.connect(_on_menu_pressed)
	
	# Opcional: Animación de entrada (fade in)
	modulate.a = 0
	var tween = create_tween()
	tween.tween_property(self, "modulate:a", 1.0, 0.5)

func _on_reintentar_pressed():
	print("Reintentando combate...")
	
	# Restaurar la vida de Ben al máximo
	Global.ben_vida_actual = Global.ben_vida_maxima
	
	# Recargar la escena de combate actual
	get_tree().change_scene_to_file("res://Scenes/SlotsMenu.tscn")

func _on_menu_pressed():
	print("Volviendo al menú principal...")
	
	# Restaurar la vida de Ben
	Global.ben_vida_actual = Global.ben_vida_maxima
	
	# Cambiar a la escena principal (ajusta la ruta si es diferente)
	get_tree().change_scene_to_file("res://Scenes/MainMenu.tscn")
