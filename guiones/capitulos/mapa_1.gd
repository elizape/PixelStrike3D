class_name Mapa1
extends Escenario
## Nova Baires, primera noche: autopista cortada, mercado, estación de subte y plaza.
## El norte es -Z. Se baja de la autopista (y = 6) a la calle (y = 0) y de ahí al subte (y = -7).

const TABLERO_1 := Vector3(-3, 0, 36)
const TABLERO_2 := Vector3(29, 5.3, -10)
const PALANCA := Vector3(6, 0, -24.6)
const ENTRADA_SUBTE := Vector3(0, 0, -27)
const SALIDA_SUBTE := Vector3(-36, -7, -68)
const PLAZA := Vector3(-34, 0, -98)
const VIAS := [Vector3(-42, -6.95, -58), Vector3(-41, -6.95, -56), Vector3(-41, -6.95, -60)]
const PORTALES_MERCADO := [Vector3(-20, 0.05, 20), Vector3(22, 0.05, 26), Vector3(-18, 0.05, -20), Vector3(14, 0.05, -20), Vector3(-28, 0.05, 6)]
const PORTALES_PLAZA := [Vector3(-54, 0.05, -100), Vector3(-14, 0.05, -100), Vector3(-52, 0.05, -128), Vector3(-16, 0.05, -128)]

var persiana_subte: Objetos.Persiana
var persiana_local: Objetos.Persiana
var _luces: Array[OmniLight3D] = []        # se prenden al devolver la energía
var _tubos: Array[MeshInstance3D] = []
var _focos: Array[MeshInstance3D] = []
var _asfalto: StandardMaterial3D
var _cemento: StandardMaterial3D
var _vereda: StandardMaterial3D
var _azulejo: StandardMaterial3D
var _metal: StandardMaterial3D


func _ready() -> void:
	_ambiente()
	_asfalto = _material_pixel(Color("17333c"), 4.0)
	_cemento = _material_pixel(Color("3d6670"), 2.0)
	_vereda = _material_pixel(Color("2b5660"), 3.0)
	_azulejo = _material_pixel(Color("4a7f80"), 1.6, 0.12)
	_metal = _color(Color("0c3038"))
	_autopista()
	_mercado()
	_subte()
	_plaza()
	_horizonte(Vector3(-14, 0, -32), 150.0)


func dar_luz() -> void:
	for l in _luces:
		l.visible = true
	for t in _tubos:
		t.material_override = _color(Color("d8fff4"), true)
	for i in _focos.size():
		_focos[i].material_override = _color([Color("ffd24a"), Color("ff5a7a"), Color("5affc8"), Color("ff9a3c")][i % 4], true)


func _farol(p: Vector3, hacia: Vector3, con_luz := true) -> void:
	_bloque(p + Vector3.UP * 3, Vector3(0.22, 6, 0.22), _metal)
	pared(p + Vector3.UP * 2, Vector3(0.3, 4, 0.3))
	_bloque(p + hacia * 1.1 + Vector3.UP * 6, hacia.abs() * 2.4 + Vector3.ONE * 0.18, _metal)
	var foco := _bloque(p + hacia * 2 + Vector3.UP * 5.85, Vector3(0.7, 0.14, 0.7), _color(Color("ffd9a0") if con_luz else Color("2a3a3c"), con_luz))
	var l := lampara(p + hacia * 2 + Vector3.UP * 5.2, Color("ffc27a"), 13, 1.9, con_luz)
	if not con_luz:
		_luces.append(l)
		_tubos.append(foco)


