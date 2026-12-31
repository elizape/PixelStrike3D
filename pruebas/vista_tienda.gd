extends "res://pruebas/base.gd"
## Captura la tienda y comprueba que el saldo baje al comprar.
## godot --path . --fixed-fps 60 -s pruebas/vista_tienda.gd -- carpeta
## OJO: usa la billetera real; apartá/restaurá historia.cfg si hace falta.

func _initialize() -> void:
	carpeta = OS.get_cmdline_user_args()[0]
	var p: Principal = load("res://principal.tscn").instantiate()
	root.add_child(p)
	await esperar(30)
	p.menu._ir("tienda")
	p.menu.indice = 2
	await esperar(20)
	await foto("tienda_antes")
	p.menu._elegir()
	await esperar(20)
	await foto("tienda_despues")
	terminar()
