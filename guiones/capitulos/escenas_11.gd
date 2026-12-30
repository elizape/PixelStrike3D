class_name Escenas11
extends RefCounted


## Los dos grupos, uno arriba y otro abajo de la quebrada.
class Quebrada extends Escena:
	func _armar() -> void:
		juego.mundo.visible = false
		actor("byte", "byte", Vector3(-17.4, 8, 61), 200)
		actor("ferox", "ferox", Vector3(-16.0, 8, 60), 250)
		actor("jade", "jade", Vector3(-3, 0, 58), 60)
		actor("bellum", "bellum", Vector3(-1, 0, 58.6), 60)

	func _exit_tree() -> void:
		juego.mundo.visible = true


## La loma se levanta con el templo encima.
class Despertar extends Escena:
	var _sube := 0.0

	func _armar() -> void:
		juego.mundo.visible = false
		var b := Mapa11.BESTIA
		juego.mapa.golgota.position.y = -15.0
		juego.mapa.cae = 1.0
		var x := 0
		for q in ["byte", "jade", "bellum", "ferox"]:
			actor(q, q, b + Vector3(-4 + x * 2.4, -1, -62 - (x % 2) * 1.4), 180)
			x += 1
		tomas = {"" = [b + Vector3(0, 4, -74), b + Vector3(0, 8, -30)]}
		for i in 4:
			var q: String = ["byte", "jade", "bellum", "ferox"][i]
			var p: Vector3 = actores[q].position
			tomas[q] = [p + Vector3(0.7, 1.7, 2.8), p + Vector3(0, 1.5, 0)]

	func _mover(dt: float) -> void:
		if juego.hud.t_plano > 1.0 and juego.estado == Juego.CINE:
			_sube = minf(1.0, _sube + dt / 4.5)
		juego.mapa.golgota.position.y = -15.0 * (1.0 - smoothstep(0.0, 1.0, _sube)) + sin(t * 31.0) * 0.12 * float(_sube < 1.0 and _sube > 0.0)
		juego.mapa.mover_bestia(dt)

	func _exit_tree() -> void:
		juego.mapa.golgota.position.y = 0.0
		juego.mapa.cae = 0.0
		juego.mundo.visible = true


## Se desploma encima de la muralla de la capital.
class Caida extends Escena:
	func _armar() -> void:
		juego.mundo.visible = false
		var b := Mapa11.BESTIA
		var hueso := _material_pixel(Color("d8ccb0"), 1.8, 0.07)
		var sombra := _material_pixel(Color("8a6a60"), 2.0, 0.1)
		caja(b.x - 70, b.x + 70, -2, 14, b.z - 66, b.z - 60, sombra, false)
		for i in 24:
			_bloque(b + Vector3(-69 + i * 6, 15.5, -63), Vector3(2.4, 5, 5), hueso)
		for i in 26:                                          # las torres de Osario
			var x := -66.0 + i * 5.3
			var alto := 24.0 + float((i * 13) % 34)
			for k in 4:
				_bloque(b + Vector3(x, alto * (k + 0.5) / 4.0, -84 - (i * 7) % 24), Vector3(7.5 - k * 1.3, alto / 4.0, 7.5 - k * 1.3), hueso if (i + k) % 3 else sombra)
			for k in 3:
				_bloque(b + Vector3(x + 0.6 * k, alto * 0.3 + k * 5.0, -80 - (i * 7) % 24 + 0.4), Vector3(1.0, 1.4, 0.4), _color(Color("ffb03a") if (i + k) % 2 else Color("6aff9a"), true))
		var i := 0
		for q in ["byte", "jade", "bellum", "ferox"]:
			var p := b + Vector3(-3.6 + i * 2.4, 28, -4.6 - (i % 2) * 0.8)
			actor(q, q, p, 0)
			tomas[q] = [p + Vector3(0.8, 1.7, -2.9), p + Vector3(0, 1.45, 0)]
			i += 1
		tomas[""] = [b + Vector3(5, 33, 6), b + Vector3(0, 27, -30)]
		tomas.voz = [b + Vector3(0, 33, 4), b + Vector3(0, 30, -30)]

	func _mover(dt: float) -> void:
		var g: Node3D = juego.mapa.golgota
		if t < 3.0:
			juego.mapa.cae = minf(1.0, t / 3.0)
			juego.mapa.mover_bestia(dt)
		g.position.y = -13.0 * smoothstep(1.2, 3.6, t)
		for q in ["byte", "jade", "bellum", "ferox"]:
			actores[q].position.y = 28.0 + g.position.y
		if justo(3.4, dt):
			for i in 5:
				boom(Mapa11.BESTIA + Vector3(-16 + i * 8, 1, -36), 2.0)
			juego.jugador.sacudir(20.0)

	## Los planos de los diálogos bajan con la bestia.
	func asentar() -> void:
		for q: String in tomas:
			tomas[q] = tomas[q].map(func(p): return p + Vector3.DOWN * 13.0)

	func _exit_tree() -> void:
		juego.mundo.visible = true