# ============================================================================
func _autopista() -> void:
	piso(-8, 8, 24, 86, 6, _asfalto)
	for x in [-8.0, 8.0]:
		limite(x - 0.3, x + 0.3, 6, 11, 24, 86)
		caja(x - 0.2, x + 0.2, 6.9, 7.15, 24, 86, _color(Color("2aa5a8")), false)
		for i in 21:
			caja(x - 0.12, x + 0.12, 6, 7, 24.5 + i * 3, 24.8 + i * 3, _metal, false)
	for i in 12:
		caja(-0.15, 0.15, 6.0, 6.03, 27 + i * 5, 29.5 + i * 5, _color(Color("1fb5b5")), false)
	limite(-8, 8, 6, 12, 85, 86)
	for i in 5:                                                          # el fondo, tapado por autos
		auto(Vector3(-6 + i * 3, 6, 82 + (i % 2) * 1.6), 0.3 * (i % 3) - 0.2, [Color("a33a2e"), Color("56607a"), Color("c08a2c")][i % 3])
	auto(Vector3(-4, 6, 68), 0.5, Color("2a7f8c"))
	auto(Vector3(4.5, 6, 61), -0.3, Color("a33a2e"))
	auto(Vector3(-2, 6, 47), 1.4, Color("56607a"))
	auto(Vector3(5, 6, 38), 0.15, Color("c08a2c"))
	# colectivo cruzado: hay que rodearlo, y atrás hay algo
	caja(-7.6, 1.6, 6.5, 9.3, 53.6, 56.4, _color(Color("b5472f")))
	caja(-7.4, 1.4, 7.8, 8.9, 53.5, 56.5, _color(Color("0d3b46")), false)
	for x in [-6.0, 0.0]:
		caja(x - 0.6, x + 0.6, 6, 6.9, 53.5, 56.5, _color(Color("10161c")), false)
	for z in [76.0, 58.0, 42.0]:
		_farol(Vector3(7.5, 6, z), Vector3.LEFT)
	_farol(Vector3(-7.5, 6, 66), Vector3.RIGHT)
	_farol(Vector3(-7.5, 6, 34), Vector3.RIGHT)
	fogata(Vector3(-4, 7.1, 69.4), 0.9)
	fogata(Vector3(-5.8, 9.3, 55), 1.2)
	fogata(Vector3(5, 7.4, 37), 0.8)
	# el tramo que se cayó
	rampa(Vector3(0, 6, 24.2), Vector3(0, 0, 4), 12, _asfalto)
	for i in 7:
		_bloque(Vector3(-6 + i * 2.1, 5.8 - (i % 3) * 0.25, 24.0), Vector3(0.12, 0.12, 1.6 + i % 2), _color(Color("8a4a30")))
	for i in 6:
		var k := Vector3([-8, 8, -7.5, 9, -9, 7.8][i], 0.5, [8, 10, 15, 17, 20, 5][i])
		var c := _bloque(k, Vector3(2.2, 1.6, 1.8), _cemento, true)
		c.rotation = Vector3(0.3 * i, i, 0.2)
	for z in [28.0, 40.0]:                                               # columnas de abajo
		for x in [-6.0, 6.0]:
			caja(x - 0.8, x + 0.8, 0, 5, z - 0.8, z + 0.8, _cemento)
	for lado in [-1, 1]:                                                 # edificios pegados a la autopista
		for i in 4:
			var a := 11.0 if lado > 0 else -23.0
			edificio(a, a + 12, 45 + i * 11.5, 56 + i * 11.5, [24.0, 17.0, 28.0, 20.0][(i + lado + 4) % 4])


