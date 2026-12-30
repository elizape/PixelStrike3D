class_name Peligro
extends Node3D
## Zonas que avisan en el piso y después lastiman: meteoros, franjas de fuego, rayos y ondas.

var juego: Juego
var forma := "circulo"                  # circulo, franja u onda
var radio := 2.5
var largo := 10.0                       # de la franja, a lo largo de Z; el ancho es radio * 2
var aviso := 1.0
var danio := 12.0
var dura := 0.0                         # s que sigue quemando después de caer
var color := Color("ff5a1f")
var velocidad := 10.0                   # a la que se abre la onda
var al_caer := Callable()
var _t := 0.0
var _cayo := false
var _t_quema := 0.0
var _marca: Node3D
var _relleno: MeshInstance3D
var _llamas: CPUParticles3D


static func circulo(en: Juego, lugar: Vector3, radio_: float, aviso_: float, danio_: float, dura_ := 0.0, color_ := Color("ff5a1f")) -> Peligro:
	return _nuevo(en, lugar, "circulo", radio_, aviso_, danio_, dura_, color_)


## Franja recta por el piso.
static func franja(en: Juego, desde: Vector3, hasta: Vector3, ancho: float, aviso_: float, danio_: float, dura_ := 0.0, color_ := Color("ff5a1f")) -> Peligro:
	var p := _nuevo(en, (desde + hasta) / 2.0, "franja", ancho / 2.0, aviso_, danio_, dura_, color_, desde.distance_to(hasta))
	var d := hasta - desde
	p.rotation.y = atan2(-d.x, -d.z)
	return p


## Aro que se abre por el piso: se pasa esquivando justo cuando llega.
static func onda(en: Juego, lugar: Vector3, alcance: float, danio_: float, vel := 11.0, color_ := Color("ff9a2c")) -> Peligro:
	var p := _nuevo(en, lugar, "onda", alcance, 0.0, danio_, 0.0, color_)
	p.velocidad = vel
	return p


## Cae del cielo sobre lo primero que haya: abajo de un techo no llega.
static func meteoro(en: Juego, lugar: Vector3, radio_ := 2.6, aviso_ := 1.35, danio_ := 14.0) -> void:
	var rayo := PhysicsRayQueryParameters3D.create(lugar + Vector3.UP * 45, lugar + Vector3.DOWN * 4, Bala.MUNDO)
	var choque := en.get_world_3d().direct_space_state.intersect_ray(rayo)
	var suelo: Vector3 = choque.position if choque else lugar
	var p := circulo(en, suelo, radio_, aviso_, danio_)
	var piedra := MeshInstance3D.new()
	piedra.mesh = _malla_meteoro()
	piedra.scale = Vector3.ONE * radio_ / 2.6
	p.add_child(piedra)
	var de := Vector3(randf_range(-9, 9), 42, randf_range(-14, -4))
	piedra.position = de
	piedra.rotation = Vector3(randf() * 6, randf() * 6, 0)
	piedra.create_tween().tween_property(piedra, "position", Vector3.ZERO, aviso_)
	p.al_caer = func():
		piedra.queue_free()
		en.explotar(suelo + Vector3.UP * 0.3, radio_, 25.0, 0.0)


static var _meteoro: ArrayMesh


static func _malla_meteoro() -> ArrayMesh:
	if not _meteoro:
		var v := Voxel.new().elipsoide(Vector3.ZERO, Vector3(5, 5, 5), Color("4a2418"))
		for c: Vector3i in v.celdas.keys():
			if hash(c) % 3 == 0:
				v.pintar(c, c, Color("ff8a2a"), true)
		for i in 12:
			v.elipsoide(Vector3(0, 5 + i, 0), Vector3.ONE * maxf(0.8, 4.0 - i * 0.35), Color("ff5a1f") if i % 2 else Color("ffc23a"), true)
		_meteoro = v.malla(0.2)
	return _meteoro


static func _nuevo(en: Juego, lugar: Vector3, que: String, radio_: float, aviso_: float, danio_: float, dura_: float, color_: Color, largo_ := 0.0) -> Peligro:
	var p := Peligro.new()
	p.juego = en
	p.forma = que
	p.radio = radio_
	p.aviso = aviso_
	p.danio = danio_
	p.dura = dura_
	p.color = color_
	p.largo = largo_
	p.position = lugar
	en.mundo.add_child(p)
	return p


