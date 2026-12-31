class_name Capitulo12
extends Historia
## Capítulo 12: Los invitados. Osario de fiesta, la taberna, los techos, la celda y una pelea que se pierde.

var mapa: Mapa12


func _init() -> void:
	numero = 12
	con_escala = 9
	musica = "musica_menu"
	nombre = "Los invitados"
	fondo = -14.0
	tramos = [_mercado, _taberna, _techos, _torre]
	inicios = [[Vector3(-2, 0.05, 39), 0.0], [Vector3(0, 6.05, -43), 0.0], [Vector3(14, 20.05, -65), 0.0], [Mapa12.TORRE + Vector3(0, 0.05, 9), 0.0]]


func _escenario() -> Node3D:
	mapa = Mapa12.new()
	return mapa


func _ready() -> void:
	super()
	Retratos.apodos = {demonio = "PUESTERO", demonio_2 = "PORTERO"}


func _disfrazados(quienes: Array) -> void:
	equipo = []
	for q: String in quienes:
		acompanar(q)
	pasear(true, true)


# ============================================================================
# El mercado
# ============================================================================
func _mercado() -> void:
	_disfrazados(["jade", "bellum", "ferox"])
	cristales_en([Vector3(-27, 0, 43), Vector3(27, 0, 43), Vector3(-27, 0, -11), Vector3(27, 0, -5), Vector3(28, 6, 29)])
	Gente.Vecino.crear(self, "demonio", Vector3(-17, 0.05, 22.9), 0, _con_puestero)
	Gente.Vecino.crear(self, "demonio_2", Vector3(3.4, 0.05, -11), 180, func():
		await hablar([["demonio_2", "Sin corona de papel no se pasa. Es una por invitado. Yo no hago las reglas, las repito."]]))
	await hablar([
		["ferox", "¿Se nota que no soy un demonio?"],
		["jade", "No te rasques el cráneo y no se nota."],
		["bellum", "Están de fiesta. Hay guirnaldas. Hay choripán."],
		["byte", "Festejan que mañana tiran a alguien a un volcán."],
		["jade", "Sonrían. Los cráneos ya sonríen solos."]])
	await llegar(Mapa12.PORTERO + Vector3(1.5, 0, 1.4), 3.0, "Cruzá la fiesta hasta el portón")
	mirarse(actores.demonio_2)
	await hablar([
		["demonio_2", "¡Feliz milenio! ¿Las coronas?"],
		["byte", "¿Qué coronas?"],
		["demonio_2", "Las de papel. Mañana el volcán se come a un rey ajeno, así que hoy somos todos reyes. Una por cabeza."],
		["ferox", "Yo ya tengo."],
		["byte", "¿De dónde la sacaste?"],
		["ferox", "La tenía puesta un señor dormido."],
		["jade", "Faltan tres."]])
	var papel := Color("ffd24a")
	var n := [0]
	var junto := func():
		n[0] += 1
		sonido.sonar(["powerup"], -8.0, 1.2)
		hud.avisar("Corona de papel (%d/3)" % n[0], papel)
	# la del puestero
	objetivo = "Conseguí tres coronas de papel"
	marca = Mapa12.PUESTERO
	await hasta(func(): return "puestero" in hechos)
	junto.call()
	# la de la piñata
	marca = Mapa12.PINIATA
	var golpes := [0]
	var pin := Interactivo.crear(mundo, Mapa12.PINIATA + Vector3(0, 0, 1.4), "pegarle a la piñata", func():
		golpes[0] += 1
		sonido.sonar(["impacto_1", "impacto_2"], 0.0, 0.8)
		mapa._t += 1.7
		Efectos.estallar(mundo, Mapa12.PINIATA + Vector3.UP * 3.0, [Color("ff5a4a"), Color("ffc23a"), Color("6aff9a")][golpes[0] % 3], 22, 6.0, 0.14), true)
	pin.radio = 3.2
	await hablar([["bellum", "Señor... la piñata es el presidente."], ["byte", "Sí. Está bastante lograda."], ["jade", "Hay algo adentro. Por los siglos de patriotismo, Byte: tres golpes."]])
	await hasta(func(): return golpes[0] >= 3)
	pin.queue_free()
	mapa.piniata.queue_free()
	mapa.piniata = null
	for i in 5:
		Efectos.estallar(mundo, Mapa12.PINIATA + Vector3.UP * (2.0 + i * 0.3), [Color("ff5a4a"), Color("ffc23a"), Color("6aff9a"), Color("c88aff"), Color("ffffff")][i], 30, 8.0, 0.16, 1.4)
	junto.call()
	radio("ferox", "Me sentí un poco mal. Un poco.")
	# la del balcón
	await trepar([mapa.argollas[0]], "La tercera voló hasta un balcón. Subí con el gancho")
	await usar_todos([para_juntar(Vector3(27, 6.05, 21), "agarrar la corona", papel)], "Agarrá la corona")
	junto.call()
	apoyo = null
	# la música se corta
	await llegar(Vector3(5, 0, 8), 4.5, "Volvé al portón")
	await _silencio()
	await llegar(Mapa12.PORTERO + Vector3(1.5, 0, 1.4), 3.0, "Volvé al portón")
	mirarse(actores.demonio_2)
	await hablar([
		["demonio_2", "Una, dos, tres, cuatro coronas. Pasen, majestades."],
		["byte", "¿Y lo de recién? Todos se taparon los oídos."],
		["demonio_2", "Yo no escuché nada. Usted tampoco."]])
	mapa.porton.abrir()
	await llegar(Vector3(0, 6, -42), 3.0, "Subí a la terraza")


