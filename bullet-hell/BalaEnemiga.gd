extends Area2D

var velocidad: float = 250.0
var direccion: Vector2 = Vector2.DOWN
var tiempo_detenido: bool = false

func _process(delta: float) -> void:
	if tiempo_detenido:
		return
	
	position += direccion * velocidad * delta
	
	if position.x < -60 or position.x > 600 or position.y < -60 or position.y > 1020:
		queue_free()

func congelar_y_redirigir(tiempo_pausa: float, nueva_velocidad: float) -> void:
	
	await get_tree().create_timer(0.6).timeout
	if not is_instance_valid(self): return
	velocidad = 0.0
	modulate = Color(1.315, 1.5, 1.5, 1.0) 
	
	
	await get_tree().create_timer(tiempo_pausa).timeout
	if not is_instance_valid(self): return
	
	
	direccion = Vector2.from_angle(randf_range(0, TAU))
	velocidad = nueva_velocidad
