class_name Capitulo1
extends Historia
## Capítulo 1: Primer contacto. Los diálogos son los del juego 2D (capitulos.py); lo que se suma son
## avisos cortos por radio para guiar por el mapa.

const CHAPAS := {
	"Nina Roth": "Cabo Nina Roth. Siempre llegaba tarde. Esta vez llegó primera.",
	"Teo Varela": "Sargento Teo Varela. Me debía un café. Me la llevo igual.",
	"Ismael Cruz": "Ismael Cruz. Con él, están los tres. Ahora sí estoy solo.",
}

var mapa: Mapa1
var _tableros := 0


func _init() -> void:
	numero = 1
	hay_chapas = true
	nombre = "Primer contacto"
	fondo = -14.0
	tramos = [_calle, _mercado, _bestias, _vorr]
	inicios = [[Vector3(0, 6.05, 77), 0.0], [Vector3(0, 0.1, 2), 0.0], [Vector3(0, -6.9, -47), 0.0], [Vector3(-36, 0.1, -92), 0.0]]


func _escenario() -> Node3D:
	mapa = Mapa1.new()
	return mapa


func encontrar_chapa(de: String) -> void:
	hud.avisar("Chapa del escuadrón: %s" % de, Color("ffd93b"))
	radio("byte", CHAPAS[de])


func _cosas(cristales_: Array, corazones: Array, barriles: Array) -> void:
	for c in cristales_:
		Objetos.Junta.crear(self, "cristal", c)
	for c in corazones:
		Objetos.Junta.crear(self, "corazon", c)
	for b in barriles:
		Objetos.Barril.crear(self, b)


# ============================================================================
# Tramos
# ============================================================================
## La autopista: aprender a moverse, tirar y usar los barriles.
func _calle() -> void:
	_cosas([Vector3(6, 6, 72), Vector3(-6.5, 6, 60), Vector3(6.5, 6, 45), Vector3(-6, 6, 29)], [Vector3(6.5, 6, 34)],
		[Vector3(-1.5, 6, 61), Vector3(0, 6, 40.5), Vector3(1.2, 6, 40.2), Vector3(-5.5, 6, 36)])
	Objetos.Junta.crear(self, "chapa", Vector3(-6.4, 6, 51.5), "Nina Roth")
	apostar([["raptor", Vector3(-2, 6.05, 59)], ["raptor", Vector3(1, 6.05, 38.5)], ["raptor", Vector3(-4, 6.05, 34)]])
	await hablar([
		["central", "Byte Hunter, acá Central. ¿Me copiás? Sos la única unidad Pixel Strike que responde."],
		["byte", "Fuerte y claro. ¿Qué pasó con el resto del escuadrón?"],
		["central", "Silencio en todas las frecuencias. Abrite paso por la autopista y buscá sobrevivientes."],
		["byte", "Entendido. Si es por mí, el que va a quedar en silencio es otro."]])
	objetivo = "WASD: moverte   Clic: disparar   Espacio: esquivar"
	await hasta(func(): return jugador.global_position.z < 64)
	radio("central", "Los barriles explotan. Usalos.")
	await llegar(Vector3(0, 6, 27), 7.0, "Avanzá por la autopista. Dispararles a los barriles ayuda")
	radio("byte", "La autopista se cayó. Bajo por los escombros.")
	await llegar(Vector3(0, 0, 3), 5.0, "Bajá a la calle")


