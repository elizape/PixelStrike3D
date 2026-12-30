class_name Mapa3
extends Escenario
## El puente Ocaso: calzada arriba (y = 12), vías abajo (y = 4), una isla en el medio y el fuerte del otro lado.
## Se cruza de sur a norte, bajando y subiendo de nivel porque los dos están cortados.

const ARRIBA := 12.0
const ABAJO := 4.0
const PALANCA := Vector3(13, 7.5, -30)
const BALIZA_1 := Vector3(0, ABAJO, -60)
const ISLA := Vector3(0, ABAJO, -80)
const FUERTE := Vector3(0, ARRIBA, -196)
const BALIZAS_FUERTE := [Vector3(-23, ARRIBA + 3, -172), Vector3(24, ARRIBA, -186)]
const PORTALES := [Vector3(-26, ARRIBA + 0.05, -208), Vector3(26, ARRIBA + 0.05, -208), Vector3(-26, ARRIBA + 0.05, -190), Vector3(12, ARRIBA + 0.05, -164)]

var plataforma: AnimatableBody3D
var _calzada: StandardMaterial3D
var _hierro: StandardMaterial3D
var _cemento: StandardMaterial3D
var _madera: StandardMaterial3D
var _roca: StandardMaterial3D
var _oxido: StandardMaterial3D


## Filas por donde corre la jauría en cada nivel.
static func filas(alto: float) -> Array:
	return [-6.0, -2.0, 2.0, 6.0].map(func(x): return [Vector3(x, alto + 0.05, -149), Vector3(x, alto + 0.05, -103)])


func _ready() -> void:
	_ambiente({fondo = Color("ff9a5a"), ambiente = Color("e8a08a"), energia = 0.62, niebla = Color("d8705a"), densidad = 0.0035, luz = Color("ffc48a"), fuerza = 1.25,
		giro = Vector3(-0.42, 2.5, 0), edificios = [Color("4a2f4e"), Color("5a3448"), Color("3e2c50"), Color("50323e")]})
	boveda([Color("ffd98a"), Color("ffb060"), Color("ff8a5a"), Color("e8606a"), Color("a84a78"), Color("6a3a7a"), Color("3a2a62"), Color("241c4c"), Color("1a1640")], Vector3(0, 0, -70))
	astro(Vector3(-190, 34, -330), 15, Color("fff0b0"), 3.0)
	_calzada = _material_pixel(Color("4e3f56"), 4.0)
	_hierro = _material_pixel(Color("a8443a"), 2.0, 0.1)
	_cemento = _material_pixel(Color("8a6a72"), 2.0)
	_madera = _material_pixel(Color("7a5040"), 1.6, 0.12)
	_roca = _material_pixel(Color("6a4a5a"), 2.4, 0.14)
	_oxido = _color(Color("5a2a30"))
	agua(-420, 420, -480, 340, -2.0, Color(0.62, 0.32, 0.42, 0.96))
	_peaje()
	_puente()
	_isla()
	_fuerte()
	_horizonte(Vector3(0, -8, -70), 235.0, [Color("7a3a5a"), Color("8a4460")], true, Color("ffe0a0"))


func listo() -> void:
	plataforma.position.z = -30.0


func mover_plataforma() -> void:
	plataforma.create_tween().tween_property(plataforma, "position:z", -42.0, 2.6).set_trans(Tween.TRANS_QUAD)


# ============================================================================
func _calle(x0: float, x1: float, z0: float, z1: float, y: float, baranda := true, vias := false) -> void:
	piso(x0, x1, z0, z1, y, _calzada)
	if baranda:
		_baranda(x0, z0, z1, y)
		_baranda(x1, z0, z1, y)
	if vias:
		for x in [-3.8, -2.2, 2.2, 3.8]:
			caja(x - 0.08, x + 0.08, y, y + 0.1, z0, z1, _color(Color("d8b0a0")), false)
		for i in int((z1 - z0) / 2):
			caja(-4.3, 4.3, y, y + 0.05, z0 + i * 2, z0 + i * 2 + 0.5, _madera, false)
	else:
		for i in int((z1 - z0) / 6):
			caja(-0.15, 0.15, y, y + 0.03, z0 + i * 6, z0 + i * 6 + 3, _color(Color("ffd98a")), false)


