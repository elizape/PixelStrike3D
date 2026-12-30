class_name Mapa12
extends Infierno
## Osario, la capital: el mercado en fiesta, la terraza con la taberna, los techos y la torre de las campanas.

const PORTERO := Vector3(0, 0.05, -12)
const PUESTERO := Vector3(-17, 0.05, 20.9)
const PINIATA := Vector3(16, 0.05, 4)
const BALCON := Vector3(23, 6.05, 24)
const TABERNA := Vector3(-14, 6.05, -55)
const VIEJA := Vector3(-28.5, 6.05, -59)
const ASCENSOR := Vector3(14, 6.05, -58)
const TORRE := Vector3(8, 36, -134)
const CELDA := Vector3(8, 36.05, -149)

var fiesta: Array = []                    # los que bailan
var porton: Objetos.Persiana
var plataforma: Node3D
var argollas: Array = []
var reja: Objetos.Persiana
var baila := true
var piniata: Node3D
var campanas: Array = []
var _t := 0.0
var _suena := 0.0
var _adoquin: StandardMaterial3D


func _ready() -> void:
	_materiales()
	_ambiente({fondo = Color("4a1a38"), ambiente = Color("b88aa8"), energia = 0.52, niebla = Color("6a2a3c"), densidad = 0.009, luz = Color("ffb890"), fuerza = 0.55, giro = Vector3(-0.75, 0.6, 0),
		edificios = [Color("a89878"), Color("8a7664"), Color("b8a888"), Color("7a5e58")]})
	cielo_de_abaddon(Vector3(0, 0, -60), Vector3(0, 0, -1), 0.9)
	_adoquin = _material_pixel(Color("7a5a5c"), 2.0, 0.14)
	_mercado()
	_terraza()
	_techos()
	_torre()
	clima(Color(1.0, 0.75, 0.4, 0.9), 90, Vector3(0.09, 0.09, 0.02), 1.0, Vector3(0.3, 0, 0.1))


## Casa de huesos: la fachada con ventanas, columnas de fémur en las esquinas y cuernos arriba.
func casa(x0: float, x1: float, z0: float, z1: float, y0: float, y1: float) -> void:
	caja(x0, x1, y0, y1, z0, z1, _edificios[absi(int(x0 * 3 + z0 * 7)) % 4])
	for x in [x0, x1]:
		for z in [z0, z1]:
			_bloque(Vector3(x, (y0 + y1) / 2.0, z), Vector3(0.9, y1 - y0 + 0.8, 0.9), hueso)
			_bloque(Vector3(x, y1 + 0.4, z), Vector3(1.5, 0.9, 1.5), hueso)
	_bloque(Vector3((x0 + x1) / 2, y1 + 0.2, (z0 + z1) / 2), Vector3(x1 - x0 + 0.6, 0.5, z1 - z0 + 0.6), hueso)


