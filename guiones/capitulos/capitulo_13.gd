class_name Capitulo13
extends Historia
## Capítulo 13: La Gran Boca. La cadena, la caída, Pipo, la chimenea y Skarn por segunda vez.

const NOMBRES := ["Byte Hunter.", "Jade.", "Bellum.", "Ferox.", "Arno Brandt.", "Waldo Klein."]

var mapa: Mapa13
var _cuelga := false
var _calor := [0, 0, 0]                 # 0 nada, 1 avisa, 2 quema
var _cam := Camera3D.new()


func _init() -> void:
	numero = 13
	con_escala = 9
	musica = "musica_ciudad"
	nombre = "La Gran Boca"
	fondo = -40.0
	tramos = [_cadena, _pipo, _chimenea, _skarn]
	inicios = [[Vector3(0, 40.05, -30), PI], [Vector3(0, 40.05, -30), PI], [Mapa13.CHIMENEA + Vector3(0, 0.05, 4), 0.0], [Mapa13.BORDE + Vector3(0, 0.05, 28), 0.0]]


func _escenario() -> Node3D:
	mapa = Mapa13.new()
	return mapa


# ============================================================================
# La cadena
# ============================================================================
func _cadena() -> void:
	sonido.poner_musica("")
	jugador.set_physics_process(false)
	jugador.modelo.visible = false
	jugador.desarmado = true
	var g := mapa.grupo()
	var e: Escenas13.Boca = await cambiar_escena(Escenas13.Boca.new())
	await mostrar({escena = e, segundos = 5.0, camara = [g + Vector3(10, 14, 22), g, g + Vector3(6, 4, 14), g]})
	await mostrar({escena = e, dialogo = [
		["skarn", "Byte Hunter. Jade. Bellum. Ferox. Arno Brandt. Waldo Klein."],
		["klein", "¿Por qué voy último? Protocolo dice que voy primero."],
		["jade", "Presidente. Cállese."],
		["skarn", "Un nombre, un eslabón. Cuando se acaben los nombres, se acaba la cadena."],
		["bellum", "El humo quema. Si nos hamacamos todos para el mismo lado, lo esquivamos."],
		["byte", "Todos juntos. Conmigo."]]})
	terminar_cine()
	hud.avisar("A y D: hamacarse para esquivar el humo", Color("ffd98a"))
	mundo.add_child(_cam)
	_cam.fov = 58
	_cuelga = true
	for i in 6:
		radio("skarn", "«%s»" % NOMBRES[i])
		sonido.sonar(["impacto_2"], 0.0, 0.5)
		jugador.sacudir(8.0)
		objetivo = "Hamacate: que no los alcance el humo (%d/6)" % (i + 1)
		var fin := mapa.largo + 3.0
		for vuelta in 2:
			var carriles := [0, 1, 2]
			carriles.shuffle()
			var malos := carriles.slice(0, 1 if i < 2 else 2)
			if i == 0:
				malos = [1]
			for estado_: int in [1, 2, 0]:
				for c: int in malos:
					_calor[c] = estado_
					mapa.columna(c, estado_)
				if estado_ == 2:
					sonido.sonar(["fuego_1"], -8.0, 0.5)
				await _colgar([0.5, 1.9 - i * 0.08, 1.5][estado_], fin)
	_cuelga = false
	await _se_corta()


## Un rato colgados: hamacarse, bajar y quemarse si el humo los alcanza.
func _colgar(segundos: float, largo: float) -> void:
	var hasta_ := reloj + segundos
	while reloj < hasta_:
		await cuadro
		var dt := get_physics_process_delta_time()
		var m := jugador._mando()
		mapa.largo = move_toward(mapa.largo, largo, dt * 6.0)
		mapa.hamacar(m.mover.x, dt)
		mapa.acomodar()
		for q: Modelo in mapa.gente.values():
			q.animar(dt, 0.0, 6.0)
			q.piezas.pierna_d.rotation.x = 0.12 - mapa.giro_vel * 1.4
			q.piezas.pierna_i.rotation.x = -0.1 - mapa.giro_vel * 1.4
		var g := mapa.grupo()
		jugador.global_position = g
		var meta := Vector3(g.x * 0.35, g.y + 5.0, 25.0)
		_cam.global_position = _cam.global_position.lerp(meta, 1.0 if not _cam.current else 0.1)
		_cam.look_at(Vector3(g.x * 0.5, g.y - 0.5, 0))
		_cam.current = true
		jugador.modelo.visible = false
		jugador.vida = minf(jugador.vida_max, jugador.vida + dt * 1.5)
		for c in 3:
			if _calor[c] == 2 and absf(g.x - Mapa13.CARRILES[c]) < 2.9 and jugador.espera_esquive <= 0.0:
				jugador.espera_esquive = 0.8
				jugador.recibir_danio(12.0, g + Vector3.FORWARD)
				for q: Modelo in mapa.gente.values():
					q.destello()
		jugador.espera_esquive = maxf(0.0, jugador.espera_esquive - dt)


