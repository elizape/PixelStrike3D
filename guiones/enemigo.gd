class_name Enemigo
extends CharacterBody3D
## Las tres tropas. Los números están en Ajustes.ENEMIGOS.

enum {BUSCA, MARCA, CORRE, CANSADO}

const AVISO_ZYRAK := 0.8

var juego: Juego
var tipo := ""
var datos: Dictionary
var vida := 1.0
var vivo := true
var powerup := ""                       # lo que suelta al morir
var modelo: Modelo

var dormido := false:                   # espera a ver al jugador
	set(v):
		if dormido and not v and is_inside_tree():
			gritar("aviso")
		dormido = v
var aturdido := 0.0

var _escala: Dictionary
var _estado := BUSCA
var _t_estado := 0.0
var _t_disparo := 0.0
var _carga := -1.0                      # s que faltan para que salga el tiro
var _t_contacto := 0.0
var _lado := 1.0
var _sin_ver := 0.0                      # s sin ver al jugador
var _t_lado := 0.0
var _distancia := 10.0                  # a la que se planta un Raptor
var _embestida := Vector3.ZERO
var _linea: MeshInstance3D
var _guia := Vector3.ZERO                # por dónde ir cuando no ve al jugador
var _t_guia := 0.0
var escudo := 0                         # tiros que aguanta el escudo
var _placa: MeshInstance3D
var _t_reflejo := 0.0
var _tono := randf_range(0.92, 1.1)      # cada uno tiene su voz
var _t_grito := 0.0
var _t_grunido := randf_range(2.0, 7.0)
var _paso := 1.0
var carrera := false                    # Zyrak de una estampida: corre derecho y después sale a buscar al jugador


static func crear(en: Juego, que: String, lugar: Vector3, escala: Dictionary) -> Enemigo:
	var e: Enemigo = Criatura.new() if Abaddon.CUERPOS.has(que) else Enemigo.new()
	e.juego = en
	e.tipo = que
	e.datos = Ajustes.ENEMIGOS[que]
	e._escala = escala
	# El Zyrak cae de un tiro en cualquier oleada, como en el 2D
	e.vida = e.datos.vida if que == "zyrak" else roundf(e.datos.vida * escala.vida)
	e.position = lugar
	en.mundo.add_child(e)
	return e


func _ready() -> void:
	add_to_group("enemigos")
	collision_layer = Bala.ENEMIGOS
	collision_mask = Bala.MUNDO
	var forma := CollisionShape3D.new()
	forma.shape = CapsuleShape3D.new()
	forma.shape.radius = datos.radio
	forma.shape.height = maxf(datos.alto, datos.radio * 2.0)
	forma.position.y = forma.shape.height / 2.0
	add_child(forma)
	modelo = Modelo.new(datos.get("modelo", tipo))
	add_child(modelo)
	_distancia = randf_range(8.0, 14.0)
	_t_disparo = randf_range(0.5, 1.0) * datos.cadencia
	_lado = [-1.0, 1.0].pick_random()
	var al_jugador := juego.jugador.global_position - global_position
	modelo.rotation.y = atan2(-al_jugador.x, -al_jugador.z)
	escudo = datos.get("escudo", 0)
	if escudo:
		poner_placa(1.5, 2.1)
	(func(): if vivo and not dormido and not self is Jefe: gritar("aviso")).call_deferred()


func _exit_tree() -> void:
	if is_instance_valid(_linea):
		_linea.queue_free()


## Su voz. Los quejidos no se pisan entre sí.
func gritar(que: String, volumen := -3.0) -> void:
	if que == "dolor" and _t_grito > 0.0:
		return
	_t_grito = 0.4
	juego.sonido.bestia(tipo, que, centro(), volumen + (4.0 if self is Jefe else 0.0), _tono if not self is Jefe else 1.0)


func _hacer_ruidos(dt: float) -> void:
	_t_grito -= dt
	_t_grunido -= dt
	if _t_grunido <= 0.0:
		_t_grunido = randf_range(4.0, 10.0)
		gritar("grunido", -9.0)
	if is_on_floor() and datos.radio > 0.8:            # a los grandes se los oye caminar
		_paso = juego.sonido.paso(_paso, Vector2(velocity.x, velocity.z).length() * dt, 2.4 * datos.radio, "pesado", global_position, -9.0 if not self is Jefe else -3.0)


