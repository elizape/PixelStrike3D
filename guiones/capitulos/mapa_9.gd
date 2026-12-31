class_name Mapa9
extends Escenario
## Playa Kriegland, el muelle con el parque de diversiones y el Palacio de Gobierno.
## Se va de sur (z alta) a norte.

const REPOSERAS := Vector3(-10, 0.05, 92)
const ASIENTO := 0.47                    # la altura a la que se sienta alguien en una reposera
const CANCHA := Vector3(8, 0.05, 96)
const CHURROS := Vector3(20, 0.05, 78)
const CASTILLO := Vector3(-16, 0.05, 78)
const CARACOLES := [Vector3(-25, 0.05, 104), Vector3(-6, 0.05, 107), Vector3(24, 0.05, 102)]
const PORTON := Vector3(2, 0, 60)
const RUEDA := Vector3(2, 9, 2)
const RADIO := 12.0
const TERROR := Vector3(16, 0.05, 32)
const FUSIBLES := [Vector3(20, 0.05, 27.5), Vector3(-13, 3.05, 31)]
const PUERTA_PALACIO := Vector3(2, 0.05, -60)
const SALON := Vector3(2, 0.05, -124)
const PUERTA_SALON := Vector3(2, 0, -100.2)

var rueda := Node3D.new()
var cabinas: Array = []
var porton: Objetos.Persiana
var blindada: Objetos.Persiana
var salon: Objetos.Persiana
var puerta_terror: Objetos.Persiana
var calesita := Node3D.new()
var munecos: Array = []
var luces_terror: Array = []
var castillo: Array = []
var _cielo_rojo: MeshInstance3D
var _cielo: MeshInstance3D
var _arena: StandardMaterial3D
var _madera: StandardMaterial3D
var _marmol: StandardMaterial3D
var _roja := {ambiente = Color("d87a80"), energia = 0.62, niebla = Color("7a2a30"), densidad = 0.007, sol = 0.75, fondo = Color("5a1a20")}
var _t := 0.0
var girando := 0.0


func _ready() -> void:
	_ambiente({fondo = Color("ffb27a"), ambiente = Color("ffd8c0"), energia = 0.5, niebla = Color("ffc090"), densidad = 0.0035, luz = Color("ffd8a8"), fuerza = 0.72, giro = Vector3(-0.72, 0.9, 0),
		edificios = [Color("c87a6a"), Color("d8a07a"), Color("8a6a8a"), Color("b86a5a")]})
	boveda([Color("ffd08a"), Color("ffb27a"), Color("ff9a7a"), Color("e87a8a"), Color("a86a9a"), Color("6a5a9a")])
	_cielo = get_child(-1)
	boveda([Color("ff5a3a"), Color("d83a34"), Color("a82430"), Color("7a1a2c"), Color("4a1024"), Color("260a18")])
	_cielo_rojo = get_child(-1)
	_cielo_rojo.visible = false
	astro(Vector3(-270, 34, 60), 13, Color("fff0b0"), 3.0)
	_arena = _material_pixel(Color("d8b884"), 3.0, 0.07)
	_madera = _material_pixel(Color("a8784e"), 1.6, 0.12)
	_marmol = _material_pixel(Color("e8dcd0"), 3.0, 0.05)
	agua(-300, 200, -34, 260, -1.6, Color(0.12, 0.5, 0.62, 0.8))
	_playa()
	_parque()
	_vuelta_al_mundo()
	_avenida()
	_palacio()


func palmera(p: Vector3, alto := 6.0) -> void:
	for i in 6:
		_bloque(p + Vector3(sin(i * 0.4) * 0.35 * i * 0.4, (i + 0.5) * alto / 6, 0), Vector3(0.45, alto / 6 + 0.05, 0.45), _color(Color("8a6240") if i % 2 else Color("74502f")))
	var copa := p + Vector3(sin(2.0) * 0.8, alto, 0)
	for i in 7:
		var a := i * TAU / 7
		for k in 3:
			_bloque(copa + Vector3(cos(a), 0, sin(a)) * (0.6 + k * 0.85) + Vector3.UP * (0.25 - k * k * 0.22), Vector3(0.95, 0.14, 0.6), _color(Color("4a9a4a") if k % 2 else Color("3a8040"))).rotation.y = -a


