extends "res://pruebas/base.gd"
## El esquive es una vuelta carnero: se hace un ovillo, rueda sobre el piso y termina parado como estaba.
## godot --headless --path . --fixed-fps 60 -s pruebas/esquive.gd

var mando := {mover = Vector2.ZERO, disparar = false, apuntar = false, esquivar = false, especial = false}


func _initialize() -> void:
	for quien: String in Ajustes.PERSONAJES:
		var juego: Juego = Arcade.new()
		juego.personaje = quien
		root.add_child(juego)
		await process_frame
		var j := juego.jugador
		j.bot = func(): return mando
		await esperar(40)
		var m := j.modelo
		var antes := _pose(m)
		var alto_parado := _caja(m).end.y
		var desde := j.global_position
		mando.esquivar = true
		await esperar(1)
		mando.esquivar = false
		var bajo := 9.0
		var alto_medio := 9.0
		for i in 22:
			await esperar(1)
			var c := _caja(m)
			bajo = minf(bajo, c.position.y)
			if i == 10:
				alto_medio = c.size.y
		revisar(alto_medio < alto_parado * 0.75, "%s: a mitad de la vuelta está hecho un ovillo (%.2f de %.2f m)" % [quien, alto_medio, alto_parado])
		revisar(bajo > -0.06, "%s: no se hunde en el piso (%.2f)" % [quien, bajo])
		await esperar(40)
		revisar((j.global_position - desde).length() > 4.0, "%s: avanza lo mismo que antes (%.1f m)" % [quien, (j.global_position - desde).length()])
		var ahora := _pose(m)
		revisar(range(antes.size()).all(func(i): return antes[i].origin.distance_to(ahora[i].origin) < 0.03 and antes[i].basis.x.distance_to(ahora[i].basis.x) < 0.05 and antes[i].basis.y.distance_to(ahora[i].basis.y) < 0.05), "%s: vuelve a quedar parado como antes" % quien)
		juego.free()
		await esperar(2)
	terminar()


func _pose(m: Modelo) -> Array:
	return [m.eje.transform] + m.piezas.values().map(func(p): return p.transform)


func _caja(m: Modelo) -> AABB:
	var todo := AABB()
	for cual in ["torso", "cabeza", "brazo_d", "brazo_i", "pierna_d", "pierna_i"]:
		var p: MeshInstance3D = m.piezas[cual]
		var c: AABB = m.global_transform.affine_inverse() * p.global_transform * p.mesh.get_aabb()
		todo = c if cual == "torso" else todo.merge(c)
	return todo
