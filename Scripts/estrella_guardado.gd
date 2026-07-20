extends Area2D

func _ready():
	collision_layer = 0
	collision_mask = 1
	body_entered.connect(_on_body_entered)
	print("⭐ Estrella lista. Esperando al jugador...")

func _on_body_entered(body):
	print("🔍 Algo tocó la estrella: ", body.name, " (tipo: ", body.get_class(), ")")
	
	if body is CharacterBody2D:
		print("⭐ ¡Jugador detectado! Guardando partida en el slot: ", Global.slot_actual)
		
		# ✅ CAMBIO CLAVE: Usar el slot actual en lugar del 1 fijo
		SaveSystem.guardar_partida(Global.slot_actual)
		
		var tween = create_tween()
		tween.tween_property(self, "modulate", Color(1.5, 1.5, 1.5), 0.2)
		tween.tween_property(self, "modulate", Color(1, 1, 1), 0.2)
