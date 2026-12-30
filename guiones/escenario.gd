class_name Escenario
extends Node3D
## Piezas con las que se arman los mapas: bloques, paredes, texturas de píxeles, autos y horizonte.

var _edificios: Array[StandardMaterial3D] = []
var nave: MeshInstance3D                # la nodriza, a lo lejos


func _ambiente() -> void:
	for i in 4:
		_edificios.append(_material_edificio(i))
	var a := Environment.new()
	a.background_mode = Environment.BG_COLOR
	a.background_color = Color("04323a")
	a.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	a.ambient_light_color = Color("5fb4c0")
	a.ambient_light_energy = 0.55
	a.fog_enabled = true
	a.fog_light_color = Color("0b4a54")
	a.fog_density = 0.013
	a.fog_sky_affect = 0.0
	a.glow_enabled = true
	a.glow_intensity = 0.55
	a.glow_bloom = 0.04
	a.glow_hdr_threshold = 0.85
	var we := WorldEnvironment.new()
	we.environment = a
	add_child(we)
	var luna := DirectionalLight3D.new()
	luna.rotation = Vector3(-1.12, 0.65, 0)
	luna.light_color = Color("a8e4ee")
	luna.light_energy = 0.95
	luna.shadow_enabled = true
	luna.directional_shadow_max_distance = 55.0
	add_child(luna)


# ============================================================================
# Piezas
# ============================================================================
func _color(c: Color, brilla := false) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.roughness = 0.95
	if brilla:
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	return m


func _bloque(centro: Vector3, tam: Vector3, material: Material, solido := false) -> MeshInstance3D:
	var m := MeshInstance3D.new()
	var caja := BoxMesh.new()
	caja.size = tam
	m.mesh = caja
	m.material_override = material
	m.position = centro
	add_child(m)
	if solido:
		pared(centro, tam)
	return m


func pared(centro: Vector3, tam: Vector3) -> StaticBody3D:
	var cuerpo := StaticBody3D.new()
	var forma := CollisionShape3D.new()
	forma.shape = BoxShape3D.new()
	forma.shape.size = tam
	cuerpo.add_child(forma)
	cuerpo.position = centro
	add_child(cuerpo)
	return cuerpo


## Textura de píxeles grandes: un color base con cubitos apenas más claros u oscuros.
func _textura(lado: int, base: Color, ruido: float) -> ImageTexture:
	var img := Image.create(lado, lado, false, Image.FORMAT_RGB8)
	for x in lado:
		for y in lado:
			img.set_pixel(x, y, base.lightened(randf() * ruido) if randf() > 0.5 else base.darkened(randf() * ruido * 2.0))
	img.generate_mipmaps()
	return ImageTexture.create_from_image(img)


func _material_pixel(base: Color, metros: float, ruido := 0.07) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_texture = _textura(32, base, ruido)
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST_WITH_MIPMAPS
	m.uv1_triplanar = true
	m.uv1_world_triplanar = true
	m.uv1_scale = Vector3.ONE / metros
	m.roughness = 0.9
	return m


## Fachada de 16 x 16 ventanas; algunas quedaron con la luz prendida.
func _material_edificio(semilla: int) -> StandardMaterial3D:
	var azar := RandomNumberGenerator.new()
	azar.seed = 40 + semilla
	var pared_ := [Color("0d4650"), Color("123d4c"), Color("0f5058"), Color("1a3a48")][semilla] as Color
	var img := Image.create(128, 128, false, Image.FORMAT_RGB8)
	var luz := Image.create(128, 128, false, Image.FORMAT_RGB8)
	for x in 128:
		for y in 128:
			img.set_pixel(x, y, pared_.darkened(azar.randf() * 0.15))
	for i in 16:
		for j in 16:
			var prendida := azar.randf() < 0.13
			var vidrio := Color("06222c")
			var tono: Color = [Color("ffb347"), Color("35d8d8"), Color("ffd98a")][azar.randi() % 3]
			for x in range(2, 6):
				for y in range(2, 7):
					img.set_pixel(i * 8 + x, j * 8 + y, tono if prendida else vidrio)
					if prendida:
						luz.set_pixel(i * 8 + x, j * 8 + y, tono.darkened(0.15 + 0.1 * (y % 2)))
	var m := StandardMaterial3D.new()
	m.albedo_texture = ImageTexture.create_from_image(img)
	m.emission_enabled = true
	m.emission_texture = ImageTexture.create_from_image(luz)
	m.emission_energy_multiplier = 0.9
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	m.uv1_triplanar = true
	m.uv1_world_triplanar = true
	m.uv1_triplanar_sharpness = 50.0
	m.uv1_scale = Vector3.ONE / 24.0
	return m