func mando_bot(_prueba: Object, m: Dictionary) -> bool:
	if not _cuelga:
		return false
	var x := mapa.grupo().x
	var mejor := 0.0
	var costo := 99.0
	for c in 3:
		if _calor[c] == 0 and absf(Mapa13.CARRILES[c] - x) < costo:
			costo = absf(Mapa13.CARRILES[c] - x)
			mejor = Mapa13.CARRILES[c]
	var falta := asin(clampf(mejor / (mapa.largo + 3.0), -0.6, 0.6)) - mapa.angulo
	m.mover = Vector2(clampf(falta * 6.0 - mapa.giro_vel * 3.0 + 2.0 * sin(mapa.angulo), -1.0, 1.0), 0)
	return true


func _se_corta() -> void:
	objetivo = ""
	for c in 3:
		_calor[c] = 0
		mapa.columna(c, 0)
	var e: Escenas13.Boca = await cambiar_escena(Escenas13.Boca.new())
	var g := mapa.grupo()
	await mostrar({escena = e, segundos = 3.5, camara = [Vector3(5, 51, 8), Vector3(0, 49.4, 0), Vector3(4, 50, 6), Vector3(0, 49.4, 0)]})
	await mostrar({escena = e, dialogo = [
		["ferox", "Se trabó."],
		["bellum", "Se trabó el mecanismo. ¡Se trabó!"],
		["klein", "Nunca pensé que diría esto: viva la falta de mantenimiento."],
		["skarn", "Tres mil años y siempre la misma rueda."]]})
	e.patear()
	await mostrar({escena = e, segundos = 2.6, cortes = [[0.0, Mapa13.BALCON + Vector3(4, 1.2, 4.6), Mapa13.BALCON + Vector3(0, 1.4, 1), Mapa13.BALCON + Vector3(3.4, 1.2, 4.2), Mapa13.BALCON + Vector3(0, 1.4, 1)], [0.9, g + Vector3(7, 4, 12), g + Vector3(0, 1, 0), g + Vector3(6, 1, 11), g + Vector3(0, -3, 0)]]})
	await mostrar({escena = e, dialogo = [
		["jade", "¡La cadena se está abriendo!"],
		["bellum", "Comandante, ¿qué hace? ¡Eso está al rojo!"],
		["brandt", "Uno."],
		["brandt", "Dos. Tres..."],
		["ferox", "Le salen ampollas. Comandante, suéltela, por favor."],
		["brandt", "Cuatro."],
		["byte", "El transmisor. Sigue prendido."],
		["byte", "...si me escuchás: somos seis, estamos colgados y abajo hay lava."],
		["byte", "No tengo plan. Traé algo grande."],
		["jade", "Byte. Esas palabras."],
		["byte", "Ya sé. Ya las escuchamos."],
		["brandt", "Cin..."]]})
	sonido.sonar(["impacto_1"], 4.0, 0.4)
	e.cae = 0.0
	g = mapa.grupo()
	await mostrar({escena = e, segundos = 3.0, camara = [g + Vector3(5, -3, 11), g + Vector3(0, 1, 0), g + Vector3(4, 1, 9), g + Vector3(0, -4, 0)]})
	await get_tree().process_frame


