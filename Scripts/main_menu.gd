extends Control

# ==========================================
# 📍 REFERENCIAS A LOS NODOS
# ==========================================
# AJUSTA ESTAS RUTAS según los nombres reales de tus nodos en el editor
@onready var btn_nueva_partida = $VBoxContainer/NewGame
@onready var btn_cargar_partida = $VBoxContainer/LoadGame
@onready var btn_salir = $VBoxContainer/Exit

# Si tus botones se llaman diferente, cambia las rutas arriba. Ejemplo:
# @onready var btn_nueva_partida = $VBoxContainer/Button
# @onready var btn_cargar_partida = $VBoxContainer/Button2
# @onready var btn_salir = $VBoxContainer/Button3

func _ready():
	# Conectar señales de los botones
	btn_nueva_partida.pressed.connect(_on_nueva_partida_pressed)
	btn_cargar_partida.pressed.connect(_on_cargar_partida_pressed)
	btn_salir.pressed.connect(_on_salir_pressed)
	
	# Animación de entrada (fade in)
	modulate.a = 0
	var tween = create_tween()
	tween.tween_property(self, "modulate:a", 1.0, 0.5)

func _on_nueva_partida_pressed():
	print("🆕 Nueva partida seleccionada")
	Global.modo_menu = "nueva"
	get_tree().change_scene_to_file("res://Scenes/SlotsMenu.tscn")

func _on_cargar_partida_pressed():
	print("📂 Cargar partida seleccionada")
	Global.modo_menu = "cargar"
	get_tree().change_scene_to_file("res://Scenes/SlotsMenu.tscn")

func _on_salir_pressed():
	print("👋 Saliendo del juego...")
	get_tree().quit()
