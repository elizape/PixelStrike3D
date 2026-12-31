class_name Jefe
extends Enemigo
## Jefes de la historia. Los números están en Ajustes.JEFES.
##
## Cada uno tiene su plan: una función `_plan_…` que va contando sus ataques con `await`, como los
## generadores del juego 2D. Los ataques se arman con las piezas de más abajo.

signal paso                             # cada cuadro de física en que puede actuar

var titulo := ""
var vida_max := 1.0
var quieto := false                     # mientras se presenta o habla
var fase := 1
var intocable := false
var cubierto := false                   # con el escudo arriba: de frente no le entra nada
var refuerzos: Array = []               # lugares por donde pide ayuda
var centro_pelea := Vector3.ZERO        # el medio de la arena
var modo := "orbita"                    # orbita, acerca, planta o corre
var acorralado := false                 # Kratos en Khar: sin vida, esperando el golpe final
var rematar := false
var _arranco := false
var _reloj := 0.0
var _turno := 0
var _paso_plan := 0
var _t_plan := 1.0
var _tiros := 0
var _vel_corre := 0.0
var _choco := false
var _cansado := false


static func aparecer(en: Juego, que: String, nombre: String, lugar: Vector3) -> Jefe:
	var j := Jefe.new()
	j.juego = en
	j.tipo = que
	j.titulo = nombre
	j.datos = Ajustes.JEFES[que]
	j._escala = en.escala
	j.vida = j.datos.vida
	j.vida_max = j.vida
	j.position = lugar
	j.centro_pelea = lugar
	en.mundo.add_child(j)
	j.modelo.scale = Vector3.ONE * j.datos.get("tam", 1.4)
	return j


func enojado() -> bool:
	return vida < vida_max / 2.0 or fase > 1


func aturdir(segundos: float) -> void:
	super(segundos * 0.4)


func recibir_danio(cantidad: float) -> void:
	if cubierto and hacia_jugador().dot(-modelo.global_basis.z.normalized()) > -0.1:
		Efectos.estallar(juego.mundo, centro() - modelo.global_basis.z * 1.2, Color("78c8ff"), 8, 4.0, 0.12)
		juego.sonido.en(centro(), Sonido.varios("cosas/escudo", 3), -2.0)
		return
	if intocable or quieto:
		juego.sonido.en(centro(), Sonido.varios("cosas/escudo", 3), -8.0)
		return
	cantidad *= 1.5 if _cansado else 0.3 if juego is Historia and juego.a_oscuras else 1.0
	if tipo in ["sombra", "malgar"] and not rematar and cantidad >= vida:
		vida = 1.0
		acorralado = true
		intocable = true
		quieto = true
		return
	super(cantidad)


func _jefe(dt: float, dist: float, frente: Vector3) -> Vector3:
	if quieto:
		return Vector3.ZERO
	if tipo == "vorr":
		return _vorr(dt, dist, frente)
	if not _arranco:
		_arranco = true
		call("_plan_" + tipo)
	_reloj += dt
	paso.emit()
	match modo:
		"orbita":
			_t_lado -= dt
			if _t_lado <= 0.0:
				_t_lado = randf_range(0.8, 1.8)
				_lado = [-1.0, 1.0].pick_random()
			var rumbo := frente.cross(Vector3.UP) * _lado
			if dist > datos.get("lejos", 15.0) or not _ve_al_jugador():
				rumbo = frente
			elif dist < datos.get("cerca", 6.0):
				rumbo = rumbo - frente * 0.7
			return _rodear(rumbo) * datos.velocidad * (1.25 if enojado() else 1.0)
		"acerca":
			return _rodear(frente) * datos.velocidad * (1.4 if enojado() else 1.15) if dist > 2.2 else Vector3.ZERO
		"vuelo":                                   # en el espacio: acompaña al jugador, con demora
			var meta := juego.jugador.global_position + Vector3(sin(_reloj * 0.7) * 7.0, cos(_reloj * 0.9) * 3.5, 0)
			meta.z = centro_pelea.z
			return (meta - global_position).limit_length(1.0) * datos.velocidad
		"corre":
			_choco = _choco or is_on_wall()
			return _embestida * _vel_corre
	return Vector3.ZERO


