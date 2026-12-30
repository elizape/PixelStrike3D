class_name Mapa7
extends Escenario
## La base del Soberano: un patio con cuatro sectores alrededor (depósito, generadores, comunicaciones y
## bóveda), el montacargas (y = -100) y la sala de Sarn (y = -200).

const SIRENAS := [Vector3(-12, 0, 44), Vector3(-39, 0, -6), Vector3(38, 0, 25), Vector3(-15, 5, -31), Vector3(33, 0, -31)]
const GENERADORES := [Vector3(31, 0, 8), Vector3(47, 0, 18)]
const PALANCA := Vector3(-50, 4.05, 20)
const TERMINAL := Vector3(6, 0.05, 32.4)
const CONSOLA := Vector3(-10, 5.05, -30)
const BOVEDA := Vector3(33, 0.05, -21)
const MONTACARGAS := Vector3(8, 0.05, -26)
const BAJADA := Vector3(0, -100, 0)
const SALA := Vector3(0, -200, 0)
const PATIO := [Vector3(-18, 0.05, 24), Vector3(18, 0.05, 24), Vector3(-18, 0.05, -8), Vector3(18, 0.05, -8)]

var porton: Objetos.Persiana
var contenedor: MeshInstance3D
var bajando := false
var _foso: Node3D
var _luces: Array = []
var _acero: StandardMaterial3D
var _acero2: StandardMaterial3D
var _piso: StandardMaterial3D
var _oxido: StandardMaterial3D
var _t := 0.0


func _ready() -> void:
	_ambiente({fondo = Color("1c0c1a"), ambiente = Color("b08a9a"), energia = 0.62, niebla = Color("4a1e30"), densidad = 0.009, luz = Color("ffc0a0"), fuerza = 0.95,
		giro = Vector3(-0.8, -0.6, 0), edificios = [Color("33303f"), Color("3f2f38"), Color("2a3540"), Color("40343a")]})
	boveda([Color("c0502e"), Color("9a3a38"), Color("702c40"), Color("4c2044"), Color("301842"), Color("1c1034")])
	astro(Vector3(-140, 120, -260), 10, Color("ffe0d0"), 3.0, 0.15)
	_horizonte(Vector3(0, 0, 10), 150.0, [Color("5a2838"), Color("44203a")], false, Color("ffb070"))
	_acero = _material_pixel(Color("48505e"), 2.4, 0.1)
	_acero2 = _material_pixel(Color("5e4a4e"), 2.4, 0.12)
	_piso = _material_pixel(Color("3e3a44"), 3.0, 0.12)
	_oxido = _material_pixel(Color("8a4a30"), 1.6, 0.14)
	_exterior()
	_patio()
	_deposito()
	_generadores()
	_comunicaciones()
	_boveda_()
	_bajada()
	_sala()
	zona(AABB(Vector3(-56, -1, -10), Vector3(34, 12, 36)), {ambiente = Color("a0a8c0"), energia = 0.5, niebla = Color("141822"), densidad = 0.014, sol = 0.0})
	zona(AABB(Vector3(22, -1, 0), Vector3(32, 10, 28)), {ambiente = Color("d0a070"), energia = 0.5, niebla = Color("2a1808"), densidad = 0.014, sol = 0.0})
	zona(AABB(Vector3(22, -1, -34), Vector3(22, 8, 26)), {ambiente = Color("90c0d0"), energia = 0.55, niebla = Color("0a1a20"), densidad = 0.012, sol = 0.0})
	zona(AABB(Vector3(-40, -110, -40), Vector3(80, 60, 80)), {ambiente = Color("b09080"), energia = 0.55, niebla = Color("1a0c08"), densidad = 0.014, sol = 0.0, fondo = Color("080404")})
	zona(AABB(Vector3(-60, -215, -60), Vector3(120, 60, 120)), {ambiente = Color("a890c0"), energia = 0.6, niebla = Color("160c20"), densidad = 0.01, sol = 0.0, fondo = Color("060308")})


func _reflector(p: Vector3, hacia: Vector3) -> void:
	caja(p.x - 0.4, p.x + 0.4, 0, 9, p.z - 0.4, p.z + 0.4, _acero)
	var m := _bloque(p + Vector3.UP * 9.4, Vector3(2.0, 1.2, 0.8), _color(Color("ffe8c0"), true))
	m.look_at(hacia)
	var l := SpotLight3D.new()
	l.position = p + Vector3.UP * 9.0
	l.spot_range = 34
	l.spot_angle = 38
	l.light_energy = 3.0
	l.light_color = Color("ffe0b0")
	add_child(l)
	l.look_at(hacia)


