extends Area2D

func _ready():
	# Asegurar que la máscara detecte la capa 1 (donde suele estar el jugador)
	collision_layer = 0  # La estrella no está en ninguna capa (no es sólida)
	collision_mask = 1   # Pero detecta todo lo que esté en la capa 1
	
	body_entered.connect(_on_body_entered)
	print("⭐ Estrella lista. Esperando al jugador...")

func _on_body_entered(body):
	print("🔍 Algo tocó la estrella: ", body.name, " (tipo: ", body.get_class(), ")")
	
	# Detectar cualquier CharacterBody2D (el jugador)
	if body is CharacterBody2D:
		print("⭐ ¡Jugador detectado! Guardando partida...")
		
		# Guardar en el slot 1 (por ahora)
		SaveSystem.guardar_partida(1)
		
		# Feedback visual
		var tween = create_tween()
		tween.tween_property(self, "modulate", Color(1.5, 1.5, 1.5), 0.2)
		tween.tween_property(self, "modulate", Color(1, 1, 1), 0.2)
