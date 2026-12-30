class_name Capitulo7
extends Historia
## Capítulo 7: Cero sigilo. Cinco alarmas, cada una se hace sonar de otra manera y en el orden que uno quiera.

var mapa: Mapa7
var _alarmas := 0


func _init() -> void:
	numero = 7
	con_escala = 6
	nombre = "Cero sigilo"
	fondo = -230.0
	tramos = [_afuera, _sectores, _montacargas, _sarn]
	inicios = [[Vector3(0, 0.05, 63), 0.0], [Vector3(0, 0.05, 26), 0.0], [Vector3(8, 0.05, -17), 0.0], [Vector3(0, -199.95, 12), 0.0]]


func _escenario() -> Node3D:
	mapa = Mapa7.new()
	return mapa


func _alarma(i: int) -> void:
	_alarmas += 1
	mapa.suena(i)
	jugador.sacudir(14.0)
	sonido.sonar(["oleada"], -2.0, 0.8 + 0.08 * _alarmas)
	hud.avisar("¡Alarma %d de 5!" % _alarmas, Color("ff6a5a"))


# ============================================================================
func _afuera() -> void:
	formar_equipo(["byte", "jade"])
	mapa.poner_sirenas()
	cristales_en([Vector3(-22, 0, 62), Vector3(22, 0, 36), Vector3(16, 0, 62), Vector3(-10, 0, 34)])
	barriles([Vector3(-6, 0, 44), Vector3(12, 0, 38), Vector3(4, 0, 46)])
	corazones([Vector3(22, 0, 52)])
	await hablar([
		["jade", "Bien. La base. Entramos callados, buscamos el hangar y..."],
		["byte", "Iri pidió ruido."],
		["jade", "Iri pidió ruido. Tenés razón. Hay cinco sirenas: hagámoslas sonar todas."]])
	apostar([["guardia", Vector3(-6, 0.05, 40)], ["guardia", Vector3(9, 0.05, 40)], ["escudo", Vector3(0, 0.05, 36)]])
	await romper([Blanco.crear(self, "sirena", Mapa7.SIRENAS[0], [], func(): _alarma(0))], "Hacé sonar la primera alarma: disparale a la sirena")
	radio("sarn", "¿Qué fue eso? Que alguien vaya a mirar.")
	objetivo = "Aguantá"
	await oleada(["guardia", "igneo", "escudo", "igneo", "guardia"], [Vector3(-20, 0.05, 42), Vector3(20, 0.05, 46), Vector3(-2, 0.05, 33), Vector3(14, 0.05, 33)], 1.2)
	objetivo = "Hackeá la terminal"
	marca = Mapa7.TERMINAL
	var t := terminal(Mapa7.TERMINAL, mapa.porton)
	await hasta(func(): return not t.activo and hackeo == null)
	marca = null
	await esperar(1.0)
	await llegar(Vector3(0, 0, 26), 3.0, "Entrá a la base")


