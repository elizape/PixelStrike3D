extends "res://pruebas/base.gd"
## Fotos de la introducción del capítulo 1, una cada tantos segundos.
## godot --path . --fixed-fps 60 -s pruebas/cine.gd -- carpeta [cada cuántos segundos]

func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	carpeta = args[0]
	var cada := float(args[1]) if args.size() > 1 else 1.5
	var juego := Capitulo1.new()
	juego.guardar = false
	root.add_child(juego)
	await process_frame
	RenderingServer.render_loop_enabled = false
	var sigue := InputEventAction.new()
	sigue.action = "ui_accept"
	sigue.pressed = true
	var proxima := 1.0
	var t_linea := 0.0
	while t < 90.0 and (t < 2.0 or not juego.plano.is_empty()):
		await process_frame
		t += 1.0 / 60.0
		t_linea += 1.0 / 60.0
		if juego.estado == Juego.DIALOGO and t_linea > 2.0:
			t_linea = 0.0
			juego._entrada(sigue)
		if t > proxima:
			proxima += cada
			await foto("cine_%05.1f" % t)
	revisar(t < 90.0 and juego.estado == Juego.DIALOGO, "la introducción termina y sigue el capítulo")
	juego._saltando = false
	juego.lineas = []
	juego.dialogo_cerrado.emit()
	await esperar(5)
	revisar(juego.jugador.camara.current, "al cerrar el diálogo vuelve la cámara del jugador")
	terminar()
