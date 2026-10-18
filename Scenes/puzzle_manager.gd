extends Node2D

var has_water: bool = false
var vill_ref: Node = null
var ellie_node: Node2D = null # Ya no hace falta @export

func _ready():
	# 1. Buscamos a Vill y a Ellie automáticamente por su nombre
	vill_ref = get_node_or_null("Vill")
	ellie_node = get_node_or_null("Ellie") # <-- ¡Godot lo encuentra solo!
	
	# 2. Congelar a Vill hasta que termine el texto de introducción
	if vill_ref and "puede_moverse" in vill_ref:
		vill_ref.puede_moverse = false
		
	# 3. Iniciar el diálogo de introducción
	Dialogic.start("SchoolYard_Intro")
	
	# 4. Descongelar a Vill cuando el texto termine
	Dialogic.timeline_ended.connect(func():
		if vill_ref and "puede_moverse" in vill_ref:
			vill_ref.puede_moverse = true
			print("🎮 ¡Puzzle iniciado! Busca el grifo.")
	)

# Función que llama el grifo
func fill_bucket():
	if not has_water:
		has_water = true
		print("🪣 ¡Cubo lleno de agua!")
		Dialogic.start("Bucket_Filled_Text")

# Función que llama el área de los conejos
func feed_bunnies():
	if has_water:
		has_water = false
		print("🐰 ¡Conejos alimentados!")
		
		# 1. Hacer visible a Ellie
		if ellie_node:
			ellie_node.visible = true
			print("✨ ¡Ellie ha aparecido junto al árbol!")
		else:
			print("⚠️ ERROR: No encuentro un nodo llamado 'Ellie'. Revisa que se llame así en el árbol de la escena.")
			
		# 2. Iniciar el diálogo de descubrimiento
		# (Asegúrate de que este sea el nombre real de tu timeline en Dialogic)
		Dialogic.start("Ellie_Appears")
	else:
		print("⚠️ El cubo está vacío. Ve al grifo primero.")