func _baranda(x: float, z0: float, z1: float, y: float) -> void:
	limite(x - 0.2, x + 0.2, y, y + 5, z0, z1)
	caja(x - 0.15, x + 0.15, y + 0.9, y + 1.1, z0, z1, _hierro, false)
	for i in int((z1 - z0) / 4):
		caja(x - 0.1, x + 0.1, y, y + 1, z0 + i * 4, z0 + i * 4 + 0.25, _hierro, false)


func _torre(z: float) -> void:
	for x in [-10.5, 10.5]:
		caja(x - 1.2, x + 1.2, -4, 46, z - 1.6, z + 1.6, _hierro)
		for h in 8:
			caja(x - 1.3, x + 1.3, h * 6.0, h * 6.0 + 0.4, z - 1.7, z + 1.7, _oxido, false)
	for y in [22.0, 32.0, 44.0]:
		caja(-10, 10, y, y + 1.6, z - 1.0, z + 1.0, _hierro, false)
	_bloque(Vector3(0, 46.6, z), Vector3(0.9, 0.9, 0.9), _color(Color("ff4a4a"), true))


## Cable principal entre dos torres, con los tensores que bajan a la calzada.
func _cable(z0: float, z1: float, h0 := 45.0, h1 := 45.0) -> void:
	var n := int(absf(z1 - z0) / 5)
	for x in [-10.5, 10.5]:
		var antes := Vector3(x, h0, z0)
		for i in range(1, n + 1):
			var k := float(i) / n
			var p := Vector3(x, lerpf(h0, h1, k) - sin(k * PI) * 24.0 * minf(1.0, absf(z1 - z0) / 80.0), lerpf(z0, z1, k))
			var c := _bloque((antes + p) / 2, Vector3(0.45, 0.45, antes.distance_to(p) + 0.2), _oxido)
			c.look_at(p)
			if i < n:
				_bloque(Vector3(x, (p.y + ARRIBA) / 2, p.z), Vector3(0.12, p.y - ARRIBA, 0.12), _oxido)
			antes = p


func _peaje() -> void:
	piso(-26, 26, 42, 86, ARRIBA, _calzada)
	caja(-26, 26, -4, 11, 42, 90, _cemento, false)
	for v in [[-26.5, -26, 42, 86], [26, 26.5, 42, 86], [-26, 26, 86, 86.5], [-26, -9, 41.5, 42], [9, 26, 41.5, 42]]:
		limite(v[0], v[1], 12, 18, v[2], v[3])
		caja(v[0], v[1], 12, 13, v[2], v[3], _cemento, false)
	for i in 4:                                              # casillas
		var x := -13.5 + i * 9.0
		caja(x - 1.2, x + 1.2, 12, 15.2, 54, 58, _madera)
		caja(x - 1.25, x + 1.25, 13.3, 14.4, 54.6, 57.4, _color(Color("ffd98a"), true), false)
		if i != 1:
			caja(x + 1.2, x + 7.8, 12.9, 13.1, 55.9, 56.1, _color(Color("ffe0d0") if i else Color("e84a4a")), false)
	caja(-17, 17, 15.2, 16.4, 53, 59, _hierro)
	for i in 3:
		caja(-10 + i * 9, -8 + i * 9, 15.5, 16.1, 52.9, 53, _color([Color("ff5a4a"), Color("6aff9a"), Color("ff5a4a")][i], true), false)
	for a in [[-18, 70, 0.2, "8a4a5a"], [-7, 66, 1.4, "4a6a8a"], [6, 63, 0.1, "c08a4a"], [17, 74, 0.8, "5a5a72"], [20, 50, 1.5, "8a4a5a"], [-19, 47, 1.7, "c08a4a"], [3, 48, 0.4, "4a6a8a"]]:
		auto(Vector3(a[0], ARRIBA, a[1]), a[2], Color(a[3]))
	for i in 5:
		edificio(-52 + i * 21, -33 + i * 21, 88, 102, [26.0, 38.0, 30.0, 44.0, 24.0][i])
	for x in [-1, 1]:
		edificio(x * 34 - 8, x * 34 + 8, 60, 84, 28 + x * 5)
	fogata(Vector3(6, 13.4, 62.5), 0.9)
	fogata(Vector3(-20, ARRIBA, 60), 0.8)


