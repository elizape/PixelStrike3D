class_name Jugador
extends CharacterBody3D
## El personaje que se maneja, en tercera persona. Sus números están en Ajustes.PERSONAJES.

var juego: Juego
var clave := "byte"
var datos: Dictionary = Ajustes.PERSONAJES.byte
var vida := 100.0
var vida_max := 100.0
var energia := Ajustes.ENERGIA_MAX - Ajustes.ENERGIA_OLEADA
var esquivando := 0.0
var espera_esquive := 0.0
var efectos := {}                      # power up -> segundos que quedan
var giro := 0.0                        # hacia dónde mira la cámara
var altura := -0.12
var bot := Callable()                  # los tests manejan al jugador con esto

var modelo: Modelo
var camara := Camera3D.new()
var _paso := 1.0
var desarmado := false                 # paseando: no dispara ni usa la especial
var nave: MeshInstance3D               # si está puesta, vuela en vez de caminar
var ventana := AABB()                  # por dónde puede volar
var linterna := SpotLight3D.new()
var montura: Montura                   # si está puesta, va montado
var _gancho: Array = []                # [desde, hasta, punto de la argolla, s que lleva, s que dura]
var _cable: MeshInstance3D
var _brazo := SpringArm3D.new()
static var lado_camara := _lado_guardado()       # 1 = sobre el hombro derecho, -1 = sobre el izquierdo
var _hombro := 0.75 * lado_camara      # corrimiento de la cámara a la derecha
var _enfriamiento := 0.0
var _t_corrida := 0.0
var _corrida: Array = []               # enemigos que faltan atravesar en la Estampida
var _combate := 0.0                    # s que sigue mirando al frente después de tirar
var _dir_esquive := Vector3.ZERO
var _temblor := 0.0
var _temblor_total := 1.0
var _fuerza := 0.0


func _init(quien := "byte", arma := "") -> void:
	clave = quien
	datos = Ajustes.con_arma(quien, arma)
	vida_max = datos.vida
	vida = vida_max
	modelo = Modelo.new(quien)
	modelo.poner_arma(arma)


func _ready() -> void:
	collision_layer = Bala.JUGADOR
	collision_mask = Bala.MUNDO
	var forma := CollisionShape3D.new()
	forma.shape = CapsuleShape3D.new()
	forma.shape.radius = 0.42
	forma.shape.height = 1.9
	forma.position.y = 0.95
	add_child(forma)
	add_child(modelo)
	_brazo.top_level = true
	_brazo.collision_mask = Bala.MUNDO
	_brazo.spring_length = Ajustes.CAMARA_DISTANCIA
	_brazo.shape = SphereShape3D.new()
	_brazo.shape.radius = 0.2
	_brazo.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	add_child(_brazo)
	_brazo.add_child(camara)
	camara.fov = Ajustes.CAMPO_VISUAL
	camara.current = true
	var relleno := DirectionalLight3D.new()      # para que los colores de los personajes no se pierdan
	relleno.light_cull_mask = Modelo.CAPA
	relleno.light_energy = 0.7
	relleno.light_color = Color("ffe9dc")
	relleno.rotation.x = -0.35
	camara.add_child(relleno)
	linterna.visible = false
	linterna.spot_range = 32.0
	linterna.spot_angle = 26.0
	linterna.light_energy = 5.0
	linterna.light_color = Color("fff2d0")
	linterna.position = Vector3(0.3, -0.1, -1.0)
	camara.add_child(linterna)
	_ubicar_camara(1.0)


## Corta lo que esté haciendo y queda parado. Devuelve false si va en nave, montado o colgado: ahí no se toca.
func firme() -> bool:
	if nave or montura or _gancho or vida <= 0.0:
		return false
	esquivando = 0.0
	_corrida = []
	velocity = Vector3.ZERO
	modelo.parar()
	return true


