class_name Criatura
extends Enemigo
## Las bestias de Abaddon. Los números están en Ajustes.ENEMIGOS, los cuerpos en abaddon.gd.

const MIEDO := ["Bajito, Ferox.", "¿Seguís ahí?", "Por acá... por acá...", "No hagas ruido.", "Uno... dos... tres..."]

var _altura := 0.0
var _suelo := Vector3.ZERO              # adónde cae la Gárgola
var _casa := Vector3.ZERO               # donde duerme el Oyente
var _oido := Vector3.ZERO               # de dónde vino el último ruido
var _salto := 0.0


func _ready() -> void:
	super()
	modelo.scale = Vector3.ONE * datos.get("tam", 1.0)
	_casa = global_position
	if tipo == "gargola":
		modelo.desarmar()
		_altura = randf_range(4.5, 6.5)
	elif tipo == "oyente":
		add_to_group("oyentes")
		dormido = true
		modelo.position.y = -0.3


func recibir_danio(cantidad: float) -> void:
	if tipo == "cornudo" and _estado == CANSADO:           # clavado: entra el doble
		cantidad *= 2.0
	if tipo == "oyente" and dormido:
		oir(juego.jugador.global_position)
	super(cantidad)


func _jefe(dt: float, dist: float, frente: Vector3) -> Vector3:
	_t_estado -= dt
	return call("_" + tipo, dt, dist, frente)


## En manada: rodea, salta y muerde. Si el jugador está más arriba, trepa por la pared.
func _diablillo(dt: float, dist: float, frente: Vector3) -> Vector3:
	var sube := juego.jugador.global_position.y - global_position.y
	_salto -= dt
	if is_on_wall() and sube > 0.8 and dist < 14.0:
		velocity.y = 5.5
		return frente * 3.0
	if _salto > 0.55:                                       # en el aire
		return _embestida * 9.5
	if dist < 5.0 and _salto <= 0.0 and is_on_floor() and _ve_al_jugador():
		_salto = randf_range(1.5, 2.3)
		_embestida = frente
		velocity.y = 6.5
		juego.sonido.sonar(["zyrak"], -16.0, 1.9)
		return _embestida * 9.5
	_t_lado -= dt
	if _t_lado <= 0.0:
		_t_lado = randf_range(0.5, 1.2)
		_lado = [-1.0, 0.0, 1.0].pick_random()
	return _rodear((frente + frente.cross(Vector3.UP) * _lado * 0.8).normalized()) * datos.velocidad * _escala.velocidad


## Marca la línea y no frena hasta chocar. Contra una pared queda clavado de los cuernos.
func _cornudo(dt: float, dist: float, frente: Vector3) -> Vector3:
	match _estado:
		BUSCA:
			if dist < 24.0 and _t_estado <= 0.0 and _ve_al_jugador():
				_estado = MARCA
				_t_estado = 1.0
				_embestida = frente
				_marcar_linea(34.0)
				_linea.scale.x = 1.3
				juego.sonido.sonar(["zyrak"], -4.0, 0.6)
				return Vector3.ZERO
			return _rodear(frente) * datos.velocidad * 0.35
		MARCA:
			modelo.fase += dt * 12.0
			if _t_estado <= 0.0:
				_estado = CORRE
				_t_estado = 34.0 / datos.velocidad
		CORRE:
			if is_on_wall() and _t_estado < 34.0 / datos.velocidad - 0.12:
				_estado = CANSADO
				_t_estado = 3.6
				juego.jugador.sacudir(12.0)
				juego.sonido.sonar(["explosion"], -10.0, 0.8)
				Efectos.estallar(juego.mundo, centro() + _embestida * 1.4, Color("b0a090"), 24, 5.0, 0.2)
				if juego is Historia:
					juego.hud.avisar("¡Quedó clavado!", Color("82f0ff"))
			elif _t_estado <= 0.0:
				_estado = BUSCA
				_t_estado = 0.9
			if _estado != CORRE and is_instance_valid(_linea):
				_linea.queue_free()
			return _embestida * datos.velocidad
		CANSADO:
			modelo.fase += dt * 8.0
			if _t_estado <= 0.0:
				_estado = BUSCA
				_t_estado = 0.8
	return Vector3.ZERO