func _puente() -> void:
	# arriba: hasta el corte, y otra vez desde el otro lado
	_calle(-9, 9, 0, 42, ARRIBA)
	_calle(-9, 9, -150, -24, ARRIBA, false)
	for t in [[-9, -150, -115], [-9, -108, -24], [9, -93, -24], [9, -150, -103]]:
		_baranda(t[0], t[1], t[2], ARRIBA)
	limite(-9, 9, 12, 17, -24.2, -24)
	rampa(Vector3(0, ARRIBA, 0.2), Vector3(0, ABAJO, -19), 8, _calzada)            # la calzada caída
	for x in [-9.0, 4.2]:
		limite(x, x + 4.8, 12, 17, -0.2, 0.2)
		bultos(Vector3(x + 2.4, 12, 0.8), Vector3(2, 0.4, 0.5), 7, 1.0, _cemento, int(x))
	# abajo
	_calle(-9, 9, -38, 12, ABAJO, false, true)
	for t in [[-9, -38, 12], [9, 4, 12], [9, -38, -3]]:
		_baranda(t[0], t[1], t[2], ABAJO)
	_calle(-9, 9, -70, -46, ABAJO, true, true)
	_calle(-9, 9, -150, -104, ABAJO, false, true)
	limite(8.8, 9.2, 4, 9, -150, -104)
	limite(-9.2, -8.8, 4, 9, -128, -104)
	limite(-9.2, -8.8, 4, 9, -150, -134)
	caja(-9, 9, 4, 11, 11.5, 12, _cemento)
	caja(-9, 9, 4, 11, -150.5, -150, _cemento)
	for z in [-22.0, -55.0, -128.0]:                          # vigas entre los dos niveles
		for x in [-8.6, 8.6]:
			caja(x - 0.4, x + 0.4, 4, 11, z - 0.4, z + 0.4, _hierro)
	for z in [20.0, -87.0, -150.0]:
		_torre(z)
	_cable(20, 60, 45, 14)
	_cable(20, -87)
	_cable(-87, -150)
	_cable(-150, -185, 45, 14)
	# el vagón playo que hace de puente
	plataforma = AnimatableBody3D.new()
	plataforma.sync_to_physics = false
	plataforma.position = Vector3(0, ABAJO, -42)
	var forma := CollisionShape3D.new()
	forma.shape = BoxShape3D.new()
	forma.shape.size = Vector3(9, 1.0, 8.6)
	forma.position.y = -0.45
	plataforma.add_child(forma)
	add_child(plataforma)
	for p in [[Vector3(0, -0.35, 0), Vector3(9, 0.8, 8.6), _madera], [Vector3(-4.4, -0.3, 0), Vector3(0.4, 1.0, 8.8), _hierro], [Vector3(4.4, -0.3, 0), Vector3(0.4, 1.0, 8.8), _hierro]]:
		var m := MeshInstance3D.new()
		m.mesh = BoxMesh.new()
		m.mesh.size = p[1]
		m.position = p[0]
		m.material_override = p[2]
		plataforma.add_child(m)
	for x in [-8.8, 4.6]:                                       # por los costados no se cruza
		limite(x, x + 4.2, 4, 9, -38.2, -38)
		limite(x, x + 4.2, 4, 9, -46, -45.8)
	limite(-4.8, -4.5, 4, 9, -46, -38)
	limite(4.5, 4.8, 4, 9, -46, -38)
	# cabina de señales, a un costado de las vías
	piso(9, 17, -36, -22, 7.5, _cemento)
	rampa(Vector3(11.2, ABAJO, -3), Vector3(11.2, 7.5, -22), 4, _hierro)
	piso(9, 13.4, -3, 4, ABAJO, _cemento)
	for v in [[16.8, 17, -36, -22], [13.2, 13.4, -22, 4], [13.4, 17, -22.2, -22], [9, 17, -36.2, -36]]:
		limite(v[0], v[1], 3, 13, v[2], v[3])
		caja(v[0], v[1], 8.4 if v[2] < -21.9 else 5.5, 8.6 if v[2] < -21.9 else 5.7, v[2], v[3], _hierro, false)
	limite(9, 9.2, 7.5, 12, -36, -22)
	caja(10, 16.4, 7.5, 11, -35.6, -32.6, _madera)
	caja(10.4, 16, 8.7, 10.2, -32.6, -32.5, _color(Color("ffd98a"), true), false)
	caja(12.4, 13.6, 7.5, 8.7, -31.6, -30.8, _hierro)
	_bloque(Vector3(13, 9.1, -31.2), Vector3(0.15, 1.0, 0.15), _color(Color("e84a4a"), true)).rotation.x = 0.4
	lampara(Vector3(13, 10.6, -28), Color("ffb46a"), 11, 1.6)
	# trenes parados y luces de abajo
	_vagon(Vector3(-6, ABAJO, -8), 0.04, Color("8a3a3a"))
	_vagon(Vector3(5.6, ABAJO, -52), -0.05, Color("3a5a72"))
	_vagon(Vector3(6, ABAJO, -120), 0.03, Color("8a3a3a"))
	for z in [-6.0, -24.0, -50.0, -64.0, -110.0, -124.0, -140.0]:
		lampara(Vector3(-4 if int(z) % 4 == 0 else 4, 9.8, z), Color("ffb06a"), 12, 1.7)
		_bloque(Vector3(-4 if int(z) % 4 == 0 else 4, 10.9, z), Vector3(1.4, 0.15, 0.4), _color(Color("ffe0b0"), true))
	# escalera de servicio entre los dos niveles, por el lado oeste
	piso(-14, -9, -115, -108, ARRIBA, _hierro)
	rampa(Vector3(-11.5, ARRIBA, -115), Vector3(-11.5, ABAJO, -128), 4, _hierro)
	piso(-14, -9, -134, -128, ABAJO, _hierro)
	for v in [[-14.2, -14, -134, -108], [-14, -9, -108.2, -108], [-14, -9, -134.2, -134]]:
		limite(v[0], v[1], 3, 17, v[2], v[3])
		caja(v[0], v[1], 12.9 if v[2] > -110 else 4.9, 13.1 if v[2] > -110 else 5.1, v[2], v[3], _hierro, false)
	for a in [[-5, 34, 0.2, "8a4a5a"], [4, 26, 1.2, "4a6a8a"], [-4, 14, 0.5, "c08a4a"], [5, 9, 0.1, "5a5a72"], [-5, -34, 0.3, "4a6a8a"], [4, -48, 1.4, "8a4a5a"], [-4, -66, 0.1, "c08a4a"]]:
		auto(Vector3(a[0], ARRIBA, a[1]), a[2], Color(a[3]))
	fogata(Vector3(4, 13.4, 26.6), 1.0)
	fogata(Vector3(-3, ARRIBA, 3.4), 0.8)


