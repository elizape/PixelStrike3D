class_name Juego
extends Node3D
## Lo común a los modos: el mundo, el jugador, la pausa, las tropas y el puntaje.
## Cada modo hereda de acá: arcade.gd e historia.gd.

signal pidio_salir
signal pidio_reintentar

enum {JUGANDO, PAUSA, DERROTA, VICTORIA, DIALOGO, CINE, HACKEO, IMPULSO}

var estado := JUGANDO
var mundo := Node3D.new()              # todo lo que se borra al reiniciar
var jugador: Jugador
var personaje := "byte"
var hud: Hud
var sonido := Sonido.new()
var musica := "musica_ciudad"
var fondo := -6.0                      # más abajo de esto, se cayó del mapa
var armas := {}                        # quién -> arma de la tienda que lleva; el que no está usa la suya
var guardar := true                    # los tests no tocan lo guardado

var xp := 0
var bajas := 0
var racha := 0
var en_portal := 0                     # tropas que están por salir de un portal
var escala := Ajustes.escala(1)
var _partida := 0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	if guardar:
		armas = Historia.tienda().equipadas
	Ajustes.registrar_teclas()
	add_child(_escenario())
	sonido.musica_inicial = musica
	add_child(sonido)
	mundo.process_mode = Node.PROCESS_MODE_PAUSABLE
	add_child(mundo)
	var capa := CanvasLayer.new()
	add_child(capa)
	hud = _crear_hud()
	hud.juego = self
	capa.add_child(hud)
	_nueva_partida()
	continuar()


## Qué mapa usa. Lo define cada modo.
func _escenario() -> Node3D:
	return Node3D.new()


func _crear_hud() -> Hud:
	return Hud.new()


func _nueva_partida() -> void:
	for n in mundo.get_children():
		mundo.remove_child(n)
		n.queue_free()
	_partida += 1
	xp = 0
	bajas = 0
	racha = 0
	en_portal = 0
	poner_jugador(personaje, Vector3(0, 0.05, 0), 0.0)


func poner_jugador(quien: String, lugar: Vector3, giro: float) -> void:
	jugador = Jugador.new(quien, armas.get(quien, ""))
	jugador.juego = self
	jugador.position = lugar
	jugador.giro = giro
	jugador.modelo.rotation.y = giro
	mundo.add_child(jugador)


# ============================================================================
# Estados
# ============================================================================
func continuar() -> void:
	estado = JUGANDO
	get_tree().paused = false
	_capturar(true)


func pausar() -> void:
	estado = PAUSA
	get_tree().paused = true
	_capturar(false)


func reintentar() -> void:
	_nueva_partida()
	continuar()


## La música se pone más pesada cuando hay enemigos despiertos cerca.
func _process(_dt: float) -> void:
	if Engine.get_process_frames() % 20 == 0:
		sonido.pelea = estado in [JUGANDO, DIALOGO, PAUSA] and hay_pelea()


func hay_pelea() -> bool:
	return enemigos().any(func(e): return not e.dormido and e.global_position.distance_to(jugador.global_position) < 45.0)


func derrota() -> void:
	estado = DERROTA
	hud.t_estado = 0.0
	_capturar(false)
	sonido.sonar(["derrota"], -4.0)


func salir() -> void:
	get_tree().paused = false
	_capturar(false)
	pidio_salir.emit()


func _capturar(si: bool) -> void:
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED if si else Input.MOUSE_MODE_VISIBLE


func _notification(que: int) -> void:
	if que == NOTIFICATION_APPLICATION_FOCUS_OUT and estado == JUGANDO and jugador and not jugador.bot.is_valid():
		pausar()


static func es_entrar(evento: InputEvent) -> bool:
	return evento.is_action_pressed("ui_accept") or (evento is InputEventMouseButton and evento.pressed and evento.button_index == MOUSE_BUTTON_LEFT)


func _input(evento: InputEvent) -> void:
	var vista := get_viewport()              # salir al menú saca este nodo del árbol
	if _entrada(evento):
		vista.set_input_as_handled()


## Devuelve true si la tecla ya se usó.
func _entrada(evento: InputEvent) -> bool:
	match estado:
		JUGANDO:
			if evento.is_action_pressed("pausa"):
				pausar()
				return true
			if evento.is_action_pressed("hombro"):
				Jugador.cambiar_hombro()
				return true
		PAUSA:
			if hud.volumen_con(evento):
				return true
			if es_entrar(evento) or evento.is_action_pressed("pausa"):
				continuar()
				return true
			if evento.is_action_pressed("reiniciar"):
				reintentar()
				return true
			if evento.is_action_pressed("salir"):
				salir()
				return true
		DERROTA, VICTORIA:
			if hud.t_estado > 0.8:
				if evento.is_action_pressed("salir") or (estado == VICTORIA and es_entrar(evento)):
					salir()
					return true
				if es_entrar(evento) or evento.is_action_pressed("reiniciar"):
					reintentar()
					return true
	return false


# ============================================================================
# Tropas
# ============================================================================
func enemigos() -> Array:
	return get_tree().get_nodes_in_group("enemigos").filter(func(e): return e.vivo and not e.is_queued_for_deletion())