func _mercado() -> void:
	piso(-34, 34, -26, 45, 0, _asfalto)
	caja(-34, 34, 0, 5, 44, 45, _cemento)
	for v in [[-34, 34, -26, -23.5], [-34, -31, -4, 44], [31, 34, 4, 44]]:
		caja(v[0], v[1], 0.0, 0.14, v[2], v[3], _vereda, false)
	for i in 6:                                                          # los costados
		edificio(-46, -34, -26 + i * 12, -14.3 + i * 12, [19.0, 26.0, 15.0, 22.0, 30.0, 18.0][i])
		edificio(34, 46, -26 + i * 12, -14.3 + i * 12, [25.0, 17.0, 28.0, 16.0, 23.0, 31.0][i])
	edificio(-34, -10.5, 45, 56, 14)
	edificio(23, 34, 45, 56, 18)
	# fachada norte, con la boca del subte en el medio
	edificio(-34, -20, -38, -26, 21)
	edificio(-20, -4, -38, -26, 15)
	edificio(4, 20, -38, -26, 18)
	edificio(20, 34, -38, -26, 24)
	caja(-4, 4, 4, 13, -38, -26, _edificios[1])
	caja(-5, 5, 4, 5.4, -26.4, -25.4, _color(Color("062a33")), false)
	for i in 5:
		caja(-3.6 + i * 1.5, -2.7 + i * 1.5, 4.35, 5.05, -25.4, -25.3, _color(Color("ffd93b"), true), false)
	persiana_subte = Objetos.Persiana.crear(self, Vector3(0, 0, -26), 8, 4)
	caja(5.6, 6.4, 0, 1.3, -25.8, -25.2, _metal)
	caja(5.8, 6.2, 1.0, 1.2, -25.2, -25.1, _color(Color("ff5a3a"), true), false)
	# techo con escalera de obra: el tablero 2 está arriba
	caja(18, 34, 0, 5.3, -14, 2, _edificios[2])
	rampa(Vector3(26, 0, 21), Vector3(26, 5.3, 2), 4, _color(Color("8a5a34")))
	for z in [6.0, 11.0, 16.0]:
		for x in [24.2, 27.8]:
			caja(x - 0.1, x + 0.1, 0, 5.3 * (21 - z) / 19 + 1, z - 0.1, z + 0.1, _color(Color("c08a2c")), false)
	caja(24.3, 27.7, 0, 1.8, 9.5, 12.5, _color(Color("6b4a2e")))              # cajones: abajo no se pasa
	caja(24.5, 27.5, 0, 0.8, 12.5, 16.5, _color(Color("7d5836")))
	for b in [[18, 18.3, -14, 2], [18, 34, -14, -13.7], [18, 23.6, 1.7, 2], [28.4, 34, 1.7, 2]]:
		caja(b[0], b[1], 5.3, 6.1, b[2], b[3], _cemento)
	caja(20, 23, 5.3, 6.8, -10, -7, _metal)                              # tanque y extractores
	caja(24, 25.4, 5.3, 6.4, -4, -2.6, _cemento)
	neon(Vector3(17.8, 3.6, -6), PI / 2, Color("ff4fb4"), 4)
	# puestos del mercado
	var telas := [Color("3caa6e"), Color("c8503c"), Color("e0a83a"), Color("4a78b8"), Color("a05ab0")]
	var puestos := [[-14, -16], [-8, -16], [8, -17], [13, -9], [-15, -7], [-6, -8], [2, -10], [-17, 4], [14, 3]]
	for i in puestos.size():
		_puesto(Vector3(puestos[i][0], 0, puestos[i][1]), telas[i % 5], i)
	# local cerrado: adentro hay alguien
	var pared_ := _material_pixel(Color("1a4a54"), 2.0)
	caja(-34, -24, 0, 4.2, -3.4, -3, pared_)
	caja(-34, -24, 0, 4.2, -13, -12.6, pared_)
	caja(-24.4, -24, 0, 4.2, -5, -3, pared_)
	caja(-24.4, -24, 0, 4.2, -13, -11, pared_)
	caja(-34, -23.6, 4.2, 4.6, -13.2, -2.8, _cemento)
	caja(-33.6, -32.6, 0, 2.2, -12, -4, _color(Color("6b4a2e")))
	persiana_local = Objetos.Persiana.crear(self, Vector3(-24.2, 0, -8), 6, 4.2, PI / 2)
	caja(-24, -23.8, 1.0, 1.4, -4.2, -3.8, _color(Color("ffd93b"), true), false)
	neon(Vector3(-23.6, 5.2, -8), -PI / 2, Color("28e0e0"), 4)
	_luces.append(lampara(Vector3(-28, 3.4, -8), Color("ffe0b0"), 8, 1.6, false))
	# abajo de la autopista
	caja(TABLERO_1.x - 0.7, TABLERO_1.x + 0.7, 0, 2.1, 36.6, 37.1, _metal)
	caja(TABLERO_1.x - 0.3, TABLERO_1.x + 0.3, 1.2, 1.6, 36.5, 36.6, _color(Color("ff5a3a"), true), false)
	lampara(Vector3(-3, 3.8, 34), Color("ff7a4a"), 10, 1.4)
	caja(TABLERO_2.x - 0.7, TABLERO_2.x + 0.7, 5.3, 7.4, -12, -11.5, _metal)
	caja(TABLERO_2.x - 0.3, TABLERO_2.x + 0.3, 6.5, 6.9, -11.5, -11.4, _color(Color("ff5a3a"), true), false)
	lampara(Vector3(28, 9, -8), Color("ff7a4a"), 11, 1.4)
	for z in [-20.0, -12.5, -5.0]:                                       # guirnaldas entre los puestos
		_focos.append_array(guirnalda(Vector3(-19, 5.2, z), Vector3(-1, 5.4, z + 1.5)))
		_focos.append_array(guirnalda(Vector3(-1, 5.4, z + 1.5), Vector3(17.5, 5.2, z)))
		for p in [[-19, z], [-1, z + 1.5], [17.5, z]]:
			caja(p[0] - 0.09, p[0] + 0.09, 0, 5.4, p[1] - 0.09, p[1] + 0.09, _metal)
		_luces.append(lampara(Vector3(-10, 4, z), Color("ffb46a"), 11, 1.4, false))
		_luces.append(lampara(Vector3(8, 4, z), Color("ff9a7a"), 11, 1.4, false))
	fogata(Vector3(-10, 1.1, -21), 1.0)
	fogata(Vector3(9, 1.0, 11), 0.8)
	fogata(Vector3(-24, 1.2, 32), 1.0)
	auto(Vector3(-22, 0, 14), 0.7, Color("c08a2c"))
	auto(Vector3(16, 0, 24), 1.5, Color("2a7f8c"))
	auto(Vector3(-24, 0, 33), 0.1, Color("56607a"))
	auto(Vector3(-10, 0, -21), 1.5, Color("a33a2e"))
	_farol(Vector3(-20, 0, -2), Vector3.RIGHT, false)
	_farol(Vector3(16.5, 0, 8), Vector3.LEFT, false)
	_farol(Vector3(-9, 0, -22), Vector3.BACK, false)
	_farol(Vector3(11, 0, -22), Vector3.BACK, false)
	_farol(Vector3(-28, 0, 24), Vector3.RIGHT)
	_farol(Vector3(30, 0, 30), Vector3.LEFT)


