class_name Juego
extends Node3D
## Estados de la partida, oleadas y puntaje.

enum {INICIO, JUGANDO, PAUSA, DERROTA}

const RUTA_RECORD := "user://record.cfg"

var estado := INICIO
var mundo := Node3D.new()              # todo lo que se borra al reiniciar
var jugador: Jugador
var hud: Hud
var sonido := Sonido.new()

var oleada := 0
var record := 0
var record_previo := 0
var xp := 0
var bajas := 0
var racha := 0
var por_salir: Array[String] = []
var total_oleada := 0
var en_portal := 0                     # tropas que están por salir de un portal
var guardar := true                    # los tests no tocan el récord

var _escala := Ajustes.escala(1)
var _espera := 0.0                     # s hasta la próxima tropa u oleada
var _descansando := true
var _con_powerup := -1
var _partida := 0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	Ajustes.registrar_teclas()
	var calle := Calle.new()
	add_child(calle)
	add_child(sonido)
	mundo.process_mode = Node.PROCESS_MODE_PAUSABLE
	add_child(mundo)
	var capa := CanvasLayer.new()
	add_child(capa)
	hud = Hud.new()
	hud.juego = self
	capa.add_child(hud)
	var archivo := ConfigFile.new()
	if archivo.load(RUTA_RECORD) == OK:
		record = archivo.get_value("infinito", "oleada", 0)
	_nueva_partida()
	get_tree().paused = true


func _nueva_partida() -> void:
	for n in mundo.get_children():
		mundo.remove_child(n)
		n.queue_free()
	_partida += 1
	jugador = Jugador.new()
	jugador.juego = self
	jugador.position = Vector3(0, 0.05, 0)
	mundo.add_child(jugador)
	oleada = 0
	xp = 0
	bajas = 0
	racha = 0
	en_portal = 0
	record_previo = record
	por_salir.clear()
	_descansando = true
	_espera = 1.2


func empezar() -> void:
	if estado == DERROTA:
		_nueva_partida()
	estado = JUGANDO
	get_tree().paused = false
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func pausar() -> void:
	estado = PAUSA
	get_tree().paused = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


func _notification(que: int) -> void:
	if que == NOTIFICATION_APPLICATION_FOCUS_OUT and estado == JUGANDO and not jugador.bot.is_valid():
		pausar()


func _input(evento: InputEvent) -> void:
	if evento is InputEventKey and evento.pressed and not evento.echo and evento.keycode == KEY_F11:
		var completa := DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED if completa else DisplayServer.WINDOW_MODE_FULLSCREEN)
		return
	var entrar: bool = evento.is_action_pressed("ui_accept") or (evento is InputEventMouseButton and evento.pressed and evento.button_index == MOUSE_BUTTON_LEFT)
	match estado:
		JUGANDO:
			if evento.is_action_pressed("pausa"):
				pausar()
		INICIO:
			if entrar:
				_consumir()
				empezar()
		PAUSA:
			if entrar or evento.is_action_pressed("pausa"):
				_consumir()
				empezar()
			elif evento.is_action_pressed("reiniciar"):
				_nueva_partida()
				empezar()
		DERROTA:
			if hud.t_estado > 0.8 and (entrar or evento.is_action_pressed("reiniciar")):
				_consumir()
				empezar()


func _consumir() -> void:
	get_viewport().set_input_as_handled()


# ============================================================================
# Oleadas
# ============================================================================
func enemigos() -> Array:
	return get_tree().get_nodes_in_group("enemigos").filter(func(e): return e.vivo and not e.is_queued_for_deletion())


func quedan() -> int:
	return por_salir.size() + en_portal + enemigos().size()


func _physics_process(dt: float) -> void:
	if estado != JUGANDO:
		return
	_espera -= dt
	if _descansando:
		if _espera <= 0.0:
			_empezar_oleada()
	elif not por_salir.is_empty():
		var maximo := mini(9, 4 + oleada / 3)
		if _espera <= 0.0 and enemigos().size() + en_portal < maximo:
			_lanzar(por_salir.pop_back())
			_espera = randf_range(1.4, 2.4) * _escala.aparicion
	elif quedan() == 0:
		_descansando = true
		_espera = Ajustes.DESCANSO
		jugador.vida = minf(Ajustes.VIDA, jugador.vida + Ajustes.CURA_OLEADA)
		hud.avisar("Oleada superada: +10 de vida", Color("8cff96"))


func _empezar_oleada() -> void:
	oleada += 1
	_escala = Ajustes.escala(oleada)
	por_salir = Ajustes.armar_oleada(oleada)
	total_oleada = por_salir.size()
	_con_powerup = randi() % total_oleada
	_descansando = false
	_espera = 1.8
	var detalle := ""
	for t in Ajustes.TROPAS:
		if t[1] == oleada:
			detalle = t[4] if oleada == 1 else "NUEVO: " + t[4]
	hud.anunciar("OLEADA %d" % oleada, detalle)
	sonido.sonar(["oleada"], -8.0)
	if oleada > record:
		record = oleada
		if guardar:
			var archivo := ConfigFile.new()
			archivo.set_value("infinito", "oleada", record)
			archivo.save(RUTA_RECORD)


func _lanzar(tipo: String) -> void:
	var lugares := Calle.ENTRADAS.filter(func(p): return p.distance_to(jugador.global_position) > 14.0)
	lugares.sort_custom(func(a, b): return a.distance_to(jugador.global_position) < b.distance_to(jugador.global_position))
	var base: Vector3 = lugares.slice(0, 4).pick_random()          # cerca, pero nunca encima
	var hacia := (jugador.global_position - base).normalized()
	var lugar := base + hacia.cross(Vector3.UP) * randf_range(-1.5, 1.5)
	lugar.y = 0.05
	var suelta := por_salir.size() == _con_powerup
	Efectos.portal(mundo, lugar, jugador.global_position, Color("35e8e8"), 0.9)
	en_portal += 1
	var de_esta := _partida
	get_tree().create_timer(0.9, false, true).timeout.connect(func():
		if de_esta != _partida:               # se reinició mientras se abría
			return
		en_portal -= 1
		var e := Enemigo.crear(self, tipo, lugar, _escala)
		if suelta:
			e.powerup = Ajustes.POWERUPS.keys().pick_random())


func enemigo_muerto(e: Enemigo) -> void:
	bajas += 1
	racha += 1
	sumar_xp(roundi(e.datos.xp * _escala.xp), "")
	if Ajustes.XP_RACHA.has(racha):
		sumar_xp(Ajustes.XP_RACHA[racha], "¡Racha de %d!" % racha)
	jugador.energia = minf(Ajustes.ENERGIA_MAX, jugador.energia + Ajustes.ENERGIA_OLEADA / total_oleada)
	if e.powerup:
		Item.crear(self, e.powerup, e.global_position)


func sumar_xp(cuanto: int, motivo: String) -> void:
	xp = maxi(0, xp + cuanto)
	hud.avisar(("+%d XP  %s" if cuanto > 0 else "%d XP  %s") % [cuanto, motivo], Color("ffd93b") if cuanto > 0 else Color("ff6a5a"))


func golpe_recibido(desde: Vector3) -> void:
	racha = 0
	hud.golpe(desde)
	sumar_xp(-Ajustes.XP_DISPARO_RECIBIDO, "")


func derrota() -> void:
	estado = DERROTA
	hud.t_estado = 0.0
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	sonido.sonar(["derrota"], -4.0)
