class_name Capitulo3
extends Historia
## Capítulo 3: La jauría. El puente está cortado en los dos niveles: hay que ir bajando y subiendo.

var mapa: Mapa3
var _movido := false


func _init() -> void:
	numero = 3
	con_escala = 3
	nombre = "La jauría"
	fondo = -1.5
	tramos = [_puente, _estampida, _trampa, _alfa]
	inicios = [[Vector3(0, 12.05, 78), 0.0], [Vector3(0, 4.05, -73), 0.0], [Vector3(0, 12.05, -146), 0.0], [Vector3(0, 12.05, -180), 0.0]]


func _escenario() -> Node3D:
	mapa = Mapa3.new()
	return mapa


## Hasta la isla: cruzar por arriba, bajar por la calzada caída y mover el vagón que tapa el hueco.
func _puente() -> void:
	acompanar("jade")
	cristales_en([Vector3(-22, 12, 78), Vector3(22, 12, 58), Vector3(-7, 12, 20), Vector3(7, 4, 8), Vector3(-7, 4, 8), Vector3(15.5, 7.5, -24), Vector3(-7, 4, -36)])
	corazones([Vector3(7, 12, 14), Vector3(-7, 4, -32), Vector3(7, 4, -66)])
	barriles([Vector3(-2, 12, 44), Vector3(7, 12, 30), Vector3(-7, 12, 8), Vector3(3, 4, -28), Vector3(-6, 4, -56), Vector3(4, 4, -61)])
	apostar([["raptor", Vector3(5, 12.05, 52)], ["zyrak", Vector3(-3, 12.05, 32)], ["crawler", Vector3(3, 12.05, 18)], ["raptor", Vector3(-6, 12.05, 6)],
		["raptor", Vector3(4, 4.05, -20)], ["raptor", Vector3(14, 7.55, -28)], ["zyrak", Vector3(-4, 4.05, -34)]])
	await hablar([
		["jade", "Byte, ¿hace cuánto hablás con Central?"],
		["byte", "Desde que cayó el escuadrón. ¿Por qué?"],
		["jade", "Por nada. Todavía."]])
	await llegar(Vector3(0, 12, 6), 6.0, "Cruzá el puente Ocaso")
	radio("jade", "La calzada se cortó, pero cayó sobre las vías. Bajemos por ahí.")
	await llegar(Vector3(0, 4, -22), 5.0, "Bajá a las vías")
	radio("byte", "Falta un pedazo de puente. Ese vagón playo entra justo. Los cambios se mueven desde la cabina.")
	await usar_todos([[Mapa3.PALANCA, "mover el vagón", func(): _movido = true]], "Subí a la cabina de señales y mové el vagón")
	mapa.mover_plataforma()
	sonido.sonar(["explosion"], -14.0, 0.5)
	objetivo = ""
	await esperar(1.2)
	lanzar("raptor", Vector3(-3, 4.05, -26))
	lanzar("zyrak", Vector3(3, 4.05, -14))
	await llegar(Vector3(0, 4, -50), 3.0, "Cruzá por arriba del vagón")
	await romper(balizas([[Mapa3.BALIZA_1, ["raptor", "zyrak"]]]), "Destruí la baliza")
	objetivo = "Limpiá las vías"
	await hasta(func(): return quedan() == 0)
	await llegar(Vector3(0, 4, -74), 4.0, "Seguí hasta la isla")


## La jauría corre por el nivel donde está el jugador: se puede cambiar de nivel o buscar la fila libre.
func _estampida() -> void:
	acompanar("jade")
	mapa.plataforma.position.z = -42.0
	cristales_en([Vector3(-28, 4, -98), Vector3(28, 4, -74), Vector3(-7, 12, -30), Vector3(7, 12, -60), Vector3(7, 4, -146)])
	corazones([Vector3(-24, 4, -90), Vector3(24, 4, -84), Vector3(-12, 4, -131)])
	apostar([["raptor", Vector3(-20, 4.05, -92)], ["raptor", Vector3(12, 4.05, -80)], ["crawler", Vector3(16, 12.05, -98)]])
	await llegar(Vector3(4, 12, -99), 4.0, "Subí otra vez a la calzada")
	objetivo = ""
	await esperar(0.5)
	jugador.sacudir(40.0)
	await hablar([
		["jade", "Decime que ese ruido es un trueno."],
		["byte", "No es un trueno."],
		["jade", "¡ESTAMPIDA! ¡Siempre hay una fila libre! ¡Buscala o abrite paso a tiros!"]])
	objetivo = "¡ESTAMPIDA! Buscá la fila libre, o cambiá de nivel por la escalera del costado"
	var fin := reloj + 22.0
	while reloj < fin:
		var nivel := Mapa3.ABAJO if jugador.global_position.y < 9.0 else Mapa3.ARRIBA
		await estampida(4.0, Mapa3.filas(nivel), 0.8)
	objetivo = ""
	await hasta(func(): return quedan() == 0)
	await hablar([
		["byte", "¿Estás entera?"],
		["jade", "Entera y ofendida. Sigamos."]])
	corazones([Vector3(-6, 12, -112), Vector3(6, 12, -118)])
	barriles([Vector3(-3, 12, -122), Vector3(4, 12, -134)])
	for t in [["crawler", Vector3(-4, 12.05, -136)], ["raptor", Vector3(5, 12.05, -140)], ["zyrak", Vector3(0, 12.05, -143)]]:
		lanzar(t[0], t[1])
		await esperar(0.8)
	await llegar(Vector3(0, 12, -147), 3.5, "Terminá de cruzar")
	await hasta(func(): return quedan() == 0)


