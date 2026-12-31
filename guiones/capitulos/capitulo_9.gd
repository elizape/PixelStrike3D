class_name Capitulo9
extends Historia
## Capítulo 9: Tres años, dos reposeras. La playa, el parque de diversiones y el palacio.

const BOCAS_PARQUE := [Vector3(-15, 0.05, 47), Vector3(5, 0.05, 48), Vector3(-15, 0.05, 23), Vector3(4, 0.05, 28), Vector3(18, 0.05, 50)]
const BOCAS_PLAZA := [Vector3(-14, 0.05, -18), Vector3(20, 0.05, -18), Vector3(-22, 0.05, -34), Vector3(26, 0.05, -34)]
const BOCAS_HALL := [Vector3(2, 0.05, -66), Vector3(-6, 0.05, -70), Vector3(9, 0.05, -70)]
const LLAVE := Vector3(20, 4.65, -96)

var mapa: Mapa9


func _init() -> void:
	numero = 9
	con_escala = 7
	musica = "musica_menu"
	nombre = "Tres años, dos reposeras"
	fondo = -2.2
	tramos = [_playa, _parque, _palacio, _heraldo]
	inicios = [[Mapa9.REPOSERAS + Vector3(2.2, 0, 1), 0.6], [Vector3(2, 0.05, 57.5), 0.0], [Vector3(2, 0.05, -10), 0.0], [Vector3(2, 0.05, -96), 0.0]]


func _escenario() -> Node3D:
	mapa = Mapa9.new()
	return mapa


func _ready() -> void:
	super()
	if tramo > 0:
		mapa.enrojecer()
		mapa.porton.position.y += 3.0
	if tramo > 2:
		mapa.blindada.position.y += 4.2


# ============================================================================
# La playa
# ============================================================================
func _playa() -> void:
	formar_equipo(["byte", "jade"])
	pasear()
	vestir(jugador, "byte_playa")
	vestir(aliados[0], "jade_playa")
	reserva.clear()
	equipo = []                                            # sin relevos: son vacaciones
	cristales_en([Vector3(-24, 0, 66), Vector3(27, 0, 110), Vector3(-28, -0.6, 100), Vector3(26, 0, 92)])
	Gente.Vecino.crear(self, "civil_1", Mapa9.CHURROS + Vector3(2.6, 0, 0), 90, _churrero)
	Gente.Vecino.crear(self, "civil_2", Mapa9.CASTILLO + Vector3(-2.2, 0, 0.6), -90, _arquitecta, 0.75)
	Gente.Vecino.crear(self, "civil_3", Vector3(-14.5, 0.05, 104), 40, func():
		await hablar([["civil_3", "¿Ustedes no son los de la tele? ¿Los del puente?"], ["byte", "Nos confunden mucho."], ["civil_3", "Ah. Porque la chica es igual. Usted no tanto."]]), 1.0, [Vector3(-14.5, 0.05, 104), Vector3(-6, 0.05, 98)])
	await hablar([
		["jade", "Perdiste tres a cero ayer. Hoy te dejo sacar."],
		["byte", "Ayer había viento."],
		["jade", "Había viento para los dos."]])
	hud.avisar("De vacaciones: sin armas", Color("ffd98a"))
	var hacer := {paleta = [Mapa9.CANCHA, "Jugale a Jade un partido de paleta"], churros = [Mapa9.CHURROS, "Comprá churros"], castillo = [Mapa9.CASTILLO, "Ayudá con el castillo de arena"]}
	Interactivo.crear(mundo, Mapa9.CANCHA + Vector3(3.2, 0, 0), "jugar a la paleta", _paleta)
	while hacer.keys().any(func(k): return k not in hechos):
		if estado == JUGANDO and "jugando" not in hechos and "caracoles" not in hechos:
			var faltan := hacer.keys().filter(func(k): return k not in hechos)
			objetivo = hacer[faltan[0]][1]
			marca = hacer[faltan[0]][0] + (Vector3(3.2, 0, 0) if faltan[0] == "paleta" else Vector3.ZERO)
		await cuadro
	await usar_todos([[Mapa9.REPOSERAS, "sentarte un rato", func(): pass]], "Volvé a tu reposera")
	await _llamado()
	await llegar(Mapa9.PORTON + Vector3(0, 0, -2), 2.6, "Corré al muelle")