func _puesto(p: Vector3, tela: Color, i: int) -> void:
	caja(p.x - 1.7, p.x + 1.7, 0, 1.0, p.z - 0.7, p.z + 0.7, _color(Color("6b4a2e")))
	for x in [-1.6, 1.6]:
		caja(p.x + x - 0.07, p.x + x + 0.07, 0, 2.7, p.z - 0.07, p.z + 0.07, _metal, false)
	for k in 6:
		caja(p.x - 2.1 + k * 0.7, p.x - 1.4 + k * 0.7, 2.6, 2.75, p.z - 1.3, p.z + 1.3, _color(tela if k % 2 else Color("d8e6dc")), false)
	for k in 5:
		caja(p.x - 1.4 + k * 0.6, p.x - 1.0 + k * 0.6, 1.0, 1.25 + 0.1 * ((k + i) % 3), p.z - 0.3, p.z + 0.2,
			_color([Color("e8a030"), Color("c83a3a"), Color("6ab04a")][(k + i) % 3]), false)


func _subte() -> void:
	rampa(Vector3(0, 0, -26), Vector3(0, -7, -46), 8, _azulejo)
	for x in [-4.4, 4.0]:
		caja(x, x + 0.4, -8, 4, -46, -26, _azulejo)
	caja(-4.4, 4.4, 0.6, 1.4, -46, -37.8, _cemento)
	caja(-4.4, 4.4, -2, 1, -46.4, -46, _azulejo)
	for i in 4:                                                          # tubos de la escalera
		_tubo(Vector3(0, 0.4 - i * 0.05 if i > 1 else 3.7, -29 - i * 5), Vector3(1.6, 0.1, 0.2))
	piso(-46, 24, -70, -46, -7, _asfalto)
	piso(-46, 24, -54, -46, -6.94, _azulejo)
	piso(-46, 24, -70, -62, -6.94, _azulejo)
	caja(-46, 24, -2, -1.4, -70, -46, _cemento)                          # techo
	for t in [[-46, -4.4], [4.4, 24]]:
		caja(t[0], t[1], -7, -2, -46, -45.6, _azulejo)
	caja(-46, -40, -7, -2, -70.4, -70, _azulejo)
	caja(-32, 24, -7, -2, -70.4, -70, _azulejo)
	caja(24, 24.4, -7, -2, -70, -46, _azulejo)
	caja(-46.4, -46, -7, -2, -70, -46, _color(Color("020a0c")))
	for z in [-60.0, -56.0]:                                             # vías
		caja(-46, 24, -6.98, -6.88, z - 0.1, z + 0.1, _color(Color("7aa0a6")), false)
	for i in 35:
		caja(-45.5 + i * 2, -45 + i * 2, -6.99, -6.93, -61, -55, _color(Color("4a3426")), false)
	for z in [-54.0, -62.0]:
		caja(-46, 24, -6.93, -6.9, z - 0.2, z + 0.2, _color(Color("ffd93b")), false)
	for i in 6:                                                          # columnas de los andenes
		for z in [-50.5, -65.5]:
			caja(-40.5 + i * 12, -39.5 + i * 12, -7, -2, z - 0.5, z + 0.5, _azulejo)
	_vagon(-10, 3.6)
	_vagon(7, 20.6)
	# derrumbes: obligan a cruzar las vías dos veces
	for d in [[-14, -50], [-20, -66]]:
		limite(d[0] - 1.5, d[0] + 1.5, -7, -2, d[1] - 4, d[1] + 4)
		for i in 9:
			var b := _bloque(Vector3(d[0] - 1 + (i % 3), -6.4 + (i / 3) * 1.4, d[1] - 3 + (i * 5 % 7)), Vector3(2.4, 1.7, 2.6), _cemento)
			b.rotation = Vector3(i * 0.4, i * 0.9, i * 0.3)
	for i in 5:
		_tubo(Vector3(-38 + i * 14, -2.1, -50), Vector3(3, 0.1, 0.25))
		_tubo(Vector3(-38 + i * 14, -2.1, -66), Vector3(3, 0.1, 0.25))
	lampara(Vector3(-36, -3.5, -58), Color("ff4030"), 12, 1.6)           # señal al fondo del túnel
	neon(Vector3(-36, -2.9, -69.8), PI, Color("7dff6a"), 5)
	rampa(Vector3(-36, -7, -69.8), Vector3(-36, 0, -90), 8, _azulejo)
	for x in [-40.4, -32.0]:
		caja(x, x + 0.4, -8, 3, -90, -70, _azulejo)
	# la ciudad de arriba, para que no se vea el hueco
	for i in 6:
		edificio(-46 + i * 12, -34.4 + i * 12, -70, -46, 16 + (i * 7) % 13, -1.4)
	edificio(-62, -40.4, -90, -70, 22, -1)
	edificio(-31.6, -14, -90, -70, 17, -1)
	edificio(-14, 6, -90, -70, 25, -1)


