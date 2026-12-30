class_name Mapa2
extends Escenario
## Distrito Tormenta: calles inundadas y, debajo, el nido de los Crawlers.
## Se arranca al sur (z = 56), se baja al nido por el cráter del norte (z = -50) y se termina en la cueva grande.

const NIDO := -8.0
const SENIAL_1 := Vector3(-17, 4.6, -26)          # arriba del estacionamiento
const SENIAL_2 := Vector3(17, 0, 21)              # adentro de la galería
const LLAVE := Vector3(-33.5, 0, 27)              # corta la electricidad del agua
const BALIZA := Vector3(0, 0, -39)
const NERVIO_1 := Vector3(-28, NIDO, -112)
const NERVIO_2 := Vector3(28, NIDO, -112)
const CELDA := Vector3(0, NIDO, -114)
const CUEVA := Vector3(0, -12, -165)
const PORTALES := [Vector3(-22, 0.05, 1), Vector3(22, 0.05, 1), Vector3(0, 0.05, -20), Vector3(-32, 0.05, -10), Vector3(32, 0.05, -10)]
const TUNELES := [Vector3(-9, NIDO + 0.05, -120), Vector3(9, NIDO + 0.05, -120), Vector3(-9, NIDO + 0.05, -103), Vector3(9, NIDO + 0.05, -103)]
const CRIAS := [Vector3(-20, -11.95, -150), Vector3(20, -11.95, -150), Vector3(-20, -11.95, -180), Vector3(20, -11.95, -180)]

var membrana: Objetos.Persiana
var chispas: Array[Node3D] = []
var _asfalto: StandardMaterial3D
var _cemento: StandardMaterial3D
var _interior: StandardMaterial3D
var _carne: StandardMaterial3D
var _carne2: StandardMaterial3D
var _metal: StandardMaterial3D


func _ready() -> void:
	_ambiente({fondo = Color("150e2c"), ambiente = Color("7a78c8"), energia = 0.5, niebla = Color("241c4a"), densidad = 0.016, luz = Color("b0a8ff"), fuerza = 0.75,
		edificios = [Color("241f4a"), Color("1c2a50"), Color("2c1f48"), Color("202440")]})
	_asfalto = _material_pixel(Color("232845"), 4.0)
	_cemento = _material_pixel(Color("4a4f78"), 2.0)
	_interior = _material_pixel(Color("3a3560"), 2.0, 0.1)
	_carne = _material_pixel(Color("2c3a2c"), 2.2, 0.2)
	_carne2 = _material_pixel(Color("3e2438"), 2.6, 0.2)
	_metal = _color(Color("171a33"))
	_calles()
	_galeria()
	_estacionamiento()
	_nido()
	_cueva()
	agua(-39, 39, -50, 60, 0.22, Color(0.16, 0.2, 0.55, 0.5))
	clima(Color(0.65, 0.7, 1.0, 0.45), 420, Vector3(0.03, 0.7, 0.03), 26.0, Vector3(3, 0, 1))
	relampagos(7.0)
	zona(AABB(Vector3(-50, -20, -200), Vector3(100, 17.5, 150)), {ambiente = Color("a8c890"), energia = 0.95, niebla = Color("1c2a18"), densidad = 0.012, sol = 0.0})
	_horizonte(Vector3(0, 0, -65), 180.0, [Color("1d1a40"), Color("171433")], true, Color("6a5ab0"))


func _farol(p: Vector3, hacia: Vector3, color := Color("b48aff")) -> void:
	_bloque(p + Vector3.UP * 3, Vector3(0.22, 6, 0.22), _metal)
	pared(p + Vector3.UP * 2, Vector3(0.3, 4, 0.3))
	_bloque(p + hacia * 1.1 + Vector3.UP * 6, hacia.abs() * 2.4 + Vector3.ONE * 0.18, _metal)
	_bloque(p + hacia * 2 + Vector3.UP * 5.85, Vector3(0.7, 0.14, 0.7), _color(color.lightened(0.4), true))
	lampara(p + hacia * 2 + Vector3.UP * 5.2, color, 13, 1.9)