func como() -> String:
	return datos.get("como", tipo)


## El escudo de energía que lleva adelante.
func poner_placa(ancho: float, alto: float) -> void:
	_placa = MeshInstance3D.new()
	_placa.mesh = BoxMesh.new()
	_placa.mesh.size = Vector3(ancho, alto, 0.08)
	_placa.material_override = Efectos.luz(Color(0.35, 0.75, 1.0, 0.45))
	_placa.position = Vector3(0, alto * 0.55, -1.1)
	modelo.add_child(_placa)


func centro() -> Vector3:
	return global_position + Vector3.UP * datos.alto * 0.5


func _physics_process(dt: float) -> void:
	var jugador := juego.jugador
	var al_jugador := jugador.global_position - global_position
	al_jugador.y = 0.0
	var dist := al_jugador.length()
	var frente := al_jugador / maxf(dist, 0.01)
	_t_contacto -= dt
	if dormido:
		if dist < datos.get("vista", Ajustes.VISTA) and (_ve_al_jugador() or _lo_ve_asomado()):
			dormido = false
		if tipo != "gargola":
			modelo.animar(dt, 0.0, 1.0)
		elif modelo.postura == "":
			modelo.poner_postura("rodilla")
			modelo.animar(dt, 0.0, 1.0)
		return
	if aturdido > 0.0:
		aturdido -= dt
		_carga = -1.0
		velocity = Vector3(0, velocity.y - 25.0 * dt, 0)
		move_and_slide()
		modelo.rotation.z = sin(aturdido * 20.0) * 0.06
		return
	_hacer_ruidos(dt)
	var quiere := Vector3.ZERO
	if jugador.vida > 0.0:
		match como():
			_ when carrera: quiere = _correr_de_largo(dt)
			"raptor": quiere = _raptor(dt, dist, frente)
			"crawler": quiere = _crawler(dt, dist, frente)
			"zyrak": quiere = _zyrak(dt, dist, frente)
			"dron": quiere = _dron(dt, dist, frente)
			"caza": quiere = _caza(dt)
			"asteroide": quiere = _embestida * datos.velocidad
			_: quiere = _jefe(dt, dist, frente)
		if dist < datos.radio + 0.75 and absf(jugador.global_position.y - global_position.y) < (1.5 if datos.radio < 3.0 else datos.alto) and _t_contacto <= 0.0 and _estado != MARCA:
			_t_contacto = 1.1
			modelo.retroceso = 1.0
			jugador.recibir_danio(datos.contacto * _escala.danio, global_position)
			if como() == "asteroide":
				(juego as Historia).hechos["choque"] = true
				recibir_danio(999.0)
				return
	if _estado != CORRE:
		quiere += _separarse()
	if datos.has("vuela"):
		velocity = quiere
		if datos.vuela > 0.0:                         # flota a cierta altura del jugador
			velocity.y = (jugador.global_position.y + datos.vuela + sin(modelo.fase) * 0.3 - global_position.y) * 2.5
	else:
		velocity = Vector3(quiere.x, velocity.y - 25.0 * dt, quiere.z)
	move_and_slide()
	Juego.subir_escalon(self, quiere)
	if datos.get("vuela", 1.0) == 0.0 and not self is Jefe and global_position.z > jugador.global_position.z + 14.0:      # pasó de largo
		juego.enemigo_perdido(self)
		return
	if global_position.y < juego.fondo:              # se cayó del mapa
		juego.enemigo_perdido(self)
		return
	var mirar := _embestida if _estado in [MARCA, CORRE] else frente
	if como() == "crawler" and quiere.length() > 0.5:
		mirar = quiere
	modelo.rotation.y = lerp_angle(modelo.rotation.y, atan2(-mirar.x, -mirar.z), minf(1.0, dt * 9.0))
	modelo.animar(dt, Vector2(velocity.x, velocity.z).length(), datos.velocidad)


