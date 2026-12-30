class_name Calle
extends Node3D
## Un cruce de avenidas de Nova Baires, de noche. Todo se arma por código.

const LARGO := 42.0            # del centro a cada barricada
const ANCHO := 9.0             # media calzada
const VEREDA := 4.5
const BORDE := ANCHO + VEREDA  # donde empiezan los edificios
const ENTRADAS := [Vector3(38, 0, 0), Vector3(-38, 0, 0), Vector3(0, 0, 38), Vector3(0, 0, -38),
	Vector3(22, 0, 5), Vector3(-22, 0, -5), Vector3(5, 0, -22), Vector3(-5, 0, 22)]

var _edificios: Array[StandardMaterial3D] = []


func _ready() -> void:
	_ambiente()
	for i in 4:
		_edificios.append(_material_edificio(i))
	_suelo()
	_manzanas()
	_barricadas()
	_faroles()
	_autos()
	_horizonte()


func _ambiente() -> void:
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


# ============================================================================
# La calle
# ============================================================================
func _suelo() -> void:
	var asfalto := _material_pixel(Color("17333c"), 4.0)
	var vereda := _material_pixel(Color("2b5660"), 3.0)
	var piso := pared(Vector3(0, -0.5, 0), Vector3(140, 1, 140))
	piso.name = "Piso"
	# En baldosas: cada malla admite pocas luces a la vez
	for x in range(-7, 8):
		for z in range(-7, 8):
			if absi(x) <= 1 or absi(z) <= 1:
				_bloque(Vector3(x * 9.0, -0.1, z * 9.0), Vector3(9, 0.2, 9), asfalto)
	var linea := _color(Color("1fb5b5"))
	var i := 12.5
	while i < 60.0:
		for s in [-1, 1]:
			_bloque(Vector3(i * s, 0.012, 0), Vector3(3, 0.02, 0.3), linea)
			_bloque(Vector3(0, 0.012, i * s), Vector3(0.3, 0.02, 3), linea)
		i += 6.0
	var senda := _color(Color("7fb3b8"))
	for k in range(-4, 5):
		for s in [-1, 1]:
			_bloque(Vector3(k * 1.9, 0.01, s * (ANCHO + 1.4)), Vector3(0.9, 0.02, 2.2), senda)
			_bloque(Vector3(s * (ANCHO + 1.4), 0.01, k * 1.9), Vector3(2.2, 0.02, 0.9), senda)
	for sx in [-1, 1]:
		for sz in [-1, 1]:
			for t in 6:                      # veredas a lo largo de las dos avenidas
				var a := BORDE + 4.5 + t * 9.0
				_bloque(Vector3(sx * a, 0.0, sz * (ANCHO + VEREDA / 2)), Vector3(9, 0.16, VEREDA), vereda)
				_bloque(Vector3(sx * (ANCHO + VEREDA / 2), 0.0, sz * a), Vector3(VEREDA, 0.16, 9), vereda)
			_bloque(Vector3(sx * (ANCHO + VEREDA / 2), 0.0, sz * (ANCHO + VEREDA / 2)), Vector3(VEREDA, 0.16, VEREDA), vereda)


func _manzanas() -> void:
	var azar := RandomNumberGenerator.new()
	azar.seed = 7
	for sx in [-1, 1]:
		for sz in [-1, 1]:
			for i in 5:
				for j in 5:
					if i > 0 and j > 0:
						continue             # solo los que dan a la calle
					var alto := azar.randf_range(10, 30) if i + j < 3 else azar.randf_range(18, 40)
					var c := Vector3(sx * (BORDE + 5.5 + i * 11.0), alto / 2, sz * (BORDE + 5.5 + j * 11.0))
					var material := _edificios[azar.randi() % 4]
					_bloque(c, Vector3(10.6, alto, 10.6), material, true)
					_bloque(c + Vector3.UP * (alto / 2 + 0.3), Vector3(11, 0.6, 11), _color(Color("0a2f38")))
					_frente(c, sx, sz, i, j, azar)
			# el hueco entre un edificio y otro no es un pasaje
			pared(Vector3(sx * (BORDE + 27), 5, sz * (BORDE + 5.5)), Vector3(54, 10, 10.4))
			pared(Vector3(sx * (BORDE + 5.5), 5, sz * (BORDE + 27)), Vector3(10.4, 10, 54))