func sombrilla(p: Vector3, color: Color) -> void:
	_bloque(p + Vector3.UP * 1.3, Vector3(0.1, 2.6, 0.1), _color(Color("f0e8d8")))
	for i in 3:
		_bloque(p + Vector3.UP * (2.4 + i * 0.2), Vector3(3.0 - i * 0.95, 0.2, 3.0 - i * 0.95), _color(color if i % 2 == 0 else Color("fff4e0")))


func reposera(p: Vector3, giro: float, color: Color) -> void:
	var raiz := Node3D.new()
	raiz.position = p
	raiz.rotation.y = giro
	add_child(raiz)
	for x: Array in [[Vector3(0, 0.42, 0), Vector3(0.95, 0.1, 1.5), color, 0.0], [Vector3(0, 0.85, 0.95), Vector3(0.95, 0.1, 1.1), color.lightened(0.2), -0.95], [Vector3(-0.42, 0.2, 0), Vector3(0.08, 0.4, 1.4), Color("f0e8d8"), 0.0], [Vector3(0.42, 0.2, 0), Vector3(0.08, 0.4, 1.4), Color("f0e8d8"), 0.0]]:
		var m := _bloque(x[0], x[1], _color(x[2]))
		m.rotation.x = x[3]
		m.reparent(raiz, false)


## Afiche con la cara del presidente. Está en todos lados.
func afiche(p: Vector3, giro: float, tam := 2.4) -> void:
	var m := _color(Color.WHITE)
	m.albedo_texture = load("res://imagenes/retrato_klein.png")
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
	var raiz := Node3D.new()
	raiz.position = p
	raiz.rotation.y = giro
	add_child(raiz)
	var tabla := _bloque(Vector3(0, 0, 0.06), Vector3(tam * 1.15, tam * 1.35, 0.1), _color(Color("2c3a6a")))
	tabla.reparent(raiz, false)
	var cara := MeshInstance3D.new()
	cara.mesh = QuadMesh.new()
	cara.mesh.size = Vector2(tam, tam)
	cara.material_override = m
	cara.position = Vector3(0, 0.1 * tam, -0.01)
	cara.rotation.y = PI
	raiz.add_child(cara)


