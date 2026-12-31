class_name Capitulo11
extends Historia
## Capítulo 11: Terreno ajeno. Dos grupos, el Bosque de Ceniza, las jaulas y la bestia Gólgota.

var mapa: Mapa11
var _lento := false                     # las pruebas cruzan el bosque caminando


func _init() -> void:
	numero = 11
	con_escala = 8
	musica = "musica_ciudad"
	nombre = "Terreno ajeno"
	fondo = -14.0
	tramos = [_quebrada, _bosque, _costillas, _golgota]
	inicios = [[Vector3(-22, 8.05, 60), 0.0], [Vector3(0, 0.05, -30), 0.0], [Vector3(-4, 0.05, -112), 0.0], [Mapa11.BESTIA + Vector3(0, 3.05, 34), 0.0]]


func _escenario() -> Node3D:
	mapa = Mapa11.new()
	return mapa


## La otra pareja, que se ve a lo lejos.
func _enfrente(quien: String, lugar: Vector3) -> void:
	var a := acompanar(quien)
	a.puesto = lugar
	a.global_position = lugar
	a.reset_physics_interpolation()
	a.desarmado = true


# ============================================================================
# La quebrada: cada pareja le abre el camino a la otra
# ============================================================================
func _quebrada() -> void:
	corazones([Vector3(-28, 8, 34), Vector3(11, 0, 33), Vector3(-11, 0, 18), Vector3(-26, 8, 2)])
	cristales_en([Vector3(-16, 8, 57), Vector3(-18, 14, 23.6), Vector3(13, 0, 62), Vector3(-12, 0, 25), Vector3(14, 0, 4), Vector3(-28, 8, -7)])
	barriles([Vector3(-25, 8, 43), Vector3(-19, 8, 36), Vector3(5, 0, 38), Vector3(-6, 0, 34)])
	formar_equipo(["byte", "ferox"])
	_enfrente("jade", Vector3(-1.4, 0.05, 57))
	_enfrente("bellum", Vector3(1.2, 0.05, 58))
	await hablar([
		["jade", "Los veo. Están ocho metros arriba nuestro."],
		["byte", "Y ustedes ocho metros abajo. Bien. Ya sabemos dónde está cada uno."],
		["bellum", "Acá hay un portón de hueso. Se cierra desde arriba, con unos cristales. Del lado de ustedes."],
		["ferox", "¡Los rompo!"],
		["byte", "Esa vez sí."]])
	apostar([["diablillo", Vector3(-24, 8.05, 44)], ["diablillo", Vector3(-20, 8.05, 42)], ["diablillo", Vector3(-26, 8.05, 38)], ["brujo", Vector3(-21, 8.05, 30)]])
	await romper([Blanco.crear(self, "cristal", Mapa11.CRISTAL_1)], "Rompé el primer cristal")
	radio("bellum", "Se movió medio metro. Falta otro cristal, encima de esa columna.")
	await trepar([mapa.argolla_alta], "Subí a la columna con el gancho")
	await romper([Blanco.crear(self, "cristal", Mapa11.CRISTAL_2)], "Rompé el segundo cristal")
	mapa.porton.abrir()
	sonido.sonar(["explosion"], -12.0, 0.5)
	objetivo = "Despejá la cornisa"
	Enemigo.crear(self, "gargola", Vector3(-24, 16, 34), escala).dormido = false
	await oleada(["diablillo", "diablillo", "diablillo"], [Vector3(-27, 8.05, 50), Vector3(-18, 8.05, 52), Vector3(-26, 8.05, 24)], 0.6, 4)
	objetivo = ""
	await hablar([
		["byte", "Jade, el portón está abierto. Pero acá se corta el camino: faltan doce metros de puente."],
		["jade", "El puente está de este lado. Acostado en el piso. Esperen ahí. Y que Ferox no intente saltar."],
		["ferox", "Lo estaba midiendo, nomás."]])
	# abajo
	hud.fundir()
	empezar_con("jade", Vector3(0, 0.05, 54))
	formar_equipo(["jade", "bellum"])
	_enfrente("byte", Vector3(-20, 8.05, 23))
	_enfrente("ferox", Vector3(-17, 8.05, 22))
	apostar([["cornudo", Vector3(2, 0.05, 36)], ["diablillo", Vector3(-8, 0.05, 37)], ["diablillo", Vector3(9, 0.05, 34)]])
	await llegar(Mapa11.PASO, 4.0, "Cruzá el portón")
	apostar([["brujo", Vector3(-6, 0.05, 20)], ["diablillo", Vector3(3, 0.05, 18)], ["diablillo", Vector3(12, 0.05, 9)], ["cornudo", Vector3(6, 0.05, 2)]])
	await hablar([
		["bellum", "Dos tornos. Según el manual, los puentes de hueso se levantan con dos personas a la vez."],
		["jade", "¿Eso también lo escribiste a la mañana?"],
		["bellum", "Lo acabo de agregar."]])
	hud.avisar("F: darle una orden a tu compañero", Color("ffd98a"))
	await mandar([{lugar = Mapa11.TORNOS[1], quien = "bellum", texto = "agarrá ese torno", queda = true, radio = 14.0}], "Mandá a Bellum al torno del fondo")
	await usar_todos([[Mapa11.TORNOS[0], "girar el torno", func(): sonido.sonar(["powerup"], -6.0, 0.5)]], "Agarrá el otro torno")
	mapa.subir_puente()
	jugador.sacudir(14.0)
	objetivo = "¡Aguantá mientras sube el puente!"
	await oleada(["diablillo", "diablillo", "diablillo", "cornudo", "diablillo", "diablillo"], [Vector3(-10, 0.05, -18), Vector3(4, 0.05, -22), Vector3(12, 0.05, -14)], 0.8, 5)
	objetivo = ""
	await hablar([["jade", "Listo. Pasen de a uno."], ["ferox", "¿Aguanta?"], ["bellum", "Son huesos de hace dos mil años."], ["ferox", "¿Eso es que sí?"]])
	# arriba otra vez
	hud.fundir()
	empezar_con("byte", Vector3(-22, 8.05, 23))
	formar_equipo(["byte", "ferox"])
	_enfrente("jade", Vector3(-9, 0.05, -20))
	_enfrente("bellum", Vector3(-7, 0.05, -22))
	Enemigo.crear(self, "gargola", Vector3(-26, 15, 6), escala).dormido = false
	Enemigo.crear(self, "gargola", Vector3(-18, 16, 0), escala).dormido = false
	await llegar(Vector3(-22, 8, 0), 3.5, "Cruzá el puente")
	await hasta(func(): return quedan() == 0)
	await llegar(Vector3(-20, 0, -29), 3.5, "Bajá al bosque")


