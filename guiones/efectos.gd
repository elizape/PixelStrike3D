class_name Efectos
extends RefCounted
## Partículas de cubitos, portales y destellos.

static var _materiales := {}


static func luz(color: Color) -> StandardMaterial3D:
	if not _materiales.has(color):
		var m := StandardMaterial3D.new()
		m.albedo_color = color
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		if color.a < 1.0:
			m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
			m.cull_mode = BaseMaterial3D.CULL_DISABLED
		_materiales[color] = m
	return _materiales[color]


## Cubitos que saltan, caen y se achican, como las partículas de muerte del 2D.
static func estallar(mundo: Node3D, lugar: Vector3, color: Color, cantidad := 26, fuerza := 6.0, tam := 0.15, duracion := 0.8) -> void:
	var p := CPUParticles3D.new()
	var caja := BoxMesh.new()
	caja.size = Vector3.ONE * tam
	p.mesh = caja
	p.material_override = luz(color)
	p.amount = cantidad
	p.lifetime = duracion
	p.one_shot = true
	p.explosiveness = 1.0
	p.direction = Vector3.UP
	p.spread = 80.0
	p.initial_velocity_min = fuerza * 0.4
	p.initial_velocity_max = fuerza
	p.gravity = Vector3(0, -14, 0)
	p.scale_amount_min = 0.5
	p.scale_amount_max = 1.3
	var curva := Curve.new()
	curva.add_point(Vector2(0, 1))
	curva.add_point(Vector2(1, 0))
	p.scale_amount_curve = curva
	p.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
	p.emission_sphere_radius = tam * 2.0
	p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	p.position = lugar
	mundo.add_child(p)
	p.emitting = true
	mundo.get_tree().create_timer(duracion + 0.2, false).timeout.connect(p.queue_free)


static func fogonazo(mundo: Node3D, lugar: Vector3, color: Color) -> void:
	var l := OmniLight3D.new()
	l.light_color = color
	l.omni_range = 5.0
	l.light_energy = 2.2
	l.position = lugar
	mundo.add_child(l)
	var t := l.create_tween()
	t.tween_property(l, "light_energy", 0.0, 0.09)
	t.tween_callback(l.queue_free)


## Marco de luz por el que entran las tropas. Dura lo que tarda en salir el enemigo.
static func portal(mundo: Node3D, lugar: Vector3, hacia: Vector3, color: Color, segundos: float) -> void:
	var raiz := Node3D.new()
	raiz.position = lugar
	mundo.add_child(raiz)
	var plano := Vector3(hacia.x, lugar.y, hacia.z)
	if plano.distance_to(lugar) > 0.1:
		raiz.look_at(plano)
	for i in 20:
		var ang := i * TAU / 20
		var m := MeshInstance3D.new()
		var caja := BoxMesh.new()
		caja.size = Vector3.ONE * 0.26
		m.mesh = caja
		m.position = Vector3(cos(ang) * 1.3, 1.5 + sin(ang) * 1.6, 0)
		m.material_override = luz(color)
		raiz.add_child(m)
	var centro := MeshInstance3D.new()
	var disco := BoxMesh.new()
	disco.size = Vector3(1.9, 2.4, 0.05)
	centro.mesh = disco
	centro.position.y = 1.5
	centro.material_override = luz(Color(color, 0.35))
	raiz.add_child(centro)
	raiz.scale = Vector3(0.05, 0.05, 0.05)
	var t := raiz.create_tween()
	t.tween_property(raiz, "scale", Vector3.ONE, segundos * 0.6).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	t.tween_interval(segundos * 0.8)
	t.tween_property(raiz, "scale", Vector3(0.05, 1.2, 0.05), 0.2)
	t.tween_callback(raiz.queue_free)


## Aro que se agranda por el piso.
static func onda(mundo: Node3D, lugar: Vector3, color: Color, radio: float) -> void:
	var raiz := Node3D.new()
	raiz.position = lugar
	mundo.add_child(raiz)
	for i in 48:
		var ang := i * TAU / 48
		var m := MeshInstance3D.new()
		var caja := BoxMesh.new()
		caja.size = Vector3(0.05, 0.05, 0.14)
		m.mesh = caja
		m.position = Vector3(cos(ang), 0, sin(ang))
		m.rotation.y = -ang
		m.material_override = luz(color)
		raiz.add_child(m)
	raiz.scale = Vector3.ONE * 0.5
	var t := raiz.create_tween()
	t.tween_property(raiz, "scale", Vector3(radio, radio * 0.4, radio), 0.55).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	t.tween_callback(raiz.queue_free)