## El mercado: hay que recorrerlo para devolver la luz y abrir la estación.
func _mercado() -> void:
	_cosas([Vector3(-27, 0, 40), Vector3(28, 0, -20), Vector3(31, 0, -23), Vector3(21, 5.3, -5), Vector3(-30, 0, 18), Vector3(10, 0, 32)],
		[Vector3(20, 5.3, -12), Vector3(-29, 0, -6)], [Vector3(-9, 0, 30), Vector3(18.5, 0, 14), Vector3(4, 0, -14), Vector3(-19, 0, -14)])
	Objetos.Junta.crear(self, "chapa", Vector3(-31, 0, -10.5), "Teo Varela")
	apostar([["raptor", Vector3(-8, 0.05, 38)], ["raptor", Vector3(7, 0.05, 34)], ["raptor", Vector3(22, 5.4, -4)],
		["raptor", Vector3(-6, 0.05, -12)], ["raptor", Vector3(10, 0.05, -13)]])
	var vecina := Modelo.new("civil_2")
	vecina.position = Vector3(-30, 0, -7)
	vecina.rotation.y = -PI / 2
	mundo.add_child(vecina)
	actores["vecina"] = vecina
	radio("central", "La salida es por el subte, pero no hay luz. Prendé los dos tableros.")
	var t1 := Interactivo.crear(mundo, Mapa1.TABLERO_1, "prender el tablero", func(): _prender("bajo la autopista"))
	var t2 := Interactivo.crear(mundo, Mapa1.TABLERO_2, "prender el tablero", func(): _prender("en la terraza"))
	while _tableros < 2:
		objetivo = "Prendé los tableros de luz (%d/2)" % _tableros
		var faltan := [t1, t2].filter(func(t): return t.activo)
		faltan.sort_custom(func(a, b): return a.global_position.distance_to(jugador.global_position) < b.global_position.distance_to(jugador.global_position))
		marca = faltan[0].global_position
		await esperar(0.2)
	marca = null
	mapa.dar_luz()
	sonido.sonar(["oleada"], -6.0)
	objetivo = ""
	await esperar(1.2)
	Interactivo.crear(mundo, Vector3(-23, 0, -4), "abrir el local", _abrir_local)
	objetivo = "¡Emboscada! Resistí"
	radio("byte", "Volvió la luz. Y con la luz, las visitas.")
	await oleada(["raptor", "raptor", "raptor", "raptor"], Mapa1.PORTALES_MERCADO, 1.6)
	var abierta := [false]
	Interactivo.crear(mundo, Mapa1.PALANCA, "abrir la estación", func(): abierta[0] = true)
	objetivo = "Abrí la persiana del subte"
	marca = Mapa1.PALANCA
	if "vecina" not in hechos:
		radio("byte", "Alguien golpea la persiana del local de enfrente. Puedo pasar a ver.")
	await hasta(func(): return abierta[0])
	mapa.persiana_subte.abrir()
	sonido.sonar(["explosion"], -14.0, 0.6)
	await llegar(Vector3(0, -7, -47), 4.0, "Bajá al subte")


func _prender(donde: String) -> void:
	_tableros += 1
	sonido.sonar(["powerup"], -6.0, 0.7)
	hud.avisar("Tablero %s: listo" % donde, Color("8cff96"))


func _abrir_local() -> void:
	mapa.persiana_local.abrir()
	hechos["vecina"] = true
	Interactivo.crear(mundo, Vector3(-30, 0, -7), "hablar", _charlar_vecina, true)


func _charlar_vecina() -> void:
	if "charla" in hechos:
		await hablar([["vecina", "¡Andá, andá! Yo cierro."]])
		return
	hechos["charla"] = true
	mirarse(actores.vecina)
	await hablar([
		["vecina", "¿Sos de verdad? Pensé que ya no quedaba nadie de uniforme."],
		["byte", "Quedo yo. ¿Está herida?"],
		["vecina", "Enojada. Tres días a oscuras y me tiraron el puesto de fruta."],
		["vecina", "Por el subte no vayas confiado. Anoche pasó algo corriendo por las vías. En cuatro patas."],
		["byte", "Quédese acá hasta que amanezca."],
		["vecina", "¿Y va a amanecer?"],
		["byte", "Estoy en eso."]])


