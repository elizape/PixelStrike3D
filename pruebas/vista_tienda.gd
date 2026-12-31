extends "res://pruebas/base.gd"
## Captura la tienda y comprueba que el saldo baje al comprar.
## godot --path . --fixed-fps 60 -s pruebas/vista_tienda.gd -- carpeta

func _initialize() -> void:
	apartar()
	Historia.sumar_cristales(100)
	var g := ConfigFile.new()
	g.load(Historia.RUTA)
	g.set_value("historia", "maximo", 15)
	g.save(Historia.RUTA)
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
	p.menu._girar(1)
	p.menu.indice = 0
	await esperar(20)
	await foto("tienda_jade")
	p.menu._ir("personajes")
	await esperar(60)
	await foto("personajes")
	devolver()
	terminar()