func _playa() -> void:
	piso(-26, 30, 60, 114, 0, _arena)
	rampa(Vector3(-26, 0, 87), Vector3(-36, -2.4, 87), 54, _arena)
	limite(-34, -33, -4, 5, 58, 116)
	limite(-36, 32, -2, 6, 113, 114)
	for i in 9:                                               # piedras al sur y médanos al este
		bultos(Vector3(-28 + i * 7, 0, 114), Vector3(3, 1.6, 1), 7, 1.8, _material_pixel(Color("8a7468"), 1.6, 0.12), i)
	caja(30, 33, -1, 3.0, 56, 116, _material_pixel(Color("d8b888"), 2.4, 0.08))
	for i in 7:
		edificio(36 + (i % 2) * 5, 48, 57 + i * 8.6, 64.6 + i * 8.6, 13 + (i * 7) % 11, -1)
		palmera(Vector3(28.4, 0, 60 + i * 8.5), 5.5 + i % 3)
	for p in [[-10, 92, "e8503a"], [-19, 97, "3a8ac8"], [-2, 101, "ffb02e"], [-21, 86, "4ab87a"], [16, 106, "d8407a"], [-14, 108, "8a5ac8"]]:
		sombrilla(Vector3(p[0] - 1.8, 0, p[1] + 0.4), Color(p[2]))
		if p[1] != 92:
			reposera(Vector3(p[0], 0, p[1]), 1.4, Color(p[2]).lightened(0.3))
	reposera(REPOSERAS + Vector3(-0.8, 0, 0), -PI / 2, Color("3f82c8"))
	reposera(REPOSERAS + Vector3(-0.8, 0, 2.2), -PI / 2, Color("4ad8a0"))
	# cancha de paleta
	for v in [[-5, 5, -4, -3.8], [-5, 5, 3.8, 4], [-5, -4.8, -4, 4], [4.8, 5, -4, 4]]:
		_bloque(CANCHA + Vector3((v[0] + v[1]) / 2.0, 0.0, (v[2] + v[3]) / 2.0), Vector3(v[1] - v[0], 0.06, v[3] - v[2]), _color(Color("fff4e0")))
	puesto(CHURROS + Vector3(2, 0, 0), 90, Color("ffb02e"))
	neon(CHURROS + Vector3(2.0, 3.6, 0), -PI / 2, Color("ff8a3a"), 3)
	for i in 4:                                               # el castillo crece con cada caracol
		var c := Node3D.new()
		add_child(c)
		for k in 4:
			var p := CASTILLO + Vector3([-1, 1, -1, 1][k] * (0.9 - i * 0.18), i * 0.55 + 0.2, [-1, -1, 1, 1][k] * (0.9 - i * 0.18))
			_bloque(p, Vector3(0.6, 0.6, 0.6), _color(Color("d8b478"))).reparent(c)
		_bloque(CASTILLO + Vector3(0, i * 0.55 + 0.1, 0), Vector3(1.7 - i * 0.36, 0.5, 1.7 - i * 0.36), _color(Color("e0bc80"))).reparent(c)
		c.visible = i == 0
		castillo.append(c)
	_bloque(CASTILLO + Vector3(0, 2.6, 0), Vector3(0.08, 1.0, 0.08), _color(Color("8a6240"))).reparent(castillo[3])
	_bloque(CASTILLO + Vector3(0.3, 2.9, 0), Vector3(0.6, 0.35, 0.05), _color(Color("e8503a"))).reparent(castillo[3])
	# la baranda del muelle, con el portón
	for v in [[-26, 0.2], [3.8, 30]]:
		caja(v[0], v[1], 0, 1.6, 59.8, 60.2, _madera)
	limite(-36, -1, 1.6, 5, 59.6, 60.4)
	limite(5, 30, 1.6, 5, 59.6, 60.4)
	porton = Objetos.Persiana.crear(self, PORTON, 3.8, 2.2)
	for x in [-0.2, 4.2]:
		caja(x - 0.3, x + 0.3, 0, 5, 59.7, 60.3, _color(Color("e8503a")))
	caja(-0.6, 4.6, 5, 5.9, 59.7, 60.3, _color(Color("fff4e0")), false)
	neon(Vector3(2, 5.4, 60.4), 0, Color("ff5a8a"), 4.6)
	afiche(Vector3(-6, 3.0, 60.35), PI, 2.6)
	afiche(Vector3(11, 3.0, 60.35), PI, 2.6)
	for x in [-6.0, 11.0]:
		_bloque(Vector3(x, 1.4, 60.6), Vector3(0.2, 2.8, 0.2), _madera)