## Da vueltas en el aire, marca un círculo y se tira. Después de caer queda un rato en el piso.
func _gargola(dt: float, dist: float, frente: Vector3) -> Vector3:
	if modelo.postura:
		modelo.poner_postura("")
	var j := juego.jugador.global_position
	match _estado:
		BUSCA:
			if _t_estado <= 0.0 and dist < 16.0 and global_position.y > j.y + 2.5 and _ve_al_jugador():
				_estado = MARCA
				_t_estado = 0.95
				_suelo = j + juego.jugador.velocity * Vector3(0.35, 0, 0.35)
				_suelo.y = j.y
				Peligro.circulo(juego, _suelo, 2.2, 1.3, datos.danio * _escala.danio)
				juego.sonido.sonar(["esquive"], -8.0, 0.5)
				return Vector3.ZERO
			_salto = _salto + dt if global_position.y < j.y + 1.0 else 0.0
			if _salto > 3.0:                                  # quedó abajo de una cornisa: vuelve por arriba
				_salto = 0.0
				global_position = j + Vector3(-frente.x * 9.0, 7.0, -frente.z * 9.0)
				reset_physics_interpolation()
			var v: Vector3 = (frente.cross(Vector3.UP) * _lado + frente * clampf((dist - 8.0) * 0.3, -1.0, 1.4)) * datos.velocidad
			v.y = clampf((j.y + _altura - global_position.y) * 2.0, -6.0, 6.0)
			if is_on_wall():
				_lado = -_lado
			return v
		MARCA:
			if _t_estado <= 0.0:
				_estado = CORRE
				_t_estado = 0.7
			return Vector3.UP * 1.5
		CORRE:
			var d := _suelo - global_position
			if d.length() < 0.8 or _t_estado <= 0.0 or is_on_floor():
				_estado = CANSADO
				_t_estado = 1.6
			_embestida = (d * Vector3(1, 0, 1)).normalized() if (d * Vector3(1, 0, 1)).length() > 0.2 else frente
			return d.normalized() * 19.0
		CANSADO:
			if _t_estado <= 0.0:
				_estado = BUSCA
				_t_estado = randf_range(1.4, 2.6)
			return Vector3.DOWN * 6.0
	return Vector3.ZERO


## Se queda lejos, marca círculos que siguen al jugador y levanta a los que cayeron.
func _brujo(dt: float, dist: float, frente: Vector3) -> Vector3:
	_t_disparo -= dt
	_salto -= dt
	if _t_disparo <= 0.0 and dist < 28.0 and _ve_al_jugador():
		_t_disparo = datos.cadencia * _escala.cadencia
		modelo.retroceso = 1.0
		for i in 3:
			Peligro.circulo(juego, juego.jugador.global_position + juego.jugador.velocity * 0.45 * i * Vector3(1, 0, 1), 2.1, 1.05 + i * 0.35, datos.danio * _escala.danio, 0.8, Color("6aff5a"))
		juego.sonido.sonar(["fuego_1"], -10.0, 0.6)
	if _salto <= 0.0 and juego is Historia:
		_salto = 5.0
		for c: Array in juego.caidos:
			if c[1].distance_to(global_position) < 22.0 and juego.quedan() < 7:
				juego.caidos.erase(c)
				modelo.retroceso = 1.5
				Efectos.portal(juego.mundo, c[1], global_position, Color("6aff5a"), 0.8)
				var e := Enemigo.crear(juego, c[0], c[1] + Vector3.UP * 0.1, _escala)
				e.vida *= 0.6
				e.set_meta("revivido", true)
				juego.sonido.sonar(["especial"], -12.0, 0.5)
				break
	_t_lado -= dt
	if _t_lado <= 0.0:
		_t_lado = randf_range(1.5, 3.0)
		_lado = [-1.0, 0.0, 1.0].pick_random()
	var rumbo := frente.cross(Vector3.UP) * _lado * 0.6
	if dist > 17.0 or not _ve_al_jugador():
		rumbo = frente
	elif dist < 11.0:
		rumbo = -frente
	return _rodear(rumbo) * datos.velocidad


## Ciego: duerme hasta que oye algo y va derecho al ruido.
func oir(lugar: Vector3) -> void:
	if dormido:
		dormido = false
		modelo.position.y = 0.0
		juego.sonido.sonar(["zyrak"], -6.0, 0.45)
		if juego is Historia and randf() < 0.6:
			juego.radio("voz", MIEDO.pick_random())
	_oido = lugar
	_estado = CORRE
	_t_estado = 4.5


func _oyente(_dt: float, dist: float, frente: Vector3) -> Vector3:
	var d := (_oido - global_position) * Vector3(1, 0, 1)
	if _t_contacto > 1.0 and _t_contacto < 1.2:                      # mordió: suelta y vuelve a escuchar
		_t_contacto = 4.5
		_estado = CANSADO
		_t_estado = 2.0
	match _estado:
		CORRE:
			if dist < 2.6 and juego.jugador.velocity.length() > 1.0:        # pegado, lo siente igual
				return frente * datos.velocidad
			if d.length() < 1.2 or _t_estado <= 0.0:
				_estado = CANSADO
				_t_estado = 3.0
				return Vector3.ZERO
			_embestida = juego.rumbo_a(global_position, _oido)
			return _embestida * datos.velocidad
		CANSADO:                                            # escucha
			modelo.piezas.cabeza.rotation.y = sin(_t_estado * 5.0) * 0.8
			if _t_estado <= 0.0:
				_estado = BUSCA
	if _estado == BUSCA:
		var a := (_casa - global_position) * Vector3(1, 0, 1)
		if a.length() < 1.5:
			dormido = true
			modelo.position.y = -0.3
			return Vector3.ZERO
		return juego.rumbo_a(global_position, _casa) * 2.6
	return Vector3.ZERO