func _churrero() -> void:
	if "churros" in hechos:
		await hablar([["civil_1", "¿Otra docena? Mire que después no se puede agachar."]])
		return
	await hablar([
		["civil_1", "¡Churros! ¡Calentitos! ¡Con dulce de leche, con crema y con arena!"],
		["byte", "¿Con arena?"],
		["civil_1", "Esos no los cobro."],
		["byte", "Media docena. De los que se cobran."]])
	hechos["churros"] = true
	jugador.vida = jugador.vida_max
	hud.avisar("Tenés churros", Color("ffb02e"))


func _arquitecta() -> void:
	if "castillo" in hechos:
		await hablar([["civil_2", "Es la nave nodriza. Pero la buena."]])
		return
	if "caracoles" in hechos:
		await hablar([["civil_2", "Faltan caracoles. Así no aguanta una invasión."]])
		return
	await hablar([
		["civil_2", "Es un fuerte. Necesito tres caracoles para las torres. ¿Tenés experiencia en defensa?"],
		["byte", "Algo."],
		["civil_2", "No parece."]])
	hechos["caracoles"] = true
	await usar_todos(Mapa9.CARACOLES.map(func(p): return para_juntar(p, "juntar el caracol", Color("ffd8e8"), func():
		var n: int = hechos.get("torres", 0) + 1
		hechos["torres"] = n)), "Juntá tres caracoles para el castillo")
	objetivo = "Llevale los caracoles"
	marca = Mapa9.CASTILLO
	await hasta(func(): return jugador.global_position.distance_to(Mapa9.CASTILLO) < 3.6)
	for i in 4:
		mapa.castillo[i].visible = true
		sonido.sonar(["clic"], -4.0, 0.8 + i * 0.2)
		await esperar(0.3)
	await hablar([
		["civil_2", "Ahora sí. Que vengan."],
		["byte", "Ojalá que no."]])
	hechos.erase("caracoles")
	hechos["castillo"] = true


## Paleta: hay que estar parado donde va a caer la pelota.
func _paleta() -> void:
	hechos["jugando"] = true
	var jade: Aliado = aliados[0]
	var c := Mapa9.CANCHA
	jade.puesto = c + Vector3(0, 0, -5.4)
	marca = null
	objetivo = "Paleta: parate donde va a caer la pelota"
	await llegar(c + Vector3(0, 0, 3), 2.0)
	var pelota := pieza(c + Vector3.UP * 1.4, Color("ffe84a"), 0.14)
	var puntos := 0
	var fallas_ := 0
	while puntos < 5 and fallas_ < 3:
		objetivo = "Paleta: devolvé cinco pelotas (%d/5)" % puntos
		var cae := c + Vector3(randf_range(-3.8, 3.8), 0, randf_range(1.0, 5.5))
		var vuelo := 1.5 - puntos * 0.08
		var aro := Peligro.circulo(self, cae, 1.5, vuelo, 0.0, 0.0, Color("ffe84a"))
		aro.al_caer = func(): pass
		marca = cae
		var de := jade.global_position + Vector3.UP * 1.4
		sonido.sonar(["impacto_2"], -6.0, 1.7)
		var t0 := reloj
		while reloj - t0 < vuelo:
			var k := (reloj - t0) / vuelo
			pelota.position = de.lerp(cae + Vector3.UP * 0.9, k) + Vector3.UP * sin(k * PI) * 3.0
			await cuadro
		var bien := jugador.global_position.distance_to(cae) < 1.9
		if not bien:
			fallas_ += 1
			hud.avisar("¡Se te fue!", Color("ff6a5a"))
			sonido.sonar(["esquive"], -8.0, 0.6)
			await esperar(0.6)
			continue
		puntos += 1
		hud.avisar("¡Buena!", Color("8cff96"))
		sonido.sonar(["impacto_2"], -6.0, 1.4)
		t0 = reloj
		de = pelota.position
		while reloj - t0 < 0.9:
			var k := (reloj - t0) / 0.9
			pelota.position = de.lerp(jade.global_position + Vector3.UP * 1.4, k) + Vector3.UP * sin(k * PI) * 2.0
			await cuadro
	pelota.queue_free()
	marca = null
	mirarse(jade)
	if puntos >= 5:
		await hablar([["jade", "Está bien. Uno a tres."], ["byte", "Hoy el viento estuvo de mi lado."]])
	else:
		await hablar([["jade", "Cuatro a cero."], ["byte", "Se levantó viento."]])
	jade.puesto = null
	hechos.erase("jugando")
	hechos["paleta"] = true