func _unhandled_input(evento: InputEvent) -> void:
	if evento is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		var s := Ajustes.SENSIBILIDAD * camara.fov / Ajustes.CAMPO_VISUAL
		giro -= evento.relative.x * s
		altura = clampf(altura - evento.relative.y * s, -1.1, 0.8)
		if nave:
			giro = clampf(giro, -0.8, 0.8)
			altura = clampf(altura, -0.5, 0.45)


var _cuadro := -9                       # el último en que se leyó el mando
var _sin_soltar := []                  # acciones que no cuentan hasta que se suelten


func _mando() -> Dictionary:
	if bot.is_valid():
		return bot.call()
	# Si el juego estuvo frenado (diálogo, escena, pausa), la tecla que lo reanudó no es una orden para el personaje
	var ahora := Engine.get_physics_frames()
	var vuelve := ahora - _cuadro > 2
	_cuadro = ahora
	if vuelve:
		_sin_soltar = ["disparar", "esquivar", "especial", "gancho"]
	else:
		_sin_soltar = _sin_soltar.filter(func(a): return Input.is_action_pressed(a))
	return {mover = Input.get_vector("izquierda", "derecha", "adelante", "atras"),
		disparar = Input.is_action_pressed("disparar") and "disparar" not in _sin_soltar, apuntar = Input.is_action_pressed("apuntar"),
		esquivar = Input.is_action_just_pressed("esquivar") and "esquivar" not in _sin_soltar,
		especial = Input.is_action_just_pressed("especial") and "especial" not in _sin_soltar,
		gancho = Input.is_action_just_pressed("gancho") and "gancho" not in _sin_soltar, despacio = Input.is_action_pressed("despacio")}


func _physics_process(dt: float) -> void:
	var m := _mando()
	_enfriamiento -= dt
	_combate -= dt
	espera_esquive = maxf(0.0, espera_esquive - dt)
	for clave: String in efectos.keys():
		efectos[clave] -= dt
		if efectos[clave] <= 0.0:
			efectos.erase(clave)
	if nave:
		_volar(m, dt)
		return
	if montura:
		_montar(m, dt)
		return
	if _gancho:
		_colgar(dt)
		return
	if m.get("gancho", false) and juego is Historia and juego.argolla():
		enganchar(juego.argolla())
		return
	var hacia := Vector3(m.mover.x, 0, m.mover.y).rotated(Vector3.UP, giro)
	if m.esquivar and espera_esquive <= 0.0:
		esquivando = Ajustes.ESQUIVE_DURACION
		espera_esquive = Ajustes.ESQUIVE_ESPERA
		_dir_esquive = hacia.normalized() if hacia.length() > 0.1 else Vector3.FORWARD.rotated(Vector3.UP, giro)
		juego.sonido.sonar(["esquive"], -10.0, 1.3)
		juego.sonido.persona(clave, "esfuerzo", -8.0)
	if not _corrida.is_empty():
		_correr_estampida(dt)
		_apuntar_camara(false, dt)
		return
	var plano: Vector3
	if esquivando > 0.0:
		esquivando -= dt
		plano = _dir_esquive * Ajustes.ESQUIVE_VELOCIDAD
		modelo.rotation.y = atan2(-_dir_esquive.x, -_dir_esquive.z)
		modelo.rodar(1.0 - esquivando / Ajustes.ESQUIVE_DURACION)
	else:
		modelo.eje.rotation.x = 0.0
		var tope: float = datos.velocidad * (Ajustes.FRENO_APUNTANDO if m.apuntar else 1.0) * (0.42 if m.get("despacio", false) else 1.0)
		plano = Vector3(velocity.x, 0, velocity.z).move_toward(hacia * tope, dt * 60.0)
		if m.especial and juego.usar():
			pass                                  # había algo para usar cerca
		elif desarmado:
			pass
		elif m.especial and energia >= Ajustes.ENERGIA_MAX:
			_especial()
		elif m.disparar and _enfriamiento <= 0.0:
			_disparar()
		if m.apuntar or _combate > 0.0:
			modelo.rotation.y = lerp_angle(modelo.rotation.y, giro, minf(1.0, dt * 22.0))
		elif hacia.length() > 0.1:
			modelo.rotation.y = lerp_angle(modelo.rotation.y, atan2(-hacia.x, -hacia.z), minf(1.0, dt * 12.0))
	velocity = Vector3(plano.x, velocity.y - 25.0 * dt, plano.z)
	move_and_slide()
	Juego.subir_escalon(self, hacia)
	modelo.inclinacion = lerpf(modelo.inclinacion, altura if m.apuntar or _combate > 0.0 else 0.0, minf(1.0, dt * 14.0))
	var anda := Vector2(velocity.x, velocity.z).length()
	modelo.animar(dt, anda, datos.velocidad)
	if is_on_floor() and esquivando <= 0.0:
		_paso = juego.sonido.paso(_paso, anda * dt, 2.2, "", null, -12.0 if anda > 4.0 else -20.0)
	_apuntar_camara(m.apuntar, dt)


