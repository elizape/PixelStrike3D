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
signal hackeo_listo
signal impulso_listo(freno: bool)
signal pidio_seguir                    # al capítulo que viene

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
var cristales := 0                     # los de este capítulo que ya se cobraron
var chapas := 0
var muertes := 0
var hechos := {}
var lineas: Array = []                 # diálogo en curso
var plano: Dictionary = {}             # cinemática en curso
var _camara_cine := Camera3D.new()
var aliados: Array = []                # los que acompañan
var con_escala := 1                    # dificultad del capítulo, como el número de oleada
var hay_chapas := false
var sospecha := 0.0                    # de 0 a 1: cuánto lo vieron los vigías
var equipo: Array = []                 # con quiénes se puede alternar con TAB
var reserva := {}                      # quién -> [vida, energía] del que no se maneja
var hackeo: Hackeo                     # el minijuego en curso
var a_oscuras := false
var guardias: Array = []               # vigías que siguen de un sigilo al otro
var caidos: Array = []                 # [tipo, lugar] de los últimos que cayeron: el brujo los levanta
var ordenes: Array = []                # lo que se puede pedir con F: {lugar, quien, texto, hacer, radio, queda}
var gancho_pedido: Argolla             # la que espera el guion
var con_ruido := false                 # si importa cuánto ruido se hace
var volumen := 0.0                     # radio del ruido de este momento, para el medidor
var impulso_ahora: Array = []          # [quién, qué está por hacer, s que quedan, s en total]
var marea := {}                        # la lava que sube: {nodo, vel, tope}
var piedras := false                   # con F, Ferox tira una piedra
var apoyo = null                       # Vector3: adonde se vuelve si uno se cae después de trepar
var _t_piedra := 0.0
var _t_ruido := 0.0
var _firmes: Array = []                # los últimos lugares firmes por donde pasó
var _t_firme := 0.0
var _t_caida := -99.0
var _t_quema := 0.0
var empezo := 0                         # tramo por el que se entró
var _region: NavigationRegion3D
var _escena: Escena                    # el decorado que se está usando
var _saltando := false
var actores := {}                      # quién habla -> su nodo en el mapa, para enfocarlo
var nuevos: Array = []                 # a quiénes se desbloqueó al terminar el capítulo
var _toma: Array = []                  # [desde, mira] de la línea que se está diciendo
var _t_toma := 0.0
var _con_toma := false


var banda: Dictionary:
	get: return Sonido.BANDAS[numero]


## El último de la lista vale para los tramos que siguen.
func _de_banda(que: String, i: int) -> String:
	var lista: Array = banda[que]
	return lista[mini(i, lista.size() - 1)]


func hay_pelea() -> bool:
	if is_instance_valid(jefe):
		return jefe.tipo != "malgar" or jefe.fase > 1
	return super()


func _crear_hud() -> Hud:
	return HudHistoria.new()


func _ready() -> void:
	Retratos.apodos = {}
	_camara_cine.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	_camara_cine.fov = 55
	add_child(_camara_cine)
	escala = Ajustes.escala(con_escala)
	sonido.alias = banda.get("alias", {})
	for cuantos: int in _cobrados().values():
		cristales += cuantos
	musica = _de_banda("tramos", tramo) if tramo or not con_intro else banda.intro
	super()
	_hornear()
	_contar.call_deferred()


func _nueva_partida() -> void:
	aliados.clear()
	super()
	jugador.queue_free()
	mundo.remove_child(jugador)
	poner_jugador(personaje, inicios[tramo][0], inicios[tramo][1])


## Calcula por dónde se puede caminar, para que tropas y compañeros encuentren el camino.
func _hornear() -> void:
	var malla := NavigationMesh.new()
	malla.geometry_parsed_geometry_type = NavigationMesh.PARSED_GEOMETRY_STATIC_COLLIDERS
	malla.geometry_collision_mask = 1
	malla.agent_radius = 0.5
	malla.agent_height = 1.75
	malla.cell_height = 0.125
	malla.agent_max_climb = 0.25
	NavigationServer3D.map_set_cell_height(get_world_3d().navigation_map, 0.125)
	malla.agent_max_slope = 46.0
	var fuente := NavigationMeshSourceGeometryData3D.new()
	NavigationServer3D.parse_source_geometry_data(malla, fuente, get_child(1))
	NavigationServer3D.bake_from_source_geometry_data(malla, fuente)
	_region = NavigationRegion3D.new()
	_region.navigation_mesh = malla
	add_child(_region)
	get_child(1).listo()


func camino(desde: Vector3, destino: Vector3) -> PackedVector3Array:
	return NavigationServer3D.map_get_path(get_world_3d().navigation_map, desde, destino, true)


func rumbo_a(desde: Vector3, destino: Vector3) -> Vector3:
	for p in camino(desde, destino):
		var d := (p - desde) * Vector3(1, 0, 1)
		if d.length() > 0.5:
			return d.normalized()
	return ((destino - desde) * Vector3(1, 0, 1)).normalized()


func _contar() -> void:
	empezo = tramo
	sonido.suelo = banda.get("suelo", "paso")
	sonido.poner_ambiente(_de_banda("ambiente", tramo))
	if tramo == 0 and con_intro:
		await _intro()
	for i in range(tramo, tramos.size()):
		tramo = i
		_guardar(numero, i)
		musica = _de_banda("tramos", i)
		sonido.poner_musica(musica)
		sonido.poner_ambiente(_de_banda("ambiente", i))
		if i > 0:
			sonido.sonar(["cosas/control"], -8.0)
			hud.avisar("Punto de control", Color("82f0ff"))
		await tramos[i].call()
	await _cierre()
	var antes: int = guardado().maximo
	_guardar(numero + 1, 0)
	if guardar:
		nuevos = Ajustes.DESBLOQUEO.keys().filter(func(q): return Ajustes.DESBLOQUEO[q] > antes and Ajustes.DESBLOQUEO[q] <= numero + 1)
	jugador.firme()
	estado = VICTORIA
	get_tree().paused = true                               # atrás del cartel no sigue nada
	if nuevos:
		sonido.sonar(["cosas/desbloqueo"], -3.0)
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
	var g := guardado()                                   # rejugar un capítulo no hace perder lo avanzado
	archivo.set_value("historia", "maximo", maxi(cap, g.maximo))
	archivo.set_value("historia", "tramo_maximo", en_tramo if cap > g.maximo else maxi(en_tramo, g.tramo_maximo) if cap == g.maximo else g.tramo_maximo)
	archivo.save(RUTA)