func _con_puestero() -> void:
	if "puestero" in hechos:
		await hablar([["demonio", "Coronas no me quedan. Tengo brochette de no sé qué. Está buenísima."]])
		return
	await hablar([
		["demonio", "¡Recuerdos del milenio! Lava en frasquito, volcancitos, imanes para la heladera."],
		["byte", "Busco una corona."],
		["demonio", "Se la regalo si me dice de dónde es ese acento."],
		["byte", "De... abajo."],
		["demonio", "¡De abajo! ¡Mi suegra es de abajo! Tome, llévela. Y abríguese, que arriba refresca."]])
	hechos["puestero"] = true


## La voz también se escucha acá. Los demonios la conocen.
func _silencio() -> void:
	objetivo = ""
	sonido.poner_musica("")
	mapa.baila = false
	await esperar(2.2)
	sonido.sonar(["latido"], 0.0, 0.7)
	await hablar([
		["ferox", "¿Por qué pararon todos?"],
		["voz", "Uno."],
		["voz", "Dos. Tres. Cuatro."],
		["jade", "Se están tapando los oídos. Los tres mil."],
		["voz", "...Cinco."]])
	sonido.sonar(["latido"], 0.0, 0.7)
	await esperar(2.0)
	mapa.baila = true
	sonido.poner_musica(musica)
	await hablar([
		["bellum", "Y siguen bailando. Como si nada."],
		["byte", "La conocen. Le tienen más miedo que al volcán."],
		["ferox", "¿Podemos bailar nosotros también? Para disimular."],
		["jade", "No."]])


