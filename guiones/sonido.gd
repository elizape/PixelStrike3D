class_name Sonido
extends Node
## Todo lo que suena: efectos, voces, música por capas y ambiente.
## Los .mp3 vienen del juego 2D; los .ogg se fabrican con herramientas/musica.py y herramientas/efectos.py.

const RUTA := "user://opciones.cfg"
const CANALES := ["Musica", "Efectos", "Voces", "Ambiente"]
const NOMBRES := {Master = "GENERAL", Musica = "MÚSICA", Efectos = "EFECTOS", Voces = "VOCES", Ambiente = "AMBIENTE"}
const MUSICA_DB := -4.0
const BASE := {Efectos = -3.0}            # para que los disparos no tapen la música
const BAJO := -60.0                      # callado

## Qué suena en cada capítulo. `tramos`: un tema por tramo. `alias`: qué tema reemplaza a cada uno de los tres del 2D.
const BANDAS := {
	1: {intro = "misterio", tramos = ["musica_ciudad", "musica_ciudad", "puente", "musica_ciudad"], ambiente = ["ciudad"]},
	2: {intro = "nido", tramos = ["nido"], ambiente = ["lluvia", "lluvia", "viento", "viento"], suelo = "paso"},
	3: {intro = "misterio", tramos = ["puente"], ambiente = ["viento"], suelo = "metal"},
	4: {intro = "fuego", tramos = ["fuego"], ambiente = ["lava"]},
	5: {intro = "sigilo", tramos = ["musica_ciudad", "sigilo", "nave", "nave"], jefe = "jefe_khar", ambiente = ["ciudad", "nave"], suelo = "metal"},
	6: {intro = "nave", tramos = ["khar", "sigilo", "base", "khar"], jefe = "jefe_khar", ambiente = ["mercado"]},
	7: {intro = "base", tramos = ["base", "sigilo", "base", "base"], jefe = "jefe_khar", ambiente = ["viento", "fabrica"], suelo = "metal"},
	8: {intro = "base", tramos = ["base", "misterio"], ambiente = ["fabrica"], suelo = "metal"},
	9: {intro = "playa", tramos = ["playa", "musica_ciudad"], alias = {musica_menu = "playa"}, jefe = "jefe_abaddon", ambiente = ["mar", "ciudad"], suelo = "arena"},
	10: {intro = "nave", tramos = ["sigilo", "nave", "abaddon", "abaddon"], alias = {musica_ciudad = "abaddon"}, ambiente = ["", "nave", "abaddon", "abaddon"]},
	11: {intro = "abaddon", tramos = ["abaddon"], alias = {musica_jefe = "boca", musica_ciudad = "abaddon"}, ambiente = ["abaddon", "bosque", "viento", "abaddon"], suelo = "arena"},
	12: {intro = "osario", tramos = ["osario", "osario", "sigilo", "sigilo"], alias = {musica_menu = "osario", musica_ciudad = "sigilo", musica_jefe = "boca"}, ambiente = ["mercado", "mercado", "viento", "viento"]},
	13: {intro = "misterio", tramos = ["misterio", "boca"], alias = {musica_ciudad = "boca", musica_jefe = "boca"}, jefe = "jefe_abaddon", ambiente = ["lava"]},
	14: {intro = "abaddon", tramos = ["abaddon", "boca", "misterio"], alias = {musica_ciudad = "abaddon", musica_jefe = "boca", musica_menu = "epilogo"}, jefe = "malgar", ambiente = ["mercado", "viento", "lava"]},
}

const DISPAROS := {fusil = ["rifle_1", "rifle_4", "rifle_5"], pistola = ["armas/pistola", 3], perdigon = ["armas/escopeta", 3], disco = ["armas/disco", 3], bola = ["armas/bola", 3],
	plasma = ["armas/plasma", 3], laser = ["armas/laser"], fuego = ["fuego_1", "fuego_2", "fuego_3"], acido = ["fuego_1", "fuego_2"]}

static var actual: Sonido
static var _cargados := {}

var musica_inicial := "musica_ciudad"
var alias := {}
var pelea := false                       # hay enemigos despiertos: entra la segunda capa
var tema := ""
var suelo := "paso"
var _sueltos: Array[AudioStreamPlayer] = []
var _lugares: Array[AudioStreamPlayer3D] = []
var _musicas: Array[AudioStreamPlayer] = [AudioStreamPlayer.new(), AudioStreamPlayer.new()]
var _cual := 0
var _ambientes: Array[AudioStreamPlayer] = [AudioStreamPlayer.new(), AudioStreamPlayer.new()]
var _amb := 0
var _capa := BAJO
var _t_grunido := 0.0
var _t_pelea := 0.0


