class_name Capitulo10
extends Historia
## Capítulo 10: Un viaje largo y corto. Robar la nave del museo, cruzar la Garganta y estrellarse.

var mapa: Mapa10
var _sigue := true


func _init() -> void:
	numero = 10
	con_escala = 7
	musica = "musica_menu"
	nombre = "Un viaje largo y corto"
	fondo = -14.0
	tramos = [_museo, _viaje, _garganta, _canion]
	inicios = [[Vector3(0, 0.05, 38), 0.0], [Mapa10.ADENTRO + Vector3(0, 0.05, 8), 0.0], [Mapa10.ESPACIO, 0.0], [Mapa10.CANION + Vector3(-3, 0.05, 31), 0.0]]


func _escenario() -> Node3D:
	mapa = Mapa10.new()
	return mapa


func _ready() -> void:
	super()
	Retratos.apodos = {civil_1 = "GUÍA", civil_2 = "TURISTA", civil_3 = "TURISTA"}
	if tramo in [1, 2]:
		fondo = -80.0


# ============================================================================
# El museo
# ============================================================================
func _museo() -> void:
	formar_equipo(["byte", "jade", "bellum", "ferox"])
	pasear()
	cristales_en([Vector3(-25, 0, 32), Vector3(25, 0, 32), Vector3(26, 6, 18), Vector3(-26, 6, 18), Vector3(25, 0, -33), Vector3(-25, 0, -33)])
	Gente.Vecino.crear(self, "civil_1", Vector3(-6, 0.05, 6), 200, func():
		await hablar([["civil_1", "Tres años haciendo la visita guiada. «Acá la nave, allá la capa.» Nadie pregunta nada."], ["byte", "¿Se puede entrar?"], ["civil_1", "Hay dos turistas adentro. Pidieron la foto con el volante."]]))
	Gente.Vecino.crear(self, "civil_3", Vector3(8, 0.05, 9), 160, func():
		await hablar([["civil_3", "La capa de Kratos es una cortina. Fijate la etiqueta."]]), 1.0, [Vector3(8, 0.05, 9), Vector3(17, 0.05, 9)])
	await hablar([
		["jade", "Museo de la Victoria. Hora de cierre: en quince minutos."],
		["bellum", "Repaso el plan. Uno: abrir el techo desde el tablero de la galería. Dos: dos celdas de combustible, que están en las vitrinas. Tres: subir."],
		["ferox", "¿Y cuatro?"],
		["bellum", "No hay cuatro."],
		["ferox", "Cuatro: ¡nos robamos una nave!"],
		["byte", "Bajá la voz. Los guardias cuidan lo que pintan de amarillo en el piso. Que no nos vean."]])
	guardias = Mapa10.RONDAS.map(func(r): return Gente.Vigia.crear(self, r, "civil_3"))
	var bancos := [Vector3(0, 0.05, 32), Vector3(-10, 0.05, 6.4), Vector3(9, 0.05, 9.4), Vector3(-21, 6.05, 23), Vector3(24, 0.05, 28), Vector3(-25, 0.05, 28)]
	objetivo = "Agarrá la celda de la vitrina, sin que te vean"
	await sigilo([], bancos, Mapa10.CELDAS[0], 2.2)
	await usar_todos([para_juntar(Mapa10.CELDAS[0], "agarrar la celda", Color("5ae6ff"))], "Agarrá la celda")
	objetivo = "Subí a la galería y abrí el techo"
	await sigilo([], bancos, Mapa10.TABLERO, 2.6)
	var t := terminal(Mapa10.TABLERO, null, 5)
	marca = Mapa10.TABLERO
	await hasta(func(): return not t.activo and hackeo == null)
	marca = null
	sonido.sonar(["explosion"], -14.0, 0.5)
	mapa.abrir_techo()
	await hablar([["civil_1", "...Y a su derecha, el techo. ¿El techo se mueve?"], ["jade", "Falta una celda. La otra está enfrente, en la galería. Que la traiga alguien rápido."]])
	await mandar([{lugar = Mapa10.CELDAS[1], quien = "ferox", texto = "traé la otra celda", radio = 60.0, tarda = 1.0, hacer = func():
		sonido.sonar(["powerup"], -4.0)
		radio("ferox", "¡La tengo! ¡Y un imán para la heladera!")}], "Mandá a Ferox a buscar la otra celda")
	for g: Node3D in guardias:
		g.queue_free()
	guardias = []
	sospecha = 0.0
	await usar_todos([[Mapa10.NAVE + Vector3(0, 0, 6.4), "subir a la nave", func(): pass]], "Subí a la nave")
	await _despegue()


