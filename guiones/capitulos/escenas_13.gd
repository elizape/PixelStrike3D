class_name Escenas13
extends RefCounted


## Los seis colgados. Usa a los mismos que cuelgan en el mapa.
class Boca extends Escena:
	var _patada := -1.0
	var _tironea := 0.0
	var cae := -1.0                          # segundos desde que se cortó

	func _armar() -> void:
		juego.mundo.visible = false
		actores = juego.mapa.gente.duplicate()
		actor("skarn", "skarn", Mapa13.BALCON + Vector3(0, 0, 1.0), 180, "", 1.4)
		actor("d1", "demonio", Mapa13.BALCON + Vector3(-5, 0, 0.6), 180)
		actor("d2", "demonio_2", Mapa13.BALCON + Vector3(5, 0, 0.6), 180)
		encuadrar()

	func encuadrar() -> void:
		for q: String in juego.mapa.gente:
			var m: Modelo = juego.mapa.gente[q]
			var p := m.global_position
			var f := -m.global_basis.z.normalized()
			tomas[q] = [p + f * 3.2 + Vector3.UP * 1.9, p + Vector3.UP * 1.45]
		var g: Vector3 = juego.mapa.grupo()
		tomas[""] = [g + Vector3(8, 4, 15), g]
		tomas.voz = tomas.byte
		if juego._con_toma and juego.lineas and juego.lineas[0][0] in juego.mapa.gente:      # la cámara se hamaca con ellos
			juego._toma = tomas[juego.lineas[0][0]]
		tomas.skarn = [Mapa13.BALCON + Vector3(1.6, 1.6, 5.4), Mapa13.BALCON + Vector3(0, 2.4, 1)]

	func patear() -> void:
		_patada = 0.0

	func _mover(dt: float) -> void:
		var mapa: Mapa13 = juego.mapa
		if cae < 0.0:
			mapa.giro_vel *= 1.0 - minf(1.0, dt * 1.5)
			mapa.hamacar(sin(t * 0.8) * 0.05, dt)
			if _patada >= 0.0:
				_patada += dt
				actores.skarn.piezas.pierna_d.rotation.x = 1.6 * sin(clampf(_patada - 0.6, 0.0, 0.5) * TAU)
				if _patada > 0.85 and _tironea < 3.0:
					_tironea = minf(3.0, _tironea + dt * 14.0)
					mapa.largo += minf(dt * 14.0, 3.0)
					if _tironea >= 3.0:
						juego.sonido.sonar(["explosion"], -2.0, 1.4)
						boom(mapa.pendulo.position, 0.6)
			mapa.acomodar()
			encuadrar()
			return
		cae += dt                                         # cámara lenta
		for q: String in mapa.gente:
			var m: Modelo = mapa.gente[q]
			m.position.y -= dt * (1.0 + cae * 0.9)
			m.rotation.z += dt * 0.12 * (1.0 if q in ["byte", "bellum", "brandt"] else -1.0)
			m.poner_postura("caido")
			m.peso = minf(0.55, cae * 0.4)
		for e: MeshInstance3D in mapa._eslabones:
			if e.visible and e.position.y < -6.0:
				e.position.y -= dt * (1.0 + cae * 0.9)

	func _exit_tree() -> void:
		juego.mundo.visible = true


## Pipo los ataja y aterriza en el camino.
class Pipo extends Escena:
	var pipo: Modelo
	var _de := Vector3(-30, 26, -8)
	var _a := Vector3.ZERO

	func _armar() -> void:
		juego.mundo.visible = false
		for m: Modelo in juego.mapa.gente.values():
			m.visible = false
		_a = juego.mapa.espiral[3]
		pipo = actor("pipo", "pipo", _de, 0, "", 2.8)
		var quienes := ["iri", "byte", "jade", "bellum", "ferox", "brandt", "klein"]
		for i in 7:
			var m := actor(quienes[i], quienes[i], Vector3.ZERO)
			m.reparent(pipo, false)
			m.scale = Vector3.ONE / 2.8
			m.position = (Vector3(0, 2.6, -1.1) if i == 0 else Vector3(0.5 if i % 2 else -0.5, 2.5, -0.2 + ((i - 1) / 2) * 0.85)) / 2.8
			m.desarmar()
			m.poner_postura("sentado")
		var r: Vector3 = (juego.mapa.espiral[4] - juego.mapa.espiral[2]).normalized()
		pipo.look_at_from_position(_a, _a + r)
		for q in quienes:
			var p: Vector3 = actores[q].global_position + Vector3.UP * 1.2
			var adentro := -(_a * Vector3(1, 0, 1)).normalized()
			tomas[q] = [p + r * 3.6 + Vector3.UP * 0.7 + adentro * 1.6, p] if q == "iri" else [p + adentro * 3.4 + r * 1.2 + Vector3.UP * 0.6, p]
		tomas[""] = [_a + r * 8.0 + Vector3.UP * 5.0 - _a.normalized() * 5.0, _a + Vector3.UP * 2.0]
		lampara(_a + Vector3.UP * 5.0 - (_a * Vector3(1, 0, 1)).normalized() * 3.0, Color("ffb890"), 16, 2.6)
		pipo.position = _de
		pipo.set_meta("paso", 12.0)

	func _mover(dt: float) -> void:
		var k := clampf(t / 1.5, 0.0, 1.0)
		pipo.position = _de.lerp(_a, k) + Vector3.UP * sin(k * PI) * 7.0
		if justo(1.5, dt):
			pipo.set_meta("paso", 0.0)
			Efectos.estallar(self, _a, Color("b0a090"), 40, 7.0, 0.3)
			juego.sonido.sonar(["explosion"], -4.0, 0.6)

	func _exit_tree() -> void:
		juego.mundo.visible = true


