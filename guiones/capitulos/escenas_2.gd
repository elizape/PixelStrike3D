class_name Escenas2
extends RefCounted
## Introducción del capítulo 2, filmada sobre el mapa de verdad.


class Tormenta extends Escena:
	func _armar() -> void:
		actor("byte", "byte", Vector3(0, 0, 62), 0).set_meta("paso", 4.0)
		juego.jugador.visible = false
		for i in 4:
			var c := actor("c%d" % i, "crawler", Vector3(-9 + i * 5, 0, 26 - i * 3), 180 + i * 20)
			c.set_meta("paso", 1.5)
		var jade := actor("jade", "jade", Vector3(0, Mapa2.NIDO + 0.25, -114), 180, "rodilla")
		jade.piezas.cabeza.rotation.x = -0.3
		malla(Blanco._dibujo_celda().malla(0.12), Mapa2.CELDA)
		lampara(Mapa2.CELDA + Vector3(0, 2.4, 1.5), Color("6affff"), 9, 2.0)
		for x in [-4.5, 4.5]:
			actor("g%d" % x, "crawler", Vector3(x, Mapa2.NIDO, -110), 90 if x > 0 else -90)

	func _mover(dt: float) -> void:
		actores.byte.position.z -= dt * 1.4
		for i in 4:
			actores["c%d" % i].position += Vector3(sin(i), 0, 0.8) * dt * 1.2

	func _exit_tree() -> void:
		if is_instance_valid(juego.jugador):
			juego.jugador.visible = true