func _vagon(p: Vector3, giro: float, color: Color) -> void:
	var c := pared(p + Vector3.UP * 1.9, Vector3(3.4, 3.8, 11))
	c.rotation.y = giro
	for m: Array in [[Vector3(0, 0, 0), Vector3(3.4, 3.0, 11), color], [Vector3(0, 1.65, 0), Vector3(3.0, 0.4, 10.6), color.darkened(0.3)], [Vector3(0, 0.5, 0), Vector3(3.46, 0.9, 9.4), Color("2a1a30")],
			[Vector3(0, -0.6, 0), Vector3(3.48, 0.2, 11.05), Color("ffd98a")], [Vector3(0, -1.7, 0), Vector3(2.4, 0.5, 9.5), Color("1a1220")]]:
		var i := MeshInstance3D.new()
		i.mesh = BoxMesh.new()
		i.mesh.size = m[1]
		i.position = m[0]
		i.material_override = _color(m[2])
		c.add_child(i)


## La isla del pilar: galpón, muelle y la subida a la calzada.
func _isla() -> void:
	piso(-32, 32, -104, -70, ABAJO, _roca)
	caja(-33, 33, -4, 3, -105, -69, _roca, false)
	bultos(Vector3(-30, 0, -87), Vector3(3, 2, 16), 24, 4.0, _roca, 4)
	bultos(Vector3(30, 0, -87), Vector3(3, 2, 16), 24, 4.0, _roca, 5)
	for v in [[-32.3, -32, -104, -70], [32, 32.3, -104, -70], [-32, -9, -70, -69.7], [9, 32, -70, -69.7], [-32, -9, -104.3, -104], [9, 32, -104.3, -104]]:
		limite(v[0], v[1], 3, 10, v[2], v[3])
		caja(v[0], v[1], 4, 4.9, v[2], v[3], _roca, false)
	rampa(Vector3(19, ABAJO, -74), Vector3(19, ARRIBA, -93), 6, _hierro)
	piso(9, 22, -103, -93, ARRIBA, _hierro)
	for v in [[22, 22.3, -103, -93], [9, 22, -103.3, -103], [9, 16, -93, -92.8]]:
		limite(v[0], v[1], 12, 17, v[2], v[3])
		caja(v[0], v[1], 12.9, 13.1, v[2], v[3], _hierro, false)
	caja(12, 14, -4, 11, -100, -98, _cemento)
	caja(16.4, 21.6, 4, 8, -90, -86, _cemento)                 # abajo de la rampa no se pasa
	# galpón
	cuarto(-30, -14, -100, -84, ABAJO, 5.4, _madera, _hierro, [["e", -92, 5], ["s", -22, 4]], _oxido)
	for i in 5:
		caja(-28 + i * 2.6, -26.2 + i * 2.6, 4, 5.4 + (i % 2) * 1.2, -98.6, -96.8, _madera)
	lampara(Vector3(-22, 8.2, -92), Color("ffb46a"), 12, 1.8)
	neon(Vector3(-22, 10.2, -83.8), 0, Color("ffb347"), 6)
	for i in 6:                                              # muelle con un bote
		caja(-31.5 + i * 2.4, -29.6 + i * 2.4, 3.4, 4.02, -76, -71, _madera, false)
	caja(-26, -21, 4, 4.8, -76, -73.5, _color(Color("3a5a72")))
	for p in [[-5, -76], [5, -98], [26, -80], [-10, -80], [8, -84]]:
		bultos(Vector3(p[0], 4, p[1]), Vector3(0.9, 0.7, 0.9), 6, 1.5, _roca, p[0] + 40, true)
	fogata(Vector3(3, ABAJO, -78), 0.9)
	_faro(Vector3(27, ABAJO, -98))


