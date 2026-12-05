extends Control

const ESCENA_NIVEL := "res://Nivel.tscn"

@onready var menu_principal: VBoxContainer = $MenuPrincipal
@onready var menu_dificultad: VBoxContainer = $MenuDificultad
@onready var menu_settings: VBoxContainer = $MenuSettings
@onready var slider_volumen: HSlider = $MenuSettings/SliderVolumen
@onready var etiqueta_volumen: Label = $MenuSettings/EtiquetaVolumen


func _ready() -> void:
	mostrar_panel(menu_principal)
	
	slider_volumen.value = Global.volumen_general
	actualizar_texto_volumen(Global.volumen_general)
	

	$MenuPrincipal/BtnJugar.pressed.connect(func(): mostrar_panel(menu_dificultad))
	$MenuPrincipal/BtnSettings.pressed.connect(func(): mostrar_panel(menu_settings))
	

	$MenuDificultad/BtnFacil.pressed.connect(_iniciar_juego.bind("facil"))
	$MenuDificultad/BtnMedio.pressed.connect(_iniciar_juego.bind("medio"))
	$MenuDificultad/BtnDificil.pressed.connect(_iniciar_juego.bind("dificil"))
	$MenuDificultad/BtnVolverDif.pressed.connect(func(): mostrar_panel(menu_principal))
	
	# Controles Settings
	slider_volumen.value_changed.connect(_on_volumen_cambiado)
	$MenuSettings/BtnVolverSet.pressed.connect(func(): mostrar_panel(menu_principal))

func mostrar_panel(panel_activo: VBoxContainer) -> void:
	menu_principal.visible = (panel_activo == menu_principal)
	menu_dificultad.visible = (panel_activo == menu_dificultad)
	menu_settings.visible = (panel_activo == menu_settings)

func _iniciar_juego(dificultad: String) -> void:
	Global.set_dificultad(dificultad)
	get_tree().change_scene_to_file(ESCENA_NIVEL)

func _on_volumen_cambiado(nuevo_valor: float) -> void:
	Global.set_volumen(nuevo_valor)
	actualizar_texto_volumen(nuevo_valor)

func actualizar_texto_volumen(valor: float) -> void:
	etiqueta_volumen.text = "Volumen General: " + str(int(round(valor * 100))) + "%"
