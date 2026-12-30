class_name Escenario
extends Node3D
## Piezas con las que se arman los mapas: bloques, paredes, texturas de píxeles, autos y horizonte.

const EDIFICIOS := [Color("0d4650"), Color("123d4c"), Color("0f5058"), Color("1a3a48")]

var entorno_mapa: Environment
var sol: DirectionalLight3D
var calientes: Array[AABB] = []        # donde se quema el que pisa
var _edificios: Array[StandardMaterial3D] = []
var nave: MeshInstance3D                # la nodriza, a lo lejos


## `d` cambia lo que haga falta: fondo, ambiente, energia, niebla, densidad, luz, fuerza, giro, edificios.
func _ambiente(d := {}) -> void:
	for i in 4:
		_edificios.append(_material_edificio(i, d.get("edificios", EDIFICIOS)))
	var a := Environment.new()
	a.background_mode = Environment.BG_COLOR
	a.background_color = d.get("fondo", Color("04323a"))
	a.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	a.ambient_light_color = d.get("ambiente", Color("5fb4c0"))
	a.ambient_light_energy = d.get("energia", 0.55)
	a.fog_enabled = true
	a.fog_light_color = d.get("niebla", Color("0b4a54"))
	a.fog_density = d.get("densidad", 0.013)
	a.fog_sky_affect = 0.0
	a.glow_enabled = true
	a.glow_intensity = 0.55
	a.glow_bloom = 0.04
	a.glow_hdr_threshold = 0.85
	var we := WorldEnvironment.new()
	we.environment = a
	add_child(we)
	entorno_mapa = a
	var luna := DirectionalLight3D.new()
	luna.rotation = d.get("giro", Vector3(-1.12, 0.65, 0))
	luna.light_color = d.get("luz", Color("a8e4ee"))
	luna.light_energy = d.get("fuerza", 0.95)
	luna.shadow_enabled = true
	luna.directional_shadow_max_distance = 55.0
	add_child(luna)
	sol = luna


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
func _material_edificio(semilla: int, colores: Array = EDIFICIOS) -> StandardMaterial3D:
	var azar := RandomNumberGenerator.new()
	azar.seed = 40 + semilla
	var pared_ := colores[semilla] as Color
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
func _horizonte(centro := Vector3.ZERO, radio := 115.0, tonos := [Color("0a4550"), Color("073a44")], con_nave := true, astro := Color("1a9a98")) -> void:
	var azar := RandomNumberGenerator.new()
	azar.seed = 21
	for capa in 2:
		var color := _color(tonos[capa], true)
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
				luna.caja(Vector3i(x, y, 0), Vector3i(x, y, 0), astro.darkened(0.15) if crater else astro, true)
	_lejano(luna.malla(1.5), centro + Vector3(-70, 105, -radio - 50))
	if con_nave:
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


## Se llama cuando ya se calcularon los caminos: acá se mueve lo que tapa un hueco más adelante.
func listo() -> void:
	pass


## Cielo en franjas de colores, de abajo hacia arriba, como los fondos del 2D.
func boveda(colores: Array, centro := Vector3.ZERO, radio := 420.0, alto := 420.0) -> void:
	var img := Image.create(1, colores.size() * 4, false, Image.FORMAT_RGB8)
	for i in colores.size() * 4:
		var k := i / 4
		var c: Color = colores[k]
		var otro: Color = colores[mini(k + 1, colores.size() - 1)]
		img.set_pixel(0, colores.size() * 4 - 1 - i, c.lerp(otro, (i % 4) / 4.0))
	var m := _color(Color.WHITE, true)
	m.albedo_texture = ImageTexture.create_from_image(img)
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	m.cull_mode = BaseMaterial3D.CULL_FRONT
	m.disable_fog = true
	var c := MeshInstance3D.new()
	c.mesh = CylinderMesh.new()
	c.mesh.top_radius = radio
	c.mesh.bottom_radius = radio
	c.mesh.height = alto
	c.mesh.cap_bottom = false
	c.mesh.radial_segments = 32
	c.material_override = m
	c.position = centro + Vector3.UP * alto * 0.42
	c.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(c)


## Disco lejano: un sol, una luna o un planeta.
func astro(lugar: Vector3, radio: int, color: Color, cubo := 3.0, manchas := 0.0) -> MeshInstance3D:
	var v := Voxel.new()
	for x in range(-radio, radio + 1):
		for y in range(-radio, radio + 1):
			if x * x + y * y <= radio * radio + radio * 0.6:
				var c := color.darkened(manchas) if sin(x * 0.9 + y * 0.5) + cos(y * 0.8 - x * 0.3) > 1.0 else color
				v.caja(Vector3i(x, y, 0), Vector3i(x, y, 0), c, true, 0.0)
	return _lejano(v.malla(cubo), lugar)