# ============================================================================
# La taberna
# ============================================================================
func _taberna() -> void:
	if jugador.clave != "jade":
		var donde: Vector3 = jugador.global_position
		empezar_con("jade", donde)
	Retratos.apodos = {demonio = "TABERNERO", demonio_2 = "PARROQUIANO"}
	_disfrazados(["byte", "bellum", "ferox"])
	cristales_en([Vector3(22, 6, -64), Vector3(-10, 6, -41), Vector3(-31, 6, -63)])
	await hablar([
		["jade", "Una taberna. Si alguien sabe dónde los tienen, está ahí adentro. Hablo yo."],
		["ferox", "¿Y nosotros?"],
		["jade", "Ustedes toman algo y no dicen nada. Ferox: nada es NADA."]])
	Gente.Vecino.crear(self, "demonio", Vector3(-29.2, 6.05, -50), -90, func():
		await hablar([["demonio", "La casa invita. Mañana, si el volcán no come, no hay casa."]]))
	Gente.Vecino.crear(self, "demonio_2", Vector3(-20, 6.05, -57.6), 0, func(): await hablar([["demonio_2", "¡Salud, forasteros!"]]))
	var v := Gente.Vecino.crear(self, "vieja", Mapa12.VIEJA, -110, func(): await hablar([["vieja", "Ya les dije todo, nena. Lo demás lo saben ustedes."]]))
	v.charla.activo = false
	await llegar(Vector3(-18, 6, -55), 3.0, "Entrá a la taberna")
	mirarse(actores.demonio_2)
	await hablar([
		["demonio_2", "¡Ey! Ustedes no son del barrio."],
		["ferox", "Somos de abajo."],
		["demonio_2", "¿De abajo? ¡Entonces saben el brindis del milenio! ¡Todos! ¡El brindis!"],
		["bellum", "(Eso no está en el manual.)"],
		["jade", "(Hagan lo que yo haga.)"]])
	await hackear(7, 8.0, "BRINDIS DEL MILENIO")
	sonido.sonar(["victoria"], -8.0)
	await hablar([
		["demonio_2", "¡De abajo, de abajo! ¡Como mi abuelo! La mesa del fondo, si buscan charla. La vieja se acuerda de los tres milenios."]])
	v.charla.activo = true
	await llegar(Mapa12.VIEJA, 3.2, "Hablá con la vieja del fondo")
	mirarse(v)
	await hablar([
		["jade", "¿Podemos sentarnos?"],
		["vieja", "Siéntense. Total, mañana hay lugar de sobra o no hay nadie."],
		["jade", "¿Usted vio al volcán comer?"],
		["vieja", "Tres veces. Tiembla, se le sirve, y se queda quieto mil años. Un trato es un trato."],
		["jade", "¿Y cómo es el trato?"],
		["vieja", "Un rey cada mil años. Así dice la piedra."],
		["jade", "¿Y el rey de ustedes cuántos años tiene?"],
		["vieja", "Tres mil. Qué suerte tiene, ¿no?"]])
	await esperar(0.8)
	await hablar([
		["jade", "(Un rey. No dice «un rey de otro lado». Dice un rey.)"],
		["byte", "(¿Qué pasa?)"],
		["jade", "(Después. Cuando estemos lejos de acá.)"],
		["bellum", "Señora. Hoy, en la plaza, se escuchó una voz que..."],
		["vieja", "Sh."],
		["vieja", "Esa no se nombra. Cuenta desde antes que la ciudad. Y siempre le falta el mismo."],
		["byte", "¿Le falta quién?"],
		["vieja", "Si lo supiera, nena, no estaría tomando sola."]])
	await hablar([["jade", "Última. ¿Dónde guardan a los invitados?"], ["vieja", "En la torre de las campanas. Pero vayan por los techos. Por la escalera suben los que no bajan."]])
	await usar_todos([[Mapa12.ASCENSOR, "poner en marcha el ascensor", func(): pass]], "Tomá el ascensor a vapor")
	await _subir()


## El ascensor sube con el jugador encima.
func _subir() -> void:
	objetivo = ""
	jugador.set_physics_process(false)
	for a: Aliado in aliados:
		a.set_physics_process(false)
		a.global_position = Mapa12.ASCENSOR + Vector3(-1.5 + aliados.find(a) * 1.5, 0, 1.5)
		a.reset_physics_interpolation()
		a.modelo.animar(0.1, 0, 1)
	jugador.global_position = Mapa12.ASCENSOR
	sonido.sonar(["especial"], -8.0, 0.5)
	radio("ferox", "¿Quién era el que faltaba?")
	var y := 0.0
	while y < 14.0:
		var dt := get_physics_process_delta_time()
		y = minf(14.0, y + dt * 3.2)
		mapa.plataforma.position.y = y
		jugador.global_position.y = Mapa12.ASCENSOR.y + y
		for a: Aliado in aliados:
			a.global_position.y = Mapa12.ASCENSOR.y + y
		if randf() < 0.2:
			Efectos.estallar(mundo, Mapa12.ASCENSOR + Vector3(randf_range(-2, 2), y - 0.4, 2), Color("d8d0d8"), 4, 2.0, 0.2)
		await cuadro
	jugador.global_position = inicios[2][0]
	jugador.reset_physics_interpolation()
	jugador.set_physics_process(true)
	for a: Aliado in aliados:
		a.set_physics_process(true)


