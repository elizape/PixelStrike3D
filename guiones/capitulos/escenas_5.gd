class_name Escenas5
extends RefCounted


## Los dos caminan entre las naves caídas. Sobre el mapa de verdad.
class Campo extends Escena:
	func _armar() -> void:
		juego.jugador.visible = false
		actor("byte", "byte", Vector3(-0.9, 0, 60), 0).set_meta("paso", 3.4)
		actor("jade", "jade", Vector3(0.9, 0, 60.8), 0).set_meta("paso", 3.4)

	func _mover(dt: float) -> void:
		for q in ["byte", "jade"]:
			actores[q].position.z -= dt * 1.1

	func _exit_tree() -> void:
		if is_instance_valid(juego.jugador):
			juego.jugador.visible = true
