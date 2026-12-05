extends Area2D

signal vida_jefe_cambiada(vida_actual: int, vida_maxima: int)
signal jefe_derrotado

@export var escena_bala_enemiga: PackedScene
@export var vida_maxima: int = 2500

var vida_actual: int
var fase: int = 1
var angulo_espiral: float = 0.0
var desplazamiento_cuadricula: float = 0.0

var tiempo_movimiento: float = 0.0
var velocidad_movimiento: float = 1.6
var en_transicion: bool = false
const CENTRO_JEFE := Vector2(270, 180)

var mult_balas: float = 1.0
var mult_cadencia: float = 1.0

func aplicar_dificultad(m_balas: float, m_cadencia: float) -> void:
	mult_balas = m_balas
	mult_cadencia = m_cadencia

func _ready() -> void:
	mult_balas = Global.multiplicador_balas
	mult_cadencia = Global.multiplicador_cadencia
	
	vida_actual = vida_maxima
	en_transicion = true
	$TimerPatron.stop()
	
	position = Vector2(CENTRO_JEFE.x, -100)
	
	var tween = create_tween()
	tween.tween_property(self, "position", CENTRO_JEFE, 1.0).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	
	await tween.finished
	await get_tree().create_timer(0.8).timeout
	if not is_instance_valid(self):
		return
	
	en_transicion = false
	$TimerPatron.wait_time = 0.28 * mult_cadencia
	$TimerPatron.start()
	_on_timer_patron_timeout()

func _process(delta: float) -> void:
	if en_transicion:
		return
	
	tiempo_movimiento += delta * velocidad_movimiento
	var objetivo: Vector2 = CENTRO_JEFE
	
	if fase == 1:
		objetivo.x = CENTRO_JEFE.x + sin(tiempo_movimiento) * 170.0
	elif fase == 2 or fase == 3:
		objetivo = CENTRO_JEFE
	elif fase == 4:
		objetivo.x = CENTRO_JEFE.x + sin(tiempo_movimiento) * 160.0
		objetivo.y = CENTRO_JEFE.y + (1.0 - cos(tiempo_movimiento)) * 45.0
	else:
		
		objetivo.x = CENTRO_JEFE.x + sin(tiempo_movimiento) * 130.0
		objetivo.y = CENTRO_JEFE.y - (1.0 - cos(tiempo_movimiento)) * 20.0
	
	
	position = position.lerp(objetivo, 8.0 * delta)

func iniciar_transicion_fase(nueva_fase: int, nuevo_tiempo: float) -> void:
	if en_transicion:
		return
		
	fase = nueva_fase
	en_transicion = true
	$TimerPatron.stop()
	
	var tween = create_tween()
	tween.tween_property(self, "position", CENTRO_JEFE, 0.7).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	await tween.finished
	await get_tree().create_timer(0.5).timeout
	
	if not is_instance_valid(self):
		return
	
	
	tiempo_movimiento = 0.0
	en_transicion = false
	$TimerPatron.wait_time = nuevo_tiempo
	$TimerPatron.start()
	_on_timer_patron_timeout()

func _on_timer_patron_timeout() -> void:
	if not escena_bala_enemiga or en_transicion:
		return
	
	if fase == 1:
		disparar_espiral()
	elif fase == 2:
		ataque_perfect_freeze()
	elif fase == 3:
		ataque_cuadricula()
	elif fase == 4:
		ataque_tormenta_final()
	else:
		ataque_sakuya_tiempo_detenido()

func disparar_espiral() -> void:
	var cantidad_balas = max(6, int(36 * mult_balas))
	for i in range(cantidad_balas):
		var angulo = angulo_espiral + (i * TAU / cantidad_balas)
		var bala = crear_bala(Vector2.from_angle(angulo), 240.0)
		bala.modulate = Color(1.0, 0.0, 0.0, 1.0)
	angulo_espiral += 0.19

