class_name Escenas14
extends RefCounted

const LOS_CUATRO := ["byte", "jade", "bellum", "ferox"]


## Klein en la tribuna, delante de toda la ciudad.
class Discurso extends Escena:
	func _armar() -> void:
		juego.mundo.visible = false
		var p := Mapa14.TRIBUNA
		if juego.mapa.multitud.is_empty():
			juego.mapa.juntar_gente()
		actor("klein", "klein", p + Vector3(0, 0, 0.6), 180, "firme")
		actor("brandt", "brandt", p + Vector3(-2.4, 0, -0.6), 180, "firme")
		actor("byte", "byte", p + Vector3(2.4, 0, -0.4), 180)
		actor("jade", "jade", p + Vector3(3.6, 0, -0.8), 190)
		actor("bellum", "bellum", p + Vector3(-3.8, 0, -0.8), 170)
		actor("ferox", "ferox", p + Vector3(4.8, 0, -0.2), 200)
		tomas = {"" = [Vector3(9, 6, 4), Vector3(0, 4, -18)], klein = [p + Vector3(1.1, 1.9, 4.0), p + Vector3(0, 1.5, 0.6)], brandt = [p + Vector3(-1.6, 1.8, 2.6), p + Vector3(-2.4, 1.5, -0.6)],
			byte = [p + Vector3(1.8, 1.8, 2.8), p + Vector3(2.4, 1.5, -0.4)], jade = [p + Vector3(3.0, 1.8, 2.4), p + Vector3(3.6, 1.5, -0.8)], ferox = [p + Vector3(4.2, 1.8, 3.0), p + Vector3(4.8, 1.5, -0.2)]}
		var v: Modelo = juego.mapa.multitud[2]
		tomas.vieja = [v.position + Vector3(0.7, 1.9, -3.0), v.position + Vector3(0, 1.4, 0)]

	func _mover(dt: float) -> void:
		juego.mapa.mover_gente(dt)

	func _exit_tree() -> void:
		juego.mundo.visible = true


## El trono, sentado o de pie. Sirve para la llegada y para los dos hundimientos.
class Trono extends Escena:
	var nivel := 0
	var solo := ""                           # si llegó uno solo
	var _hunde := -1.0

	func _armar() -> void:
		juego.mundo.visible = false
		var o := Mapa14.TRONO
		o.y = Mapa14.ALTURAS[nivel]
		var m := actor("malgar", "malgar", o + Vector3(0, 1.4 if nivel == 0 else 0.0, -11 if nivel == 0 else -8), 180, "sentado" if nivel == 0 else "", 2.5)
		if nivel == 0:
			m.desarmar()
			m.poner_postura("sentado")
		else:
			juego.mapa.espalda(m)
		var quienes := [solo] if solo else LOS_CUATRO
		for i in quienes.size():
			var p := o + Vector3((i - (quienes.size() - 1) / 2.0) * 1.9, 0, 5.0 + (i % 2) * 0.7)
			actor(quienes[i], quienes[i], p, 0)
			tomas[quienes[i]] = [p + Vector3(0.7, 1.8, -2.9), p + Vector3(0, 1.45, 0)]
		tomas[""] = [o + Vector3(9, 5, 11), o + Vector3(0, 3, -8)]
		tomas.malgar = [m.position + Vector3(-2.4, 2.6, 8.5), m.position + Vector3(0, 3.6, 0)]
		if solo and solo != "byte":
			tomas.byte = tomas[solo]

	func hundir() -> void:
		_hunde = 0.0

	func _mover(dt: float) -> void:
		if _hunde < 0.0:
			return
		_hunde += dt
		var baja := dt * minf(9.0, _hunde * 5.0)
		if is_instance_valid(juego.mapa.pisos[nivel]):
			juego.mapa.pisos[nivel].position.y -= baja
		for a: Modelo in actores.values():
			a.position.y -= baja
		if randf() < dt * 6.0:
			boom(Mapa14.TRONO + Vector3(randf_range(-16, 16), Mapa14.ALTURAS[nivel] - _hunde * 3.0, randf_range(-16, 16)), 0.9)

	func _exit_tree() -> void:
		juego.mundo.visible = true


