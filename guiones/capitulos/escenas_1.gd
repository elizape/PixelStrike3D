class_name Escenas1
extends RefCounted
## Las escenas de la introducción del capítulo 1.


## La Tierra, y la flota que llega.
class Espacio extends Escena:
	const SITIO := Vector3(0, 1500, 0)
	var tierra: MeshInstance3D
	var flota: Array[MeshInstance3D] = []

	func _armar() -> void:
		position = SITIO
		cielo(Color("010409"), Color("2a4a66"), 0.35)
		var v := Voxel.new()
		var ruido := FastNoiseLite.new()
		ruido.seed = 9
		ruido.frequency = 0.045
		for x in range(-24, 25):
			for y in range(-24, 25):
				for z in range(-24, 25):
					var d := Vector3(x, y, z).length()
					if d > 24.0 or d < 22.0:
						continue
					var h := ruido.get_noise_3d(x, y, z)
					var color := Color("1f6f9a") if h < 0.02 else Color("2f8a55") if h < 0.25 else Color("8a7a48")
					if absi(y) > 21:
						color = Color("e4f2f4")
					var ciudad := h > 0.05 and hash(Vector3i(x, y, z)) % 13 == 0
					v.caja(Vector3i(x, y, z), Vector3i(x, y, z), Color("ffd98a") if ciudad else color, ciudad)
		tierra = malla(v.malla(1.0), Vector3(0, 0, -70))
		var sol := DirectionalLight3D.new()
		sol.rotation = Vector3(-0.35, -1.1, 0)
		sol.light_energy = 1.6
		sol.light_color = Color("fff0d8")
		add_child(sol)
		var azar := RandomNumberGenerator.new()
		azar.seed = 4
		for i in 420:
			var p := Vector3(azar.randfn(0, 1), azar.randfn(0, 1), azar.randfn(0, 1)).normalized() * 400
			var e := _bloque(p, Vector3.ONE * azar.randf_range(0.5, 1.7), _color(Color(0.7, 0.92, 1.0).lerp(Color("ffd9a0"), azar.randf()), true))
			e.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var nave_ := Escenario.malla_nave()
		for i in 6:                                   # la primera pasa rozando la cámara
			var lugar: Vector3 = [Vector3(0, 13, 62), Vector3(-34, 2, 72), Vector3(33, -4, 80), Vector3(-15, -14, 95), Vector3(18, 20, 102), Vector3(-42, 18, 108)][i]
			var m := malla(nave_, lugar, 0.42 if i == 0 else 0.16)
			m.rotation.y = PI / 2
			m.visible = false
			flota.append(m)

	func _mover(dt: float) -> void:
		tierra.rotation.y += dt * 0.05
		for m in flota:
			if m.visible:
				m.position.z -= dt * 21.0

	func llega_la_flota() -> void:
		for m in flota:
			m.visible = true