## Pilotear: W y S suben y bajan, A y D van a los costados. Lo que se mueve es el espacio.
func subir_a_la_nave(donde: AABB) -> void:
	ventana = donde
	datos = datos.merged(Ajustes.CANON_NAVE, true)
	modelo.visible = false
	collision_mask = 0
	nave = MeshInstance3D.new()
	nave.mesh = Bestiario.nave_prestada()
	nave.position.y = 0.9
	nave.layers = 1 | Modelo.CAPA
	add_child(nave)
	giro = 0.0
	altura = 0.0


## Clava el gancho en la argolla y va volando hasta donde lleva.
func enganchar(a: Argolla) -> void:
	_gancho = [global_position, a.llegada, a.global_position, 0.0, clampf(global_position.distance_to(a.llegada) / 26.0, 0.45, 1.1)]
	_cable = MeshInstance3D.new()
	_cable.mesh = BoxMesh.new()
	_cable.mesh.size = Vector3(0.05, 0.05, 1)
	_cable.material_override = Efectos.luz(Color("ffcf4a"))
	juego.mundo.add_child(_cable)
	juego.sonido.sonar(["cosas/gancho"], -3.0)
	juego.sonido.en(a.global_position, ["cosas/engancha"], 0.0)
	juego.sonido.persona(clave, "esfuerzo", -8.0)


func _colgar(dt: float) -> void:
	_gancho[3] += dt
	esquivando = 0.1                           # en el aire no le pegan
	var k := minf(1.0, _gancho[3] / _gancho[4])
	var s := k * k * (3.0 - 2.0 * k)
	var de: Vector3 = _gancho[0]
	var a: Vector3 = _gancho[1]
	global_position = de.lerp(a, s) + Vector3.UP * sin(s * PI) * (1.2 + maxf(0.0, a.y - de.y) * 0.25)
	var d := a - de
	modelo.rotation.y = lerp_angle(modelo.rotation.y, atan2(-d.x, -d.z), minf(1.0, dt * 14.0))
	modelo.eje.rotation.x = -0.5 * sin(k * PI)
	modelo.animar(dt, 0.0, 1.0)
	var mano := global_position + Vector3.UP * 1.6
	var punta: Vector3 = _gancho[2]
	if mano.distance_to(punta) > 0.3 and absf(mano.direction_to(punta).y) < 0.995:
		_cable.look_at_from_position((mano + punta) / 2.0, punta)
		_cable.scale = Vector3(1, 1, mano.distance_to(punta))
	velocity = Vector3.ZERO
	if k >= 1.0:
		_gancho = []
		_cable.queue_free()
		modelo.eje.rotation.x = 0.0
		esquivando = 0.0
	_apuntar_camara(false, dt)


func subir_a(m: Montura) -> void:
	montura = m
	collision_mask = 0
	modelo.poner_postura("sentado", true)


func bajar() -> void:
	montura = null
	collision_mask = Bala.MUNDO
	modelo.poner_postura("")