func _parque() -> void:
	piso(-20, 28, 10, 60, 0, _madera)
	piso(-20, 28, -30, -6, 0, _madera)
	for x in range(-18, 29, 9):                               # pilotes
		for z in [12, 24, 36, 48, 58, -8, -18, -28]:
			_bloque(Vector3(x, -2.4, z), Vector3(0.7, 4, 0.7), _color(Color("6a4830")))
	for v in [[-20.2, -20, 10, 60], [28, 28.2, 10, 60], [-20.2, -20, -30, -6], [28, 28.2, -30, -6]]:
		caja(v[0], v[1], 0, 1.1, v[2], v[3], _madera)
		limite(v[0] - 0.2, v[1] + 0.2, 1.1, 7, v[2], v[3])
	for v in [[-20, -2, 10], [6, 28, 10], [-20, -2, -6.2], [6, 28, -6.2]]:         # baranda rota junto al agujero
		caja(v[0], v[1], 0, 1.0, v[2], v[2] + 0.2, _madera)
	bultos(Vector3(2, -1.4, 2), Vector3(14, 0.3, 6), 26, 1.1, _madera, 3)
	# calesita con Zyraks en vez de caballos
	var base := Vector3(-8, 0, 45)
	for i in 16:
		var a := i * TAU / 16
		_bloque(base + Vector3(cos(a) * 3.2, 0.2, sin(a) * 3.2), Vector3(3.4, 0.4, 2.7), _color(Color("ff9ac0") if i % 2 else Color("fff4e0"))).rotation.y = -a
		_bloque(base + Vector3(cos(a) * 3.0, 4.6, sin(a) * 3.0), Vector3(4.4, 0.5, 2.6), _color(Color("e8503a") if i % 2 else Color("ffd98a"))).rotation = Vector3(0, -a, -0.25)
	pared(base + Vector3.UP * 0.2, Vector3(8.6, 0.4, 8.6))
	caja(base.x - 0.7, base.x + 0.7, 0, 5, base.z - 0.7, base.z + 0.7, _color(Color("ffd98a")))
	calesita.position = base + Vector3.UP * 0.4
	add_child(calesita)
	for i in 6:
		var a := i * TAU / 6
		var m := Modelo.new("pipo" if i % 2 else "zyrak")
		m.scale = Vector3.ONE * 0.75
		m.position = Vector3(cos(a), 0, sin(a)) * 3.2
		m.rotation.y = -a
		calesita.add_child(m)
		_bloque(Vector3(cos(a) * 3.2, 2.2, sin(a) * 3.2), Vector3(0.1, 4.4, 0.1), _color(Color("ffd98a"))).reparent(calesita, false)
	lampara(base + Vector3(0, 4, 0), Color("ffb0d0"), 13, 2.0)
	# puestos que obligan a zigzaguear
	for p in [[-15, 55, 0, "3a8ac8"], [-3, 53, 0, "ffb02e"], [9, 55, 0, "e8503a"], [21, 55, 0, "4ab87a"], [3, 41, 90, "d8407a"], [3, 34, 90, "8a5ac8"], [-17, 38, 90, "ffb02e"], [-6, 34, 180, "3a8ac8"], [-16, 14, 90, "e8503a"], [-8, 14, 180, "4ab87a"], [22, 14, 270, "ffb02e"], [-14, -12, 180, "d8407a"], [18, -12, 180, "3a8ac8"], [-14, -24, 0, "8a5ac8"], [16, -23, 0, "4ab87a"], [8, -16, 90, "e8503a"]]:
		puesto(Vector3(p[0], 0, p[1]), p[2], Color(p[3]), (p[0] + p[1]) % 2 == 0)
	for x in [[3.5, 60.0], [-19.0, 47.0], [13.0, 47.0]]:
		guirnalda(Vector3(x[0] - 12, 6, x[1] - 8), Vector3(x[0] + 14, 6, x[1] - 14))
	# taquilla con terraza: arriba está el segundo fusible
	caja(-16, -10, 0, 3, 26, 34, _material_pixel(Color("5a8ac0"), 1.8, 0.08))
	caja(-16.2, -9.8, 2.9, 3.0, 25.8, 34.2, _color(Color("fff4e0")), false)
	rampa(Vector3(-13, 0, 18), Vector3(-13, 3, 26), 2.4, _madera)
	for v in [[-16, -15.8, 26, 34], [-10.2, -10, 26, 34], [-16, -10, 33.8, 34]]:
		caja(v[0], v[1], 3, 4, v[2], v[3], _color(Color("fff4e0")))
	neon(Vector3(-9.8, 2.2, 30), -PI / 2, Color("6affff"), 4)
	# montaña rusa, de fondo
	var antes := Vector3.ZERO
	for i in 60:
		var a := i * TAU / 59
		var p := Vector3(46 + cos(a) * 15, 9 + sin(a * 3.0) * 7, 30 + sin(a) * 34)
		if i:
			var r := _bloque((p + antes) / 2.0, Vector3(1.4, 0.3, p.distance_to(antes) + 0.2), _color(Color("ff5a5a") if i % 2 else Color("fff4e0")))
			r.look_at((p + antes) / 2.0 + (p - antes))
			if i % 3 == 0:
				_bloque(Vector3(p.x, p.y / 2.0 - 1.5, p.z), Vector3(0.35, p.y + 3.0, 0.35), _color(Color("fff4e0")))
		antes = p
	_casa_del_terror()


