extends CanvasLayer

# Señal que emitiremos cuando se confirme o cancele
signal texto_confirmado(texto: String)
signal cancelado

func _ready():
	process_mode = Node.PROCESS_MODE_ALWAYS
	
	$Panel/VBoxContainer/HBoxContainer/Confirm.pressed.connect(_on_confirmar)
	$Panel/VBoxContainer/HBoxContainer/Cancel.pressed.connect(_on_cancelar)
	
	# Enfocar el LineEdit automáticamente
	$Panel/VBoxContainer/LineEdit.grab_focus()
	
	# Si se presiona Enter en el LineEdit, confirmar
	$Panel/VBoxContainer/LineEdit.text_submitted.connect(_on_texto_enviado)

func configurar(pregunta: String, texto_inicial: String = ""):
	$Panel/VBoxContainer/Name.text = pregunta
	$Panel/VBoxContainer/LineEdit.text = texto_inicial

func _on_confirmar():
	var texto = $Panel/VBoxContainer/LineEdit.text.strip_edges()
	if texto == "":
		print("⚠️ El nombre no puede estar vacío")
		return # No permitir nombres vacíos
	
	texto_confirmado.emit(texto)
	queue_free()

func _on_cancelar():
	cancelado.emit()
	queue_free()

func _on_texto_enviado(texto: String):
	_on_confirmar()