# ============================================================================
# Volúmenes
# ============================================================================
static func preparar() -> void:
	if AudioServer.get_bus_index("Musica") >= 0:
		return
	var archivo := ConfigFile.new()
	archivo.load(RUTA)
	for canal in CANALES:
		AudioServer.add_bus()
		AudioServer.set_bus_name(AudioServer.bus_count - 1, canal)
		AudioServer.set_bus_send(AudioServer.bus_count - 1, "Master")
	var tope := AudioEffectHardLimiter.new()               # muchos golpes juntos no revientan
	AudioServer.add_bus_effect(0, tope)
	for canal: String in NOMBRES:
		_poner(canal, archivo.get_value("volumen", canal, 0.8))


static func _poner(canal: String, v: float) -> void:
	var i := AudioServer.get_bus_index(canal)
	AudioServer.set_bus_volume_db(i, linear_to_db(maxf(0.0001, v * v * 1.5625)) + BASE.get(canal, 0.0))         # 0,8 es el volumen original
	AudioServer.set_bus_mute(i, v < 0.01)
	AudioServer.set_bus_name(i, canal)
	_cargados["vol_" + canal] = v


static func volumen(canal: String) -> float:
	return _cargados.get("vol_" + canal, 0.8)


static func cambiar_volumen(canal: String, v: float) -> void:
	_poner(canal, snappedf(clampf(v, 0.0, 1.0), 0.1))
	var archivo := ConfigFile.new()
	archivo.load(RUTA)
	archivo.set_value("volumen", canal, volumen(canal))
	archivo.save(RUTA)


# ============================================================================
# Preparación
# ============================================================================
func _ready() -> void:
	preparar()
	actual = self
	process_mode = Node.PROCESS_MODE_ALWAYS
	for i in 20:
		var p := AudioStreamPlayer.new()
		p.bus = "Efectos"
		add_child(p)
		_sueltos.append(p)
	for i in 28:
		var p := AudioStreamPlayer3D.new()
		p.unit_size = 9.0
		p.max_distance = 75.0
		p.attenuation_filter_cutoff_hz = 9000.0
		p.panning_strength = 0.8
		add_child(p)
		_lugares.append(p)
	for p in _musicas:
		p.bus = "Musica"
		add_child(p)
	for p in _ambientes:
		p.bus = "Ambiente"
		add_child(p)
	poner_musica(musica_inicial)


func _exit_tree() -> void:
	if actual == self:
		actual = null


func _process(dt: float) -> void:
	_t_grunido -= dt
	_t_pelea = 4.0 if pelea else _t_pelea - dt              # la capa se va un rato después del último
	_capa = move_toward(_capa, 0.0 if _t_pelea > 0.0 else BAJO, dt * (90.0 if _t_pelea > 0.0 else 14.0))
	var s := _musicas[_cual].stream as AudioStreamSynchronized
	if s and s.stream_count > 1:
		s.set_sync_stream_volume(1, _capa)


static func cargar(nombre: String) -> AudioStream:
	if not _cargados.has(nombre):
		var ruta := "res://sonidos/%s.ogg" % nombre
		if not ResourceLoader.exists(ruta):
			ruta = "res://sonidos/%s.mp3" % nombre
		_cargados[nombre] = load(ruta) if ResourceLoader.exists(ruta) else null
	return _cargados[nombre]


# ============================================================================
# Música y ambiente
# ============================================================================
## Funde lo que suena con el tema nuevo. Vacío: se va apagando.
func poner_musica(cual: String) -> void:
	cual = alias.get(cual, cual)
	if cual == tema and _musicas[_cual].playing:
		return
	tema = cual
	_apagar(_musicas[_cual], 1.4)
	if cual == "":
		return
	_cual = 1 - _cual
	var p := _musicas[_cual]
	p.stream = _armar(cual)
	_encender(p, MUSICA_DB - (3.0 if cual.begins_with("musica_") else 0.0), 0.9)


func _armar(cual: String) -> AudioStream:
	var a := cargar(cual)
	if a:
		a.loop = true
		return a
	var s := AudioStreamSynchronized.new()
	a = cargar("musica/%s_a" % cual)
	var b := cargar("musica/%s_b" % cual)
	s.stream_count = 2 if b else 1
	for i in s.stream_count:
		var pista: AudioStream = [a, b][i]
		pista.loop = true
		s.set_sync_stream(i, pista)
		s.set_sync_stream_volume(i, 0.0 if i == 0 else _capa)
	return s


