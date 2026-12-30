class_name Capitulo8
extends Historia
## Capítulo 8: El que volvió de las sombras. Un hangar a oscuras, tres celdas y Kratos. Final de la Parte 2.

var mapa: Mapa8


func _init() -> void:
	numero = 8
	con_escala = 7
	nombre = "El que volvió de las sombras"
	fondo = -15.0
	tramos = [_hangar, _sombra]
	inicios = [[Vector3(0, 0.05, 36), 0.0], [Vector3(0, 0.05, 20), 0.0]]


func _escenario() -> Node3D:
	mapa = Mapa8.new()
	return mapa


# ============================================================================
func _hangar() -> void:
	formar_equipo(["byte", "jade"])
	jugador.linterna.visible = true
	corazones([Vector3(-28, 0, 10), Vector3(33, 6, -14), Vector3(14, 0, 30), Vector3(-33, 6, -34)])
	cristales_en([Vector3(-33, 6, -20), Vector3(0, 6, -33), Vector3(33, 6, -36), Vector3(-33, 0, 38), Vector3(33, 0, 23), Vector3(-26, 0, -30), Vector3(24, 0, -28)])
	barriles([Vector3(-8, 0, 28), Vector3(16, 0, 10), Vector3(-20, 0, 8), Vector3(10, 0, -6)])
	await hablar([
		["jade", "Ahí está. Tanque vacío, pero entera. Con tres celdas de combustible nos vamos."],
		["byte", "Vos traé las celdas. Yo... no, ya vienen. Los dos."]])
	hud.avisar("F: linterna", Color("ffe08a"))
	var sigue := [true]
	_tanda(["guardia", "igneo", "dron", "escudo", "igneo", "elite"], sigue)
	await usar_todos(Mapa8.CELDAS.map(func(p): return para_juntar(p, "agarrar la celda de combustible", Color("5ae6ff"))), "Buscá las tres celdas de combustible")
	await usar_todos([[Mapa8.NAVE + Vector3(-7.5, 0.05, 3), "cargar las celdas", func(): sonido.sonar(["powerup"], -4.0, 0.8)]], "Cargá las celdas en la nave")
	objetivo = "Despejá el hangar"
	await hasta(func(): return not sigue[0] and quedan() == 0)
	objetivo = "Encendé la nave"
	marca = Mapa8.TERMINAL
	var t := terminal(Mapa8.TERMINAL, null, 6)
	await hasta(func(): return not t.activo and hackeo == null)
	marca = null
	objetivo = "Aguantá mientras calientan los motores"
	await oleada(["elite", "igneo", "igneo", "escudo", "dron", "guardia"], Mapa8.BOCAS, 1.0)
	objetivo = ""
	await esperar(1.5)


func _tanda(tipos: Array, sigue: Array) -> void:
	await esperar(4.0)
	await oleada(tipos, Mapa8.BOCAS, 3.0, 3)
	sigue[0] = false


