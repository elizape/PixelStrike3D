class_name Historia
extends Juego
## Base de los capítulos: diálogos, cinemáticas, objetivos, puntos de control y cosas para usar.
##
## Cada capítulo es una clase que define `mapa`, `tramos` e `inicios`. Un tramo es una función que va
## contando lo que pasa con `await`, igual que los generadores del juego 2D. Al morir se vuelve al
## comienzo del tramo.

signal cuadro                          # cada paso de física, solo mientras se juega
signal dialogo_cerrado
signal plano_cerrado

const RUTA := "user://historia.cfg"

var numero := 1
var nombre := ""
var tramos: Array[Callable] = []
var inicios: Array = []                # [lugar, giro] de cada tramo
var tramo := 0                         # por dónde se empieza
var con_intro := true

var objetivo := ""
var marca = null                       # Vector3 al que apunta el rombo, o null
var jefe: Enemigo
var reloj := 0.0
var cristales := 0
var chapas := 0
var muertes := 0
var hechos := {}
var lineas: Array = []                 # diálogo en curso
var plano: Dictionary = {}             # cinemática en curso
var _camara_cine := Camera3D.new()
var _saltando := false


func _crear_hud() -> Hud:
	return HudHistoria.new()


func _ready() -> void:
	add_child(_camara_cine)
	super()
	_contar.call_deferred()


func _nueva_partida() -> void:
	super()
	jugador.queue_free()
	mundo.remove_child(jugador)
	poner_jugador(personaje, inicios[tramo][0], inicios[tramo][1])


func _contar() -> void:
	if tramo == 0 and con_intro:
		await _intro()
	for i in range(tramo, tramos.size()):
		tramo = i
		_guardar(numero, i)
		if i > 0:
			hud.avisar("Punto de control", Color("82f0ff"))
		await tramos[i].call()
	await _cierre()
	_guardar(numero + 1, 0)
	estado = VICTORIA
	hud.t_estado = 0.0
	objetivo = ""
	marca = null
	_capturar(false)
	sonido.sonar(["victoria"], -4.0)


func _intro() -> void:
	pass


func _cierre() -> void:
	pass


## Al reintentar se arma todo de nuevo: lo hace quien creó el capítulo.
func reintentar() -> void:
	get_tree().paused = false
	pidio_reintentar.emit()


func _guardar(cap: int, en_tramo: int) -> void:
	if not guardar:
		return
	var archivo := ConfigFile.new()
	archivo.load(RUTA)
	archivo.set_value("historia", "capitulo", cap)
	archivo.set_value("historia", "tramo", en_tramo)
	archivo.save(RUTA)


static func guardado() -> Dictionary:
	var archivo := ConfigFile.new()
	archivo.load(RUTA)
	return {capitulo = archivo.get_value("historia", "capitulo", 1), tramo = archivo.get_value("historia", "tramo", 0)}


func _physics_process(dt: float) -> void:
	if estado == JUGANDO:
		reloj += dt
		if jugador.global_position.y < fondo:
			jugador.global_position = inicios[tramo][0]
			jugador.recibir_danio(10.0, jugador.global_position)
		cuadro.emit()


# ============================================================================
# Piezas del guion
# ============================================================================
func esperar(segundos: float) -> void:
	var fin := reloj + segundos
	while reloj < fin:
		await cuadro


func hasta(condicion: Callable) -> void:
	while not condicion.call():
		await cuadro


## Espera a que el jugador llegue a un lugar. Mientras tanto lo marca en pantalla.
func llegar(lugar: Vector3, radio := 5.0, texto := "") -> void:
	if texto:
		objetivo = texto
	marca = lugar
	await hasta(func(): return jugador.global_position.distance_to(lugar) < radio)
	marca = null


## Conversación que frena la acción. `dichas`: pares [quién, texto].
func hablar(dichas: Array) -> void:
	if _saltando or dichas.is_empty():
		return
	var antes := estado
	lineas = dichas.duplicate()
	hud.empezar_linea()
	estado = DIALOGO
	get_tree().paused = true
	await dialogo_cerrado
	estado = antes
	if antes == JUGANDO:
		get_tree().paused = false


## Mensaje corto por radio, sin frenar la acción.
func radio(quien: String, texto: String) -> void:
	hud.radio(quien, texto)