func _mercado() -> void:
	piso(-30, 30, -14, 46, 0, _adoquin)
	# la cabeza de Gólgota, que rompió la muralla
	craneo(Vector3(0, -3, 58), 8.5, 0.0)
	pared(Vector3(0, 4, 50), Vector3(60, 10, 4))
	for lado in [-1, 1]:
		caja(lado * 21 - 9, lado * 21 + 9, 0, 11, 46, 49, ladrillo)
		bultos(Vector3(lado * 10.5, 0, 45), Vector3(2.4, 2.6, 2.0), 14, 1.5, ladrillo, 4 + lado, true)
	casa(-42, -30, -14, 4, 0, 17)
	casa(-42, -30, 4, 24, 0, 24)
	casa(-42, -30, 24, 46, 0, 14)
	casa(30, 42, -14, 8, 0, 22)
	casa(30, 42, 8, 32, 0, 15)
	casa(30, 42, 32, 46, 0, 26)
	casa(-30, -5, -24, -14, 0, 20)
	casa(5, 30, -24, -14, 0, 16)
	# el balcón donde quedó una corona
	caja(18, 30, 5.4, 6, 17, 31, hueso)
	for z in [17.6, 24, 30.4]:
		_bloque(Vector3(18.6, 2.7, z), Vector3(0.8, 5.4, 0.8), hueso)
		pared(Vector3(18.6, 2.7, z), Vector3(0.8, 5.4, 0.8))
		_bloque(Vector3(18.2, 6.5, z), Vector3(0.3, 1.0, 0.3), hueso)
	argollas.append(Argolla.crear(self, Vector3(24, 10.5, 24), BALCON, 26))
	_bloque(Vector3(27, 11.0, 24), Vector3(6.4, 0.4, 0.4), hueso)
	# puestos
	for p in [[-17, 22.4, 0, "ff6a4a"], [-22, 10, 270, "ffc23a"], [-22, 32, 270, "6aff9a"], [-9, 34, 0, "c86aff"], [10, 34, 0, "ff9a3a"], [22, 10, 90, "6ac8ff"]]:
		puesto(Vector3(p[0], 0, p[1]), p[2], Color(p[3]))
	# la fuente de lava
	for i in 10:
		var a := i * TAU / 10
		_bloque(Vector3(cos(a) * 3.6, 0.5, 14 + sin(a) * 3.6), Vector3(1.6, 1.0, 2.3), hueso).rotation.y = -a
	pared(Vector3(0, 1, 14), Vector3(7.4, 2, 7.4))
	_bloque(Vector3(0, 0.75, 14), Vector3(5.6, 0.2, 5.6), _color(Color("ff8a2a"), true))
	craneo(Vector3(0, 1.0, 14), 1.7, PI)
	lampara(Vector3(0, 4.5, 14), Color("ff8a3a"), 20, 2.6)
	# banderines
	var tonos := [Color("ff5a4a"), Color("ffc23a"), Color("6aff9a"), Color("c88aff")]
	for g in [[Vector3(-30, 11, 38), Vector3(30, 12, 30)], [Vector3(-30, 13, 12), Vector3(30, 11, 18)], [Vector3(-30, 11, -4), Vector3(30, 13, 2)], [Vector3(-5, 12, -14), Vector3(12, 12, 46)]]:
		for i in 25:
			var k := i / 24.0
			var p: Vector3 = g[0].lerp(g[1], k) + Vector3.DOWN * sin(k * PI) * 3.0
			_bloque(p, Vector3(0.7, 0.8, 0.08), _color(tonos[i % 4], i % 3 == 0)).rotation.y = 0.2
	letrero(Vector3(0, 8.4, -13.4), 0, "FELIZ MILENIO", Color("ffc23a"), 1.5)
	letrero(Vector3(0, 7.0, -13.4), 0, "MAÑANA COME EL VOLCÁN", Color("ffe8c0"), 0.8)
	_bloque(Vector3(0, 7.7, -13.8), Vector3(17, 3.6, 0.3), _color(Color("3a1420")))
	porton = Objetos.Persiana.crear(self, Vector3(0, 0, -14), 10, 5.6)
	costilla(Vector3(-5.4, 0, -13.6), Vector3(5.4, 0, -13.6), 6.2, 1.2)
	# la piñata del presidente
	_bloque(PINIATA + Vector3(0, 6.2, 0), Vector3(0.12, 5.0, 0.12), _color(Color("e8d8b0")))
	piniata = Node3D.new()
	piniata.position = PINIATA + Vector3(0, 2.0, 0)
	add_child(piniata)
	var k := Modelo.new("klein")
	k.scale = Vector3.ONE * 0.9
	piniata.add_child(k)
	k.desarmar()
	k.poner_postura("firme")
	k.animar(0.1, 0, 1)
	_bloque(PINIATA + Vector3(0, 8.7, 0), Vector3(0.4, 0.4, 14), hueso)
	for z in [-7, 7]:
		_bloque(PINIATA + Vector3(0, 4.3, z), Vector3(0.5, 8.7, 0.5), hueso)
	# los invitados
	var azar := RandomNumberGenerator.new()
	azar.seed = 12
	for i in 22:
		var a := azar.randf() * TAU
		var r := azar.randf_range(6.0, 8.5)
		var p := Vector3(cos(a) * r, 0, 14 + sin(a) * r)
		if i > 13:
			p = [Vector3(13, 0, 6.4), Vector3(19, 0, 6.2), Vector3(18.5, 0, 1.6), Vector3(13.4, 0, 1.8), Vector3(-12, 0, 30), Vector3(-7, 0, 31), Vector3(-19, 0, 6), Vector3(22, 0, 38)][i - 14]
		var m := Modelo.new(["demonio", "demonio_2", "diablillo", "demonio"][i % 4])
		m.scale = Vector3.ONE * (0.62 if i % 4 == 2 else azar.randf_range(0.9, 1.1))
		m.position = p
		var hacia: Vector3 = PINIATA if i > 13 and i < 18 else Vector3(0, 0, 14)
		m.rotation.y = atan2(p.x - hacia.x, p.z - hacia.z)
		m.set_meta("giro", m.rotation.y)
		add_child(m)
		m.desarmar()
		fiesta.append(m)
	for p in [[-26, 40], [26, 42], [-26, -8], [26, -8], [-9, -11], [9, -11], [13, 24], [-12, 12]]:
		antorcha(Vector3(p[0], 0, p[1]), Color("ff8a3a") if p[1] > 0 else Color("6aff9a"))