static func guardado() -> Dictionary:
	var archivo := ConfigFile.new()
	archivo.load(RUTA)
	var cap: int = archivo.get_value("historia", "capitulo", 1)
	var hay := cap <= Principal.CAPITULOS                 # si terminó el último, queda guardado para la versión que viene
	var maximo: int = archivo.get_value("historia", "maximo", cap)
	var de_antes: int = archivo.get_value("historia", "tramo", 0) if cap == maximo else 0      # lo guardado antes de que existiera tramo_maximo
	return {maximo = maximo, tramo_maximo = archivo.get_value("historia", "tramo_maximo", de_antes), capitulo = cap if hay else Principal.CAPITULOS,
		tramo = archivo.get_value("historia", "tramo", 0) if hay else 0}


## Cuánto se jugó de la historia, de 0 a 100: los tramos terminados sobre el total.
static func porcentaje() -> int:
	var g := guardado()
	var hechos_ya := 0
	var total := 0
	for i in Principal.CAPITULOS:
		var n: int = Principal.TRAMOS[i]
		total += n
		hechos_ya += n if i + 1 < g.maximo else mini(g.tramo_maximo, n) if i + 1 == g.maximo else 0
	return hechos_ya * 100 / total


## Billetera y armas de la tienda: {cristales, compradas, equipadas = {quién: arma}, cobrados = {"capítulo:cuál": cuántos}}.
static func tienda() -> Dictionary:
	var archivo := ConfigFile.new()
	archivo.load(RUTA)
	var de_antes := {}                                    # la primera tienda guardaba una sola arma para todos
	if archivo.get_value("tienda", "equipada", ""):
		for q: String in Ajustes.PERSONAJES:
			de_antes[q] = archivo.get_value("tienda", "equipada")
	return {cristales = archivo.get_value("tienda", "cristales", 0), compradas = archivo.get_value("tienda", "compradas", []),
		equipadas = archivo.get_value("tienda", "equipadas", de_antes), cobrados = archivo.get_value("tienda", "cobrados", {})}


static func _guardar_tienda(t: Dictionary) -> void:
	var archivo := ConfigFile.new()
	archivo.load(RUTA)
	for k: String in t:
		archivo.set_value("tienda", k, t[k])
	archivo.save(RUTA)


static func sumar_cristales(n: int) -> void:
	var t := tienda()
	_guardar_tienda({cristales = t.cristales + n})


## Los cristales de este capítulo que ya se cobraron. En las pruebas, ninguno.
func _cobrados() -> Dictionary:
	var todos: Dictionary = tienda().cobrados if guardar else {}
	var estos := {}
	for id: String in todos:
		if id.begins_with("%d:" % numero):
			estos[id] = todos[id]
	return estos


static func lugar_de(p: Vector3) -> String:
	return "%d,%d,%d" % [roundi(p.x), roundi(p.y), roundi(p.z)]


## Suma cristales a la billetera, una sola vez por cada `cual` aunque el tramo se vuelva a jugar.
func cobrar(cual: String, cuantos := 1) -> void:
	if guardar:
		var t := tienda()
		var id := "%d:%s" % [numero, cual]
		if t.cobrados.has(id):
			return
		t.cobrados[id] = cuantos
		_guardar_tienda({cristales = t.cristales + cuantos, cobrados = t.cobrados})
	cristales += cuantos


## Compra y equipa; false si ya estaba comprada o no alcanzan los cristales.
static func comprar(arma: String, quien: String) -> bool:
	var t := tienda()
	var precio: int = Ajustes.ARMAS[arma].precio
	if arma in t.compradas or t.cristales < precio:
		return false
	t.compradas.append(arma)
	_guardar_tienda({cristales = t.cristales - precio, compradas = t.compradas})
	equipar(arma, quien)
	return true


## Cada personaje lleva la suya; "" = la propia.
static func equipar(arma: String, quien: String) -> void:
	var equipadas: Dictionary = tienda().equipadas
	equipadas[quien] = arma
	_guardar_tienda({equipadas = equipadas})


func _physics_process(dt: float) -> void:
	if estado == JUGANDO:
		reloj += dt
		for q: String in reserva:
			reserva[q][0] = minf(Ajustes.PERSONAJES[q].vida, reserva[q][0] + dt * 2.5)
		_t_quema -= dt
		if _t_quema <= 0.0 and get_child(1).calientes.any(func(c): return c.has_point(jugador.global_position + Vector3.UP * 0.05)):
			_t_quema = 0.6
			jugador.recibir_danio(9.0, jugador.global_position + Vector3.FORWARD)
			Efectos.estallar(mundo, jugador.global_position, Color("ff8a2a"), 10, 4.0, 0.15)
		_t_firme -= dt
		if _t_firme <= 0.0 and jugador.is_on_floor() and jugador.esquivando <= 0.0:
			_t_firme = 0.4
			_firmes = [_firmes[1], _firmes[2], jugador.global_position] if _firmes else [jugador.global_position, jugador.global_position, jugador.global_position]
		if jugador.global_position.y < fondo or jugador.velocity.y < -38.0:                # se cayó: vuelve al último lugar firme
			var firme: Vector3 = _firmes[0] if _firmes and reloj - _t_caida > 8.0 else inicios[tramo][0]
			if apoyo != null:
				firme = apoyo
			_t_caida = reloj
			jugador.global_position = NavigationServer3D.map_get_closest_point(get_world_3d().navigation_map, firme) + Vector3.UP * 0.1
			jugador.velocity = Vector3.ZERO
			jugador.reset_physics_interpolation()
			jugador.recibir_danio(12.0, jugador.global_position)
		_hacer_ruido(dt)
		if marea:
			_subir_marea(dt)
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
	_llegada = [lugar, reloj]