func _despegue() -> void:
	var e := await cambiar_escena(Escenas10.Museo.new())
	await mostrar({escena = e, dialogo = [
		["civil_1", "¡Oigan! ¡Eso es patrimonio!"],
		["byte", "¡La devolvemos!"],
		["jade", "No le mientas al señor."]]})
	e.salir_volando()
	await mostrar({escena = e, segundos = 5.5, sonido = "especial", cortes = [[0.0, Vector3(13, 3, 12), Vector3(0, 4, -14), Vector3(11, 2.4, 10), Vector3(0, 14, -14)], [3.0, Vector3(-4, 1.6, 3), Vector3(-1, 1.4, 9), Vector3(-3.4, 1.6, 4), Vector3(-1, 1.4, 9)]]})
	if not _saltando:
		var s := await cambiar_escena(Escenas6.Salto.new())
		await mostrar({escena = s, segundos = 5.0, camara = [Vector3(7, 3, 9), Vector3(0, 0, -2), Vector3(5, 2, 6), Vector3(0, 0, -2)], texto = "Siguieron el rastro del portal durante once días. Con dos turistas a bordo que pedían parar en cada luna."})
	terminar_cine()


func mando_bot(prueba: Object, m: Dictionary) -> bool:
	return guardias.size() > 0 and marca != null and usable() == null and esconderse_bot(prueba, m)


# ============================================================================
# Adentro de la nave
# ============================================================================
func _viaje() -> void:
	fondo = -80.0
	var o := Mapa10.ADENTRO
	jugador.global_position = o + Vector3(0, 0.05, 8)
	jugador.reset_physics_interpolation()
	equipo = []
	reserva.clear()
	pasear()
	var lugares := {jade = o + Vector3(-3.6, 0.05, -11.4), bellum = o + Vector3(7.4, 0.05, 1.2), ferox = o + Vector3(-6.6, 0.05, 4.4)}
	for q: String in lugares:
		var a := acompanar(q)
		a.puesto = lugares[q]
		a.global_position = lugares[q]
		a.reset_physics_interpolation()
		a.desarmado = true
		a.modelo.desarmar()
	cristales_en([o + Vector3(-10, 0, 3.6), o + Vector3(10, 0, -4), o + Vector3(5, 0, 14)])
	Gente.Vecino.crear(self, "civil_3", o + Vector3(-1.4, 0.05, 15), 180, func():
		await hablar([["civil_3", "¿A qué hora vuelve el tour?"], ["byte", "Esta semana, seguro."], ["civil_3", "¿Y ese ruido? El que cuenta."], ["byte", "¿Qué ruido?"], ["civil_3", "Ah. Pensé que era parte del recorrido."]])
		hechos["turista"] = true)
	await hablar([["byte", "Once días. Mejor me fijo cómo está cada uno."]])
	for d in [["bellum", _con_bellum], ["ferox", _con_ferox], ["jade", _con_jade]]:
		Interactivo.crear(mundo, lugares[d[0]], "hablar con " + Retratos.nombre(d[0]).capitalize(), d[1], true).radio = 2.8
	while not ["bellum", "ferox", "jade", "turista"].all(func(k): return k in hechos):
		if estado == JUGANDO:
			for k: Array in [["turista", o + Vector3(-1.4, 0.05, 15), "Andá a ver a los turistas"], ["ferox", lugares.ferox, "Hablá con Ferox"], ["bellum", lugares.bellum, "Hablá con Bellum"], ["jade", lugares.jade, "Hablá con Jade"]]:
				if k[0] not in hechos:
					marca = k[1]
					objetivo = k[2]
					break
		await cuadro
	marca = null
	objetivo = ""
	await _conteo()
	# el botón
	for a: Aliado in aliados:
		if a.clave == "ferox":
			a.puesto = Mapa10.BOTON + Vector3(-0.6, 0, 0.2)
			a.global_position = a.puesto
			a.reset_physics_interpolation()
	await llegar(o + Vector3(0, 0, -11), 2.4, "Andá a la cabina")
	mirarse(actores.ferox)
	await hablar([
		["ferox", "¿Y este botón?"],
		["jade", "La última vez que alguien tocó algo en esta nave terminamos en otro planeta."],
		["ferox", "¿Y no es adonde vamos?"]])
	if await impulso("ferox", "Ferox va a apretar el botón"):
		await hablar([
			["ferox", "¡Ni lo toqué!"],
			["byte", "Tenías el dedo a un centímetro."],
			["jade", "Mejor. Vamos lentos, pero enteros. Todos a sus puestos: ahí adelante hay un agujero."]])
	else:
		sonido.sonar(["especial"], 0.0, 0.7)
		jugador.sacudir(30.0)
		await hablar([
			["nave", "MODO TURBO ACTIVADO. ESCUDOS DESACTIVADOS. BUEN VIAJE."],
			["ferox", "¡Era el turbo! ¿Vieron? ¡Era el turbo!"],
			["jade", "Era el turbo Y los escudos. ¡Todos a sus puestos!"]])


