extends SceneTree
## Captura de los cuatro personajes, para revisar los modelos.
func _initialize() -> void:
	var raiz := Node3D.new()
	root.add_child(raiz)
	var x := -5.2
	for t in ["byte", "raptor", "crawler", "zyrak"]:
		for k in 2:
			var m := Modelo.new(t)
			m.position = Vector3(x + k * 1.45, 0, 0)
			m.rotation.y = PI - 0.6 if k == 0 else 0.6
			raiz.add_child(m)
			m.animar(0.3, 3.0, 5.0)
		x += 3.0
	var cam := Camera3D.new()
	cam.position = Vector3(0, 2.2, 9)
	cam.rotation.x = -0.12
	cam.fov = 48
	raiz.add_child(cam)
	var sol := DirectionalLight3D.new()
	sol.rotation = Vector3(-0.8, 0.5, 0)
	raiz.add_child(sol)
	var we := WorldEnvironment.new()
	we.environment = Environment.new()
	we.environment.background_mode = Environment.BG_COLOR
	we.environment.background_color = Color("0c3a42")
	we.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	we.environment.ambient_light_color = Color("a0c0d0")
	we.environment.ambient_light_energy = 0.6
	raiz.add_child(we)
	for i in 5:
		await process_frame
	root.get_texture().get_image().save_png("/tmp/vitrina.png")
	quit()