## Conversación que frena la acción. `dichas`: pares [quién, texto].
func hablar(dichas: Array) -> void:
	if _saltando or dichas.is_empty():
		return
	var antes := estado
	if antes == JUGANDO and plano.is_empty():
		_acomodar(dichas)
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
	_mirado = otro
	var d := otro.global_position - jugador.global_position
	jugador.modelo.rotation.y = atan2(-d.x, -d.z)
	jugador.modelo.reset_physics_interpolation()
	_modelo_de(otro).rotation.y = atan2(d.x, d.z)
	_modelo_de(otro).reset_physics_interpolation()


# ----------------------------------------------------------------------------
# Antes de un diálogo cada uno va a su lugar, parado y mirando a quien corresponde
# ----------------------------------------------------------------------------
var _llegada := []                     # [lugar, cuándo]: el último punto al que hubo que llegar
var _mirado: Node3D                    # con quién fue el último mirarse()


## El jugador va al punto marcado (si recién llegó) y mira a quien le habla; los compañeros se paran a los costados.
## Si solo habla el equipo, arma una ronda. A los que están puestos a propósito en la escena no se los mueve.
func _acomodar(dichas: Array) -> void:
	if not jugador.firme():
		return
	var suyos := aliados.filter(func(a): return not a.quieto and a.puesto == null)
	var otro: Node3D = null                # con quién habla: el primero que no sea del equipo
	for d: Array in dichas:
		var q = actores.get(d[0])
		if otro == null and is_instance_valid(q) and q != jugador and q not in suyos and q.is_visible_in_tree() and q.global_position.distance_to(jugador.global_position) < 25.0:
			otro = q
	var aca := jugador.global_position
	if _llegada and reloj - _llegada[1] < 2.0 and _entra(aca, _llegada[0], otro):
		aca = _llegada[0]
	var piso = _piso(aca)
	if piso != null:
		aca = piso
	var frente := Vector3.FORWARD.rotated(Vector3.UP, jugador.giro)
	if otro:
		var d := (otro.global_position - aca) * Vector3(1, 0, 1)
		if d.length() > 0.1:
			frente = d.normalized()
		var falta := 1.8 + (float(otro.datos.radio) if otro is Enemigo else 0.0) - d.length()
		if falta > 0.0 and _entra(aca, aca - frente * falta):       # ni encima del otro
			aca = _piso(aca - frente * falta)
		jugador.giro = atan2(-frente.x, -frente.z)
	jugador.global_position = aca
	jugador.reset_physics_interpolation()
	var centro := otro.global_position if otro else aca + frente * 1.3
	_encarar(jugador, centro)
	if otro and (otro is Aliado or otro == _mirado) and _modelo_de(otro).postura == "":
		_encarar(otro, aca)
	var ocupados := [aca]
	for a: Aliado in suyos:
		a.velocity = Vector3.ZERO
		a.modelo.parar()
		for lugar: Array in ([[1.7, -0.5], [-1.7, -0.5], [2.6, -1.6], [-2.6, -1.6], [0.9, -1.8], [-0.9, -1.8]] if otro else [[1.7, 1.5], [-1.7, 1.5], [0.0, 2.7], [1.8, 0.0], [-1.8, 0.0], [0.9, -1.6]]):
			var p: Vector3 = aca + frente.cross(Vector3.UP) * lugar[0] + frente * lugar[1]
			if ocupados.all(func(o): return Vector2(o.x - p.x, o.z - p.z).length() > 1.1) and _entra(aca, p, a):
				a.global_position = _piso(p)
				break
		ocupados.append(a.global_position)
		a.reset_physics_interpolation()
		_encarar(a, centro)


func _encarar(quien: Node3D, punto: Vector3) -> void:
	var d := punto - quien.global_position
	if Vector2(d.x, d.z).length() < 0.1:
		return
	var m := _modelo_de(quien)
	m.global_rotation.y = atan2(-d.x, -d.z)
	m.reset_physics_interpolation()


## El suelo debajo de un punto, o null si no hay.
func _piso(p: Vector3) -> Variant:
	var choque := get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(p + Vector3.UP * 0.9, p + Vector3.DOWN * 6.0, Bala.MUNDO))
	return choque.position + Vector3.UP * 0.02 if choque else null


## Si alguien parado en `desde` puede pasar a `p`: mismo nivel, sin paredes en el medio, sin nada ni nadie ahí.
func _entra(desde: Vector3, p: Vector3, salvo: Node3D = null) -> bool:
	var piso = _piso(p)
	var base = _piso(desde)
	if piso == null or base == null or absf(piso.y - base.y) > 0.7:
		return false
	var espacio := get_world_3d().direct_space_state
	if espacio.intersect_ray(PhysicsRayQueryParameters3D.create(base + Vector3.UP * 1.1, piso + Vector3.UP * 1.1, Bala.MUNDO)):
		return false
	var cuerpo := PhysicsShapeQueryParameters3D.new()
	cuerpo.shape = CapsuleShape3D.new()
	cuerpo.shape.radius = 0.4
	cuerpo.shape.height = 1.6
	cuerpo.transform.origin = piso + Vector3.UP * 1.15
	cuerpo.collision_mask = Bala.MUNDO
	if espacio.intersect_shape(cuerpo, 1):
		return false
	for q in actores.values():
		if is_instance_valid(q) and q != salvo and not (q in aliados and not q.quieto and q.puesto == null) and q.is_visible_in_tree() and q.global_position.distance_to(piso) < 1.2:
			return false
	return true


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