## Planta baja: persiana, toldo o cartel de neón.
func _frente(c: Vector3, sx: int, sz: int, i: int, j: int, azar: RandomNumberGenerator) -> void:
	var neones := [Color("ff4fb4"), Color("28e0e0"), Color("ffb02e"), Color("7dff6a")]
	for eje in 2:
		if (eje == 0 and j > 0) or (eje == 1 and i > 0):
			continue
		var afuera := Vector3(0, 0, -sz) if eje == 0 else Vector3(-sx, 0, 0)
		var lado := Vector3(1, 0, 0) if eje == 0 else Vector3(0, 0, 1)
		var base := Vector3(c.x, 0, c.z) + afuera * 5.35
		_bloque(base + Vector3.UP * 1.6, (lado * 9.4 + Vector3.UP * 3.2 + afuera.abs() * 0.2), _color(Color("0a262e")))
		for k in 3:
			var persiana := Color("1d5560") if azar.randf() < 0.7 else Color("6b3a2a")
			_bloque(base + lado * (k - 1) * 3.1 + Vector3.UP * 1.3, lado * 2.6 + Vector3.UP * 2.5 + afuera.abs() * 0.34, _color(persiana))
		if azar.randf() < 0.65:
			var neon: Color = neones[azar.randi() % 4]
			var alto := azar.randf_range(4.2, 6.0)
			var donde := base + lado * azar.randf_range(-3, 3) + Vector3.UP * alto + afuera * 0.5
			_bloque(donde, lado * 2.6 + Vector3.UP * 1.0 + afuera.abs() * 0.3, _color(Color("06181e")))
			for k in 5:                      # letras que nadie sabe leer
				_bloque(donde + lado * (k - 2) * 0.45 + afuera * 0.18,
					lado * 0.26 + Vector3.UP * [0.6, 0.35, 0.6, 0.2, 0.5][(k + i + j) % 5] + afuera.abs() * 0.06, _color(neon, true))


func _barricadas() -> void:
	var cemento := _material_pixel(Color("3d6670"), 2.0)
	for d in [Vector3(1, 0, 0), Vector3(-1, 0, 0), Vector3(0, 0, 1), Vector3(0, 0, -1)]:
		var lado := Vector3(absf(d.z), 0, absf(d.x))
		pared(d * (LARGO + 1.0) + Vector3.UP * 5, lado * BORDE * 2 + Vector3.UP * 10 + d.abs() * 1.6)
		for k in range(-4, 5):
			var p: Vector3 = d * (LARGO + 0.6) + lado * k * 3.0
			_bloque(p + Vector3.UP * 0.35, lado * 2.8 + Vector3.UP * 0.7 + d.abs() * 1.1, cemento)
			_bloque(p + Vector3.UP * 1.0, lado * 2.8 + Vector3.UP * 0.7 + d.abs() * 0.5, cemento)
			if k % 2 == 0:
				_bloque(p + Vector3.UP * 1.5, Vector3(0.3, 0.3, 0.3), _color(Color("ff4a30"), true))
		var luz := OmniLight3D.new()
		luz.position = d * (LARGO - 1.5) + Vector3.UP * 2.5
		luz.light_color = Color("ff5030")
		luz.omni_range = 9
		luz.light_energy = 1.4
		add_child(luz)