func _casa_del_terror() -> void:
	var negro := _material_pixel(Color("3a2a44"), 1.8, 0.12)
	cuarto(8, 27.5, 20, 44, 0, 4.4, _material_pixel(Color("2a2030"), 1.6, 0.12), negro, [["s", 12, 3.0]], negro, 3.0)
	for v in [[8, 21, 36, 36.5], [14, 27.5, 30, 30.5], [14.5, 15, 39.5, 44]]:          # pasillos en zigzag
		caja(v[0], v[1], 0, 4.4, v[2], v[3], negro)
	puerta_terror = Objetos.Persiana.crear(self, Vector3(12, 3.1, 43.75), 3.0, 3.0)
	puerta_terror.visible = false
	neon(Vector3(12, 5.4, 44.3), 0, Color("8aff6a"), 6)
	for x in [9.4, 14.6]:
		_bloque(Vector3(x, 4.8, 44.2), Vector3(0.9, 1.6, 0.4), _color(Color("f0e8d8")))
	for p in [[25.6, 41, "diablillo", -90], [25.6, 33, "diablillo", -110], [10, 33.4, "diablillo", 60], [10, 22, "diablillo", 40], [17, 21.5, "gargola", 10], [25.8, 22, "diablillo", -60]]:
		var m := Modelo.new(p[2])
		m.position = Vector3(p[0], 0, p[1])
		m.rotation.y = deg_to_rad(p[3])
		m.scale = Vector3.ONE * (0.74 if p[2] == "diablillo" else 1.0)
		add_child(m)
		m.animar(0.1, 0, 1)
		munecos.append(m)
		_bloque(Vector3(p[0], 0.05, p[1]), Vector3(1.4, 0.1, 1.4), _color(Color("ffd98a")))
	for p in [[18, 40, "8aff6a"], [23.5, 33.2, "ff5aa0"], [12, 33, "8a6aff"], [18, 25, "ff6a4a"]]:
		luces_terror.append(lampara(Vector3(p[0], 3.4, p[1]), Color(p[2]), 9, 1.7))
	zona(AABB(Vector3(8, -1, 20), Vector3(19.5, 5.4, 24)), {ambiente = Color("7a6a9a"), energia = 0.3, densidad = 0.02, niebla = Color("140e1c"), sol = 0.1})


func _vuelta_al_mundo() -> void:
	for x in [-2.6, 6.6]:
		for lado in [-1, 1]:
			var pata := _bloque(Vector3(x, 3.4, 2 + lado * 4.4), Vector3(0.6, 14.6, 0.6), _color(Color("fff4e0")))
			pata.rotation.x = lado * -0.62
	add_child(rueda)
	rueda.position = RUEDA
	_bloque(Vector3.ZERO, Vector3(9.4, 1.0, 1.0), _color(Color("e8503a"))).reparent(rueda, false)
	for x in [-1.9, 1.9]:
		for i in 24:
			var a := i * TAU / 24
			var b := _bloque(Vector3(x, cos(a) * RADIO, sin(a) * RADIO), Vector3(0.3, 0.3, 3.2), _color(Color("ff9ac0") if i % 2 else Color("fff4e0")))
			b.rotation.x = a
			b.reparent(rueda, false)
			_bloque(Vector3(x * 1.1, cos(a) * RADIO, sin(a) * RADIO), Vector3(0.3, 0.3, 0.3), _color(Color("ffe88a"), true)).reparent(rueda, false)
			if i % 3 == 0:
				var r := _bloque(Vector3(x, cos(a) * RADIO / 2, sin(a) * RADIO / 2), Vector3(0.2, RADIO, 0.2), _color(Color("ffd0e0")))
				r.rotation.x = a
				r.reparent(rueda, false)
	for i in 8:
		var c := Node3D.new()
		add_child(c)
		var color := Color.from_hsv(i / 8.0, 0.55, 0.95)
		for v in [[Vector3(0, -0.1, 0), Vector3(3.4, 0.2, 2.4)], [Vector3(-1.7, 0.45, 0), Vector3(0.12, 0.9, 2.4)], [Vector3(1.7, 0.45, 0), Vector3(0.12, 0.9, 2.4)], [Vector3(0, 0.4, 1.2), Vector3(3.4, 0.8, 0.12)], [Vector3(0, 2.9, 0), Vector3(3.6, 0.2, 2.6)], [Vector3(-1.7, 1.5, 0), Vector3(0.1, 2.8, 0.1)], [Vector3(1.7, 1.5, 0), Vector3(0.1, 2.8, 0.1)]]:
			_bloque(v[0], v[1], _color(color)).reparent(c, false)
		cabinas.append(c)
	_poner_cabinas()
	lampara(RUEDA + Vector3(5, 0, 0), Color("ffc0d8"), 20, 1.6)


## Dónde está el piso de la cabina `i` cuando la rueda giró `girando`.
func cabina(i: int) -> Vector3:
	var a := girando + i * TAU / 8 + deg_to_rad(42)
	return RUEDA + Vector3(0, -cos(a) * RADIO, sin(a) * RADIO)