# ============================================================================
# Piezas de los ataques
# ============================================================================
func pausa(segundos: float) -> void:
	var fin := _reloj + segundos
	while _reloj < fin:
		await paso


## Cuánto tarda entre ataques: menos cuando está enojado.
func ritmo() -> float:
	return pow(0.8, fase - 1) * (0.8 if vida < vida_max / 2.0 else 1.0)


func hacia_jugador() -> Vector3:
	return ((juego.jugador.global_position - global_position) * Vector3(1, 0, 1)).normalized()


func avisar(color: Color) -> void:
	gritar("ataque", -5.0)
	Efectos.estallar(juego.mundo, centro() + Vector3.UP * 0.5 - modelo.global_basis.z, color, 16, 3.5, 0.15, 0.5)


func tirar(grados := 0.0, forma := "plasma", vel := 0.0) -> void:
	var desde := centro()
	desde.y = minf(desde.y, global_position.y + 2.2)
	var rumbo := (juego.jugador.global_position + Vector3.UP - desde).normalized().rotated(Vector3.UP, deg_to_rad(grados))
	modelo.retroceso = 1.0
	Bala.crear(juego, desde + rumbo * (datos.radio + 0.4), rumbo * (vel if vel else datos.bala), datos.danio, false, forma)
	juego.sonido.disparo(forma, desde, -5.0, 0.8)


func rafaga(cuantos: int, cada: float, forma := "plasma", abre := 0.0) -> void:
	for i in cuantos:
		tirar(randf_range(-abre, abre), forma)
		await pausa(cada)


## Balas en abanico. Los del medio de `hueco` no salen: por ahí se pasa.
func abanico(mitad: int, separa: float, forma := "plasma", hueco := 99, corre := 0.0) -> void:
	for i in range(-mitad, mitad + 1):
		if absi(i - hueco) > 1:
			tirar(i * separa + corre, forma)


## Marca la línea, corre derecho y se da contra lo que haya. Después queda cansado.
func embestir(largo := 24.0, vel := 19.0, aviso := 0.8) -> void:
	modo = "planta"
	_embestida = hacia_jugador()
	_estado = MARCA
	_marcar_linea(largo)
	_linea.scale.x = datos.radio * 1.2
	gritar("ataque")
	await pausa(aviso * ritmo())
	_estado = CORRE
	_choco = false
	_vel_corre = vel
	modo = "corre"
	var fin := _reloj + largo / vel
	while _reloj < fin and not _choco:
		await paso
	if _choco:
		juego.jugador.sacudir(14.0)
		juego.sonido.sonar(["explosion"], -10.0, 0.7)
	modo = "planta"
	_estado = BUSCA
	if is_instance_valid(_linea):
		_linea.queue_free()


## Salta hasta donde está el jugador y al caer abre una onda.
func saltar(radio := 3.6, danio_onda := 0.0) -> void:
	modo = "planta"
	var destino := juego.jugador.global_position
	destino.y = global_position.y
	var de := global_position
	Peligro.circulo(juego, destino, radio, 1.0, datos.contacto)
	gritar("ataque")
	_estado = MARCA                                # en el aire no lastima por contacto
	var t0 := _reloj
	while _reloj - t0 < 1.0:
		var k := _reloj - t0
		global_position = de.lerp(destino, k) + Vector3.UP * sin(k * PI) * 7.0
		velocity.y = 0.0
		await paso
	global_position = destino
	_estado = BUSCA
	juego.jugador.sacudir(20.0)
	juego.sonido.en(destino, ["explosion"], -1.0, 0.6)
	if danio_onda > 0.0:
		Peligro.onda(juego, destino, 18.0, danio_onda)