func _trampa() -> void:
	acompanar("jade")
	mapa.plataforma.position.z = -42.0
	cristales_en([Vector3(-31, 12, -155), Vector3(31, 12, -156), Vector3(-26, 15, -170), Vector3(31, 12, -216)])
	corazones([Vector3(28, 12, -168), Vector3(-31, 12, -190), Vector3(0, 12, -212)])
	barriles([Vector3(-14, 12, -167), Vector3(14, 12, -169), Vector3(20, 12, -184), Vector3(-24, 12, -181)])
	apostar([["raptor", Vector3(-22, 12.05, -164)], ["raptor", Vector3(23, 12.05, -168)]])
	await romper(balizas([[Mapa3.BALIZAS_FUERTE[0], ["raptor"]], [Mapa3.BALIZAS_FUERTE[1], ["crawler", "zyrak"]]]), "Destruí las dos balizas")
	objetivo = "Limpiá el fuerte"
	await hasta(func(): return quedan() == 0)
	await llegar(Vector3(0, 12, -188), 4.0, "Andá al punto de encuentro")
	objetivo = ""
	var kratos := Modelo.new("kratos")
	kratos.scale = Vector3.ONE * 5.0
	kratos.position = Vector3(0, 12, -214)
	kratos.rotation.y = PI
	kratos.visible = false
	mundo.add_child(kratos)
	kratos.poner_postura("firme")
	kratos.holograma(Color("ff6a4a"))
	mirarse(aliados[0])
	await hablar([
		["byte", "Central, estamos en el punto de encuentro. No hay nadie."],
		["central", "Perfecto. Quédense exactamente ahí."],
		["jade", "Byte, descifré el transmisor. La señal de Central sale de la nave nodriza."],
		["byte", "¿Qué?"],
		["jade", "Central cayó el primer día. Todo este tiempo estuviste hablando con..."]])
	kratos.visible = true
	actores["kratos"] = kratos
	sonido.sonar(["especial"], -4.0, 0.6)
	await hablar([["kratos", "Conmigo. Qué bien seguís las órdenes, soldado."]])
	hechos["traicion"] = true
	actores.erase("kratos")
	kratos.queue_free()


func _alfa() -> void:
	acompanar("jade")
	mapa.plataforma.position.z = -42.0
	corazones([Vector3(-28, 12, -196), Vector3(28, 12, -190), Vector3(0, 12, -220)])
	barriles([Vector3(-10, 12, -212), Vector3(12, 12, -210)])
	objetivo = ""
	Efectos.portal(mundo, Mapa3.FUERTE + Vector3(0, 0, -6), jugador.global_position, Color("20c8ff"), 1.0)
	await esperar(0.9)
	var alfa := Jefe.aparecer(self, "alfa", "ZYRAK ALFA", Mapa3.FUERTE)
	alfa.refuerzos = Mapa3.PORTALES
	sonido.sonar(["bestias/alfa_aviso"], 0.0)
	objetivo = "Derrotá a la Zyrak Alfa"
	await pelear(alfa, [
		["kratos", "Te traje hasta acá para que mi jauría coma bien. Alfa: a cenar."],
		["jade", "¡Marca la fila antes de embestir! ¡Corréte y pegale cuando vuelva cansado!"],
		["byte", "Kratos, cuando termine con tu perro voy por vos."]])
	objetivo = ""
	mirarse(aliados[0])
	await hablar([
		["byte", "Todo lo que hice... lo hice porque él me lo ordenó."],
		["jade", "No. Él te mandó a morir tres veces. Lo de seguir vivo fue idea tuya."],
		["byte", "Todavía tenemos el mapa de la nave."],
		["jade", "Y él todavía cree que le tenemos miedo. Vamos a terminar esto."]])


# ============================================================================
func _intro() -> void:
	await _planos()
	terminar_cine()


func _planos() -> void:
	var puente := await cambiar_escena(Escenas3.Puente.new())
	await mostrar({escena = puente, segundos = 8.5,
		cortes = [[0.0, Vector3(70, 30, 60), Vector3(0, 20, -40), Vector3(58, 24, 74), Vector3(0, 18, -30)], [4.6, Vector3(2.8, 13.0, 66), Vector3(-0.2, 13.2, 74), Vector3(1.8, 13.4, 62), Vector3(-0.2, 13.3, 72)]],
		texto = "Por primera vez en días, Byte Hunter no caminaba solo."})
	await mostrar({escena = puente, segundos = 6.0, sonido = "zyrak",
		camara = [Vector3(9, 13.4, -166), Vector3(-2, 13, -178), Vector3(3, 12.9, -168), Vector3(-1, 13.2, -178)],
		texto = "Del otro lado del puente, la jauría había olido sangre."})
	if _saltando:
		return
	var trono := await cambiar_escena(Escenas1.Trono.new())
	trono.actores.vorr.visible = false
	trono.actor("bestia", "zyrak", Vector3(2.6, 0, 1.4), 20, "", 1.5)
	await mostrar({escena = trono, dialogo = [["kratos", "Dos ya son un problema. Que crucen el puente."], ["kratos", "Y suelten a la jauría."]]})
	if _saltando:
		return
	puente = await cambiar_escena(Escenas3.Puente.new())
	await mostrar({escena = puente, camara = [Vector3(5, 15, 88), Vector3(0, 18, 20), Vector3(3, 19, 90), Vector3(0, 24, 10)], titulo = "CAPÍTULO 3", subtitulo = "La jauría", sonido = "zyrak", segundos = 4.5})