func _llamado() -> void:
	objetivo = ""
	var e := await cambiar_escena(Escenas9.Playa.new())
	await mostrar({escena = e, segundos = 5.0, camara = [Vector3(-3.5, 2.2, 88), Vector3(-10, 1.0, 93), Vector3(-5, 1.6, 90), Vector3(-10.4, 1.0, 93)]})
	await mostrar({escena = e, dialogo = [
		["byte", "Tres años sin que explote nada."],
		["jade", "No lo digas."],
		["byte", "Lo digo nomás."]]})
	await mostrar({escena = e, segundos = 5.0, camara = [Vector3(-9.0, 1.3, 91.2), Vector3(-10.8, 1.1, 92), Vector3(-9.8, 1.2, 91.5), Vector3(-10.8, 1.1, 92)],
		texto = "El transmisor viejo, el del puente, seguía encendido. Byte lo llevaba colgado de recuerdo."})
	await mostrar({escena = e, dialogo = [
		["voz", "Uno... dos... tres... cuatro..."],
		["voz", "...cinco."],
		["byte", "¿Escuchaste?"],
		["jade", "Estática. Tres años que te digo que le saques la pila."],
		["byte", "Alguien estaba contando."]]})
	sonido.poner_musica("")
	if not _saltando:
		e.rojo()
	await mostrar({escena = e, segundos = 4.5, sonido = "explosion", camara = [Vector3(-10, 1.9, 98), Vector3(-6, 6, 60), Vector3(-10, 1.7, 97), Vector3(0, 12, 20)]})
	await mostrar({escena = e, dialogo = [
		["jade", "Byte. El cielo."],
		["brandt", "Hunter. Jade. Contesten."],
		["byte", "Comandante. Usted nunca llama en vacaciones."],
		["brandt", "Se terminaron las vacaciones. Vengan al Palacio. Traigan lo que tengan."],
		["jade", "Tenemos dos paletas y media docena de churros."],
		["brandt", "...Traigan los churros también."]]})
	terminar_cine()
	mapa.enrojecer()
	sonido.poner_musica("musica_ciudad")
	pasear(false)
	vestir(jugador, "byte")
	for a: Aliado in aliados:
		vestir(a, "jade")
	mapa.porton.abrir()
	hud.avisar("Las armas estaban abajo de la toalla", Color("ffd98a"))
	for i in 5:
		Peligro.meteoro(self, jugador.global_position + Vector3(-7 + i * 3.5, 0, -8 - (i % 2) * 4))
		await esperar(0.3)


