extends SceneTree
## Manda teclas y clics de verdad, como si jugara una persona.
## godot --headless --path . --fixed-fps 60 -s pruebas/teclas.gd
var fallas := 0

func _initialize() -> void:
	var juego: Juego = load("res://principal.tscn").instantiate()
	juego.guardar = false
	root.add_child(juego)
	await esperar(3)
	await tecla(KEY_ENTER, 2)
	revisar(juego.estado == Juego.JUGANDO, "Enter empieza")
	var j := juego.jugador
	var z := j.global_position.z
	await tecla(KEY_W, 40)
	revisar(j.global_position.z < z - 2.0, "W avanza")
	var x := j.global_position.x
	await tecla(KEY_D, 40)
	revisar(j.global_position.x > x + 2.0, "D va a la derecha")
	var clic := InputEventMouseButton.new()
	clic.button_index = MOUSE_BUTTON_LEFT
	clic.pressed = true
	Input.parse_input_event(clic)
	await esperar(5)
	revisar(juego.mundo.get_children().any(func(n): return n is Bala), "el clic dispara")
	clic = clic.duplicate()
	clic.pressed = false
	Input.parse_input_event(clic)
	await tecla(KEY_SPACE, 3)
	revisar(j.esquivando > 0.0, "Espacio esquiva")
	await esperar(40)
	j.energia = 100.0
	await tecla(KEY_E, 3)
	revisar(j.energia < 100.0, "E lanza el Tiro Strike")
	await tecla(KEY_M, 2)
	revisar(juego.estado == Juego.PAUSA, "M pausa")
	await tecla(KEY_M, 2)
	revisar(juego.estado == Juego.JUGANDO, "M continúa")
	await tecla(KEY_ESCAPE, 2)
	await tecla(KEY_R, 2)
	revisar(juego.estado == Juego.JUGANDO and juego.jugador != j, "R reinicia desde la pausa")
	print("FALLAS: %d" % fallas)
	quit(fallas)

func tecla(cual: Key, cuadros: int) -> void:
	for apretada in [true, false]:
		var e := InputEventKey.new()
		e.keycode = cual
		e.physical_keycode = cual
		e.pressed = apretada
		Input.parse_input_event(e)
		await esperar(cuadros if apretada else 2)

func esperar(cuadros: int) -> void:
	for i in cuadros:
		await physics_frame
		await process_frame

func revisar(bien: bool, que: String) -> void:
	fallas += int(not bien)
	print(("ok    " if bien else "FALLA ") + que)
