class_name Capitulo6
extends Historia
## Capítulo 6: Los extranjeros. Caminar entre los que no saben quiénes son, hasta que se enteran.

const VECINOS := ["tuk", "oru", "mon", "iri", "vecino"]
const FUSIBLES := [Vector3(-27, 0.05, 33), Vector3(-7, 4.05, 45), Vector3(-21, -3.95, 72)]
const TUK := Vector3(-14, 0.05, 50.8)
const ORU := Vector3(27, 0.05, 30)

var mapa: Mapa6
var _pipo: Gente.Cachorro


func _init() -> void:
	numero = 6
	con_escala = 5
	nombre = "Los extranjeros"
	fondo = -12.0
	tramos = [_mercado, _patrullas, _identificados, _plaza]
	inicios = [[Vector3(-2, 0.05, 79), 0.0], [Vector3(-2, 0.05, 31), 0.0], [Vector3(-18, 0.05, -2), 0.0], [Vector3(-2, 0.05, -55), 0.0]]


func _escenario() -> Node3D:
	mapa = Mapa6.new()
	return mapa


# ============================================================================
func _mercado() -> void:
	formar_equipo(["byte", "jade"])
	Gente.Vecino.crear(self, "tuk", TUK, 180, _charla_tuk)
	Gente.Vecino.crear(self, "mon", Vector3(4, 0.05, 41), 0, _charla_mon, 1.0, [Vector3(4, 0.05, 41), Vector3(4, 0.05, 34)])
	Gente.Vecino.crear(self, "oru", ORU, 0, _charla_oru, 0.75)
	Gente.Vecino.crear(self, "iri", Vector3(-23, -3.95, 74.5), 0, _charla_iri)
	Gente.Vecino.crear(self, "vecino", Vector3(22, 0.05, 46), 90, _charla_vecino, 1.0, [Vector3(22, 0.05, 46), Vector3(22, 0.05, 58)])
	_pipo = Gente.Cachorro.crear(self, Vector3(20, 0.05, 71))
	Interactivo.crear(_pipo, Vector3.ZERO, "llamar a Pipo", func():
		_pipo.siguiendo = jugador
		sonido.sonar(["zyrak"], -6.0, 1.9)
		hud.avisar("Pipo te sigue", Color("4affa8")))
	cristales_en([Vector3(-28, 0, 52), Vector3(-16, 0, 72), Vector3(18, 0, 74), Vector3(-9, 4, 48), Vector3(-29, -4, 77), Vector3(28, 0, 42), Vector3(-28, 0, 42), Vector3(10, 0, 32)])
	await hablar([
		["jade", "Respiro. Buena señal. ¿Vos?"],
		["byte", "Respiro. Y me arrepiento. ¿Qué es ese olor?"],
		["jade", "Cruzamos media galaxia para estacionar en un basural."],
		["byte", "Esa bolsa se movió."],
		["jade", "No la mires. Mirá allá: son Raptors, y van de compras. Entre las ratas, pero de compras."],
		["byte", "Guardá el arma. Preguntamos, sonreímos y buscamos otra nave."]])
	pasear()
	await hablar([["jade", "Con E hablás con la gente. Y Byte... no sonrías."]])
	objetivo = "Hablá con la gente del callejón"
	marca = TUK
	await hasta(func(): return "pedido" in hechos and estado == JUGANDO)
	await usar_todos(FUSIBLES.map(func(p): return para_juntar(p, "juntar el fusible", Color("ff9a2e"), func(): hechos["fusibles"] = hechos.get("fusibles", 0) + 1)), "Juntá los tres fusibles de Tuk")
	objetivo = "Llevale los fusibles a Tuk"
	marca = TUK
	await hasta(func(): return "capas" in hechos and estado == JUGANDO)
	await llegar(Vector3(-2, 0, 31), 3.5, "Salí del callejón por el norte")


func _saludo(quien: String) -> void:
	hechos["vecino_" + quien] = true
	if VECINOS.all(func(v): return "vecino_" + v in hechos) and "vecinos" not in hechos:
		hechos["vecinos"] = true
		sumar_xp(150, "Hablaste con todo el barrio")