# ============================================================================
# El parque de diversiones
# ============================================================================
func _parque() -> void:
	formar_equipo(["byte", "jade"])
	corazones([Vector3(-17, 0, 52), Vector3(24, 0, 47), Vector3(-14.5, 3, 32.5), Vector3(24, 0, 13)])
	cristales_en([Vector3(25.5, 0, 57), Vector3(-18, 0, 42), Vector3(-11.5, 3, 33), Vector3(10, 0, 24), Vector3(-18, 0, 12), Vector3(26, 0, 36)])
	barriles([Vector3(0, 0, 47), Vector3(-15, 0, 36.5), Vector3(20, 0, 16)])
	sonido.poner_musica("musica_ciudad")
	await hablar([
		["jade", "Eso no son Raptors."],
		["byte", "Tienen cuernos. Y cola. ¿Eso es un tridente?"],
		["jade", "Sacame una duda: ¿a quién hicimos enojar ahora?"]])
	objetivo = "Los Diablillos atacan de a cinco: juntalos y tirá"
	await oleada(["diablillo", "diablillo", "diablillo", "diablillo", "diablillo"], BOCAS_PARQUE, 0.4, 5)
	objetivo = ""
	await hablar([
		["byte", "El muelle está partido. No hay manera de cruzar."],
		["jade", "Por abajo, no. La vuelta al mundo pasa por arriba del agujero."],
		["byte", "Está apagada."],
		["jade", "Le faltan dos fusibles. Uno en la taquilla. El otro... mirá qué suerte, en la casa del terror."]])
	var sigue := [true]
	_molestar(sigue)
	await usar_todos([para_juntar(Mapa9.FUSIBLES[1], "agarrar el fusible", Color("ff9a2e")), para_juntar(Mapa9.FUSIBLES[0], "agarrar el fusible", Color("ff9a2e"), _susto)], "Buscá los dos fusibles")
	sigue[0] = false
	await hasta(func(): return "susto" in hechos and estado == JUGANDO)
	await usar_todos([[Vector3(5.2, 0.05, 13), "poner los fusibles", func(): sonido.sonar(["powerup"], -4.0, 0.7)]], "Llevá los fusibles a la vuelta al mundo")
	await _vuelta()


## Mientras busca los fusibles aparecen de a tandas chicas.
func _molestar(sigue: Array) -> void:
	await esperar(6.0)
	while sigue[0]:
		if quedan() == 0 and jugador.global_position.x < 7.0:
			for i in 3:
				lanzar("diablillo", BOCAS_PARQUE.pick_random())
				await esperar(0.4)
		await esperar(9.0)


## Los muñecos de la casa del terror. Se apagan las luces de a una. Dos no eran muñecos.
func _susto() -> void:
	mapa.puerta_terror.visible = true
	mapa.puerta_terror.position.y = 0.0
	sonido.sonar(["impacto_1"], 0.0, 0.4)
	await esperar(0.3)
	radio("voz", "...cuatro... cinco...")
	for l: OmniLight3D in mapa.luces_terror:
		l.visible = false
		sonido.sonar(["clic"], -2.0, 0.4)
		await esperar(0.7)
	jugador.linterna.visible = true
	for i in 6:                                            # pasos que paran cuando uno para
		await esperar(0.5)
		if jugador.velocity.length() > 1.0:
			sonido.sonar(["impacto_1"], -14.0, 0.5)
	await hablar([
		["byte", "Jade. ¿Cuántos muñecos había en la entrada?"],
		["jade", "Seis."],
		["byte", "Quedan tres."]])
	for i in [2, 3, 5]:
		var m: Modelo = mapa.munecos[i]
		Enemigo.crear(self, "diablillo", m.global_position + Vector3.UP * 0.05, escala)
		m.queue_free()
	mapa.munecos = [mapa.munecos[0], mapa.munecos[1], mapa.munecos[4]]
	sonido.sonar(["bestias/diablillo_aviso"], 0.0)
	await hasta(func(): return quedan() == 0)
	for l: OmniLight3D in mapa.luces_terror:
		l.visible = true
	jugador.linterna.visible = false
	mapa.puerta_terror.abrir()
	await hablar([
		["jade", "Tres años sin que explote nada, dijo."],
		["byte", "Para, que me volvió el alma. Listo. Vamos."]])
	hechos["susto"] = true


