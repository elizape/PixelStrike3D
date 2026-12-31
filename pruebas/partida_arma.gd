extends "res://pruebas/base.gd"
## Compra un arma en la tienda y entra a arcade e historia: el jugador tiene que llevarla.
## godot --headless --path . --fixed-fps 60 -s pruebas/partida_arma.gd   (usa la billetera real: apartá historia.cfg)

func _initialize() -> void:
	Historia.sumar_cristales(100)
	var p: Principal = load("res://principal.tscn").instantiate()
	root.add_child(p)
	await esperar(20)
	p.menu._ir("tienda")
	p.menu.indice = 3                       # escopeta
	p.menu._elegir()
	revisar(Historia.tienda().equipada == "escopeta", "comprar equipa")
	p.menu._ir("inicio")
	p.jugar_arcade("byte")
	await esperar(20)
	var j: Jugador = p.modo.jugador
	revisar(j.datos.perdigones == 6 and j.datos.forma == "perdigon", "arcade: Byte dispara con la escopeta")
	revisar(j.datos.nombre == "BYTE HUNTER", "sigue siendo Byte")
	terminar()