## Suma un compañero al lado del jugador, si todavía no está.
func acompanar(quien: String) -> Aliado:
	for a: Aliado in aliados:
		if a.clave == quien:
			return a
	var atras := Vector3.BACK.rotated(Vector3.UP, jugador.giro)
	return Aliado.crear(self, quien, jugador.global_position + atras * 1.6 + atras.cross(Vector3.UP) * (1.5 if aliados.size() % 2 else -1.5))


## Byte y Jade se alternan con TAB: el que no se maneja queda como compañero y se va recuperando.
func formar_equipo(quienes: Array) -> void:
	equipo = quienes
	for q: String in quienes:
		if q != jugador.clave:
			acompanar(q)
			if not reserva.has(q):
				reserva[q] = [Ajustes.PERSONAJES[q].vida, 50.0]


func relevar(a := "") -> bool:
	if equipo.size() < 2 or jugador.nave or jugador.montura or jugador._gancho:
		return false
	var i := equipo.find(jugador.clave)
	var nuevo: String = a if a else equipo[(i + 1) % equipo.size()]
	if reserva.get(nuevo, [0.0])[0] < 1.0:
		hud.avisar("%s se está recuperando" % Retratos.nombre(nuevo), Color("ff6a5a"))
		return false
	var viejo := jugador
	reserva[viejo.clave] = [viejo.vida, viejo.energia]
	for al: Aliado in aliados:
		if al.clave == nuevo:
			al.ser(viejo.clave)
			break
	mundo.remove_child(viejo)
	viejo.queue_free()
	poner_jugador(nuevo, viejo.position, viejo.giro)
	jugador.altura = viejo.altura
	jugador.vida = reserva[nuevo][0]
	jugador.energia = reserva[nuevo][1]
	jugador.linterna.visible = viejo.linterna.visible
	jugador.bot = viejo.bot
	jugador._cuadro = viejo._cuadro         # sin esto habría que soltar el gatillo en cada relevo
	reserva.erase(nuevo)
	Efectos.onda(mundo, jugador.global_position + Vector3.UP * 0.3, jugador.datos.color, 3.0)
	sonido.sonar(["cosas/relevo"], -5.0)
	return true


## Si el que se maneja cae, entra el otro (si le queda con qué).
func relevo() -> bool:
	for q: String in equipo:
		if q != jugador.clave and reserva.get(q, [0.0])[0] >= 25.0:
			jugador.vida = 0.0
			hud.avisar("¡%s te releva!" % Retratos.nombre(q), Ajustes.PERSONAJES[q].color)
			return relevar(q)
	return false


# ----------------------------------------------------------------------------
# Lo nuevo de la Parte 3: gancho, órdenes, ruido, impulsos y lava que sube
# ----------------------------------------------------------------------------
## La argolla que se puede enganchar ahora: la más cercana al centro de la vista.
func argolla() -> Argolla:
	var mejor: Argolla = null
	var mejor_k := 0.72                                     # cuánto se puede desviar la mirada
	var ojos := jugador.global_position + Vector3.UP * 1.6
	var frente := -jugador.camara.global_basis.z
	for a: Argolla in get_tree().get_nodes_in_group("argollas"):
		var d := a.global_position - ojos
		if not a.activa or d.length() > a.alcance or jugador.global_position.distance_to(a.llegada) < 3.0:
			continue
		if jugador.bot.is_valid():                          # las pruebas usan la que pide el guion
			var sube: bool = gancho_pedido == null and marca != null and marca.y > jugador.global_position.y + 3.0 and a.llegada.y > jugador.global_position.y + 3.0 and a.llegada.distance_to(marca) < 14.0
			if gancho_pedido != null and gancho_pedido.global_position.distance_to(ojos) > gancho_pedido.alcance:      # se cayó: de vuelta desde abajo
				sube = a.llegada.y > jugador.global_position.y + 3.0
			if a == gancho_pedido or sube:
				return a
			continue
		var k := frente.dot((a.global_position - jugador.camara.global_position).normalized())
		if k > mejor_k:
			var choque := get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(ojos, a.global_position - d.normalized() * 0.6, Bala.MUNDO))
			if choque.is_empty():
				mejor = a
				mejor_k = k
	return mejor


## Subir por una fila de argollas, en orden. Marca siempre la que sigue.
func trepar(cuales: Array, texto := "") -> void:
	if texto:
		objetivo = texto
	for a: Argolla in cuales:
		gancho_pedido = a
		marca = a.global_position
		await hasta(func(): return jugador.global_position.distance_to(a.llegada) < 3.2 and jugador._gancho.is_empty())
		apoyo = a.llegada
	gancho_pedido = null
	marca = null


## Órdenes con F. `cuales`: [{lugar, quien, texto, hacer, queda}…]; sigue cuando se cumplieron todas.
func mandar(cuales: Array, texto: String) -> void:
	for o: Dictionary in cuales:
		o.lista = false
		o.dada = false
		ordenes.append(o)
	while true:
		var faltan := cuales.filter(func(o): return not o.lista)
		if faltan.is_empty():
			break
		objetivo = texto if cuales.size() == 1 else "%s (%d/%d)" % [texto, cuales.size() - faltan.size(), cuales.size()]
		var sin_dar := faltan.filter(func(o): return not o.dada)
		marca = sin_dar[0].lugar if sin_dar else null
		await esperar(0.2)
	marca = null
	for o: Dictionary in cuales:
		ordenes.erase(o)


func orden() -> Dictionary:
	for o: Dictionary in ordenes:
		if not o.dada and jugador.global_position.distance_to(o.lugar) < o.get("radio", 11.0):
			return o
	return {}