## La vuelta al mundo lleva por arriba del agujero, con los Diablillos trepando por los fierros.
func _vuelta() -> void:
	mapa.girando = 0.0
	mapa._poner_cabinas()
	await llegar(Mapa9.RUEDA * Vector3(1, 0, 1) + Vector3(0, 0.05, 9.6), 2.2, "Subite a la cabina")
	objetivo = "Que no los bajen de la rueda"
	for a: Aliado in aliados:
		a.quieto = true
	var hasta_giro := deg_to_rad(276)
	var t_tropa := 1.5
	var salieron := 0
	radio("jade", "No mires abajo.")
	while mapa.girando < hasta_giro:
		mapa.girar(get_physics_process_delta_time() * 0.27)
		var p := mapa.cabina(0)
		jugador.global_position = Vector3(clampf(jugador.global_position.x, p.x - 1.2, p.x + 1.2), p.y, clampf(jugador.global_position.z, p.z - 0.8, p.z + 0.8))
		jugador.velocity.y = 0.0
		for a: Aliado in aliados:
			a.global_position = p + Vector3(0.9, 0, 0.6)
			a._pelear(get_physics_process_delta_time())
		t_tropa -= get_physics_process_delta_time()
		if t_tropa <= 0.0 and salieron < 5:
			t_tropa = 3.2
			salieron += 1
			var e := Enemigo.crear(self, "gargola", Mapa9.RUEDA + Vector3([-14, 16][salieron % 2], 4 + salieron, -6), escala)
			e.dormido = false
			if salieron == 1:
				radio("byte", "¡Ahora vuelan!")
		await cuadro
	for a: Aliado in aliados:
		a.quieto = false
	jugador.global_position = Vector3(2, 0.1, -8.5)
	jugador.reset_physics_interpolation()
	for e: Enemigo in enemigos():
		e.recibir_danio(999.0)
	await hablar([["byte", "¿Podemos volver a subir después?"], ["jade", "Cuando termine la invasión te compro la ficha."]])


# ============================================================================
# El palacio
# ============================================================================
func _palacio() -> void:
	formar_equipo(["byte", "jade"])
	corazones([Vector3(-22, 0, -56), Vector3(26, 0, -56), Vector3(-17, 4.6, -96), Vector3(-17, 0, -95), Vector3(20, 0, -66)])
	cristales_en([Vector3(-17, 0, -8), Vector3(25, 0, -27), Vector3(-24, 0, -33), Vector3(28.5, 0, -59), Vector3(-17, 4.6, -68), Vector3(22, 4.6, -68), Vector3(21, 0, -97)])
	var cadetes: Array = []
	for d in [["bellum", Vector3(-1, 0.05, -58.5)], ["ferox", Vector3(5, 0.05, -58.5)]]:
		var a := Aliado.crear(self, d[0], d[1])
		a.puesto = d[1]
		cadetes.append(a)
	apostar([["cornudo", Vector3(-4, 0.05, -38)]])
	await llegar(Vector3(2, 0, -26), 6.0, "Llegá al Palacio de Gobierno")
	radio("jade", "Ese embiste derecho. ¡Hacelo chocar contra algo!")
	objetivo = "Ayudá a los que defienden la entrada"
	marca = null
	await oleada(["diablillo", "diablillo", "diablillo", "cornudo", "diablillo", "diablillo"], BOCAS_PLAZA, 1.3, 5)
	objetivo = ""
	await llegar(Vector3(2, 0, -53), 6.0, "Hablá con los cadetes")
	for a: Aliado in cadetes:
		mirarse(a)
	await hablar([
		["bellum", "¡Alto! Contraseña."],
		["byte", "Somos nosotros los que te acabamos de salvar."],
		["bellum", "Esa no es la contraseña. ...Cadete Bellum, señor. Según el manual, tenía que preguntar."],
		["ferox", "¡Son ELLOS! ¡Los del puente! Ferox, cadete. ¿Es verdad que robaron una nave? ¿Es verdad lo de la capa?"],
		["jade", "Después firmamos lo que quieras. ¿Brandt?"],
		["bellum", "Adentro, con el presidente. Esta puerta es blindada: aguanta cuarenta minutos. Lo calculé yo."]])
	mapa.blindada.abrir()
	for a: Aliado in cadetes:
		a.puesto = null
	formar_equipo(["byte", "jade", "bellum", "ferox"])
	await llegar(Vector3(2, 0, -74), 5.0, "Entrá al palacio")
	mapa.blindada.create_tween().tween_property(mapa.blindada, "position:y", 0.0, 1.0)
	sonido.sonar(["explosion"], -10.0, 0.6)
	await hablar([
		["bellum", "Cerrada. Cuarenta minutos, reloj en mano."],
		["ferox", "¿Cuarenta minutos sentados? Escuchalos ahí afuera. Son cinco. Los corro yo."],
		["jade", "Ferox. No toques esa palanca."],
		["ferox", "¿Cuál? ¿Esta?"]])
	mapa.blindada.abrir(0.6)
	sonido.sonar(["oleada"], -2.0, 0.9)
	jugador.sacudir(20.0)
	await hablar([["ferox", "...No eran cinco."]])
	objetivo = "Aguantá en el hall"
	await oleada(["diablillo", "diablillo", "diablillo", "diablillo", "cornudo", "diablillo", "diablillo", "diablillo", "gargola", "cornudo", "diablillo"], BOCAS_HALL, 0.9, 6)
	objetivo = ""
	await hablar([
		["bellum", "Cuarenta minutos. Aguantó cuarenta SEGUNDOS."],
		["ferox", "Salieron ganando ustedes: practicaron."],
		["byte", "Bueno. Ahora hacemos las cosas de a una. Con F les doy una orden y la cumplen. La que les doy. No otra."]])
	hud.avisar("F: dar una orden cerca del lugar marcado    TAB: pasar a otro", Color("ffd98a"))
	await mandar([
		{lugar = Vector3(2, 0.05, -65), quien = "bellum", texto = "cubrí la entrada rota", queda = true, hacer = func(): radio("bellum", "Posición tomada. Página doce.")},
		{lugar = LLAVE, quien = "ferox", texto = "traé la llave del salón", radio = 13.0, tarda = 1.2, hacer = func():
			sonido.sonar(["powerup"], -4.0)
			radio("ferox", "¡La tengo! Rompí un jarrón. Era feo.")}], "Dales una orden a los cadetes")
	await usar_todos([[Vector3(2, 0.05, -98.5), "abrir el salón", func(): mapa.salon.abrir()]], "Abrí la puerta del salón")
	for a: Aliado in aliados:
		a.puesto = null
	await esperar(1.0)


