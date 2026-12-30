class_name Gente
extends RefCounted
## Los que andan por las calles de Khar: vecinos, Pipo y los vigías.


## Alguien con quien se puede hablar todas las veces que haga falta.
class Vecino extends Node3D:
	var juego: Historia
	var modelo: Modelo
	var pasea: Array = []                    # dos puntos entre los que camina
	var charla: Interactivo
	var _hacia := 1
	var _espera := 0.0
	var _seña: MeshInstance3D

	static func crear(en: Historia, quien: String, lugar: Vector3, giro: float, hablar: Callable, tam := 1.0, pasea_ := []) -> Vecino:
		var v := Vecino.new()
		v.juego = en
		v.position = lugar
		v.pasea = pasea_
		v.modelo = Modelo.new(quien)
		v.modelo.scale = Vector3.ONE * tam
		v.modelo.rotation.y = deg_to_rad(giro)
		v.add_child(v.modelo)
		en.mundo.add_child(v)
		v.modelo.desarmar()
		en.actores[quien] = v
		v.charla = Interactivo.crear(v, Vector3.ZERO, "hablar con " + Retratos.nombre(quien).capitalize(), func():
			if is_instance_valid(v._seña):
				v._seña.queue_free()
			en.mirarse(v)
			hablar.call(), true)
		v.charla.radio = 3.0
		v._seña = en.pieza(Vector3(0, 2.7 * tam, 0), Color("ffd98a"), 0.16, v)
		return v

	func _physics_process(dt: float) -> void:
		var paso := 0.0
		var cerca := juego.jugador.global_position.distance_to(global_position) < 4.0
		if cerca:
			var d := juego.jugador.global_position - global_position
			modelo.rotation.y = lerp_angle(modelo.rotation.y, atan2(-d.x, -d.z), dt * 5.0)
		elif pasea:
			var d: Vector3 = pasea[_hacia] - position
			_espera -= dt
			if d.length() < 0.3:
				_hacia = 1 - _hacia
				_espera = 2.5
			elif _espera <= 0.0:
				paso = 1.6
				position += d.normalized() * paso * dt
				modelo.rotation.y = lerp_angle(modelo.rotation.y, atan2(-d.x, -d.z), dt * 6.0)
		modelo.animar(dt, paso, 5.0)


## Pipo: un Zyrak bebé. Cuando lo encontrás, te sigue.
class Cachorro extends Node3D:
	var juego: Historia
	var modelo := Modelo.new("pipo")
	var siguiendo: Node3D
	var _t := 0.0
	var _rumbo := Vector3.ZERO

	static func crear(en: Historia, lugar: Vector3) -> Cachorro:
		var c := Cachorro.new()
		c.juego = en
		c.position = lugar
		c.modelo.scale = Vector3.ONE * 0.42
		c.add_child(c.modelo)
		en.mundo.add_child(c)
		return c

	func _physics_process(dt: float) -> void:
		var paso := 0.0
		if siguiendo:
			var d := siguiendo.global_position - global_position
			_t -= dt
			if _t <= 0.0:
				_t = 0.25
				_rumbo = juego.rumbo_a(global_position, siguiendo.global_position)
			if d.length() > 25.0:
				global_position = siguiendo.global_position + Vector3(0.5, 0, 0.5)
				reset_physics_interpolation()
			elif d.length() > 2.0:
				paso = minf(8.0, d.length() * 2.2)
				global_position += _rumbo * paso * dt
				modelo.rotation.y = lerp_angle(modelo.rotation.y, atan2(-_rumbo.x, -_rumbo.z), dt * 9.0)
			var rayo := PhysicsRayQueryParameters3D.create(global_position + Vector3.UP * 1.2, global_position + Vector3.DOWN * 6.0, 1)
			var suelo := get_world_3d().direct_space_state.intersect_ray(rayo)
			if suelo:
				global_position.y = lerpf(global_position.y, suelo.position.y, minf(1.0, dt * 14.0))
		else:
			modelo.position.y = absf(sin(modelo.fase * 0.8)) * 0.18      # saltitos: quiere que lo vean
		modelo.animar(dt, paso, 7.0)


## Guardia que recorre un camino. Lo que alcanza a ver está pintado en el piso.
class Vigia extends Node3D:
	const ALCANCE := 10.0
	const ABRE := 0.56                       # rad a cada lado
	var juego: Historia
	var modelo := Modelo.new("guardia")
	var ruta: Array = []
	var _i := 1
	var _espera := 0.0
	var _cono := MeshInstance3D.new()
	var _color := Efectos.luz(Color(1.0, 0.8, 0.2, 0.5)).duplicate() as StandardMaterial3D

	static func crear(en: Historia, camino: Array, quien := "guardia") -> Vigia:
		var v := Vigia.new()
		if quien != "guardia":
			v.modelo.free()
			v.modelo = Modelo.new(quien)
		v.juego = en
		v.ruta = camino
		v.position = camino[0]
		en.mundo.add_child(v)
		return v

	func _ready() -> void:
		add_to_group("vigias")
		add_child(modelo)
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		for i in 10:
			st.add_vertex(Vector3.ZERO)
			for k in [i, i + 1]:
				var a: float = -ABRE + ABRE * 2.0 * k / 10.0
				st.add_vertex(Vector3(sin(a), 0, -cos(a)) * ALCANCE)
		_cono.mesh = st.commit()
		_color.cull_mode = BaseMaterial3D.CULL_DISABLED
		_cono.material_override = _color
		_cono.position.y = 0.07
		_cono.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		modelo.add_child(_cono)

	func ve(punto: Vector3, extra := 0.0) -> bool:
		var d := (punto - global_position) * Vector3(1, 0, 1)
		if d.length() > ALCANCE + extra or absf(punto.y - global_position.y) > 3.0:
			return false
		if d.length() > 1.5 and absf(wrapf(atan2(-d.x, -d.z) - modelo.rotation.y, -PI, PI)) > ABRE + extra * 0.06:
			return false
		var rayo := PhysicsRayQueryParameters3D.create(global_position + Vector3.UP * 1.8, punto + Vector3.UP * 1.3, 1)
		return get_world_3d().direct_space_state.intersect_ray(rayo).is_empty()

	func _physics_process(dt: float) -> void:
		var paso := 0.0
		var j := juego.jugador
		if ve(j.global_position):
			var cerca := 1.0 - global_position.distance_to(j.global_position) / ALCANCE
			juego.sospecha += dt * (0.7 + cerca * 2.2)
			_espera = maxf(_espera, 0.7)
			var d := j.global_position - global_position
			modelo.rotation.y = lerp_angle(modelo.rotation.y, atan2(-d.x, -d.z), dt * 3.0)
			_color.albedo_color = Color(1.0, 0.2, 0.1, 0.6)
		else:
			_color.albedo_color = Color(1.0, 0.8, 0.2, 0.5)
			var d: Vector3 = ruta[_i] - position
			_espera -= dt
			if d.length() < 0.2:
				_i = (_i + 1) % ruta.size()
				_espera = 1.3
			else:
				modelo.rotation.y = rotate_toward(modelo.rotation.y, atan2(-d.x, -d.z), dt * 2.2)
				if _espera <= 0.0:
					paso = 2.4
					position = position.move_toward(ruta[_i], paso * dt)
		modelo.animar(dt, paso, 5.0)