## F: el compañero va, lo hace y vuelve (o se queda cubriendo).
func dar_orden() -> bool:
	var o := orden()
	if o.is_empty():
		return false
	if jugador.clave == o.quien and not relevar():
		return true
	var a: Aliado = null
	for x: Aliado in aliados:
		if x.clave == o.quien:
			a = x
	if a == null:
		return false
	o.dada = true
	sonido.sonar(["cosas/orden"], -5.0)
	hud.avisar("%s: ¡voy!" % Retratos.nombre(o.quien), Ajustes.PERSONAJES[o.quien].color)
	_cumplir(o, a)
	return true


func _cumplir(o: Dictionary, a: Aliado) -> void:
	a.puesto = o.lugar
	var fin := reloj + 6.0
	await hasta(func(): return reloj > fin or not is_instance_valid(a) or a.global_position.distance_to(o.lugar) < 1.8)
	if is_instance_valid(a) and a.global_position.distance_to(o.lugar) > 1.8:      # se trabó: aparece ahí
		a.global_position = o.lugar
		a.reset_physics_interpolation()
	await esperar(o.get("tarda", 0.8))
	if o.has("hacer"):
		o.hacer.call()
	if is_instance_valid(a) and not o.get("queda", false):
		a.puesto = null
	o.lista = true


## Los Oyentes que estén a menos de `radio_` van para ahí.
func ruido(lugar: Vector3, radio_: float) -> void:
	volumen = maxf(volumen, radio_)
	if con_ruido:
		for o: Criatura in get_tree().get_nodes_in_group("oyentes"):
			if o.vivo and o.global_position.distance_to(lugar) < radio_:
				o.oir(lugar)


func _hacer_ruido(dt: float) -> void:
	_t_piedra -= dt
	volumen = maxf(0.0, volumen - dt * 14.0)
	if not con_ruido:
		return
	_t_ruido -= dt
	if _t_ruido <= 0.0:
		_t_ruido = 0.25
		var paso := Vector2(jugador.velocity.x, jugador.velocity.z).length()
		if jugador.esquivando > 0.0:
			ruido(jugador.global_position, 11.0)
		elif paso > 1.0:
			ruido(jugador.global_position, 8.0 if paso > 4.0 else 1.8)


## Ferox tira una piedra adonde se mira: el ruido va para allá.
func tirar_piedra() -> void:
	if _t_piedra > 0.0:
		return
	_t_piedra = 2.0
	var a := jugador.punto_apuntado()
	var ojos := jugador.global_position + Vector3.UP * 1.5
	a = ojos + (a - ojos).limit_length(24.0)
	var m := pieza(ojos, Color("b8b0a8"), 0.18)
	var tw := m.create_tween()
	tw.tween_method(func(k: float): m.position = ojos.lerp(a, k) + Vector3.UP * sin(k * PI) * 3.0, 0.0, 1.0, 0.8)
	tw.tween_callback(func():
		m.queue_free()
		sonido.sonar(["impacto_1"], -2.0, 0.6)
		Efectos.onda(mundo, a + Vector3.UP * 0.2, Color("d8d0c0"), 5.0)
		ruido(a, 15.0))


## Alguien está por mandarse una macana. Devuelve true si se lo frenó a tiempo con E.
func impulso(quien: String, texto: String, segundos := 3.0) -> bool:
	impulso_ahora = [quien, texto, segundos, segundos]
	estado = IMPULSO
	get_tree().paused = true
	sonido.sonar(["latido"], 0.0, 1.2)
	var freno: bool = await impulso_listo
	impulso_ahora = []
	estado = JUGANDO
	get_tree().paused = false
	hechos["freno_" + quien if freno else "dejo_" + quien] = true
	return freno


## La lava sube hasta `tope`. Si alcanza al jugador lo quema y baja un poco, para dar otra oportunidad.
func subir_lava(nodo: Node3D, vel: float, tope: float) -> void:
	marea = {nodo = nodo, vel = vel, tope = tope}


func _subir_marea(dt: float) -> void:
	var n: Node3D = marea.nodo
	var falta := jugador.global_position.y - n.global_position.y
	n.global_position.y = minf(marea.tope, n.global_position.y + marea.vel * dt * clampf(falta / 9.0, 0.45, 2.2))
	if falta < 0.25 and jugador._gancho.is_empty():
		n.global_position.y -= 7.0
		var firme: Vector3 = apoyo if apoyo != null else jugador.global_position + Vector3.UP * 2.0
		if apoyo != null:
			jugador.global_position = firme
			jugador.reset_physics_interpolation()
			hud.fundir()
		jugador.recibir_danio(18.0, jugador.global_position + Vector3.FORWARD)
		Efectos.estallar(mundo, jugador.global_position, Color("ff8a2a"), 30, 7.0, 0.2)


func enemigo_muerto(e: Enemigo) -> void:
	if e.datos.has("abaddon") and e.tipo not in ["brujo", "gargola"] and not e.has_meta("revivido"):
		caidos = [[e.tipo, e.global_position]] + caidos.slice(0, 5)
	super(e)


## Secuencia de teclas contra reloj. Se frena la acción.
func hackear(largo := 5, segundos := 6.0, titulo := "HACKEO") -> void:
	hackeo = Hackeo.new(largo, segundos, titulo)
	estado = HACKEO
	get_tree().paused = true
	await hackeo_listo
	hechos["errores_hackeo"] = hechos.get("errores_hackeo", 0) + hackeo.errores
	hackeo = null
	estado = JUGANDO
	get_tree().paused = false


## Terminal que se hackea con E y abre una persiana.
func terminal(lugar: Vector3, puerta: Objetos.Persiana, largo := 5) -> Interactivo:
	return Interactivo.crear(mundo, lugar, "hackear la terminal", func():
		await hackear(largo)
		sonido.sonar(["powerup"], -4.0)
		if puerta:
			puerta.abrir())


