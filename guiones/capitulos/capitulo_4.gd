class_name Capitulo4
extends Historia
## Capítulo 4: El trono de fuego. Refugios contra los meteoros, techos, la guardia y Kratos.

var mapa: Mapa4


func _init() -> void:
	numero = 4
	con_escala = 4
	nombre = "El trono de fuego"
	fondo = -12.0
	tramos = [_meteoros, _guardia, _kratos]
	inicios = [[Vector3(0, 0.05, 68), 0.0], [Vector3(24, 0.05, -68), 0.0], [Vector3(0, 14.05, -150), 0.0]]


func _escenario() -> Node3D:
	mapa = Mapa4.new()
	return mapa


## La lluvia de fuego va y viene mientras se cruza el barrio.
func _cielo(de_tramo: int, dura: float, descanso: float, cada: float) -> void:
	while tramo == de_tramo and "calma" not in hechos:
		await esperar(descanso)
		if tramo != de_tramo or "calma" in hechos:
			return
		hud.avisar("¡Meteoros! Abajo de un techo no llegan", Color("ff9a4a"))
		sonido.sonar(["oleada"], -8.0)
		await bombardear(dura, cada)


func _meteoros() -> void:
	acompanar("jade")
	cristales_en([Vector3(-34, 0, 66), Vector3(34, 0, 60), Vector3(-34, 0, 20), Vector3(34, 0, 6), Vector3(-34, 9, -28), Vector3(31, 12.5, -21), Vector3(9, 12.5, -37)])
	corazones([Vector3(20, 0, 28), Vector3(-26, 0, 2), Vector3(-16, 9, -35), Vector3(14, 12.5, -25)])
	barriles([Vector3(-6, 0, 44), Vector3(18, 0, 34), Vector3(-20, 0, 18), Vector3(4, 0, 0), Vector3(-26, 9, -30)])
	apostar([["raptor", Vector3(-8, 0.05, 36)], ["zyrak", Vector3(14, 0.05, 32)], ["crawler", Vector3(-24, 0.05, 20)], ["raptor", Vector3(8, 0.05, 14)],
		["zyrak", Vector3(-10, 0.05, 2)], ["raptor", Vector3(-20, 9.05, -34)], ["raptor", Vector3(24, 12.55, -28)]])
	await hablar([
		["jade", "Está bombardeando su propia tropa con tal de frenarnos."],
		["byte", "Entonces está nervioso. Mirá el piso: los círculos marcan dónde cae."]])
	_cielo(0, 8.0, 5.0, 0.7)
	await llegar(Vector3(-2, 0, 12), 7.0, "Esquivá los meteoros. Los refugios verdes aguantan")
	objetivo = "Resistí"
	await oleada(["raptor", "zyrak", "crawler", "zyrak", "raptor"], Mapa4.PORTALES, 1.4)
	radio("jade", "La autopista cortó la calle. Ese edificio caído nos sirve de escalera.")
	await llegar(Vector3(-26, 9, -28), 4.0, "Trepá por el edificio caído")
	await llegar(Vector3(14, 12.5, -31), 5.0, "Cruzá por los techos")
	await llegar(Vector3(24, 0, -68), 5.0, "Bajá del otro lado")


func _guardia() -> void:
	acompanar("jade")
	cristales_en([Vector3(-40, 0, -60), Vector3(-34, -4, -83), Vector3(18, 5, -94), Vector3(40, 0, -118), Vector3(-40, 0, -120)])
	corazones([Vector3(0, 0, -84), Vector3(8, 0, -66), Vector3(-40, 0, -84)])
	barriles([Vector3(-20, -4, -88), Vector3(30, 5, -96), Vector3(4, 0, -74), Vector3(-4, 0, -100)])
	apostar([["raptor", Vector3(6, 0.05, -78)], ["raptor", Vector3(36, 0.05, -80)]])
	_cielo(1, 6.0, 12.0, 0.9)
	radio("jade", "La rampa tiene un escudo. Lo alimentan las dos balizas de la guardia.")
	await romper(balizas([[Mapa4.BALIZAS[0], ["crawler", "raptor"]], [Mapa4.BALIZAS[1], ["zyrak", "raptor"]]]), "Destruí las balizas de la guardia")
	objetivo = "Limpiá el campo"
	await hasta(func(): return quedan() == 0)
	hechos["calma"] = true
	mapa.abrir_escudo()
	sonido.sonar(["explosion"], -4.0, 0.6)
	jugador.sacudir(20.0)
	objetivo = "¡ESTAMPIDA! Sobreviví"
	await estampida(13.0, [-9.0, -4.5, 0.0, 4.5, 9.0].map(func(x): return [Vector3(x, 0.05, -112), Vector3(x, 0.05, -64)]), 0.65)
	await hasta(func(): return quedan() == 0)
	objetivo = ""
	corazones([Vector3(-3, 0, -108), Vector3(3, 0, -108)])
	hechos.erase("calma")
	apostar([["crawler", Vector3(-3, 14.05, -156)], ["crawler", Vector3(3, 14.05, -160)], ["raptor", Vector3(-6, 14.05, -166)], ["raptor", Vector3(6, 14.05, -166)]])
	hechos["calma"] = true
	await llegar(Vector3(0, 14, -150), 3.5, "Subí a la nave")
	objetivo = "Limpiá el vestíbulo"
	await hasta(func(): return quedan() == 0)