# ============================================================================
func _calles() -> void:
	piso(-40, 40, -50, 62, 0, _asfalto)
	# manzanas de los bordes
	for i in 8:
		var z := -50 + i * 14.0
		edificio(-52, -39, z, z + 13.7, [24.0, 17.0, 29.0, 20.0, 26.0, 15.0, 22.0, 31.0][i])
		edificio(39, 52, z, z + 13.7, [18.0, 27.0, 21.0, 16.0, 30.0, 23.0, 19.0, 25.0][i])
	for i in 6:
		edificio(-39 + i * 13.2, -26 + i * 13.2, 62, 74, [16.0, 24.0, 20.0, 28.0, 18.0, 22.0][i])
	# manzana sur-oeste, con un pasaje angosto en el medio
	edificio(-26, -7, 24, 36, 19)
	edificio(-26, -7, 6, 20, 25)
	caja(-26, -7, 4.6, 6, 20, 24, _cemento)
	neon(Vector3(-6.8, 5.3, 22), -PI / 2, Color("ff4fb4"), 3.5)
	# manzana norte-este: comercios cerrados y una terraza tapada
	edificio(7, 26, -34, -20, 22)
	edificio(7, 26, -20, -4, 16)
	# el edificio que se cayó sobre la avenida: obliga a dar la vuelta
	for i in 3:
		var b := _bloque(Vector3(-4 + i * 4.5, 2.4 + i * 0.5, 14 + i * 1.5), Vector3(7, 5, 9), _edificios[i], true)
		b.rotation = Vector3(0.25 - i * 0.2, 0.3 * i, 0.35 - i * 0.3)
	limite(-7, 7, 0, 7, 10, 20)
	bultos(Vector3(0, 0, 21), Vector3(6.5, 0.6, 2), 16, 1.6, _cemento, 3)
	bultos(Vector3(0, 0, 9), Vector3(6.5, 0.6, 1.4), 12, 1.4, _cemento, 5)
	# autos hundidos
	for a in [[-3, 48, 0.4, "4a5aa0"], [4, 40, 1.8, "a04a5a"], [-31, 40, 1.3, "8a7a3a"], [-34, 12, 0.1, "4a5aa0"], [-29, -2, 0.9, "3a7a6a"], [31, 38, 0.2, "a04a5a"],
			[33, 8, 1.2, "6a6a8a"], [3, -8, 0.5, "8a7a3a"], [-14, 0, 1.4, "a04a5a"], [15, -1, 1.7, "3a7a6a"], [-9, -44, 0.3, "6a6a8a"], [12, -46, 1.2, "4a5aa0"], [33, -30, 0.1, "8a7a3a"]]:
		auto(Vector3(a[0], -0.25, a[1]), a[2], Color(a[3]))
	for f in [[7.6, 52, -1], [-7.6, 40, 1], [-26.6, 30, -1], [27, 30, 1], [-38, 6, 1], [38, -4, -1], [-7.6, -8, 1], [7.6, -24, -1], [-27, -40, -1], [27, -44, 1]]:
		_farol(Vector3(f[0], 0, f[1]), Vector3(f[2], 0, 0), Color("8ab4ff") if f[1] % 4 == 0 else Color("c08aff"))
	neon(Vector3(-6.8, 6, 31), -PI / 2, Color("5affc8"), 5)
	neon(Vector3(6.8, 5, -14), PI / 2, Color("ffb347"), 5)
	neon(Vector3(-38.8, 7, 44), -PI / 2, Color("ff4fb4"), 6)
	neon(Vector3(38.8, 6, -18), PI / 2, Color("5ac8ff"), 5)
	# cable caído: electrifica la calle oeste hasta que se corta con la llave
	for i in 3:
		var z := 14.0 + i * 3.0
		var arco := Node3D.new()
		add_child(arco)
		for k in 9:
			var c := _bloque(Vector3(-37 + k * 1.3, 0.35 + 0.18 * (k % 2), z + 0.4 * (k % 3)), Vector3(1.4, 0.05, 0.08), _color(Color("d8e8ff"), true))
			c.rotation.y = 0.6 * (k % 3 - 1)
			remove_child(c)
			arco.add_child(c)
		chispas.append(arco)
	caja(-38.8, -38.2, 0, 2.3, LLAVE.z - 0.8, LLAVE.z + 0.8, _metal)
	caja(-38.2, -38.1, 1.1, 1.7, LLAVE.z - 0.3, LLAVE.z + 0.3, _color(Color("ff5a3a"), true), false)
	_bloque(Vector3(-32, 3.2, 16), Vector3(0.1, 6.4, 0.1), _metal).rotation.x = 0.5
	# el cráter por donde salen
	bultos(Vector3(-8, 0, -48), Vector3(3, 1.6, 2), 14, 1.8, _cemento, 8, true)
	bultos(Vector3(8, 0, -48), Vector3(3, 1.6, 2), 14, 1.8, _cemento, 9, true)
	for x in [-26.0, 25.0]:
		edificio(x - 13, x + 14, -62, -50, 20 + absf(x) / 5)
	for i in 5:                                             # raíces que ya asoman
		bultos(Vector3([-12, 11, -5, 6, 0][i], 0, [-42, -40, -47, -46, -33][i]), Vector3(1.6, 0.5, 1.6), 8, 0.9, _carne, 20 + i)