# ============================================================================
# Conductas
# ============================================================================
func _raptor(dt: float, dist: float, frente: Vector3) -> Vector3:
	var ve := _ve_al_jugador()
	_t_reflejo -= dt
	if tipo == "elite" and _t_reflejo < 1.6 and _t_reflejo > 1.35:      # se corre de un salto
		return frente.cross(Vector3.UP) * _lado * 13.0
	if tipo == "elite" and ve and _t_reflejo <= 0.0 and juego.jugador._combate > 1.0:
		_t_reflejo = 1.6
		_lado = [-1.0, 1.0].pick_random()
	if _apuntar_y_tirar(dt, ve and dist < 32.0, 0.45, "plasma"):
		return Vector3.ZERO                       # se frena para tirar
	_t_lado -= dt
	if _t_lado <= 0.0:
		_t_lado = randf_range(1.2, 2.8)
		_lado = [-1.0, 0.0, 1.0].pick_random()
	var rumbo := frente.cross(Vector3.UP) * _lado * 0.7
	if not ve or dist > _distancia + 1.5:
		rumbo = frente
	elif dist < _distancia - 3.0:
		rumbo = -frente
	return _rodear(rumbo) * datos.velocidad * _escala.velocidad


func _crawler(dt: float, dist: float, frente: Vector3) -> Vector3:
	if _apuntar_y_tirar(dt, dist > 4.0 and dist < 18.0 and _ve_al_jugador(), 0.6, "fuego"):
		return Vector3.ZERO
	if dist < 1.2:
		return Vector3.ZERO
	var apuro := 1.7 if dist < 6.0 else 1.0
	return _rodear(frente) * datos.velocidad * _escala.velocidad * apuro


## Busca, marca una línea en el piso, embiste y queda cansado: ahí es fácil pegarle.
func _zyrak(dt: float, dist: float, frente: Vector3) -> Vector3:
	_t_estado -= dt
	match _estado:
		BUSCA:
			if dist < 20.0 and _t_estado <= 0.0 and _ve_al_jugador():
				_estado = MARCA
				_t_estado = AVISO_ZYRAK
				_embestida = frente
				_marcar_linea(minf(dist + 7.0, 26.0))
				gritar("ataque")
				return Vector3.ZERO
			return _rodear(frente) * 7.5
		MARCA:
			modelo.fase += dt * 14.0
			if _t_estado <= 0.0:
				_estado = CORRE
				_t_estado = _linea.mesh.size.z / datos.velocidad if is_instance_valid(_linea) else 1.0
			return Vector3.ZERO
		CORRE:
			if _t_estado <= 0.0 or is_on_wall():
				_estado = CANSADO
				_t_estado = 1.2
				if is_instance_valid(_linea):
					_linea.queue_free()
			return _embestida * datos.velocidad
		CANSADO:
			if _t_estado <= 0.0:
				_estado = BUSCA
				_t_estado = randf_range(0.2, 0.8)
	return Vector3.ZERO


## Flota de costado, marca una franja en el piso y la barre con un láser.
func _dron(dt: float, dist: float, frente: Vector3) -> Vector3:
	_t_disparo -= dt
	if _t_disparo <= 0.0 and dist < 26.0 and _ve_al_jugador():
		_t_disparo = datos.cadencia * _escala.cadencia * randf_range(0.9, 1.3)
		var pies := Vector3(global_position.x, juego.jugador.global_position.y, global_position.z)
		var p := Peligro.franja(juego, pies, pies + frente * 30.0, 1.5, 0.9, datos.danio * _escala.danio, 0.0, Color("ff4a5a"))
		var sonido := juego.sonido
		p.al_caer = func(): sonido.en(pies, ["armas/laser"], -2.0)
		gritar("ataque")
	_t_lado -= dt
	if _t_lado <= 0.0:
		_t_lado = randf_range(1.0, 2.2)
		_lado = [-1.0, 1.0].pick_random()
	if dist > 14.0 or not _ve_al_jugador():
		return _rodear(frente) * datos.velocidad
	return (frente.cross(Vector3.UP) * _lado - frente * (0.8 if dist < 7.0 else 0.0)) * datos.velocidad