func _terraza() -> void:
	piso(-5, 5, -26, -14, 0, _adoquin)
	rampa(Vector3(0, 0, -25), Vector3(0, 6, -39), 9, _adoquin)
	for x in [-5.5, 5.5]:
		caja(x - 0.6, x + 0.6, -1, 9, -40, -24, ladrillo)
	piso(-34, 24, -66, -38, 6, _adoquin)
	casa(-44, -34, -66, -38, 0, 22)
	casa(24, 36, -66, -38, 0, 25)
	casa(-34, -5.5, -40, -30, 0, 13)
	casa(5.5, 24, -40, -30, 0, 15)
	limite(-34, 24, 6, 12, -66.4, -66)
	# taberna
	var madera := _material_pixel(Color("6a4434"), 1.4, 0.13)
	cuarto(-33, -14, -65, -45, 6.02, 5.2, madera, hueso, [["e", -55, 4]], madera, 3.6)
	letrero(Vector3(-13.7, 10.2, -55), 90, "EL ÚLTIMO TRAGO", Color("ffc23a"), 0.8)
	_bloque(Vector3(-13.85, 10.2, -55), Vector3(0.2, 1.3, 8), _color(Color("3a1420")))
	caja(-31.5, -30, 6, 7.2, -53, -46.5, madera)
	for i in 9:
		_bloque(Vector3(-32.2, 8.0 + (i % 3) * 0.9, -52 + i * 0.6), Vector3(0.3, 0.6, 0.3), _color([Color("6aff9a"), Color("ff8a4a"), Color("c88aff")][i % 3], true))
	for p in [[-22, -50], [-20, -60], [-26, -57]]:
		caja(p[0] - 0.9, p[0] + 0.9, 6, 6.9, p[1] - 0.9, p[1] + 0.9, madera)
		_bloque(Vector3(p[0] + 0.3, 7.1, p[1]), Vector3(0.25, 0.4, 0.25), _color(Color("ffb03a"), true))
	for p in [[-23.8, -50, -90, "demonio"], [-20.4, -50.2, 90, "demonio_2"], [-20, -62, 180, "demonio_2"], [-31.0, -56, 90, "demonio"]]:
		var m := Modelo.new(p[3])
		m.position = Vector3(p[0], 6.05, p[1])
		m.rotation.y = deg_to_rad(p[2])
		m.set_meta("giro", m.rotation.y)
		add_child(m)
		m.desarmar()
		fiesta.append(m)
	for p in [[-24, -48], [-18, -62], [-28, -61], [-29, -50]]:
		lampara(Vector3(p[0], 9.6, p[1]), Color("ffa85a"), 11, 1.7)
	zona(AABB(Vector3(-33.5, 5, -65), Vector3(19.5, 6.6, 20)), {ambiente = Color("c08a70"), energia = 0.45, sol = 0.05, densidad = 0.004})
	# ascensor a vapor
	plataforma = Node3D.new()
	add_child(plataforma)
	var base := pared(Vector3(ASCENSOR.x, 5.8, ASCENSOR.z), Vector3(5, 0.5, 5))
	base.reparent(plataforma)
	_bloque(Vector3(ASCENSOR.x, 5.82, ASCENSOR.z), Vector3(5, 0.5, 5), hueso).reparent(plataforma)
	for x in [-2.6, 2.6]:
		_bloque(Vector3(ASCENSOR.x + x, 14, ASCENSOR.z - 2.4), Vector3(0.5, 18, 0.5), hueso)
		_bloque(Vector3(ASCENSOR.x + x * 0.94, 7.0, ASCENSOR.z - 2.4), Vector3(0.2, 2.2, 0.2), _color(Color("ffc23a"))).reparent(plataforma)
	for p in [[20, -42], [-10, -42], [4, -63], [20, -63], [-8, -62]]:
		antorcha(Vector3(p[0], 6, p[1]), Color("ff8a3a"))
	for g in [[Vector3(-14, 13, -45), Vector3(24, 14, -42)], [Vector3(-14, 13, -62), Vector3(24, 14, -56)]]:
		for i in 18:
			var k := i / 17.0
			_bloque(g[0].lerp(g[1], k) + Vector3.DOWN * sin(k * PI) * 2.0, Vector3(0.7, 0.8, 0.08), _color([Color("ff5a4a"), Color("ffc23a"), Color("6aff9a")][i % 3], i % 3 == 0))