func _contenedor(p: Vector3, color: Color, a_lo_largo := true) -> void:
	var t := Vector3(6, 3, 2.6) if a_lo_largo else Vector3(2.6, 3, 6)
	var mat := _material_pixel(color, 1.4, 0.1)
	caja(p.x - t.x / 2, p.x + t.x / 2, p.y, p.y + t.y, p.z - t.z / 2, p.z + t.z / 2, mat)
	for i in 4:
		var k := -2.2 + i * 1.45
		_bloque(p + (Vector3(k, 1.5, 0) if a_lo_largo else Vector3(0, 1.5, k)), Vector3(0.15, 2.8, 2.75) if a_lo_largo else Vector3(2.75, 2.8, 0.15), _color(color.darkened(0.3)))


# ============================================================================
func _exterior() -> void:
	piso(-26, 26, 30, 66, 0, _material_pixel(Color("5a463e"), 4.0, 0.14))
	for v in [[-26.5, -26, 30, 66], [26, 26.5, 30, 66], [-26, 26, 66, 66.5]]:
		caja(v[0], v[1], 0, 3.2, v[2], v[3], _acero2)
		limite(v[0], v[1], 3.2, 9, v[2], v[3])
	for s in [[-20, 60, 1], [20, 58, 2], [-22, 38, 3], [12, 48, 4]]:
		bultos(Vector3(s[0], 0, s[1]), Vector3(2, 0.8, 2), 8, 1.3, _material_pixel(Color("6a4a3e"), 2.0, 0.14), s[2], true)
	_contenedor(Vector3(-4, 0, 50), Color("a0522e"))
	_contenedor(Vector3(16, 0, 42), Color("3a6a7a"), false)
	_contenedor(Vector3(6, 0, 57), Color("7a7a4a"), false)
	_reflector(Vector3(-22, 0, 33), Vector3(-6, 0, 50))
	_reflector(Vector3(22, 0, 33), Vector3(8, 0, 48))
	# muralla con la entrada
	caja(-56, -4, 0, 8, 29, 30, _acero)
	caja(4, 54, 0, 8, 29, 30, _acero)
	caja(-4, 4, 5, 8, 29, 30, _acero)
	for x in range(-24, 26, 6):
		_bloque(Vector3(x, 6.6, 30.1), Vector3(2.4, 0.3, 0.1), _color(Color("ff5a3a"), true))
	porton = Objetos.Persiana.crear(self, Vector3(0, 0, 29.5), 8, 5)
	caja(5.2, 6.8, 0, 1.4, 30.6, 31.2, _color(Color("1a1c26")))
	caja(5.4, 6.6, 1.4, 2.4, 30.7, 30.9, _color(Color("6aff9a"), true))
	lampara(Vector3(6, 2.6, 32), Color("6aff9a"), 6, 1.4)


func _patio() -> void:
	piso(-22, 22, -14, 30, 0, _piso)
	var caza: ArrayMesh = Bestiario.mallas("caza").torso
	for p in [Vector3(-11, 1.3, 6), Vector3(12, 1.3, 14)]:
		var m := MeshInstance3D.new()
		m.mesh = caza
		m.scale = Vector3.ONE * 1.5
		m.position = p
		m.rotation.y = p.x * 0.1
		add_child(m)
		pared(p, Vector3(4, 2.6, 4))
		for i in 8:
			var a := i * TAU / 8
			_bloque(Vector3(p.x + cos(a) * 5, 0.02, p.z + sin(a) * 5), Vector3(1.2, 0.04, 0.4), _color(Color("ffc83c"), true)).rotation.y = -a + PI / 2
	_contenedor(Vector3(4, 0, 2), Color("a0522e"))
	_contenedor(Vector3(-4, 0, 20), Color("4a6a4a"), false)
	_contenedor(Vector3(17, 0, 1), Color("7a4a6a"), false)
	_reflector(Vector3(-20, 0, 28), Vector3(-4, 0, 10))
	_reflector(Vector3(20, 0, 28), Vector3(6, 0, 8))
	for x in range(-18, 20, 9):
		_bloque(Vector3(x, 0.02, 10), Vector3(0.3, 0.04, 30), _color(Color("8a7a3a")))
	# rampa a comunicaciones y boca del montacargas
	rampa(Vector3(-20, 0, -2), Vector3(-20, 5, -14), 3.4, _acero2)
	caja(-22.5, -22, 0, 9, -14.5, -9.5, _acero)
	caja(-6, 1, 0, 8, -14.5, -14, _acero)
	caja(15, 22, 0, 8, -14.5, -14, _acero)
	caja(1, 15, 5, 8, -14.5, -14, _acero)
	piso(-6, 22, -38, -14, 0, _piso)
	caja(-6, 22, 0, 8, -38.5, -38, _acero)
	caja(-0.5, 0, 0, 8, -38, -14, _acero)
	caja(16, 16.5, 0, 8, -38, -14, _acero)
	for z in [-19.0, -33.0]:
		_bloque(Vector3(8, 0.03, z), Vector3(13, 0.05, 0.6), _color(Color("ffc83c"), true))
	for x in [1.5, 14.5]:
		_bloque(Vector3(x, 0.03, -26), Vector3(0.6, 0.05, 14), _color(Color("ffc83c"), true))
	lampara(Vector3(8, 6, -26), Color("ffc070"), 16, 2.4)
	neon(Vector3(8, 6.5, -13.9), PI, Color("ffb02e"), 6)