func _con_bellum() -> void:
	hechos["bellum"] = true
	await hablar([
		["bellum", "«Abaddon: guía de campo.» Capítulo uno, los Oyentes: ciegos, sensibles al ruido."],
		["byte", "¿De dónde sacaste ese manual?"],
		["bellum", "Lo escribí yo. Esta mañana."],
		["byte", "¿Y cómo sabés que es así?"],
		["bellum", "Cité mis propias notas. ...¿Cómo lo conoció a él, señor? Al comandante."],
		["byte", "El primer día me hizo correr veinte vueltas. Yo abandoné en la doce. Él siguió corriendo las mías."],
		["bellum", "¿Y qué le dijo?"],
		["byte", "«Veinte.» Y me dio un caramelo."]])


func _con_ferox() -> void:
	hechos["ferox"] = true
	await hablar([
		["ferox", "Si no abría la puerta, igual entraban. ¿No?"],
		["byte", "Más tarde."],
		["ferox", "Más tarde capaz alcanzaba."],
		["byte", "Yo dejé caer una antena arriba de mi propio escuadrón. Después se aprende a mirar para arriba."],
		["ferox", "...¿Eso me tendría que hacer sentir mejor?"],
		["byte", "No. Te tendría que hacer mirar para arriba."]])


func _con_jade() -> void:
	hechos["jade"] = true
	await hablar([
		["jade", "¿Sabés qué me dijo Brandt cuando volví del nido? «Llegás tarde. Hay guiso.»"],
		["byte", "A mí me lloró el casco. Lo negó siempre."],
		["jade", "Lo vamos a traer, Byte."],
		["byte", "Ya sé. Es lo que diría él antes de preocuparse."]])


## Se cuentan y alguien agrega uno.
func _conteo() -> void:
	await hablar([
		["bellum", "Control de tripulación. ¡Uno!"],
		["ferox", "¡Dos!"],
		["jade", "Tres."],
		["byte", "Cuatro."],
		["voz", "...Cinco."]])
	sonido.poner_musica("")
	for l: OmniLight3D in mapa.luces_nave:
		l.visible = false
		sonido.sonar(["clic"], -4.0, 0.35)
		await esperar(0.45)
	jugador.linterna.visible = true
	await esperar(1.2)
	await hablar([
		["jade", "¿Quién dijo cinco?"],
		["ferox", "Yo no. Yo soy dos."],
		["bellum", "Los turistas están durmiendo."],
		["byte", "Salió del transmisor. Está apagado."]])
	for l: OmniLight3D in mapa.luces_nave:
		l.visible = true
	jugador.linterna.visible = false
	sonido.poner_musica(musica)
	await hablar([["ferox", "Bueno. Si es un fantasma, que ponga para la nafta."]])