func mover_chispas(prendidas: bool) -> void:
	for c in chispas:
		c.visible = prendidas and randf() > 0.25
		c.position.x = randf_range(-0.4, 0.4)


## Galería comercial: se cruza por adentro para esquivar el derrumbe.
func _galeria() -> void:
	cuarto(7, 26, 6, 36, 0, 5, _interior, _edificios[2], [["s", 16.5, 4.5], ["n", 16.5, 4.5], ["o", 31, 3.5]], _cemento, 3.8)
	edificio(7, 26, 6, 36, 17, 5.5)
	for i in 3:                                             # locales a los costados
		var z := 9.5 + i * 9.0
		for lado in [-1, 1]:
			var x: float = 16.5 + lado * 6.6
			if i == 2 and lado < 0:
				continue
			caja(x - 2.4, x + 2.4, 0, 3.6, z + 5.8, z + 6.2, _interior)
			caja(x - 1.6, x + 1.6, 0, 1.1, z + 2.4, z + 3.4, _color(Color("5a4a7a")))
			neon(Vector3(x - lado * 2.3, 4.2, z + 3), PI / 2 * lado, [Color("ff4fb4"), Color("5affc8"), Color("ffb347")][i], 2.5)
			lampara(Vector3(x, 3.4, z + 3), [Color("ff7ac0"), Color("7affd8"), Color("ffc27a")][i], 8, 1.3)
	for z in [13.0, 27.0]:
		caja(16, 17, 0, 5, z - 0.5, z + 0.5, _cemento)
	for i in 4:
		_bloque(Vector3(14 + i * 1.7, 0.5 + 0.2 * (i % 2), 22 + (i * 3) % 5), Vector3(1.2, 1.0, 1.2), _color(Color("6a5a3a")), true).rotation.y = i * 0.7
	neon(Vector3(16.5, 4.4, 36.2), 0, Color("ffb347"), 6)
	neon(Vector3(16.5, 4.4, 5.8), PI, Color("5affc8"), 6)
	_radio(SENIAL_2)


## Estacionamiento de dos pisos, con una rampa por adentro.
func _estacionamiento() -> void:
	for x in [-25.0, -16.5, -8.0]:
		for z in [-33.0, -19.0, -5.0]:
			caja(x - 0.6, x + 0.6, 0, 12, z - 0.6, z + 0.6, _cemento)
	piso(-26, -13, -34, -4, 4.6, _cemento)
	piso(-13, -7, -34, -24, 4.6, _cemento)
	caja(-13, -7, 3.6, 4.6, -5, -4, _cemento)
	rampa(Vector3(-10, 0, -4.5), Vector3(-10, 4.6, -24), 5, _cemento)
	caja(-13.4, -13, 4.6, 5.7, -24, -5, _color(Color("ffb347")))
	caja(-12.4, -7.6, 0, 3, -27, -20, _edificios[0])          # abajo de la rampa no se pasa
	for b in [[-26, -25.6, -34, -4], [-26, -7, -34, -33.6], [-26, -13, -4.4, -4], [-7.4, -7, -34, -24]]:
		caja(b[0], b[1], 4.6, 5.8, b[2], b[3], _color(Color("ffb347")))
	caja(-26, -7, 8.6, 9.2, -34, -4, _cemento)
	for p in [[-22, -10, 1.6], [-22, -16, 1.5], [-22, -30, 1.6]]:
		auto(Vector3(p[0], 4.6, p[1]), p[2], Color("4a5aa0") if p[1] < -12 else Color("a04a5a"))
	auto(Vector3(-20, 0, -12), 1.5, Color("6a6a8a"))
	auto(Vector3(-20, 0, -27), 1.6, Color("8a7a3a"))
	for z in [-9.0, -20.0, -30.0]:
		lampara(Vector3(-18, 7.8, z), Color("9ab0ff"), 10, 1.4)
		lampara(Vector3(-18, 3.4, z), Color("ffb06a"), 9, 1.2)
	_radio(SENIAL_1)