func _kratos() -> void:
	mapa.abrir_escudo()
	cristales_en([Vector3(-20, 14, -174), Vector3(20, 14, -174)])
	corazones([Vector3(-21, 14, -198), Vector3(21, 14, -198), Vector3(0, 14, -176)])
	var repite := muertes > 0 and empezo == 2
	var jade: Aliado = null
	if not repite:
		jade = acompanar("jade")
	var sentado := Modelo.new("kratos")
	sentado.scale = Vector3.ONE * 1.55
	sentado.position = Vector3(0, 13.95, -225.2)
	sentado.rotation.y = PI
	mundo.add_child(sentado)
	sentado.poner_postura("sentado")
	sentado.animar(0.1, 0.0, 6.0)
	await llegar(Vector3(0, 14, -196), 6.0, "Entrá a la sala del trono")
	objetivo = ""
	marca = null
	sentado.queue_free()
	var kratos := Jefe.aparecer(self, "kratos", "KRATOS", Vector3(0, 14.4, -214))
	kratos.centro_pelea = Mapa4.SALA
	kratos.quieto = true
	actores["kratos"] = kratos
	sonido.sonar(["especial"], -2.0, 0.5)
	jugador.sacudir(20.0)
	await esperar(0.6)
	mirarse(kratos)
	if repite:
		await hablar([["kratos", "¿Otra vez de pie? Tu amiga ya no está para cubrirte."], ["byte", "No la necesito para esto."]])
	else:
		await hablar([
			["kratos", "Crucé cien mundos. En todos hubo un héroe. No recuerdo el nombre de ninguno."],
			["byte", "El mío lo vas a escuchar en todas tus frecuencias."],
			["jade", "¿Practicaste esa frase todo el camino?"],
			["byte", "Desde el puente."],
			["kratos", "Qué tierno. Se cuidan entre ustedes. Veamos cuánto les dura."]])
		await _golpe_a_jade(kratos, jade)
		await hablar([
			["byte", "¡JADE!"],
			["jade", "Estoy... estoy bien. Bueno, no. Pero respiro."],
			["byte", "Esa bola era para mí. ¿Por qué te metiste?"],
			["jade", "Yo te cubro, ¿te acordás? Ese era el trato."],
			["byte", "Ya cumpliste. Salí de acá. De esto me encargo yo."],
			["jade", "Byte... que le duela."]])
		await _retirar_a_jade(jade)
		mirarse(kratos)
		await hablar([
			["kratos", "Los héroes siempre terminan igual: solos."],
			["byte", "Solo no. Con un motivo."],
			["kratos", "¡Entonces ardé con él!"]])
	objetivo = "Derrotá a Kratos"
	await pelear(kratos, [], [
		[0.66, [
			["kratos", "¿Sangre? ¿MI sangre? ¡Nadie en cien mundos me hizo sangrar!"],
			["byte", "Eso fue por el escuadrón."],
			["kratos", "¡Voy a quemar esta ciudad con vos adentro!"]]],
		[0.33, [
			["jade", "Byte... te escucho por la radio. Le tiembla el brazo. Está asustado."],
			["kratos", "¡YO NO CONOZCO EL MIEDO!"],
			["byte", "Mucho gusto. Esto es por Jade."]]]])
	objetivo = ""
	var caido := Modelo.new("kratos")
	caido.scale = Vector3.ONE * 1.55
	caido.position = jugador.global_position + Vector3(0, 0, -5).rotated(Vector3.UP, jugador.giro)
	caido.position.y = 14.0
	mundo.add_child(caido)
	caido.poner_postura("rodilla", true)
	actores["kratos"] = caido
	mirarse(caido)
	await hablar([
		["kratos", "No puede ser... Un solo... soldado..."],
		["byte", "Pixel Strike. Unidad completa."],
		["jade", "¡Byte, la nave se viene abajo! ¡Te espero en el puente! ¡Corré!"]])
	Efectos.estallar(mundo, caido.position + Vector3.UP, Color("ff5a3a"), 90, 12.0, 0.3, 1.6)
	caido.queue_free()
	actores.erase("kratos")


