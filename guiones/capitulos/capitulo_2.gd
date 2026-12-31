class_name Capitulo2
extends Historia
## Capítulo 2: El nido. Hay que rastrear la señal de Jade por el distrito inundado y bajar a buscarla.

var mapa: Mapa2
var _cortada := false
var _membrana := 0


func _init() -> void:
	numero = 2
	con_escala = 2
	nombre = "El nido"
	fondo = -30.0
	tramos = [_tormenta, _baliza, _jade, _madre]
	inicios = [[Vector3(0, 0.05, 56), 0.0], [Vector3(-16, 0.05, 1), 0.0], [Vector3(0, -7.95, -72), 0.0], [Vector3(0, -7.95, -122), 0.0]]


func _escenario() -> Node3D:
	mapa = Mapa2.new()
	return mapa


# ============================================================================
## La señal rebota por la tormenta: hay que revisar de dónde sale.
func _tormenta() -> void:
	cristales_en([Vector3(-4, 0, 30), Vector3(35, 0, 44), Vector3(-36, 0, 2), Vector3(24, 0, 33), Vector3(-24, 4.6, -24), Vector3(-16, 0, 22), Vector3(36, 0, -22)])
	corazones([Vector3(-36, 0, 42), Vector3(9.5, 0, 12), Vector3(-9, 4.6, -31)])
	barriles([Vector3(-22, 0, 41), Vector3(20, 0, 40), Vector3(-31, 0, 4), Vector3(22, 0, 2), Vector3(-15, 4.6, -14), Vector3(5, 0, 1)])
	apostar([["crawler", Vector3(-16, 0.05, 41)], ["crawler", Vector3(15, 0.05, 41)], ["raptor", Vector3(-32, 0.05, 8)], ["raptor", Vector3(20, 0.05, 12)],
		["crawler", Vector3(-18, 0.05, -20)], ["raptor", Vector3(-22, 4.65, -20)], ["raptor", Vector3(32, 0.05, -2)]])
	for p in [Vector3(12, 0, 16), Vector3(21, 0, 30), Vector3(-23, 4.6, -28), Vector3(-15, 4.6, -30)]:
		Blanco.crear(self, "huevo", p, ["crawler"])
	_electricidad()
	await hablar([
		["central", "Captamos una señal de auxilio en el distrito Tormenta. Es de los nuestros."],
		["byte", "¿Un sobreviviente? Voy para allá."],
		["central", "Cuidado: esa zona es territorio Crawler. Aguantan varios tiros y te buscan."]])
	objetivo = "Seguí la señal de auxilio"
	Interactivo.crear(mundo, Mapa2.LLAVE + Vector3.RIGHT * -3.6, "cortar la electricidad", func():
		_cortada = true
		mapa.mover_chispas(false)
		radio("byte", "Listo. Ahora el agua solamente moja."))
	await hasta(func(): return jugador.global_position.z < 47)
	radio("central", "La señal rebota con la tormenta. Sale de dos lugares a la vez. Revisá los dos.")
	await usar_todos([[Mapa2.SENIAL_2, "escuchar la radio", _radio_vacia.bind(0)], [Mapa2.SENIAL_1, "escuchar la radio", _radio_vacia.bind(1)]], "Buscá de dónde sale la señal")
	await llegar(Vector3(0, 0, 1), 6.0, "Volvé a la avenida")
	objetivo = "Resistí"
	await oleada(["crawler", "zyrak", "crawler", "zyrak", "crawler"], Mapa2.PORTALES, 1.7)


func _radio_vacia(cual: int) -> void:
	var dichas := ["Es una radio del escuadrón. Repite una grabación. Alguien la dejó acá para atraer gente.",
		"Otra grabación. Y huevos alrededor. Las usan de carnada."]
	radio("byte", dichas[0 if "radio" not in hechos else 1])
	hechos["radio"] = true
	for p in ([Vector3(16.5, 0.05, 10), Vector3(16.5, 0.05, 33)] if cual == 0 else [Vector3(-15, 4.65, -8), Vector3(-20, 4.65, -31)]):
		lanzar("crawler", p)