func cansarse(segundos: float) -> void:
	modo = "planta"
	_cansado = true
	Efectos.estallar(juego.mundo, centro() + Vector3.UP * 1.5, Color("82f0ff"), 10, 2.0, 0.12, segundos)
	await pausa(segundos)
	_cansado = false
	modo = "orbita"


func llamar(tipos: Array, tope := 3) -> void:
	if refuerzos.is_empty() or juego.quedan() > tope:
		return
	for que: String in tipos:
		juego.lanzar(que, refuerzos.pick_random())


## Meteoros: la mitad cae cerca del jugador.
func lluvia(cuantos: int, cada: float, radio := 14.0) -> void:
	for i in cuantos:
		var medio := juego.jugador.global_position if i % 2 == 0 else centro_pelea
		var abre := 3.0 if i % 2 == 0 else radio
		var lugar := medio + Vector3(randf_range(-abre, abre), 0, randf_range(-abre, abre))
		lugar.y = juego.jugador.global_position.y
		Peligro.meteoro(juego, lugar, 2.6, 1.35, datos.danio * 1.3)
		await pausa(cada)


## Franjas paralelas en la dirección del jugador; entre una y otra queda lugar.
func franjas(cuantas: int, ancho: float, separa: float, largo := 34.0, aviso := 1.1, color := Color("ff5a1f"), dura := 0.0) -> void:
	var d := hacia_jugador()
	var costado := d.cross(Vector3.UP)
	var corre := randf_range(-0.5, 0.5) * separa
	for i in cuantas:
		var c := costado * ((i - (cuantas - 1) / 2.0) * separa + corre)
		var de := global_position + c - d * 3.0
		Peligro.franja(juego, de, de + d * largo, ancho, aviso, datos.danio * 1.3, dura, color)


# ============================================================================
# Planes
# ============================================================================
## Vorr: se mueve de costado, tira ráfagas, abre un abanico y cada tanto pide refuerzos.
func _vorr(dt: float, dist: float, frente: Vector3) -> Vector3:
	_t_plan -= dt
	match _paso_plan:
		0:                                      # camina buscando ángulo
			if _t_plan <= 0.0 and _ve_al_jugador():
				_turno += 1
				_paso_plan = 2 if _turno % 3 == 0 else 1
				_tiros = (5 if enojado() else 3) if _paso_plan == 1 else (2 if enojado() else 1)
				_t_plan = 0.55
				avisar(Color("ff4a4a") if _paso_plan == 2 else Color("00f0f0"))
				if _turno % 4 == 0:
					llamar(["raptor", "zyrak"] if enojado() else ["raptor"], 2)
				return Vector3.ZERO
			_t_lado -= dt
			if _t_lado <= 0.0:
				_t_lado = randf_range(0.8, 1.8)
				_lado = [-1.0, 1.0].pick_random()
			var rumbo := frente.cross(Vector3.UP) * _lado
			if dist > 15.0 or not _ve_al_jugador():
				rumbo = frente
			elif dist < 6.0:
				rumbo = rumbo - frente * 0.7
			return _rodear(rumbo) * datos.velocidad * (1.3 if enojado() else 1.0)
		1:                                      # ráfaga: seguí moviéndote
			if _t_plan <= 0.0:
				tirar()
				_tiros -= 1
				_t_plan = 0.2
				if _tiros <= 0:
					_descansar()
		2:                                      # abanico: siempre deja huecos, o esquivalo
			if _t_plan <= 0.0:
				abanico(4, 13.0, "plasma", 99, 6.5 if _tiros == 1 else 0.0)
				_tiros -= 1
				_t_plan = 0.6
				if _tiros <= 0:
					_descansar()
	return Vector3.ZERO


func _descansar() -> void:
	_paso_plan = 0
	_t_plan = datos.cadencia * (0.7 if enojado() else 1.0)