## Contenedores apilados, una pasarela y la grúa.
func _deposito() -> void:
	cuarto(-56, -22, -10, 26, 0, 10, _piso, _acero2, [["e", 10, 7]], _acero, 5.0)
	for c in [[-32, 0, 20, "a0522e", 1], [-32, 3, 20, "3a6a7a", 1], [-40, 0, 14, "7a7a4a", 0], [-30, 0, 0, "4a6a4a", 0], [-46, 0, 2, "7a4a6a", 1], [-46, 3, 2, "a0522e", 1], [-51, 0, -5, "3a6a7a", 0], [-40, 0, 23, "4a6a4a", 1]]:
		_contenedor(Vector3(c[0], c[1], c[2]), Color(c[3]), c[4] == 1)
	rampa(Vector3(-44, 0, 10), Vector3(-52, 4, 10), 3, _oxido)
	piso(-55.5, -52, 8, 24, 4, _oxido)
	piso(-52, -48, 17, 24, 4, _oxido)
	for v in [[-52, -51.8, 11.6, 17], [-48.2, -48, 17, 24], [-52, -48, 16.8, 17]]:
		caja(v[0], v[1], 4, 5.0, v[2], v[3], _acero)
	caja(-50.6, -49.4, 4, 5.2, 21.2, 22, _color(Color("1a1c26")))
	caja(-50.2, -49.8, 5.2, 6.0, 21.4, 21.7, _color(Color("ff5a3a"), true))
	# grúa: riel, cable y el contenedor colgado sobre la sirena
	caja(-55, -23, 9.0, 9.5, -6.4, -5.6, _oxido, false)
	_bloque(Vector3(-39, 8.4, -6), Vector3(0.14, 1.4, 0.14), _color(Color("202020")))
	contenedor = _bloque(Vector3(-39, 6.4, -6), Vector3(6, 2.6, 2.6), _material_pixel(Color("c8a02e"), 1.4, 0.1))
	for p in [[-30, 8], [-46, 16], [-36, -2], [-50, 4]]:
		lampara(Vector3(p[0], 7.5, p[1]), Color("a8c8ff"), 15, 1.9)
		_bloque(Vector3(p[0], 9.7, p[1]), Vector3(3, 0.2, 0.7), _color(Color("d8e8ff"), true))


func _generadores() -> void:
	cuarto(22, 54, 0, 28, 0, 8, _piso, _oxido, [["o", 10, 7]], _acero, 5.0)
	for p in [[28, 22], [42, 6], [38, 14], [50, 8], [30, 15]]:
		caja(p[0] - 1.2, p[0] + 1.2, 0, 5.5, p[1] - 1.2, p[1] + 1.2, _acero)
		for h in 3:
			caja(p[0] - 1.3, p[0] + 1.3, 1.0 + h * 1.5, 1.3 + h * 1.5, p[1] - 1.3, p[1] + 1.3, _color(Color("ff9a2e"), true), false)
	for z in [4.0, 12.0, 24.0]:
		_bloque(Vector3(38, 6.8, z), Vector3(31, 0.5, 0.5), _oxido)
	for p in [[31, 8], [47, 18], [40, 24], [48, 4]]:
		_luces.append(lampara(Vector3(p[0], 6, p[1] + 2), Color("ffa04a"), 14, 2.0))


