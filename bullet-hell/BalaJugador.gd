extends Area2D

@export var velocidad: float = 950.0
var direccion: Vector2 = Vector2.UP
var destruye_proyectiles: bool = false

func _process(delta: float) -> void:
	position += direccion * velocidad * delta
	if position.y < -50 or position.x < -50 or position.x > 600:
		queue_free()

func _on_area_entered(area: Area2D) -> void:
	if destruye_proyectiles and area.is_in_group("balas_enemigas"):
		area.queue_free()