# ============================================================================
func _sectores() -> void:
	formar_equipo(["byte", "jade"])
	if empezo == 1:
		mapa.poner_sirenas()
		_alarma(0)
		mapa.porton.abrir()
	corazones([Vector3(-36, 0, 8), Vector3(26, 0, 25), Vector3(-20, 5, -18), Vector3(2, 0, -10)])
	cristales_en([Vector3(-54, 0, -8), Vector3(-26, 0, 24), Vector3(-54, 4, 10), Vector3(52, 0, 26), Vector3(52, 0, 2), Vector3(-8, 5, -16), Vector3(26, 0, -31), Vector3(40, 0, -31), Vector3(40, 0, -11)])
	barriles([Vector3(-36, 0, 10), Vector3(-44, 0, 6), Vector3(35, 0, 9), Vector3(44, 0, 21), Vector3(-8, 0, 14), Vector3(8, 0, 20)])
	apostar([["dron", Vector3(-34, 2.6, 6)], ["guardia", Vector3(-44, 0.05, 18)], ["escudo", Vector3(-36, 0.05, 0)], ["elite", Vector3(36, 0.05, 20)], ["dron", Vector3(44, 2.6, 12)],
		["elite", Vector3(-14, 5.05, -24)], ["guardia", Vector3(-10, 5.05, -20)]])
	var hecho := [false, false, false, false]
	var palanca := Interactivo.crear(mundo, Mapa7.PALANCA, "soltar la carga de la grúa", func():
		mapa.soltar_contenedor()
		await esperar(0.55)
		Efectos.estallar(mundo, Mapa7.SIRENAS[1] + Vector3.UP, Color("ffc070"), 50, 9.0, 0.3)
		sonido.sonar(["explosion"], -3.0, 0.7)
		hecho[0] = true
		_alarma(1)
		radio("jade", "Uy. Se me resbaló un contenedor."))
	var gens := Mapa7.GENERADORES.map(func(g): return Blanco.crear(self, "generador", g))
	var consola := Interactivo.crear(mundo, Mapa7.CONSOLA, "hackear los altoparlantes", func():
		await hackear(5, 6.0, "ALTOPARLANTES")
		hecho[2] = true
		_alarma(3)
		radio("byte", "Prueba. Uno, dos. ¿Esto se escucha en toda la base?"))
	radio("jade", "Faltan cuatro. Arrancamos por donde quieras.")
	var hablo := false
	var con_baliza := false
	var bocas := []
	while hecho.has(false):
		await cuadro
		if not hecho[1] and not gens.any(func(g): return is_instance_valid(g) and g.vivo):
			hecho[1] = true
			mapa.apagar_generadores()
			_alarma(2)
			radio("byte", "Se cortó la luz. Y arrancó la alarma de que se cortó la luz.")
		if not hecho[3] and jugador.global_position.distance_to(Mapa7.BOVEDA) < 6.0:
			hecho[3] = true
			_alarma(4)
			radio("jade", "Decía «no tocar». No toqué: pasé caminando.")
			for i in 3:
				lanzar("igneo", Mapa7.BOVEDA + Vector3(-6 + i * 5, 0, 8))
		var lugares: Array = []
		if not hecho[0]:
			lugares.append(Mapa7.PALANCA)
		if not hecho[1]:
			lugares.append_array(gens.filter(func(g): return is_instance_valid(g) and g.vivo).map(func(g): return g.global_position))
		if not hecho[2]:
			lugares.append(Mapa7.CONSOLA)
		if not hecho[3]:
			lugares.append(Mapa7.BOVEDA)
		if lugares:
			lugares.sort_custom(func(a, b): return a.distance_to(jugador.global_position) < b.distance_to(jugador.global_position))
			marca = lugares[0]
		var cuantas := hecho.count(true)
		objetivo = ("Tirá la carga de la grúa" if marca == Mapa7.PALANCA else "Reventá los generadores" if marca in Mapa7.GENERADORES else "Tomá los altoparlantes" if marca == Mapa7.CONSOLA else "Cruzá los láseres de la bóveda, a propósito") + " (alarmas: %d/5)" % (cuantas + 1)
		if cuantas == 1 and not hablo and quedan() < 3:
			hablo = true
			await hablar([
				["sarn", "Atención, base. Son dos. DOS. ¿Alguien me explica por qué suenan todas las alarmas?"],
				["jade", "¡Perdón! ¡Fuimos nosotros!"]])
			for i in 3:
				lanzar(["guardia", "dron", "escudo"][i], Mapa7.PATIO[i])
		if cuantas >= 2 and not con_baliza:
			con_baliza = true
			bocas = balizas([[Vector3(0, 0.05, 9), ["guardia", "igneo", "elite"]]])
			radio("sarn", "¡Refuerzos al patio! ¡Baliza en el patio! ¡YA!")
	marca = null
	await romper(bocas, "Destruí la baliza del patio")
	objetivo = "Despejá el patio"
	await hasta(func(): return quedan() == 0)
	await llegar(Mapa7.MONTACARGAS, 3.0, "Suena todo. Buscá el montacargas")
	objetivo = ""