func _comunicaciones() -> void:
	caja(-22, -6, 0, 4.5, -34, -14, _acero2)
	piso(-22, -6, -34, -14, 5, _piso)
	for v in [[-22.4, -22, -34, -14], [-22, -6, -34.4, -34]]:
		caja(v[0], v[1], 5, 6, v[2], v[3], _acero)
		limite(v[0], v[1], 6, 12, v[2], v[3])
	caja(-6.4, -6, 5, 6, -34, -14, _acero)
	caja(-18, -6, 5, 6, -14.4, -14, _acero)
	limite(-6.4, -6, 6, 10, -34, -14)
	caja(-12, -8, 5, 7.4, -33.4, -31.6, _color(Color("1a1c26")))
	for i in 3:
		_bloque(Vector3(-11.2 + i * 1.2, 6.4, -31.55), Vector3(0.9, 0.7, 0.05), _color([Color("6affff"), Color("6aff9a"), Color("ffb02e")][i], true))
	# antena
	caja(-19, -17, 5, 11, -29, -27, _acero)
	var plato := Voxel.new()
	for x in range(-9, 10):
		for y in range(-9, 10):
			if x * x + y * y < 84:
				var z := (x * x + y * y) / 16
				plato.caja(Vector3i(x, y, -z), Vector3i(x, y, -z), Color("c8c8d8") if (x + y) % 5 else Color("8a90a0"))
	plato.caja(Vector3i(0, 0, -9), Vector3i(0, 0, 0), Color("ff5a3a"), true)
	var m := MeshInstance3D.new()
	m.mesh = plato.malla(0.4)
	m.position = Vector3(-18, 13, -28)
	m.rotation = Vector3(0.7, 0.4, 0)
	add_child(m)
	lampara(Vector3(-10, 8.4, -29), Color("6affff"), 10, 1.8)


## Todo lo caro de la base, rodeado de láseres.
func _boveda_() -> void:
	cuarto(22, 44, -34, -8, 0, 7, _piso, _acero, [["o", -11, 4]], _acero, 4.0)
	caja(21.5, 22.4, 0, 8, -14.5, -13, _acero)
	for x in [26.0, 40.0]:
		for z in [-28.0, -21.0, -14.0]:
			caja(x - 1, x + 1, 0, 1.1, z - 1, z + 1, _acero2)
			_bloque(Vector3(x, 1.8, z), Vector3(0.8, 1.1, 0.8), _color([Color("ffd98a"), Color("9affd8"), Color("ffa0d0")][int(absf(z)) % 3], true)).rotation = Vector3(0.3, x, 0.3)
	caja(32, 34, 0, 0.3, -22, -20, _acero2, false)
	for i in 5:                                              # los láseres
		var h := 0.35 + i * 0.5
		_bloque(Vector3(33, h, -16), Vector3(21, 0.06, 0.06), _color(Color("ff3a3a"), true))
		_bloque(Vector3(33, h, -25), Vector3(21, 0.06, 0.06), _color(Color("ff3a3a"), true))
	_bloque(Vector3(28, 3.4, -8.6), Vector3(4, 1.0, 0.1), _color(Color("ff3a3a"), true))
	for z in [-12.0, -24.0]:
		lampara(Vector3(33, 5.4, z), Color("8ae0ff"), 14, 2.0)