# ============================================================================
# El Bosque de Ceniza
# ============================================================================
func _bosque() -> void:
	if jugador.clave != "byte" or equipo.size() < 4:
		var donde := jugador.global_position if empezo == 0 else inicios[1][0] as Vector3
		empezar_con("byte", donde)
	formar_equipo(["byte", "jade", "bellum", "ferox"])
	sonido.poner_musica("")
	await hablar([
		["byte", "Cuatro. Todos enteros."],
		["bellum", "¿Escuchan? No hay viento. No hay nada."],
		["jade", "Hay algo respirando. Entre los árboles. Varios."],
		["jade", "Bajito, Ferox."],
		["ferox", "ESTOY HABLANDO BAJITO."],
		["bellum", "Según el manual, los Oyentes no distinguen palabras."],
		["byte", "Bárbaro. Vamos a morir sin que nos entiendan."]])
	con_ruido = true
	piedras = true
	_lento = true
	for a: Aliado in aliados:
		a.desarmado = true
	for p: Vector3 in Mapa11.OYENTES:
		Enemigo.crear(self, "oyente", p, escala)
	corazones([Vector3(-32, 0, -58), Vector3(24, 0, -72)])
	cristales_en([Vector3(24, 0, -40), Vector3(-32, 0, -90), Vector3(22, 0, -106), Vector3(-14, 0, -58)])
	hud.avisar("SHIFT: caminar despacio. F: Ferox tira una piedra", Color("ffd98a"))
	var amarillo := Color("ffcf6a")
	await usar_todos([para_juntar(Mapa11.PAPELES[0], "mirar el papel", amarillo)], "Hay algo que brilla. Andá despacio")
	await hablar([
		["byte", "Un papel de caramelo. De miel."],
		["ferox", "¿Basura?"],
		["jade", "Brandt no tiró un papel al piso en su vida."],
		["byte", "Nos está marcando el camino."]])
	await usar_todos([para_juntar(Mapa11.PAPELES[1], "mirar el papel", amarillo)], "Seguí los papeles de caramelo")
	await hablar([["bellum", "Está doblado en cuatro."], ["byte", "Los dobla así cuando está preocupado. En la guerra vaciaba una bolsa por semana."]])
	await usar_todos([para_juntar(Mapa11.PAPELES[2], "mirar el papel", amarillo)], "Seguí los papeles de caramelo")
	await esperar(0.6)
	await hablar([
		["ferox", "Sí, sí, ya voy."],
		["byte", "¿A quién le contestás?"],
		["ferox", "A usted. Me dijo «vení, por acá»."],
		["byte", "Ferox. Yo no abrí la boca."],
		["voz", "...vení... por acá..."],
		["jade", "Nadie se mueva."],
		["voz", "Uno... dos... tres... cuatro..."]])
	jugador.sacudir(6.0)
	sonido.sonar(["latido"], 0.0, 0.8)
	await esperar(2.0)
	await hablar([
		["bellum", "Los Oyentes copian voces. Lo puse en el manual."],
		["jade", "¿Lo sabías?"],
		["bellum", "Lo puse de relleno. No llegaba a las diez páginas."]])
	await usar_todos([para_juntar(Mapa11.PAPELES[3], "mirar el papel", amarillo)], "Encontrá el último papel")
	await hablar([
		["jade", "Este está escrito. Es su letra."],
		["byte", "«Volcán. Tres días. No vengan. Si vienen, traigan agua.»"],
		["bellum", "¿Trajimos agua?"],
		["jade", "No."],
		["ferox", "Yo tengo medio jugo."]])
	await llegar(Mapa11.SALIDA, 3.0, "Salí del bosque")
	con_ruido = false
	piedras = false
	_lento = false
	for o: Enemigo in enemigos():
		o.queue_free()
	for a: Aliado in aliados:
		a.desarmado = false


