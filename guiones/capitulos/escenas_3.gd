class_name Escenas3
extends RefCounted


## Byte y Jade entran al puente; del otro lado espera la jauría. Sobre el mapa de verdad.
class Puente extends Escena:
	func _armar() -> void:
		juego.jugador.visible = false
		actor("byte", "byte", Vector3(-1, 12, 78), 0).set_meta("paso", 4.0)
		actor("jade", "jade", Vector3(0.9, 12, 79), 0).set_meta("paso", 4.0)
		for i in 7:
			var z := actor("z%d" % i, "zyrak", Vector3(-7 + i * 2.2, 12, -176 - (i * 5) % 7), 180 + (i * 23) % 40 - 20, "", 2.0 if i == 3 else 1.0)
			z.set_meta("paso", 0.6)

	func _mover(dt: float) -> void:
		for q in ["byte", "jade"]:
			actores[q].position.z -= dt * 1.5

	func _exit_tree() -> void:
		if is_instance_valid(juego.jugador):
			juego.jugador.visible = true
