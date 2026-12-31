class_name Arcade
extends Juego
## Oleadas sin fin en el cruce de Nova Baires.

const RUTA_RECORD := "user://record.cfg"

var oleada := 0
var record := 0
var record_previo := 0
var por_salir: Array[String] = []
var total_oleada := 1
var cristales := 0                     # los que se ganaron en esta partida
var _espera := 0.0                     # s hasta la próxima tropa u oleada
var _descansando := true
var _con_powerup := -1


func _ready() -> void:
	var archivo := ConfigFile.new()
	if archivo.load(RUTA_RECORD) == OK:
		record = archivo.get_value("infinito", "oleada", 0)
	super()


const CANCIONES := ["musica_ciudad", "puente", "base", "musica_jefe", "boca", "jefe_khar"]


func _escenario() -> Node3D:
	return Calle.new()


func _crear_hud() -> Hud:
	return HudArcade.new()


func _nueva_partida() -> void:
	super()
	oleada = 0
	cristales = 0
	record_previo = record
	por_salir.clear()
	_descansando = true
	_espera = 1.2
	sonido.poner_ambiente("ciudad")


func quedan() -> int:
	return por_salir.size() + super()


func _energia_por_baja() -> float:
	return Ajustes.ENERGIA_OLEADA / total_oleada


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
			_sacar(por_salir.pop_back())
			_espera = randf_range(1.4, 2.4) * escala.aparicion
	elif quedan() == 0:
		_descansando = true
		_espera = Ajustes.DESCANSO
		jugador.vida = minf(jugador.vida_max, jugador.vida + Ajustes.CURA_OLEADA)
		var paga := Ajustes.CRISTALES_QUINTA if oleada % 5 == 0 else Ajustes.CRISTALES_OLEADA
		cristales += paga
		if guardar:
			Historia.sumar_cristales(paga)
		sonido.sonar(["cosas/cristal"], -4.0)
		hud.avisar("Oleada superada: +10 de vida, +%d %s" % [paga, "cristal" if paga == 1 else "cristales"], Color("8cff96"))


func _empezar_oleada() -> void:
	oleada += 1
	escala = Ajustes.escala(oleada)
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
	sonido.poner_musica(CANCIONES[(oleada - 1) / 3 % CANCIONES.size()])           # cambia cada tres oleadas
	if oleada > record:
		record = oleada
		if guardar:
			var archivo := ConfigFile.new()
			archivo.set_value("infinito", "oleada", record)
			archivo.save(RUTA_RECORD)


func _sacar(tipo: String) -> void:
	var lugares := Calle.ENTRADAS.filter(func(p): return p.distance_to(jugador.global_position) > 14.0)
	lugares.sort_custom(func(a, b): return a.distance_to(jugador.global_position) < b.distance_to(jugador.global_position))
	var base: Vector3 = lugares.slice(0, 4).pick_random()          # cerca, pero nunca encima
	var hacia := (jugador.global_position - base).normalized()
	var lugar := base + hacia.cross(Vector3.UP) * randf_range(-1.5, 1.5)
	lugar.y = 0.05
	lanzar(tipo, lugar, Ajustes.POWERUPS.keys().pick_random() if por_salir.size() == _con_powerup else "")
