class_name Escenas4
extends RefCounted


## Los dos frente a la nave, bajo la lluvia de fuego. Sobre el mapa de verdad.
class Ciudad extends Escena:
	var _t_cae := 0.0

	func _armar() -> void:
		juego.jugador.visible = false
		actor("byte", "byte", Vector3(-0.9, 0, 66), 12)
		actor("jade", "jade", Vector3(1.1, 0, 66.4), -15)
		tomas = {"" = [Vector3(0, 2.0, 61.5), Vector3(0, 1.4, 66)], byte = [Vector3(-1.8, 1.8, 62.8), Vector3(-0.8, 1.5, 66)], jade = [Vector3(2.0, 1.8, 63.2), Vector3(1.0, 1.5, 66.4)]}

	func _mover(dt: float) -> void:
		_t_cae -= dt
		if _t_cae <= 0.0:                               # piedras que caen sobre la ciudad
			_t_cae = 0.45
			var meta := Vector3(randf_range(-60, 60), randf_range(0, 14), randf_range(-110, 30))
			var p := malla(Peligro._malla_meteoro(), meta + Vector3(20, 90, -30), 1.6)
			p.rotation = Vector3(-0.3, 0, -0.2)
			var tw := p.create_tween()
			tw.tween_property(p, "position", meta, 1.3)
			tw.tween_callback(func():
				boom(meta, 2.4)
				p.queue_free())

	func _exit_tree() -> void:
		if is_instance_valid(juego.jugador):
			juego.jugador.visible = true


## La nave se incendia y se cae a pedazos.
class Caida extends Escena:
	var _t_boom := 0.0
	var _casco: MeshInstance3D

	func _armar() -> void:
		for n in juego.mapa.get_children():
			if n is MeshInstance3D and n.scale.x > 2.1:
				_casco = n

	func _mover(dt: float) -> void:
		_casco.position.y -= dt * (1.0 + t * 1.2)
		_casco.rotation.z = -0.02 * t * t
		_t_boom -= dt
		if _t_boom <= 0.0:
			_t_boom = 0.16
			boom(_casco.position + Vector3(randf_range(-90, 90), randf_range(-12, 14), randf_range(10, 36)), randf_range(3.0, 5.5))


## El puente Ocaso a la mañana siguiente.
class Amanecer extends Escena:
	func _armar() -> void:
		juego.mapa.visible = false
		var puente := Mapa3.new()
		add_child(puente)
		entorno = puente.entorno_mapa
		puente.nave.visible = false
		puente.sol.light_color = Color("fff2d8")
		puente.sol.light_energy = 1.7
		entorno.ambient_light_color = Color("f0d8e0")
		entorno.ambient_light_energy = 0.8
		actor("byte", "byte", Vector3(-0.6, 12, 34), 20, "firme")
		actor("jade", "jade", Vector3(1.4, 12, 34.3), -25, "firme")
		tomas = {"" = [Vector3(0.4, 14.0, 29.6), Vector3(0.4, 13.4, 34)], byte = [Vector3(-1.6, 13.8, 31), Vector3(-0.5, 13.4, 34)], jade = [Vector3(2.6, 13.8, 31.4), Vector3(1.3, 13.4, 34.3)]}

	func _process(dt: float) -> void:
		super(dt)
