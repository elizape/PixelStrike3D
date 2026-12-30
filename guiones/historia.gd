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
var _escena: Escena                    # el decorado que se está usando
var _saltando := false
var actores := {}                      # quién habla -> su nodo en el mapa, para enfocarlo
var _toma: Array = []                  # [desde, mira] de la línea que se está diciendo
var _t_toma := 0.0
var _con_toma := false


func _crear_hud() -> Hud:
	return HudHistoria.new()


func _ready() -> void:
	_camara_cine.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	_camara_cine.fov = 55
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
	estado = DIALOGO
	get_tree().paused = true
	_empezar_linea()
	await dialogo_cerrado
	_soltar_toma()
	estado = antes
	if antes == JUGANDO:
		get_tree().paused = false


## El jugador se da vuelta hacia alguien antes de hablarle, y ese alguien hacia el jugador.
func mirarse(otro: Node3D) -> void:
	var d := otro.global_position - jugador.global_position
	jugador.modelo.rotation.y = atan2(-d.x, -d.z)
	jugador.modelo.reset_physics_interpolation()
	_modelo_de(otro).rotation.y = atan2(d.x, d.z)
	_modelo_de(otro).reset_physics_interpolation()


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
	actores[quien.tipo] = quien
	mirarse(quien)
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


## Un plano de cinemática. Claves: `escena` donde pasa; `camara` = [desde, mira, hasta, mira], o `cortes` =
## [[segundo, desde, mira, hasta, mira]…]; `texto`; `titulo`, `subtitulo`; `segundos`; `dialogo`; `sonido`.
func mostrar(p: Dictionary) -> void:
	if _saltando:
		return
	estado = CINE
	get_tree().paused = true
	plano = p
	hud.empezar_plano()
	if p.has("sonido"):
		sonido.sonar([p.sonido], -6.0)
	if p.has("escena"):
		_camara_cine.environment = p.escena.entorno
	_camara_cine.current = true
	_ubicar_cine()
	if p.has("dialogo"):
		await hablar(p.dialogo)
	else:
		await plano_cerrado


## Arma el decorado de los próximos planos y saca el anterior. Mientras tanto la pantalla queda en negro.
func cambiar_escena(nueva: Escena) -> Escena:
	estado = CINE
	get_tree().paused = true
	plano = {segundos = 99.0}
	hud.empezar_plano()
	hud.queue_redraw()
	await get_tree().process_frame
	await get_tree().process_frame
	if _escena:
		_escena.queue_free()
	_escena = nueva
	_escena.juego = self
	add_child(_escena)
	await get_tree().process_frame
	return _escena


func terminar_cine() -> void:
	plano = {}
	if _escena:
		_escena.queue_free()
		_escena = null
	_camara_cine.environment = null
	_saltando = false
	jugador.camara.current = true
	continuar()


func _ubicar_cine() -> void:
	var dura: float = plano.get("segundos", 6.0)
	var cortes: Array = plano.get("cortes", [[0.0] + plano.camara] if plano.has("camara") else [])
	for i in range(cortes.size() - 1, -1, -1):
		var c: Array = cortes[i]
		if hud.t_plano >= c[0] or i == 0:
			var fin: float = cortes[i + 1][0] if i + 1 < cortes.size() else dura
			var k := smoothstep(0.0, 1.0, clampf((hud.t_plano - c[0]) / (fin - c[0]), 0.0, 1.0))
			var sitio: Vector3 = plano.escena.global_position if plano.has("escena") else Vector3.ZERO
			_camara_cine.look_at_from_position(sitio + c[1].lerp(c[3], k), sitio + c[2].lerp(c[4], k))
			return


# ----------------------------------------------------------------------------
# La cámara de los diálogos: enfoca al que habla
# ----------------------------------------------------------------------------
func _empezar_linea() -> void:
	hud.empezar_linea()
	var quien: String = lineas[0][0]
	_t_toma = 0.0
	if plano.has("escena"):
		var e: Escena = plano.escena
		e.habla(quien)
		_toma = e.tomas.get(quien, e.tomas.get("", []))
		if _toma:
			_toma = [e.global_position + _toma[0], e.global_position + _toma[1]]
	elif plano.is_empty():
		var quienes := {byte = jugador}
		quienes.merge(actores)
		for q: String in quienes:
			if is_instance_valid(quienes[q]):
				_modelo_de(quienes[q]).habla = q == quien
		_toma = _enfocar(quienes[quien] if is_instance_valid(quienes.get(quien)) else jugador, quien in quienes)
	if _toma:
		_con_toma = true
		_camara_cine.current = true


func _modelo_de(nodo: Node3D) -> Modelo:
	return nodo if nodo is Modelo else nodo.modelo


## Primer plano de frente si es quien habla; más abierto si solo escucha la radio.
func _enfocar(nodo: Node3D, cerca: bool) -> Array:
	var m := _modelo_de(nodo)
	var tam := m.scale.y
	var cara := nodo.global_position + Vector3.UP * (2.0 if m.tipo == "vorr" else 1.75) * tam        # Vorr lleva gorra
	var frente := -m.global_basis.z.normalized()
	var costado := frente.cross(Vector3.UP)
	for prueba: Array in [[0.75, 1.0], [-0.75, 1.0], [0.1, 1.0], [1.6, 0.8]]:            # la primera que no choque con una pared
		var rumbo: Vector3 = (frente * prueba[1] + costado * prueba[0]).normalized()
		var desde := cara + rumbo * (2.9 if cerca else 4.2) * tam + Vector3.UP * (0.1 if cerca else 0.7)
		var choque := get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(cara, desde + rumbo * 0.3, Bala.MUNDO))
		if choque.is_empty():
			return [desde, cara + Vector3.DOWN * (0.5 if cerca else 0.8) * tam]
	return [cara + frente * 1.6 * tam, cara]


func _soltar_toma() -> void:
	if not _con_toma:
		return
	_con_toma = false
	_toma = []
	for q in [jugador] + actores.values():
		if is_instance_valid(q):
			var m := _modelo_de(q)
			m.habla = false
			if m.postura == "":
				m.poner_postura("")
	if plano.is_empty():
		jugador.camara.current = true


func _process(dt: float) -> void:
	if _con_toma and _toma:                               # se acerca de a poco mientras habla
		_t_toma += dt
		_camara_cine.look_at_from_position(_toma[0].lerp(_toma[1], minf(0.12, _t_toma * 0.015)), _toma[1])
		if plano.is_empty():                              # el mapa está en pausa: a los que hablan los mueve esto
			for q in [jugador] + actores.values():
				if is_instance_valid(q):
					_modelo_de(q).animar(dt, 0.0, 6.0)
	if not plano.is_empty():
		var dura: float = plano.get("segundos", 6.0)
		if estado == CINE:
			_ubicar_cine()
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
					_empezar_linea()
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