# ============================================================================
## El montacargas no se mueve: lo que sube es el foso.
func _bajada() -> void:
	var o := BAJADA
	piso(-9, 9, -9, 9, o.y, _acero2)
	for i in 4:
		var d := Vector3.RIGHT.rotated(Vector3.UP, i * PI / 2)
		var c := o + d * 8.8
		var t := Vector3(0.3, 1.0, 17.6) if i % 2 == 0 else Vector3(17.6, 1.0, 0.3)
		caja(c.x - t.x / 2, c.x + t.x / 2, o.y, o.y + 1.0, c.z - t.z / 2, c.z + t.z / 2, _oxido)
		limite(c.x - t.x / 2, c.x + t.x / 2, o.y + 1, o.y + 12, c.z - t.z / 2, c.z + t.z / 2)
		_bloque(o + d * 7.6 + Vector3.UP * 0.03, Vector3(0.4, 0.05, 15.6) if i % 2 == 0 else Vector3(15.6, 0.05, 0.4), _color(Color("ffc83c"), true))
	caja(-2.6, -1.2, o.y, o.y + 1.6, -1.2, 1.2, _material_pixel(Color("a0522e"), 1.2, 0.1))
	caja(2.4, 4.4, o.y, o.y + 1.4, 2.4, 3.8, _material_pixel(Color("3a6a7a"), 1.2, 0.1))
	lampara(o + Vector3(0, 5, 0), Color("ffc070"), 18, 2.2)
	_foso = Node3D.new()
	_foso.position = o
	_foso.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	add_child(_foso)
	for k in range(-6, 8):
		for i in 4:
			var d := Vector3.RIGHT.rotated(Vector3.UP, i * PI / 2)
			var m := _bloque(d * 12.0 + Vector3.UP * k * 6.0, Vector3(1, 5.9, 25) if i % 2 == 0 else Vector3(25, 5.9, 1), _acero)
			m.reparent(_foso, false)
			var l := _bloque(d * 11.4 + Vector3.UP * (k * 6.0 + 2.0), Vector3(0.1, 0.4, 5) if i % 2 == 0 else Vector3(5, 0.4, 0.1), _color(Color("ff8a3a"), true))
			l.reparent(_foso, false)


func _sala() -> void:
	var o := SALA
	cuarto(-22, 22, -30, 22, o.y, 12, _material_pixel(Color("342c40"), 3.0, 0.08), _acero, [], _acero2)
	for x in [-12.0, 12.0]:
		for z in [-20.0, -4.0, 12.0]:
			caja(x - 1.3, x + 1.3, o.y, o.y + 12, z - 1.3, z + 1.3, _acero2)
			for h in 3:
				caja(x - 1.4, x + 1.4, o.y + 2 + h * 3, o.y + 2.3 + h * 3, z - 1.4, z + 1.4, _color(Color("c06aff"), true), false)
			lampara(Vector3(x * 0.75, o.y + 5, z), Color("b07aff"), 13, 1.7)
	caja(-7, 7, o.y, o.y + 8, -30, -29.2, _material_pixel(Color("2a2434"), 1.6, 0.1))        # la puerta al hangar
	caja(-0.15, 0.15, o.y, o.y + 8, -29.3, -29.1, _color(Color("ff5a3a"), true), false)
	for x in [-18.0, 18.0]:
		_contenedor(Vector3(x, o.y, 2), Color("4a3a5a"), false)
	for i in 5:                                              # consolas
		caja(-10 + i * 4.6, -7 + i * 4.6, o.y, o.y + 1.2, 19.6, 20.6, _color(Color("1a1626")))
		_bloque(Vector3(-8.5 + i * 4.6, o.y + 1.7, 20.4), Vector3(2.4, 0.8, 0.1), _color([Color("ff5a5a"), Color("c06aff"), Color("ffb02e")][i % 3], true))


# ============================================================================
## Empieza a sonar una alarma: luz roja que gira.
func suena(i: int) -> void:
	var luz := SpotLight3D.new()
	luz.position = SIRENAS[i] + Vector3.UP * 3.4
	luz.spot_range = 24
	luz.spot_angle = 40
	luz.light_energy = 7.0
	luz.light_color = Color("ff2a2a")
	add_child(luz)
	luz.create_tween().set_loops().tween_property(luz, "rotation:y", TAU, 1.4).from(0.0)
	_bloque(SIRENAS[i] + Vector3.UP * 3.4, Vector3(0.7, 0.8, 0.7), _color(Color("ff3a3a"), true))


## La sirena que todavía no suena.
func poner_sirenas() -> void:
	for i in range(1, 5):
		var p: Vector3 = SIRENAS[i]
		caja(p.x - 0.15, p.x + 0.15, p.y, p.y + 3.0, p.z - 0.15, p.z + 0.15, _color(Color("58626e")), false)
		_bloque(p + Vector3.UP * 3.3, Vector3(0.8, 0.6, 0.8), _color(Color("5a2020")))


func soltar_contenedor() -> void:
	var tw := contenedor.create_tween()
	tw.tween_property(contenedor, "position:y", 1.3, 0.55).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)


func apagar_generadores() -> void:
	for l: OmniLight3D in _luces:
		l.light_color = Color("ff3a2a")
		l.light_energy = 1.2


func _process(dt: float) -> void:
	super(dt)
	if bajando:
		_t += dt * 7.0
		_foso.position.y = BAJADA.y + fmod(_t, 6.0)