func poner_ambiente(cual: String) -> void:
	var p := _ambientes[_amb]
	if p.playing and p.get_meta("cual", "") == cual:
		return
	_apagar(p, 2.0)
	if cual == "":
		return
	_amb = 1 - _amb
	p = _ambientes[_amb]
	p.set_meta("cual", cual)
	p.stream = cargar("ambiente/" + cual)
	p.stream.loop = true
	_encender(p, -9.0, 2.0)


func _encender(p: AudioStreamPlayer, db: float, segundos: float) -> void:
	_cortar_fundido(p)
	p.volume_db = -40.0
	p.play()
	var tw := create_tween()
	p.set_meta("tw", tw)
	tw.tween_property(p, "volume_db", db, segundos)


func _apagar(p: AudioStreamPlayer, segundos: float) -> void:
	_cortar_fundido(p)
	p.set_meta("cual", "")
	if not p.playing:
		return
	var tw := create_tween()
	p.set_meta("tw", tw)
	tw.tween_property(p, "volume_db", -50.0, segundos)
	tw.tween_callback(p.stop)


func _cortar_fundido(p: AudioStreamPlayer) -> void:
	if p.has_meta("tw") and p.get_meta("tw").is_valid():
		p.get_meta("tw").kill()


# ============================================================================
# Efectos
# ============================================================================
## Si se pasan varios nombres, elige uno al azar.
func sonar(nombres: Array, volumen_ := -6.0, tono := 1.0, canal := "Efectos") -> void:
	var s := cargar(nombres.pick_random())
	if s == null:
		return
	for p in _sueltos:
		if not p.playing:
			p.stream = s
			p.bus = canal
			p.volume_db = volumen_
			p.pitch_scale = tono * randf_range(0.95, 1.05)
			p.play()
			return


## Suena desde un lugar del mapa: de qué lado y a qué distancia.
func en(lugar: Vector3, nombres: Array, volumen_ := -4.0, tono := 1.0, canal := "Efectos") -> void:
	var s := cargar(nombres.pick_random())
	if s == null:
		return
	for p in _lugares:
		if not p.playing:
			p.stream = s
			p.bus = canal
			p.global_position = lugar
			p.volume_db = volumen_
			p.pitch_scale = tono * randf_range(0.95, 1.05)
			p.play()
			return


## "armas/pistola", 3 -> armas/pistola_1, _2 y _3
static func varios(base: String, cuantos: int) -> Array:
	return range(cuantos).map(func(i): return "%s_%d" % [base, i + 1])


## El disparo de cada arma. Sin lugar, es el del que se maneja.
func disparo(forma: String, lugar = null, volumen_ := -9.0, tono := 1.0) -> void:
	var d: Array = DISPAROS.get(forma, DISPAROS.plasma)
	var nombres: Array = varios(d[0], d[1]) if d.size() == 2 and d[1] is int else d
	if lugar == null:
		sonar(nombres, volumen_, tono)
	else:
		en(lugar, nombres, volumen_, tono)


## La voz de un enemigo. que: aviso, ataque, dolor, muerte o grunido.
func bestia(tipo: String, que: String, lugar: Vector3, volumen_ := -3.0, tono := 1.0) -> void:
	if que == "grunido":                    # de a uno, para que no sea un coro
		if _t_grunido > 0.0:
			return
		_t_grunido = 1.3
	var base := "bestias/%s_%s" % [tipo, que]
	en(lugar, [base] if que in ["aviso", "muerte"] else varios(base, 2), volumen_, tono, "Voces")


## La voz de los que se manejan. que: dolor, esfuerzo, especial o muerte.
func persona(quien: String, que: String, volumen_ := -5.0) -> void:
	var n: int = {dolor = 3, esfuerzo = 2}.get(que, 0)
	var base := "voces/%s_%s" % [quien, que]
	sonar(varios(base, n) if n else [base], volumen_, 1.0, "Voces")


## Una tecla, mientras se escribe lo que dice alguien. El espacio suena más grave.
func teclear(espacio := false, volumen_ := -8.0) -> void:
	sonar(["cosas/teclado_espacio" if espacio else "cosas/teclado_%d" % randi_range(1, 10)], volumen_ + randf_range(-2.0, 0.5), randf_range(0.95, 1.06), "Voces")


## Los pasos: van según lo que se avanzó. Devuelve lo que falta para el próximo.
func paso(resta: float, avance: float, zancada: float, clase := "", lugar = null, volumen_ := -13.0) -> float:
	resta -= avance
	if resta > 0.0:
		return resta
	var nombres := varios("pasos/" + (clase if clase else suelo), 4)
	if lugar == null:
		sonar(nombres, volumen_)
	else:
		en(lugar, nombres, volumen_)
	return zancada