# ============================================================================
# Zonas con otra luz: adentro de un túnel no se ve igual que en la calle
# ============================================================================
var _zonas: Array = []                 # [AABB, {ambiente, energia, niebla, densidad, sol}]
var _base: Dictionary = {}


func zona(caja_: AABB, d: Dictionary) -> void:
	if _base.is_empty():
		_base = {ambiente = entorno_mapa.ambient_light_color, energia = entorno_mapa.ambient_light_energy, niebla = entorno_mapa.fog_light_color,
			densidad = entorno_mapa.fog_density, sol = sol.light_energy, fondo = entorno_mapa.background_color}
	_zonas.append([caja_, d])


func _process(dt: float) -> void:
	if _zonas.is_empty() or not get_viewport().get_camera_3d():
		return
	var donde := get_viewport().get_camera_3d().global_position
	var meta := _base.duplicate()
	for z: Array in _zonas:
		if z[0].has_point(donde):
			meta.merge(z[1], true)
	var k := 1.0 - exp(-4.0 * dt)
	entorno_mapa.ambient_light_color = entorno_mapa.ambient_light_color.lerp(meta.ambiente, k)
	entorno_mapa.ambient_light_energy = lerpf(entorno_mapa.ambient_light_energy, meta.energia, k)
	entorno_mapa.fog_light_color = entorno_mapa.fog_light_color.lerp(meta.niebla, k)
	entorno_mapa.background_color = meta.fondo
	entorno_mapa.fog_density = lerpf(entorno_mapa.fog_density, meta.densidad, k)
	sol.light_energy = lerpf(sol.light_energy, meta.sol, k)


# ============================================================================
# Interiores y clima
# ============================================================================
## Habitación con piso, techo y paredes. `puertas`: [[lado, centro, ancho]…] con lado n, s, e, o;
## el centro es la x (n y s) o la z (e y o).
func cuarto(x0: float, x1: float, z0: float, z1: float, y: float, alto: float, suelo: Material, muro: Material, puertas := [], techo: Material = null, alto_puerta := 3.6) -> void:
	piso(x0, x1, z0, z1, y, suelo)
	if techo:
		limite(x0, x1, y + alto, y + alto + 0.5, z0, z1)
		var nx := ceili((x1 - x0) / 14.0)
		var nz := ceili((z1 - z0) / 14.0)
		for i in nx * nz:
			var a0 := x0 + (x1 - x0) * (i % nx) / nx
			var b0 := z0 + (z1 - z0) * (i / nx) / nz
			caja(a0, a0 + (x1 - x0) / nx, y + alto, y + alto + 0.5, b0, b0 + (z1 - z0) / nz, techo, false)
	for lado in ["n", "s", "e", "o"]:
		var de := x0 if lado in ["n", "s"] else z0
		var a := x1 if lado in ["n", "s"] else z1
		var huecos := puertas.filter(func(p): return p[0] == lado)
		huecos.sort_custom(func(p, q): return p[1] < q[1])
		var desde := de
		for h: Array in huecos:
			_muro(lado, desde, h[1] - h[2] / 2.0, y - 0.5, y + alto, x0, x1, z0, z1, muro)
			if alto > alto_puerta + 0.1:
				_muro(lado, h[1] - h[2] / 2.0, h[1] + h[2] / 2.0, y + alto_puerta, y + alto, x0, x1, z0, z1, muro)
			desde = h[1] + h[2] / 2.0
		_muro(lado, desde, a, y - 0.5, y + alto, x0, x1, z0, z1, muro)


func _muro(lado: String, de: float, a: float, y0: float, y1: float, x0: float, x1: float, z0: float, z1: float, muro: Material) -> void:
	if a - de < 0.05:
		return
	var n := ceili((a - de) / 12.0)                       # en partes: cada malla admite pocas luces
	for i in n:
		var p := de + (a - de) * i / n
		var q := de + (a - de) * (i + 1) / n
		match lado:
			"n": caja(p, q, y0, y1, z0, z0 + 0.5, muro)
			"s": caja(p, q, y0, y1, z1 - 0.5, z1, muro)
			"e": caja(x1 - 0.5, x1, y0, y1, p, q, muro)
			"o": caja(x0, x0 + 0.5, y0, y1, p, q, muro)