## Pasa a manejar a otro en otro lugar: para los tramos que arrancan con otra pareja.
func empezar_con(quien: String, lugar: Vector3, giro := 0.0) -> void:
	for a: Aliado in aliados.duplicate():
		despedir(a.clave)
	reserva.clear()
	equipo = []
	var bot := jugador.bot
	mundo.remove_child(jugador)
	jugador.queue_free()
	poner_jugador(quien, lugar, giro)
	jugador.bot = bot
	_firmes = []
	apoyo = null


func despedir(quien: String) -> void:
	for a: Aliado in aliados.duplicate():
		if a.clave == quien:
			aliados.erase(a)
			actores.erase(quien)
			a.queue_free()


## Balizas que traen tropas hasta que se rompen. `cuales`: [[lugar, tipos]…]
func balizas(cuales: Array) -> Array:
	return cuales.map(func(b): return Blanco.crear(self, "baliza", b[0], b[1]))


## Espera a que se rompan todos, marcando el más cercano.
func romper(que: Array, texto := "") -> void:
	while true:
		var faltan := que.filter(func(b): return is_instance_valid(b) and b.vivo)
		if faltan.is_empty():
			break
		if texto:
			objetivo = texto if que.size() == 1 else "%s (%d/%d)" % [texto, que.size() - faltan.size(), que.size()]
		faltan.sort_custom(func(a, b): return a.global_position.distance_to(jugador.global_position) < b.global_position.distance_to(jugador.global_position))
		marca = faltan[0].global_position
		await esperar(0.2)
	marca = null


## Cosa chica que flota y brilla: un fusible, una celda, una señal.
func pieza(lugar: Vector3, color: Color, tam := 0.35, en: Node3D = null) -> MeshInstance3D:
	var m := MeshInstance3D.new()
	m.mesh = BoxMesh.new()
	m.mesh.size = Vector3(0.6, 1.0, 0.6) * tam * 2.0
	m.material_override = Efectos.luz(color)
	m.position = lugar
	m.rotation = Vector3(0.4, 0, 0.4)
	(en if en else mundo).add_child(m)
	var tw := m.create_tween().set_loops()
	tw.tween_property(m, "rotation:y", TAU, 2.5).from(0.0)
	return m


## Para juntar con E: [lugar, texto, función], como los pide `usar_todos`.
func para_juntar(lugar: Vector3, texto: String, color: Color, hacer := Callable()) -> Array:
	var m := pieza(lugar + Vector3.UP * 0.8, color)
	return [lugar, texto, func():
		m.queue_free()
		Efectos.estallar(mundo, lugar + Vector3.UP * 0.8, color, 20, 4.0, 0.12)
		sonido.sonar(["powerup"], -8.0, 1.2)
		if hacer.is_valid():
			hacer.call()]


## Caminar entre la gente: armas guardadas y, si hace falta, encapuchados.
func pasear(si := true, disfrazados := false) -> void:
	jugador.desarmado = si
	for q in [jugador] + aliados:
		q.modelo.desarmar(si)
		if q is Aliado:
			q.desarmado = si
		if disfrazados and numero > 8:
			q.modelo.poner_craneo()
		elif disfrazados:
			q.modelo.encapuchar()
		elif not si:
			q.modelo.quitar_capa()


## Cambia la ropa: otro modelo para el mismo personaje.
func vestir(nodo: Node3D, que: String) -> void:
	var giro: float = nodo.modelo.rotation.y
	var sin: bool = nodo.modelo.sin_arma
	nodo.modelo.free()
	nodo.modelo = Modelo.new(que)
	nodo.modelo.rotation.y = giro
	nodo.add_child(nodo.modelo)
	if "clave" in nodo:
		nodo.modelo.poner_arma(armas.get(nodo.clave, ""))
	nodo.modelo.desarmar(sin)


## Pasar sin que lo vean. Si la sospecha se llena, vuelve al último refugio que pisó.
func sigilo(vigias: Array, refugios: Array, meta: Vector3, radio_ := 3.0, quien := "guardia") -> void:
	sospecha = 0.0
	marca = meta
	var refugio: Vector3 = jugador.global_position
	var seguian := not guardias.is_empty()
	var estos: Array = guardias if seguian else vigias.map(func(r): return Gente.Vigia.crear(self, r, quien))
	while jugador.global_position.distance_to(meta) > radio_:
		await cuadro
		for r: Vector3 in refugios:
			if jugador.global_position.distance_to(r) < 3.0:
				refugio = r
		if not estos.any(func(g): return g.ve(jugador.global_position)):
			sospecha = maxf(0.0, sospecha - 0.012)
		elif sospecha >= 1.0:
			hechos["detectado"] = true
			sonido.sonar(["oleada"], -4.0, 1.2)
			hud.avisar("¡Te vieron! Volvés al último escondite", Color("ff6a5a"))
			hud.fundir()
			await esperar(0.5)
			sospecha = 0.0
			jugador.global_position = refugio
			jugador.reset_physics_interpolation()
	sospecha = 0.0
	marca = null
	if not seguian:
		for g: Node3D in estos:
			g.queue_free()


