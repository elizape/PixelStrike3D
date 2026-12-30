extends SceneTree
## Un jugador automático juega solo y se revisa que todo funcione.
## godot --headless --path . --fixed-fps 60 -s pruebas/bot.gd -- [segundos] [carpeta para capturas] [semilla]
var juego: Juego
var t := 0.0
var fallas := 0
var visto := {}
var _especial := false


func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	var duracion := float(args[0]) if args.size() > 0 else 120.0
	var carpeta := args[1] if args.size() > 1 else ""
	seed(int(args[2]) if args.size() > 2 else 1)
	juego = load("res://principal.tscn").instantiate()
	juego.guardar = false
	root.add_child(juego)
	await process_frame
	await process_frame
	if carpeta:
		await dibujar()
		root.get_texture().get_image().save_png(carpeta + "/inicio.png")
	revisar(paused and juego.estado == Juego.INICIO, "arranca en el inicio, en pausa")
	juego.empezar()
	juego.jugador.bot = mando
	var foto := 6.5
	# Sin placa de video dibujar es lento: solo se dibuja justo antes de cada captura.
	# Necesita --fixed-fps, y hay que sacarlo si el juego llega a usar partículas de GPU.
	if carpeta:
		RenderingServer.render_loop_enabled = false
	var vida_minima := 100.0
	while t < duracion:
		await physics_frame
		t += 1.0 / 60.0
		for e in juego.enemigos():
			visto[e.tipo] = visto.get(e.tipo, 0) + 1
			var p: Vector3 = e.global_position
			if absf(p.x) > 44 or absf(p.z) > 44 or p.y > 2.5:
				revisar(false, "enemigo fuera del mapa %s %s" % [e.tipo, p])
		vida_minima = minf(vida_minima, juego.jugador.vida)
		if juego.jugador.vida < 30.0 and juego.jugador.vida > 0.0:
			juego.jugador.vida = 100.0            # el bot no tiene que ser bueno
			visto["casi_muerto"] = visto.get("casi_muerto", 0) + 1
		if carpeta and t > foto:
			foto += 5.0
			await dibujar()
			root.get_texture().get_image().save_png("%s/t%03d.png" % [carpeta, int(t)])
			RenderingServer.render_loop_enabled = false
	print("oleada %d, bajas %d, xp %d, vida minima %d, visto %s" % [juego.oleada, juego.bajas, juego.xp, vida_minima, visto])
	if not carpeta:
		revisar(juego.oleada >= 4, "llega a la oleada 4 o más")
		revisar(visto.has("raptor") and visto.has("crawler") and visto.has("zyrak"), "aparecen las tres tropas")
		revisar(vida_minima < 100.0, "los enemigos hacen daño")
		revisar(_especial, "se pudo usar el Tiro Strike")
	juego.pausar()
	var antes := juego.oleada
	for i in 30:
		await physics_frame
	revisar(juego.oleada == antes and paused, "la pausa congela el juego")
	juego.empezar()
	juego.jugador.efectos.clear()
	juego.jugador.esquivando = 1.0
	juego.jugador.vida = 50.0
	juego.jugador.recibir_danio(10.0, Vector3.ZERO)
	revisar(juego.jugador.vida == 50.0, "esquivando no recibe daño")
	juego.jugador.esquivando = 0.0
	juego.jugador.recibir_danio(999.0, Vector3.ZERO)
	revisar(juego.estado == Juego.DERROTA, "morir lleva a la derrota")
	if carpeta:
		for i in 60:
			await process_frame
		await dibujar()
		root.get_texture().get_image().save_png(carpeta + "/derrota.png")
	juego.empezar()
	revisar(juego.jugador.vida == 100.0 and juego.oleada == 0 and juego.enemigos().is_empty(), "reiniciar empieza de cero")
	for i in 120:
		await physics_frame
	revisar(juego.oleada == 1, "después de reiniciar vuelve la oleada 1")
	print("FALLAS: %d" % fallas)
	quit(fallas)


func dibujar() -> void:
	RenderingServer.render_loop_enabled = true
	for i in 4:
		await process_frame


func revisar(bien: bool, que: String) -> void:
	if not bien:
		fallas += 1
	print(("ok    " if bien else "FALLA ") + que)


func mando() -> Dictionary:
	var j := juego.jugador
	var m := {mover = Vector2(sin(t * 0.7), cos(t * 0.45)) * 0.8, disparar = false, apuntar = fmod(t, 9.0) < 2.5,
		esquivar = fmod(t, 4.0) < 0.02, especial = false}
	if j.global_position.length() > 14.0:                 # vuelve al centro
		var c := (-j.global_position).rotated(Vector3.UP, -j.giro)
		m.mover = Vector2(c.x, c.z).normalized()
	var cerca: Enemigo = null
	for e: Enemigo in juego.enemigos():
		if e._ve_al_jugador() and (cerca == null or e.global_position.distance_to(j.global_position) < cerca.global_position.distance_to(j.global_position)):
			cerca = e
	if cerca:
		var d := cerca.centro() - j.camara.global_position
		var pulso := Vector3(sin(t * 2.3), sin(t * 3.1) * 0.5, cos(t * 1.7)) * d.length() * 0.05     # puntería humana
		d += pulso
		j.giro = lerp_angle(j.giro, atan2(-d.x, -d.z), 0.09)
		j.altura = lerpf(j.altura, atan2(d.y, Vector2(d.x, d.z).length()), 0.2)
		m.disparar = true
		if j.energia >= 100.0:
			m.especial = true
			_especial = true
	return m