# ============================================================================
# Pipo
# ============================================================================
func _pipo() -> void:
	var e: Escenas13.Pipo = await cambiar_escena(Escenas13.Pipo.new())
	var a: Vector3 = mapa.espiral[3]
	await mostrar({escena = e, segundos = 3.4, sonido = "zyrak", cortes = [[0.0, Vector3(-6, 16, 16), Vector3(-26, 28, -6), Vector3(-2, 16, 14), Vector3(-6, 30, 16)], [1.1, a * Vector3(0.45, 1, 0.45) + Vector3.UP * 6.0, a + Vector3.UP * 3.0, a * Vector3(0.6, 1, 0.6) + Vector3.UP * 4.0, a + Vector3.UP * 2.0]]})
	await mostrar({escena = e, dialogo = [
		["iri", "¡Caras planas! Les dije que yo los iba a encontrar."],
		["jade", "¿ESO es Pipo?"],
		["iri", "Come bien."],
		["byte", "Iri, ¿cómo nos escuchaste?"],
		["iri", "La radio que me arregló Jade. Sonó hace once días. Me tomé la primera nave. Bueno, la única."],
		["bellum", "¿Hace once días? La transmisión fue recién."],
		["brandt", "Después lo discuten. La lava está subiendo."]]})
	terminar_cine()
	for m: Modelo in mapa.gente.values():
		m.visible = false
	if jugador.clave != "byte" or not jugador.is_physics_processing():
		empezar_con("byte", mapa.espiral[2] + Vector3.UP)
	jugador.desarmado = false
	sonido.poner_musica("musica_jefe")
	var p := Montura.crear(self, mapa.espiral.slice(3))
	for q in ["jade", "bellum", "ferox", "brandt", "klein"]:
		p.subir(q)
	p.velocidad = 14.0
	_poner_estorbos(p)
	jugador.subir_a(p)
	jugador.reset_physics_interpolation()
	var d := p.rumbo(1.0)
	jugador.giro = atan2(-d.x, -d.z)
	hud.avisar("A y D: esquivar. Espacio: saltar", Color("ffd98a"))
	objetivo = "¡Arriba! La lava viene subiendo"
	subir_lava(mapa.lava_boca, 1.0, 47.0)
	var dichos := [[60.0, "klein", "¡Me estoy despeinando!"], [130.0, "iri", "¡Pipo, doblá! ¡Siempre dobla tarde!"], [230.0, "ferox", "¡Quiero uno! ¡Quiero un Pipo!"], [330.0, "jade", "¡Ya se ve el borde!"], [430.0, "brandt", "Seis. Con la chica, siete. Bien."]]
	var t_cae := 2.0
	var t_tropa := 5.0
	while not p.termino():
		await cuadro
		var dt := get_physics_process_delta_time()
		t_cae -= dt
		t_tropa -= dt
		if dichos and p.avance > dichos[0][0]:
			radio(dichos[0][1], dichos[0][2])
			dichos.pop_front()
		if t_cae <= 0.0:
			t_cae = 2.4
			Peligro.meteoro(self, p.punto(p.avance + 22.0, randf_range(-3.0, 3.0)), 2.2, 1.35, 10.0)
		if t_tropa <= 0.0 and quedan() < 4 and p.avance < p.curva.get_baked_length() - 60.0:
			t_tropa = 3.4
			for i in 2:
				Enemigo.crear(self, "diablillo", p.punto(p.avance + 42.0, -2.0 + i * 4.0, 0.3), escala)
		for en: Enemigo in enemigos():
			if en.global_position.distance_to(jugador.global_position) > 60.0:
				en.recibir_danio(999.0)
	marea = {}
	objetivo = ""
	for en: Enemigo in enemigos():
		en.recibir_danio(999.0)
	jugador.bajar()
	p.queue_free()


func _poner_estorbos(p: Montura) -> void:
	var largo := p.curva.get_baked_length()
	var azar := RandomNumberGenerator.new()
	azar.seed = 13
	var s := 34.0
	var i := 0
	while s < largo - 12.0:
		var bajo := i % 3 == 2                                 # cada tres, uno que cruza todo y se salta
		var x := 0.0 if bajo else azar.randf_range(-2.8, 2.8)
		var medio := 5.0 if bajo else 1.5
		p.estorbos.append([s, x, 1.1 if bajo else 4.0, medio])
		var d := p.rumbo(s)
		var nudo := Node3D.new()
		mundo.add_child(nudo)
		nudo.look_at_from_position(p.punto(s, x), p.punto(s, x) + d)
		for k in 7 if bajo else 3:
			var m := MeshInstance3D.new()
			m.mesh = BoxMesh.new()
			m.mesh.size = Vector3(1.5, 0.9, 0.9) if bajo else Vector3(2.8 - k * 0.6, 1.5, 2.2 - k * 0.4)
			m.material_override = mapa.hueso if bajo else mapa.ladrillo
			m.position = Vector3(-4.2 + k * 1.4, 0.45 + 0.1 * (k % 2), 0) if bajo else Vector3(0.1 * k, 0.7 + k * 1.3, 0)
			m.rotation.y = 0.1 * k
			nudo.add_child(m)
		s += azar.randf_range(15.0, 21.0)
		i += 1


