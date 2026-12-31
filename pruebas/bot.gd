extends "res://pruebas/base.gd"
## Un jugador automático juega solo al arcade y se revisa que todo funcione.
## godot --headless --path . --fixed-fps 60 -s pruebas/bot.gd -- [segundos] [personaje] [semilla] [carpeta para capturas]
var juego: Arcade
var visto := {}
var _especial := false


func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	var duracion := float(args[0]) if args.size() > 0 else 120.0
	seed(int(args[2]) if args.size() > 2 else 1)
	carpeta = args[3] if args.size() > 3 else ""
	juego = Arcade.new()
	juego.personaje = args[1] if args.size() > 1 else "byte"
	juego.guardar = false
	root.add_child(juego)
	await process_frame
	juego.jugador.bot = mando
	var proxima := 8.0
	if carpeta:
		RenderingServer.render_loop_enabled = false
	var vida_minima := 1000.0
	while t < duracion:
		await physics_frame
		t += 1.0 / 60.0
		for e in juego.enemigos():
			visto[e.tipo] = visto.get(e.tipo, 0) + 1
			var p: Vector3 = e.global_position
			if absf(p.x) > 44 or absf(p.z) > 44 or p.y > 2.5:
				revisar(false, "enemigo fuera del mapa %s %s" % [e.tipo, p])
		vida_minima = minf(vida_minima, juego.jugador.vida)
		if juego.jugador.vida < 35.0 and juego.jugador.vida > 0.0:
			juego.jugador.vida = juego.jugador.vida_max            # el bot no tiene que ser bueno
		if carpeta and t > proxima:
			proxima += 7.0
			await foto("%s_%03d" % [juego.personaje, int(t)])
	print("%s: oleada %d, bajas %d, xp %d, vida minima %d, visto %s" % [juego.personaje, juego.oleada, juego.bajas, juego.xp, vida_minima, visto])
	if not carpeta:
		revisar(juego.oleada >= 4, "llega a la oleada 4 o más")
		revisar(visto.has("raptor") and visto.has("crawler") and visto.has("zyrak"), "aparecen las tres tropas")
		revisar(vida_minima < juego.jugador.vida_max, "los enemigos hacen daño")
		revisar(_especial, "se pudo usar el especial")
	juego.pausar()
	var antes := juego.oleada
	await esperar(30)
	revisar(juego.oleada == antes and paused, "la pausa congela el juego")
	juego.continuar()
	juego.jugador.efectos.clear()
	juego.jugador._corrida.clear()
	juego.jugador.esquivando = 1.0
	juego.jugador.vida = 50.0
	juego.jugador.recibir_danio(10.0, Vector3.ZERO)
	revisar(juego.jugador.vida == 50.0, "esquivando no recibe daño")
	juego.jugador.esquivando = 0.0
	juego.jugador.recibir_danio(999.0, Vector3.ZERO)
	revisar(juego.estado == Juego.DERROTA, "morir lleva a la derrota")
	await esperar(60)
	await foto("derrota")
	juego.reintentar()
	revisar(juego.jugador.vida == juego.jugador.vida_max and juego.oleada == 0 and juego.enemigos().is_empty(), "reiniciar empieza de cero")
	await esperar(120)
	revisar(juego.oleada == 1, "después de reiniciar vuelve la oleada 1")
	terminar()


func mando() -> Dictionary:
	var j := juego.jugador
	var m := {mover = Vector2(sin(t * 0.7), cos(t * 0.45)) * 0.8, disparar = false, apuntar = fmod(t, 9.0) < 2.5,
		esquivar = fmod(t, 4.0) < 0.02, especial = false}
	if j.global_position.length() > 14.0:                 # vuelve al centro
		var c := (-j.global_position).rotated(Vector3.UP, -j.giro)
		m.mover = Vector2(c.x, c.z).normalized()
	pelear(juego, m)
	_especial = _especial or m.especial
	return m
