class_name Escenas10
extends RefCounted


## La sala grande del museo, con la nave. Sobre el mapa de verdad.
class Museo extends Escena:
	var _vuela := false
	var _nave: MeshInstance3D

	func _armar() -> void:
		juego.mundo.visible = false
		_nave = juego.mapa.nave
		actor("guia", "civil_1", Vector3(-1, 0, 9), 0)
		actor("a", "civil_2", Vector3(1.4, 0, 9.6), 10, "", 0.8)
		actor("b", "civil_3", Vector3(-2.8, 0, 10), -10)
		actores["civil_1"] = actores.guia
		tomas = {"" = [Vector3(5, 3, 4), Vector3(-1, 1.6, 0)], civil_1 = [Vector3(0.4, 1.7, 5.6), Vector3(-1, 1.4, 9)], byte = [Vector3(5, 3, -1), Vector3(0, 4, -14)], jade = [Vector3(-5, 3, -2), Vector3(0, 4, -14)]}

	func salir_volando() -> void:
		_vuela = true
		boom(Mapa10.NAVE, 1.0)

	func _mover(dt: float) -> void:
		if _vuela:
			_nave.position.y += dt * (1.5 + t * 1.2)
			for a in ["guia", "a", "b"]:
				actores[a].piezas.cabeza.rotation.x = 0.5

	func _exit_tree() -> void:
		juego.mundo.visible = true


## Media nave en llamas cruza el cielo de Abaddon.
class Choque extends Escena:
	func _armar() -> void:
		juego.mundo.visible = false
		var c := Mapa10.CANION
		var n := malla(Bestiario.nave_prestada(), c + Vector3(80, 130, -120), 3.4)
		n.look_at(c + Vector3(0, 0, 36))
		var tw := n.create_tween()
		tw.tween_property(n, "position", c + Vector3(1, 1, 36), 2.6).set_ease(Tween.EASE_IN)
		tw.tween_callback(func():
			n.queue_free()
			boom(c + Vector3(1, 1, 34), 4.0))
		actor("byte", "byte", c + Vector3(-1.0, 0, 33), 20, "caido", 1.0)
		actor("ferox", "ferox", c + Vector3(1.4, 0, 33.6), 0, "firme")

	func _mover(_dt: float) -> void:
		if t > 6.5:                                        # Byte se levanta
			actores.byte.peso = maxf(0.0, 1.0 - (t - 6.5) * 0.6)

	func _exit_tree() -> void:
		juego.mundo.visible = true


## Byte y Ferox miran el volcán.
class Cima extends Escena:
	func _armar() -> void:
		var c := Mapa10.CANION
		actor("byte", "byte", c + Vector3(-7.8, 18, -75), 0)
		actor("ferox", "ferox", c + Vector3(-6.0, 18, -75.2), 0)
		tomas = {"" = [c + Vector3(-7, 20.6, -69), c + Vector3(-7, 20, -80)], byte = [c + Vector3(-9.4, 19.8, -78), c + Vector3(-7.7, 19.4, -75)], ferox = [c + Vector3(-4.6, 19.8, -78.2), c + Vector3(-6.1, 19.4, -75.2)], voz = [c + Vector3(-7, 21.4, -68), c + Vector3(-9, 18, -90)]}