func _ready() -> void:
	_marca = Node3D.new()
	_marca.position.y = 0.09
	add_child(_marca)
	if forma == "onda":
		for i in 56:
			var ang := i * TAU / 56
			var b := _pieza(Vector3(0.05, 0.5, 0.13), Efectos.luz(color if i % 2 else color.lightened(0.4)))
			b.position = Vector3(cos(ang), 0.2, sin(ang))
			b.rotation.y = -ang
		_marca.scale = Vector3(0.3, 1, 0.3)
		return
	var borde := Efectos.luz(Color(1.0, 0.2, 0.12, 0.8))
	if forma == "franja":
		for x in [-radio, radio]:
			_pieza(Vector3(0.12, 0.04, largo), borde).position.x = x
		_relleno = _pieza(Vector3(radio * 2, 0.03, largo), Efectos.luz(Color(1.0, 0.25, 0.1, 0.35)))
	else:
		for i in 28:
			var ang := i * TAU / 28
			var b := _pieza(Vector3(0.12, 0.04, radio * TAU / 28), borde)
			b.position = Vector3(cos(ang), 0, sin(ang)) * radio
			b.rotation.y = -ang
		_relleno = _pieza(Vector3.ZERO, Efectos.luz(Color(1.0, 0.25, 0.1, 0.35)))
		_relleno.mesh = CylinderMesh.new()
		_relleno.mesh.top_radius = radio
		_relleno.mesh.bottom_radius = radio
		_relleno.mesh.height = 0.03
		_relleno.mesh.radial_segments = 20
	_relleno.scale = Vector3(0.01, 1, 0.01 if forma == "circulo" else 1.0)


func _pieza(tam: Vector3, material: Material) -> MeshInstance3D:
	var m := MeshInstance3D.new()
	m.mesh = BoxMesh.new()
	m.mesh.size = tam
	m.material_override = material
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_marca.add_child(m)
	return m


func adentro(punto: Vector3) -> bool:
	var p := to_local(punto)
	if absf(p.y) > 2.2:
		return false
	if forma == "franja":
		return absf(p.x) < radio + 0.25 and absf(p.z) < largo / 2.0
	return Vector2(p.x, p.z).length() < radio + 0.2


func _physics_process(dt: float) -> void:
	_t += dt
	if forma == "onda":
		_abrir_onda(dt)
		return
	if not _cayo:
		var k := minf(1.0, _t / aviso)
		_relleno.scale = Vector3(k, 1, k if forma == "circulo" else 1.0)
		if _t >= aviso:
			_caer()
		return
	_t_quema -= dt
	if dura > 0.0 and _t_quema <= 0.0 and adentro(juego.jugador.global_position):
		_t_quema = 0.6
		juego.jugador.recibir_danio(danio * 0.5, global_position)
	if _t > aviso + dura:
		if _llamas:
			_llamas.emitting = false
		set_physics_process(false)
		get_tree().create_timer(0.7, false).timeout.connect(queue_free)


func _caer() -> void:
	_cayo = true
	_marca.visible = false
	if adentro(juego.jugador.global_position):
		juego.jugador.recibir_danio(danio, global_position)
	if al_caer.is_valid():
		al_caer.call()
	else:
		juego.sonido.sonar(["fuego_1", "fuego_2", "fuego_3"], -8.0, 0.8)
	_llamas = CPUParticles3D.new()
	_llamas.mesh = BoxMesh.new()
	_llamas.mesh.size = Vector3.ONE * 0.32
	_llamas.material_override = Efectos.luz(color)
	_llamas.amount = clampi(int(radio * maxf(largo, radio * 2) * 2.2), 14, 90)
	_llamas.lifetime = 0.55
	_llamas.explosiveness = 0.0 if dura > 0.0 else 0.9
	_llamas.one_shot = dura <= 0.0
	_llamas.direction = Vector3.UP
	_llamas.spread = 12.0
	_llamas.gravity = Vector3.ZERO
	_llamas.initial_velocity_min = 2.0
	_llamas.initial_velocity_max = 5.5
	_llamas.scale_amount_min = 0.4
	_llamas.scale_amount_max = 1.3
	_llamas.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	_llamas.emission_box_extents = Vector3(radio * (1.0 if forma == "franja" else 0.75), 0.1, largo / 2.0 if forma == "franja" else radio * 0.75)
	_llamas.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_llamas)
	_llamas.emitting = true


func _abrir_onda(dt: float) -> void:
	var r := 0.6 + _t * velocidad
	_marca.scale = Vector3(r, 1, r)
	var d := juego.jugador.global_position - global_position
	var lejos := Vector2(d.x, d.z).length()
	if not _cayo and absf(d.y) < 1.3 and absf(lejos - r) < maxf(0.35, velocidad * dt):
		_cayo = true
		if juego.jugador.esquivando > 0.0:
			juego.jugador.esquive_perfecto()
		else:
			juego.jugador.recibir_danio(danio, global_position)
	if r > radio:
		queue_free()