## Madre Crawler: escupe un muro de ácido con un solo hueco, aplasta y llama a sus crías.
func _plan_madre() -> void:
	while true:
		_turno += 1
		modo = "acerca"
		await pausa(1.6 * ritmo())
		modo = "planta"
		avisar(Color("9cff3a"))
		await pausa(0.7)
		for i in 2 if enojado() else 1:
			abanico(8, 7.5, "acido", randi_range(-4, 4))
			await pausa(0.9)
		if _turno % 2 == 0:
			await saltar(4.4, datos.danio)
			await cansarse(1.6)
		if _turno % 3 == 0:
			llamar(["crawler", "crawler"], 2)
		if enojado() and _turno % 2:
			for i in 5:                              # charcos de ácido
				var p := juego.jugador.global_position + Vector3(randf_range(-6, 6), 0, randf_range(-6, 6))
				Peligro.circulo(juego, p, 2.0, 1.0, datos.danio, 3.5, Color("9cff3a"))
				await pausa(0.25)


## Zyrak Alfa: embiste una y otra vez. Cuando se cansa es el momento de pegarle.
func _plan_alfa() -> void:
	while true:
		_turno += 1
		modo = "orbita"
		await pausa(0.9 * ritmo())
		for i in 3 if enojado() else 2:
			await embestir(26.0, 24.0, 0.75)
			await pausa(0.2)
		await cansarse(2.2)
		if _turno % 2 == 0:
			modo = "planta"
			avisar(Color("20c8ff"))
			await pausa(0.5)
			abanico(5, 14.0)
			await pausa(0.5)
			llamar(["zyrak", "zyrak"], 2)


## Kratos: los ataques del 2D (bolas, filas, lluvia, embestida y erupción), más duros en cada fase.
func _plan_kratos() -> void:
	var ultimo := ""
	while true:
		modo = "orbita"
		await pausa(1.1 * ritmo())
		var cual: String = ["bolas", "filas", "lluvia", "embestida", "erupcion"].filter(func(a): return a != ultimo).pick_random()
		ultimo = cual
		await _ataque(cual)


func _ataque(cual: String) -> void:
	modo = "planta"
	avisar(Color("ff7a1e"))
	await pausa(0.45)
	match cual:
		"bolas":
			for i in 2 + fase:
				abanico(1 + mini(fase, 2), 16.0, "fuego", 99, randf_range(-6, 6))
				await pausa(0.55)
		"filas":
			for i in fase:
				franjas(6, 2.6, 6.2, 40.0, 1.15, Color("ff5a1f"), 0.6)
				await pausa(1.5)
		"lluvia":
			modo = "orbita"
			await lluvia(6 + 3 * fase, 0.42 - 0.06 * fase)
			await pausa(0.6)
		"embestida":
			for i in 1 + fase / 2:
				await embestir(30.0, 22.0, 0.85)
			await cansarse(1.7)
		"erupcion":
			for i in fase:
				await saltar(3.8, datos.danio * 1.2)
				await pausa(0.5)
			await cansarse(1.2)


## La Cazadora: ráfagas desde los dos cañones y una cortina de balas con un hueco.
func _plan_cazadora() -> void:
	modo = "vuelo"
	while true:
		_turno += 1
		await pausa(0.9 * ritmo())
		for i in 5 if enojado() else 4:
			for lado in [-4.0, 4.0]:
				var desde := global_position + Vector3(lado, 0, 6)
				var rumbo := (juego.jugador.global_position + Vector3.UP * 0.9 - desde).normalized()
				Bala.crear(juego, desde, rumbo * datos.bala, datos.danio, false, "plasma")
			juego.sonido.sonar(["rifle_4"], -10.0, 0.7)
			await pausa(0.24)
		await pausa(0.9 * ritmo())
		var j := juego.jugador
		var hueco := (j.global_position + Vector3(randf_range(-7, 7), randf_range(-4, 4), 0)).clamp(j.ventana.position, j.ventana.end)
		var medio := j.ventana.get_center()
		avisar(Color("ff4a4a"))
		juego.sonido.sonar(["oleada"], -8.0, 1.4)
		await pausa(0.6)
		for x in range(-24, 25, 4):
			for y in range(-12, 13, 4):
				var p := Vector3(medio.x + x, medio.y + y + 0.9, global_position.z + 7.0)
				if Vector2(p.x - hueco.x, p.y - 0.9 - hueco.y).length() > 5.5:
					Bala.crear(juego, p, Vector3(0, 0, 20.0), datos.danio * 1.4, false, "laser")
		await pausa(1.4 * ritmo())
		if _turno % 2 == 0:
			llamar(["caza", "caza"] if enojado() else ["caza"], 2)