# ============================================================================
func _montacargas() -> void:
	formar_equipo(["byte", "jade"])
	await hablar([
		["byte", "Un montacargas. Baja derecho al hangar."],
		["jade", "Y tarda. Van a venir todos."],
		["byte", "Que vengan todos."]])
	hud.fundir()
	await esperar(0.5)
	_llevar(Mapa7.BAJADA + Vector3(0, 0.05, 5))
	mapa.bajando = true
	jugador.sacudir(22.0)
	sonido.sonar(["explosion"], -8.0, 0.5)
	var y := Mapa7.BAJADA.y + 0.05
	var bocas := [Vector3(-7, y, -7), Vector3(7, y, -7), Vector3(-7, y, 7), Vector3(7, y, 7)]
	var tandas := [["guardia", "guardia", "igneo", "escudo"], ["dron", "elite", "igneo", "dron"], ["escudo", "elite", "igneo", "igneo", "guardia", "dron"]]
	for i in 3:
		objetivo = "Resistí hasta que baje el montacargas (%d/3)" % (i + 1)
		jugador.sacudir(18.0)
		await oleada(tandas[i], bocas, 1.1, 3 + i)
		corazones([Vector3(-5 + i * 5, y, -5)])
		await esperar(1.0)
	objetivo = ""
	hud.fundir()
	await esperar(0.5)
	mapa.bajando = false


func _llevar(lugar: Vector3) -> void:
	jugador.global_position = lugar
	jugador.giro = 0.0
	jugador.reset_physics_interpolation()
	_firmes = []
	for a: Aliado in aliados:
		a.global_position = lugar + Vector3(1.6, 0, 0.6)
		a.reset_physics_interpolation()


# ============================================================================
func _sarn() -> void:
	formar_equipo(["byte", "jade"])
	_llevar(inicios[3][0])
	corazones([Vector3(-19, -200, 14), Vector3(19, -200, 14), Vector3(-19, -200, -24)])
	await llegar(Mapa7.SALA + Vector3(0, 0, 1), 4.0, "Buscá la salida al hangar")
	objetivo = ""
	var sarn := Jefe.aparecer(self, "sarn", "COMANDANTE SARN", Mapa7.SALA + Vector3(0, 0.05, -10))
	sarn.refuerzos = [Vector3(-18, -199.95, -26), Vector3(18, -199.95, -26)]
	objetivo = "Aparece y desaparece: buscalo"
	await pelear(sarn, [
		["sarn", "Rompieron mi puerta, mis alarmas y mi montacargas."],
		["jade", "El montacargas ya hacía ruido."],
		["sarn", "Él dijo que iban a venir. Dijo que los dejara llegar. Yo no soy tan paciente."],
		["byte", "¿Él? ¿Quién dijo?"]])
	objetivo = ""
	await hablar([
		["sarn", "Je... Vayan. Vayan al hangar. Los está... esperando..."],
		["byte", "Jade."],
		["jade", "Ya sé. No lo digas."]])
	if hechos.get("errores_hackeo", 0) == 0:
		sumar_xp(150, "Hackeaste sin equivocarte")


# ============================================================================
func _intro() -> void:
	await _planos()
	terminar_cine()


func _planos() -> void:
	var base := await cambiar_escena(Escenas7.Base.new())
	await mostrar({escena = base, segundos = 4.0, camara = [Vector3(30, 26, 80), Vector3(0, 0, 0), Vector3(12, 18, 76), Vector3(0, 2, 0)]})
	await mostrar({escena = base, dialogo = [
		["guardia", "Comandante Sarn, los humanos vienen para acá. ¿Cerramos la base?"],
		["sarn", "No. Él quiere que lleguen."],
		["guardia", "¿Él? Pero si nadie lo vio desde que..."],
		["sarn", "Exacto. Nadie lo vio. Que siga así."]]})
	await mostrar({escena = base, camara = [Vector3(0, 3, 70), Vector3(0, 6, 0), Vector3(0, 5, 64), Vector3(0, 9, 0)], titulo = "CAPÍTULO 7", subtitulo = "Cero sigilo", sonido = "oleada", segundos = 4.5})
