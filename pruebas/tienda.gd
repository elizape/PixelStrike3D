extends "res://pruebas/base.gd"
## Tienda: compra, billetera, un arma por personaje y cristales que se cobran una sola vez.
## godot --headless --path . --fixed-fps 60 -s pruebas/tienda.gd

func _initialize() -> void:
	apartar()
	_comprar()
	await _nave()
	await _cristales()
	await _arcade()
	devolver()
	terminar()


func _comprar() -> void:
	revisar(Historia.tienda().cristales == 0, "billetera vacía")
	revisar(not Historia.comprar("pistola", "byte"), "sin cristales no compra")
	Historia.sumar_cristales(40)
	revisar(Historia.comprar("pistola", "byte"), "compra la pistola")
	revisar(Historia.tienda().cristales == 25 and Historia.tienda().equipadas == {byte = "pistola"}, "cobra y se la equipa solo a Byte")
	revisar(not Historia.comprar("pistola", "jade"), "no se compra dos veces")
	revisar(not Historia.comprar("fusil", "byte"), "30 > 25: no alcanza")
	Historia.equipar("pistola", "bellum")
	Historia.equipar("", "byte")
	revisar(Historia.tienda().equipadas == {byte = "", bellum = "pistola"}, "cada uno lleva la suya")
	var j := Jugador.new("bellum", "pistola")
	revisar(j.datos.forma == "pistola" and j.datos.nombre == "BELLUM" and j.datos.especial == "MURALLA", "pistola equipada, personaje intacto")
	j.free()
	DirAccess.remove_absolute(Historia.RUTA)
	var vieja := ConfigFile.new()
	vieja.set_value("tienda", "equipada", "escopeta")
	vieja.save(Historia.RUTA)
	revisar(Historia.tienda().equipadas.get("jade") == "escopeta", "lo equipado en la primera tienda se conserva")
	DirAccess.remove_absolute(Historia.RUTA)


func _capitulo(n: int, tramo: int) -> Historia:
	var h := Principal.capitulo_nuevo(n)
	h.tramo = tramo
	h.con_intro = false
	root.add_child(h)
	await esperar(10)
	return h


func _sacar(j: Juego) -> void:
	paused = false
	root.remove_child(j)
	j.free()


func _nave() -> void:
	Historia.equipar("escopeta", "byte")
	Historia.equipar("disco", "jade")
	var h := await _capitulo(5, 0)
	h.estado = Juego.JUGANDO
	paused = false
	revisar(h.jugador.datos.forma == "perdigon" and h.aliados[0].datos.forma == "disco", "en la historia Byte y Jade llevan cada uno la suya")
	h.relevar()
	revisar(h.jugador.clave == "jade" and h.jugador.datos.forma == "disco" and h.aliados[0].datos.forma == "perdigon", "al relevar con TAB cada uno sigue con la suya")
	h.jugador.subir_a_la_nave(AABB())
	revisar(h.jugador.datos.bala == Ajustes.CANON_NAVE.bala and h.jugador.datos.danio == Ajustes.CANON_NAVE.danio, "en la nave dispara el cañón de la nave")
	_sacar(h)


func _cristales() -> void:
	var antes: int = Historia.tienda().cristales
	var primera := 0
	for vuelta in 2:
		var h := await _capitulo(2, 1)
		var hay := h.mundo.get_children().filter(func(n): return n is Objetos.Junta and n.que == "cristal")
		if vuelta == 0:
			primera = hay.size()
			for c in hay:
				h.cobrar(Historia.lugar_de(c.position))
				h.cobrar(Historia.lugar_de(c.position))
			revisar(primera > 0 and Historia.tienda().cristales == antes + primera, "cada cristal suma uno a la billetera (%d)" % primera)
		else:
			revisar(hay.is_empty() and h.cristales == primera, "al volver a entrar no reaparecen y la cuenta sigue")
		_sacar(h)


func _arcade() -> void:
	var antes: int = Historia.tienda().cristales
	var a := Arcade.new()
	root.add_child(a)
	await esperar(5)
	for n in [4, 5]:
		a.oleada = n
		a._descansando = false
		await esperar(2)
	revisar(a.cristales == 4 and Historia.tienda().cristales == antes + 4, "arcade: 1 cristal por oleada y 3 en la quinta")
	_sacar(a)
