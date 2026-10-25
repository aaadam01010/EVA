extends Control

const ITCH_IO_LINK = "https://tu-usuario.itch.io/tu-juego"

func _ready():
	# Conectamos el botón a la función
	$ColorRect/VBoxContainer/Button.pressed.connect(_on_return_to_menu_pressed)
	
	# Opcional: Si quieres que el botón de reseña abra el navegador, puedes añadir otro botón
	# y conectarlo a: OS.shell_open(ITCH_IO_LINK)

func _on_return_to_menu_pressed():
	print("🔄 Volviendo al menú principal...")
	get_tree().change_scene_to_file("res://Scenes/MainMenu.tscn")