func mando_bot(prueba: Object, m: Dictionary) -> bool:
	return guardias.size() > 0 and marca != null and usable() == null and esconderse_bot(prueba, m)


# ============================================================================
# Los techos
# ============================================================================
func _techos() -> void:
	Retratos.apodos = {}
	fondo = 12.0
	mapa.plataforma.position.y = 14.0
	empezar_con("byte", inicios[2][0])
	apoyo = inicios[2][0]
	formar_equipo(["byte", "jade", "bellum", "ferox"])
	pasear(false)
	sonido.poner_musica("musica_ciudad")
	corazones([Vector3(1, 24, -80), Vector3(-34, 28, -112), Vector3(12, 28, -98)])
	cristales_en([Vector3(22, 20, -82), Vector3(-12, 24, -92), Vector3(-34, 28, -104), Vector3(-2, 28, -114)])
	await hablar([
		["jade", "La ley dice «un rey». El de acá tiene tres mil años y nunca le tocó."],
		["byte", "Porque manda a otros."],
		["jade", "Manda reyes prestados. Por eso los planetas de la lista."],
		["ferox", "¿Y el volcán no se da cuenta?"],
		["bellum", "Señor. Esa estatua no tiene polvo."]])
	hud.avisar("Las estatuas de verdad tienen polvo", Color("ffd98a"))
	apostar([["gargola", Vector3(12, 20.05, -80)], ["gargola", Vector3(20, 20.05, -73)]])
	objetivo = "Despejá el techo. Mirá bien las estatuas"
	marca = Vector3(16, 20, -78)
	await hasta(func(): return enemigos().all(func(e): return not e.dormido) or jugador.global_position.z < -76)
	for e: Enemigo in enemigos():
		e.dormido = false
	marca = null
	await hasta(func(): return quedan() == 0)
	await trepar([mapa.argollas[1]], "Al otro techo, con el gancho")
	apostar([["gargola", Vector3(-12, 24.05, -84)], ["gargola", Vector3(0, 24.05, -88)]])
	objetivo = "Seguí por los techos"
	await oleada(["diablillo", "diablillo", "diablillo", "brujo"], [Vector3(-12, 24.05, -90), Vector3(-2, 24.05, -92)], 0.6, 5)
	await trepar([mapa.argollas[2]], "Seguí por los techos")
	apostar([["gargola", Vector3(-34, 28.05, -106)], ["gargola", Vector3(-26, 28.05, -112)], ["gargola", Vector3(4, 28.05, -114)], ["gargola", Vector3(12, 28.05, -104)]])
	await llegar(Vector3(-20, 28, -105), 3.0, "Cruzá el puente de costillas")
	objetivo = "Cruzá el puente de costillas"
	await oleada(["cornudo", "diablillo", "diablillo", "diablillo", "diablillo"], [Vector3(-2, 28.05, -108), Vector3(6, 28.05, -110), Vector3(8, 28.05, -98)], 0.7, 5)
	await llegar(Vector3(5, 28, -109), 4.0, "Llegá al techo de la torre baja")
	for e: Enemigo in enemigos():
		e.dormido = false
	await hasta(func(): return quedan() == 0)
	await trepar([mapa.argollas[3]], "Subí a la torre de las campanas")


# ============================================================================
# La torre
# ============================================================================
func _torre() -> void:
	fondo = 26.0
	var o := Mapa12.TORRE
	if jugador.clave != "byte" or aliados.size() < 3:
		empezar_con("byte", inicios[3][0])
	apoyo = inicios[3][0]
	_disfrazados(["jade", "bellum", "ferox"])
	corazones([o + Vector3(-12, 0, 6), o + Vector3(12, 0, 6)])
	await hablar([["jade", "Dos guardias. Cráneos puestos, armas guardadas, y pasamos por atrás de ellos."], ["ferox", "(ESTOY SUSURRANDO.)"]])
	for p in [Vector3(-5, 0, 3), Vector3(5, 0, -1)]:
		Blanco.crear(self, "cajon", o + p)
	guardias = [[o + Vector3(-9, 0.05, 3), o + Vector3(9, 0.05, 3)], [o + Vector3(9, 0.05, -5), o + Vector3(-9, 0.05, -5)]].map(func(r): return Gente.Vigia.crear(self, r, "demonio_2"))
	objetivo = "Llegá a la celda sin que te vean"
	await sigilo([], [o + Vector3(0, 0, 9), o + Vector3(-5, 0, 4.4), o + Vector3(5, 0, 0.6)], o + Vector3(0, 0, -10.6), 2.2)
	await usar_todos([[o + Vector3(0, 0, -11), "forzar la cerradura", func(): pass]], "Abrí la celda")
	for g: Node3D in guardias:
		g.queue_free()
	guardias = []
	sospecha = 0.0
	await hackear(6, 7.0, "CERRADURA")
	mapa.reja.abrir(0.8)
	sonido.sonar(["powerup"], -8.0, 0.7)
	await esperar(0.8)
	await _la_celda()
	await _los_descubren()