func _charla_tuk() -> void:
	_saludo("tuk")
	if "pedido" not in hechos:
		await hablar([
			["tuk", "¡Clientes! Cuidado con el charco, que no es agua. Qué caras tan... planas. ¿Son del sur?"],
			["jade", "De las colonias del sur. Sí. Muy al sur. ¿Siempre está así esto?"],
			["tuk", "¿Así cómo? Hoy está limpio: ayer pasó la inundación."],
			["tuk", "Con esa ropa no pasan ni la primera patrulla. Tengo dos capas. No quiero cristales: quiero mis fusibles."],
			["tuk", "Se me cayeron tres entre la basura cuando tembló, anoche. Algo enorme aterrizó en la base."],
			["byte", "¿Qué cosa?"],
			["tuk", "Acá nadie pregunta qué cosa. Así llegamos a viejos."]])
		hechos["pedido"] = true
	elif hechos.get("fusibles", 0) < 3:
		await hablar([["tuk", "Tres fusibles, amigo de cara plana. Naranjas. Brillan."]])
	elif "capas" not in hechos:
		await hablar([["tuk", "¡Mis fusibles! Tomen. Capuchas puestas, cabeza baja y nada de mirar a los guardias."]])
		pasear(true, true)
		await hablar([
			["jade", "¿Cómo me queda?"],
			["byte", "Parecés una bolsa de papas peligrosa."],
			["jade", "Lo tomo."]])
		hechos["capas"] = true
	else:
		await hablar([["tuk", "¿Siguen acá? Compren algo o circulen, que espantan a la clientela."]])


func _charla_oru() -> void:
	_saludo("oru")
	if _pipo.siguiendo == jugador:
		_pipo.siguiendo = actores.oru
		hechos["pipo"] = true
		cristales += 10
		sumar_xp(200, "Pipo volvió a casa")
		await hablar([
			["oru", "¡PIPO! ¡Mi chiquito horrible! ¿Dónde te metiste?"],
			["jade", "Con nosotros. Se portó bárbaro. Mordió una sola cosa."],
			["byte", "Mi bota."],
			["oru", "Tomen, son mis ahorros. Y un consejo: si suena la sirena, corran para el lado de las lunas."]])
	elif "pipo" in hechos:
		await hablar([["oru", "Pipo pregunta cuándo vuelven. Bueno, gruñe. Pero yo lo entiendo."]])
	else:
		await hablar([
			["oru", "Ay, jóvenes, ¿no vieron a mi Pipo? Chiquito, cuatro patas, colmillos preciosos."],
			["byte", "¿Un Zyrak?"],
			["oru", "¡Un bebé! El Soberano se lleva a los grandes para la guerra. A este lo escondí yo."]])


func _charla_mon() -> void:
	_saludo("mon")
	await hablar([
		["mon", "Del otro lado de esa pared hay fuentes y jardines. La basura la tiran para acá. Y a nosotros también."],
		["mon", "El Soberano no volvió de su última guerra. Ahora mandan los capitanes, y están nerviosos."],
		["byte", "¿Quién es el Soberano?"],
		["mon", "¡Shh! Se nota que son del sur. Ese nombre se dice bajito o no se dice."],
		["jade", "Bajito, entonces: qué lindo planeta."]])


func _charla_iri() -> void:
	_saludo("iri")
	if "radio" in hechos:
		await hablar([["iri", "La radio anda bárbaro. Cuando necesiten algo, yo los voy a encontrar a ustedes."]])
		return
	await hablar([
		["iri", "Se me trabó la radio. Ustedes tienen manos raras: ¿me dan una con la secuencia?"],
		["jade", "Tranquilo, Byte. Esto es lo mío."]])
	await hackear(5, 6.0, "RADIO DE IRI")
	hechos["radio"] = true
	cristales += 5
	await hablar([
		["iri", "¡Anda! Veinte cristales y mi silencio. No son de las colonias, ¿no?"],
		["byte", "¿Se nota mucho?"],
		["iri", "Dijeron «gracias». Acá nadie dice gracias."]])


func _charla_vecino() -> void:
	_saludo("vecino")
	await hablar([
		["vecino", "(Los mira fijo un rato largo.)"],
		["byte", "Buenas."],
		["vecino", "(Cruza la calle.)"],
		["jade", "Igual que en Nova Baires."]])


# ============================================================================
func _patrullas() -> void:
	formar_equipo(["byte", "jade"])
	pasear(true, true)
	despedir("jade")                                        # de a uno se nota menos: espera del otro lado
	equipo = []
	cristales_en([Vector3(24, 0, 12), Vector3(-24, 0, 24), Vector3(20, 0, 14), Vector3(-8, 0, 6), Vector3(24, 0, 24)])
	await hablar([
		["jade", "Patrullas. El piso pintado es lo que están mirando."],
		["byte", "¿Patrullan esto? ¿Quién se robaría algo de acá?"],
		["jade", "Nosotros, en un rato. Detrás de los puestos no nos ven. Esperamos a que se den vuelta y pasamos."]])
	objetivo = "Que no te vean: escondete detrás de los puestos y las esquinas"
	await sigilo([
		[Vector3(-22, 0.05, 11.5), Vector3(20, 0.05, 11.5)],
		[Vector3(22, 0.05, 23.5), Vector3(4, 0.05, 23.5)],
		[Vector3(18, 0.05, -1.4), Vector3(-6, 0.05, -1.4)],
		[Vector3(-24, 0.05, 2), Vector3(-24, 0.05, 22)],
		[Vector3(-7.4, 0.05, 20), Vector3(-7.4, 0.05, 4)]],
		[Vector3(-2, 0.05, 30), Vector3(-12, 0.05, 27.5), Vector3(14, 0.05, 27.5), Vector3(-10, 0.05, -1.2), Vector3(20, 0.05, 6), Vector3(4, 0.05, 16)],
		Vector3(-18, 0.05, -2))
	if "detectado" not in hechos:
		hechos["fantasma"] = true
		sumar_xp(200, "Fantasma: nadie te vio")