## El final: la corona rota, la cadena y Brandt.
class Cadena extends Escena:
	var o := Mapa14.TRONO
	var _salta := -1.0
	var _tiembla := 1.0
	var _eslabones: Array = []
	var _corona: Node3D

	func _armar() -> void:
		juego.mundo.visible = false
		o.y = Mapa14.ALTURAS[2]
		var m := actor("malgar", "malgar_caido", o + Vector3(0, 0, -9), 180, "rodilla", 2.5)
		m.desarmar()
		m.poner_postura("rodilla")
		juego.mapa.espalda(m)
		var lugares := {byte = Vector3(-1.0, 0, 2.0), jade = Vector3(-3.0, 0, 2.8), bellum = Vector3(1.2, 0, 3.0), ferox = Vector3(3.0, 0, 2.4), klein = Vector3(4.8, 0, 3.6), brandt = Vector3(0.4, 0, -1.6)}
		for q: String in lugares:
			actor(q, q, o + lugares[q], 0)
			actores[q].desarmar()
			tomas[q] = [o + lugares[q] + Vector3(0.6, 1.8, -2.8), o + lugares[q] + Vector3(0, 1.45, 0)]
		actores.brandt.rotation.y = PI
		tomas.brandt = [o + lugares.brandt + Vector3(-0.7, 1.8, 2.8), o + lugares.brandt + Vector3(0, 1.45, 0)]
		tomas[""] = [o + Vector3(8, 4, 8), o + Vector3(0, 1.6, -3)]
		tomas.malgar = [o + Vector3(-2.6, 2.2, -2.0), o + Vector3(0, 2.6, -9)]
		_corona = Node3D.new()                                 # los pedazos de la corona
		add_child(_corona)
		for i in 6:
			_bloque(o + Vector3(1.6 + sin(i * 2.0) * 1.2, 0.15, -6.0 + cos(i * 2.0) * 0.9), Vector3(0.5, 0.3, 0.22), _color(Color("ffc23a"))).reparent(_corona)
		for i in 46:                                           # la cadena, alrededor del rey y hasta la mano de Brandt
			var e := _bloque(Vector3.ZERO, Vector3(0.5, 0.26, 0.16) if i % 2 else Vector3(0.44, 0.14, 0.28), _color(Color("d8d0c4") if i % 2 else Color("a8a094")))
			e.visible = false
			_eslabones.append(e)
		_enlazar()

	func atar() -> void:
		for e: MeshInstance3D in _eslabones:
			e.visible = true
		actores.brandt.position = o + Vector3(1.2, 0, -6.4)
		actores.brandt.rotation.y = PI
		var p: Vector3 = actores.brandt.position
		tomas.brandt = [p + Vector3(-0.8, 1.7, 3.0), p + Vector3(0, 1.45, 0)]
		_enlazar()

	func saltar() -> void:
		_salta = 0.0

	func calmar() -> void:
		_tiembla = 0.0
		actores.malgar.visible = false
		actores.brandt.visible = false
		for e: MeshInstance3D in _eslabones:
			e.visible = false

	func _enlazar() -> void:
		var m: Vector3 = actores.malgar.position
		var b: Vector3 = actores.brandt.position + Vector3(0, 1.0, 0)
		for i in 46:
			var p: Vector3
			if i < 36:
				var a := i * TAU / 18.0
				p = m + Vector3(sin(a) * 1.9, 1.35 + i * 0.026, cos(a) * 1.75)
				_eslabones[i].rotation.y = a
			else:
				var k := (i - 36) / 9.0
				p = (m + Vector3(0.6, 2.2, 1.7)).lerp(b, k) + Vector3.DOWN * sin(k * PI) * 0.4
				_eslabones[i].rotation.y = PI / 2.0 + atan2(b.x - m.x, b.z - m.z)
			_eslabones[i].position = p

	func _mover(dt: float) -> void:
		if _salta >= 0.0:
			_salta += dt
			var k := clampf(_salta / 1.6, 0.0, 1.0)                 # camina hasta el borde arrastrando al rey
			var b: Modelo = actores.brandt
			var m: Modelo = actores.malgar
			var cae := maxf(0.0, _salta - 1.6)
			b.set_meta("paso", 5.0 if cae <= 0.0 else 0.0)
			b.rotation.y = lerp_angle(b.rotation.y, 0.0, dt * 6.0)
			b.position = o + Vector3(1.2, 0, -6.4).lerp(Vector3(2.2, 0, -17.2), k) + Vector3(0, 1.8 * cae - 7.0 * cae * cae, -3.0 * cae)
			var tira := maxf(0.0, _salta - 1.9)
			m.position = o + Vector3(0, 0, -9).lerp(Vector3(0.8, 0, -18.0), clampf(tira / 0.9, 0.0, 1.0)) + Vector3(0, -7.0 * maxf(0.0, tira - 0.8) * maxf(0.0, tira - 0.8), -2.0 * maxf(0.0, tira - 0.8))
			m.rotation.x = -clampf(tira, 0.0, 1.2)
			_enlazar()
		if randf() < dt * 3.0 * _tiembla:
			boom(o + Vector3(randf_range(-20, 20), randf_range(-3, 0), randf_range(-24, -18)), 1.2)

	func _exit_tree() -> void:
		juego.mundo.visible = true


