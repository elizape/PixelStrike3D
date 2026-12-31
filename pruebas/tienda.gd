extends "res://pruebas/base.gd"
## Tienda: compra, billetera, equipar y que el arma cambie el disparo.
## godot --headless --path . -s pruebas/tienda.gd

func _initialize() -> void:
	var apartado := PackedByteArray()
	var habia := FileAccess.file_exists(Historia.RUTA)
	if habia:
		apartado = FileAccess.get_file_as_bytes(Historia.RUTA)
		DirAccess.remove_absolute(Historia.RUTA)
	_probar()
	DirAccess.remove_absolute(Historia.RUTA)
	if habia:
		FileAccess.open(Historia.RUTA, FileAccess.WRITE).store_buffer(apartado)
	terminar()


func _probar() -> void:
	revisar(Historia.tienda().cristales == 0, "billetera vacía")
	revisar(not Historia.comprar("pistola"), "sin cristales no compra")
	Historia.sumar_cristales(40)
	revisar(Historia.comprar("pistola"), "compra la pistola")
	revisar(Historia.tienda().cristales == 25 and Historia.tienda().equipada == "pistola", "cobra y equipa")
	revisar(not Historia.comprar("pistola"), "no se compra dos veces")
	revisar(not Historia.comprar("fusil"), "30 > 25: no alcanza")
	var j := Jugador.new("bellum")
	revisar(j.datos.forma == "pistola" and j.datos.nombre == "BELLUM" and j.datos.especial == "MURALLA", "pistola equipada, personaje intacto")
	Historia.equipar("")
	revisar(Jugador.new("bellum").datos.forma == "perdigon", "arma propia al desequipar")