func _tubo(p: Vector3, tam: Vector3) -> void:
	_tubos.append(_bloque(p, tam, _color(Color("2a4a4a"))))
	_luces.append(lampara(p + Vector3.DOWN * 0.8, Color("bff6e8"), 9, 1.3, false))


func _vagon(x0: float, x1: float) -> void:
	caja(x0, x1, -6.6, -3.2, -60.2, -55.8, _color(Color("b8472e")))
	caja(x0 + 0.1, x1 - 0.1, -3.2, -2.9, -59.8, -56.2, _color(Color("d8dcd2")), false)
	caja(x0 - 0.05, x1 + 0.05, -4.9, -4.7, -60.3, -55.7, _color(Color("e8d8a0")), false)
	var n := int((x1 - x0) / 2.2)
	for i in n:
		caja(x0 + 0.7 + i * 2.2, x0 + 2.0 + i * 2.2, -4.5, -3.5, -60.3, -55.7, _color(Color("0d3b46")), false)


func _plaza() -> void:
	var baldosa := _material_pixel(Color("35606a"), 2.0)
	piso(-62, -6, -138, -90, 0, _vereda)
	piso(-46, -22, -124, -100, 0.06, baldosa)
	for i in 5:
		edificio(-74, -62, -138 + i * 10, -128.3 + i * 10, [21.0, 28.0, 17.0, 24.0, 20.0][i])
		edificio(-6, 6, -138 + i * 10, -128.3 + i * 10, [26.0, 18.0, 23.0, 30.0, 19.0][i])
		edificio(-62 + i * 11.2, -51 + i * 11.2, -150, -138, [30.0, 22.0, 34.0, 25.0, 20.0][i])
	# monumento a los caídos de otra guerra
	for i in 3:
		caja(-38 + i, -30 - i, i * 0.45, 0.45 + i * 0.45, -116 + i, -108 - i, _cemento)
	caja(-35, -33, 1.3, 12, -113, -111, _material_pixel(Color("5d8a90"), 2.0))
	caja(-35.4, -32.6, 8.4, 8.8, -113.4, -110.6, _color(Color("ffd93b"), true), false)
	for p in [[-48, -106], [-20, -106], [-48, -120], [-20, -120], [-34, -98.5], [-34, -127]]:       # canteros
		caja(p[0] - 2.2, p[0] + 2.2, 0, 1.1, p[1] - 0.9, p[1] + 0.9, _cemento)
		caja(p[0] - 1.9, p[0] + 1.9, 1.1, 1.7, p[1] - 0.6, p[1] + 0.6, _color(Color("1c5a3c")), false)
	auto(Vector3(-56, 0, -112), 0.2, Color("56607a"))
	auto(Vector3(-11, 0, -114), 0.1, Color("a33a2e"))
	for p in [[-50, -94], [-18, -94], [-50, -132], [-18, -132]]:
		_farol(Vector3(p[0], 0, p[1]), Vector3.RIGHT if p[0] < -34 else Vector3.LEFT)
	fogata(Vector3(-56, 1.2, -112), 1.4)
	fogata(Vector3(-11, 1.2, -113), 1.4)
	fogata(Vector3(-40, 0, -134), 1.0)
	fogata(Vector3(-24, 0, -94), 0.8)
	neon(Vector3(-28, 9, -137.8), PI, Color("ffb02e"), 6)
	neon(Vector3(-61.8, 6, -104), -PI / 2, Color("ff4fb4"), 5)