func ataque_perfect_freeze() -> void:
	var colores = [Color.RED, Color.YELLOW, Color.GREEN, Color.CYAN, Color.MAGENTA, Color.ORANGE]
	
	
	var total_hielo = max(25, int(105 * mult_balas))
	var oleadas = 5
	var balas_por_oleada = int(ceil(float(total_hielo) / oleadas))
	
	for o in range(oleadas):
		if not is_instance_valid(self) or fase != 2 or en_transicion:
			return
		
		for i in range(balas_por_oleada):
			var angulo = randf_range(0.0, TAU)
			var vel_dispersion = randf_range(140.0, 1250.0)
			var bala = crear_bala(Vector2.from_angle(angulo), vel_dispersion)
			bala.modulate = colores[(i + o) % colores.size()]
			
			bala.congelar_y_redirigir(1.4 - (o * 0.03), 210.0)
		
		
		await get_tree().process_frame
	
	await get_tree().create_timer(0.55).timeout
	if not is_instance_valid(self) or fase != 2 or en_transicion:
		return
	
	var radio_abanico = max(1, int(round(3 * mult_balas)))
	for rafaga in range(6):
		if not is_instance_valid(self) or fase != 2 or en_transicion:
			return
		
		var jugador = get_tree().get_first_node_in_group("jugador")
		if jugador:
			var dir = (jugador.global_position - $PuntoOrigen.global_position).normalized()
			var angulo_base = dir.angle()
			for j in range(-radio_abanico, radio_abanico + 1):
				var bala_apuntada = crear_bala(Vector2.from_angle(angulo_base + j * 0.11), 390.0)
				bala_apuntada.modulate = Color(1.0, 0.9, 0.2)
		
		await get_tree().create_timer(0.18).timeout

func ataque_cuadricula() -> void:
	desplazamiento_cuadricula = 37.5 if desplazamiento_cuadricula == 0.0 else 0.0
	
	var paso_x = max(50, int(85 / mult_balas))
	var paso_y = max(60, int(100 / mult_balas))
	
	for x in range(25 + int(desplazamiento_cuadricula), 540, paso_x):
		var bala_v = crear_bala_en_posicion(Vector2(x, -10), Vector2.DOWN, 255.0)
		bala_v.modulate = Color(0.3, 0.9, 1.0)
	
	for y in range(110 + int(desplazamiento_cuadricula), 980, paso_y):
		var bala_h = crear_bala_en_posicion(Vector2(-10, y), Vector2.RIGHT, 225.0)
		bala_h.modulate = Color(0.85, 0.4, 1.0)
	
	var jugador = get_tree().get_first_node_in_group("jugador")
	if jugador:
		var dir = (jugador.global_position - $PuntoOrigen.global_position).normalized()
		var angulo_base = dir.angle()
		var radio_abanico = max(1, int(round(2 * mult_balas)))
		for j in range(-radio_abanico, radio_abanico + 1):
			var bala_abanico = crear_bala(Vector2.from_angle(angulo_base + j * 0.16), 275.0)
			bala_abanico.modulate = Color(1.0, 0.45, 0.2)

func ataque_tormenta_final() -> void:
	var cantidad_anillo = max(8, int(26 * mult_balas))
	for i in range(cantidad_anillo):
		var angulo = angulo_espiral + (i * TAU / cantidad_anillo)
		var bala = crear_bala(Vector2.from_angle(angulo), 220.0)
		bala.modulate = Color(0.2, 0.7, 1.0)
	angulo_espiral -= 0.24
	
	var jugador = get_tree().get_first_node_in_group("jugador")
	if jugador:
		var dir = (jugador.global_position - $PuntoOrigen.global_position).normalized()
		var angulo_base = dir.angle()
		var radio_abanico = max(1, int(round(3 * mult_balas)))
		for j in range(-radio_abanico, radio_abanico + 1):
			var bala_apuntada = crear_bala(Vector2.from_angle(angulo_base + j * 0.14), 310.0)
			bala_apuntada.modulate = Color(1.0, 0.3, 0.5)

