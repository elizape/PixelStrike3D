class_name Escenas8
extends RefCounted


## Los dos entran al hangar. Sobre el mapa de verdad.
class Hangar extends Escena:
	func _armar() -> void:
		juego.jugador.visible = false
		actor("byte", "byte", Vector3(-0.8, 0, 38), 0).set_meta("paso", 3.0)
		actor("jade", "jade", Vector3(1.0, 0, 38.6), 0).set_meta("paso", 3.0)

	func _mover(dt: float) -> void:
		for q in ["byte", "jade"]:
			if actores[q].position.z > 27.0:
				actores[q].position.z -= dt * 1.0

	func ojos() -> void:
		juego.mapa.oscurecer(true)
		var k := actor("sombra", "sombra", Vector3(0, 0, -8), 180, "firme", 1.55)
		var l := lampara(Vector3(0, 3.4, -5.6), Color("ff2a3a"), 5.0, 1.8)
		l.create_tween().tween_property(l, "light_energy", 3.0, 3.0).from(0.0)
		for x in [-0.13, 0.13]:
			var o := _bloque(k.position + Vector3(x, 2.98, 0.62), Vector3(0.12, 0.06, 0.05), _color(Color("ff3a3a"), true))
			o.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF

	func _exit_tree() -> void:
		juego.mapa.oscurecer(false)
		if is_instance_valid(juego.jugador):
			juego.jugador.visible = true


## El hangar explota y la nave sale.
class Escape extends Escena:
	var _t_boom := 0.0

	func _mover(dt: float) -> void:
		var n: MeshInstance3D = juego.mapa.salida
		n.position.y = minf(6.0, n.position.y + dt * 1.6)
		if t > 1.8:
			n.position.z -= dt * dt * 60.0 * (t - 1.6) * 8.0
		_t_boom -= dt
		if _t_boom <= 0.0:
			_t_boom = 0.28
			boom(Vector3(randf_range(-26, 26), randf_range(1, 12), randf_range(-36, 6)), randf_range(1.2, 2.4))


## La plaza de Khar, sin estatua.
class Plaza extends Escena:
	func _armar() -> void:
		juego.mapa.visible = false
		var khar := Mapa6.new()
		add_child(khar)
		entorno = khar.entorno_mapa
		entorno.ambient_light_color = Color("e0b8c8")
		entorno.ambient_light_energy = 0.55
		khar.sol.light_color = Color("ffd8b0")
		khar.sol.light_energy = 0.75
		khar.estatua.rotation = Vector3(0, PI - 0.4, PI / 2)
		khar.estatua.position = Vector3(6, 1.4, -71)
		actor("tuk", "tuk", Vector3(-1.6, 0, -66), 160).desarmar()
		actor("iri", "iri", Vector3(0.2, 0, -66.6), 185).desarmar()
		actor("oru", "oru", Vector3(2.4, 0, -66), 205, "", 0.75)
		var pipo := actor("pipo", "pipo", Vector3(3.6, 0, -64.6), 200, "", 0.42)
		pipo.set_meta("paso", 2.0)
		for i in 9:
			var v := actor("v%d" % i, ["mon", "vecino", "tuk", "iri"][i % 4], Vector3(-9 + i * 2.3, 0, -72.5 - (i % 3)), 180 + i * 9 - 40)
			v.desarmar()
		tomas = {"" = [Vector3(1, 2.4, -59), Vector3(0.6, 1.4, -67)], tuk = [Vector3(-2.4, 1.9, -62.6), Vector3(-1.5, 1.5, -66)], iri = [Vector3(0.9, 1.9, -63), Vector3(0.2, 1.5, -66.6)], oru = [Vector3(3.0, 1.4, -61.2), Vector3(2.8, 0.7, -66)]}

	func _mover(_dt: float) -> void:
		for i in 9:
			actores["v%d" % i].position.y = absf(sin(t * 5.0 + i)) * 0.35

	func _exit_tree() -> void:
		juego.mapa.visible = true


## De vuelta, a toda velocidad.
class Vuelta extends Escenas6.Salto:
	func _armar() -> void:
		super()
		tomas = {"" = [Vector3(6, 2.4, 6), Vector3(0, 0.3, -1)], byte = [Vector3(-5, 2, -5), Vector3(0, 0.3, 0)], jade = [Vector3(5, 1.6, -4.6), Vector3(0, 0.3, 0)]}