func _la_celda() -> void:
	var c := Mapa12.CELDA
	var e := await cambiar_escena(Escenas12.Celda.new())
	sonido.poner_musica("triste")
	await mostrar({escena = e, segundos = 5.0, camara = [c + Vector3(3, 2.0, 1.6), c + Vector3(-1, 1.4, -6), c + Vector3(1.6, 1.9, 0.6), c + Vector3(-1.2, 1.4, -6)]})
	await mostrar({escena = e, dialogo = [
		["brandt", "Les dije que no vinieran."],
		["jade", "Nos dijo que trajéramos agua."],
		["brandt", "...¿Trajeron?"],
		["ferox", "Medio jugo, mi comandante."],
		["klein", "¿Y para mí? Llevo dos días sin desayuno continental."]]})
	await mostrar({escena = e, segundos = 5.5, camara = [c + Vector3(2.0, 2.6, -4.2), c + Vector3(5.6, 3.4, -8.4), c + Vector3(3.6, 2.9, -5.2), c + Vector3(5.6, 3.4, -8.4)], texto = "En la pared había cuatro nombres tallados."})
	await mostrar({escena = e, dialogo = [
		["brandt", "Uno por milenio. Los que se tragó el volcán."],
		["klein", "El último soy yo. Con buena letra, hay que decirlo."],
		["bellum", "Señor... está cubierto de polvo. Ese nombre lo tallaron hace siglos."],
		["klein", "Yo cumplí cincuenta y ocho en marzo."],
		["byte", "Acá el tiempo no viene en orden. Lo escuchamos en la Garganta."],
		["brandt", "Entonces también escucharon la voz. La que cuenta."],
		["jade", "¿Usted la oye?"],
		["brandt", "Todas las noches. No sé por qué, me deja dormir."],
		["brandt", "Hunter. Agarre a su gente y váyase. Es una orden."],
		["byte", "Con ustedes dos. Hay un conducto ahí arriba."],
		["klein", "Yo por ahí no paso. Este traje es de lino."],
		["jade", "Presidente, mañana lo tiran a un volcán."],
		["klein", "Con el traje limpio."],
		["ferox", "¡Comandante!"]]})
	e.abrazar()
	await mostrar({escena = e, segundos = 4.6, camara = [c + Vector3(1.8, 1.9, -3.2), c + Vector3(-1.2, 1.5, -6), c + Vector3(1.4, 1.2, -3.4), c + Vector3(-0.8, 0.9, -5.6)]})
	await mostrar({escena = e, dialogo = [
		["byte", "Ferox. El cráneo."],
		["ferox", "Se me cayó."],
		["bellum", "Capaz que nadie lo escuch..."]]})
	mapa.tocar_campanas()
	sonido.sonar(["oleada"], 4.0, 0.5)
	await mostrar({escena = e, segundos = 4.0, sonido = "explosion", camara = [Mapa12.TORRE + Vector3(2, 2.0, -2), Mapa12.TORRE + Vector3(9, 4.4, -9.5), Mapa12.TORRE + Vector3(3, 1.6, -3), Mapa12.TORRE + Vector3(9, 4.4, -9.5)]})
	terminar_cine()