func cubrirse(si: bool) -> void:
	cubierto = si
	if not _placa:
		poner_placa(1.9, 2.4)
	_placa.visible = si


## Drax: embiste detrás del escudo. Lo baja para disparar; si no, hay que pegarle por la espalda.
func _plan_drax() -> void:
	while true:
		_turno += 1
		cubrirse(true)
		modo = "acerca"
		await pausa(1.3 * ritmo())
		for i in 2 if enojado() else 1:
			await embestir(26.0, 20.0, 0.8)
			await pausa(0.25)
		cubrirse(false)
		await cansarse(1.4)
		for i in 3:
			await rafaga(3, 0.18)
			await pausa(0.6 * ritmo())
		if enojado():
			abanico(4, 13.0)
			await pausa(0.5)
		if _turno % 2 == 0:
			llamar(["guardia"], 1)


## Sarn: desaparece, aparece en otro lado, tira en abanico y marca franjas de láser.
func _plan_sarn() -> void:
	modo = "planta"
	while true:
		_turno += 1
		Efectos.estallar(juego.mundo, centro(), Color("d2bec8"), 34, 6.0, 0.16)
		juego.sonido.sonar(["esquive"], -4.0, 0.7)
		intocable = true
		_estado = MARCA                           # mientras no está, no lastima
		visible = false
		await pausa(0.55)
		global_position = _otro_lugar(5.5, 13.0)
		reset_physics_interpolation()
		visible = true
		intocable = false
		_estado = BUSCA
		var d := hacia_jugador()
		modelo.rotation.y = atan2(-d.x, -d.z)
		Efectos.estallar(juego.mundo, centro(), Color("d2bec8"), 34, 6.0, 0.16)
		modo = "orbita"
		await pausa(0.55 * ritmo())
		for i in 3 if enojado() else 2:
			abanico(2 if enojado() else 1, 11.0)
			await pausa(0.45)
		if _turno % 2 == 0:
			modo = "planta"
			avisar(Color("ff4a5a"))
			franjas(5 if enojado() else 4, 2.2, 5.5, 40.0, 1.1, Color("ff4a5a"))
			await pausa(1.4)
			modo = "orbita"
		if _turno % 4 == 0:
			llamar(["dron"], 1)
		await pausa(1.1 * ritmo())


## Un punto de la arena por donde se pueda caminar, a esa distancia del jugador.
func _otro_lugar(de: float, a: float) -> Vector3:
	var mapa_nav := get_world_3d().navigation_map
	for i in 20:
		var p := juego.jugador.global_position + Vector3.FORWARD.rotated(Vector3.UP, randf() * TAU) * randf_range(de, a)
		p.y = centro_pelea.y
		var q := NavigationServer3D.map_get_closest_point(mapa_nav, p)
		if q.distance_to(p) < 0.6:
			return q + Vector3.UP * 0.05
	return centro_pelea


## Kratos en su tierra: lo de siempre, más clones y apagones.
func _plan_sombra() -> void:
	var ultimo := "apagon"
	while true:
		modo = "orbita"
		await pausa(1.0 * ritmo())
		var cual: String = ["bolas", "filas", "embestida", "erupcion", "clones", "apagon"].filter(func(a): return a != ultimo).pick_random()
		ultimo = cual
		match cual:
			"clones":
				await _clones()
			"apagon":
				await _apagon()
			_:
				await _ataque(cual)