## La radio del escuadrón que repite el pedido de ayuda.
func _radio(p: Vector3) -> void:
	caja(p.x - 0.6, p.x + 0.6, p.y, p.y + 0.8, p.z - 0.9, p.z - 0.3, _color(Color("2f4b6e")))
	caja(p.x - 0.4, p.x + 0.4, p.y + 0.3, p.y + 0.6, p.z - 0.3, p.z - 0.25, _color(Color("6adf8a"), true), false)
	_bloque(p + Vector3(0.45, 1.5, -0.6), Vector3(0.06, 1.6, 0.06), _metal)
	_bloque(p + Vector3(0.45, 2.35, -0.6), Vector3(0.18, 0.18, 0.18), _color(Color("ff4a4a"), true))
	lampara(p + Vector3(0, 2, 0.5), Color("6adf8a"), 7, 1.6)


# ============================================================================
func _raiz(p: Vector3, tam: float, n: int, brillo := true) -> void:
	bultos(p, Vector3(1.2, 0.8, 1.2) * tam, n, tam, _carne if n % 2 else _carne2, int(absf(p.x * 7 + p.z * 3)))
	if brillo:
		_bloque(p + Vector3.UP * tam * 0.9, Vector3.ONE * 0.45 * tam, _color(Color("9cff3a"), true)).rotation = Vector3(0.6, 0.7, 0.2)
		lampara(p + Vector3.UP * tam * 1.6, Color("9cff3a"), 9, 1.5)


## Costillas del túnel: arcos cada tantos metros.
func _arcos(desde: Vector3, hasta: Vector3, ancho: float, alto: float, cada := 5.0) -> void:
	var n := int(desde.distance_to(hasta) / cada)
	var costado := (hasta - desde).normalized().cross(Vector3.UP).normalized()
	for i in n + 1:
		var c := desde.lerp(hasta, float(i) / maxf(1, n))
		for k in 9:
			var a := PI * k / 8.0
			var b := _bloque(c + costado * cos(a) * ancho / 2.0 + Vector3.UP * (sin(a) * alto * 0.92 + 0.3), Vector3(1.0, 0.8, 0.8), _carne2)
			b.rotation = Vector3(a, k, a)


