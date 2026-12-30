class_name Capitulo5
extends Historia
## Capítulo 5: La nave equivocada. Un campo de chatarra, una nave que se cierra sola y un vuelo sin permiso.

var mapa: Mapa5
var _llaves := 0


func _init() -> void:
	numero = 5
	con_escala = 4
	nombre = "La nave equivocada"
	fondo = -90.0
	tramos = [_rastro, _interior, _vuelo, _cazadora]
	inicios = [[Vector3(0, 0.05, 58), 0.0], [Vector3(0, -59.95, 14), 0.0], [Vector3(0, 1500, 0), 0.0], [Vector3(0, 1500, 0), 0.0]]


func _escenario() -> Node3D:
	mapa = Mapa5.new()
	return mapa


func _rastro() -> void:
	formar_equipo(["byte", "jade"])
	cristales_en([Vector3(-40, 0, 50), Vector3(42, 0, 44), Vector3(-38, 0, 10), Vector3(44, 0, -14), Vector3(-44, 0, -56), Vector3(40, 0, -64), Vector3(6, 0, 30)])
	corazones([Vector3(-20, 0, -14), Vector3(22, 0, 22), Vector3(14, 0, -50)])
	barriles([Vector3(-6, 0, 34), Vector3(10, 0, 8), Vector3(-10, 0, -20), Vector3(8, 0, -34)])
	apostar([["raptor", Vector3(-12, 0.05, 32)], ["raptor", Vector3(16, 0.05, 18)], ["crawler", Vector3(-20, 0.05, 8)], ["raptor", Vector3(24, 0.05, -8)], ["crawler", Vector3(12, 0.05, -4)]])
	await hablar([
		["jade", "Tres semanas de paz y vos me traés a pasear entre naves caídas. Qué romántico."],
		["byte", "El transmisor marca acá. Una de estas todavía tiene señal."],
		["jade", "Quedaron tropas perdidas en la zona. Probá algo nuevo: ESPACIO para esquivar. Las balas te pasan de largo."],
		["byte", "¿Y si no llego?"],
		["jade", "TAB, y me hago cargo yo. Vos con el fusil, yo con la pistola: nos relevamos cuando quieras."]])
	await usar_todos([
		[Mapa5.NAVES[0], "revisar la nave", func(): radio("jade", "Muerta. El motor es un macetero.")],
		[Mapa5.NAVES[1], "revisar la nave", func(): radio("byte", "Nada. Alguien ya se llevó hasta los asientos.")]], "Revisá las naves caídas (TAB: cambiar de personaje)")
	jugador.energia = 100.0
	objetivo = "Con la energía llena, E lanza la habilidad especial"
	await oleada(["raptor", "zyrak", "raptor", "crawler", "zyrak"], Mapa5.PORTALES, 1.2)
	await llegar(Mapa5.NAVE_VIVA + Vector3(0, 0, 9), 5.0, "Revisá la nave caída que falta")
	await hablar([
		["byte", "Esta tiene las luces prendidas."],
		["jade", "Una nave alienígena abandonada, con la puerta abierta y las luces prendidas. ¿Qué puede salir mal?"]])
	await usar_todos([[Mapa5.NAVE_VIVA + Vector3(0, 0, 0.6), "entrar a la nave", func(): pass]], "Entrá a la nave")
	await _pasar_a(inicios[1][0], 0.0)


## Fundido a negro y a otro lugar.
func _pasar_a(lugar: Vector3, giro: float) -> void:
	hud.fundir()
	await esperar(0.5)
	jugador.global_position = lugar
	jugador.giro = giro
	jugador.reset_physics_interpolation()
	_firmes = []
	for a: Aliado in aliados:
		a.global_position = lugar + Vector3(1.5, 0, 1)
		a.reset_physics_interpolation()


func _interior() -> void:
	formar_equipo(["byte", "jade"])
	objetivo = ""
	cristales_en([Vector3(-10, -60, 17), Vector3(-29, -60, 3), Vector3(29, -60, -9), Vector3(-10, -54, -70), Vector3(10, -54, -54)])
	corazones([Vector3(-16, -60, 13), Vector3(16, -60, 1), Vector3(0, -54, -56)])
	barriles([Vector3(6, -60, -12), Vector3(-8, -54, -62), Vector3(8, -54, -60)])
	mapa.porton.position.y = -60.0 + 4.6
	await esperar(0.8)
	await hablar([
		["byte", "Está vacía. Buscamos la caja de navegación y salimos."],
		["jade", "Byte... ¿vos tocaste algo?"]])
	mapa.alarma(true)
	mapa.porton.create_tween().tween_property(mapa.porton, "position:y", -60.0, 0.6)
	jugador.sacudir(40.0)
	sonido.sonar(["explosion"], -6.0, 0.6)
	await esperar(0.7)
	await hablar([
		["nave", "TRIPULACIÓN DETECTADA. CERRANDO COMPUERTA."],
		["byte", "No. No, no, no. ¡La puerta!"],
		["nave", "PROTOCOLO DE REGRESO ACTIVADO. DESTINO: CASA."],
		["jade", "¿Casa de quién?"]])
	mapa.alarma(false)
	radio("jade", "La terminal de la cabina no tiene corriente. Hay que levantar las llaves de los dos motores.")
	apostar([["dron", Vector3(-22, -57.5, 13)], ["dron", Vector3(24, -57.5, 1)]])
	await usar_todos([[Mapa5.LLAVES[0], "levantar la llave", _llave], [Mapa5.LLAVES[1], "levantar la llave", _llave]], "Devolvele la energía a la nave")
	mapa.dar_energia()
	objetivo = "Hackeá la terminal para llegar a la cabina"
	var t := terminal(Mapa5.TERMINAL, mapa.puerta, 4)
	marca = Mapa5.TERMINAL
	await hasta(func(): return not t.activo and hackeo == null)
	marca = null
	await esperar(0.8)
	await hablar([
		["jade", "Adentro. Ahora mando yo sobre esta cafetera."],
		["nave", "ACTIVANDO DEFENSAS INTERNAS."],
		["jade", "Bueno. Mando un poco."]])
	apostar([["dron", Vector3(0, -51, -64)], ["raptor", Vector3(-6, -53.95, -66)]])
	await llegar(Vector3(0, -54, -56), 4.0, "Subí a la cubierta de arriba")
	objetivo = "Los drones marcan una franja antes de disparar"
	await oleada(["dron", "raptor", "dron", "raptor"], Mapa5.PORTALES_ADENTRO, 1.3)
	await llegar(Mapa5.CABINA + Vector3(0, 0, 0.5), 3.0, "Entrá a la cabina")
	objetivo = ""
	await hablar([
		["byte", "Jade, vení a ver por la ventana."],
		["jade", "Eso no es el cielo."],
		["byte", "No. Ya no."]])
	hud.fundir()
	await esperar(0.5)