func _faroles() -> void:
	var metal := _color(Color("0c3038"))
	for a in [16.0, 32.0]:
		for s in [-1, 1]:
			for donde in [Vector3(a * s, 0, (ANCHO + 0.8) * s), Vector3((ANCHO + 0.8) * -s, 0, a * s)]:
				var p: Vector3 = donde
				var al_centro := Vector3(0, 0, -signf(p.z)) if absf(p.x) > absf(p.z) else Vector3(-signf(p.x), 0, 0)
				_bloque(p + Vector3.UP * 3, Vector3(0.22, 6, 0.22), metal)
				pared(p + Vector3.UP * 2, Vector3(0.3, 4, 0.3))
				_bloque(p + al_centro * 1.1 + Vector3.UP * 6, al_centro.abs() * 2.4 + Vector3(0.18, 0.18, 0.18), metal)
				_bloque(p + al_centro * 2.0 + Vector3.UP * 5.85, Vector3(0.7, 0.14, 0.7), _color(Color("ffd9a0"), true))
				var luz := OmniLight3D.new()
				luz.position = p + al_centro * 2.0 + Vector3.UP * 5.2
				luz.light_color = Color("ffc27a")
				luz.omni_range = 12
				luz.light_energy = 1.9
				add_child(luz)


## Autos abandonados: la cobertura del nivel.
func _autos() -> void:
	var colores := [Color("a33a2e"), Color("2a7f8c"), Color("c08a2c"), Color("56607a")]
	var mallas: Array[ArrayMesh] = []
	for c in colores:
		mallas.append(_malla_auto(c))
	var lugares := [[15, -5, 0.2], [24, 4, 1.4], [-14, 5, -0.25], [-26, -3, 1.8], [5, 17, 1.4], [-4, 27, 0.4],
		[-5, -16, 1.7], [4, -27, -0.3], [-33, 5, 0.1], [33, -5, 3.0]]
	for i in lugares.size():
		var l: Array = lugares[i]
		var cuerpo := pared(Vector3(l[0], 0.75, l[1]), Vector3(2.1, 1.5, 4.5))
		cuerpo.rotation.y = l[2]
		var m := MeshInstance3D.new()
		m.mesh = mallas[i % 4]
		m.position.y = -0.75
		cuerpo.add_child(m)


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
func _horizonte() -> void:
	var azar := RandomNumberGenerator.new()
	azar.seed = 21
	for capa in 2:
		var color := _color([Color("0a4550"), Color("073a44")][capa], true)
		color.disable_fog = true
		for i in 44:
			var ang := i * TAU / 44 + azar.randf() * 0.06
			var alto := azar.randf_range(30, 70) + capa * 22
			var b := _bloque(Vector3(cos(ang), 0, sin(ang)) * (115 + capa * 35) + Vector3.UP * alto / 2,
				Vector3(azar.randf_range(9, 17), alto, 9), color)
			b.rotation.y = -ang + PI / 2
			b.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var luna := Voxel.new()
	for x in range(-9, 10):
		for y in range(-9, 10):
			if x * x + y * y <= 84:
				var crater := Vector2(x - 3, y - 2).length() < 2.6 or Vector2(x + 4, y + 3).length() < 2.0
				luna.caja(Vector3i(x, y, 0), Vector3i(x, y, 0), Color("138080") if crater else Color("1a9a98"), true)
	_lejano(luna.malla(1.5), Vector3(-70, 105, -165))
	var nave := Voxel.new()
	for x in range(-26, 27):
		for z in range(-9, 10):
			var r := Vector2(x / 26.0, z / 9.0).length()
			if r <= 1.0:
				nave.caja(Vector3i(x, 0, z), Vector3i(x, int((1.0 - r) * 7), z), Color("062a33"), true)
				if r > 0.86 and x % 4 == 0:
					nave.caja(Vector3i(x, 0, z), Vector3i(x, 0, z), Color("ff5a36"), true)
	_lejano(nave.malla(2.0), Vector3(75, 100, -150))


func _lejano(malla: ArrayMesh, lugar: Vector3) -> void:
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
