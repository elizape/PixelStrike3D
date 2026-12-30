class_name Interactivo
extends Node3D
## Algo que se usa con E cuando el jugador está cerca. Lo que hace se pasa en `al_usar`.

var texto := "usar"
var radio := 2.4
var activo := true
var usos := 0
var una_vez := true
var al_usar := Callable()


static func crear(padre: Node, lugar: Vector3, que: String, hacer: Callable, se_repite := false) -> Interactivo:
	var i := Interactivo.new()
	i.texto = que
	i.al_usar = hacer
	i.una_vez = not se_repite
	i.position = lugar
	i.add_to_group("usables")
	padre.add_child(i)
	return i


func usar() -> void:
	usos += 1
	if una_vez:
		activo = false
	al_usar.call()
