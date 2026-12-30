class_name Escenas6
extends RefCounted


## La nave prestada a toda velocidad.
class Salto extends Escena:
	var color_estela := Color(0.6, 0.9, 1.0, 0.8)
	var _nave: MeshInstance3D

	func _armar() -> void:
		position = Vector3(0, 1500, 0)
		cielo(Color("050318"), Color("8ab0ff"), 0.6)
		_nave = malla(Bestiario.nave_prestada(), Vector3.ZERO)
		var sol_ := DirectionalLight3D.new()
		sol_.rotation = Vector3(-0.8, 0.6, 0)
		add_child(sol_)
		var estelas := CPUParticles3D.new()
		estelas.mesh = BoxMesh.new()
		estelas.mesh.size = Vector3(0.09, 0.09, 14.0)
		estelas.material_override = Efectos.luz(color_estela)
		estelas.amount = 260
		estelas.lifetime = 0.9
		estelas.preprocess = 1.0
		estelas.direction = Vector3.BACK
		estelas.spread = 0.0
		estelas.gravity = Vector3.ZERO
		estelas.initial_velocity_min = 190.0
		estelas.initial_velocity_max = 260.0
		estelas.emission_shape = CPUParticles3D.EMISSION_SHAPE_RING
		estelas.emission_ring_axis = Vector3.BACK
		estelas.emission_ring_radius = 26.0
		estelas.emission_ring_inner_radius = 5.0
		estelas.emission_ring_height = 10.0
		estelas.position.z = -130
		add_child(estelas)

	func _mover(_dt: float) -> void:
		_nave.position = Vector3(sin(t * 9.0) * 0.06, sin(t * 13.0) * 0.05, 0)
		_nave.rotation.z = sin(t * 1.3) * 0.08


## La ciudad de Khar, con cazas que pasan. Sobre el mapa de verdad.
class Khar extends Escena:
	var _cazas: Array[MeshInstance3D] = []

	func _armar() -> void:
		juego.jugador.visible = false
		var m: ArrayMesh = Bestiario.mallas("caza").torso
		for i in 5:
			_cazas.append(malla(m, Vector3(60 + i * 9, 42 + (i % 2) * 5, -30 - i * 8), 1.2))
			_cazas[i].rotation.y = PI / 2
		actor("tuk", "tuk", Vector3(-14, 0, 50.8), 200).desarmar()
		actor("vecino", "vecino", Vector3(-9, 0, 53), 60).desarmar()

	func _mover(dt: float) -> void:
		for c in _cazas:
			c.position.x -= dt * 22.0

	func _exit_tree() -> void:
		if is_instance_valid(juego.jugador):
			juego.jugador.visible = true