func _techo(x0: float, x1: float, z0: float, z1: float, y: float) -> void:
	caja(x0, x1, y - 34, y - 1, z0, z1, _edificios[absi(int(x0 * 3 + z0 * 7)) % 4])
	piso(x0, x1, z0, z1, y, ladrillo)
	for x in [x0, x1]:
		for z in [z0, z1]:
			_bloque(Vector3(x, y - 8, z), Vector3(1.2, 18, 1.2), hueso)
			_bloque(Vector3(x, y + 1.2, z), Vector3(1.6, 1.0, 1.6), hueso)


func _techos() -> void:
	_techo(6, 24, -84, -61, 20)
	_techo(-14, 2, -94, -78, 24)
	_techo(-36, -18, -114, -94, 28)
	_techo(-4, 14, -116, -96, 28)
	piso(-18, -4, -107, -103, 28, hueso)
	for i in 5:
		costilla(Vector3(-17 + i * 3, 27, -108), Vector3(-17 + i * 3, 27, -102), 4.5, 0.6)
	for a in [[Vector3(-3, 30, -84), Vector3(-3, 24.05, -82.5)], [Vector3(-24, 34, -98), Vector3(-24, 28.05, -98)], [Vector3(6, 43, -124), Vector3(8, 36.05, -124)]]:
		argollas.append(Argolla.crear(self, a[0], a[1], 34.0))
		_bloque(a[0] + Vector3.UP * 0.7, Vector3(2.6, 0.4, 0.4), hueso)
		_bloque(a[0] + Vector3(1.3, -2.6, 0), Vector3(0.4, 7.0, 0.4), hueso)
	# chimeneas y tragaluces
	for p in [[10, -70, 20], [20, -78, 20], [-10, -90, 24], [-31, -100, 28], [-22, -110, 28], [9, -100, 28], [0, -112, 28]]:
		caja(p[0] - 1, p[0] + 1, p[2], p[2] + 2.6, p[1] - 1, p[1] + 1, ladrillo)
		_bloque(Vector3(p[0], p[2] + 2.8, p[1]), Vector3(1.4, 0.4, 1.4), _color(Color("ff8a3a"), true))
	for p in [[15, -74, 20], [-5, -86, 24], [-27, -105, 28], [5, -106, 28]]:
		_bloque(Vector3(p[0], p[2] + 0.06, p[1]), Vector3(3.4, 0.12, 3.4), _color(Color("ffb85a"), true))
		lampara(Vector3(p[0], p[2] + 2.0, p[1]), Color("ffa84a"), 11, 1.6)
	# las estatuas de verdad, con polvo
	for e in [[8, -82, 20, 0], [22, -66, 20, 90], [-12, -80, 24, 200], [0, -92, 24, 20], [-34, -96, 28, 120], [-20, -112, 28, 40], [12, -114, 28, 0], [-2, -98, 28, 200]]:
		estatua(Vector3(e[0], e[2], e[1]), deg_to_rad(e[3]))
	for p in [[24, -61, 20], [-14, -78, 24], [-18, -94, 28], [14, -96, 28]]:
		antorcha(Vector3(p[0] - signf(p[0]) * 1.4, p[2], p[1] - 1.4), Color("6aff9a"), 9)
	# más ciudad, alrededor y abajo
	var azar := RandomNumberGenerator.new()
	azar.seed = 77
	for i in 46:
		var lado := -1.0 if i % 2 else 1.0
		var x := lado * azar.randf_range(46, 120) + (4.0 if i % 4 else 0.0)
		var z := azar.randf_range(-190, 40)
		var h := azar.randf_range(8, 44)
		var w := azar.randf_range(8, 15)
		_bloque(Vector3(x, h / 2 - 8, z), Vector3(w, h + 16, w), _edificios[i % 4])
		_bloque(Vector3(x, h + 0.5, z), Vector3(w * 0.7, 1.6, w * 0.7), hueso)
		if i % 3 == 0:
			craneo(Vector3(x, h + 1, z), w * 0.32, azar.randf() * TAU)


