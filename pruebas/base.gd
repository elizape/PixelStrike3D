extends SceneTree
## Lo que comparten las pruebas: revisar, sacar fotos y apuntar como lo haría una persona.
var fallas := 0
var t := 0.0
var carpeta := ""


func revisar(bien: bool, que: String) -> void:
	fallas += int(not bien)
	print(("ok    " if bien else "FALLA ") + que)


func terminar() -> void:
	print("FALLAS: %d" % fallas)
	quit(fallas)


func esperar(cuadros: int) -> void:
	for i in cuadros:
		await physics_frame
		await process_frame


## Sin placa de video dibujar es lento: solo se dibuja justo antes de cada captura.
func foto(nombre: String) -> void:
	if not carpeta:
		return
	RenderingServer.render_loop_enabled = true
	for i in 4:
		await process_frame
	root.get_texture().get_image().save_png("%s/%s.png" % [carpeta, nombre])
	RenderingServer.render_loop_enabled = false


func tecla(cual: Key, cuadros := 2) -> void:
	for apretada in [true, false]:
		var e := InputEventKey.new()
		e.keycode = cual
		e.physical_keycode = cual
		e.pressed = apretada
		Input.parse_input_event(e)
		await esperar(cuadros if apretada else 2)


## Suma al mando el apuntar y tirarle al enemigo visible más cercano.
func pelear(juego: Juego, m: Dictionary) -> bool:
	var j := juego.jugador
	var cerca: Enemigo = null
	for e: Enemigo in juego.enemigos():
		if e._ve_al_jugador() and (cerca == null or e.global_position.distance_to(j.global_position) < cerca.global_position.distance_to(j.global_position)):
			cerca = e
	if cerca == null:
		return false
	var d := cerca.centro() - j.camara.global_position
	d += Vector3(sin(t * 2.3), sin(t * 3.1) * 0.5, cos(t * 1.7)) * d.length() * 0.05     # puntería humana
	j.giro = lerp_angle(j.giro, atan2(-d.x, -d.z), 0.09)
	j.altura = lerpf(j.altura, atan2(d.y, Vector2(d.x, d.z).length()), 0.2)
	m.disparar = true
	m.especial = j.energia >= 100.0
	return true
