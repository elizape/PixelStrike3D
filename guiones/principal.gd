class_name Principal
extends Node
## Arranca el juego: muestra el menú y crea el modo elegido.

const CAPITULOS := 14                    # hasta dónde llega la historia
const TRAMOS := [4, 4, 4, 3, 4, 4, 4, 2, 4, 4, 4, 4, 4, 3]      # cuántos tiene cada capítulo, para el porcentaje jugado

var modo: Juego
var menu: Menu


func _ready() -> void:
	Ajustes.registrar_teclas()
	Input.use_accumulated_input = false
	ir_al_menu()


func ir_al_menu() -> void:
	_sacar_modo()
	menu = Menu.new()
	menu.principal = self
	add_child(menu)


func jugar_arcade(personaje: String) -> void:
	_sacar_menu()
	_sacar_modo()
	modo = Arcade.new()
	modo.personaje = personaje
	modo.pidio_salir.connect(ir_al_menu)
	add_child(modo)


func jugar_historia(capitulo := 1, tramo := 0, intro := true, muertes := 0) -> void:
	_sacar_menu()
	_sacar_modo()
	var h := capitulo_nuevo(capitulo)
	h.tramo = tramo
	h.con_intro = intro
	h.muertes = muertes
	h.pidio_salir.connect(ir_al_menu)
	h.pidio_reintentar.connect(func(): jugar_historia(capitulo, h.tramo, false, h.muertes), CONNECT_DEFERRED)
	h.pidio_seguir.connect(func(): jugar_historia(capitulo + 1), CONNECT_DEFERRED)
	modo = h
	add_child(h)


static func capitulo_nuevo(n: int) -> Historia:
	return load("res://guiones/capitulos/capitulo_%d.gd" % n).new()


func _sacar_modo() -> void:
	if modo:
		remove_child(modo)
		modo.queue_free()
		modo = null


func _sacar_menu() -> void:
	if menu:
		remove_child(menu)
		menu.queue_free()
		menu = null


func _input(evento: InputEvent) -> void:
	if evento is InputEventKey and evento.pressed and not evento.echo and evento.keycode == KEY_F11:
		var completa := DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED if completa else DisplayServer.WINDOW_MODE_FULLSCREEN)