## El agua de la calle oeste da corriente hasta que se corta la llave.
func _electricidad() -> void:
	var t := 0.0
	while not _cortada and tramo == 0:
		await esperar(0.1)
		mapa.mover_chispas(true)
		t -= 0.1
		var p := jugador.global_position
		if p.x < -26 and p.z > 12 and p.z < 22 and p.y < 0.5 and t <= 0.0:
			t = 0.7
			jugador.recibir_danio(9.0, p + Vector3.FORWARD)
			if "corriente" not in hechos:
				hechos["corriente"] = true
				radio("byte", "¡El agua tiene corriente! Vi una llave contra la pared, más al sur.")
	mapa.mover_chispas(false)


func _baliza() -> void:
	corazones([Vector3(-34, 0, -44), Vector3(34, 0, -40)])
	cristales_en([Vector3(-36, 0, -30), Vector3(22, 0, -46)])
	barriles([Vector3(-6, 0, -30), Vector3(7, 0, -33), Vector3(-14, 0, -40), Vector3(15, 0, -38)])
	mapa.mover_chispas(false)
	objetivo = ""
	await llegar(Vector3(0, 0, -18), 8.0, "Seguí hacia el norte")
	var lista := balizas([[Mapa2.BALIZA, ["crawler", "raptor"]]])
	await hablar([
		["byte", "Central, hay un portal en medio de la calle. Los están trayendo por ahí."],
		["central", "Es una baliza de invasión. Mientras siga en pie no van a parar de llegar. Destruila."]])
	await romper(lista, "Destruí la baliza")
	objetivo = "Limpiá la calle"
	await hasta(func(): return quedan() == 0)
	radio("byte", "La señal ahora es clarísima. Viene de abajo.")
	apostar([["crawler", Vector3(3, -7.9, -86)], ["zyrak", Vector3(-5, -7.9, -84)]])
	await llegar(Vector3(0, -8, -74), 4.0, "Bajá por el cráter")


## El nido: dos nervios sostienen la membrana que tapa la cámara de la celda.
func _jade() -> void:
	corazones([Vector3(-35, -8, -119), Vector3(35, -8, -119), Vector3(0, -8, -92)])
	cristales_en([Vector3(-36, -8, -86), Vector3(36, -8, -86), Vector3(-9, -8, -76), Vector3(9.5, -8, -84)])
	for p in [Vector3(-7, -8, -78), Vector3(7, -8, -80), Vector3(-26, -8, -80), Vector3(24, -8, -79), Vector3(-34, -8, -98), Vector3(-22, -8, -108), Vector3(-33, -8, -116),
			Vector3(34, -8, -97), Vector3(22, -8, -106), Vector3(33, -8, -115), Vector3(30, -8, -90)]:
		Blanco.crear(self, "huevo", p, ["crawler"] if int(p.x) % 2 else ["zyrak"])
	apostar([["raptor", Vector3(-28, -7.9, -96)], ["raptor", Vector3(28, -7.9, -98)], ["crawler", Vector3(27, -7.9, -108)]])
	radio("byte", "Huevos. Si me acerco despacio no van a... no. Mejor de lejos.")
	var nervios := [Blanco.crear(self, "nervio", Mapa2.NERVIO_1, [], _corto_nervio), Blanco.crear(self, "nervio", Mapa2.NERVIO_2, [], _corto_nervio)]
	await romper(nervios, "Cortá los nervios que sostienen la membrana")
	mapa.membrana.abrir(2.0)
	sonido.sonar(["bestias/madre_grunido_1"], -4.0)
	var celda := Blanco.crear(self, "celda", Mapa2.CELDA)
	celda.vivo = false                               # todavía no se le puede tirar
	var jade := Aliado.crear(self, "jade", Mapa2.CELDA + Vector3.UP * 0.25)
	jade.quieto = true
	jade.modelo.rotation.y = PI
	await llegar(Vector3(0, -8, -104), 4.5, "Entrá a la cámara")
	await hablar([
		["jade", "¡Ey! ¡El del casco! ¿Pensás mirar mucho rato más o me vas a sacar de acá?"],
		["byte", "Aguantá. ¿Cómo abro esto?"],
		["jade", "¡Es una celda alienígena, no una caja fuerte! ¡Disparale!"]])
	celda.vivo = true
	await romper([celda], "Rompé la celda de energía")
	objetivo = ""
	await esperar(0.8)
	mirarse(jade)
	await hablar([
		["jade", "Jade, inteligencia. Gracias por no apuntar a la cabeza."],
		["byte", "Byte Hunter. ¿Qué hacían con vos?"],
		["jade", "Preguntas. Querían los códigos de Central. Lo raro es que ya sabían la mitad."],
		["jade", "Yo te cubro: busco la fila del enemigo y disparo. Vos no te quedes quieto."]])
	jade.quieto = false
	jade.global_position = jugador.global_position + Vector3(1.6, 0, 0)
	objetivo = "Jade pelea a tu lado"
	await oleada(["crawler", "raptor", "zyrak", "zyrak", "crawler", "raptor"], Mapa2.TUNELES, 1.3)