## La renuncia, un martes a la mañana.
class Renuncia extends Escena:
	const O := Vector3(0, 1500, 0)

	func _armar() -> void:
		juego.mundo.visible = false
		juego.mapa.sol.visible = false
		juego.mapa.chispas(false)
		cielo(Color("9ac8e8"), Color("dce8f8"), 0.34, 0.004, Color("bcd8ec"))
		boveda([Color("d8ecf4"), Color("b4d8ec"), Color("94c4e4"), Color("78aedc")], O)
		var sol := DirectionalLight3D.new()
		sol.rotation = Vector3(-0.9, 0.6, 0)
		sol.light_energy = 0.42
		sol.shadow_enabled = true
		add_child(sol)
		var marmol := _material_pixel(Color("e0d6ca"), 3.0, 0.05)
		_bloque(O + Vector3(0, -0.5, 0), Vector3(80, 1, 60), marmol)
		_bloque(O + Vector3(0, 0.4, -6), Vector3(14, 0.8, 7), marmol)
		_bloque(O + Vector3(0, 9, -12), Vector3(44, 18, 4), marmol)
		for i in 9:
			_bloque(O + Vector3(-18 + i * 4.5, 7, -9.4), Vector3(1.3, 14, 1.3), _color(Color("f4ece0")))
		for x in [-9, 9]:
			_bloque(O + Vector3(x, 4, -5), Vector3(0.14, 8, 0.14), _color(Color("c8c0b0")))
			for k in 3:
				_bloque(O + Vector3(x + 1.0, 7.4 - k * 0.55, -5), Vector3(2.0, 0.55, 0.08), _color([Color("3f82c8"), Color("ffd24a"), Color("c8443a")][k]))
		_bloque(O + Vector3(0, 1.45, -3.4), Vector3(1.4, 1.1, 0.7), _color(Color("6a4a34")))
		for x in [-0.55, 0.55]:
			_bloque(O + Vector3(x, 2.2, -3.5), Vector3(0.07, 0.3, 0.07), _color(Color("2a2a30")))
		actor("klein", "klein", O + Vector3(0, 0.8, -4.4), 180, "firme")
		for i in 4:
			var a := actor(LOS_CUATRO[i], LOS_CUATRO[i], O + Vector3([-4.6, -3.2, 3.2, 4.6][i], 0.8, -6), 180)
			a.desarmar()
			a.poner_postura("firme")
		for i in 26:
			actor("p%d" % i, Modelo.CIVILES[i % 3], O + Vector3(-9 + (i % 9) * 2.2 + (i / 9) * 0.8, 0, 2.5 + (i / 9) * 2.2), 0)
		tomas = {"" = [O + Vector3(8, 4, 8), O + Vector3(0, 2, -5)], klein = [O + Vector3(0.9, 2.8, -0.8), O + Vector3(0, 2.2, -4.4)], civil_2 = [O + Vector3(3.6, 1.9, -0.8), O + Vector3(2.0, 1.5, 2.5)]}

	func _exit_tree() -> void:
		juego.mapa.sol.visible = true
		juego.mapa.chispas(true)


