class_name Escenas9
extends RefCounted


## Las dos reposeras. Sobre el mapa de verdad.
class Playa extends Escena:
	var _t_cae := 0.0
	var _roja := false

	func _armar() -> void:
		juego.mundo.visible = false
		var r := Mapa9.REPOSERAS
		actor("byte", "byte_playa", r + Vector3(-0.7, 0.42, 0), -90, "sentado")
		actor("jade", "jade_playa", r + Vector3(-0.7, 0.42, 2.2), -90, "sentado")
		tomas = {"" = [Vector3(-5.2, 1.7, 93), Vector3(-10.6, 1.1, 93.1)], byte = [Vector3(-7.6, 1.5, 90.8), Vector3(-10.7, 1.25, 92)], jade = [Vector3(-7.6, 1.6, 95.6), Vector3(-10.7, 1.25, 94.2)],
			brandt = [Vector3(-8.7, 1.25, 91.3), Vector3(-10.7, 1.15, 92)], voz = [Vector3(-9.2, 1.2, 91.5), Vector3(-10.8, 1.1, 92)]}

	func rojo() -> void:
		_roja = true
		juego.mapa.enrojecer()
		for a: Modelo in actores.values():
			a.poner_postura("firme")
			a.position += Vector3(1.6, -0.42, 0)
			a.rotation.y = 0.0

	func _mover(_dt: float) -> void:
		if not _roja:
			return
		_t_cae -= _dt
		if _t_cae <= 0.0:
			_t_cae = 0.4
			var meta := Vector3(randf_range(-30, 40), 0, randf_range(-60, 40))
			var p := malla(Peligro._malla_meteoro(), meta + Vector3(20, 90, -30), 1.8)
			p.rotation = Vector3(-0.3, 0, -0.2)
			var tw := p.create_tween()
			tw.tween_property(p, "position", meta, 1.3)
			tw.tween_callback(func():
				boom(meta, 2.0)
				p.queue_free())

	func _exit_tree() -> void:
		juego.mundo.visible = true


## Skarn se lleva al presidente y Brandt se agarra del portal.
class Portal extends Escena:
	const CENTRO := Vector3(2, 3.0, -129)
	var _aro: Array = []
	var _abre := 1.0
	var _cierra := false
	var _agarrado := false

	func _armar() -> void:
		for k in 3:
			for i in 28:
				var b := _bloque(Vector3.ZERO, Vector3(0.55, 0.55, 0.4), _color([Color("ff5a2a"), Color("ffb03a"), Color("8a1a2a")][k], true))
				b.set_meta("k", k)
				b.set_meta("a", i * TAU / 28)
				_aro.append(b)
		var fondo := _bloque(CENTRO + Vector3(0, 0, -0.3), Vector3(5.0, 5.0, 0.1), _color(Color("1a0408"), true))
		fondo.set_meta("k", -1)
		_aro.append(fondo)
		lampara(CENTRO + Vector3(0, 0, 2.5), Color("ff6a3a"), 18, 3.0)
		actor("skarn", "skarn", Vector3(3.8, 0, -126.6), 160, "", 1.4)
		actor("klein", "klein", Vector3(2.4, 0.5, -126.4), 180, "firme")
		actor("brandt", "brandt", Vector3(-3.6, 0, -120), 330).set_meta("paso", 0.0)
		actor("byte", "byte", Vector3(-2.4, 0, -115.4), 0)
		actor("jade", "jade", Vector3(0.6, 0, -114.4), 0)
		actor("bellum", "bellum", Vector3(5.0, 0, -114.8), 10)
		actor("ferox", "ferox", Vector3(3.0, 0, -113.6), 0)
		tomas = {"" = [Vector3(9, 3.4, -116), Vector3(1.5, 1.8, -123)], skarn = [Vector3(2.4, 2.2, -122.0), Vector3(3.8, 2.3, -126.6)], klein = [Vector3(1.6, 2.1, -123), Vector3(2.4, 1.9, -126.4)],
			brandt = [Vector3(-0.6, 2.2, -123.4), Vector3(1.0, 1.7, -127.0)], byte = [Vector3(-1.8, 1.7, -118.6), Vector3(-2.4, 1.5, -115.4)], jade = [Vector3(1.2, 1.7, -117.6), Vector3(0.6, 1.5, -114.4)],
			bellum = [Vector3(4.2, 1.7, -118), Vector3(5, 1.5, -114.8)], ferox = [Vector3(2.4, 1.7, -116.8), Vector3(3, 1.5, -113.6)]}

	func agarrarse() -> void:
		_agarrado = true
		var b: Modelo = actores.brandt
		b.set_meta("paso", 6.0)
		var tw := b.create_tween()
		tw.tween_property(b, "position", Vector3(1.0, 0.4, -127.2), 1.4)
		tw.tween_callback(func():
			b.set_meta("paso", 0.0)
			b.rotation.y = deg_to_rad(200)                   # de espaldas al portal, agarrado con las dos manos
			b.poner_postura("firme")
			b.piezas.brazo_d.rotation = Vector3(0.3, 0, 2.2)
			b.piezas.brazo_i.rotation = Vector3(0.3, 0, -2.2))

	func cerrar() -> void:
		_cierra = true
		boom(CENTRO, 1.2)

	func _mover(dt: float) -> void:
		if _cierra:
			_abre = maxf(0.0, _abre - dt * 0.7)
			for q in ["skarn", "klein", "brandt"]:
				if actores.has(q):
					actores[q].position = actores[q].position.lerp(CENTRO + Vector3.DOWN, dt * 4.0)
					actores[q].scale = Vector3.ONE * _abre * (1.4 if q == "skarn" else 1.0) + Vector3.ONE * 0.001
			if _abre <= 0.0:
				for b in _aro:
					b.visible = false
				for q in ["skarn", "klein", "brandt"]:
					if actores.has(q):
						actores[q].queue_free()
						actores.erase(q)
				if not has_meta("papel"):
					set_meta("papel", true)
					_bloque(Vector3(2, 0.06, -126), Vector3(0.28, 0.05, 0.16), _color(Color("ffcf4a"), true)).rotation.y = 0.5
		for b: MeshInstance3D in _aro:
			var k: int = b.get_meta("k")
			if k < 0:
				b.scale = Vector3.ONE * maxf(0.01, _abre) * 0.95
				continue
			var a: float = b.get_meta("a") + t * (0.8 - k * 0.5)
			var r := (3.0 - k * 0.35 + sin(t * 5.0 + a * 3.0) * 0.12) * _abre
			b.position = CENTRO + Vector3(cos(a) * r, sin(a) * r, k * 0.15)
			b.rotation.z = a