## Kratos tira una bola enorme y Jade se pone adelante.
func _golpe_a_jade(kratos: Jefe, jade: Aliado) -> void:
	jade.puesto = jugador.global_position + (kratos.global_position - jugador.global_position).normalized() * 2.2
	jugador.set_physics_process(false)
	kratos.avisar(Color("ff7a1e"))
	sonido.sonar(["especial"], -2.0, 0.7)
	await esperar(0.5)
	var bola := MeshInstance3D.new()
	bola.mesh = Peligro._malla_meteoro()
	bola.scale = Vector3.ONE * 0.8
	bola.rotation.x = PI / 2
	mundo.add_child(bola)
	var de := kratos.centro()
	for i in 32:
		bola.global_position = de.lerp(jade.global_position + Vector3.UP * 1.2, i / 32.0)
		await cuadro
	bola.queue_free()
	explotar(jade.global_position + Vector3.UP, 3.0, 0.0, 0.0)
	jugador.sacudir(30.0)
	jade.caer()
	jugador.set_physics_process(true)
	await esperar(0.8)
	mirarse(jade)


func _retirar_a_jade(jade: Aliado) -> void:
	jade.modelo.poner_postura("")
	jade.quieto = false
	jade.desarmado = true
	jade.puesto = Vector3(0, 14, -172)
	await esperar(2.4)
	despedir("jade")


# ============================================================================
func _intro() -> void:
	await _planos()
	terminar_cine()


func _planos() -> void:
	var ciudad := await cambiar_escena(Escenas4.Ciudad.new())
	await mostrar({escena = ciudad, segundos = 8.0, sonido = "explosion",
		cortes = [[0.0, Vector3(30, 34, 66), Vector3(0, 30, -120), Vector3(18, 26, 52), Vector3(0, 40, -140)], [4.8, Vector3(-3, 1.0, 58), Vector3(0, 2.4, 66), Vector3(-1.5, 1.2, 56), Vector3(0, 2.2, 66)]],
		texto = "Sin mentiras a las que obedecer, solo quedaba un camino: hacia arriba, hacia el fuego."})
	await mostrar({escena = ciudad, dialogo = [
		["jade", "Bueno. Nave nodriza, ejército alienígena, lluvia de fuego. ¿Plan?"],
		["byte", "Entrar. Ganar. Salir."],
		["jade", "Me gusta. Tiene tres pasos."]]})
	await mostrar({escena = ciudad, camara = [Vector3(3, 3, 74), Vector3(0, 16, -60), Vector3(1, 8, 76), Vector3(0, 30, -100)], titulo = "CAPÍTULO 4", subtitulo = "El trono de fuego", sonido = "oleada", segundos = 4.5})


func _cierre() -> void:
	mundo.visible = false
	sonido.poner_musica("musica_menu")
	var caida := await cambiar_escena(Escenas4.Caida.new())
	await mostrar({escena = caida, segundos = 7.0, sonido = "explosion",
		cortes = [[0.0, Vector3(0, 24, -20), Vector3(0, 46, -190), Vector3(-4, 34, 14), Vector3(0, 30, -190)], [4.0, Vector3(-30, 40, 40), Vector3(0, 30, -190), Vector3(-36, 48, 60), Vector3(0, 10, -190)]]})
	if not _saltando:
		var alba := await cambiar_escena(Escenas4.Amanecer.new())
		await mostrar({escena = alba, segundos = 9.0,
			cortes = [[0.0, Vector3(60, 26, 70), Vector3(0, 16, -20), Vector3(46, 20, 78), Vector3(0, 16, -10)], [5.0, Vector3(-3, 13.3, 26), Vector3(1, 13.4, 34), Vector3(-2, 13.6, 24), Vector3(1, 13.4, 34)]],
			texto = "Sin Kratos, la invasión se apagó como una pantalla sin señal. Esa mañana, por primera vez en semanas, en Nova Baires salió el sol."})
		await mostrar({escena = alba, dialogo = [
			["byte", "¿Cómo va ese hombro?"],
			["jade", "Duele. Pero la cicatriz va a quedar tremenda. ¿Y ahora qué, unidad completa?"],
			["byte", "Dormir. Un año, más o menos."],
			["jade", "Byte... el transmisor. Sigue recibiendo."]]})
	if not _saltando:
		var espacio := await cambiar_escena(Escenas1.Espacio.new())
		espacio.llega_la_flota()
		await mostrar({escena = espacio, camara = [Vector3(2, 1, 40), Vector3(0, 6, 0), Vector3(-3, 0, 34), Vector3(0, 2, -70)], segundos = 6.0,
			texto = "«Kratos no responde. Pasen al siguiente comandante.»"})
		await mostrar({escena = espacio, camara = [Vector3(-14, 3, 2), Vector3(4, 0, -70), Vector3(-4, 1, -10), Vector3(0, 0, -70)], segundos = 5.0, sonido = "victoria",
			titulo = "FIN DE LA PARTE 1", subtitulo = "Pero el transmisor sigue encendido..."})
	terminar_cine()