func _torre() -> void:
	var o := TORRE
	_techo(o.x - 14, o.x + 14, o.z - 12, o.z + 12, o.y)
	for x in [-14, 14]:
		for z in [-12, 0, 12]:
			caja(o.x + x - 1.1, o.x + x + 1.1, 36, 43, o.z + z - 1.1, o.z + z + 1.1, hueso)
			craneo(Vector3(o.x + x, 43, o.z + z), 1.3, PI if z < 0 else 0.0)
	for x in [-14, 14]:
		for z in [-6, 6]:
			caja(o.x + x - 0.4, o.x + x + 0.4, 36, 37.2, o.z + z - 4.8, o.z + z + 4.8, ladrillo)
			limite(o.x + x - 0.2, o.x + x + 0.2, 36, 41, o.z + z - 4.8, o.z + z + 4.8)
	# campanas
	for x in [-9, 9]:
		var arco := Vector3(o.x + x, 36, o.z - 9.5)
		for d in [-2, 2]:
			caja(arco.x + d - 0.4, arco.x + d + 0.4, 36, 41.6, arco.z - 0.4, arco.z + 0.4, hueso)
		_bloque(arco + Vector3(0, 5.8, 0), Vector3(5.4, 0.7, 0.9), hueso)
		var c := Node3D.new()
		c.position = arco + Vector3(0, 5.4, 0)
		add_child(c)
		for k in 4:
			_bloque(Vector3(0, -0.4 - k * 0.55, 0), Vector3(1.0 + k * 0.42, 0.58, 1.0 + k * 0.42), _color(Color("d8a03a") if k % 2 else Color("b8842a"))).reparent(c, false)
		campanas.append(c)
	for p in [[-10, 8], [10, 8], [-10, -2], [10, -2]]:
		antorcha(o + Vector3(p[0], 0, p[1]), Color("6aff9a"), 12)
	# la celda
	cuarto(o.x - 12, o.x + 12, o.z - 24, o.z - 12, 36.02, 6, ladrillo, ladrillo, [["s", o.x, 5]], ladrillo, 4.0)
	reja = Objetos.Persiana.crear(self, Vector3(o.x, 36, o.z - 12.2), 5, 4)
	for i in 13:
		if absi(i - 6) > 1:
			_bloque(Vector3(o.x - 11.4 + i * 1.9, 39, o.z - 17), Vector3(0.22, 6, 0.22), hueso)
	for lado in [-1, 1]:
		limite(o.x + lado * 7.2 - 4.8, o.x + lado * 7.2 + 4.8, 36, 42, o.z - 17.2, o.z - 16.8)
	for i in 4:
		var nombre: String = ["UBOR DE TALMAT", "NINNA DE ORIEL", "VARRO DE KARN", "WALDO KLEIN"][i]
		letrero(Vector3(o.x + 5.6, 40.6 - i * 0.75, o.z - 23.42), 0, nombre, Color("e8d0a8") if i < 3 else Color("ffb07a"), 0.5)
	_bloque(Vector3(o.x + 5.6, 39.4, o.z - 23.5), Vector3(7.4, 3.8, 0.1), _color(Color("3c2226")))
	for i in 12:                                              # el polvo de siglos, también encima del último
		_bloque(Vector3(o.x + 2.6 + i * 0.55, 38.05 + (i % 3) * 0.05, o.z - 23.4), Vector3(0.6, 0.12, 0.2), _color(Color("cfc4b4")))
	caja(o.x - 11, o.x - 8, 36, 36.8, o.z - 23, o.z - 20, hueso)
	_bloque(Vector3(o.x - 4, 40.6, o.z - 23.4), Vector3(1.3, 1.3, 0.2), _color(Color("12080c")))      # el conducto
	for k in 3:
		_bloque(Vector3(o.x - 4.4 + k * 0.4, 40.6, o.z - 23.3), Vector3(0.1, 1.3, 0.1), hueso)
	lampara(Vector3(o.x + 4, 40, o.z - 20), Color("ffa85a"), 13, 2.0)
	lampara(Vector3(o.x - 5, 40, o.z - 20), Color("ffa85a"), 13, 1.8)
	lampara(Vector3(o.x, 40, o.z - 14.5), Color("8affb0"), 9, 1.4)
	zona(AABB(Vector3(o.x - 12, 35, o.z - 24), Vector3(24, 7.4, 12)), {ambiente = Color("a88090"), energia = 0.45, sol = 0.05, densidad = 0.004})


