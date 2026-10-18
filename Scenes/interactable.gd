extends Area2D

@export_enum("Tap", "Bunnies") var interact_type: String 
var player_nearby: bool = false

func _ready():
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)

func _on_body_entered(body):
	print("👀 Algo entró en el área: ", body.name)
	if body.name == "Vill" or body.name == "Player":
		player_nearby = true
		print("✅ ¡Jugador detectado! Presiona ENTER, ESPACIO o la tecla E.")

func _on_body_exited(body):
	if body.name == "Vill" or body.name == "Player":
		player_nearby = false
		print("❌ Jugador salió del área.")

func _process(delta):
	if player_nearby:
		if Input.is_action_just_pressed("ui_accept") or Input.is_key_pressed(KEY_E):
			print(" ¡INTERACCIÓN ACTIVADA! Tipo: ", interact_type)
			
			var manager = get_tree().current_scene
			
			if manager:
				if interact_type == "Tap":
					if manager.has_method("fill_bucket"):
						manager.fill_bucket()
					else:
						print("❌ ERROR: No encuentro 'fill_bucket' en el nodo raíz.")
				elif interact_type == "Bunnies":
					if manager.has_method("feed_bunnies"):
						manager.feed_bunnies()
					else:
						print("❌ ERROR: No encuentro 'feed_bunnies' en el nodo raíz.")
			else:
				print("❌ ERROR: No encuentro la escena actual.")
