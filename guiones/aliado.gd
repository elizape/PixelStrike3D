class_name Aliado
extends CharacterBody3D
## Un compañero: sigue al jugador, le tira a lo que ve y no recibe daño.

var juego: Historia
var clave := "jade"
var datos: Dictionary
var modelo: Modelo
var fuerza := 0.8                       # qué parte del daño del personaje hace
var _paso := 1.0
var desarmado := false
var quieto := false                     # herido, atado o esperando
var puesto = null                       # Vector3 donde pararse en vez de seguir al jugador
var lado := 1.0
var _t_disparo := 1.0
var _t_guia := 0.0
var _guia := Vector3.ZERO
var _lejos := 0.0                       # s que lleva sin alcanzar al jugador
var _blanco: Node3D


static func crear(en: Historia, quien: String, lugar: Vector3) -> Aliado:
	var a := Aliado.new()
	a.juego = en
	a.clave = quien
	a.datos = Ajustes.con_arma(quien, en.armas.get(quien, ""))
	a.position = lugar
	a.lado = -1.0 if en.aliados.size() % 2 else 1.0
	en.aliados.append(a)
	en.actores[quien] = a
	en.mundo.add_child(a)
	return a


func _ready() -> void:
	collision_layer = 0
	collision_mask = Bala.MUNDO
	var forma := CollisionShape3D.new()
	forma.shape = CapsuleShape3D.new()
	forma.shape.radius = 0.4
	forma.shape.height = 1.9
	forma.position.y = 0.95
	add_child(forma)
	modelo = Modelo.new(clave)
	modelo.poner_arma(juego.armas.get(clave, ""))
	modelo.rotation.y = juego.jugador.modelo.rotation.y
	add_child(modelo)


## Dónde va cada uno: dos a los costados y el tercero atrás.
func formacion() -> Vector3:
	if juego.aliados.size() < 3:
		return Vector3(2.0 * lado, 0, -1.6)
	return [Vector3(2.1, 0, -1.4), Vector3(-2.1, 0, -1.4), Vector3(0.6, 0, -3.4)][juego.aliados.find(self) % 3]


func _process(_dt: float) -> void:                 # si tapa la cámara, no se dibuja
	visible = juego.estado != Juego.JUGANDO or not juego.jugador.camara.current or (global_position + Vector3.UP * 1.3).distance_to(juego.jugador.camara.global_position) > 2.0


func _physics_process(dt: float) -> void:
	velocity = Vector3(0, velocity.y - 25.0 * dt, 0)
	if quieto:
		velocity = Vector3.ZERO
		modelo.animar(dt, 0.0, 1.0)
		return
	var jugador := juego.jugador
	var frente := Vector3.FORWARD.rotated(Vector3.UP, jugador.giro)
	var meta: Vector3 = puesto if puesto != null else jugador.global_position + frente * formacion().z + frente.cross(Vector3.UP) * formacion().x
	var falta := (meta - global_position) * Vector3(1, 0, 1)
	var cerca := falta.length() < 1.2 and absf(meta.y - global_position.y) < 2.5
	var quiere := Vector3.ZERO
	if not cerca:
		_t_guia -= dt
		if _t_guia <= 0.0:
			_t_guia = 0.25
			_guia = juego.rumbo_a(global_position, meta if falta.length() < 6.0 and puesto != null else jugador.global_position if falta.length() > 5.0 else meta)
		var apuro := clampf(falta.length() / 4.0, 0.5, 1.35)
		quiere = _guia * 7.0 * apuro
	velocity.x = quiere.x
	velocity.z = quiere.z
	move_and_slide()
	Juego.subir_escalon(self, quiere)
	_lejos = _lejos + dt if falta.length() > 14.0 or absf(meta.y - global_position.y) > 4.0 else 0.0
	if puesto == null and (_lejos > 2.5 or global_position.y < juego.fondo):       # se quedó atrás: reaparece cerca, fuera de cuadro
		_lejos = 0.0
		global_position = jugador.global_position - frente * 0.6 + Vector3.UP * 0.1
		reset_physics_interpolation()
	if is_on_floor():
		_paso = juego.sonido.paso(_paso, Vector2(velocity.x, velocity.z).length() * dt, 2.3, "", global_position, -15.0)
	_pelear(dt)
	var mirar := quiere
	if is_instance_valid(_blanco):
		mirar = _blanco.global_position - global_position
	elif quiere.length() < 0.5:
		mirar = frente
	modelo.rotation.y = lerp_angle(modelo.rotation.y, atan2(-mirar.x, -mirar.z), minf(1.0, dt * 9.0))
	modelo.animar(dt, Vector2(velocity.x, velocity.z).length(), 7.0)


## Cambia de persona sin moverse del lugar: en el relevo, el que se manejaba queda como compañero.
func ser(quien: String) -> void:
	juego.actores.erase(clave)
	juego.actores[quien] = self
	clave = quien
	datos = Ajustes.con_arma(quien, juego.armas.get(quien, ""))
	var giro := modelo.rotation.y
	modelo.free()
	modelo = Modelo.new(quien)
	modelo.poner_arma(juego.armas.get(quien, ""))
	modelo.rotation.y = giro
	add_child(modelo)


func _pelear(dt: float) -> void:
	_t_disparo -= dt
	if desarmado:
		_blanco = null
		return
	if _t_disparo > 0.0:
		return
	_blanco = null
	for e: Node3D in juego.enemigos() + juego.blancos():
		if e.get("dormido") or e.get("quieto") or e.global_position.distance_to(global_position) > 28.0 or not _ve(e):
			continue
		if _blanco == null or e.global_position.distance_to(global_position) < _blanco.global_position.distance_to(global_position):
			_blanco = e
	if _blanco == null:
		_t_disparo = 0.25
		return
	_t_disparo = datos.cadencia * 2.5 + randf() * 0.2
	var desde := global_position + Vector3.UP * 1.3
	var rumbo: Vector3 = (_blanco.centro() - desde).normalized()
	modelo.retroceso = 1.0
	var costado := rumbo.cross(Vector3.UP).normalized()
	for i in datos.perdigones:
		var a := deg_to_rad(datos.abanico)
		var b := Bala.crear(juego, desde + rumbo * 0.6, rumbo.rotated(costado, randf_range(-a, a)).rotated(Vector3.UP, randf_range(-a, a)) * datos.bala[0],
			datos.danio * fuerza, true, datos.forma)
		b._vida = maxf(0.6, datos.bala[1])
	juego.sonido.disparo(datos.forma, desde, -11.0)


func _ve(e: Node3D) -> bool:
	var rayo := PhysicsRayQueryParameters3D.create(global_position + Vector3.UP * 1.3, e.centro(), Bala.MUNDO)
	var choque := get_world_3d().direct_space_state.intersect_ray(rayo)
	return choque.is_empty() or choque.collider == e


## Se cae herido.
func caer() -> void:
	quieto = true
	modelo.poner_postura("caido")
