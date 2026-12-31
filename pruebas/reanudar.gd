extends "res://pruebas/base.gd"
## La tecla que cierra un diálogo o la pausa no hace nada en el juego hasta soltarla y volver a apretarla.
## Y al completar un capítulo, atrás del cartel el juego queda en pausa.
## godot --headless --path . --fixed-fps 60 -s pruebas/reanudar.gd

var h: Historia


func _initialize() -> void:
	apartar()
	h = Principal.capitulo_nuevo(1)
	h.con_intro = false
	h.guardar = false
	root.add_child(h)
	await esperar(10)
	h._cerrar_dialogo()
	await esperar(5)
	for e in h.enemigos():
		e.free()
	var j := h.jugador
	for mantener: int in [1, 20]:
		var como := " (toque)" if mantener == 1 else " (mantenida)"
		await _charla()
		var esquivo := await _apretar(_de_tecla(KEY_SPACE), mantener, func(): return j.esquivando > 0.0)
		revisar(h.estado == Juego.JUGANDO, "Espacio cierra el diálogo" + como)
		revisar(not esquivo, "y no esquiva" + como)
		await _charla()
		j.energia = 100.0
		await _apretar(_de_tecla(KEY_E), mantener, func(): return false)
		revisar(h.estado == Juego.JUGANDO and j.energia == 100.0, "E cierra el diálogo y no gasta el especial" + como)
		await _charla()
		var tiro := await _apretar(_clic(), mantener, _hay_bala)
		revisar(h.estado == Juego.JUGANDO and not tiro, "el clic cierra el diálogo y no dispara" + como)
		h.pausar()
		await esperar(3)
		tiro = await _apretar(_clic(), mantener, _hay_bala)
		revisar(h.estado == Juego.JUGANDO and not tiro, "el clic sale de la pausa y no dispara" + como)
	j.espera_esquive = 0.0
	revisar(await _apretar(_de_tecla(KEY_SPACE), 3, func(): return j.esquivando > 0.0), "al volver a apretar Espacio, esquiva")
	await esperar(60)
	revisar(await _apretar(_clic(), 10, _hay_bala), "y el clic dispara")
	h.free()
	await _al_ganar()
	devolver()
	terminar()


func _al_ganar() -> void:
	h = Principal.capitulo_nuevo(1)
	h.con_intro = false
	h.guardar = false
	var ganar := [false]
	h.tramos = [func(): await h.hasta(func(): return ganar[0])]
	root.add_child(h)
	await esperar(10)
	var e := Enemigo.crear(h, "raptor", h.jugador.global_position + Vector3(0, 0, -9), h.escala)
	await esperar(30)
	ganar[0] = true
	await esperar(3)
	revisar(h.estado == Juego.VICTORIA and paused, "al completar el capítulo queda en pausa")
	var antes := [h.jugador.global_position, h.jugador.vida, e.global_position, h.reloj]
	await esperar(180)
	revisar(antes == [h.jugador.global_position, h.jugador.vida, e.global_position, h.reloj], "no se mueve nadie ni corre el tiempo")
	revisar(h.hud.t_estado > 2.0, "el cartel sigue animado")
	var sigue := [false]
	h.pidio_seguir.connect(func(): sigue[0] = true)
	await _apretar(_de_tecla(KEY_ENTER), 2, func(): return false)
	revisar(sigue[0] and not paused, "Enter saca la pausa y pasa al que viene")
	h.free()


func _charla() -> void:
	h.jugador.espera_esquive = 0.0
	h.hablar([["byte", "Fin."]])
	await esperar(3)
	h.hud.completar_linea()


func _hay_bala() -> bool:
	return h.mundo.get_children().any(func(n): return n is Bala)


func _de_tecla(cual: Key) -> InputEvent:
	var e := InputEventKey.new()
	e.keycode = cual
	e.physical_keycode = cual
	return e


func _clic() -> InputEvent:
	var e := InputEventMouseButton.new()
	e.button_index = MOUSE_BUTTON_LEFT
	return e


## Aprieta, mantiene unos cuadros y suelta. Devuelve si `paso` se cumplió en algún momento.
func _apretar(e: InputEvent, cuadros: int, paso: Callable) -> bool:
	var si := false
	for apretada in [true, false]:
		e = e.duplicate()
		e.pressed = apretada
		Input.parse_input_event(e)
		for i in cuadros if apretada else 8:
			await esperar(1)
			si = si or paso.call()
	return si
