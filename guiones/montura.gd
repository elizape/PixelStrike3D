class_name Montura
extends Node3D
## Pipo grande al galope por un camino fijo. A y D lo corren de costado y Espacio salta; se dispara igual.

const ANCHO := 3.4                       # cuánto se puede correr a cada lado

var juego: Historia
var curva := Curve3D.new()
var modelo := Modelo.new("pipo")
var acompana := Modelo.new("iri")
var avance := 0.0
var velocidad := 15.0
var costado := 0.0
var salto := 0.0
var vel_salto := 0.0
var tam := 2.8
var pasajeros: Array = []                # los que van atrás: [modelo, lugar]
var estorbos: Array = []                 # [avance, costado, alto, medio ancho]
var _golpe := 0.0


static func crear(en: Historia, puntos: Array) -> Montura:
	var m := Montura.new()
	m.juego = en
	for i in puntos.size():
		var antes: Vector3 = puntos[maxi(0, i - 1)]
		var despues: Vector3 = puntos[mini(puntos.size() - 1, i + 1)]
		m.curva.add_point(puntos[i], (antes - despues) / 6.0, (despues - antes) / 6.0)
	en.mundo.add_child(m)
	return m


func _ready() -> void:
	modelo.scale = Vector3.ONE * tam
	add_child(modelo)
	acompana.position = Vector3(0, 2.6, -1.1)
	acompana.desarmar()
	add_child(acompana)
	acompana.poner_postura("sentado")


## Suma a alguien atrás. Los lugares van de a dos, sobre el lomo y la cola.
func subir(quien: String) -> void:
	var m := Modelo.new(quien)
	var i := pasajeros.size()
	m.position = Vector3(-0.5 if i % 2 else 0.5, 0, 0.75 + (i / 2) * 0.85)
	add_child(m)
	m.desarmar()
	m.poner_postura("sentado")
	pasajeros.append(m)


func rumbo(s: float) -> Vector3:
	var largo := curva.get_baked_length()
	return (curva.sample_baked(minf(largo, s + 1.0)) - curva.sample_baked(maxf(0.0, minf(s, largo - 0.5)))).normalized()


func punto(s: float, x := 0.0, y := 0.0) -> Vector3:
	return curva.sample_baked(clampf(s, 0.0, curva.get_baked_length())) + rumbo(s).cross(Vector3.UP).normalized() * x + Vector3.UP * y


func termino() -> bool:
	return avance >= curva.get_baked_length() - 0.5


## Lo llama el jugador en cada paso.
func mover(m: Dictionary, dt: float) -> void:
	var j := juego.jugador
	_golpe -= dt
	avance += velocidad * dt * (0.55 if _golpe > 0.0 else 1.0)
	costado = clampf(costado + m.mover.x * 9.0 * dt, -ANCHO, ANCHO)
	if m.esquivar and salto <= 0.0:
		vel_salto = 9.5
		juego.sonido.sonar(["esquive"], -8.0, 0.8)
	vel_salto -= 24.0 * dt
	salto = maxf(0.0, salto + vel_salto * dt)
	for e: Array in estorbos:
		if absf(e[0] - avance) < 1.2 and absf(e[1] - costado) < e[3] + 0.9 and salto < e[2] and _golpe <= 0.0:
			_golpe = 1.0
			j.recibir_danio(12.0, j.global_position + rumbo(avance))
			j.sacudir(16.0)
			juego.sonido.sonar(["explosion"], -10.0, 1.2)
	var d := rumbo(avance)
	global_position = punto(avance, costado, salto)
	rotation = Vector3(0, atan2(-d.x, -d.z), 0)
	modelo.rotation.x = clampf(vel_salto * 0.03, -0.25, 0.25) if salto > 0.0 else 0.0
	modelo.animar(dt, velocidad, 15.0)
	acompana.position.y = modelo.piezas.torso.position.y * tam + 0.34 * tam
	for p: Modelo in pasajeros:
		p.position.y = acompana.position.y - 0.1
		p.animar(dt, 0.0, 6.0)
	j.global_position = global_position + global_basis * Vector3(0, acompana.position.y, -0.1)
	j.velocity = d * velocidad