# ============================================================================
# La chimenea
# ============================================================================
func _chimenea() -> void:
	var c := Mapa13.CHIMENEA
	hud.fundir()
	empezar_con("byte", inicios[2][0])
	apoyo = inicios[2][0]
	formar_equipo(["byte", "jade", "bellum", "ferox"])
	corazones([c + Vector3(-8, 7, -7), c + Vector3(8, 24.0 - 9.0, 0), c + Vector3(-8, 24, 0)])
	cristales_en([c + Vector3(-4, 7, -8), c + Vector3(8, 15, 8), c + Vector3(-8, 24, -7), c + Vector3(8, 33, -8)])
	sonido.poner_musica("musica_ciudad")
	await hablar([
		["iri", "Pipo no entra por esta chimenea. Nosotros vamos por afuera con el presidente y el de los bigotes. Nos vemos arriba."],
		["byte", "¿Y nuestras armas?"],
		["iri", "¿Estas? Las encontré en una caldera. Están tibias."],
		["jade", "Ganchos. Y rápido: el piso se está poniendo rojo."]])
	subir_lava(mapa.lava_chimenea, 0.85, 38.0)
	await trepar([mapa.argollas[0]], "¡Subí con el gancho! La lava no espera")
	objetivo = "¡Limpiá la cornisa antes de que llegue la lava!"
	for i in 3:
		Enemigo.crear(self, "diablillo", c + Vector3(-4 - i * 2, 7.05, -7 + i), escala)
	await _limpiar(0)
	await trepar([mapa.argollas[1]], "¡Subí con el gancho! La lava no espera")
	Enemigo.crear(self, "gargola", c + Vector3(0, 22, 4), escala).dormido = false
	Enemigo.crear(self, "diablillo", c + Vector3(5, 15.05, 6), escala)
	Enemigo.crear(self, "diablillo", c + Vector3(8, 15.05, 8), escala)
	objetivo = "¡Limpiá la cornisa antes de que llegue la lava!"
	await _limpiar(1)
	await trepar([mapa.argollas[2]], "¡Seguí, seguí!")
	for i in 3:
		Enemigo.crear(self, "diablillo", c + Vector3(-7 + i * 2, 24.05, -7), escala)
	radio("ferox", "¡Se me derrite la suela!")
	Enemigo.crear(self, "brujo", c + Vector3(-5, 24.05, -3), escala)
	objetivo = "¡Limpiá la cornisa antes de que llegue la lava!"
	await _limpiar(2)
	await trepar([mapa.argollas[3], mapa.argollas[4]], "¡Ya casi!")
	marea = {}
	for en: Enemigo in enemigos():
		if en.global_position.y < jugador.global_position.y - 3.0:
			en.recibir_danio(999.0)
	await hasta(func(): return quedan() == 0)
	await llegar(c + Vector3(0, 42, -10), 2.6, "Salí al borde")


## Hasta que no queda nadie en esa cornisa. Los que se caen, se los lleva la lava.
func _limpiar(i: int) -> void:
	var a: Argolla = mapa.argollas[i]
	while quedan() > 0:
		for en: Enemigo in enemigos():
			if en.global_position.y < a.llegada.y - 3.0:
				en.recibir_danio(999.0)
		marca = a.global_position if jugador.global_position.y < a.llegada.y - 3.0 else null
		await esperar(0.2)
	marca = null