## La nave baja sobre la ciudad y empieza el ataque. Usa el mapa de verdad.
class Invasion extends Escena:
	const CAIDOS := {nina = Vector3(-44.5, 0.06, -104.5), teo = Vector3(-41.8, 0, -103), ismael = Vector3(-39.6, 0.06, -105.2)}
	var nave_: MeshInstance3D
	var haz: MeshInstance3D
	var antena: Node3D
	var t_ataque := -1.0
	var _t_tiro := 0.0

	func _armar() -> void:
		nave_ = malla(Escenario.malla_nave(), Vector3(-10, 150, -75), 0.85)
		nave_.rotation.y = 0.5
		lampara(Vector3(-10, 40, -60), Color("4affff"), 70, 2.2)
		haz = _bloque(Vector3(-10, 26, -75), Vector3(9, 70, 9), Efectos.luz(Color(0.35, 1.0, 1.0, 0.16)))
		haz.visible = false
		antena = Node3D.new()
		antena.position = Vector3(20, 24.5, -30)
		add_child(antena)
		for i in 9:
			var m := _bloque(Vector3.ZERO, Vector3(1.5 - i * 0.14, 2.0, 1.5 - i * 0.14), _color(Color("c8503c") if i % 2 else Color("d8e6dc")))
			remove_child(m)
			antena.add_child(m)
			m.position = Vector3(0, 1 + i * 2, 0)
		for n: String in CAIDOS:
			actor(n, "byte", CAIDOS[n], 0)
		for i in 7:
			actor("r%d" % i, "raptor", Vector3(-45.6 + (i % 4) * 2.1 + (i / 4) * 0.9, 0.05, -127 - (i / 4) * 3), 180)

	func atacar() -> void:
		t_ataque = t
		haz.visible = true
		cielo(Color("2c1838"), Color("8a6a9a"), 0.55, 0.009, Color("5a2a3c"))       # el cielo violeta de la tormenta
		for p in [Vector3(-12, 15.5, -31), Vector3(9, 18.5, -29), Vector3(-20, 17, -52), Vector3(28, 24.5, -28), Vector3(-39, 26, -8), Vector3(39, 28, 4), Vector3(-27, 14, 48)]:
			fogata(p, 3.6)

	func _mover(dt: float) -> void:
		nave_.position.y = lerpf(150.0, 62.0, smoothstep(0.0, 6.5, t))
		if t_ataque < 0.0:
			return
		var a := t - t_ataque
		_t_tiro -= dt
		if _t_tiro <= 0.0:                            # rayos sobre la ciudad y trazadoras que contestan
			_t_tiro = 0.13
			var blanco := Vector3(randf_range(-42, 32), 0, randf_range(-60, 10))
			if randf() < 0.45:
				blanco.y = randf_range(14, 24)
				rayo(nave_.position + Vector3(randf_range(-25, 25), -4, randf_range(-6, 6)), blanco, Color("ff5a4a"), 0.7, 0.25)
				boom(blanco, 2.6)
			else:
				rayo(blanco + Vector3.UP * 3, blanco.lerp(nave_.position, 0.7), Color("ffe07a"), 0.18, 0.3)
		if a > 2.6:                                   # se cae la antena
			antena.rotation.z = minf(1.9, pow(a - 2.6, 2) * 0.55)
		if justo(t_ataque + 2.6, dt):
			boom(antena.position, 1.6)
		# la última defensa, en la plaza
		for i in 7:
			var r: Modelo = actores["r%d" % i]
			var avanza := r.position.z < -109.5 - (i / 4) * 2.5
			r.set_meta("paso", 3.0 if avanza else 0.0)
			r.position.z += dt * 2.1 * float(avanza)
			if fmod(a + i * 0.37, 1.1) < dt:
				var de := r.position + Vector3(0.2, 1.35, 1.0)
				rayo(de, CAIDOS.values()[i % 3] + Vector3(randf_range(-1.5, 1.5), 1.0, 0.5), Color("50ffff"), 0.14, 0.14)
		var k := 0
		for n: String in CAIDOS:
			var s: Modelo = actores[n]
			var cae: float = [6.6, 7.6, 8.6][k]
			if a < cae:
				s.position.z += dt * 0.35
				s.set_meta("paso", 1.0)
				if fmod(a + k * 0.2, 0.32) < dt:
					s.retroceso = 1.0
					rayo(s.position + Vector3(0.15, 1.2, -0.9), actores["r%d" % (k * 2 + 1)].position + Vector3.UP * 1.3, Color("ffd24a"), 0.09, 0.1)
			else:
				if s.postura == "":
					s.poner_postura("caido")
					Efectos.estallar(self, s.position + Vector3.UP, Color("5d86ad"), 24, 5.0, 0.13, 0.9)
				s.peso = minf(1.0, (a - cae) * 3.0)
			k += 1