func ataque_sakuya_tiempo_detenido() -> void:
	var jugador = get_tree().get_first_node_in_group("jugador")
	if not jugador:
		return
	
	for b in get_tree().get_nodes_in_group("balas_enemigas"):
		b.tiempo_detenido = true
	
	var escena = get_tree().current_scene
	escena.modulate = Color(0.65, 0.75, 1.15)
	
	var centro_trampa = jugador.global_position
	var radio_trampa = 185.0
	var total_cuchillos = max(10, int(32 * mult_balas))
	var hueco = randi_range(0, total_cuchillos - 1)
	
	for i in range(total_cuchillos):
		if i == hueco or i == (hueco + 1) % total_cuchillos or (mult_balas < 1.0 and i == (hueco + 2) % total_cuchillos):
			continue
		
		var angulo_pos = i * TAU / total_cuchillos
		var pos_cuchillo = centro_trampa + Vector2.from_angle(angulo_pos) * radio_trampa
		var dir_ataque = (centro_trampa - pos_cuchillo).normalized().rotated(0.18)
		
		var cuchillo = crear_bala_en_posicion(pos_cuchillo, dir_ataque, 270.0)
		cuchillo.tiempo_detenido = true
		cuchillo.modulate = Color(1.0, 0.25, 0.35)
	
	var balas_cortina = max(4, int(18 * mult_balas))
	for k in range(balas_cortina):
		var ang_jefe = (PI / 2) + ((k - (balas_cortina - 1) / 2.0) * 0.12)
		var bala_extra = crear_bala(Vector2.from_angle(ang_jefe), 310.0)
		bala_extra.tiempo_detenido = true
		bala_extra.modulate = Color(0.85, 0.95, 1.0)
	
	await get_tree().create_timer(1.2).timeout
	if not is_instance_valid(self):
		return
	
	escena.modulate = Color.WHITE
	for b in get_tree().get_nodes_in_group("balas_enemigas"):
		if is_instance_valid(b):
			b.tiempo_detenido = false

func crear_bala(dir: Vector2, vel: float) -> Area2D:
	return crear_bala_en_posicion($PuntoOrigen.global_position, dir, vel)

func crear_bala_en_posicion(pos: Vector2, dir: Vector2, vel: float) -> Area2D:
	var bala = escena_bala_enemiga.instantiate()
	bala.global_position = pos
	bala.direccion = dir
	bala.velocidad = vel
	get_tree().current_scene.add_child(bala)
	return bala

func _on_area_entered(area: Area2D) -> void:
	if area.is_in_group("balas_jugador"):
		area.queue_free()
		recibir_dano(10)

func recibir_dano(cantidad: int) -> void:
	vida_actual -= cantidad
	vida_jefe_cambiada.emit(vida_actual, vida_maxima)
	
	if not en_transicion:
		var tween = create_tween()
		tween.tween_property($SpriteJefe, "modulate", Color(2, 2, 2), 0.04)
		tween.tween_property($SpriteJefe, "modulate", Color.WHITE, 0.04)
	
	if vida_actual <= 0:
		jefe_derrotado.emit()
		limpiar_balas_enemigas()
		queue_free()
	elif vida_actual <= vida_maxima * 0.2 and fase == 4:
		iniciar_transicion_fase(5, 2.6 * mult_cadencia)
	elif vida_actual <= vida_maxima * 0.4 and fase == 3:
		iniciar_transicion_fase(4, 0.34 * mult_cadencia)
	elif vida_actual <= vida_maxima * 0.6 and fase == 2:
		iniciar_transicion_fase(3, 1.25 * mult_cadencia)
	elif vida_actual <= vida_maxima * 0.8 and fase == 1:
		iniciar_transicion_fase(2, 2.8 * mult_cadencia)



func limpiar_balas_enemigas() -> void:
	for b in get_tree().get_nodes_in_group("balas_enemigas"):
		if is_instance_valid(b):
			b.queue_free()

func embestida_final(posicion_objetivo: Vector2) -> void:
	en_transicion = true
	$TimerPatron.stop()
	
	
	var direccion = (posicion_objetivo - global_position).normalized()
	if direccion == Vector2.ZERO:
		direccion = Vector2.DOWN
	
	var destino_fuera_pantalla = global_position + direccion * 1400.0
	
	var tween = create_tween()
	tween.tween_property(self, "global_position", destino_fuera_pantalla, 0.9).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)
	await tween.finished
	
	if is_instance_valid(self):
		queue_free()
