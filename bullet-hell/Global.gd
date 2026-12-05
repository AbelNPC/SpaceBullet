extends Node

var multiplicador_balas: float = 1.0
var multiplicador_cadencia: float = 1.0
var volumen_general: float = 1.0

func set_dificultad(nivel: String) -> void:
	match nivel:
		"facil":
			multiplicador_balas = 0.35   
			multiplicador_cadencia = 1.65 
		"medio":
			multiplicador_balas = 0.72   
			multiplicador_cadencia = 1.25 
		"dificil":
			multiplicador_balas = 1.45  
			multiplicador_cadencia = 0.80

func set_volumen(valor: float) -> void:
	volumen_general = valor
	var bus_idx = AudioServer.get_bus_index("Master")
	AudioServer.set_bus_volume_db(bus_idx, linear_to_db(valor))
	AudioServer.set_bus_mute(bus_idx, valor <= 0.01)
