class_name Escenas7
extends RefCounted


## Sarn y un guardia en la sala de abajo. Sobre el mapa de verdad.
class Base extends Escena:
	var _luz: OmniLight3D

	func _armar() -> void:
		juego.jugador.visible = false
		var o := Mapa7.SALA
		actor("sarn", "sarn", o + Vector3(0, 0, 16.5), 180, "firme", 1.35)
		actor("guardia", "guardia", o + Vector3(1.6, 0, 12.6), 15)
		tomas = {"" = [o + Vector3(5, 2.6, 10), o + Vector3(0, 1.8, 16)], sarn = [o + Vector3(-1.6, 2.4, 12.6), o + Vector3(0.1, 2.3, 16.5)], guardia = [o + Vector3(-0.8, 2.4, 9.6), o + Vector3(1.4, 1.6, 12.6)]}
		_luz = lampara(o + Vector3(0, 6, 13), Color("ff4a3a"), 18, 3.0)
		actores.guardia.rotation.y = PI

	func _mover(_dt: float) -> void:
		_luz.light_energy = 1.6 + 1.4 * sin(t * 5.0)
		var h: bool = actores.guardia.habla
		actores.guardia.rotation.y = 0.0 if h else PI

	func _exit_tree() -> void:
		if is_instance_valid(juego.jugador):
			juego.jugador.visible = true