func mando_bot(prueba: Object, m: Dictionary) -> bool:
	if _lento:
		m.despacio = true
		m.disparar = false
		m.esquivar = false
		if marca != null:
			prueba._ir(m, marca)
		if enemigos().any(func(e): return not e.dormido and e.global_position.distance_to(jugador.global_position) < 7.0 and e._estado == Enemigo.CORRE):
			m.mover = Vector2.ZERO
		return usable() == null
	return guardias.size() > 0 and marca != null and usable() == null and esconderse_bot(prueba, m)


# ============================================================================
# Las Costillas
# ============================================================================
func _costillas() -> void:
	if aliados.size() < 3:
		formar_equipo(["byte", "jade", "bellum", "ferox"])
	sonido.poner_musica(musica)
	corazones([Vector3(-28, 0, -146), Vector3(24, 0, -146)])
	cristales_en([Vector3(-28, 0, -118), Vector3(24, 0, -160), Vector3(8, 0, -172), Vector3(-14, 0, -168)])
	await llegar(Vector3(-4, 0, -120), 3.5, "Entrá a las Costillas")
	await hablar([
		["ferox", "¿Qué bicho tiene costillas de veinte metros?"],
		["bellum", "Un Behemot. En el manual puse que se extinguieron."],
		["jade", "¿Y es verdad?"],
		["bellum", "Espero."],
		["byte", "Ahí hay jaulas. Y no están vacías."],
		["bellum", "¡Son prisioneros! Hay gente de Khar. Y otros que no sé ni de dónde son. ¡Los saco ya!"]])
	var freno := await impulso("bellum", "Bellum va a volar los candados de un escopetazo")
	if freno:
		await hablar([
			["byte", "Bellum. Pará. Hay dos guardias, y abajo de esta roca se mueve algo."],
			["bellum", "...Tiene razón. De a una. En silencio."]])
		guardias = [[Vector3(-14, 0.05, -128), Vector3(12, 0.05, -127), Vector3(12, 0.05, -140), Vector3(-14, 0.05, -140)], [Vector3(-16, 0.05, -154), Vector3(16, 0.05, -154), Vector3(16, 0.05, -146), Vector3(-16, 0.05, -146)]].map(func(r): return Gente.Vigia.crear(self, r, "demonio_2"))
		for a: Aliado in aliados:
			a.desarmado = true
		var refugios := [Vector3(-4, 0.05, -120), Vector3(-26, 0.05, -134), Vector3(24, 0.05, -130), Vector3(24, 0.05, -156), Vector3(-26, 0.05, -160)]
		for i in 3:
			var lugar: Vector3 = Mapa11.JAULAS[i] + Vector3(0, 0, 3.4)
			objetivo = "Abrí las jaulas sin que te vean (%d/3)" % i
			await sigilo([], refugios, lugar, 2.0)
			await usar_todos([[lugar, "abrir la jaula", func(): _abrir(i)]], "Abrí la jaula")
			radio(["mon", "tuk", "bellum"][i], ["Gracias, cara plana. Nos vamos sin hacer ruido.", "¿Vienen de parte de Iri? Iri dijo que iban a volver.", "Salieron todos. Ni un ruido. Señor, funcionó."][i])
		for g: Node3D in guardias:
			g.queue_free()
		guardias = []
		sospecha = 0.0
		for a: Aliado in aliados:
			a.desarmado = false
		await llegar(Vector3(2, 0, -150), 6.0, "Salí de las Costillas")
		await hablar([
			["bellum", "¿Ve? Con calma. Podría escribir un manual sobr..."],
			["ferox", "¡LO LOGRAMOS!"],
			["jade", "Ferox."],
			["ferox", "...Perdón."]])
	else:
		for i in 3:
			_abrir(i)
		sonido.sonar(["explosion"], 0.0)
		jugador.sacudir(20.0)
		await hablar([
			["bellum", "¡Corran! ¡Son libres!"],
			["tuk", "¡A ELLOS!"],
			["byte", "Bellum, ¿los armaste?"],
			["bellum", "Se armaron solos, señor. Con los barrotes."]])
		sonido.poner_musica("musica_jefe")
		objetivo = "¡Defendé la revuelta!"
		barriles([Vector3(-10, 0, -146), Vector3(10, 0, -138)])
		var lados := [Vector3(-26, 0.05, -122), Vector3(24, 0.05, -140), Vector3(-26, 0.05, -168), Vector3(20, 0.05, -170), Vector3(2, 0.05, -172)]
		await oleada(["diablillo", "diablillo", "cornudo", "diablillo", "brujo", "diablillo", "diablillo", "gargola", "cornudo", "diablillo", "diablillo", "brujo"], lados, 0.9, 6)
		await hablar([
			["bellum", "Ganamos. ¡Ganamos, señor!"],
			["jade", "Sí. Y se enteró todo el planeta."]])
	objetivo = ""
	jugador.sacudir(24.0)
	sonido.sonar(["explosion"], 0.0, 0.4)
	await esperar(1.0)
	await hablar([
		["ferox", "¿Eso fue un temblor?"],
		["bellum", "Señor... la loma del templo. Está respirando."]])
	hud.fundir()