# ============================================================================
# Skarn
# ============================================================================
func _heraldo() -> void:
	formar_equipo(["byte", "jade", "bellum", "ferox"])
	mapa.salon.position.y = 4.2
	corazones([Vector3(-19, 0, -104), Vector3(23, 0, -104), Vector3(-19, 0, -143), Vector3(23, 0, -143)])
	var klein := _parado("klein", Vector3(3.4, 0.65, -143.6), 180)
	var brandt := _parado("brandt", Vector3(0.8, 0.05, -138), 180)
	await llegar(Vector3(2, 0, -110), 5.0, "Entrá al salón")
	objetivo = ""
	if muertes == 0:
		mirarse(brandt)
		await hablar([
			["brandt", "Llegaron. Trajeron a los pibes."],
			["jade", "Los pibes nos trajeron a nosotros. A los empujones."],
			["klein", "¿Estos son los refuerzos? ¿Dos veraneantes y dos adolescentes?"],
			["brandt", "Estos son, señor presidente. Póngase atrás mío y no diga eslóganes."]])
		sonido.poner_musica("")
		for i in 3:
			jugador.sacudir(10.0)
			sonido.sonar(["explosion"], -8.0, 0.4)
			await esperar(0.9)
	Efectos.portal(mundo, Mapa9.SALON, jugador.global_position, Color("ff5a3a"), 1.6)
	sonido.sonar(["especial"], -4.0, 0.4)
	await esperar(1.6)
	var skarn := Jefe.aparecer(self, "skarn", "SKARN, EL HERALDO", Mapa9.SALON)
	skarn.refuerzos = [Vector3(-14, 0.05, -112), Vector3(18, 0.05, -112), Vector3(-14, 0.05, -134), Vector3(18, 0.05, -134)]
	await pelear(skarn, [
		["skarn", "Waldo Klein, de Kriegland. «El hombre más poderoso del mundo.»"],
		["klein", "¡Eso era un eslogan!"],
		["skarn", "Lo dijo cuarenta veces en un día. Nadie miente cuarenta veces."],
		["byte", "Se nota que no conocés políticos."],
		["skarn", "Tengo muchos en la lista. Se los presento."]] if muertes == 0 else [["skarn", "Sigo donde dejé. Tengo buena letra."]], [
		[0.55, [
			["skarn", "Un planeta por renglón. Todos tenían a alguien que decía «sobre mi cadáver»."],
			["bellum", "¡Sobre mi...!"],
			["jade", "Bellum. No."]]],
		[0.25, [
			["skarn", "Ya está. No vine a ganar. Vine a hacer tiempo."],
			["brandt", "¡El portal! ¡Hunter, atrás!"]]]])
	klein.queue_free()
	brandt.queue_free()