## Ciudad a partir de un plano de letras: cada letra es un cuadrado de `lado` metros. `#` es edificio y el
## resto, calle. `suelos`: letra -> material (null = sin piso). Devuelve el centro de cada letra que no es # ni punto.
func plano(filas: Array, lado: float, origen: Vector3, suelos: Dictionary, altos := [8.0, 18.0]) -> Dictionary:
	var ancho: int = filas[0].length()
	var hechas := {}
	var lugares := {}
	for f in filas.size():
		for c in ancho:
			var que: String = filas[f][c]
			if que not in "#.":
				lugares.get_or_add(que, []).append(origen + Vector3((c + 0.5) * lado, 0, (f + 0.5) * lado))
			if hechas.has(Vector2i(c, f)):
				continue
			var es: String = que if que in suelos or que == "#" else "."
			var igual := func(x: int, y: int) -> bool:
				if y >= filas.size() or x >= ancho or hechas.has(Vector2i(x, y)):
					return false
				var q: String = filas[y][x]
				return (q if q in suelos or q == "#" else ".") == es
			var tope := 3 if es == "#" else 8
			var w := 1
			while w < tope and igual.call(c + w, f):
				w += 1
			var h := 1
			while h < tope and range(w).all(func(i): return igual.call(c + i, f + h)):
				h += 1
			for i in w * h:
				hechas[Vector2i(c + i % w, f + i / w)] = true
			var a := origen + Vector3(c, 0, f) * lado
			var b := origen + Vector3(c + w, 0, f + h) * lado
			if es != "#":
				if suelos[es]:
					piso(a.x, b.x, a.z, b.z, origen.y, suelos[es])
				continue
			var hay_calle := false
			for y in range(maxi(0, f - 2), mini(filas.size(), f + h + 2)):
				hay_calle = hay_calle or range(maxi(0, c - 2), mini(ancho, c + w + 2)).any(func(x): return filas[y][x] != "#")
			if hay_calle:
				edificio(a.x, b.x, a.z, b.z, origen.y + lerpf(altos[0], altos[1], float(hash(Vector2i(c, f)) % 100) / 100.0), origen.y)
	return lugares


## Puesto de feria: mostrador, toldo y una lámpara.
func puesto(lugar: Vector3, giro: float, color: Color, cerrado := false) -> void:
	var raiz := Node3D.new()
	raiz.position = lugar
	raiz.rotation.y = deg_to_rad(giro)
	add_child(raiz)
	var madera := _material_pixel(Color("5a4030"), 1.2, 0.14)
	var partes := [[Vector3(0, 0.55, -0.6), Vector3(3.0, 1.1, 0.7), madera, true], [Vector3(0, 2.75, 0), Vector3(3.5, 0.16, 2.6), _color(color), false], [Vector3(0, 2.6, -1.35), Vector3(3.5, 0.4, 0.1), _color(color.lightened(0.3)), false]]
	for x in [-1.5, 1.5]:
		for z in [-1.0, 1.0]:
			partes.append([Vector3(x, 1.35, z), Vector3(0.12, 2.7, 0.12), madera, false])
	for i in 5:
		partes.append([Vector3(-1.2 + i * 0.6, 1.25, -0.6), Vector3(0.35, 0.3, 0.4), _color([Color("7affb0"), Color("ff8a5a"), Color("ffd98a"), Color("c88aff")][(i + int(lugar.x)) % 4], i % 2 == 0), false])
	if cerrado:
		partes.append([Vector3(0, 1.3, 0.2), Vector3(3.1, 2.6, 1.9), _material_pixel(color.darkened(0.55), 1.2, 0.12), true])
	for p: Array in partes:
		var m := _bloque(p[0], p[1], p[2], false)
		m.reparent(raiz, false)
		if p[3]:
			var cuerpo := pared(Vector3.ZERO, p[1])
			cuerpo.reparent(raiz, false)
			cuerpo.position = p[0]
	lampara(lugar + Vector3(0, 2.3, 0), color.lightened(0.4), 6.0, 1.3)


## Letras talladas en una pared. `giro` en grados: hacia dónde miran.
func letrero(lugar: Vector3, giro: float, texto: String, color: Color, tam := 0.4) -> Label3D:
	var l := Label3D.new()
	l.text = texto
	l.font = load("res://imagenes/fuente.ttf")
	l.font_size = 48
	l.outline_size = 0
	l.pixel_size = tam / 48.0
	l.modulate = color
	l.position = lugar
	l.rotation.y = deg_to_rad(giro)
	add_child(l)
	return l


## Montón de bultos: escombros, raíces, piedras. Solo decoran, salvo que `solido` sea mayor que 0.
func bultos(lugar: Vector3, abre: Vector3, cuantos: int, tam: float, material: Material, semilla := 1, solido := false) -> void:
	var azar := RandomNumberGenerator.new()
	azar.seed = semilla
	for i in cuantos:
		var p := lugar + Vector3(azar.randf_range(-abre.x, abre.x), azar.randf_range(0, abre.y), azar.randf_range(-abre.z, abre.z))
		var b := _bloque(p, Vector3(azar.randf_range(0.6, 1.4), azar.randf_range(0.5, 1.2), azar.randf_range(0.6, 1.4)) * tam, material, false)
		b.rotation = Vector3(azar.randf() * 0.7, azar.randf() * TAU, azar.randf() * 0.7)
	if solido:
		pared(lugar + Vector3.UP * (abre.y + tam) / 2.0, Vector3(abre.x * 2 + tam, abre.y + tam, abre.z * 2 + tam))