## Un pelotón persigue por `ruta`. Si alcanza al jugador lo golpea y pierde terreno.
func perseguir(ruta: Array, quien: String, velocidad: float, ventaja := 14.0) -> void:
	var curva := Curve3D.new()
	for p: Vector3 in ruta:
		curva.add_point(p)
	var largo := curva.get_baked_length()
	var avance := curva.get_closest_offset(jugador.global_position) - ventaja
	var tropa: Array[Modelo] = []
	for i in 5:
		var m := Modelo.new(quien)
		mundo.add_child(m)
		tropa.append(m)
	var t_tiro := 2.0
	marca = ruta.back()
	while jugador.global_position.distance_to(ruta.back()) > 4.0:
		await cuadro
		var dt := get_physics_process_delta_time()
		var mio := curva.get_closest_offset(jugador.global_position)
		avance = maxf(avance + velocidad * dt, mio - 24.0)
		if avance > mio - 1.0:
			jugador.recibir_danio(14.0, curva.sample_baked(maxf(0.0, avance - 2.0)))
			avance -= 9.0
		for i in 5:
			var s := avance - float(i / 3) * 2.0
			var p := curva.sample_baked(clampf(s, 0.0, largo))
			var d := (curva.sample_baked(clampf(s + 1.0, 0.1, largo)) - curva.sample_baked(clampf(s, 0.0, largo - 0.1))).normalized()
			tropa[i].visible = s > 0.0
			tropa[i].position = p + d.cross(Vector3.UP) * [-1.8, 0.0, 1.8, -0.9, 0.9][i]
			tropa[i].rotation.y = lerp_angle(tropa[i].rotation.y, atan2(-d.x, -d.z), 0.15)
			tropa[i].animar(dt, velocidad, 6.0)
		t_tiro -= dt
		if t_tiro <= 0.0:
			t_tiro = 1.7
			var p := curva.sample_baked(clampf(mio + 7.0, 0.0, largo))
			if curva.sample_baked(clampf(mio + 9.0, 0.0, largo)).distance_to(p) > 0.5:
				Peligro.circulo(self, p, 1.9, 1.1, 10.0, 0.0, Color("ff4a5a"))
	marca = null
	for m in tropa:
		m.queue_free()


## Pone varias cosas para usar y espera a que se usen todas, en cualquier orden.
## `cuales`: [[lugar, qué dice, función]…]
func usar_todos(cuales: Array, texto: String) -> void:
	var puestos := cuales.map(func(c): return Interactivo.crear(mundo, c[0], c[1], c[2]))
	while true:
		var faltan := puestos.filter(func(i): return i.activo)
		if faltan.is_empty():
			break
		objetivo = texto if cuales.size() == 1 else "%s (%d/%d)" % [texto, cuales.size() - faltan.size(), cuales.size()]
		faltan.sort_custom(func(a, b): return a.global_position.distance_to(jugador.global_position) < b.global_position.distance_to(jugador.global_position))
		marca = faltan[0].global_position
		await esperar(0.2)
	marca = null


## Zyraks que cruzan corriendo por filas marcadas. `filas`: [[desde, hasta]…]; siempre queda una libre.
## Los que terminan la fila se quedan a pelear; con varios sueltos, la jauría espera a que caiga alguno.
func estampida(segundos: float, filas: Array, cada := 0.85) -> void:
	var fin := reloj + segundos
	while reloj < fin:
		var libre := randi() % filas.size()
		var orden := range(filas.size())
		orden.shuffle()
		for i: int in orden:
			if i == libre or reloj > fin or _zyraks_sueltos() >= Ajustes.ESTAMPIDA_SUELTOS:
				continue
			var e := Enemigo.crear(self, "zyrak", filas[i][0], escala)
			e.largar(filas[i][1])
			await esperar(cada * 0.35)
		await esperar(cada)
	await esperar(1.5)


func _zyraks_sueltos() -> int:
	return enemigos().filter(func(e): return e.tipo == "zyrak" and not e.carrera and not e.dormido).size()


## En el espacio: tandas de cazas y asteroides que vienen de frente. `tandas`: [[tipos, cada cuánto]…]
func volar(tandas: Array) -> void:
	for tanda: Array in tandas:
		for tipo: String in tanda[0]:
			var v := jugador.ventana
			var p := Vector3(randf_range(v.position.x, v.end.x), randf_range(v.position.y, v.end.y), jugador.global_position.z - 95.0)
			var e := Enemigo.crear(self, tipo, p, escala)
			if tipo in ["asteroide", "resto"]:
				e.modelo.scale = Vector3.ONE * randf_range(0.8, 1.5)
				e._embestida = (jugador.global_position + Vector3(randf_range(-6, 6), randf_range(-4, 4), 0) - p).normalized()
			await esperar(tanda[1])
	await hasta(func(): return quedan() == 0)


## Meteoros alrededor del jugador, sin frenar el guion. Un techo los para.
func bombardear(segundos: float, cada := 0.8, abre := 9.0) -> void:
	var fin := reloj + segundos
	while reloj < fin:
		var adelante := jugador.velocity * 0.9 * float(randi() % 2)
		var p := jugador.global_position + adelante + Vector3(randf_range(-abre, abre), 0, randf_range(-abre, abre)) * float(randi() % 3 != 0)
		Peligro.meteoro(self, p)
		await esperar(cada)


func corazones(lugares: Array) -> void:
	for c in lugares:
		Objetos.Junta.crear(self, "corazon", c)


func cristales_en(lugares: Array) -> void:
	var ya := _cobrados()
	for c: Vector3 in lugares:
		if not ya.has("%d:%s" % [numero, lugar_de(c)]):          # los que ya se juntaron no vuelven a aparecer
			Objetos.Junta.crear(self, "cristal", c)


func barriles(lugares: Array) -> void:
	for b in lugares:
		Objetos.Barril.crear(self, b)


func limpiar_balas() -> void:
	for n in mundo.get_children():
		if n is Bala or n is Peligro:
			n.queue_free()