func _faro(p: Vector3) -> void:
	for i in 6:
		var r := 2.4 - i * 0.2
		caja(p.x - r, p.x + r, p.y + i * 3.2, p.y + i * 3.2 + 3.2, p.z - r, p.z + r, _color(Color("f0e0d8") if i % 2 else Color("c8443a")))
	_bloque(p + Vector3.UP * 20.4, Vector3(2.2, 2.0, 2.2), _color(Color("fff0b0"), true))
	_bloque(p + Vector3.UP * 21.9, Vector3(3, 0.8, 3), _oxido)
	lampara(p + Vector3.UP * 20.4, Color("ffe0a0"), 26, 2.2)


## El punto de encuentro: un fuerte del ejército, vacío.
func _fuerte() -> void:
	piso(-34, 34, -224, -150, ARRIBA, _cemento)
	caja(-36, 36, -4, 11, -226, -150.5, _roca, false)
	for v in [[-34.6, -34, -224, -150], [34, 34.6, -224, -150], [-34, 34, -224.6, -224], [-34, -9, -150.5, -150], [9, 34, -150.5, -150]]:
		caja(v[0], v[1], 12, 16.5, v[2], v[3], _cemento)
	for x in [-34, 34]:                                       # torretas
		for z in [-152, -222]:
			caja(x - 2.4, x + 2.4, 12, 20, z - 2.4, z + 2.4, _hierro)
			caja(x - 2.8, x + 2.8, 20, 21, z - 2.8, z + 2.8, _oxido)
			lampara(Vector3(x * 0.88, 19, z * 0.99), Color("ffb06a"), 14, 1.6)
	# patio de contenedores
	var tonos := [Color("8a3a3a"), Color("3a5a72"), Color("a8743a"), Color("4a6a4a")]
	for i in 9:
		var p: Array = [[-26, -160, 0], [-18, -164, 1], [-10, -159, 0], [-14, -172, 0], [-29, -180, 1], [10, -158, 1], [18, -164, 0], [28, -160, 0], [14, -174, 1]][i]
		var t := Vector3(3, 3, 7) if p[2] == 0 else Vector3(7, 3, 3)
		caja(p[0] - t.x / 2, p[0] + t.x / 2, 12, 15, p[1] - t.z / 2, p[1] + t.z / 2, _material_pixel(tonos[i % 4], 1.0, 0.12))
	# plataforma de mando: ahí está una de las balizas
	piso(-28, -18, -176, -167, 15, _hierro)
	caja(-28, -18, 12, 14.2, -176, -167, _oxido, true)
	rampa(Vector3(-20, 12, -184), Vector3(-20, 15, -176), 4, _hierro)
	# carpas y bolsas de arena
	for p in [[24, -174], [28, -200], [-28, -204]]:
		for k in 5:
			caja(p[0] - 3 + k * 0.6, p[0] + 3 - k * 0.6, 12 + k * 0.6, 12.6 + k * 0.6, p[1] - 3, p[1] + 3, _color(Color("6a6a48")), k < 3)
	for p in [[-6, -178, 0], [6, -181, 0], [18, -192, 1], [-18, -194, 1]]:
		for k in 5:
			var d := Vector3(k - 2, 0, 0) if p[2] == 0 else Vector3(0, 0, k - 2)
			caja(p[0] + d.x - 0.5, p[0] + d.x + 0.5, 12, 12.9 + 0.1 * (k % 2), p[1] + d.z - 0.5, p[1] + d.z + 0.5, _color(Color("a89070")))
	# la arena: columnas contra las que se puede estrellar la Alfa
	for a in 6:
		var c := FUERTE + Vector3(cos(a * TAU / 6 + 0.5), 0, sin(a * TAU / 6 + 0.5)) * 15.0
		caja(c.x - 1.1, c.x + 1.1, 12, 17.5, c.z - 1.1, c.z + 1.1, _cemento)
		_bloque(Vector3(c.x, 18.0, c.z), Vector3(0.9, 0.9, 0.9), _color(Color("ffd98a"), true))
		if a % 2:
			lampara(Vector3(c.x, 18.6, c.z), Color("ffc07a"), 14, 1.7)
	piso(-9, 9, -205, -187, ARRIBA + 0.05, _material_pixel(Color("a07a7a"), 2.0))
	_bloque(Vector3(0, 17, -222), Vector3(0.3, 12, 0.3), _oxido)
	_bloque(Vector3(1.9, 21.6, -222), Vector3(3.6, 2.2, 0.1), _color(Color("3f6288")))
	neon(Vector3(0, 15.4, -149.4), 0, Color("ff5a4a"), 8)
