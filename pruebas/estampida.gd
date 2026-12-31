extends "res://pruebas/base.gd"
## Retroceder más allá de la línea roja no alcanza: los Zyraks de la estampida siguen y buscan al jugador, sin amontonarse.
## godot --headless --path . --fixed-fps 60 -s pruebas/estampida.gd

func _initialize() -> void:
	for caso: Array in [[3, Mapa3.filas(Mapa3.ARRIBA), Vector3(0, 12.05, -92)],
			[4, [-9.0, -4.5, 0.0, 4.5, 9.0].map(func(x): return [Vector3(x, 0.05, -112), Vector3(x, 0.05, -64)]), Vector3(0, 0.05, -56)]]:
		await _probar(caso[0], caso[1], caso[2])
	terminar()


func _probar(numero: int, filas: Array, atras: Vector3) -> void:
	var h := Principal.capitulo_nuevo(numero)
	h.con_intro = false
	h.guardar = false
	root.add_child(h)
	await esperar(10)
	h._cerrar_dialogo()
	await esperar(5)
	for e in h.enemigos():
		e.free()
	for x: Aliado in h.aliados.duplicate():                # que no los mate Jade
		x.process_mode = Node.PROCESS_MODE_DISABLED
	var maximo := 0
	var cerca := 999.0
	h.estampida(12.0, filas, 0.8)
	for i in 60 * 14:
		h.jugador.vida = 100.0
		h.jugador.global_position = atras
		h.jugador.velocity = Vector3.ZERO
		await esperar(1)
		var zyraks := h.enemigos().filter(func(e): return e.tipo == "zyrak")
		maximo = maxi(maximo, zyraks.size())
		for z in zyraks:
			cerca = minf(cerca, z.global_position.distance_to(atras))
	revisar(cerca < 3.0, "capítulo %d: alcanzan al que retrocede (llegaron a %.1f m)" % [numero, cerca])
	revisar(h.quedan() > 0, "capítulo %d: no desaparecen (quedan %d)" % [numero, h.quedan()])
	revisar(maximo <= Ajustes.ESTAMPIDA_SUELTOS + 8, "capítulo %d: no se amontonan (máximo %d)" % [numero, maximo])
	h.queue_free()
	await esperar(3)