## No hay cómo ganarla: se aguanta lo que se puede.
func _los_descubren() -> void:
	var o := Mapa12.TORRE
	jugador.global_position = o + Vector3(0, 0.05, -9)
	jugador.giro = PI
	jugador.reset_physics_interpolation()
	formar_equipo(["byte", "jade", "bellum", "ferox"])
	pasear(false)
	sonido.poner_musica("musica_jefe")
	jugador.vida = jugador.vida_max
	jugador.energia = Ajustes.ENERGIA_MAX
	objetivo = "¡Los descubrieron! Resistí todo lo que puedas"
	var lados := [o + Vector3(-12, 0.05, 9.6), o + Vector3(12, 0.05, 9.6), o + Vector3(0, 0.05, 10.4), o + Vector3(-12, 0.05, -4), o + Vector3(12, 0.05, -4)]
	var tanda := ["diablillo", "diablillo", "cornudo", "diablillo", "brujo", "diablillo", "gargola", "diablillo", "diablillo", "cornudo"]
	var fin := reloj + 66.0
	var i := 0
	var dichos := [[12.0, "bellum", "¡Son muchos! ¡El manual decía que eran menos!"], [28.0, "jade", "¡Por cada uno que cae suben tres!"], [44.0, "ferox", "Es culpa mía. Es todo culpa mía."], [54.0, "byte", "Después, Ferox. Ahora, espalda con espalda."]]
	while reloj < fin and jugador.vida > 30.0:
		if quedan() < 5 + int((66.0 - (fin - reloj)) / 16.0):
			lanzar(tanda[i % tanda.size()], lados.pick_random())
			i += 1
		if dichos and reloj > fin - 66.0 + dichos[0][0]:
			radio(dichos[0][1], dichos[0][2])
			dichos.pop_front()
		await esperar(0.7)
	objetivo = ""
	for x in 8:
		lanzar("diablillo", lados[x % 5])
	jugador.sacudir(20.0)
	await esperar(0.8)
	limpiar_balas()


# ============================================================================
func _intro() -> void:
	var e := await cambiar_escena(Escenas12.Entrada.new())
	await mostrar({escena = e, segundos = 8.0, camara = [Vector3(26, 34, 44), Vector3(0, 8, -50), Vector3(20, 22, 44), Vector3(0, 14, -90)],
		texto = "Osario, capital de Abaddon. Tres mil años de historia, un volcán y ningún seguro contra incendios."})
	await mostrar({escena = e, segundos = 5.0, titulo = "CAPÍTULO 12", subtitulo = "Los invitados", sonido = "oleada", camara = [Vector3(3, 1.2, 33), Vector3(0, 1.8, 41), Vector3(1.5, 1.4, 34.5), Vector3(0, 2.4, 42)]})
	terminar_cine()


func _cierre() -> void:
	var o := Mapa12.TORRE
	sonido.poner_musica("misterio")
	var e := await cambiar_escena(Escenas12.Captura.new())
	await mostrar({escena = e, segundos = 5.5, camara = [o + Vector3(13, 9, 9), o + Vector3(0, 1, 0), o + Vector3(9, 5, -9), o + Vector3(0, 1, 0)], texto = "Aguantaron un minuto y seis segundos. En Osario todavía se comenta."})
	await mostrar({escena = e, dialogo = [
		["skarn", "Uno, dos, tres, cuatro, cinco, seis. El volcán pide uno. Qué generosos."],
		["klein", "¡Exijo hablar con su superior!"],
		["skarn", "Mañana. Lo va a ver desde arriba."],
		["skarn", "Las armas, a la caldera. ¿Y esto que tiene en el cuello?"],
		["byte", "Un transmisor. No anda hace tres años."],
		["skarn", "Qué cosa fea. Que se lo quede."],
		["ferox", "Comandante... perdón."],
		["brandt", "Cadete. ¿Estamos todos?"],
		["ferox", "Sí, señor."],
		["brandt", "Entonces no hay nada que perdonar. Todavía."]]})
	await mostrar({escena = e, segundos = 4.5, sonido = "oleada", camara = [o + Vector3(-6, 1.4, -4), o + Vector3(-5, 1.0, 1), o + Vector3(-5.6, 1.25, -1.2), o + Vector3(-5, 1.15, 1)], texto = "La lucecita del transmisor seguía prendida."})
	terminar_cine()