func _parado(quien: String, lugar: Vector3, giro: float) -> Modelo:
	var m := Modelo.new(quien)
	m.position = lugar
	m.rotation.y = deg_to_rad(giro)
	mundo.add_child(m)
	m.poner_postura("firme")
	actores[quien] = m
	return m


# ============================================================================
func _intro() -> void:
	var e := await cambiar_escena(Escenas9.Playa.new())
	await mostrar({escena = e, segundos = 7.5, camara = [Vector3(26, 11, 120), Vector3(-6, 3, 84), Vector3(14, 6, 112), Vector3(-10, 2, 88)],
		texto = "Tres años. Kratos ya es una estatua que usan las palomas. En Kriegland se habla del clima, del precio del pan y del presidente, que está en todos los afiches."})
	await mostrar({escena = e, segundos = 5.0, camara = [Vector3(-4, 3.4, 60), Vector3(-6, 3.2, 60.4), Vector3(-6, 3.4, 65), Vector3(-6, 3.0, 60.4)],
		texto = "«Waldo Klein. El hombre más poderoso del mundo.» Lo pasaban cuarenta veces por día."})
	await mostrar({escena = e, segundos = 5.0, titulo = "PARTE 3", subtitulo = "Capítulo 9: Tres años, dos reposeras", camara = [Vector3(-4, 1.7, 90), Vector3(-10.4, 0.9, 93.1), Vector3(-5.4, 1.5, 90.6), Vector3(-10.4, 0.9, 93.1)]})
	terminar_cine()


func _cierre() -> void:
	sonido.poner_musica("misterio")
	mundo.visible = false
	var e := await cambiar_escena(Escenas9.Portal.new())
	await mostrar({escena = e, segundos = 4.5, sonido = "especial", camara = [Vector3(11, 4, -112), Vector3(2, 3, -128), Vector3(7, 2.6, -115), Vector3(2, 3, -129)]})
	await mostrar({escena = e, dialogo = [
		["skarn", "El presidente viene conmigo. Mañana come el volcán."],
		["klein", "¡Suéltenme! ¡El traje es italiano!"]]})
	e.agarrarse()
	await mostrar({escena = e, segundos = 3.4, sonido = "explosion", camara = [Vector3(-4, 2.0, -119), Vector3(1.6, 2.2, -128), Vector3(-2.4, 1.8, -121.5), Vector3(1.6, 2.2, -128)]})
	await mostrar({escena = e, dialogo = [
		["brandt", "Hunter. Jade. Uno, dos. Cuiden a los pibes."],
		["byte", "¡Comandante, suelte el portal!"],
		["brandt", "Nadie vuelve solo. Tampoco se va solo."]]})
	e.cerrar()
	await mostrar({escena = e, segundos = 3.6, sonido = "especial", camara = [Vector3(2, 2.2, -112), Vector3(2, 2.4, -128), Vector3(2, 2.0, -110), Vector3(2, 1.8, -128)]})
	await mostrar({escena = e, dialogo = [
		["ferox", "Yo abrí la puerta."],
		["jade", "Sí."],
		["ferox", "¿No me va a decir que no es mi culpa?"],
		["jade", "No. Te voy a decir que vengas con nosotros."],
		["bellum", "El portal dejó un rastro. Hay una ruta. Haría falta una nave que ya haya cruzado una."],
		["byte", "Hay una sola. Está en un museo."]]})
	await mostrar({escena = e, segundos = 5.0, camara = [Vector3(3.6, 0.8, -123.4), Vector3(2, 0.1, -126), Vector3(2.8, 0.6, -124.6), Vector3(2, 0.1, -126)],
		texto = "En el piso, donde había estado Brandt, quedó un papel de caramelo de miel."})
	terminar_cine()
