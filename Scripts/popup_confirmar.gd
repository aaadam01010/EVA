extends CanvasLayer

signal confirmado
signal cancelado

func _ready():
	process_mode = Node.PROCESS_MODE_ALWAYS
	
	$Panel/VBoxContainer/HBoxContainer/Yes.pressed.connect(_on_si)
	$Panel/VBoxContainer/HBoxContainer/No.pressed.connect(_on_no)

func configurar(mensaje: String):
	$Panel/VBoxContainer/Label.text = mensaje

func _on_si():
	confirmado.emit()
	queue_free()

func _on_no():
	cancelado.emit()
	queue_free()
