extends "res://pruebas/base.gd"
## Los enemigos apostados ven por encima de los barriles y a la distancia de Ajustes.VISTA, pero no a través de las paredes.
## godot --headless --path . --fixed-fps 60 -s pruebas/deteccion.gd

var h: Historia


func _initialize() -> void:
	h = Principal.capitulo_nuevo(1)
	h.con_intro = false
	h.guardar = false
	root.add_child(h)
	await esperar(10)
	h._cerrar_dialogo()
	await esperar(5)
	revisar(await _despierta(Vector3(1, 6.05, 38.5), Vector3(3, 6.05, 56)), "ve por encima de los barriles, a 17 m")
	revisar(await _despierta(Vector3(3.2, 6.05, 34), Vector3(3.2, 6.05, 63)), "ve a 29 m")
	revisar(not await _despierta(Vector3(3.2, 6.05, 34), Vector3(3.2, 6.05, 74)), "a 40 m no")
	var pared := StaticBody3D.new()
	pared.collision_layer = Bala.MUNDO
	var forma := CollisionShape3D.new()
	forma.shape = BoxShape3D.new()
	forma.shape.size = Vector3(30, 12, 1)
	pared.add_child(forma)
	h.mundo.add_child(pared)
	pared.global_position = Vector3(0, 9, 47)
	revisar(not await _despierta(Vector3(1, 6.05, 38.5), Vector3(1, 6.05, 56)), "a través de una pared no")
	terminar()


func _despierta(enemigo: Vector3, jugador: Vector3) -> bool:
	for e in h.enemigos():
		e.free()
	h.jugador.global_position = jugador
	h.jugador.velocity = Vector3.ZERO
	h.apostar([["raptor", enemigo]])
	await esperar(20)
	return h.enemigos().any(func(e): return not e.dormido)