func _nido() -> void:
	# bajada desde la calle
	rampa(Vector3(0, 0, -49.8), Vector3(0, NIDO, -70), 9, _carne)
	for x in [-5.0, 4.5]:
		caja(x, x + 0.5, -9, 3, -70, -50, _carne2)
	caja(-5, 5, 1.0, 2.5, -70, -61, _carne)
	_arcos(Vector3(0, -2, -55), Vector3(0, -7.5, -69), 9, 5.0, 4.0)
	var salas := [
		[-11.0, 11.0, -90.0, -70.0, [["s", 0, 9], ["o", -80, 5], ["e", -80, 5], ["n", 0, 5]]],              # entrada
		[-34.0, -11.0, -84.0, -76.0, [["e", -80, 5], ["n", -28, 6]]],                                         # túnel oeste
		[11.0, 34.0, -84.0, -76.0, [["o", -80, 5], ["n", 28, 6]]],                                          # túnel este
		[-38.0, -18.0, -122.0, -84.0, [["s", -28, 6], ["e", -104, 5]]],                                       # cámara oeste
		[18.0, 38.0, -122.0, -84.0, [["s", 28, 6], ["o", -104, 5]]],                                        # cámara este
		[-18.0, -13.0, -107.5, -100.5, [["o", -104, 5], ["e", -104, 5]]],
		[13.0, 18.0, -107.5, -100.5, [["e", -104, 5], ["o", -104, 5]]],
		[-13.0, 13.0, -126.0, -98.0, [["s", 0, 5], ["o", -104, 5], ["e", -104, 5], ["n", 0, 7]]],            # la celda
		[-4.0, 4.0, -98.0, -90.0, [["s", 0, 5], ["n", 0, 5]]],
	]
	for i in salas.size():
		var s: Array = salas[i]
		cuarto(s[0], s[1], s[2], s[3], NIDO, 5.5, _carne if i % 2 else _carne2, _carne2 if i % 2 else _carne, s[4], _carne2)
	for r in [[-8, -73, 1.6], [8, -87, 1.8], [-9, -88, 1.2], [9, -73, 1.2], [-22, -77.5, 1.1], [22, -82.5, 1.1], [-36, -90, 1.8], [-20, -98, 1.4], [-36, -108, 1.6], [-21, -119, 1.8],
			[36, -92, 1.6], [20, -90, 1.6], [36, -106, 1.4], [21, -119, 1.8], [-11, -124, 1.5], [11, -124, 1.5], [-11, -100, 1.2], [11, -100, 1.2]]:
		_raiz(Vector3(r[0], NIDO, r[1]), r[2], 7 + int(r[2] * 3))
	_arcos(Vector3(-13, NIDO, -80), Vector3(-32, NIDO, -80), 7.5, 5)
	_arcos(Vector3(13, NIDO, -80), Vector3(32, NIDO, -80), 7.5, 5)
	_arcos(Vector3(-28, NIDO, -88), Vector3(-28, NIDO, -118), 18, 5.2, 7)
	_arcos(Vector3(28, NIDO, -88), Vector3(28, NIDO, -118), 18, 5.2, 7)
	_arcos(Vector3(0, NIDO, -100), Vector3(0, NIDO, -125), 24, 5.2, 6)
	for x in [-24.0, -31.0, 25.0, 32.0]:                    # columnas de las cámaras, para cubrirse
		bultos(Vector3(x, NIDO, -100 if absf(x) < 28 else -94), Vector3(0.8, 4, 0.8), 14, 1.5, _carne2, int(x) + 50, true)
	agua(-37.5, -18.5, -121.5, -106, NIDO + 0.1, Color(0.35, 0.9, 0.15, 0.6)).material_override.set_shader_parameter("brillo", 0.5)
	agua(18.5, 37.5, -121.5, -106, NIDO + 0.1, Color(0.35, 0.9, 0.15, 0.6)).material_override.set_shader_parameter("brillo", 0.5)
	lampara(Vector3(0, NIDO + 4, -112), Color("6affff"), 14, 1.6)
	# la membrana que cierra la cámara de la celda
	membrana = Objetos.Persiana.crear(self, Vector3(0, NIDO, -98), 7.6, 5.4)
	for m in membrana.get_children():
		if m is MeshInstance3D:
			m.material_override = _color([Color("6a2a4a"), Color("8a3a5a")][m.get_index() % 2])
	for x in [-13.2, 13.2]:                                    # de los costados no se entra
		limite(x - 0.3, x + 0.3, NIDO, NIDO + 5.5, -107, -101)
		bultos(Vector3(x, NIDO, -104), Vector3(0.4, 3.6, 2.6), 20, 1.4, _carne2, int(x) + 80)
	# a la cueva grande
	rampa(Vector3(0, NIDO, -125.7), Vector3(0, -12, -138), 7, _carne)
	for x in [-4.0, 3.5]:
		caja(x, x + 0.5, -13, -2, -138, -126, _carne2)
	caja(-4, 4, -3, -2.4, -138, -126, _carne2)


func _cueva() -> void:
	cuarto(-28, 28, -194, -137, -12, 15, _carne, _carne2, [["s", 0, 7]], _carne2, 7)
	for r in [[-24, -142, 2.6], [24, -142, 2.4], [-25, -165, 2.8], [25, -168, 2.6], [-23, -190, 3.0], [23, -190, 2.8], [0, -191, 2.4]]:
		_raiz(Vector3(r[0], -12, r[1]), r[2], 15)
	for c in [[-13, -153], [13, -153], [-13, -177], [13, -177]]:
		bultos(Vector3(c[0], -12, c[1]), Vector3(1.0, 11, 1.0), 26, 2.3, _carne2, int(c[0] * c[1]), true)
	for i in 26:                                            # colgajos del techo
		var p := Vector3(-24 + (i * 17) % 49, 2.6, -190 + (i * 23) % 51)
		_bloque(p, Vector3(0.7, 1.5 + (i * 7) % 4, 0.7), _carne).rotation.y = i
		if i % 4 == 0:
			_bloque(p + Vector3.DOWN * 2.6, Vector3.ONE * 0.5, _color(Color("9cff3a"), true))
	lampara(CUEVA + Vector3(0, 9, 0), Color("7ad85a"), 26, 1.8)
	lampara(CUEVA + Vector3(0, 6, 20), Color("8a7aff"), 18, 1.2)
	for x in [-1, 1]:
		agua(x * 21 - 6.5, x * 21 + 6.5, -193, -138, -11.88, Color(0.35, 0.9, 0.15, 0.5)).material_override.set_shader_parameter("brillo", 0.35)