func _abrir(i: int) -> void:
	mapa.rejas[i].abrir(0.8)
	sonido.sonar(["powerup"], -8.0, 0.6)
	for k in 2:
		var m: Modelo = mapa.presos[i * 2 + k]
		actores[["mon", "tuk", "elite"][i]] = m
		m.set_meta("paso", 5.5)
		var tw := m.create_tween()
		tw.tween_interval(0.6 + k * 0.5)
		for p: Vector3 in [Mapa11.JAULAS[i] + Vector3(0, 0, 4.5), Vector3(-30 if i != 1 else 26, 0, -122 - i * 6)]:
			tw.tween_callback(func(): m.rotation.y = atan2(m.position.x - p.x, m.position.z - p.z))
			tw.tween_property(m, "position", p, 0.8 if p.z > Mapa11.JAULAS[i].z + 4.0 and p.distance_to(Mapa11.JAULAS[i]) < 5.0 else 3.2)
		tw.tween_callback(func(): m.visible = false)


# ============================================================================
# Gólgota
# ============================================================================
func _golgota() -> void:
	var b := Mapa11.BESTIA
	fondo = -4.0
	var e := await cambiar_escena(Escenas11.Despertar.new())
	await mostrar({escena = e, segundos = 7.0, sonido = "explosion", cortes = [[0.0, b + Vector3(-8, 1.0, -68), b + Vector3(0, 6, -30), b + Vector3(-10, 1.4, -72), b + Vector3(0, 13, -30)], [4.2, b + Vector3(62, 18, -50), b + Vector3(0, 12, 0), b + Vector3(56, 24, -60), b + Vector3(0, 14, 0)]]})
	await mostrar({escena = e, segundos = 4.0, titulo = "GÓLGOTA", subtitulo = "La montaña que camina", camara = [b + Vector3(-14, 6, -66), b + Vector3(0, 14, -24), b + Vector3(-10, 5, -60), b + Vector3(0, 15, -24)]})
	await mostrar({escena = e, dialogo = [
		["ferox", "¡Tiene una iglesia encima!"],
		["bellum", "Un templo. Y no está extinguido. Lo corrijo."],
		["jade", "Tres cristales. Si se los rompemos, se cae."],
		["byte", "Se sube por la cola. Ganchos listos. Y no miren para abajo."]]})
	terminar_cine()
	if jugador.clave != "byte" or aliados.size() < 3:
		empezar_con("byte", inicios[3][0])
	jugador.global_position = inicios[3][0]
	jugador.giro = 0.0
	jugador.reset_physics_interpolation()
	apoyo = inicios[3][0]
	_firmes = []
	formar_equipo(["byte", "jade", "bellum", "ferox"])
	for a: Aliado in aliados:
		a.global_position = jugador.global_position + Vector3(0, 0, 1)
		a.reset_physics_interpolation()
	corazones([b + Vector3(12, 12, 8), b + Vector3(-6, 20, 14), b + Vector3(-6, 20, -14)])
	cristales_en([b + Vector3(14.4, 6, 19), b + Vector3(13, 12, -5), b + Vector3(7, 20, -16), b + Vector3(-4, 28, 5)])
	sonido.poner_musica("musica_jefe")
	await trepar([mapa.subida[0], mapa.subida[1]], "Trepá por el costado de la bestia")
	for i in 3:
		Enemigo.crear(self, "diablillo", b + Vector3(12 + i % 2, 12.05, -3 - i * 3), escala)
	await romper([Blanco.crear(self, "cristal", b + Vector3(12.8, 12, -10.5))], "Rompé el cristal del costado")
	await _bramido([["bellum", "¡Uno! ¡Se quejó!"], ["ferox", "¡Me saltó una pulga del tamaño de un perro!"]])
	await trepar([mapa.subida[2]], "Subí al lomo")
	objetivo = "Despejá el lomo"
	await oleada(["diablillo", "diablillo", "cornudo", "diablillo", "gargola"], [b + Vector3(-6, 20.05, -12), b + Vector3(6, 20.05, -14), b + Vector3(-6, 20.05, 0)], 0.8, 5)
	await romper([Blanco.crear(self, "cristal", b + Vector3(0, 20, -15))], "Rompé el cristal de la nuca")
	await _bramido([["jade", "¡Dos! Está caminando más rápido."], ["byte", "¿Para dónde va?"], ["jade", "Derecho a esa ciudad."]])
	await trepar([mapa.subida[3]], "Subí al techo del templo")
	objetivo = "¡El último cristal!"
	for p in [Vector3(-8, 34, -8), Vector3(8, 35, 0)]:
		Enemigo.crear(self, "gargola", b + p, escala).dormido = false
	Enemigo.crear(self, "brujo", b + Vector3(3, 28.05, -5), escala)
	var ultimo := Blanco.crear(self, "cristal", b + Vector3(0, 28, -4.6))
	ultimo.vida = 130.0
	await romper([ultimo], "Rompé el último cristal")
	await hasta(func(): return quedan() == 0)
	objetivo = ""
	jugador.sacudir(30.0)
	sonido.sonar(["explosion"], 2.0, 0.35)