func _montar(m: Dictionary, dt: float) -> void:
	montura.mover(m, dt)
	if m.especial and energia >= Ajustes.ENERGIA_MAX and clave != "ferox":
		_especial()
	elif m.disparar and _enfriamiento <= 0.0:
		_disparar()
	modelo.rotation.y = lerp_angle(modelo.rotation.y, montura.rotation.y, minf(1.0, dt * 10.0))
	modelo.animar(dt, 0.0, 1.0)
	_apuntar_camara(m.apuntar, dt)


func _volar(m: Dictionary, dt: float) -> void:
	if m.esquivar and espera_esquive <= 0.0:              # tonel
		esquivando = Ajustes.ESQUIVE_DURACION
		espera_esquive = Ajustes.ESQUIVE_ESPERA
		_dir_esquive = Vector3(signf(m.mover.x) if m.mover.x else 1.0, 0, 0)
		juego.sonido.sonar(["esquive"], -8.0, 1.0)
	var meta := Vector3(m.mover.x, -m.mover.y, 0) * 15.0
	if esquivando > 0.0:
		esquivando -= dt
		meta.x = _dir_esquive.x * 26.0
	velocity = velocity.move_toward(meta, dt * 90.0)
	global_position = (global_position + velocity * dt).clamp(ventana.position, ventana.end)
	nave.rotation = nave.rotation.lerp(Vector3(velocity.y * 0.025 + altura * 0.4, giro * 0.6 - velocity.x * 0.01, -velocity.x * 0.035), minf(1.0, dt * 9.0))
	if esquivando > 0.0:
		nave.rotation.z = -_dir_esquive.x * TAU * (1.0 - esquivando / Ajustes.ESQUIVE_DURACION)
	if m.especial and energia >= Ajustes.ENERGIA_MAX:
		_especial()
	elif m.disparar and _enfriamiento <= 0.0:
		_disparar()
	_apuntar_camara(m.apuntar, dt)


func _process(dt: float) -> void:
	_ubicar_camara(1.0 - exp(-38.0 * dt))
	if _temblor > 0.0:                    # sacude la cámara, no la interfaz
		_temblor -= dt
		var a := _fuerza * maxf(0.0, _temblor) / _temblor_total
		camara.h_offset = randf_range(-a, a)
		camara.v_offset = randf_range(-a, a)


func _ubicar_camara(cuanto: float) -> void:
	_brazo.rotation = Vector3(altura, giro, 0)
	var hombro := get_global_transform_interpolated().origin + Vector3(0, 1.85, 0) + Vector3.RIGHT.rotated(Vector3.UP, giro) * _hombro
	_brazo.global_position = _brazo.global_position.lerp(hombro, cuanto)


static func _lado_guardado() -> float:
	var archivo := ConfigFile.new()
	archivo.load(Sonido.RUTA)
	return -1.0 if archivo.get_value("camara", "izquierda", false) else 1.0


## Pasa la cámara al otro hombro y lo recuerda para la próxima vez.
static func cambiar_hombro() -> void:
	lado_camara = -lado_camara
	var archivo := ConfigFile.new()
	archivo.load(Sonido.RUTA)
	archivo.set_value("camara", "izquierda", lado_camara < 0.0)
	archivo.save(Sonido.RUTA)


func _apuntar_camara(apunta: bool, dt: float) -> void:
	var k := minf(1.0, dt * 12.0)
	var lejos := Ajustes.CAMARA_APUNTANDO if apunta else Ajustes.CAMARA_DISTANCIA
	_brazo.spring_length = lerpf(_brazo.spring_length, lejos + (6.0 if nave else 3.5 if montura else 0.0), k)
	_hombro = lerpf(_hombro, (0.95 if apunta else 0.75) * lado_camara, k)
	camara.fov = lerpf(camara.fov, Ajustes.CAMPO_APUNTANDO if apunta else Ajustes.CAMPO_VISUAL, k)