## `fases`: [[qué parte de la vida le queda, diálogo]…]. Entre una y otra no se le puede pegar.
func pelear(quien: Jefe, presentacion: Array, fases := []) -> void:
	jefe = quien
	objetivo = ""
	quien.quieto = true
	await esperar(0.6)
	actores[quien.tipo] = quien
	mirarse(quien)
	quien.gritar("aviso", 0.0)
	sonido.poner_musica(banda.get("jefe", "musica_jefe"))
	await hablar(presentacion)
	quien.quieto = false
	for f: Array in fases:
		await hasta(func(): return not is_instance_valid(jefe) or not jefe.vivo or jefe.vida <= jefe.vida_max * f[0])
		if not is_instance_valid(jefe) or not jefe.vivo:
			break
		jefe.quieto = true
		limpiar_balas()
		mirarse(jefe)
		if f[1] is Callable:
			await f[1].call()
		else:
			await hablar(f[1])
		jefe.fase += 1
		jefe.gritar("aviso", 0.0)
		jefe.quieto = false
		jugador.vida = minf(jugador.vida_max, jugador.vida + 25.0)
		Peligro.onda(self, jefe.global_position, 20.0, jefe.datos.danio)
	await hasta(func(): return not is_instance_valid(jefe) or not jefe.vivo)
	jefe = null
	for e: Enemigo in enemigos():
		e.recibir_danio(9999.0)
	limpiar_balas()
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
	for a: Aliado in aliados:
		a.visible = true
	jugador.modelo.visible = jugador.nave == null and jugador.vida > 0.0
	var quien: String = lineas[0][0]
	_t_toma = 0.0
	if plano.has("escena"):
		var e: Escena = plano.escena
		e.habla(quien)
		_toma = e.tomas.get(quien, e.tomas.get("", []))
		if _toma:
			_toma = [e.global_position + _toma[0], e.global_position + _toma[1]]
	elif plano.is_empty():
		var quienes := {jugador.clave: jugador}
		quienes.merge(actores)
		for q: String in quienes:
			if is_instance_valid(quienes[q]):
				_modelo_de(quienes[q]).habla = q == quien
		var foco: Node3D = quienes[quien] if is_instance_valid(quienes.get(quien)) else jugador
		_toma = _enfocar(foco, quien in quienes)
		for q in quienes.values() + aliados:                   # que nadie tape al que habla
			if is_instance_valid(q) and q != foco:
				var cabeza: Vector3 = q.global_position + Vector3.UP * 1.5
				if Geometry3D.get_closest_point_to_segment(cabeza, _toma[0], _toma[1]).distance_to(cabeza) < 0.85:
					if q == jugador:
						jugador.modelo.visible = false
					elif q is Aliado:
						q.visible = false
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
		if choque.is_empty():                    # y que no la tape una esquina
			choque = get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(cara + rumbo.cross(Vector3.UP) * 0.6 * tam, desde + rumbo.cross(Vector3.UP) * 0.3, Bala.MUNDO))
		if choque.is_empty():
			return [desde, cara + Vector3.DOWN * (0.5 if cerca else 0.8) * tam]
	return [cara + frente * 1.6 * tam, cara]


func _soltar_toma() -> void:
	if not _con_toma:
		return
	_con_toma = false
	_toma = []
	jugador.modelo.visible = jugador.nave == null and jugador.vida > 0.0
	for q in [jugador] + actores.values():
		if is_instance_valid(q):
			var m := _modelo_de(q)
			m.habla = false
			if m.postura == "":
				m.poner_postura("")
	if plano.is_empty():
		jugador.camara.current = true


func _process(dt: float) -> void:
	super(dt)
	if estado == IMPULSO:
		impulso_ahora[2] -= dt
		if impulso_ahora[2] <= 0.0:
			impulso_listo.emit(false)
	if estado == HACKEO:
		hackeo.avanzar(dt)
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
	if estado == VICTORIA and hud.t_estado > 0.8 and es_entrar(evento) and numero < Principal.CAPITULOS:
		get_tree().paused = false
		pidio_seguir.emit()
		return true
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
	if estado == HACKEO:
		for a: String in Hackeo.ACCIONES:
			if evento.is_action_pressed(a):
				sonido.sonar(["cosas/bien"] if hackeo.apretar(a) else ["cosas/mal"], -6.0, 1.0 + hackeo.indice * 0.08)
				if hackeo.completo():
					hackeo_listo.emit()
				return true
		return false
	if estado == IMPULSO:
		if evento.is_action_pressed("especial"):
			impulso_listo.emit(true)
			return true
		return false
	if estado == JUGANDO and evento.is_action_pressed("linterna") and numero > 8:
		if not dar_orden() and piedras:
			tirar_piedra()
		return true
	if estado == JUGANDO and evento.is_action_pressed("linterna"):
		jugador.linterna.visible = not jugador.linterna.visible
		sonido.sonar(["clic"], -10.0, 1.5)
		return true
	if estado == JUGANDO and evento.is_action_pressed("relevar"):
		relevar()
		return true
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


## Corta o devuelve la luz del mapa. A oscuras se prende la linterna.
func apagar_luz(si: bool) -> void:
	a_oscuras = si
	get_child(1).oscurecer(si)
	jugador.linterna.visible = si
	sonido.sonar(["explosion"], -10.0, 0.4 if si else 1.6)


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


## Para la prueba automática: espera a que los vigías miren para otro lado.
func esconderse_bot(prueba: Object, m: Dictionary) -> bool:
	m.especial = false
	var aca := jugador.global_position
	var vigias := get_tree().get_nodes_in_group("vigias")
	var ruta := camino(aca, marca)
	var pasos: Array = []
	var falta := 5.0
	for i in range(1, ruta.size()):
		var tr := ruta[i] - ruta[i - 1]
		var n := int(minf(tr.length(), falta)) + 1
		for k in n:
			pasos.append(ruta[i - 1] + tr * float(k) / n)
		falta -= tr.length()
		if falta <= 0.0:
			break
	if vigias.any(func(v): return v.ve(aca, 1.5)):
		var malo: Node3D = vigias.filter(func(v): return v.ve(aca, 1.5))[0]
		for i in 12:                                         # hacia donde no lo vean
			var p := aca + Vector3(4, 0, 0).rotated(Vector3.UP, i * TAU / 12)
			if not vigias.any(func(v): return v.ve(p, 1.5)) and camino(aca, p).size() and camino(aca, p)[-1].distance_to(p) < 1.0:
				prueba._ir(m, p)
				return true
		prueba._ir(m, aca + (aca - malo.global_position))
		return true
	if not pasos.any(func(p): return vigias.any(func(v): return v.ve(p, 2.0))):
		prueba._ir(m, marca)
	return true
