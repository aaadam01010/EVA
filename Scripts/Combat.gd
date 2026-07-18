extends Control

# Estados del combate para controlar de quién es el turno
enum TurnState { PLAYER, ENEMY, DIALOGUE }
var current_turn = TurnState.PLAYER

@onready var sprite_enemigo = $Container/Enemytest
@onready var barra_vida_enemigo = $ProgressBar
@onready var barra_vida_ben = $PLAYERPANEL/HBoxContainer/ProgressBar

# --- CORRECCIÓN DE RUTAS (Se unificó todo a "Acciones") ---
@onready var botones_contenedor = $PanelDeAcciones/Acciones

@onready var btn_atacar = $PanelDeAcciones/Acciones/Atacar
@onready var btn_defender = $PanelDeAcciones/Acciones/Defender
@onready var btn_huir = $PanelDeAcciones/Acciones/Escapar
@onready var btn_objeto = $PanelDeAcciones/Acciones/Inventario

var timeline_inicio = "Inicio_Batalla_Amalgama"

func _ready():
	# Inicializar vida de Ben por si acaso
	if Global.ben_vida_actual <= 0:
		Global.ben_vida_actual = Global.ben_vida_maxima
		
	Global.ben_defendiendo = false
	
	# Cargar enemigo
	if Global.enemigo_sprite_ruta != "":
		sprite_enemigo.texture = load(Global.enemigo_sprite_ruta)
	
	# Configurar barra del enemigo
	barra_vida_enemigo.max_value = Global.enemigo_vida_maxima
	barra_vida_enemigo.value = Global.enemigo_vida_actual
	
	print("=== COMBATE INICIADO ===")
	
	# Iniciar diálogo y luego pasar al turno del jugador
	Dialogic.start(timeline_inicio)
	
func _process(_delta):
	# Ocultar botones mientras Dialogic está hablando
	if Dialogic.current_timeline != null:
		current_turn = TurnState.DIALOGUE
		botones_contenedor.hide()
	else:
		if current_turn == TurnState.DIALOGUE:
			current_turn = TurnState.PLAYER # Al terminar el diálogo, vuelve a ser turno del jugador
		botones_contenedor.show()
		
	# Actualizar visibilidad de botones según el turno
	habilitar_botones(current_turn == TurnState.PLAYER)

# ==========================================
# GESTIÓN DE TURNOS
# ==========================================

func start_enemy_turn():
	current_turn = TurnState.ENEMY
	print("=== TURNO DEL ENEMIGO ===")
	
	# Pausa dramática de 1 segundo para que se sienta que el enemigo "piensa"
	await get_tree().create_timer(1.0).timeout
	
	ejecutar_ia_enemigo()

func ejecutar_ia_enemigo():
	# IA Simple: 70% Ataque Normal, 30% Ataque Fuerte
	var rng = RandomNumberGenerator.new()
	rng.randomize()
	var tirada = rng.randi_range(1, 10)
	
	if tirada <= 7:
		print("Enemigo usa: Ataque Normal")
		aplicar_danio_al_jugador(Global.enemigo_ataque_base)
	else:
		print("Enemigo usa: ¡Ataque Fuerte!")
		# El ataque fuerte hace un 50% más de daño
		var danio_fuerte = int(Global.enemigo_ataque_base * 1.5)
		aplicar_danio_al_jugador(danio_fuerte)

func aplicar_danio_al_jugador(cantidad: int):
	var danio_final = cantidad
	
	# Mecánica de Defensa: Si Ben se defendió, el daño se reduce a la mitad (mínimo 1)
	if Global.ben_defendiendo:
		danio_final = max(1, int(cantidad * 0.5))
		print("¡Ben se defendió! El daño se reduce a: ", danio_final)
		
	Global.ben_vida_actual -= danio_final
	if Global.ben_vida_actual < 0:
		Global.ben_vida_actual = 0
		
	print("Ben recibe ", danio_final, " de daño. Vida restante: ", Global.ben_vida_actual)
	
	var tween_ben = create_tween()
	tween_ben.tween_property(barra_vida_ben, "value", Global.ben_vida_actual, 0.3)
		
	if Global.ben_vida_actual <= 0:
		print("=== BEN HA SIDO DERROTADO ===")
		game_over()
	else:
		# Pausa breve antes de devolver el control al jugador
		await get_tree().create_timer(1.0).timeout
		start_player_turn()