func _malla_auto(color: Color) -> ArrayMesh:
	var negro := Color("10161c")
	var v := Voxel.new().caja_redonda(Vector3i(-7, 2, -16), Vector3i(7, 7, 16), color)
	v.caja_redonda(Vector3i(-6, 7, -7), Vector3i(6, 12, 10), color)
	v.pintar(Vector3i(-5, 8, -7), Vector3i(5, 11, -7), Color("0d3b46")).pintar(Vector3i(-5, 8, 10), Vector3i(5, 11, 10), Color("0d3b46"))
	for x in [-6, 6]:
		v.pintar(Vector3i(x, 8, -5), Vector3i(x, 11, 1), Color("0d3b46")).pintar(Vector3i(x, 8, 3), Vector3i(x, 11, 8), Color("0d3b46"))
	for x in [-7, 6]:
		for z in [-12, 8]:
			v.caja(Vector3i(x, 0, z), Vector3i(x + 1, 4, z + 4), negro)
	v.caja(Vector3i(-6, 4, -16), Vector3i(-4, 5, -16), Color("ffe6a8"), true)      # un solo faro anda
	v.caja(Vector3i(4, 4, -16), Vector3i(6, 5, -16), Color("3a3a38"))
	v.caja(Vector3i(-6, 4, 16), Vector3i(-4, 5, 16), Color("c01818"), true).caja(Vector3i(4, 4, 16), Vector3i(6, 5, 16), Color("c01818"), true)
	return v.malla(0.135)


## Silueta de la ciudad, la luna y la nave nodriza de Kratos.
## Siluetas lejanas en anillo. `centro` y `radio` tienen que dejar adentro todo el mapa.
func _horizonte(centro := Vector3.ZERO, radio := 115.0) -> void:
	var azar := RandomNumberGenerator.new()
	azar.seed = 21
	for capa in 2:
		var color := _color([Color("0a4550"), Color("073a44")][capa], true)
		color.disable_fog = true
		for i in 44:
			var ang := i * TAU / 44 + azar.randf() * 0.06
			var alto := azar.randf_range(30, 70) + capa * 22
			var b := _bloque(Vector3(cos(ang), 0, sin(ang)) * (radio + capa * 35) + centro + Vector3.UP * alto / 2,
				Vector3(azar.randf_range(9, 17), alto, 9), color)
			b.rotation.y = -ang + PI / 2
			b.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var luna := Voxel.new()
	for x in range(-9, 10):
		for y in range(-9, 10):
			if x * x + y * y <= 84:
				var crater := Vector2(x - 3, y - 2).length() < 2.6 or Vector2(x + 4, y + 3).length() < 2.0
				luna.caja(Vector3i(x, y, 0), Vector3i(x, y, 0), Color("138080") if crater else Color("1a9a98"), true)
	_lejano(luna.malla(1.5), centro + Vector3(-70, 105, -radio - 50))
	nave = _lejano(malla_nave(), centro + Vector3(75, 100, -radio - 35))


