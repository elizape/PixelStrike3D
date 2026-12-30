extends SceneTree
## Saca las fotos de los personajes que no tienen sprite 2D: godot --path . -s pruebas/retratos.gd
## [modelo, nombre del retrato, tamaño, altura]
const LISTA := [["bellum", "bellum"], ["ferox", "ferox"], ["civil_2", "vecina"], ["tuk", "tuk", 0.85, 0.1], ["iri", "iri", 0.85, 0.1], ["mon", "mon", 0.85, 0.1],
	["vecino", "vecino", 0.85, 0.1], ["guardia", "guardia", 0.85, 0.1], ["drax", "drax", 0.72, 0.18], ["sarn", "sarn", 0.72, 0.18], ["oru", "oru", 0.62, 0.62], ["sombra", "sombra", 0.95, 0.0],
	["brandt", "brandt", 0.95, 0.0], ["klein", "klein", 0.9, 0.05], ["skarn", "skarn", 0.85, 0.05], ["malgar", "malgar", 0.72, 0.2], ["vieja", "vieja", 0.95, 0.0], ["demonio", "demonio", 0.9, 0.0], ["demonio_2", "demonio_2", 0.9, 0.0], ["civil_1", "civil_1", 0.95, 0.0], ["civil_2", "civil_2", 0.95, 0.0], ["civil_3", "civil_3", 0.95, 0.0]]


func _initialize() -> void:
	var vista := SubViewport.new()
	vista.size = Vector2i(112, 112)
	vista.transparent_bg = true
	vista.own_world_3d = true
	vista.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(vista)
	var cam := Camera3D.new()
	vista.add_child(cam)
	cam.position = Vector3(0, 1.62, -2.4)
	cam.rotation.y = PI
	cam.fov = 26
	var sol := DirectionalLight3D.new()
	sol.rotation = Vector3(-0.6, PI + 0.5, 0)
	sol.light_energy = 1.3
	vista.add_child(sol)
	var we := WorldEnvironment.new()
	we.environment = Environment.new()
	we.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	we.environment.ambient_light_color = Color.WHITE
	we.environment.ambient_light_energy = 0.5
	vista.add_child(we)
	for par in LISTA:
		var m := Modelo.new(par[0])
		m.rotation.y = -0.45
		if par.size() > 2:
			m.scale = Vector3.ONE * par[2]
			m.position.y = par[3]
		vista.add_child(m)
		for i in 4:
			await process_frame
		vista.get_texture().get_image().save_png("res://imagenes/retrato_%s.png" % par[1])
		m.free()
	quit()