func _bramido(dichas: Array) -> void:
	sonido.sonar(["bestias/malgar_aviso"], 2.0)
	jugador.sacudir(26.0)
	await esperar(1.2)
	for d: Array in dichas:
		radio(d[0], d[1])
		await esperar(2.2)


# ============================================================================
func _intro() -> void:
	var e := await cambiar_escena(Escenas11.Quebrada.new())
	await mostrar({escena = e, segundos = 7.0, camara = [Vector3(4, 22, 76), Vector3(-10, 4, 30), Vector3(-2, 14, 70), Vector3(-12, 4, 40)],
		texto = "La quebrada que llevaba al bosque tenía dos caminos: uno por arriba y otro por abajo. Les tocó uno a cada pareja."})
	await mostrar({escena = e, segundos = 5.0, titulo = "CAPÍTULO 11", subtitulo = "Terreno ajeno", sonido = "oleada", camara = [Vector3(-6, 1.2, 62), Vector3(-10, 6, 58), Vector3(-7, 1.6, 63), Vector3(-13, 8, 59)]})
	terminar_cine()


func _cierre() -> void:
	var b := Mapa11.BESTIA
	var e := await cambiar_escena(Escenas11.Caida.new())
	await mostrar({escena = e, segundos = 7.0, camara = [b + Vector3(66, 26, -10), b + Vector3(0, 14, -20), b + Vector3(58, 18, -20), b + Vector3(0, 8, -40)]})
	e.asentar()
	await mostrar({escena = e, segundos = 5.0, camara = [b + Vector3(8, 21, 10), b + Vector3(0, 18, -30), b + Vector3(4, 22, 6), b + Vector3(0, 24, -70)],
		texto = "Gólgota cayó sobre la muralla de Osario, la capital. Nadie salió a mirar. Adentro había música."})
	await mostrar({escena = e, dialogo = [
		["ferox", "Bueno. Entramos."],
		["jade", "Volteamos una montaña arriba de su ciudad y siguen de fiesta."],
		["bellum", "Señor, los del templo dejaron unos cráneos. Grandes. Con cuernos."],
		["byte", "¿De qué talle?"],
		["bellum", "Único."]]})
	terminar_cine()