## Ferox le arranca la lista de las manos a Skarn.
class Robo extends Escena:
	var _papel: MeshInstance3D

	func _armar() -> void:
		juego.mundo.visible = false
		var b := Mapa13.BORDE
		actor("skarn", "skarn", b + Vector3(0, 0, -4), 180, "", 1.4)
		actor("ferox", "ferox", b + Vector3(9, 0, -9), 120)
		actor("byte", "byte", b + Vector3(-1.4, 0, 5), 0)
		actor("jade", "jade", b + Vector3(1.0, 0, 5.4), 0)
		actor("bellum", "bellum", b + Vector3(3.2, 0, 5), 0)
		tomas = {"" = [b + Vector3(7, 3, 5), b + Vector3(0, 2, -4)], skarn = [b + Vector3(-1.4, 1.8, 0.6), b + Vector3(0, 2.4, -4)], ferox = [b + Vector3(-7.4, 2.0, -1.4), b + Vector3(-5.6, 1.5, -5.2)],
			byte = [b + Vector3(-0.8, 1.8, 2.2), b + Vector3(-1.4, 1.5, 5)], jade = [b + Vector3(1.6, 1.8, 2.6), b + Vector3(1, 1.5, 5.4)]}

	func robar() -> void:
		var f: Modelo = actores.ferox
		var b := Mapa13.BORDE
		f.set_meta("paso", 9.0)
		var tw := f.create_tween()
		tw.tween_callback(func(): f.look_at(b + Vector3(0, 0, -3)))
		tw.tween_property(f, "position", b + Vector3(1.6, 0, -4.4), 0.7)
		tw.tween_callback(func():
			actores.skarn.piezas.arma.visible = false
			_papel = _bloque(Vector3(0.1, 0.35, -0.5), Vector3(0.45, 0.55, 0.05), _color(Color("e8dcb8")))
			_papel.reparent(f.piezas.torso, false)
			f.piezas.arma.visible = false
			juego.sonido.sonar(["esquive"], 0.0, 1.4)
			f.look_at(b + Vector3(-5.6, 0, -5.2)))
		tw.tween_property(f, "position", b + Vector3(-5.6, 0, -5.2), 0.8)
		tw.tween_callback(func():
			f.set_meta("paso", 0.0)
			f.look_at(b + Vector3(-8.5, 0, 0)))

	func _exit_tree() -> void:
		juego.mundo.visible = true


## Skarn cae al cráter y los siete leen la lista.
class Lista extends Escena:
	func _armar() -> void:
		juego.mundo.visible = false
		var b := Mapa13.BORDE
		var s := actor("skarn", "skarn", b + Vector3(0, 0, -17), 180, "", 1.4)
		s.piezas.arma.visible = false
		var lugares := {byte = Vector3(-2.4, 0, -8), jade = Vector3(-0.6, 0, -7.4), ferox = Vector3(1.2, 0, -8), bellum = Vector3(3.0, 0, -7.6), brandt = Vector3(-4.6, 0, -7.0), klein = Vector3(5.0, 0, -7.0), iri = Vector3(7.0, 0, -6.4)}
		for q: String in lugares:
			actor(q, q, b + lugares[q], 0)
			if q in ["brandt", "klein", "iri"]:
				actores[q].desarmar()
			tomas[q] = [b + lugares[q] + Vector3(0.6, 1.8, -3.0), b + lugares[q] + Vector3(0, 1.45, 0)]
		var p := actor("pipo", "pipo", b + Vector3(9, 0, -1), 20, "", 2.8)
		p.set_meta("paso", 0.0)
		tomas.skarn = [b + Vector3(-1.4, 1.8, -11.4), b + Vector3(0, 2.2, -17)]
		tomas[""] = [b + Vector3(-9, 4, -14), b + Vector3(1, 1, -7)]
		tomas.voz = [b + Vector3(0, 2.4, -3), b + Vector3(0, 3, -40)]

	func tirarse() -> void:
		var s: Modelo = actores.skarn
		var tw := s.create_tween()
		tw.tween_property(s, "rotation:x", 1.3, 1.0)
		tw.parallel().tween_property(s, "position", s.position + Vector3(0, 0.4, -3.0), 1.0)
		tw.tween_property(s, "position", s.position + Vector3(0, -14, -9), 1.4).set_ease(Tween.EASE_IN)
		tw.tween_callback(func(): boom(Mapa13.BORDE + Vector3(0, -6, -28), 3.0))

	func _exit_tree() -> void:
		juego.mundo.visible = true