## La nave nodriza: un disco alargado con torres arriba, luces rojas en el borde y el motor abajo.
static func malla_nave() -> ArrayMesh:
	var n := Voxel.new()
	for x in range(-26, 27):
		for z in range(-9, 10):
			var r := Vector2(x / 26.0, z / 9.0).length()
			if r > 1.0:
				continue
			var alto := int((1.0 - r) * 7)
			n.caja(Vector3i(x, -int((1.0 - r) * 3), z), Vector3i(x, alto, z), Color("0a3a46") if (x + z) % 5 else Color("0d4a56"), true)
			if r > 0.86 and x % 4 == 0:
				n.caja(Vector3i(x, 0, z), Vector3i(x, 0, z), Color("ff5a36"), true)
			elif r < 0.7 and (x * 7 + z * 3) % 11 == 0:
				n.caja(Vector3i(x, alto, z), Vector3i(x, alto + 1 + absi(x * z) % 3, z), Color("082e38"), true)
			if r < 0.3:
				n.caja(Vector3i(x, -4, z), Vector3i(x, -3, z), Color("6affff") if r < 0.18 else Color("28c8d0"), true)
	return n.malla(2.0)


func _lejano(malla: ArrayMesh, lugar: Vector3) -> MeshInstance3D:
	var m := MeshInstance3D.new()
	m.mesh = malla
	m.position = lugar
	var material := StandardMaterial3D.new()
	material.vertex_color_use_as_albedo = true
	material.vertex_color_is_srgb = true
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.disable_fog = true
	m.material_override = material
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(m)
	m.look_at(Vector3(0, lugar.y * 0.6, 0), Vector3.UP, true)
	return m


# ============================================================================
# Piezas grandes, para los mapas de la historia. Las cajas se dan por sus bordes.
# ============================================================================
## Piso con la cara de arriba en `y`. Se dibuja en baldosas porque cada malla admite pocas luces.
func piso(x0: float, x1: float, z0: float, z1: float, y: float, material: Material) -> void:
	pared(Vector3((x0 + x1) / 2, y - 0.5, (z0 + z1) / 2), Vector3(x1 - x0, 1, z1 - z0))
	var nx := ceili((x1 - x0) / 9.0)
	var nz := ceili((z1 - z0) / 9.0)
	var tam := Vector3((x1 - x0) / nx, 1.0, (z1 - z0) / nz)
	for i in nx:
		for j in nz:
			_bloque(Vector3(x0 + (i + 0.5) * tam.x, y - 0.5, z0 + (j + 0.5) * tam.z), tam, material)


func caja(x0: float, x1: float, y0: float, y1: float, z0: float, z1: float, material: Material, solida := true) -> MeshInstance3D:
	return _bloque(Vector3((x0 + x1) / 2, (y0 + y1) / 2, (z0 + z1) / 2), Vector3(x1 - x0, y1 - y0, z1 - z0), material, solida)


## Rampa recta. `desde` y `hasta` son los puntos medios de sus bordes, sobre la superficie.
func rampa(desde: Vector3, hasta: Vector3, ancho: float, material: Material) -> void:
	var largo := desde.distance_to(hasta)
	var cuerpo := pared(Vector3.ZERO, Vector3(ancho, 0.6, largo + 0.3))
	cuerpo.look_at_from_position((desde + hasta) / 2.0, hasta)
	cuerpo.position -= cuerpo.basis.y * 0.3
	var n := ceili(largo / 6.0)
	for i in n:
		var m := MeshInstance3D.new()
		m.mesh = BoxMesh.new()
		m.mesh.size = Vector3(ancho, 0.6, (largo + 0.3) / n)
		m.material_override = material
		m.position.z = (i + 0.5 - n / 2.0) * (largo + 0.3) / n
		cuerpo.add_child(m)


func edificio(x0: float, x1: float, z0: float, z1: float, alto: float, desde_y := 0.0) -> void:
	caja(x0, x1, desde_y, alto, z0, z1, _edificios[absi(int(x0 * 3 + z0 * 7)) % 4])
	caja(x0 - 0.2, x1 + 0.2, alto, alto + 0.5, z0 - 0.2, z1 + 0.2, _color(Color("0a2f38")), false)