func agua(x0: float, x1: float, z0: float, z1: float, y: float, color := Color(0.1, 0.35, 0.5, 0.55)) -> MeshInstance3D:
	var codigo := Shader.new()
	codigo.code = """shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_disabled, specular_disabled;
uniform vec4 tono : source_color;
uniform float brillo = 0.0;
varying vec3 lugar;
void vertex() { lugar = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	vec2 p = floor(lugar.xz * 2.0) / 2.0;
	float o = sin(p.x * 1.3 + TIME * 1.1) + sin(p.y * 1.7 - TIME * 0.9) + sin((p.x + p.y) * 0.8 + TIME * 0.6);
	float cresta = step(1.7, o);
	ALBEDO = tono.rgb * (0.85 + 0.12 * o) + vec3(0.25) * cresta * tono.a;
	EMISSION = tono.rgb * brillo * (0.8 + 0.25 * o);
	ROUGHNESS = 0.35;
	ALPHA = tono.a + 0.12 * cresta;
}"""
	var m := ShaderMaterial.new()
	m.shader = codigo
	m.set_shader_parameter("tono", color)
	var a := MeshInstance3D.new()
	a.mesh = PlaneMesh.new()
	a.mesh.size = Vector2(x1 - x0, z1 - z0)
	a.material_override = m
	a.position = Vector3((x0 + x1) / 2, y, (z0 + z1) / 2)
	a.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(a)
	return a


## Lava o ácido que quema al pisarlo (lo revisa historia.gd).
func lava(x0: float, x1: float, z0: float, z1: float, y: float, color := Color(1.0, 0.36, 0.08, 1.0)) -> MeshInstance3D:
	var a := agua(x0, x1, z0, z1, y, color)
	a.material_override.set_shader_parameter("brillo", 0.9)
	calientes.append(AABB(Vector3(x0, y - 3.0, z0), Vector3(x1 - x0, 3.3, z1 - z0)))
	return a


## Lluvia, nieve o ceniza que sigue a la cámara. No cae abajo de un techo.
func clima(color: Color, cuantas: int, tam: Vector3, caida: float, viento := Vector3.ZERO) -> void:
	var c := Clima.new()
	c.preparar(color, cuantas, tam, caida, viento)
	add_child(c)


## Relámpagos: se ilumina todo un instante y después suena.
func relampagos(cada: float, color := Color("c8b8ff")) -> void:
	var luz := DirectionalLight3D.new()
	luz.rotation = Vector3(-0.9, -0.7, 0)
	luz.light_color = color
	luz.light_energy = 0.0
	add_child(luz)
	var tw := create_tween().set_loops()
	tw.tween_interval(cada)
	tw.tween_property(luz, "light_energy", 1.6, 0.04)
	tw.tween_property(luz, "light_energy", 0.2, 0.1)
	tw.tween_property(luz, "light_energy", 1.1, 0.05)
	tw.tween_property(luz, "light_energy", 0.0, 0.5)


class Clima extends CPUParticles3D:
	var _t := 0.0

	func preparar(color: Color, cuantas: int, tam: Vector3, caida: float, viento: Vector3) -> void:
		mesh = BoxMesh.new()
		mesh.size = tam
		material_override = Efectos.luz(color)
		amount = cuantas
		lifetime = 20.0 / caida
		preprocess = lifetime
		direction = (Vector3.DOWN * caida + viento).normalized()
		spread = 2.0
		gravity = Vector3.ZERO
		initial_velocity_min = caida * 0.9
		initial_velocity_max = caida * 1.1
		emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
		emission_box_extents = Vector3(17, 2, 17)
		cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		visibility_aabb = AABB(Vector3(-30, -30, -30), Vector3(60, 60, 60))

	func _physics_process(dt: float) -> void:
		var cam := get_viewport().get_camera_3d()
		if not cam:
			return
		global_position = cam.global_position + Vector3.UP * 11.0 - cam.global_basis.z * 8.0
		_t -= dt
		if _t <= 0.0:
			_t = 0.25
			var rayo := PhysicsRayQueryParameters3D.create(cam.global_position, cam.global_position + Vector3.UP * 30, 1)
			visible = get_world_3d().direct_space_state.intersect_ray(rayo).is_empty()