## La playa: cuatro reposeras y una vacía.
class Playa extends Escena:
	const O := Vector3(0, 1500, 0)
	var noche := false
	var _luz: MeshInstance3D

	func _armar() -> void:
		juego.mundo.visible = false
		juego.mapa.sol.visible = false
		juego.mapa.chispas(false)
		var c := [Color("ffd08a"), Color("ffb27a"), Color("ff9a7a"), Color("e87a8a"), Color("a86a9a"), Color("6a5a9a")]
		if noche:
			c = [Color("2a3a68"), Color("1e2c58"), Color("16224a"), Color("101a3c"), Color("0a1230"), Color("060c22")]
			cielo(Color("0a1230"), Color("6a88c8"), 0.35, 0.006, Color("1a2850"))
		else:
			cielo(Color("ffb27a"), Color("ffd8c0"), 0.34, 0.0035, Color("ffc090"))
		boveda(c, O)
		astro(O + Vector3(-270, 34, -30), 13, Color("fff0b0") if not noche else Color("d8e4ff"), 3.0)
		var sol := DirectionalLight3D.new()
		sol.rotation = Vector3(-0.5, -1.35, 0)
		sol.light_color = Color("ffd8a8") if not noche else Color("8aa8ff")
		sol.light_energy = 0.42 if not noche else 0.3
		sol.shadow_enabled = true
		add_child(sol)
		var arena := _material_pixel(Color("b8946a"), 3.0, 0.07)
		_bloque(O + Vector3(22, -0.5, 0), Vector3(66, 1, 120), arena)
		_bloque(O + Vector3(-14, -1.0, 0), Vector3(10, 1, 120), arena).rotation.z = 0.12
		agua(O.x - 300, O.x - 9, O.z - 200, O.z + 200, O.y - 0.45, Color(0.12, 0.5, 0.62, 0.85) if not noche else Color(0.05, 0.14, 0.3, 0.9))
		var colores := [Color("3f82c8"), Color("4ad8a0"), Color("ff7a6e"), Color("50e0d0"), Color("e8d8a8")]
		for i in 5:
			var p := O + Vector3(0, 0, -4.4 + i * 2.2)
			for x: Array in [[Vector3(0, 0.42, 0), Vector3(1.5, 0.1, 0.95), 0.0], [Vector3(0.95, 0.85, 0), Vector3(1.1, 0.1, 0.95), 0.95], [Vector3(0, 0.2, -0.42), Vector3(1.4, 0.4, 0.08), 0.0], [Vector3(0, 0.2, 0.42), Vector3(1.4, 0.4, 0.08), 0.0]]:
				var m := _bloque(p + x[0], x[1], _color(colores[i] if x[0].y > 0.3 else Color("f0e8d8")))
				m.rotation.z = x[2]
		for q in 2:                                            # sombrillas
			var p := O + Vector3(1.6, 0, -3.3 + q * 4.4)
			_bloque(p + Vector3.UP * 1.4, Vector3(0.1, 2.8, 0.1), _color(Color("f0e8d8")))
			for i in 3:
				_bloque(p + Vector3.UP * (2.7 + i * 0.2), Vector3(3.0 - i * 0.95, 0.2, 3.0 - i * 0.95), _color(Color("ff7a6e") if i % 2 == 0 else Color("fff4e0")))
		_bloque(O + Vector3(-0.1, 0.56, 4.4), Vector3(0.2, 0.14, 0.14), _color(Color("ffb82a")))       # el caramelo
		for x in [-0.14, 0.14]:
			_bloque(O + Vector3(-0.1 + x, 0.56, 4.4), Vector3(0.08, 0.2, 0.08), _color(Color("fff0c0")))
		_bloque(O + Vector3(-0.35, 0.56, -3.9 if noche else 4.0), Vector3(0.22, 0.12, 0.34), _color(Color("2a3038")))       # el transmisor
		_luz = _bloque(O + Vector3(-0.35, 0.64, -3.9 if noche else 4.0), Vector3(0.06, 0.05, 0.06), Efectos.luz(Color("6affb0")))
		_luz.visible = false
		if not noche:
			var quienes := ["byte", "jade", "bellum", "ferox"]
			for i in 4:
				var a := actor(quienes[i], ["byte_playa", "jade_playa", "bellum", "ferox"][i], O + Vector3(0.1, 0.42, -4.4 + i * 2.2), 90, "sentado")
				a.desarmar()
				a.poner_postura("sentado")
				tomas[quienes[i]] = [a.position + Vector3(-3.0, 1.3, 0.9), a.position + Vector3(0, 0.8, 0)]
		tomas[""] = [O + Vector3(-6.5, 2.2, 0), O + Vector3(0, 0.9, 0)]
		tomas.voz = [O + Vector3(-1.5, 1.2, -4.4), O + Vector3(-0.3, 0.5, -3.9)]

	func prender() -> void:
		_luz.visible = true

	func _exit_tree() -> void:
		juego.mapa.sol.visible = true
		juego.mapa.chispas(true)