# ============================================================================
func _identificados() -> void:
	formar_equipo(["byte", "jade"])
	pasear(true, true)
	objetivo = ""
	var g := Gente.Vecino.crear(self, "guardia", Vector3(-18, 0.05, -6.5), 180, func(): pass)
	g.charla.activo = false
	await esperar(0.6)
	mirarse(g)
	await hablar([
		["guardia", "Alto. Control de rutina. Miren al lector."],
		["jade", "Venimos de las colonias del sur."],
		["guardia", "Ajá. ¿Y el del casco no habla?"],
		["byte", "Gracias."],
		["guardia", "...¿Qué dijo?"],
		["jade", "Byte. No."]])
	jugador.sacudir(30.0)
	Efectos.fogonazo(mundo, g.global_position + Vector3.UP * 2, Color("ff4a5a"))
	sonido.sonar(["oleada"], -2.0, 1.3)
	pasear(false)
	await hablar([
		["guardia", "¡HUMANOS! ¡SON LOS DEL MUNDO AZUL! ¡ALARMA GENERAL!"],
		["byte", "¡Para el lado de las lunas! ¡CORRÉ!"]])
	actores.erase("guardia")
	Efectos.estallar(mundo, g.global_position + Vector3.UP, Color("ffc83c"), 30, 6.0, 0.15)
	g.queue_free()
	mapa.sol.light_color = Color("ff8a8a")
	corazones([Vector3(-16, 0, -40), Vector3(8, 0, -20)])
	for c: Vector3 in [Vector3(-8, 0, -12), Vector3(-8, 0, -14.4), Vector3(2, 0, -16.6), Vector3(2, 0, -14.2), Vector3(11.8, 0, -20), Vector3(9.4, 0, -20), Vector3(0, 0, -24), Vector3(0, 0, -26.4), Vector3(-10, 0, -28.6), Vector3(-10, 0, -26.2),
		Vector3(-19.8, 0, -34), Vector3(-17.4, 0, -34), Vector3(-8, 0, -40), Vector3(-8, 0, -42.4), Vector3(-0.4, 0, -48), Vector3(-2.8, 0, -48)]:
		Blanco.crear(self, "cajon", c)
	objetivo = "¡CORRÉ! Esquivá o rompé los cajones"
	await perseguir(Mapa6.RUTA, "guardia", 5.4)
	limpiar_balas()
	mapa.sol.light_color = Color("c8c0ff")
	objetivo = ""


# ============================================================================
func _plaza() -> void:
	formar_equipo(["byte", "jade"])
	pasear(false)
	corazones([Vector3(-14, 0, -58), Vector3(15, 0, -72), Vector3(-15, 0, -72)])
	cristales_en([Vector3(0, 0, -82), Vector3(-24, 0, -80), Vector3(24, 0, -80)])
	actores["estatua"] = mapa.estatua
	await hablar([
		["byte", "Una vereda. Limpia. Casi la beso."],
		["jade", "Los perdimos. Creo que... Byte. Date vuelta. Despacio."],
		["byte", "Esa estatua."],
		["jade", "«El Soberano». La barba. La cicatriz. El mal humor."],
		["byte", "No estamos en un planeta cualquiera. Estamos en el planeta de Kratos."],
		["jade", "Y todos acá creen que murió. Bueno: nosotros también."]])
	var bocas := [Vector3(-23, 0.05, -56), Vector3(23, 0.05, -64), Vector3(-23, 0.05, -72), Vector3(12, 0.05, -80), Vector3(-12, 0.05, -80)]
	objetivo = "Aguantá en la plaza. A los escudos, por la espalda o con la especial"
	await oleada(["guardia", "escudo", "igneo", "guardia", "igneo", "escudo", "guardia"], bocas, 1.2)
	objetivo = ""
	jugador.vida = minf(jugador.vida_max, jugador.vida + 40.0)
	var drax := Jefe.aparecer(self, "drax", "CAPITÁN DRAX", Mapa6.PLAZA + Vector3(0, 0, -2))
	drax.refuerzos = bocas
	objetivo = "Con el escudo arriba no le entra nada de frente"
	await pelear(drax, [
		["drax", "Mi hermano Vorr les tenía miedo. Yo traje un escudo."],
		["byte", "¿Vorr tenía un hermano?"],
		["jade", "¡Con el escudo arriba no le entra nada! ¡Esperá a que vuelva y lo baje!"]])
	objetivo = ""
	var iri := Gente.Vecino.crear(self, "iri", Vector3(21, 0.05, -59.5), 90, func(): pass)
	iri.charla.activo = false
	await llegar(Vector3(19, 0.05, -61), 3.0, "Alguien los llama desde la alcantarilla")
	objetivo = ""
	mirarse(iri)
	await hablar([
		["iri", "¡Ey! ¡Caras planas! Acá, en la alcantarilla. Ya les dije que los iba a encontrar."],
		["byte", "Necesitamos una nave."],
		["iri", "Naves que lleguen a su mundo hay en un solo lugar: la base del Soberano."],
		["jade", "Por supuesto que sí."],
		["iri", "Si entran, hagan ruido. Mucho. Media ciudad está esperando que alguien haga ruido."]])