## El subte: los Zyraks vienen por las vías, que son el único camino.
func _bestias() -> void:
	mapa.dar_luz()
	mapa.persiana_subte.position.y = 3.8
	_cosas([Vector3(20, -7, -49), Vector3(14, -7, -67), Vector3(-44, -7, -49), Vector3(-26, -7, -49)], [Vector3(-8, -7, -66), Vector3(-29, -7, -50)],
		[Vector3(1, -7, -64), Vector3(-28, -7, -64), Vector3(-27, -7, -52)])
	Objetos.Junta.crear(self, "chapa", Vector3(21.5, -7, -67.5), "Ismael Cruz")
	objetivo = ""
	await esperar(0.6)
	jugador.sacudir(30.0)
	await hablar([
		["byte", "Central, el piso está temblando. Algo viene corriendo. En cuatro patas."],
		["central", "Los llaman Zyrak. Rápidos, pero frágiles: un tiro alcanza."],
		["central", "Cuando veas la línea roja en el piso, disparale o salí de ahí."]])
	await llegar(Vector3(5.3, -7, -64), 3.5, "Cruzá entre los vagones")
	apostar([["raptor", Vector3(-12, -6.9, -64)], ["raptor", Vector3(16, -6.9, -65)]])
	await llegar(Vector3(-14, -7, -62), 4.0, "El andén está cortado: seguí por las vías")
	objetivo = "¡Vienen por las vías! La línea roja marca por dónde embisten"
	await oleada(["zyrak", "zyrak", "zyrak", "zyrak", "zyrak"], Mapa1.VIAS, 1.9, 3)
	apostar([["raptor", Vector3(-30, -6.9, -51)], ["raptor", Vector3(-38, -6.9, -66)]])
	await llegar(Mapa1.SALIDA_SUBTE, 4.5, "Buscá la salida, al fondo del túnel")
	await llegar(Vector3(-36, 0, -91), 4.0, "Subí a la plaza")


## La plaza: una última oleada y el General Vorr.
func _vorr() -> void:
	_cosas([Vector3(-59, 0, -135), Vector3(-9, 0, -135), Vector3(-34, 1.4, -109.4)], [Vector3(-52, 0, -112), Vector3(-15, 0, -112), Vector3(-34, 0, -130)],
		[Vector3(-44, 0, -103), Vector3(-24, 0, -103), Vector3(-44, 0, -123), Vector3(-24, 0, -123)])
	await llegar(Mapa1.PLAZA, 7.0, "Cruzá la plaza")
	objetivo = "Resistí"
	await oleada(["raptor", "zyrak", "raptor", "zyrak", "zyrak"], Mapa1.PORTALES_PLAZA, 1.4)
	objetivo = ""
	await esperar(1.0)
	Efectos.portal(mundo, Vector3(-34, 0.05, -132), jugador.global_position, Color("ff4a6a"), 1.2)
	await esperar(1.0)
	var vorr := Jefe.aparecer(self, "vorr", "GENERAL VORR", Vector3(-34, 0.05, -131))
	vorr.refuerzos = Mapa1.PORTALES_PLAZA
	objetivo = "Derrotá al General Vorr"
	await pelear(vorr, [
		["vorr", "Así que quedaba uno. Kratos va a darme una luna entera por tu casco."],
		["byte", "¿Kratos? ¿Ese es el que manda?"],
		["vorr", "Es el que ya ganó. Ustedes son la limpieza final."],
		["byte", "Entonces empecemos por la basura más grande."]])
	objetivo = ""
	await hablar([["central", "¡Vorr cayó! Buen trabajo, soldado."]])
	var kratos := Modelo.new("kratos")                    # se aparece como una proyección, enorme
	kratos.scale = Vector3.ONE * 5.0
	var hacia := (Vector3(-34, 0, -112) - jugador.global_position) * Vector3(1, 0, 1)
	kratos.position = jugador.global_position * Vector3(1, 0, 1) + hacia.normalized() * 13.0
	mundo.add_child(kratos)
	kratos.poner_postura("firme")
	kratos.holograma(Color("6affff"))
	sonido.sonar(["especial"], -6.0, 0.6)
	actores["kratos"] = kratos
	mirarse(kratos)
	await hablar([
		["kratos", "Interesante. Mi general, vencido por un solo humano."],
		["byte", "¿Quién habla? ¡Esta frecuencia es militar!"],
		["kratos", "Todas las frecuencias son mías. Seguí caminando, humano. Quiero ver hasta dónde llegás."]])
	actores.erase("kratos")
	kratos.queue_free()


# ============================================================================
# Cinemáticas
# ============================================================================
func _intro() -> void:
	await _planos()
	mapa.nave.visible = true
	terminar_cine()