# ============================================================================
# Skarn, segunda vuelta
# ============================================================================
func _skarn() -> void:
	var b := Mapa13.BORDE
	fondo = -12.0
	hud.fundir()
	empezar_con("byte", inicios[3][0])
	formar_equipo(["byte", "jade", "bellum", "ferox"])
	corazones([b + Vector3(-16, 0, 14), b + Vector3(16, 0, 14), b + Vector3(-16, 0, -14)])
	cristales_en([b + Vector3(16, 0, -14), b + Vector3(-16, 0, 0), b + Vector3(16, 0, 0)])
	await llegar(b + Vector3(0, 0, 15), 3.5, "Salí al borde del cráter")
	var s := Jefe.aparecer(self, "skarn", "SKARN, EL HERALDO", b + Vector3(0, 0.05, -10))
	s.lista = Jefe.LISTA_NUESTRA
	s.refuerzos = [b + Vector3(-15, 0.05, -8), b + Vector3(15, 0.05, -8)]
	await pelear(s, [
		["skarn", "Nadie se había caído para arriba. Lo tengo que anotar."],
		["byte", "Anotá esto también."],
		["skarn", "Ya los tengo anotados. A los cuatro. Y cada nombre que leo pelea para mí."]],
		[[0.5, _robo]])
	if is_instance_valid(s):
		s.queue_free()


func _robo() -> void:
	var b := Mapa13.BORDE
	var e: Escenas13.Robo = await cambiar_escena(Escenas13.Robo.new())
	await mostrar({escena = e, dialogo = [["skarn", "Byte Hunter. Jade. Bellum. Y ahora..."], ["skarn", "Ferox."]]})
	e.robar()
	await mostrar({escena = e, segundos = 2.6, sonido = "esquive", camara = [b + Vector3(-7, 2.6, 3), b + Vector3(1, 1.8, -4), b + Vector3(-8, 2.4, 2), b + Vector3(-3, 1.6, -5)]})
	await mostrar({escena = e, dialogo = [
		["ferox", "¡Presente!"],
		["skarn", "...Mi lista."],
		["jade", "¿Le robó la lista? ¿Sin avisar?"],
		["ferox", "Si avisaba no la robaba."],
		["byte", "Esa, Ferox. ESA sí."]]})
	terminar_cine()
	if is_instance_valid(jefe):
		(jefe as Jefe).con_lista = false
		jefe.modelo.piezas.arma.visible = false
	radio("skarn", "¡Sin la lista no sé quién soy!")


# ============================================================================
func _intro() -> void:
	var e := await cambiar_escena(Escenas13.Boca.new())
	await mostrar({escena = e, segundos = 8.0, camara = [Vector3(20, 66, 30), Vector3(0, 20, 0), Vector3(14, 56, 24), Vector3(0, 26, 0)],
		texto = "La Gran Boca, a la mañana siguiente. Un rey cada mil años. Esta vez había seis, y ninguno era rey."})
	await mostrar({escena = e, segundos = 5.0, titulo = "CAPÍTULO 13", subtitulo = "La Gran Boca", sonido = "oleada", camara = [Vector3(5, 12, 14), Vector3(0, 28, 0), Vector3(3, 14, 13), Vector3(0, 30, 0)]})
	terminar_cine()


func _cierre() -> void:
	var b := Mapa13.BORDE
	sonido.poner_musica("triste")
	var e: Escenas13.Lista = await cambiar_escena(Escenas13.Lista.new())
	await mostrar({escena = e, dialogo = [["skarn", "Tres mil años leyendo nombres. Nadie me preguntó el mío."]]})
	e.tirarse()
	await mostrar({escena = e, segundos = 3.4, camara = [b + Vector3(-7, 3.4, -10), b + Vector3(0, 1.6, -17), b + Vector3(-6, 4.4, -11), b + Vector3(0, -3, -24)]})
	await mostrar({escena = e, dialogo = [
		["jade", "Dame la lista."],
		["jade", "Ubor de Talmat. Ninna de Oriel. Varro. Dusk. Los de Issil. Klein. Todos de otros planetas."],
		["bellum", "¿Ninguno de acá?"],
		["jade", "Ninguno. «Un rey cada mil años.» El volcán pide al rey de Abaddon. Y él manda a otros en su lugar."],
		["byte", "Tres mil años sin pagar."],
		["klein", "Deme ese papel, señorita. Una ciudad entera festeja una mentira. De mentiras en público yo sé bastante."],
		["iri", "¿Y las manos del señor?"],
		["brandt", "Quemadas. Todavía cuentan hasta cinco."],
		["voz", "...cinco."],
		["brandt", "Sí. Esa misma."],
		["byte", "Comandante... ¿de quién es esa voz?"],
		["brandt", "Vamos, Hunter. Falta un rey."]]})
	terminar_cine()