# ============================================================================
func _sombra() -> void:
	formar_equipo(["byte", "jade"])
	objetivo = ""
	corazones([Vector3(-14, 0, 26), Vector3(14, 0, 26)])
	var otra_vez := muertes > 0 and empezo == 1
	if jugador.global_position.z < 0.0 or jugador.global_position.y > 1.0:
		await llegar(Mapa8.CENTRO + Vector3(0, 0, 8), 5.0, "Algo cambió en el hangar")
	objetivo = ""
	if not otra_vez:
		await hablar([
			["jade", "Motores listos. Coordenadas: casa. La nuestra, esta vez."],
			["byte", "¿Escuchaste eso?"],
			["jade", "No escucho nada."],
			["byte", "Eso. Se callaron las alarmas."]])
	# se corta la luz y se escuchan los pasos
	sonido.poner_musica("")
	apagar_luz(true)
	await esperar(1.4)
	var kratos := Jefe.aparecer(self, "sombra", "KRATOS", Mapa8.CENTRO + Vector3(0, 0, -17))
	jefe = kratos
	kratos.quieto = true
	kratos.centro_pelea = Mapa8.CENTRO
	kratos.refuerzos = Mapa8.BOCAS
	var ojos := lampara_en(kratos, Vector3(0, 3, -1.2), Color("ff3a3a"))
	mirarse(kratos)
	for i in 7:
		jugador.sacudir(9.0)
		sonido.sonar(["explosion"], -10.0, 0.45)
		var de := kratos.global_position
		for k in 18:
			kratos.global_position = de + Vector3(0, 0, 1.15) * (k + 1) / 18.0
			await cuadro
	actores["sombra"] = kratos
	if otra_vez:
		await hablar([["sombra", "Otra vez. Las veces que haga falta."], ["jade", "Lo mismo digo, abuelo."]])
	else:
		await hablar([
			["sombra", "Pixel Strike. Unidad completa."],
			["byte", "Vos caíste con la nave. Yo te vi caer."],
			["sombra", "Caí. Me quemé. Me arrastré hasta la última cápsula, con tu nombre entre los dientes."],
			["sombra", "Me preguntaste si conozco el miedo. Ahora vivo en él. Es oscuro. Es cómodo."],
			["jade", "La vez pasada me sacaste de la pelea antes de empezar."],
			["sombra", "Y ahora venís a pedirme otra."],
			["jade", "Ahora vengo a cobrar."]])
	ojos.queue_free()
	apagar_luz(false)
	jugador.sacudir(30.0)
	sonido.poner_musica("musica_jefe")
	for i in 4:
		Interactivo.crear(mundo, Mapa8.REFLECTORES[i][0], "prender el reflector", _prender.bind(i), true)
	objetivo = "Si corta la luz, prendé un reflector"
	kratos.quieto = false
	for f: Array in [[0.66, [
			["sombra", "¡Esta es MI tierra! ¡Acá hasta la oscuridad me obedece!"],
			["byte", "Jade, ¿seguís entera?"],
			["jade", "Entera y con el brazo bueno. ¡Relevame cuando quieras!"]]],
		[0.33, [
			["iri", "¡Caras planas! ¿Me copian? Toda la ciudad está en la calle. ¡Tiraron la estatua!"],
			["sombra", "¡No! ¡Ellos me temen!"],
			["byte", "Ya no. ¿Ves? Hacía falta un poco de ruido."]]]]:
		await hasta(func(): return kratos.acorralado or kratos.vida <= kratos.vida_max * f[0])
		if kratos.acorralado:
			break
		kratos.quieto = true
		limpiar_balas()
		apagar_luz(false)
		mirarse(kratos)
		await hablar(f[1])
		kratos.fase += 1
		kratos.quieto = false
		jugador.vida = minf(jugador.vida_max, jugador.vida + 30.0)
		corazones([Vector3(-10, 0, 14), Vector3(10, 0, 14)])
		Peligro.onda(self, kratos.global_position, 20.0, kratos.datos.danio)
	await hasta(func(): return kratos.acorralado)
	apagar_luz(false)
	limpiar_balas()
	objetivo = ""
	for e: Enemigo in enemigos():
		if e != kratos:
			e.recibir_danio(9999.0)
	kratos.global_position = Mapa8.CENTRO + Vector3(0, 0, -5)
	kratos.modelo.poner_postura("rodilla", true)
	jugador.global_position = Mapa8.CENTRO + Vector3(-1.2, 0, 3)
	jugador.reset_physics_interpolation()
	for a: Aliado in aliados:
		a.puesto = Mapa8.CENTRO + Vector3(1.4, 0, 3)
		a.global_position = a.puesto
	mirarse(kratos)
	jugador.giro = jugador.modelo.rotation.y
	await esperar(0.8)
	await hablar([
		["sombra", "Dos... humanos... Nada más que dos..."],
		["jade", "Byte. Juntos."],
		["byte", "Juntos."]])
	await _golpe_final(kratos)
	await hablar([
		["jade", "Decime que esta vez miraste bien."],
		["byte", "Miré bien. Se terminó."],
		["jade", "Entonces manejo yo. Y no toques nada."]])


func lampara_en(nodo: Node3D, lugar: Vector3, color: Color) -> OmniLight3D:
	var l := OmniLight3D.new()
	l.light_color = color
	l.omni_range = 6.0
	l.light_energy = 3.0
	l.position = lugar
	nodo.add_child(l)
	return l


func _prender(i: int) -> void:
	mapa.prender(i, 5.0)
	sonido.sonar(["powerup"], -8.0, 0.7)
	if a_oscuras:
		apagar_luz(false)
		jugador.linterna.visible = false
		hud.avisar("¡A la luz es más débil!", Color("ffe08a"))