func _planos() -> void:
	var espacio := await cambiar_escena(Escenas1.Espacio.new())
	await mostrar({escena = espacio, camara = [Vector3(-14, 3, 2), Vector3(4, 0, -70), Vector3(-4, 1, -14), Vector3(0, 0, -70)], segundos = 6.0,
		texto = "Año 2187. La humanidad había dejado de preguntarse si estaba sola en el universo."})
	espacio.llega_la_flota()
	await mostrar({escena = espacio, camara = [Vector3(2, 1, 40), Vector3(0, 6, 0), Vector3(-3, 0, 34), Vector3(0, 2, -70)], segundos = 6.5, sonido = "especial",
		texto = "Fue un error. Alguien venía contando nuestros mundos desde hacía mucho tiempo."})
	if _saltando:
		return
	mapa.nave.visible = false
	var invasion := await cambiar_escena(Escenas1.Invasion.new())
	await mostrar({escena = invasion, segundos = 7.5, sonido = "oleada",
		cortes = [[0.0, Vector3(1.5, 7.6, 66), Vector3(-6, 60, -70), Vector3(1.5, 9, 60), Vector3(-10, 52, -75)],
			[4.4, Vector3(48, 44, 40), Vector3(-10, 50, -75), Vector3(40, 40, 28), Vector3(-10, 44, -75)]],
		texto = "La nave nodriza apareció sobre Nova Baires a las tres de la mañana. No hubo mensaje, ni advertencia."})
	invasion.atacar()
	await mostrar({escena = invasion, segundos = 11.0,
		cortes = [[0.0, Vector3(34, 36, 52), Vector3(-6, 24, -40), Vector3(20, 32, 44), Vector3(-6, 26, -40)],
			[2.3, Vector3(2, 27, -6), Vector3(18, 30, -30), Vector3(4, 25, -8), Vector3(14, 26, -30)],
			[5.0, Vector3(-39.0, 2.3, -99.0), Vector3(-43, 1.1, -112), Vector3(-41.2, 1.2, -99.6), Vector3(-42, 0.9, -110)]],
		texto = "En seis horas cayeron las defensas. En doce, las comunicaciones. En un día, los ejércitos."})
	if _saltando:
		return
	mapa.nave.visible = true
	var trono := await cambiar_escena(Escenas1.Trono.new())
	await mostrar({escena = trono, camara = [Vector3(0.5, 1.6, 24), Vector3(0, 4, -8), Vector3(0.3, 2.6, 13), Vector3(0, 3.8, -8)], segundos = 4.0})
	await mostrar({escena = trono, sigue = true, dialogo = [
		["kratos", "Otro mundo que se arrodilla antes del desayuno."],
		["vorr", "Mi señor, queda una ciudad con pulso. Un escuadrón humano: los llaman Pixel Strike."],
		["kratos", "Mandá a los Raptors, a los Crawlers y a mis bestias. Que no quede ni uno."],
		["vorr", "¿Y si alguno sobrevive?"],
		["kratos", "Entonces, por fin, voy a tener con qué entretenerme."]]})
	if _saltando:
		return
	var despertar := await cambiar_escena(Escenas1.Despertar.new())
	await mostrar({escena = despertar, segundos = 8.0,
		cortes = [[0.0, Vector3(2.6, 6.5, 73.4), Vector3(0, 6.3, 77), Vector3(1.6, 6.7, 73.2), Vector3(0, 6.6, 77)],
			[3.4, Vector3(-3.4, 6.7, 73.6), Vector3(0, 7.0, 77), Vector3(-2.6, 7.2, 73.8), Vector3(0, 7.5, 77)]],
		texto = "Del escuadrón Pixel Strike quedó un solo soldado en pie. Su nombre clave: Byte Hunter."})
	await mostrar({escena = despertar, camara = [Vector3(1.2, 8.0, 80.5), Vector3(0, 9, 40), Vector3(0.75, 12, 86), Vector3(0, 17, 30)], titulo = "CAPÍTULO 1",
		subtitulo = "Primer contacto", sonido = "oleada", segundos = 4.5})