## Cosas a las que se les puede tirar: balizas, celdas, huevos.
func blancos() -> Array:
	return get_tree().get_nodes_in_group("blancos").filter(func(b): return b.vivo and not b.is_queued_for_deletion())


## Hacia dónde caminar para llegar a un lugar. Solo la historia tiene mapa de caminos: en el arcade da cero.
func rumbo_a(_desde: Vector3, _destino: Vector3) -> Vector3:
	return Vector3.ZERO


func quedan() -> int:
	return en_portal + enemigos().size()


## Abre un portal y, cuando termina de abrirse, sale la tropa.
func lanzar(tipo: String, lugar: Vector3, powerup := "") -> void:
	sonido.en(lugar, ["cosas/portal"], -4.0)
	Efectos.portal(mundo, lugar, jugador.global_position, Color("35e8e8"), 0.9)
	en_portal += 1
	var de_esta := _partida
	get_tree().create_timer(0.9, false, true).timeout.connect(func():
		if de_esta != _partida:                 # se reinició mientras se abría
			return
		en_portal -= 1
		var e := Enemigo.crear(self, tipo, lugar, escala)
		e.powerup = powerup)


func enemigo_muerto(e: Enemigo) -> void:
	bajas += 1
	racha += 1
	sumar_xp(roundi(e.datos.xp * escala.xp), "")
	if Ajustes.XP_RACHA.has(racha):
		sumar_xp(Ajustes.XP_RACHA[racha], "¡Racha de %d!" % racha)
	jugador.energia = minf(Ajustes.ENERGIA_MAX, jugador.energia + _energia_por_baja())
	if e.powerup:
		Item.crear(self, e.powerup, e.global_position)


func enemigo_perdido(e: Enemigo) -> void:
	e.queue_free()


func _energia_por_baja() -> float:
	return 8.0


func hay_muralla(punto: Vector3) -> bool:
	return get_tree().get_nodes_in_group("murallas").any(func(m): return m.cubre(punto))


## Daño a todo lo que está cerca: barriles y ataques de área.
func explotar(lugar: Vector3, radio: float, danio: float, al_jugador: float) -> void:
	Efectos.estallar(mundo, lugar, Color("ff8a2a"), 40, 9.0, 0.24, 0.9)
	Efectos.estallar(mundo, lugar, Color("ffe08a"), 16, 6.0, 0.18, 0.6)
	Efectos.fogonazo(mundo, lugar, Color("ff8a2a"))
	sonido.en(lugar, ["explosion"], 3.0)
	for e: Enemigo in enemigos():
		if e.centro().distance_to(lugar) < radio:
			e.recibir_danio(danio)
	for b: Node3D in blancos():
		if b.centro().distance_to(lugar) < radio:
			b.recibir_danio(danio)
	if jugador.global_position.distance_to(lugar) < radio:
		jugador.recibir_danio(al_jugador, lugar)
		jugador.sacudir(18.0)


## Cuando el que se maneja cae: devuelve true si otro tomó su lugar. Lo define la historia.
func relevo() -> bool:
	return false


## La tecla E: devuelve true si había algo para usar. Lo define la historia.
func usar() -> bool:
	return false


## Algo sonó en ese lugar. Solo le importa a los Oyentes (ver historia.gd).
func ruido(_lugar: Vector3, _radio: float) -> void:
	pass


# ============================================================================
# Puntaje
# ============================================================================
func sumar_xp(cuanto: int, motivo: String) -> void:
	xp = maxi(0, xp + cuanto)
	hud.avisar(("+%d XP  %s" if cuanto > 0 else "%d XP  %s") % [cuanto, motivo], Color("ffd93b") if cuanto > 0 else Color("ff6a5a"))


func golpe_recibido(desde: Vector3) -> void:
	racha = 0
	hud.golpe(desde)
	sumar_xp(-Ajustes.XP_DISPARO_RECIBIDO, "")


## Sube solo los desniveles bajos (cordones, bordes de rampas). Se llama después de move_and_slide.
static func subir_escalon(cuerpo: CharacterBody3D, rumbo: Vector3) -> void:
	if rumbo.length() < 0.5 or not cuerpo.is_on_wall() or not cuerpo.is_on_floor():
		return
	var d := (rumbo * Vector3(1, 0, 1)).normalized()
	var adelante := cuerpo.global_position + d * 0.75
	var rayo := PhysicsRayQueryParameters3D.create(adelante + Vector3.UP * 0.6, adelante + Vector3.DOWN * 0.1, Bala.MUNDO)
	var choque := cuerpo.get_world_3d().direct_space_state.intersect_ray(rayo)
	if choque.is_empty() or choque.normal.y < 0.6:
		return
	var alto: float = choque.position.y - cuerpo.global_position.y
	if alto < 0.03 or cuerpo.test_move(cuerpo.global_transform.translated(Vector3.UP * (alto + 0.08)), d * 0.3):
		return
	cuerpo.global_position += Vector3.UP * (alto + 0.05) + d * 0.15