## Los dos especiales a la vez.
func _golpe_final(kratos: Jefe) -> void:
	await hackear(6, 7.0, "GOLPE FINAL: BYTE + JADE")
	jugador.set_physics_process(false)
	var pecho := kratos.global_position + Vector3.UP * 2.2
	var de := [jugador.global_position + Vector3.UP * 1.4, Mapa8.CENTRO + Vector3(1.4, 1.4, 3)]
	for i in 2:
		var color: Color = [Color("5ae6ff"), Color("6aff8a")][i]
		var r := MeshInstance3D.new()
		r.mesh = BoxMesh.new()
		r.mesh.size = Vector3(0.5, 0.5, de[i].distance_to(pecho))
		r.material_override = Efectos.luz(color)
		mundo.add_child(r)
		r.look_at_from_position((de[i] + pecho) / 2.0, pecho)
		var tw := r.create_tween()
		tw.tween_property(r, "scale", Vector3(2.4, 2.4, 1), 0.7)
		tw.tween_property(r, "scale", Vector3(0.05, 0.05, 1), 0.3)
		tw.tween_callback(r.queue_free)
	sonido.sonar(["especial"], 0.0, 0.8)
	for i in 6:
		jugador.sacudir(16.0)
		Efectos.estallar(mundo, pecho, Color("a05aff"), 30, 9.0, 0.25)
		await esperar(0.13)
	sonido.sonar(["explosion"], 0.0, 0.6)
	Efectos.estallar(mundo, pecho, Color("d8b0ff"), 120, 14.0, 0.35, 1.8)
	Efectos.onda(mundo, kratos.global_position + Vector3.UP * 0.2, Color("a05aff"), 16.0)
	kratos.rematar = true
	kratos.intocable = false
	kratos.quieto = false
	actores.erase("sombra")
	kratos.recibir_danio(9999.0)
	jefe = null
	sonido.poner_musica("")
	await esperar(2.2)
	jugador.set_physics_process(true)


# ============================================================================
func _intro() -> void:
	await _planos()
	terminar_cine()


func _planos() -> void:
	var h := await cambiar_escena(Escenas8.Hangar.new())
	await mostrar({escena = h, segundos = 11.0,
		cortes = [[0.0, Vector3(-20, 13, 26), Vector3(0, 2, -20), Vector3(-10, 11, 30), Vector3(0, 2, -22)], [6.0, Vector3(3, 1.4, 24), Vector3(0, 1.4, 34), Vector3(2, 1.2, 21), Vector3(0, 1.5, 31)]],
		texto = "Al fondo del montacargas, un hangar enorme y casi vacío. Una sola nave. Ninguna guardia. Hay silencios que son una invitación, y silencios que son una trampa."})
	h.ojos()
	await mostrar({escena = h, segundos = 4.0, sonido = "explosion", camara = [Vector3(0, 2.4, 2), Vector3(0, 2.8, -8), Vector3(0, 2.5, -1), Vector3(0, 2.9, -8)]})
	await mostrar({escena = h, camara = [Vector3(0, 6, 38), Vector3(0, 5, -20), Vector3(0, 9, 34), Vector3(0, 5, -20)], titulo = "CAPÍTULO 8", subtitulo = "El que volvió de las sombras", sonido = "oleada", segundos = 4.5})


func _cierre() -> void:
	mundo.visible = false
	sonido.poner_musica("musica_menu")
	var h := await cambiar_escena(Escenas8.Escape.new())
	await mostrar({escena = h, segundos = 5.5, sonido = "explosion", camara = [Vector3(16, 6, 10), Vector3(0, 3, -24), Vector3(12, 7, 22), Vector3(0, 6, -34)]})
	if not _saltando:
		var plaza := await cambiar_escena(Escenas8.Plaza.new())
		await mostrar({escena = plaza, segundos = 4.5, camara = [Vector3(16, 12, -52), Vector3(0, 2, -74), Vector3(9, 6, -58), Vector3(0, 2, -74)]})
		await mostrar({escena = plaza, dialogo = [
			["tuk", "¿Y ahora quién manda?"],
			["iri", "Nadie. Por un rato, nadie. Probemos."],
			["oru", "Pipo dice que él se ofrece."]]})
	if not _saltando:
		var salto := await cambiar_escena(Escenas8.Vuelta.new())
		await mostrar({escena = salto, dialogo = [
			["jade", "Próxima parada: casa. ¿En qué pensás?"],
			["byte", "En que del escuadrón Pixel Strike quedaba uno solo."],
			["jade", "¿Y?"],
			["byte", "Que estaba mal contado. Somos dos."]]})
	if not _saltando:
		var casa := await cambiar_escena(Escenas4.Amanecer.new())
		await mostrar({escena = casa, segundos = 6.0, camara = [Vector3(5, 13.6, 25), Vector3(0.6, 13.4, 34), Vector3(-2, 14.2, 22), Vector3(0.6, 13.4, 34)],
			texto = "Volvieron un martes. Nadie les creyó lo de Pipo."})
		await mostrar({escena = casa, segundos = 5.5, sonido = "victoria", camara = [Vector3(60, 26, 70), Vector3(0, 16, -20), Vector3(46, 22, 78), Vector3(0, 18, -20)],
			titulo = "FIN DE LA PARTE 2", subtitulo = "Tres años de paz. Ni un día más."})
	terminar_cine()
