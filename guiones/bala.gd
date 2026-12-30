class_name Bala
extends Node3D
## Bala de cualquiera de los dos bandos. Barre con un rayo lo que avanza en cada paso, así nunca se saltea un blanco.

const MUNDO := 1 | 8                  # paredes y puertas
const PUERTA := 8                     # las puertas no cuentan al calcular caminos: se pueden abrir
const JUGADOR := 2
const ENEMIGOS := 4

var juego: Juego
var velocidad := Vector3.ZERO
var danio := 0.0
var del_jugador := false
var rebotes := 0                       # el disco de Ferox salta a otro enemigo
var explota := 0.0                     # radio de la explosión, si explota
var especial := false                  # Tiro Strike: atraviesa a todos los de su camino
var color := Color.WHITE
var _vida := 3.0
var _tocados := {}
var _estela := 0.0


static func crear(en: Juego, desde: Vector3, vel: Vector3, danio_: float, del_jugador_: bool, forma: String) -> Bala:
	var b := Bala.new()
	b.juego = en
	b.velocidad = vel
	b.danio = danio_
	b.del_jugador = del_jugador_
	b.especial = forma == "strike"
	var datos: Array = {
		fusil = [Color("ffb52e"), Vector3(0.09, 0.09, 0.9)],
		plasma = [Color("d050ff"), Vector3(0.2, 0.2, 0.75)],
		fuego = [Color("ff7a1e"), Vector3(0.42, 0.42, 0.42)],
		bola = [Color("ff7a1e"), Vector3(0.5, 0.5, 0.5)],
		acido = [Color("9cff3a"), Vector3(0.5, 0.5, 0.5)],
		laser = [Color("ff3a4a"), Vector3(0.12, 0.12, 1.6)],
		pistola = [Color("8cff96"), Vector3(0.1, 0.1, 0.55)],
		perdigon = [Color("ff8a3c"), Vector3(0.08, 0.08, 0.35)],
		disco = [Color("50ffe0"), Vector3(0.7, 0.08, 0.7)],
		strike = [Color("6af0ff"), Vector3(1.3, 1.3, 3.0)],
	}[forma]
	b.color = datos[0]
	b.rebotes = 2 if forma == "disco" else 0
	b.explota = Ajustes.BOLA_RADIO if forma == "bola" else 0.0
	for k in 2:                         # un núcleo claro adentro de una funda de color
		var m := MeshInstance3D.new()
		var caja := BoxMesh.new()
		caja.size = datos[1] * (1.0 if k == 0 else 0.62) + Vector3(0, 0, 0.0 if k == 0 else datos[1].z * 0.45)
		m.mesh = caja
		m.material_override = Efectos.luz(b.color if k == 0 else b.color.lightened(0.7))
		m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		b.add_child(m)
	b.position = desde
	en.mundo.add_child(b)
	if absf(vel.normalized().y) < 0.99:
		b.look_at(desde + vel)
	b.reset_physics_interpolation()
	return b


func _physics_process(dt: float) -> void:
	_vida -= dt
	if _vida <= 0.0:
		queue_free()
		return
	var hasta := global_position + velocidad * dt
	if especial:
		for e: Node3D in juego.enemigos() + juego.blancos():
			var cerca := Geometry3D.get_closest_point_to_segment(e.centro(), global_position, hasta)
			if not _tocados.has(e) and cerca.distance_to(e.centro()) < Ajustes.RADIO_ESPECIAL:
				_tocados[e] = true
				e.recibir_danio(danio)
	if not del_jugador and juego.hay_muralla(hasta) and not juego.hay_muralla(global_position):
		Efectos.estallar(juego.mundo, hasta, Color("ffcf4a"), 5, 3.0, 0.08)
		queue_free()
		return
	var mascara := MUNDO | (0 if especial else ENEMIGOS if del_jugador else JUGADOR)
	var rayo := PhysicsRayQueryParameters3D.create(global_position, hasta, mascara)
	if rebotes < 2 and not _tocados.is_empty():
		rayo.exclude = _tocados.keys().filter(func(o): return is_instance_valid(o)).map(func(o): return o.get_rid())
	var choque := get_world_3d().direct_space_state.intersect_ray(rayo)
	if choque:
		var quien: Object = choque.collider
		if quien is Jugador and quien.esquivando > 0.0:
			if not _tocados.has(quien):
				_tocados[quien] = true
				quien.esquive_perfecto()
		else:
			if quien is Jugador:
				quien.recibir_danio(danio, global_position - velocidad)
			elif del_jugador and quien.has_method("recibir_danio"):
				quien.recibir_danio(danio)
				juego.hud.marcar_acierto()
				if quien is Enemigo and rebotes > 0 and _rebotar(quien, choque.position):
					return
			Efectos.estallar(juego.mundo, choque.position, color, 6, 3.0, 0.07)
			if explota > 0.0:
				_explotar(quien, choque.position)
			queue_free()
			return
	global_position = hasta
	_estela -= dt
	if _estela <= 0.0 and (especial or color == Color("ff7a1e")):
		_estela = 0.045
		Efectos.estallar(juego.mundo, global_position, color, 3, 1.2, 0.13 if not especial else 0.2, 0.35)


func _explotar(tocado: Object, lugar: Vector3) -> void:
	Efectos.estallar(juego.mundo, lugar, color, 18, 6.0, 0.2, 0.5)
	juego.sonido.sonar(["explosion"], -16.0, 1.5)
	for e: Node3D in juego.enemigos() + juego.blancos():
		if e != tocado and e.centro().distance_to(lugar) < explota:
			e.recibir_danio(danio * 0.6)


## Busca al enemigo más cercano que no haya tocado y sale para ese lado.
func _rebotar(quien: Enemigo, lugar: Vector3) -> bool:
	_tocados[quien] = true
	rebotes -= 1
	var cerca: Enemigo = null
	for e: Enemigo in juego.enemigos():
		if not _tocados.has(e) and e.centro().distance_to(lugar) < 10.0:
			if cerca == null or e.centro().distance_to(lugar) < cerca.centro().distance_to(lugar):
				cerca = e
	if cerca == null:
		return false
	global_position = lugar
	velocidad = (cerca.centro() - lugar).normalized() * velocidad.length()
	Efectos.estallar(juego.mundo, lugar, color, 6, 3.0, 0.07)
	return true