func start_player_turn():
	current_turn = TurnState.PLAYER
	Global.ben_defendiendo = false # La defensa solo dura un turno
	print("=== TURNO DEL JUGADOR ===")

# ==========================================
# ACCIONES DEL JUGADOR
# ==========================================

func _on_button_atacar_pressed():
	if current_turn != TurnState.PLAYER: return
	print("¡BEN ATACA!")
	
	var danio = Global.ben_ataque_base
	Global.enemigo_vida_actual -= danio
	if Global.enemigo_vida_actual < 0: Global.enemigo_vida_actual = 0
	
	actualizar_barra_enemigo()
	
	if Global.enemigo_vida_actual <= 0:
		enemigo_derrotado()
	else:
		start_enemy_turn()

func _on_button_defender_pressed():
	if current_turn != TurnState.PLAYER: return
	print("¡BEN SE DEFIENDE! (Daño reducido el próximo turno)")
	
	Global.ben_defendiendo = true
	Dialogic.start("Ben_Defiende")
	
	# Pasar inmediatamente al turno del enemigo
	start_enemy_turn()

func _on_button_huir_pressed():
	if current_turn != TurnState.PLAYER: return
	print("¡Intentando huir!")
	
	var rng = RandomNumberGenerator.new()
	rng.randomize()
	# 70% de probabilidad de escapar con éxito
	if rng.randi_range(1, 100) <= 70:
		print("¡Huida exitosa!")
		finalizar_combate()
	else:
		print("¡No pudiste huir!")
		Dialogic.start("Huida_Fallida")
		start_enemy_turn()

func _on_button_objeto_pressed():
	print("COMBATE: Botón Objeto presionado")
	
	if current_turn != TurnState.PLAYER: 
		print("No es tu turno, no puedes usar objetos.")
		return
	
	# Ocultamos los botones de combate para que no estorben
	botones_contenedor.hide()
	
	# Llamamos al inventario para que se abra
	InventarioGlobal.toggle_inventario()
	
func jugador_uso_objeto():
	print("=== TURNO DEL ENEMIGO (Tras usar objeto) ===")
	# El inventario se cerrará solo o el jugador lo cerrará con E/X.
	# Aseguramos que los botones vuelvan a estar ocultos y pasa el turno al enemigo.
	botones_contenedor.hide()
	start_enemy_turn()

# ==========================================
# FUNCIONES AUXILIARES
# ==========================================

func actualizar_barra_enemigo():
	var tween = create_tween()
	tween.tween_property(barra_vida_enemigo, "value", Global.enemigo_vida_actual, 0.3)

func habilitar_botones(estado: bool):
	if btn_atacar: btn_atacar.disabled = not estado
	if btn_defender: btn_defender.disabled = not estado
	if btn_huir: btn_huir.disabled = not estado
	if btn_objeto: btn_objeto.disabled = not estado

func enemigo_derrotado():
	print("=== ENEMIGO DERROTADO ===")
	await get_tree().create_timer(1.0).timeout
	finalizar_combate()

func game_over():
	print("GAME OVER")
	
	# Pequeña pausa dramática antes de mostrar la pantalla
	await get_tree().create_timer(1.5).timeout
	
	# Cambiar a la escena de Game Over
	get_tree().change_scene_to_file("res://Scenes/GameOver.tscn")

func finalizar_combate():
	print("=== FINALIZANDO COMBATE ===")
	if Global.escena_anterior != "":
		get_tree().change_scene_to_file(Global.escena_anterior)
	else:
		print("ERROR: No se guardó la escena anterior.")
		get_tree().change_scene_to_file("res://scenes/main.tscn")

# ==========================================
# REDIRECCIONES DE SEÑALES (Mapeo inglés -> español)
# ==========================================


func _on_escapar_pressed() -> void:
	_on_button_huir_pressed()


func _on_atacar_pressed() -> void:
	_on_button_atacar_pressed()


func _on_inventario_pressed() -> void:
	_on_button_objeto_pressed()


func _on_defender_pressed() -> void:
	_on_button_defender_pressed()