## La sala del trono, en la nave nodriza.
class Trono extends Escena:
	func _armar() -> void:
		position = Vector3(0, -1500, 0)
		cielo(Color("0a0206"), Color("8a4a50"), 0.42, 0.012, Color("2a0608"))
		var piedra := _material_pixel(Color("3a1a22"), 2.0, 0.12)
		var oscura := _material_pixel(Color("22101a"), 2.0, 0.12)
		var oro := _color(Color("c8902c"))
		for i in 5:
			for j in 7:
				_bloque(Vector3(-16 + i * 8, -0.5, -12 + j * 8), Vector3(8, 1, 8), piedra if (i + j) % 2 else oscura)
		caja(-1.8, 1.8, 0, 0.04, -10, 40, _color(Color("8a1a20")), false)
		for lado in [-1, 1]:
			caja(lado * 1.9 - 0.12, lado * 1.9 + 0.12, 0, 0.05, -10, 40, oro, false)
			caja(lado * 20.0 - 0.5, lado * 20.0 + 0.5, 0, 18, -16, 44, oscura, false)
			for j in 5:
				var z := -4.0 + j * 9
				caja(lado * 9 - 1, lado * 9 + 1, 0, 18, z - 1, z + 1, piedra, false)
				caja(lado * 9 - 1.3, lado * 9 + 1.3, 0, 1, z - 1.3, z + 1.3, oro, false)
				caja(lado * 9 - 0.6, lado * 9 + 0.6, 6, 12, z + 1.0, z + 1.1, _color(Color("a01c22")), false)
				if j < 4:
					caja(lado * 6 - 0.5, lado * 6 + 0.5, 0, 1.1, z + 4, z + 5, oro, false)
					fogata(Vector3(lado * 6, 1.1, z + 4.5), 1.1)
			for j in 3:
				actor("guardia%d%d" % [lado, j], "raptor", Vector3(lado * 4.2, 0, 1.5 + j * 5), 90 * lado)
		for i in 4:                                   # tarima
			caja(-7 + i, 7 - i, i * 0.35, 0.35 + i * 0.35, -14, -2 - i * 1.1, piedra if i % 2 else oscura, false)
		# ventanal con la Tierra ardiendo
		caja(-20, -11, 0, 18, -16.5, -15.5, oscura, false)
		caja(11, 20, 0, 18, -16.5, -15.5, oscura, false)
		caja(-20, 20, 15, 18, -16.5, -15.5, oscura, false)
		for x in [-11.0, -3.7, 3.7, 11.0]:
			caja(x - 0.25, x + 0.25, 0, 15, -16.2, -15.6, oro, false)
		var v := Voxel.new()
		for x in range(-15, 16):
			for y in range(-15, 16):
				for z in range(-15, 16):
					var d := Vector3(x, y, z).length()
					if d <= 15.0 and d > 13.0:
						var h := sin(x * 0.4) + cos(y * 0.5 + z * 0.3)
						var arde := h > 0.9 and hash(Vector3i(x, y, z)) % 3 == 0
						v.caja(Vector3i(x, y, z), Vector3i(x, y, z), Color("ff7a2a") if arde else Color("2f6a50") if h > 0.4 else Color("1f5a82"), true)
		malla(v.malla(1.0), Vector3(9, 13, -58))
		# el trono
		caja(-1.9, 1.9, 1.4, 2.35, -8.6, -6.2, oscura, false)
		caja(-1.9, 1.9, 2.35, 7.2, -8.9, -8.0, oscura, false)
		for lado in [-1, 1]:
			caja(lado * 1.7 - 0.3, lado * 1.7 + 0.3, 2.35, 3.2, -8.2, -6.1, oro, false)
			for i in 4:                               # púas del respaldo
				caja(lado * (0.4 + i * 0.5) - 0.18, lado * (0.4 + i * 0.5) + 0.18, 7.2, 9.6 - i * 0.6, -8.7, -8.3, oro, false)
			caja(lado * 1.7 - 0.2, lado * 1.7 + 0.2, 3.2, 3.5, -6.6, -6.2, _color(Color("ff5a2a"), true), false)
		lampara(Vector3(0, 6.5, -2.5), Color("ff9a5a"), 13, 2.6)
		lampara(Vector3(0, 7, 5), Color("ff6a4a"), 14, 1.6)
		actor("kratos", "kratos", Vector3(0, 1.45, -6.9), 180, "sentado", 1.6)
		actor("vorr", "vorr", Vector3(0, 0, 3.0), 0, "rodilla", 1.4)
		tomas = {"" = [Vector3(5.5, 3.2, 13), Vector3(0, 3.6, -6)], kratos = [Vector3(1.5, 3.7, -1.9), Vector3(0, 3.65, -7)],
			vorr = [Vector3(-2.0, 2.0, -0.9), Vector3(0, 1.35, 3)]}


## Byte se levanta entre los caídos. Usa al jugador de verdad, en el lugar donde empieza el juego.
class Despertar extends Escena:
	func _armar() -> void:
		actor("a", "byte", Vector3(-2.6, 6, 73.2), 60, "caido")
		actor("b", "byte", Vector3(3.2, 6, 74.0), -40, "caido")
		actor("c", "byte", Vector3(1.6, 6, 70.2), 170, "caido")
		juego.jugador.modelo.poner_postura("caido", true)
		juego.jugador.modelo.rotation.y = 0.0
		fogata(Vector3(-5.6, 6, 72), 0.8)
		fogata(Vector3(5.8, 6, 69), 0.9)

	func _mover(dt: float) -> void:
		var m := juego.jugador.modelo
		if justo(2.6, dt):
			m.poner_postura("rodilla", true)
			juego.sonido.sonar(["latido"], -4.0)
		elif t < 2.6:
			m.peso = 1.0 - 0.35 * smoothstep(1.4, 2.6, t)
		elif m.postura == "rodilla":
			m.peso = 1.0 - smoothstep(4.0, 5.0, t)
			if t > 5.0:
				m.poner_postura("")
		m.animar(dt, 0.0, 6.0)

	func _exit_tree() -> void:
		if is_instance_valid(juego.jugador):
			juego.jugador.modelo.poner_postura("")