func _poner_cabinas() -> void:
	rueda.rotation.x = -girando
	for i in 8:
		cabinas[i].position = cabina(i)


func girar(cuanto: float) -> void:
	girando += cuanto
	_poner_cabinas()


func _avenida() -> void:
	var baldosa := _material_pixel(Color("c8b8a8"), 2.6, 0.08)
	var pasto := _material_pixel(Color("6a9a4e"), 2.2, 0.12)
	piso(-26, 30, -62, -30, 0, baldosa)
	for v in [[-24, -8, -58, -35], [12, 28, -58, -35]]:
		caja(v[0], v[1], 0, 0.35, v[2], v[3], pasto)
		for i in 5:
			var p := Vector3(lerpf(v[0] + 2, v[1] - 2, (i * 3 % 5) / 4.0), 0.35, lerpf(v[2] + 2, v[3] - 2, i / 4.0))
			caja(p.x - 0.9, p.x + 0.9, 0.3, 1.7, p.z - 0.9, p.z + 0.9, _material_pixel(Color("4a7a3e"), 1.0, 0.16))
	# fuente con el presidente arriba
	for i in 12:
		var a := i * TAU / 12
		_bloque(Vector3(2 + cos(a) * 3.2, 0.4, -46 + sin(a) * 3.2), Vector3(0.6, 0.8, 1.8), _marmol).rotation.y = -a
	pared(Vector3(2, 0.4, -46), Vector3(6, 0.8, 6))
	agua(-0.6, 4.6, -48.6, -43.4, 0.55, Color(0.3, 0.7, 0.85, 0.7))
	caja(1.2, 2.8, 0, 2.2, -46.8, -45.2, _marmol)
	var e := Modelo.new("klein")
	e.position = Vector3(2, 2.2, -46)
	e.rotation.y = PI
	e.scale = Vector3.ONE * 1.6
	add_child(e)
	e.poner_postura("firme")
	e.holograma(Color("ffd98a"))
	for x in [-26.2, 30.0]:
		caja(x, x + 0.2, 0, 2.6, -62, -30, _marmol)
		limite(x, x + 0.2, 2.6, 8, -62, -30)
	caja(-26, -20, 0, 2.6, -30.2, -30, _marmol)
	caja(28, 30, 0, 2.6, -30.2, -30, _marmol)
	for i in 4:
		edificio(-46, -30, -66 + i * 11, -57 + i * 11, 14 + i * 3, -2)
		edificio(34, 50, -66 + i * 11, -57 + i * 11, 20 - i * 3, -2)
		palmera(Vector3([-22, -10, 14, 26][i], 0, -32), 6.5)
	for p in [[-4, -55], [8, -55], [2, -57.5]]:                  # barricada
		bultos(Vector3(p[0], 0, p[1]), Vector3(1.6, 0.4, 0.4), 6, 0.7, _material_pixel(Color("8a7a5a"), 1.2, 0.12), int(p[0]) + 9)
		limite(p[0] - 1.8, p[0] + 1.8, 0, 1.0, p[1] - 0.6, p[1] + 0.6)


