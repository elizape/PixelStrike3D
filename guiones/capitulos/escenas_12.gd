class_name Escenas12
extends RefCounted

const LOS_CUATRO := ["byte", "jade", "bellum", "ferox"]


## Entran por el agujero de la muralla, con los cráneos puestos.
class Entrada extends Escena:
	func _armar() -> void:
		juego.mundo.visible = false
		var i := 0
		for q: String in LOS_CUATRO:
			var a := actor(q, q, Vector3(-3.0 + i * 2.0, 0, 41 - (i % 2)), 0)
			a.desarmar()
			a.poner_craneo()
			tomas[q] = [a.position + Vector3(0.7, 1.9, -3.4), a.position + Vector3(0, 1.6, 0)]
			i += 1

	func _mover(dt: float) -> void:
		juego.mapa.mover_fiesta(dt)

	func _exit_tree() -> void:
		juego.mundo.visible = true


## La celda: Brandt, Klein y la pared con los nombres.
class Celda extends Escena:
	var _craneo: Node3D
	var _corre := false
	var _t_corre := 0.0

	func _armar() -> void:
		juego.mundo.visible = false
		var c := Mapa12.CELDA
		actor("brandt", "brandt", c + Vector3(-1.4, 0, -6.4), 150, "firme")
		actor("klein", "klein", c + Vector3(2.6, 0, -6.8), 200, "firme")
		var lugares := [Vector3(0.4, 0, -2.4), Vector3(-1.8, 0, -2.2), Vector3(2.8, 0, -2.0), Vector3(-3.8, 0, -2.8)]
		for i in 4:
			var a := actor(LOS_CUATRO[i], LOS_CUATRO[i], c + lugares[i], [0, 0, 5, -25][i])
			a.desarmar()
			a.poner_craneo()
			if i < 3:                                       # adentro se los sacan; Ferox no
				a.quitar_capa()
		for q: String in actores:
			var p: Vector3 = actores[q].position
			var f: Vector3 = -actores[q].basis.z
			tomas[q] = [p + f * 2.7 + f.cross(Vector3.UP) * 0.6 + Vector3.UP * 1.75, p + Vector3.UP * 1.45]
		tomas[""] = [c + Vector3(5.5, 3.2, 1.2), c + Vector3(-0.6, 1.2, -5)]

	func abrazar() -> void:
		_corre = true
		actores.ferox.set_meta("paso", 7.0)

	func _mover(dt: float) -> void:
		if not _corre:
			return
		_t_corre += dt
		var f: Modelo = actores.ferox
		var meta: Vector3 = actores.brandt.position + Vector3(0.1, 0, 0.75)
		f.position = f.position.move_toward(meta, dt * 5.0)
		if f.position.distance_to(meta) < 0.1:
			f.set_meta("paso", 0.0)
			f.rotation.y = 0.0
			f.piezas.brazo_d.rotation = Vector3(1.4, 0.5, 0)
			f.piezas.brazo_i.rotation = Vector3(1.4, -0.5, 0)
		if _craneo == null and _t_corre > 1.5:
			_craneo = f.piezas.cabeza.get_node("capa")
			_craneo.reparent(self)
			var de := _craneo.position
			var tw := _craneo.create_tween()
			tw.tween_method(func(k: float):
				_craneo.position = de + Vector3(k * 1.5, sin(minf(1.0, k * 1.4) * PI) * 0.35 - k * k * 1.62, k * 0.9)
				_craneo.rotation = Vector3(k * 5.0, k * 3.0, k * 2.0), 0.0, 1.0, 0.9)
			tw.tween_callback(func(): juego.sonido.sonar(["impacto_2"], 2.0, 0.5))

	func _exit_tree() -> void:
		juego.mundo.visible = true


## Los seis de rodillas en el patio. Skarn hace la cuenta.
class Captura extends Escena:
	func _armar() -> void:
		juego.mundo.visible = false
		var o := Mapa12.TORRE
		var quienes := ["byte", "jade", "brandt", "klein", "bellum", "ferox"]
		for i in 6:
			var p := o + Vector3(-5.0 + i * 2.0, 0, 1.0 - absf(i - 2.5) * 0.3)
			var a := actor(quienes[i], quienes[i], p, 0, "rodilla")
			a.desarmar()
			a.poner_postura("rodilla")
			tomas[quienes[i]] = [p + Vector3(0.6, 1.5, -2.8), p + Vector3(0, 1.1, 0)]
			if i == 0:
				var luz := _bloque(Vector3(0, 0.42, -0.3), Vector3(0.12, 0.16, 0.08), Efectos.luz(Color("6affb0")))
				luz.reparent(a.piezas.torso, false)
		var s := actor("skarn", "skarn", o + Vector3(0.6, 0, -5.4), 180, "", 1.4)
		tomas.skarn = [s.position + Vector3(-1.4, 1.5, 4.4), s.position + Vector3(0, 2.2, 0)]
		tomas[""] = [o + Vector3(10, 5, -8), o + Vector3(-1, 1, 1)]
		for i in 18:
			var a := i * TAU / 18.0
			var m := actor("d%d" % i, ["demonio", "demonio_2", "diablillo"][i % 3], o + Vector3(cos(a) * 10.5, 0, sin(a) * 8.5 + 0.5), rad_to_deg(atan2(cos(a), sin(a))), "", 0.7 if i % 3 == 2 else 1.05)
			if i % 3 != 2:
				m.set_meta("festeja", true)

	func _mover(dt: float) -> void:
		juego.mapa.mover_fiesta(dt)
		for i in 18:
			var m: Modelo = actores["d%d" % i]
			m.position.y = Mapa12.TORRE.y + absf(sin(t * 5.0 + i)) * 0.18

	func _exit_tree() -> void:
		juego.mundo.visible = true