## Después de los créditos: el volcán devuelve la corona.
class Corona extends Escena:
	const O := Vector3(0, 1500, 0)
	var _corona := Node3D.new()

	func _armar() -> void:
		juego.mundo.visible = false
		cielo(Color("3a1430"), Color("b88aa0"), 0.5, 0.006, Color("5a2030"))
		boveda([Color("e8683a"), Color("b8403a"), Color("862c3e"), Color("5a203c"), Color("361634"), Color("1c0e26")], O)
		var roca := _material_pixel(Color("5a3438"), 2.4, 0.14)
		_bloque(O + Vector3(0, -0.5, -30), Vector3(160, 1, 140), roca)
		_lejano(Infierno.malla_volcan(), O + Vector3(0, -4, -150)).scale = Vector3.ONE * 0.8
		bultos(O + Vector3(0, 0, -12), Vector3(16, 0.4, 6), 24, 1.6, roca, 9)
		for i in 4:
			_corona.add_child(_pieza_de_oro(Vector3([0, 0, -0.26, 0.26][i], 0, [-0.26, 0.26, 0, 0][i]), Vector3(0.6, 0.18, 0.08) if i < 2 else Vector3(0.08, 0.18, 0.6)))
			for k in 2:
				_corona.add_child(_pieza_de_oro(Vector3([-0.2, 0.2][k] if i < 2 else [-0.26, 0.26][i - 2], 0.17, [-0.26, 0.26][i] if i < 2 else [-0.2, 0.2][k]), Vector3(0.1, 0.18, 0.1)))
		add_child(_corona)
		_corona.scale = Vector3.ONE * 1.5
		_corona.position = O + Vector3(0, 60, -130)
		actor("d", "diablillo", O + Vector3(4.5, 0, -4), 80, "", 0.74)
		tomas[""] = [O + Vector3(1.6, 1.4, 3.4), O + Vector3(0, 0.6, -2)]

	func _pieza_de_oro(p: Vector3, tam: Vector3) -> MeshInstance3D:
		var m := MeshInstance3D.new()
		m.mesh = BoxMesh.new()
		m.mesh.size = tam
		m.material_override = _color(Color("ffc23a"))
		m.position = p
		return m

	func _mover(dt: float) -> void:
		var d: Modelo = actores.d
		var caida := O + Vector3(0, 0.15, -2)
		if t > 1.0 and t < 3.4:
			var k := (t - 1.0) / 2.4
			_corona.position = (O + Vector3(0, 46, -130)).lerp(caida, k) + Vector3.UP * sin(k * PI) * 26.0
			_corona.rotation = Vector3(t * 5.0, t * 3.0, 0) * (1.0 - smoothstep(0.9, 1.0, k))
		if justo(1.0, dt):
			boom(O + Vector3(0, 46, -130), 5.0)
		if justo(3.4, dt):
			_corona.position = caida
			_corona.rotation = Vector3.ZERO
			juego.sonido.sonar(["impacto_2"], 2.0, 1.6)
			Efectos.estallar(self, caida, Color("ffc23a"), 16, 3.0, 0.1)
		if t > 5.2 and t < 7.0:                                 # se acerca, desconfiado
			d.set_meta("paso", 3.0)
			d.position = d.position.move_toward(O + Vector3(0.75, 0, -2), dt * 2.4)
		if t >= 7.0:
			d.set_meta("paso", 0.0)
		if t > 8.0:
			var k := clampf((t - 8.0) / 0.8, 0.0, 1.0)
			_corona.position = caida.lerp(d.position + Vector3(0, 1.36 - 0.24 * smoothstep(9.4, 9.7, t), 0), k)       # le queda grande
			_corona.rotation.z = 0.25 * smoothstep(9.4, 9.7, t)
			d.rotation.y = lerp_angle(d.rotation.y, PI, dt * 4.0)

	func _exit_tree() -> void:
		juego.mundo.visible = true