## En el espacio: viene de frente zigzagueando, tira y sigue de largo.
func _caza(dt: float) -> Vector3:
	_t_lado += dt
	_t_disparo -= dt
	var a := juego.jugador.global_position - global_position
	if _t_disparo <= 0.0 and a.length() > 12.0 and a.z > 0.0:
		_t_disparo = datos.cadencia
		Bala.crear(juego, global_position + a.normalized() * 2.0, a.normalized() * datos.bala, datos.danio * _escala.danio, false, "plasma")
		juego.sonido.disparo("plasma", global_position, -4.0, 0.8)
	return Vector3(sin(_t_lado * 1.7 + _distancia) * 6.0, cos(_t_lado * 1.3 + _distancia) * 4.0, datos.velocidad if absf(a.z) < 45.0 or a.z < 0.0 else datos.velocidad * 1.6)


## En una estampida: marca la línea, la recorre entera, se cansa y sigue como cualquier Zyrak.
func _correr_de_largo(dt: float) -> Vector3:
	_t_estado -= dt
	if _estado == MARCA:
		modelo.fase += dt * 14.0
		if _t_estado <= 0.0:
			_estado = CORRE
			_t_estado = _linea.mesh.size.z / datos.velocidad if is_instance_valid(_linea) else 1.0
		return Vector3.ZERO
	if _t_estado <= 0.0:
		carrera = false
		_estado = CANSADO
		_t_estado = 1.2
		if is_instance_valid(_linea):
			_linea.queue_free()
		return Vector3.ZERO
	return _embestida * datos.velocidad


func largar(destino: Vector3) -> void:
	carrera = true
	_estado = MARCA
	_t_estado = AVISO_ZYRAK
	_embestida = ((destino - global_position) * Vector3(1, 0, 1)).normalized()
	_marcar_linea(global_position.distance_to(destino))


## Devuelve true mientras está cargando el tiro: ese es el aviso para esquivar.
func _apuntar_y_tirar(dt: float, puede: bool, aviso: float, forma: String) -> bool:
	if _carga >= 0.0:
		_carga -= dt
		if _carga < 0.0:
			_t_disparo = datos.cadencia * _escala.cadencia * randf_range(0.85, 1.25)
			var desde := centro() + Vector3.UP * 0.2
			var blanco := juego.jugador.global_position + Vector3.UP * 1.0
			var rumbo := (blanco - desde).normalized()
			modelo.retroceso = 1.0
			Bala.crear(juego, desde + rumbo * 0.8, rumbo * datos.bala, datos.danio * _escala.danio, false, forma)
			if tipo == "elite":                      # tira de a dos
				Bala.crear(juego, desde + rumbo * 0.8, rumbo.rotated(Vector3.UP, 0.12) * datos.bala, datos.danio * _escala.danio, false, forma)
			juego.sonido.disparo(forma, desde, -4.0, _tono)
		return true
	_t_disparo -= dt
	if _t_disparo <= 0.0 and puede:
		_carga = aviso
		gritar("ataque", -5.0)
		var brillo := Color("ff9a3c") if forma == "fuego" else Color("00f0f0")
		Efectos.estallar(juego.mundo, centro() + Vector3.UP * 0.2 - modelo.global_basis.z * 0.9, brillo, 10, 2.0, 0.1, aviso)
	return false


## Los jefes tienen su propia conducta (ver jefe.gd).
func _jefe(_dt: float, _dist: float, _frente: Vector3) -> Vector3:
	return Vector3.ZERO


# ============================================================================
# Movimiento
# ============================================================================
func _ve_al_jugador() -> bool:
	var rayo := PhysicsRayQueryParameters3D.create(centro() + Vector3.UP * 0.2,
		juego.jugador.global_position + Vector3.UP * 1.0, Bala.MUNDO)
	return get_world_3d().direct_space_state.intersect_ray(rayo).is_empty()


## De los ojos a la cabeza: un barril o un auto bajo tapa el tiro, pero no alcanza para esconderse.
func _lo_ve_asomado() -> bool:
	var rayo := PhysicsRayQueryParameters3D.create(global_position + Vector3.UP * datos.alto * 0.9,
		juego.jugador.global_position + Vector3.UP * 1.6, Bala.MUNDO)
	return get_world_3d().direct_space_state.intersect_ray(rayo).is_empty()


