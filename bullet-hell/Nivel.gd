extends Node2D

@onready var barra_jefe: ProgressBar = $UI/BarraVidaJefe
@onready var texto_vidas: Label = $UI/TextoVidas
@onready var texto_bombas: Label = $UI/TextoBombas
@onready var panel_final: VBoxContainer = $UI/PanelFinal
@onready var texto_resultado: Label = $UI/TextoResultado

var jugador: Area2D
var jefe: Area2D

func _ready() -> void:
	panel_final.visible = false
	
	jefe = get_tree().get_first_node_in_group("enemigos")
	if jefe:
		barra_jefe.max_value = jefe.vida_maxima
		barra_jefe.value = jefe.vida_maxima
		jefe.vida_jefe_cambiada.connect(_on_vida_jefe_cambiada)
		jefe.jefe_derrotado.connect(_on_jefe_derrotado)
	
	jugador = get_tree().get_first_node_in_group("jugador")
	if jugador:
		texto_vidas.text = "Vidas: " + str(jugador.vidas)
		texto_bombas.text = "Bombas: " + str(jugador.bombas)
		jugador.vida_cambiada.connect(_on_vida_jugador_cambiada)
		jugador.bombas_cambiadas.connect(_on_bombas_cambiadas)
		jugador.jugador_murio.connect(_on_jugador_murio)

func _on_vida_jefe_cambiada(vida_actual: int, vida_maxima: int) -> void:
	barra_jefe.max_value = vida_maxima
	barra_jefe.value = vida_actual

func _on_vida_jugador_cambiada(vidas_actuales: int) -> void:
	texto_vidas.text = "Vidas: " + str(vidas_actuales)

func _on_bombas_cambiadas(bombas_actuales: int) -> void:
	texto_bombas.text = "Bombas: " + str(bombas_actuales)

func _on_jefe_derrotado() -> void:
	barra_jefe.visible = false
	texto_resultado.text = "¡VICTORIA!"
	texto_resultado.modulate = Color(0.4, 1.0, 0.6)
	panel_final.visible = true

func _on_jugador_murio() -> void:
	texto_vidas.text = "Vidas: 0"
	
	if is_instance_valid(jefe) and is_instance_valid(jugador):
		jefe.embestida_final(jugador.global_position)
		await get_tree().create_timer(0.75).timeout
	
	texto_resultado.text = "GAME OVER"
	texto_resultado.modulate = Color(1.0, 0.3, 0.3)
	panel_final.visible = true

func _on_boton_reiniciar_pressed() -> void:
	get_tree().change_scene_to_file("res://Menu.tscn")
