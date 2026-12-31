extends "res://pruebas/base.gd"
## Saca las fotos de imagenes/capitulos, que usa el carrusel del menú. Necesita ventana.
## godot --path . --fixed-fps 60 --resolution 1600x900 -s pruebas/fotos_capitulos.gd -- imagenes/capitulos

const TRAMO := [0, 2, 0, 1, 3, 3, 3, 1, 0, 2, 0, 0, 3, 2]      # en qué tramo se ve mejor cada capítulo

func _initialize() -> void:
	carpeta = OS.get_cmdline_user_args()[0]
	for n in range(1, Principal.CAPITULOS + 1):
		var h := Principal.capitulo_nuevo(n)
		h.tramo = TRAMO[n - 1]
		h.con_intro = false
		h.guardar = false
		root.add_child(h)
		await esperar(40)
		h.hud.visible = false
		var j := h.jugador
		var base := Basis(Vector3.UP, j.giro)
		var cam := Camera3D.new()
		cam.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
		cam.fov = 62
		h.add_child(cam)
		cam.look_at_from_position(j.global_position + base * Vector3(1.6, 3.0, 6.5), j.global_position + base * Vector3(0.6, 1.8, -6))
		for i in 4:
			cam.current = true
			await process_frame
		var foto_cap := root.get_texture().get_image()
		foto_cap.resize(1072, 603, Image.INTERPOLATE_LANCZOS)
		foto_cap.save_jpg("%s/%d.jpg" % [carpeta, n], 0.9)
		root.remove_child(h)
		h.queue_free()
		await process_frame
	quit()