func _llave() -> void:
	_llaves += 1
	sonido.sonar(["powerup"], -6.0, 0.7)
	radio("nave", "MOTOR %d EN LÍNEA. GRACIAS, TRIPULACIÓN." % _llaves)


func _despegar() -> void:
	if jugador.nave:
		return
	for a in aliados.duplicate():
		despedir(a.clave)
	mapa.al_espacio()
	jugador.global_position = Mapa5.ESPACIO
	jugador.subir_a_la_nave(AABB(Mapa5.ESPACIO - Vector3(20, 11, 0), Vector3(40, 22, 0)))
	jugador.reset_physics_interpolation()
	jugador.vida = jugador.vida_max
	_firmes = []


func _vuelo() -> void:
	_despegar()
	objetivo = ""
	await esperar(0.8)
	await hablar([
		["jade", "Buena noticia: puedo pilotear. Mala: solo hasta que nos deje el piloto automático."],
		["byte", "¿Y las armas?"],
		["jade", "Tuyas. ¡Asteroides al frente!"]])
	objetivo = "W / A / S / D: pilotear    Mouse: apuntar    Clic: disparar    ESPACIO: tonel"
	var a := "asteroide"
	var c := "caza"
	await volar([[[a, a, a, a, a, a, a, a, a], 0.8], [[a, c, a, c, a, c, a, c], 1.0]])
	jugador.vida = minf(jugador.vida_max, jugador.vida + 35.0)
	objetivo = ""
	await hablar([["jade", "¡Cazas! Nos tomaron por desertores."], ["byte", "Técnicamente nos robamos una nave."]])
	await volar([[[c, a, c, c, a, c, a, c, c, a], 0.95], [[a, a, a, a, a, a, a, a, a, a], 0.5]])
	if "choque" not in hechos:
		hechos["vuelo_limpio"] = true
		sumar_xp(150, "Vuelo limpio: ni un asteroide")


func _cazadora() -> void:
	_despegar()
	jugador.vida = jugador.vida_max
	var nave := Jefe.aparecer(self, "cazadora", "LA CAZADORA", Mapa5.ESPACIO + Vector3(0, 4, -130))
	nave.quieto = true
	nave.create_tween().tween_property(nave, "position:z", -52.0, 2.0).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	nave.centro_pelea = Mapa5.ESPACIO + Vector3(0, 0, -52)
	nave.refuerzos = [Mapa5.ESPACIO + Vector3(-18, 6, -60), Mapa5.ESPACIO + Vector3(18, -4, -60)]
	await esperar(2.0)
	objetivo = "Derribá a la Cazadora"
	await pelear(nave, [
		["nave", "ALERTA: NAVE CAZADORA. RENDICIÓN RECOMENDADA."],
		["byte", "¿Tiene botón de rendirse?"],
		["jade", "Sí. Lo acabo de romper."]])
	objetivo = ""
	await hablar([
		["nave", "ENTRANDO EN ATMÓSFERA. BIENVENIDOS A KHAR."],
		["byte", "¿Dónde queda Khar?"],
		["jade", "En ningún mapa que yo haya visto. ¡Agarrate!"]])


# ============================================================================
func _intro() -> void:
	await _planos()
	terminar_cine()


func _planos() -> void:
	var campo := await cambiar_escena(Escenas5.Campo.new())
	await mostrar({escena = campo, segundos = 10.0,
		cortes = [[0.0, Vector3(44, 24, 60), Vector3(-6, 0, -20), Vector3(28, 18, 62), Vector3(-6, 2, -20)], [5.6, Vector3(3, 1.2, 50), Vector3(0, 1.5, 58), Vector3(2, 1.3, 48), Vector3(0, 1.5, 56)]],
		texto = "Tres semanas después de la batalla, los campos alrededor de Nova Baires seguían llenos de naves caídas."})
	await mostrar({escena = campo, segundos = 5.0, sonido = "especial",
		camara = [Vector3(8, 2.5, -30), Vector3(-4, 3, -50), Vector3(2, 2, -36), Vector3(-4, 3, -50)], texto = "Casi todas estaban muertas. Casi."})
	await mostrar({escena = campo, camara = [Vector3(5, 3, 64), Vector3(0, 8, 0), Vector3(3, 6, 66), Vector3(0, 14, -10)], titulo = "CAPÍTULO 5", subtitulo = "La nave equivocada", sonido = "oleada", segundos = 4.5})