# ============================================================================
# La Garganta
# ============================================================================
func _garganta() -> void:
	fondo = -80.0
	for a: Aliado in aliados.duplicate():
		despedir(a.clave)
	equipo = []
	reserva.clear()
	jugador.global_position = Mapa10.ESPACIO
	jugador.subir_a_la_nave(AABB(Mapa10.ESPACIO - Vector3(22, 14, 0), Vector3(44, 28, 0)))
	jugador.reset_physics_interpolation()
	var turbo := "dejo_ferox" in hechos
	jugador.vida_max = 65.0 if turbo else 100.0
	jugador.vida = jugador.vida_max
	mapa.velocidad = 95.0 if turbo else 55.0
	sonido.poner_musica("musica_ciudad")
	objetivo = ""
	await esperar(0.8)
	await hablar([
		["jade", "Esto no es el espacio."],
		["bellum", "Es una garganta. En mi manual le puse «la Garganta». Todavía no sabía por qué."],
		["byte", "Hay naves. Un montón. Rotas."],
		["jade", "Otros que fueron a buscar a los suyos."]])
	objetivo = "W / A / S / D: pilotear    Mouse: apuntar    Clic: disparar    ESPACIO: tonel"
	var r := "resto"
	var v := "avispa"
	await volar([[[r, r, r, r, r, r, r], 0.8]])
	radio("voz", "...habla la corbeta Anhelo, de Oriel. Vamos por nuestra reina. Si alguien escucha...")
	await volar([[[r, v, r, v, r, v] + ([] if turbo else [v, v, r, v]), 1.0]])
	radio("voz", "...octavo día en la Garganta. Ayer fue el noveno. Acá los días no vienen en orden...")
	jugador.vida = minf(jugador.vida_max, jugador.vida + 30.0)
	await volar([[[v, r, v, v, r] + ([] if turbo else [v, r, v, v, v]), 0.9]])
	objetivo = ""
	await hablar([
		["voz", "...si me escuchás: somos seis, estamos colgados y abajo hay lava."],
		["voz", "No tengo plan. Traé algo grande."],
		["jade", "Byte. Esa es tu voz."],
		["byte", "Yo no dije eso."],
		["bellum", "¿Seis? Somos cuatro."],
		["byte", "Yo no dije eso NUNCA."]])
	jugador.vida = minf(jugador.vida_max, jugador.vida + 30.0)
	radio("jade", "¡Se cierra! ¡Todo a fondo!")
	mapa.velocidad *= 1.5
	await volar([[[r, r, v, r, r, r, v, r, r, r, r, v, r, r], 0.42]])
	jugador.sacudir(30.0)
	sonido.sonar(["explosion"], 0.0, 0.6)


# ============================================================================
# El cañón
# ============================================================================
func _bajar_de_la_nave() -> void:
	if jugador.nave == null:
		return
	var nuevo := Jugador.new("byte", armas.get("byte", ""))
	nuevo.juego = self
	nuevo.bot = jugador.bot
	nuevo.position = inicios[3][0]
	mundo.remove_child(jugador)
	jugador.queue_free()
	jugador = nuevo
	mundo.add_child(nuevo)
	_firmes = []