# ============================================================================
# Combate
# ============================================================================
## Punto del mundo que está justo debajo de la mira.
func punto_apuntado() -> Vector3:
	var frente := -camara.global_basis.z
	var desde := camara.global_position + frente * (_brazo.get_hit_length() + 0.6)
	var rayo := PhysicsRayQueryParameters3D.create(desde, desde + frente * 120.0, Bala.MUNDO | Bala.ENEMIGOS)
	var choque := get_world_3d().direct_space_state.intersect_ray(rayo)
	return choque.position if choque else desde + frente * 120.0


func _salida() -> Array:
	var pecho := global_position + Vector3(0, 1.3, 0)
	var rumbo := (punto_apuntado() - pecho).normalized()
	return [pecho, rumbo]


func _disparar() -> void:
	_enfriamiento = datos.cadencia * (0.4 if efectos.has("cadencia") else 1.0)
	_combate = 1.2
	var s := _salida()
	var costado: Vector3 = s[1].cross(Vector3.UP).normalized()
	for i in datos.perdigones:
		var a := deg_to_rad(datos.abanico)
		var rumbo: Vector3 = s[1].rotated(costado, randf_range(-a, a)).rotated(Vector3.UP, randf_range(-a, a))
		var b := Bala.crear(juego, s[0], rumbo * datos.bala[0], datos.danio * (2.0 if efectos.has("danio") else 1.0), true, datos.forma)
		b._vida = datos.bala[1]
	Efectos.fogonazo(juego.mundo, s[0] + s[1] * 0.9, Color("ffb52e"))
	modelo.retroceso = 1.0
	altura = minf(0.8, altura + 0.004)
	juego.sonido.disparo(datos.forma if not nave else "plasma", null, -11.0 if datos.forma == "fusil" else -6.0)
	juego.ruido(global_position, 26.0)


func _especial() -> void:
	energia = 0.0
	juego.sonido.persona(clave, "especial", -2.0)
	juego.sonido.sonar(["armas/esp_" + clave], -2.0)
	match clave:
		"byte": _tiro_strike()
		"jade": _pulso()
		"bellum": _muralla()
		"ferox": _estampida()
		"kratos": _espadazo()


## Kratos: un giro con la espada que golpea a todos los que están cerca y borra las balas.
func _espadazo() -> void:
	esquivando = maxf(esquivando, 0.4)
	for n in juego.mundo.get_children():
		if n is Bala and not n.del_jugador and n.global_position.distance_to(global_position) < Ajustes.ESPADAZO_RADIO:
			n.queue_free()
	for e: Node3D in juego.enemigos() + juego.blancos():
		if e.centro().distance_to(global_position + Vector3.UP) < Ajustes.ESPADAZO_RADIO:
			e.recibir_danio(Ajustes.ESPADAZO_DANIO)
			if e is Enemigo and is_instance_valid(e) and e.vivo:
				e.aturdir(1.2)
	for i in 14:
		var a := i * TAU / 14.0
		Efectos.estallar(juego.mundo, global_position + Vector3(sin(a) * 3.6, 1.0, cos(a) * 3.6), Color("ff7a1e"), 5, 3.0, 0.16, 0.5)
	Efectos.onda(juego.mundo, global_position + Vector3.UP * 0.8, Color("ff5a3c"), Ajustes.ESPADAZO_RADIO)
	modelo.retroceso = 1.5
	sacudir(16.0)


## Jade: borra las balas enemigas y aturde a los que están cerca.
func _pulso() -> void:
	for n in juego.mundo.get_children():
		if n is Bala and not n.del_jugador:
			n.queue_free()
	for e: Enemigo in juego.enemigos():
		if e.global_position.distance_to(global_position) < Ajustes.PULSO_RADIO:
			e.aturdir(Ajustes.PULSO_ATURDE)
	Efectos.onda(juego.mundo, global_position + Vector3.UP * 0.8, Color("8cff96"), Ajustes.PULSO_RADIO)
	sacudir(10.0)


