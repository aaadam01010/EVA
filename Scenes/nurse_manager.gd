extends Node2D

var has_water: bool = false
var has_bandages: bool = false
var vill_ref: Node = null
var ellie_ref: Node = null
var nurse_ref: Node = null
var nurse_target_ref: Node2D = null
var mission_label_ref: Label = null

func _ready():
	vill_ref = get_node_or_null("Player")
	ellie_ref = get_node_or_null("Ellie")
	nurse_ref = get_node_or_null("Nurse2d")
	nurse_target_ref = get_node_or_null("NurseTarget")
	
	# Buscamos el label
	mission_label_ref = get_node_or_null("CanvasLayer/MissionLabel")
	
	if mission_label_ref:
		print("✅ ¡Label encontrado! Texto actual: '", mission_label_ref.text, "'")
		print("️ ¿Es visible?: ", mission_label_ref.visible)
		print("📍 Posición: ", mission_label_ref.position)
		
		# Forzamos que sea visible y tenga texto
		mission_label_ref.visible = true
		mission_label_ref.text = "Mission: Find Water (0/1) and Bandages (0/1)"
	else:
		print("❌ ERROR: No encuentro 'CanvasLayer/MissionLabel'.")
		# Intentamos buscarlo de otra forma
		var cl = get_node_or_null("CanvasLayer")
		if cl:
			print("   -> CanvasLayer existe. Sus hijos: ", cl.get_children())
		
	if vill_ref and "puede_moverse" in vill_ref:
		vill_ref.puede_moverse = false
		
	Dialogic.start("Nurse_Office_Intro")
	
	Dialogic.timeline_ended.connect(func():
		if vill_ref and "puede_moverse" in vill_ref:
			vill_ref.puede_moverse = true
	)

# Función para actualizar el texto en pantalla
func update_mission_text():
	if mission_label_ref:
		var w = "1" if has_water else "0"
		var b = "1" if has_bandages else "0"
		mission_label_ref.text = "Mission: Find Water (%s/1) and Bandages (%s/1)" % [w, b]

func get_water():
	if not has_water:
		has_water = true
		print("💧 Water found!")
		update_mission_text()
		check_puzzle_complete()

func get_bandages():
	if not has_bandages:
		has_bandages = true
		print("🩹 Bandages found!")
		update_mission_text()
		check_puzzle_complete()

func check_puzzle_complete():
	if has_water and has_bandages:
		# Ocultar la misión
		if mission_label_ref:
			mission_label_ref.visible = false
			
		# Congelar a Vill para el tratamiento
		if vill_ref and "puede_moverse" in vill_ref:
			vill_ref.puede_moverse = false
			
		Dialogic.start("Nurse_Treatment")

func nurse_enters_room():
	print("‍⚕️ La enfermera entra en la habitación...")
	if nurse_ref and nurse_target_ref:
		nurse_ref.visible = true
		
		# Mover a la enfermera EXACTAMENTE al Marker2D que colocaste
		var tween = create_tween()
		tween.tween_property(nurse_ref, "global_position", nurse_target_ref.global_position, 2.5)
	else:
		print("❌ Error: Falta la enfermera o el nodo 'NurseTarget'.")