func _corto_nervio() -> void:
	_membrana += 1
	if _membrana == 1:
		radio("byte", "Uno menos. Escuché una voz del otro lado de esa membrana.")
		lanzar("crawler", jugador.global_position + Vector3(0, 0.05, 6))


func _madre() -> void:
	mapa.membrana.position.y += 5.0
	acompanar("jade")
	corazones([Vector3(-24, -12, -156), Vector3(24, -12, -156), Vector3(0, -12, -187)])
	for p in [Vector3(-24, -12, -148), Vector3(24, -12, -149), Vector3(-9, -12, -188), Vector3(10, -12, -188), Vector3(-25, -12, -178), Vector3(25, -12, -181)]:
		Blanco.crear(self, "huevo", p, ["crawler"])
	await llegar(Vector3(0, -12, -146), 6.0, "Seguí bajando")
	objetivo = ""
	jugador.sacudir(30.0)
	sonido.sonar(["bestias/madre_aviso"], 0.0)
	var madre := Jefe.aparecer(self, "madre", "MADRE CRAWLER", Mapa2.CUEVA)
	madre.refuerzos = Mapa2.CRIAS
	Efectos.estallar(mundo, Mapa2.CUEVA, Color("9cff3a"), 60, 11.0, 0.3, 1.2)
	objetivo = "Derrotá a la Madre Crawler"
	await pelear(madre, [
		["jade", "Eh... ¿los Crawlers tienen mamá?"],
		["byte", "Y parece que le arruinamos el nido."],
		["jade", "Escupe en tres filas a la vez. ¡Siempre deja una libre: metete ahí!"]])
	objetivo = ""
	await hablar([
		["jade", "Recuerdo de la familia: un transmisor. Tiene el mapa de la nave nodriza."],
		["central", "Excelente. Llévenlo al puente Ocaso. Los esperamos ahí."],
		["jade", "¿Al puente? Está bien... Qué raro. Nadie le dijo que éramos dos."]])


# ============================================================================
func _intro() -> void:
	await _planos()
	terminar_cine()


func _planos() -> void:
	var calle := await cambiar_escena(Escenas2.Tormenta.new())
	await mostrar({escena = calle, segundos = 9.0, sonido = "explosion",
		cortes = [[0.0, Vector3(16, 26, 74), Vector3(-6, 6, 10), Vector3(9, 19, 66), Vector3(-4, 6, 10)], [5.0, Vector3(3.2, 0.9, 51), Vector3(0, 1.4, 60), Vector3(2.4, 1.1, 48.5), Vector3(0, 1.4, 56)]],
		texto = "Con Vorr derrotado, los Raptors retrocedieron. El distrito Tormenta quedó en manos de algo peor."})
	await mostrar({escena = calle, segundos = 7.0, sonido = "zyrak",
		camara = [Vector3(7, -5.2, -101), Vector3(0, -6.4, -114), Vector3(3.5, -6.0, -107), Vector3(0, -6.6, -114)],
		texto = "Entre la estática, una voz pedía ayuda."})
	await mostrar({escena = calle, camara = [Vector3(-5, 2.2, 61), Vector3(2, 6, 10), Vector3(-3, 5, 62), Vector3(2, 9, 10)], titulo = "CAPÍTULO 2", subtitulo = "El nido", sonido = "oleada", segundos = 4.5})
