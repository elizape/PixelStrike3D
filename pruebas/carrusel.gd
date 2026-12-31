extends "res://pruebas/base.gd"
## El carrusel de capítulos y el porcentaje jugado.
## godot --headless --path . --fixed-fps 60 -s pruebas/carrusel.gd -- [carpeta para capturas, con ventana]

func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	carpeta = args[0] if args.size() > 0 else ""
	apartar()
	await _probar()
	devolver()
	terminar()


func _guardar(cap: int, tramo: int) -> void:
	var h := Historia.new()
	h._guardar(cap, tramo)
	h.free()


func _probar() -> void:
	for n in Principal.CAPITULOS:
		var h := Principal.capitulo_nuevo(n + 1)
		revisar(h.tramos.size() == Principal.TRAMOS[n], "Principal.TRAMOS coincide con el capítulo %d" % (n + 1))
		h.free()
	revisar(Historia.porcentaje() == 0, "sin jugar es 0%")
	_guardar(3, 2)                                        # 4 + 4 + 2 de 52
	revisar(Historia.porcentaje() == 19, "cuenta los tramos terminados")
	_guardar(1, 0)
	revisar(Historia.porcentaje() == 19 and Historia.guardado().maximo == 3, "rejugar no baja el porcentaje")
	_guardar(3, 0)
	revisar(Historia.porcentaje() == 19, "tampoco al rejugar el último alcanzado")

	var p: Principal = load("res://principal.tscn").instantiate()
	root.add_child(p)
	await esperar(30)
	await tecla(KEY_ENTER)
	await esperar(20)
	await foto("historia")
	await tecla(KEY_DOWN)
	await tecla(KEY_ENTER)
	revisar(p.menu.pagina == "capitulos" and p.menu.indice == 2, "abre en el capítulo que se está jugando")
	await tecla(KEY_A)
	revisar(p.menu.indice == 1, "A va a la izquierda")
	revisar(p.menu._lienzo.pulso[-1] > 0.0 and p.menu._lienzo.pulso[1] == 0.0, "se anima solo la flecha de ese lado")
	await foto("carrusel_pulso")
	await esperar(40)
	revisar(p.menu._lienzo.pulso[-1] == 0.0, "la animación de la flecha termina")
	await foto("carrusel")
	await tecla(KEY_D)
	revisar(p.menu.indice == 2, "D va a la derecha")
	await tecla(KEY_LEFT)
	await tecla(KEY_LEFT)
	await tecla(KEY_LEFT)
	revisar(p.menu.indice == 0, "la flecha izquierda también, y frena en el primero")
	for i in 3:
		await tecla(KEY_RIGHT)
	revisar(p.menu.indice == 3, "la flecha derecha también")
	await esperar(40)
	await foto("carrusel_bloqueado")
	await tecla(KEY_ENTER)
	await esperar(3)
	revisar(p.modo == null, "un capítulo sin alcanzar no se puede jugar")
	await tecla(KEY_ESCAPE)
	revisar(p.menu.pagina == "historia", "Esc vuelve a la historia")
	_guardar(15, 0)
	revisar(Historia.porcentaje() == 100, "con la historia terminada es 100%")
	await tecla(KEY_DOWN)
	p.menu._ir("capitulos")
	revisar(p.menu.indice == 13, "terminada, abre en el último")
	await tecla(KEY_D)
	revisar(p.menu.indice == 13, "frena en el último")
	await esperar(20)
	await foto("carrusel_final")
	if DisplayServer.get_name() == "headless":            # con ventana manda el cursor de verdad
		await _clic(p.menu._lienzo._flecha_carrusel(-1).get_center())
		revisar(p.menu.indice == 12, "clic en la flecha")
		await esperar(40)
		await _clic(p.menu._lienzo._tarjeta(11).get_center() - Vector2(100, 0))
		revisar(p.menu.indice == 11, "clic en la tarjeta del costado")
		await esperar(40)
		await _clic(p.menu._lienzo._caja_volver().get_center())
		revisar(p.menu.pagina == "historia", "clic en volver")
	p.menu._ir("capitulos")
	await tecla(KEY_A)
	await tecla(KEY_ENTER)
	await esperar(5)
	revisar(p.modo is Historia and p.modo.numero == 13 and p.modo.tramo == 0, "Enter juega el capítulo elegido")


func _clic(donde: Vector2) -> void:
	donde = root.get_final_transform() * donde
	var m := InputEventMouseMotion.new()
	m.position = donde
	m.global_position = donde
	Input.parse_input_event(m)
	await esperar(2)
	for apretado in [true, false]:
		var e := InputEventMouseButton.new()
		e.button_index = MOUSE_BUTTON_LEFT
		e.position = donde
		e.global_position = donde
		e.pressed = apretado
		Input.parse_input_event(e)
		await esperar(2)