func tocar_campanas() -> void:
	_suena = 1.0


func _process(dt: float) -> void:
	super(dt)
	mover_fiesta(dt)


func mover_fiesta(dt: float) -> void:
	_t += dt
	for i in fiesta.size():
		var m: Modelo = fiesta[i]
		if not is_instance_valid(m):
			continue
		var brazos := baila and i % 4 != 2
		m.animar(dt, 0.0, 6.0)
		if baila:
			m.position.y = (6.05 if m.position.y > 3.0 else 0.0) + absf(sin(_t * 4.2 + i)) * (0.22 if i < 22 else 0.05)
			m.rotation.y = m.get_meta("giro") + sin(_t * 2.1 + i * 1.3) * 0.45
		if m.piezas.has("brazo_d"):
			m.piezas.brazo_d.rotation.x = 2.2 + sin(_t * 4.2 + i) * 0.7 if brazos else 2.6 if not baila else 0.0
			m.piezas.brazo_i.rotation.x = 2.2 - sin(_t * 4.2 + i) * 0.7 if brazos else 2.6 if not baila else 0.0
	if piniata:
		piniata.rotation = Vector3(0, sin(_t * 0.7) * 0.8, sin(_t * 1.6) * 0.12)
	for i in campanas.size():
		campanas[i].rotation.x = sin(_t * 6.0 + i * 1.5) * 0.6 * _suena
