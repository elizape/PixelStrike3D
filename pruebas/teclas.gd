extends "res://pruebas/base.gd"
## Manda teclas y clics de verdad, como si jugara una persona: menús, arcade, historia y reintento.
## godot --headless --path . --fixed-fps 60 -s pruebas/teclas.gd -- [carpeta para capturas]

func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	carpeta = args[0] if args.size() > 0 else ""
	apartar()
	await _probar()
	devolver()
	terminar()


func _probar() -> void:
	var p: Principal = load("res://principal.tscn").instantiate()
	root.add_child(p)
	await esperar(30)
	await foto("menu")
	revisar(p.menu != null and p.modo == null, "arranca en el menú")

	# Arcade: segunda opción, elegir a Bellum
	await tecla(KEY_DOWN)
	await tecla(KEY_ENTER)
	revisar(p.menu.pagina == "personajes", "Modo arcade lleva a elegir personaje")
	await tecla(KEY_D)
	await esperar(60)
	await foto("bloqueado")
	await tecla(KEY_ENTER)
	await esperar(3)
	revisar(p.modo == null, "Jade está bloqueada al empezar")
	var guardado := ConfigFile.new()
	guardado.set_value("historia", "maximo", 15)
	guardado.save(Historia.RUTA)
	await tecla(KEY_D)
	await esperar(60)
	await foto("kratos")
	await tecla(KEY_D)
	await esperar(60)
	await foto("personajes")
	await tecla(KEY_ENTER)
	await esperar(3)
	DirAccess.remove_absolute(Historia.RUTA)
	revisar(p.modo is Arcade and p.modo.personaje == "bellum", "se juega al arcade con Bellum")
	var juego := p.modo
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
	revisar(j.energia < 100.0, "E lanza el especial")
	var hombro := func(): return (j._brazo.global_position - j.global_position).dot(Vector3.RIGHT.rotated(Vector3.UP, j.giro))
	Jugador.lado_camara = 1.0
	await esperar(60)
	revisar(hombro.call() > 0.5, "la cámara arranca sobre el hombro derecho")
	await tecla(KEY_V)
	await esperar(60)
	await foto("hombro_izquierdo")
	revisar(hombro.call() < -0.5 and Jugador._lado_guardado() < 0.0, "V la pasa al izquierdo y queda guardado")
	await tecla(KEY_M)
	revisar(juego.estado == Juego.PAUSA, "M pausa")
	await tecla(KEY_W)
	await foto("pausa_camara")
	await tecla(KEY_D)
	revisar(Jugador.lado_camara > 0.0 and Jugador._lado_guardado() > 0.0, "desde la pausa vuelve al derecho")
	await tecla(KEY_S)
	var vol := Sonido.volumen("Musica")
	await tecla(KEY_S)
	await tecla(KEY_A)
	await esperar(5)
	await foto("pausa")
	revisar(juego.estado == Juego.PAUSA and is_equal_approx(Sonido.volumen("Musica"), vol - 0.1), "S y A bajan la música desde la pausa")
	Sonido.cambiar_volumen("Musica", vol)
	await tecla(KEY_M)
	revisar(juego.estado == Juego.JUGANDO, "M continúa")
	await tecla(KEY_ESCAPE)
	await tecla(KEY_R)
	revisar(juego.estado == Juego.JUGANDO and juego.jugador != j, "R reinicia desde la pausa")
	await tecla(KEY_M)
	await tecla(KEY_T)
	revisar(p.menu != null and p.modo == null and not paused, "T vuelve al menú")

	# Historia
	await tecla(KEY_ENTER)
	await tecla(KEY_ENTER)
	await esperar(5)
	revisar(p.modo is Capitulo1 and p.modo.estado == Juego.CINE, "la historia empieza con la introducción")
	await tecla(KEY_ESCAPE)
	await esperar(10)
	revisar(p.modo.estado == Juego.DIALOGO, "Esc salta la introducción y empieza el diálogo")
	for i in 8:
		await tecla(KEY_ENTER)
	revisar(p.modo.estado == Juego.JUGANDO, "Enter pasa los diálogos")
	p.jugar_historia(1, 1, false)
	await esperar(20)
	var h: Historia = p.modo
	h.jugador.global_position = Mapa1.TABLERO_1 + Vector3(0, 0.1, -1)
	await esperar(10)
	var antes := h.jugador.energia
	h.jugador.energia = 100.0
	await tecla(KEY_E)
	await esperar(20)
	revisar(h.objetivo.contains("1/2") and h.jugador.energia == 100.0, "E usa el tablero y no gasta el especial")
	h.jugador.recibir_danio(999.0, Vector3.ZERO)
	await esperar(70)
	revisar(h.estado == Juego.DERROTA, "se puede morir en la historia")
	await tecla(KEY_ENTER)
	await esperar(10)
	revisar(p.modo != h and p.modo.tramo == 1 and p.modo.muertes == 1 and p.modo.estado == Juego.JUGANDO, "reintentar vuelve al punto de control")
	await tecla(KEY_M)
	await tecla(KEY_T)
	await tecla(KEY_ENTER)
	revisar(p.menu.opciones()[0].begins_with("CONTINUAR"), "el menú ofrece continuar")
	await foto("continuar")
	await tecla(KEY_ENTER)
	await esperar(5)
	revisar(p.modo is Capitulo1 and p.modo.tramo == 1, "continuar sigue desde el punto de control")
	p.jugar_historia(2, 3, false)
	await esperar(10)
	p.modo.estado = Juego.VICTORIA
	p.modo.hud.t_estado = 1.0
	await tecla(KEY_ENTER)
	await esperar(10)
	revisar(p.modo is Historia and p.modo.numero == 3 and p.modo.estado == Juego.CINE, "al ganar, Enter sigue con el capítulo que viene")