## Varios Kratos alrededor, tirando por turno. Los falsos son de humo.
func _clones() -> void:
	juego.sonido.sonar(["esquive"], -2.0, 0.6)
	modo = "planta"
	var giro := randf() * TAU
	var lugares: Array = []
	for i in 2 + fase:
		var p := centro_pelea + Vector3(0, 0, -11).rotated(Vector3.UP, giro + i * TAU / (2 + fase))
		lugares.append(NavigationServer3D.map_get_closest_point(get_world_3d().navigation_map, p) + Vector3.UP * 0.05)
	Efectos.estallar(juego.mundo, centro(), Color("a05aff"), 40, 7.0, 0.2)
	global_position = lugares[0]
	reset_physics_interpolation()
	var falsos: Array = []
	for i in range(1, lugares.size()):
		var m := Modelo.new("sombra")
		juego.mundo.add_child(m)
		m.position = lugares[i]
		m.scale = modelo.scale
		m.holograma(Color("a05aff"))
		falsos.append(m)
		Efectos.estallar(juego.mundo, m.position + Vector3.UP * 2, Color("a05aff"), 24, 6.0, 0.2)
	await pausa(0.8)
	for vuelta in 2 + fase:
		for n: Node3D in [self] + falsos:
			var d := juego.jugador.global_position - n.global_position
			(modelo if n == self else n).rotation.y = atan2(-d.x, -d.z)
			var desde := n.global_position + Vector3.UP * 2.0
			var rumbo := (juego.jugador.global_position + Vector3.UP - desde).normalized()
			Bala.crear(juego, desde + rumbo * 1.5, rumbo * datos.bala, datos.danio, false, "fuego")
			juego.sonido.sonar(["fuego_1", "fuego_2"], -10.0, 0.7)
			await pausa(0.3)
		await pausa(0.35)
	for m: Modelo in falsos:
		Efectos.estallar(juego.mundo, m.position + Vector3.UP * 2, Color("6a3aa0"), 24, 5.0, 0.2)
		m.queue_free()


## Corta la luz y embiste. A oscuras casi no le entra nada: hay que prender un reflector.
func _apagon() -> void:
	juego.apagar_luz(true)
	modo = "orbita"
	await pausa(1.0)
	for i in 3 + fase:
		await embestir(24.0, 17.0, 0.9)
		await pausa(0.5)
		if not juego.a_oscuras:
			Efectos.fogonazo(juego.mundo, centro(), Color.WHITE)
			await cansarse(3.0)
			return
	juego.apagar_luz(false)
	await cansarse(1.0)


# ----------------------------------------------------------------------------
# Abaddon
# ----------------------------------------------------------------------------
## Los que ya se llevaron: [cómo los llama, qué ataque deja ese nombre]
const LISTA := [["Ubor de Talmat, el de las lanzas.", "lanzas"], ["Ninna de Oriel, la reina de las estrellas.", "estrellas"],
	["Varro, el del martillo.", "martillo"], ["Dusk de Karn, señor de las jaurías.", "jauria"], ["Los reyes gemelos de Issil. Gritaron a la vez.", "gritos"]]
const LISTA_NUESTRA := [["Byte Hunter.", "tiro"], ["Jade.", "pulso"], ["Bellum.", "muralla"], ["Arno Brandt.", "martillo"], ["Waldo Klein.", "gritos"]]

var lista := LISTA
var con_lista := true