func _palacio() -> void:
	var pared_ := _material_pixel(Color("e8d8c0"), 3.0, 0.05)
	var rojo := _material_pixel(Color("a82a3a"), 2.0, 0.08)
	var damero := _material_pixel(Color("b8a898"), 4.0, 0.14)
	cuarto(-20, 24, -100, -62, 0, 9, damero, pared_, [["s", 2, 5], ["n", 2, 5]], pared_, 4.4)
	cuarto(-22, 26, -146, -101, 0, 12, damero, pared_, [["s", 2, 5]], pared_, 4.4)
	piso(-1, 5, -101.2, -99.8, 0, damero)
	for x in [-14, -8, 12, 18]:                                 # columnas de la fachada
		caja(x - 0.8, x + 0.8, 0, 11, -61.6, -60, _marmol)
	caja(-21, 25, 9.5, 12, -63, -59.6, _marmol, false)
	for i in 6:
		_bloque(Vector3(2, 12.4 + i * 0.8, -62), Vector3(24 - i * 4, 0.8, 2), _marmol)
	afiche(Vector3(2, 8.0, -61.55), PI, 4.0)
	blindada = Objetos.Persiana.crear(self, Vector3(2, 0, -62.2), 5, 4.4)
	salon = Objetos.Persiana.crear(self, PUERTA_SALON, 5, 4.4)
	for z in [-66, -99]:
		_bloque(Vector3(2, 0.01, (z - 66) / 2.0 if z != -66 else -82.0), Vector3(4, 0.04, 34), rojo)
	# galería con escalera
	piso(-19.5, -13, -99.5, -66, 4.6, _marmol)
	piso(17, 23.5, -99.5, -66, 4.6, _marmol)
	rampa(Vector3(-10.5, 0, -70), Vector3(-10.5, 4.6, -84), 3, rojo)
	piso(-13, -9, -90, -84, 4.6, _marmol)
	rampa(Vector3(14.5, 0, -96), Vector3(14.5, 4.6, -82), 3, rojo)
	piso(13, 17, -82, -76, 4.6, _marmol)
	for v in [[-13.2, -13, -99.5, -90], [-13.2, -13, -84, -66], [17, 17.2, -99.5, -82], [17, 17.2, -76, -66], [-9.2, -9, -90, -84], [-13, -9, -90.2, -90], [13, 13.2, -82, -76], [13, 17, -76, -75.8]]:
		caja(v[0], v[1], 4.6, 5.6, v[2], v[3], _marmol)
	for x in [-13, 17]:
		for z in [-68, -76, -92, -98]:
			caja(x - 0.4, x + 0.4, 0, 4, z - 0.4, z + 0.4, _marmol)
	for i in 4:
		afiche(Vector3(-19.4, 6.8, -70 - i * 8), -PI / 2, 1.9)
		afiche(Vector3(23.4, 6.8, -70 - i * 8), PI / 2, 1.9)
	for z in [-72, -90]:
		_arana(Vector3(2, 7.6, z))
	# salón
	for x in [-14, 18]:
		for z in [-108, -118, -128, -138]:
			caja(x - 0.9, x + 0.9, 0, 12, z - 0.9, z + 0.9, _marmol)
	for p in [[-6, -112], [10, -112], [-6, -134], [10, -134]]:
		_arana(Vector3(p[0], 10, p[1]))
	_bloque(Vector3(2, 0.02, -124), Vector3(22, 0.04, 26), rojo)
	caja(-3, 7, 0, 0.6, -145, -141, _marmol)
	caja(0, 4, 0.6, 1.7, -142.4, -141.2, _material_pixel(Color("6a3a24"), 1.4, 0.1))
	afiche(Vector3(2, 6.4, -145.4), PI, 5.4)
	for i in 5:                                               # ventanales
		_bloque(Vector3(25.4, 6, -106 - i * 8), Vector3(0.1, 5, 3), _color(Color("ff8a5a"), true))
		_bloque(Vector3(-21.4, 6, -106 - i * 8), Vector3(0.1, 5, 3), _color(Color("ff8a5a"), true))
	for z in [-146, -100]:
		zona(AABB(Vector3(-22, -1, z), Vector3(48, 13, 45 if z == -146 else 38)), {ambiente = Color("ffc8a8"), energia = 0.5, densidad = 0.006, sol = 0.12, niebla = Color("5a2a2a")})


func _arana(p: Vector3) -> void:
	_bloque(p + Vector3.UP * 1.2, Vector3(0.1, 2.4, 0.1), _color(Color("d8a83a")))
	for i in 8:
		var a := i * TAU / 8
		_bloque(p + Vector3(cos(a), 0, sin(a)) * 1.3, Vector3(0.5, 0.15, 0.5), _color(Color("d8a83a")))
		_bloque(p + Vector3(cos(a), 0.3, sin(a)) * 1.3, Vector3(0.2, 0.4, 0.2), _color(Color("fff0b0"), true))
	lampara(p + Vector3.DOWN * 0.4, Color("ffdca0"), 16, 1.6)


## Se pudrió todo: el cielo se pone rojo.
func enrojecer(si := true) -> void:
	_cielo.visible = not si
	_cielo_rojo.visible = si
	if si:
		zona(AABB(Vector3(-300, -50, -400), Vector3(700, 500, 800)), {})
		_zonas.pop_back()
		_base = _roja.duplicate()
		sol.light_color = Color("ffa08a")


func _process(dt: float) -> void:
	super(dt)
	_t += dt
	calesita.rotation.y = _t * 0.35
