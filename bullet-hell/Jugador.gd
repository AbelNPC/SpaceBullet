extends Area2D

signal vida_cambiada(vidas_actuales: int)
signal bombas_cambiadas(bombas_actuales: int)
signal jugador_murio

@export var escena_bala: PackedScene
@export var sensibilidad: float = 1.15
@export var vidas: int = 3
@export var bombas: int = 3

var tamano_pantalla: Vector2
var es_invencible: bool = false
var combate_iniciado: bool = false

func _ready() -> void:
	if Global.multiplicador_balas < 1.0:
		vidas = 5
		bombas = 4
	tamano_pantalla = get_viewport_rect().size
	position = Vector2(tamano_pantalla.x / 2, tamano_pantalla.y - 120)
	$TimerDisparo.stop()

func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch and event.pressed:
		if not combate_iniciado:
			combate_iniciado = true
			$TimerDisparo.start()
			_on_timer_disparo_timeout()
		elif event.double_tap:
			activar_abanico_bomba()
	
	if event is InputEventScreenDrag:
		if not combate_iniciado:
			combate_iniciado = true
			$TimerDisparo.start()
			_on_timer_disparo_timeout()
		position += event.relative * sensibilidad
		position.x = clamp(position.x, 24.0, tamano_pantalla.x - 24.0)
		position.y = clamp(position.y, 24.0, tamano_pantalla.y - 24.0)

func activar_abanico_bomba() -> void:
	if bombas <= 0 or not escena_bala:
		return
	
	bombas -= 1
	bombas_cambiadas.emit(bombas)
	activar_invencibilidad_corta()
	
	
	var cantidad = 21
	var apertura = deg_to_rad(120.0)
	for i in range(cantidad):
		var progreso = float(i) / (cantidad - 1) - 0.5
		var angulo = -PI / 2 + progreso * apertura
		var bala = escena_bala.instantiate()
		bala.global_position = global_position
		bala.rotation = angulo + PI / 2
		bala.scale = Vector2(1.6, 1.6)
		bala.modulate = Color(0.3, 1.0, 1.0)
		if "direccion" in bala:
			bala.direccion = Vector2.from_angle(angulo)
		if "destruye_proyectiles" in bala:
			bala.destruye_proyectiles = true
		get_tree().current_scene.add_child(bala)
		
func _on_timer_disparo_timeout() -> void:
	if escena_bala:
		for punto in [$PuntoDisparoIzq, $PuntoDisparoDer]:
			var bala = escena_bala.instantiate()
			bala.global_position = punto.global_position
			get_tree().current_scene.add_child(bala)

func recibir_dano() -> void:
	if es_invencible:
		return
	
	vidas -= 1
	vida_cambiada.emit(vidas)
	
	if vidas <= 0:
		jugador_murio.emit()
		queue_free()
	else:
		activar_invencibilidad()

func activar_invencibilidad() -> void:
	es_invencible = true
	var tween = create_tween().set_loops(10)
	tween.tween_property($SpriteNave, "modulate:a", 0.2, 0.1)
	tween.tween_property($SpriteNave, "modulate:a", 1.0, 0.1)
	await tween.finished
	es_invencible = false

func activar_invencibilidad_corta() -> void:
	es_invencible = true
	var tween = create_tween().set_loops(5)
	tween.tween_property($SpriteNave, "modulate:a", 0.4, 0.08)
	tween.tween_property($SpriteNave, "modulate:a", 1.0, 0.08)
	await tween.finished
	es_invencible = false

func _on_area_entered(area: Area2D) -> void:
	if area.is_in_group("balas_enemigas") or area.is_in_group("enemigos"):
		if area.is_in_group("balas_enemigas"):
			area.queue_free()
		recibir_dano()