## Pared invisible: evita que se salte una baranda.
func limite(x0: float, x1: float, y0: float, y1: float, z0: float, z1: float) -> void:
	pared(Vector3((x0 + x1) / 2, (y0 + y1) / 2, (z0 + z1) / 2), Vector3(x1 - x0, y1 - y0, z1 - z0))


func lampara(lugar: Vector3, color: Color, alcance := 11.0, fuerza := 1.8, visible_ := true) -> OmniLight3D:
	var luz := OmniLight3D.new()
	luz.position = lugar
	luz.light_color = color
	luz.omni_range = alcance
	luz.light_energy = fuerza
	luz.visible = visible_
	add_child(luz)
	return luz


## Cartel de neón con letras inventadas. `giro`: hacia dónde mira.
func neon(lugar: Vector3, giro: float, color: Color, ancho := 3.0) -> void:
	var raiz := Node3D.new()
	raiz.position = lugar
	raiz.rotation.y = giro
	add_child(raiz)
	var piezas := [[Vector3.ZERO, Vector3(ancho, 1.0, 0.25), _color(Color("06181e"))]]
	var n := int(ancho / 0.5)
	for k in n:
		piezas.append([Vector3((k - (n - 1) / 2.0) * 0.45, 0, -0.16), Vector3(0.26, [0.6, 0.35, 0.6, 0.2, 0.5][(k * 3 + n) % 5], 0.06), _color(color, true)])
	for p in piezas:
		var m := MeshInstance3D.new()
		m.mesh = BoxMesh.new()
		m.mesh.size = p[1]
		m.position = p[0]
		m.material_override = p[2]
		raiz.add_child(m)


func auto(lugar: Vector3, giro: float, color: Color, vuelco := 0.0) -> void:
	var cuerpo := pared(lugar + Vector3.UP * 0.75, Vector3(2.1, 1.5, 4.5))
	cuerpo.rotation = Vector3(0, giro, vuelco)
	var m := MeshInstance3D.new()
	m.mesh = _malla_auto(color)
	m.position.y = -0.75
	cuerpo.add_child(m)


## Fuego con su luz. Las llamas se mueven solas.
func fogata(lugar: Vector3, tam := 1.0) -> void:
	var luz := lampara(lugar + Vector3.UP * 1.4 * tam, Color("ff7a2a"), 11.0 * tam, 2.6)
	var llamas: Array[MeshInstance3D] = []
	for i in 7:
		var m := _bloque(lugar + Vector3((i % 3 - 1) * 0.4, 0.3 + (i / 3) * 0.45, (i * 5 % 3 - 1) * 0.35) * tam, Vector3.ONE * (0.55 - i * 0.05) * tam,
			_color([Color("ff5a1f"), Color("ff9a2c"), Color("ffd24a")][i / 3], true))
		m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		llamas.append(m)
	var base := luz.light_energy
	var ondea := create_tween().set_loops()
	ondea.tween_method(func(k: float):
		luz.light_energy = base * (1.0 + 0.18 * sin(k * TAU * 3.0) + 0.1 * sin(k * TAU * 7.0))
		for i in llamas.size():
			llamas[i].scale = Vector3.ONE * (1.0 + 0.3 * sin(k * TAU * (2 + i % 3) + i)), 0.0, 1.0, 1.6)


## Tira de focos de colores entre dos puntos. Devuelve los focos, para prenderlos después.
func guirnalda(desde: Vector3, hasta: Vector3) -> Array[MeshInstance3D]:
	var focos: Array[MeshInstance3D] = []
	var n := int(desde.distance_to(hasta) / 0.9)
	for i in n + 1:
		var k := float(i) / n
		var p := desde.lerp(hasta, k) + Vector3.DOWN * sin(k * PI) * 0.9
		focos.append(_bloque(p, Vector3.ONE * 0.2, _color(Color("1a3036"))))
	return focos