## Bellum: una cúpula que frena balas y no deja entrar a nadie.
func _muralla() -> void:
	Muralla.crear(juego, global_position)
	sacudir(12.0)


## Ferox: atraviesa corriendo a los enemigos más cercanos, sin recibir daño.
func _estampida() -> void:
	var cerca := juego.enemigos().filter(func(e): return e.global_position.distance_to(global_position) < Ajustes.ESTAMPIDA_ALCANCE and e._ve_al_jugador())
	cerca.sort_custom(func(a, b): return a.global_position.distance_to(global_position) < b.global_position.distance_to(global_position))
	_corrida = cerca.slice(0, Ajustes.ESTAMPIDA_BLANCOS)
	if _corrida.is_empty():
		energia = Ajustes.ENERGIA_MAX          # no había a quién: no se gasta
		juego.hud.avisar("No hay enemigos cerca", Color("ff6a5a"))


func _correr_estampida(dt: float) -> void:
	esquivando = 0.25                          # invulnerable mientras corre
	while not _corrida.is_empty() and (not is_instance_valid(_corrida[0]) or not _corrida[0].vivo):
		_corrida.pop_front()
	if _corrida.is_empty():
		return
	var e: Enemigo = _corrida[0]
	var d := e.global_position - global_position
	d.y = 0.0
	_t_corrida += dt
	if d.length() < 1.6 or _t_corrida > 0.7:
		if d.length() < 3.0:
			e.recibir_danio(Ajustes.ESTAMPIDA_DANIO)
		_corrida.pop_front()
		_t_corrida = 0.0
		return
	velocity = d.normalized() * 34.0
	move_and_slide()
	modelo.rotation.y = atan2(-d.x, -d.z)
	modelo.animar(dt, 20.0, datos.velocidad)
	Efectos.estallar(juego.mundo, global_position + Vector3.UP, Color("50ffe0"), 3, 1.5, 0.16, 0.4)


func _tiro_strike() -> void:
	_combate = 1.2
	_enfriamiento = 0.4
	var s := _salida()
	Bala.crear(juego, s[0], s[1] * 45.0, Ajustes.DANIO_ESPECIAL, true, "strike")
	Efectos.fogonazo(juego.mundo, s[0] + s[1], Color("6af0ff"))
	modelo.retroceso = 1.5
	sacudir(14.0)


func recibir_danio(cantidad: float, desde: Vector3) -> void:
	if vida <= 0.0 or esquivando > 0.0 or efectos.has("defensa"):
		return
	var antes := vida
	vida = maxf(0.0, vida - cantidad)
	modelo.destello()
	sacudir(cantidad)
	juego.sonido.sonar(Sonido.varios("cosas/golpe", 3), -5.0, 0.85)
	juego.sonido.persona(clave, "dolor" if vida > 0.0 else "muerte", -3.0)
	juego.golpe_recibido(desde)
	if antes > Ajustes.VIDA_CRITICA and vida <= Ajustes.VIDA_CRITICA and vida > 0.0:
		juego.sonido.sonar(["latido"], 0.0)
	if vida <= 0.0 and juego.relevo():
		return
	if vida <= 0.0:
		Efectos.estallar(juego.mundo, global_position + Vector3.UP, datos.color, 40, 8.0, 0.18, 1.2)
		modelo.visible = false
		set_physics_process(false)
		collision_layer = 0
		juego.derrota()


func esquive_perfecto() -> void:
	energia = minf(Ajustes.ENERGIA_MAX, energia + Ajustes.ENERGIA_ESQUIVE)
	juego.hud.avisar("¡Esquive perfecto!", Color("82f0ff"))


func sacudir(danio: float) -> void:
	_fuerza = clampf(danio * 0.012, 0.05, 0.22)
	_temblor_total = minf(0.45, 0.15 + 0.01 * danio)
	_temblor = _temblor_total