# ============================================================================
func _intro() -> void:
	await _planos()
	terminar_cine()


func _planos() -> void:
	await mostrar({escena = await cambiar_escena(Escenas6.Salto.new()), sonido = "especial", segundos = 6.0,
		cortes = [[0.0, Vector3(7, 3, 8), Vector3(0, 0, -4), Vector3(4, 1.5, 11), Vector3(0, 0, -8)], [3.4, Vector3(0, 1.5, 9), Vector3(0, 0.5, -10), Vector3(0, 2.4, 14), Vector3(0, 0.5, -10)]],
		texto = "La nave cruzó en minutos una distancia que la humanidad no tenía cómo escribir."})
	var khar := await cambiar_escena(Escenas6.Khar.new())
	await mostrar({escena = khar, segundos = 6.0, camara = [Vector3(34, 38, 70), Vector3(-20, 40, -90), Vector3(20, 30, 40), Vector3(-26, 44, -110)],
		texto = "Khar. Dos lunas, una ciudad que no duerme y un Soberano al que nadie nombra en voz alta."})
	await mostrar({escena = khar, segundos = 5.0, camara = [Vector3(-2, 34, 100), Vector3(-2, 0, 50), Vector3(-2, 22, 92), Vector3(-2, 0, 56)],
		texto = "La nave, que de turismo no sabía nada, eligió aterrizar en otro lado."})
	await mostrar({escena = khar, segundos = 5.0, camara = [Vector3(-3, 2.6, 53.2), Vector3(-14, 1.4, 51.6), Vector3(-5.5, 2.0, 53), Vector3(-14, 1.4, 51.4)],
		texto = "El callejón de los Caídos. Los recolectores de basura dejaron de venir hace once años."})
	await mostrar({escena = khar, camara = [Vector3(-2, 3, 82), Vector3(-2, 6, 40), Vector3(-2, 4, 80), Vector3(-2, 12, 40)], titulo = "CAPÍTULO 6", subtitulo = "Los extranjeros", sonido = "oleada", segundos = 4.5})


# ============================================================================
## Para la prueba automática: espera a que los vigías miren para otro lado.
func mando_bot(prueba: Object, m: Dictionary) -> bool:
	if tramo != 1 or marca == null:
		return false
	m.especial = false
	var aca := jugador.global_position
	var vigias := get_tree().get_nodes_in_group("vigias")
	var ruta := camino(aca, marca)
	var pasos: Array = []
	var falta := 5.0
	for i in range(1, ruta.size()):
		var tr := ruta[i] - ruta[i - 1]
		var n := int(minf(tr.length(), falta)) + 1
		for k in n:
			pasos.append(ruta[i - 1] + tr * float(k) / n)
		falta -= tr.length()
		if falta <= 0.0:
			break
	if vigias.any(func(v): return v.ve(aca, 1.5)):
		var malo: Node3D = vigias.filter(func(v): return v.ve(aca, 1.5))[0]
		for i in 12:                                         # hacia donde no lo vean
			var p := aca + Vector3(4, 0, 0).rotated(Vector3.UP, i * TAU / 12)
			if not vigias.any(func(v): return v.ve(p, 1.5)) and camino(aca, p).size() and camino(aca, p)[-1].distance_to(p) < 1.0:
				prueba._ir(m, p)
				return true
		prueba._ir(m, aca + (aca - malo.global_position))
		return true
	if not pasos.any(func(p): return vigias.any(func(v): return v.ve(p, 2.0))):
		prueba._ir(m, marca)
	return true