## Skarn lee un nombre y pelea con lo que ese nombre sabía hacer. Sin la lista queda a los manotazos.
func _plan_skarn() -> void:
	var orden_ := range(lista.size())
	orden_.shuffle()
	while true:
		modo = "orbita"
		await pausa(1.0 * ritmo())
		if not con_lista:
			await embestir(24.0, 20.0, 0.75)
			await rafaga(4, 0.2, "fuego", 5.0)
			await cansarse(1.8)
			continue
		var cual: Array = lista[orden_[_turno % orden_.size()]]
		_turno += 1
		if juego is Historia:
			juego.radio("skarn", "«" + cual[0] + "»")
		juego.sonido.sonar(["oleada"], -10.0, 0.6)
		modo = "planta"
		avisar(Color("ffcf4a"))
		modelo.retroceso = 1.0
		await pausa(0.8 * ritmo())
		await _nombre(cual[1])
		if _turno % 3 == 0:
			await cansarse(1.8)


func _nombre(cual: String) -> void:
	match cual:
		"lanzas":
			for i in 2 if enojado() else 1:
				franjas(6, 1.4, 4.2, 40.0, 1.0, Color("ffcf4a"))
				await pausa(1.2)
		"estrellas":
			modo = "orbita"
			await lluvia(9 if enojado() else 6, 0.32)
		"martillo":
			for i in 2 if enojado() else 1:
				await saltar(3.8, datos.danio)
				await pausa(0.5)
		"jauria":
			llamar(["diablillo", "diablillo", "diablillo"] + (["diablillo", "diablillo"] if enojado() else []), 3)
			await rafaga(3, 0.3)
		"gritos":
			for i in 3 if enojado() else 2:
				Peligro.onda(juego, global_position, 22.0, datos.danio, 10.0, Color("ffcf4a"))
				await pausa(0.75)
				abanico(5, 14.0, "fuego", randi_range(-3, 3), 7.0 * (i % 2))
				await pausa(0.6)
		"tiro":                                     # como el Tiro Strike: una línea ancha que atraviesa todo
			for i in 3 if enojado() else 2:
				var d := hacia_jugador()
				Peligro.franja(juego, global_position, global_position + d * 36.0, 3.0, 0.85, datos.danio * 1.6, 0.0, Color("6af0ff"))
				await pausa(1.0)
		"pulso":
			for i in 3:
				Peligro.onda(juego, global_position, 24.0, datos.danio, 12.0, Color("8cff96"))
				await pausa(0.7)
		"muralla":
			cubrirse(true)
			modo = "acerca"
			for i in 4:
				abanico(2, 8.0, "fuego")
				await pausa(0.7)
			cubrirse(false)
			await cansarse(1.2)


## Rey Malgar. Fase 1: sentado, invita. Fase 2: se levanta con trono y todo. Fase 3: sobre la lava.
func _plan_malgar() -> void:
	var ultimo := ""
	while true:
		modo = "planta" if fase == 1 else "orbita"
		await pausa(1.2 * ritmo())
		var puede := ["monedas", "platos", "filas"] + (["invitados"] if refuerzos else [])
		if fase > 1:
			puede = ["monedas", "filas", "embestida", "maza", "platos"] + (["invitados"] if refuerzos and fase == 2 else [])
		var cual: String = puede.filter(func(a): return a != ultimo).pick_random()
		ultimo = cual
		modo = "planta"
		avisar(Color("ffcf4a"))
		await pausa(0.5)
		match cual:
			"monedas":
				for i in 2 + fase:
					abanico(6, 11.0, "fuego", randi_range(-4, 4), 5.5 * (i % 2))
					await pausa(0.7 * ritmo())
			"platos":
				await lluvia(6 + 2 * fase, 0.36, 11.0)
			"filas":
				for i in fase:
					franjas(6, 2.4, 6.0, 44.0, 1.15, Color("ff5a1f"), 0.5)
					await pausa(1.4)
			"invitados":
				llamar(["diablillo", "diablillo", "diablillo", "brujo"] if fase == 1 else ["cornudo"], 2)
			"embestida":
				await embestir(26.0, 19.0, 0.95)
				await cansarse(2.0)
			"maza":
				for i in fase:
					await saltar(4.6, datos.danio)
					await pausa(0.55)
				await cansarse(1.4)