func _canion() -> void:
	_bajar_de_la_nave()
	fondo = -15.5
	if jugador.global_position.distance_to(inicios[3][0]) > 60.0:
		jugador.global_position = inicios[3][0]
	var c := Mapa10.CANION
	if con_intro or empezo < 3:
		var e := await cambiar_escena(Escenas10.Choque.new())
		await mostrar({escena = e, segundos = 5.0, sonido = "explosion", camara = [c + Vector3(-60, 60, 90), c + Vector3(0, 20, 0), c + Vector3(-50, 50, 80), c + Vector3(0, 10, 20)]})
		await mostrar({escena = e, segundos = 5.0, camara = [c + Vector3(-7, 1.2, 26), c + Vector3(0, 1.4, 34), c + Vector3(-5, 1.6, 27), c + Vector3(0, 1.4, 34)],
			texto = "La nave se partió en dos. Una mitad cayó acá. La otra, del lado de atrás del bosque."})
		terminar_cine()
	formar_equipo(["byte", "ferox"])
	corazones([c + Vector3(-8, 0, 38), c + Vector3(8, 7, -18), c + Vector3(23, 13, -36), c + Vector3(-18, 18, -62)])
	cristales_en([c + Vector3(11, 0, 41), c + Vector3(-9, 7, -8), c + Vector3(16, 13, -43), c + Vector3(-20, 18, -76), c + Vector3(6, 18, -58)])
	sonido.poner_musica("musica_ciudad")
	jugador.global_position.y = maxf(jugador.global_position.y, 0.05)
	await hablar([
		["ferox", "¡Aterrizamos!"],
		["byte", "Eso no se llama aterrizar."],
		["jade", "Byte, contestá. Acá Jade. Estoy con Bellum, enteros. Los turistas también: están sacando fotos."],
		["byte", "Acá Byte, con Ferox. ¿Dónde están?"],
		["jade", "Del otro lado de un bosque quemado. Nos vemos ahí. Y Byte... no griten. Hay algo entre los árboles."]])
	await hablar([["ferox", "Tome. Gancho reglamentario de cadete. Con Q se engancha donde haya una argolla. Yo lo uso para bajar a la cocina."]])
	hud.avisar("Q: gancho (mirá la argolla)", Color("ffd98a"))
	await trepar([mapa.argollas[0]], "Enganchate de la argolla con Q")
	objetivo = "Despejá la cornisa"
	await oleada(["diablillo", "diablillo", "diablillo", "diablillo"], [c + Vector3(-7, 7.05, -18), c + Vector3(7, 7.05, -8), c + Vector3(-7, 7.05, -9)], 0.5, 5)
	await trepar([mapa.argollas[1]], "Seguí subiendo con el gancho")
	objetivo = "Cuidado arriba"
	for p in [Vector3(12, 24, -46), Vector3(28, 25, -30)]:
		Enemigo.crear(self, "gargola", c + p, escala).dormido = false
	await hasta(func(): return quedan() == 0)
	await trepar([mapa.argollas[2]], "Seguí subiendo con el gancho")
	objetivo = "Ganales la cima"
	await oleada(["diablillo", "brujo", "diablillo", "diablillo", "cornudo"], [c + Vector3(-17, 18.05, -73), c + Vector3(2, 18.05, -73), c + Vector3(-8, 18.05, -75)], 1.0, 5)
	objetivo = ""
	await llegar(c + Vector3(-7, 18, -74), 4.0, "Mirá desde la cima")


# ============================================================================
func _intro() -> void:
	var e := await cambiar_escena(Escenas10.Museo.new())
	await mostrar({escena = e, segundos = 8.0, camara = [Vector3(-12, 10, 33), Vector3(0, 3, -14), Vector3(-6, 5, 27), Vector3(0, 3, -14)],
		texto = "La nave que Byte y Jade trajeron de Khar juntaba polvo en el Museo de la Victoria. Entrada general: cuatro chapas. Jubilados, gratis."})
	await mostrar({escena = e, segundos = 5.0, titulo = "CAPÍTULO 10", subtitulo = "Un viaje largo y corto", sonido = "oleada", camara = [Vector3(5, 1.0, 2), Vector3(0, 4, -14), Vector3(3, 1.0, 3), Vector3(0, 5, -14)]})
	terminar_cine()


func _cierre() -> void:
	mundo.visible = false
	var e := await cambiar_escena(Escenas10.Cima.new())
	var c := Mapa10.CANION
	await mostrar({escena = e, segundos = 6.0, camara = [c + Vector3(-3, 20.4, -66), c + Vector3(-7, 19.6, -75), c + Vector3(-6, 25, -64), c + Vector3(-7, 34, -110)],
		texto = "Abaddon. Bosques de ceniza, ciudades de hueso y, en el fondo, una montaña con la boca abierta."})
	await mostrar({escena = e, dialogo = [
		["ferox", "¿Ahí lo van a tirar?"],
		["byte", "Ahí no van a tirar a nadie."],
		["ferox", "Contémonos, como hace él. Uno."],
		["byte", "Dos."],
		["voz", "...tres... cuatro... cinco."],
		["ferox", "Eso no vino de la radio."],
		["byte", "No. Vino del bosque."]]})
	terminar_cine()