## Tropas que salen de portales, de a una, desde los lugares que se le pasan.
func oleada(tipos: Array, lugares: Array, cada := 1.6, a_la_vez := 4) -> void:
	for tipo: String in tipos:
		await hasta(func(): return quedan() < a_la_vez)
		var lejos := lugares.filter(func(p): return p.distance_to(jugador.global_position) > 7.0)
		lanzar(tipo, (lejos if lejos else lugares).pick_random())
		await esperar(cada)
	await hasta(func(): return quedan() == 0)


## Tropas que ya están en el mapa y esperan a ver al jugador.
func apostar(tropas: Array) -> void:
	for t in tropas:
		var e := Enemigo.crear(self, t[0], t[1], escala)
		e.dormido = true


func pelear(quien: Jefe, presentacion: Array) -> void:
	jefe = quien
	quien.quieto = true
	await esperar(0.6)
	await hablar(presentacion)
	quien.quieto = false
	sonido.poner_musica("musica_jefe")
	await hasta(func(): return not is_instance_valid(jefe) or not jefe.vivo)
	jefe = null
	for e: Enemigo in enemigos():
		e.recibir_danio(9999.0)
	for n in mundo.get_children():
		if n is Bala:
			n.queue_free()
	sonido.poner_musica(musica)
	await esperar(1.5)


## Un plano de cinemática. Claves: `imagen` o `camara` = [desde, mira, hasta, mira]; `texto`; `titulo`,
## `subtitulo`; `segundos`; `dialogo`; `sonido`.
func mostrar(p: Dictionary) -> void:
	if _saltando:
		return
	estado = CINE
	get_tree().paused = true
	plano = p
	hud.empezar_plano()
	if p.has("sonido"):
		sonido.sonar([p.sonido], -6.0)
	if p.has("camara"):
		_camara_cine.current = true
		_ubicar_cine(0.0)
	if p.has("dialogo"):
		await hablar(p.dialogo)
	else:
		await plano_cerrado


func terminar_cine() -> void:
	plano = {}
	_saltando = false
	jugador.camara.current = true
	continuar()


func _ubicar_cine(k: float) -> void:
	var c: Array = plano.camara
	k = smoothstep(0.0, 1.0, k)
	_camara_cine.look_at_from_position(c[0].lerp(c[2], k), c[1].lerp(c[3], k))


func _process(_dt: float) -> void:
	if not plano.is_empty():
		var dura: float = plano.get("segundos", 6.0)
		if plano.has("camara"):
			_ubicar_cine(clampf(hud.t_plano / dura, 0.0, 1.0))
		if estado == CINE and hud.t_plano > dura + plano.get("texto", "").length() / 40.0:
			plano_cerrado.emit()


func _entrada(evento: InputEvent) -> bool:
	if estado == DIALOGO:
		if evento.is_action_pressed("pausa"):
			if not plano.is_empty():
				_saltando = true
			_cerrar_dialogo()
			return true
		if es_entrar(evento) or evento.is_action_pressed("especial"):
			if not hud.linea_completa():
				hud.completar_linea()
			else:
				lineas.pop_front()
				if lineas.is_empty():
					_cerrar_dialogo()
				else:
					hud.empezar_linea()
			return true
		return false
	if estado == CINE:
		if evento.is_action_pressed("pausa"):
			_saltando = true
			plano_cerrado.emit()
			return true
		if es_entrar(evento) and hud.t_plano > 0.4:
			plano_cerrado.emit()
			return true
		return false
	return super(evento)


func _cerrar_dialogo() -> void:
	lineas = []
	dialogo_cerrado.emit()


# ============================================================================
# Cosas para usar
# ============================================================================
func usable() -> Interactivo:
	var cerca: Interactivo = null
	for i: Interactivo in get_tree().get_nodes_in_group("usables"):
		var d := i.global_position.distance_to(jugador.global_position)
		if i.activo and d < i.radio and (cerca == null or d < cerca.global_position.distance_to(jugador.global_position)):
			cerca = i
	return cerca


func usar() -> bool:
	var i := usable()
	if i:
		sonido.sonar(["clic"], -6.0)
		i.usar()
	return i != null


func derrota() -> void:
	muertes += 1
	super()
