class_name Hackeo
extends RefCounted
## Minijuego: repetir una secuencia de W, A, S, D antes de que se acabe el tiempo.

const ACCIONES := {adelante = "W", izquierda = "A", atras = "S", derecha = "D"}

var titulo := "HACKEO"
var secuencia: Array = []
var indice := 0
var segundos := 6.0
var restante := 6.0
var errores := 0
var t_error := 0.0


func _init(largo: int, segundos_: float, titulo_: String) -> void:
	segundos = segundos_
	titulo = titulo_
	for i in largo:
		secuencia.append("")
	_nueva()


func _nueva() -> void:
	for i in secuencia.size():
		secuencia[i] = ACCIONES.keys().pick_random()
	indice = 0
	restante = segundos


func completo() -> bool:
	return indice >= secuencia.size()


## Devuelve true si acertó. Si le erra, empieza de nuevo con la misma secuencia.
func apretar(accion: String) -> bool:
	if accion == secuencia[indice]:
		indice += 1
		return true
	errores += 1
	indice = 0
	t_error = 0.35
	return false


func avanzar(dt: float) -> void:
	t_error = maxf(0.0, t_error - dt)
	restante -= dt
	if restante <= 0.0 and not completo():
		errores += 1
		t_error = 0.35
		_nueva()