## Si hay algo adelante, prueba con rumbos cada vez más abiertos.
func _rodear(rumbo: Vector3) -> Vector3:
	_t_guia -= get_physics_process_delta_time()
	if _t_guia <= 0.0:                        # si hay una pared en el medio, sigue el camino
		_t_guia = randf_range(0.3, 0.5)
		_guia = Vector3.ZERO if _ve_al_jugador() else juego.rumbo_a(global_position, juego.jugador.global_position)
	if _guia != Vector3.ZERO:
		return _guia
	_sin_ver = 0.0 if _ve_al_jugador() else _sin_ver + get_physics_process_delta_time()
	if _sin_ver > 2.0:                        # algo lo tapa y no hay camino calculado: lo bordea, un rato por cada lado
		rumbo = rumbo.rotated(Vector3.UP, 1.2 if fmod(_sin_ver, 10.0) < 6.0 else -1.2)
	if rumbo.length() < 0.1:
		return rumbo
	var espacio := get_world_3d().direct_space_state
	var preferido := signf(_lado) if _lado != 0.0 else 1.0
	for grados in [0.0, 40.0, -40.0, 75.0, -75.0, 110.0, -110.0]:
		var prueba := rumbo.rotated(Vector3.UP, deg_to_rad(grados * preferido))
		var desde := global_position + Vector3.UP * 0.7
		var libre := true
		for costado in [-1.0, 1.0]:
			var corrido: Vector3 = desde + prueba.cross(Vector3.UP).normalized() * costado * datos.radio
			var rayo := PhysicsRayQueryParameters3D.create(corrido, corrido + prueba.normalized() * 2.4, Bala.MUNDO)
			if espacio.intersect_ray(rayo):
				libre = false
				break
		if libre:
			return prueba
	return -rumbo


func _separarse() -> Vector3:
	var empuje := Vector3.ZERO
	for otro: Enemigo in juego.enemigos():
		if otro == self:
			continue
		var d := global_position - otro.global_position
		d.y = 0.0
		var minimo: float = datos.radio + otro.datos.radio + 0.5
		if d.length() < minimo:
			empuje += (d.normalized() if d.length() > 0.05 else Vector3.RIGHT * _lado) * (minimo - d.length()) * 3.0
	return empuje


func _marcar_linea(largo: float) -> void:
	_linea = MeshInstance3D.new()
	var caja := BoxMesh.new()
	caja.size = Vector3(1.5, 0.03, largo)
	_linea.mesh = caja
	_linea.material_override = Efectos.luz(Color(1.0, 0.2, 0.12, 0.45))
	_linea.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	juego.mundo.add_child(_linea)
	_linea.global_position = global_position + _embestida * largo / 2.0 + Vector3.UP * 0.1
	_linea.rotation.y = atan2(-_embestida.x, -_embestida.z)
	_linea.reset_physics_interpolation()


# ============================================================================
# Daño
# ============================================================================
func aturdir(segundos: float) -> void:
	aturdido = segundos
	if is_instance_valid(_linea):
		_linea.queue_free()
	_estado = BUSCA


func recibir_danio(cantidad: float) -> void:
	if not vivo:
		return
	dormido = false
	if escudo > 0:                                 # cualquier especial lo rompe de una
		escudo = 0 if cantidad >= 30.0 else escudo - 1
		Efectos.estallar(juego.mundo, centro() - modelo.global_basis.z, Color("78c8ff"), 8 if escudo else 30, 4.0, 0.12)
		juego.sonido.en(centro(), ["cosas/escudo_roto"] if escudo <= 0 else Sonido.varios("cosas/escudo", 3), -2.0)
		if escudo <= 0 and _placa:
			_placa.queue_free()
		return
	vida -= cantidad
	modelo.destello()
	juego.sonido.en(centro(), Sonido.varios("cosas/golpe", 3), -4.0)
	gritar("dolor" if vida > 0.0 else "muerte")
	if vida <= 0.0:
		vivo = false
		Efectos.estallar(juego.mundo, centro(), datos.color, 30, 7.5, 0.17, 1.0)
		juego.enemigo_muerto(self)
		if tipo == "igneo":                          # explota y quema a los que tenga cerca
			var aca := centro()
			vivo = false
			juego.explotar(aca, 3.4, 25.0, 10.0)
		queue_free()
