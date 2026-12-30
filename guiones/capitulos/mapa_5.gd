class_name Mapa5
extends Escenario
## Tres lugares: el campo de naves caídas (y = 0), el interior de la nave (y = -60, dos cubiertas) y el espacio (y = 1500).

const NAVES := [Vector3(-24, 0, 22), Vector3(26, 0, 6)]
const NAVE_VIVA := Vector3(-4, 0, -46)
const BODEGA := -60.0
const ARRIBA := -54.0
const LLAVES := [Vector3(-27, BODEGA, 8), Vector3(27, BODEGA, -4)]
const TERMINAL := Vector3(5.6, BODEGA, -28.6)
const CABINA := Vector3(0, ARRIBA, -84)
const ESPACIO := Vector3(0, 1500, 0)
const PORTALES := [Vector3(-20, 0.05, -8), Vector3(20, 0.05, -18), Vector3(-10, 0.05, 30), Vector3(16, 0.05, 28)]
const PORTALES_ADENTRO := [Vector3(-7, ARRIBA + 0.05, -66), Vector3(7, ARRIBA + 0.05, -66), Vector3(-7, ARRIBA + 0.05, -57), Vector3(7, ARRIBA + 0.05, -57)]

var porton: Objetos.Persiana            # la compuerta que se cierra sola
var puerta: Objetos.Persiana            # la que se hackea
var luces: Array[OmniLight3D] = []
var _espacio: Array[Node] = []
var _tierra: Node3D
var _pasto: StandardMaterial3D
var _casco: StandardMaterial3D
var _casco2: StandardMaterial3D
var _claro: StandardMaterial3D
var _oscuro: StandardMaterial3D


func _ready() -> void:
	_ambiente({fondo = Color("6a5a9a"), ambiente = Color("c0b0d0"), energia = 0.6, niebla = Color("c890a0"), densidad = 0.006, luz = Color("ffe0b8"), fuerza = 1.15,
		giro = Vector3(-0.5, -0.7, 0), edificios = [Color("3a3f5e"), Color("463a58"), Color("34455e"), Color("4a4050")]})
	boveda([Color("ffd0a0"), Color("ffb0a0"), Color("e890a8"), Color("b078b0"), Color("7a68b0"), Color("5058a0"), Color("384488"), Color("283470")])
	astro(Vector3(150, 40, -300), 12, Color("fff0c0"))
	_pasto = _material_pixel(Color("5a6a58"), 4.0, 0.12)
	_casco = _material_pixel(Color("2a4a56"), 2.4, 0.14)
	_casco2 = _material_pixel(Color("3e6470"), 2.0, 0.1)
	_claro = _material_pixel(Color("7a98a4"), 2.0, 0.06)
	_oscuro = _color(Color("0e1a22"))
	_campo()
	_interior()
	_horizonte(Vector3.ZERO, 160.0, [Color("8a6a90"), Color("a07a98")], false)
	var antes := get_children()
	_vacio()
	_espacio.assign(get_children().filter(func(n): return n not in antes))
	for n: Node3D in _espacio:
		n.visible = false
	zona(AABB(Vector3(-60, -70, -140), Vector3(120, 30, 190)), {ambiente = Color("8ac0d0"), energia = 0.6, niebla = Color("0a1c24"), densidad = 0.012, sol = 0.0, fondo = Color("02060a")})
	zona(AABB(Vector3(-400, 1200, -400), Vector3(800, 700, 800)), {ambiente = Color("90a8d0"), energia = 0.7, niebla = Color("04060c"), densidad = 0.0, sol = 1.2, fondo = Color("03040c")})


## Al despegar se deja de dibujar el resto.
func al_espacio() -> void:
	for n in get_children():
		if n is Node3D and n != sol:
			n.visible = n in _espacio


# ============================================================================
func _nave_caida(p: Vector3, giro: float, tam: float, color: Color, viva := false) -> void:
	var raiz := Node3D.new()
	raiz.position = p
	raiz.rotation.y = giro
	add_child(raiz)
	var v := Voxel.new().elipsoide(Vector3(0, 3, 0), Vector3(9, 4.5, 15), color, false, 0.16)
	v.elipsoide(Vector3(0, 7, -4), Vector3(4.5, 3, 5.5), color.darkened(0.45))
	for lado in [-1, 1]:
		for i in 9:
			v.caja(Vector3i(lado * (8 + i), 1, -5 + i), Vector3i(lado * (8 + i), 2, 7 + i / 2), color.darkened(0.2 if i % 3 else 0.45))
		v.caja_redonda(Vector3i(lado * 6 - 2, 0, 9), Vector3i(lado * 6 + 2, 4, 17), color.darkened(0.35))
		for z in range(-8, 9, 4):
			v.caja(Vector3i(lado * 8, 4, z), Vector3i(lado * 9, 4, z + 1), Color("8affff") if viva else Color("1a2a30"), viva)
	var m := MeshInstance3D.new()
	m.mesh = v.malla(0.6 * tam)
	raiz.add_child(m)
	if not viva:
		m.rotation = Vector3(0.12, 0, 0.16)
	for c: Array in ([[Vector3(0, 2.4, 0), Vector3(9, 5, 16)], [Vector3(-7.5, 1.2, 1), Vector3(5, 1.2, 6)], [Vector3(7.5, 1.2, 1), Vector3(5, 1.2, 6)]]):
		var cuerpo := pared(Vector3.ZERO, c[1] * tam)
		cuerpo.reparent(raiz)
		cuerpo.position = c[0] * tam
		cuerpo.rotation = Vector3.ZERO


func _campo() -> void:
	piso(-50, 50, -72, 66, 0, _pasto)
	for v in [[-50.5, -50, -72, 66], [50, 50.5, -72, 66], [-50, 50, -72.5, -72], [-50, 50, 66, 66.5]]:
		limite(v[0], v[1], 0, 12, v[2], v[3])
	for i in 26:                                             # lomas del borde
		var ang := i * TAU / 26
		bultos(Vector3(cos(ang) * 60, -2, sin(ang) * 78 - 3), Vector3(6, 3, 6), 6, 9.0, _pasto, i + 3)
	_nave_caida(NAVES[0] + Vector3(-7, -0.6, 0), 0.7, 0.9, Color("4a5a6a"))
	_nave_caida(NAVES[1] + Vector3(8, -0.8, 0), -0.6, 1.0, Color("6a4a50"))
	_nave_caida(Vector3(-32, -1.0, -30), 2.2, 1.2, Color("50586a"))
	_nave_caida(Vector3(34, -1.2, -44), 1.1, 1.3, Color("4a5a5a"))
	_nave_caida(NAVE_VIVA + Vector3(0, 0.4, -10), PI, 1.0, Color("3a7a86"), true)
	# rampa abierta de la nave que todavía anda
	caja(-6, -2, 0.0, 0.12, -47.5, -44, _claro, false)
	caja(-5.6, -2.4, 0.1, 4.0, -47.9, -47.6, _color(Color("b8ffff"), true), false)
	lampara(NAVE_VIVA + Vector3(0, 3, 2), Color("8affff"), 13, 2.4)
	for s in [[-10, 40, 1], [14, 44, 2], [4, 18, 3], [-14, -6, 4], [12, -16, 5], [-36, 4, 6], [38, 30, 7], [20, -34, 8], [-18, -42, 9], [0, 2, 10]]:       # surcos y chatarra
		bultos(Vector3(s[0], 0, s[1]), Vector3(2.4, 0.9, 1.6), 12, 1.5, _casco if s[2] % 2 else _casco2, s[2], true)
	for i in 14:
		var p := Vector3(-40 + (i * 29) % 83, 0, -60 + (i * 37) % 118)
		_bloque(p + Vector3.UP * 2.2, Vector3(0.6, 4.4 + i % 3, 0.6), _oscuro, true).rotation = Vector3(0.2 * (i % 3 - 1), i, 0.25 * (i % 2))
	for i in 60:                                             # pastos altos y flores: la vida vuelve
		var p := Vector3(-46 + (i * 41) % 93, 0, -68 + (i * 59) % 130)
		_bloque(p + Vector3.UP * 0.25, Vector3(0.12, 0.5 + 0.2 * (i % 3), 0.12), _color(Color("7a9a5a")))
		if i % 3 == 0:
			_bloque(p + Vector3.UP * 0.65, Vector3.ONE * 0.24, _color([Color("ffd98a"), Color("ff9ab0"), Color("f0f0ff")][i % 9 / 3]))
	fogata(Vector3(-31, 2.6, 24), 1.3)
	fogata(Vector3(35, 2.6, 4), 1.1)


# ============================================================================
func _interior() -> void:
	var y := BODEGA
	# bodega, dos salas de máquinas y el pasillo de la compuerta
	cuarto(-13, 13, -14, 20, y, 6, _casco, _casco2, [["o", 8, 5], ["e", -4, 5], ["n", 0, 6]], _casco, 4.2)
	cuarto(-32, -13, 0, 16, y, 6, _casco2, _casco, [["e", 8, 5]], _casco, 4.2)
	cuarto(13, 32, -12, 4, y, 6, _casco2, _casco, [["o", -4, 5]], _casco, 4.2)
	cuarto(-8, 8, -30, -14, y, 6, _casco2, _casco2, [["s", 0, 6], ["n", 0, 6]], _casco, 4.2)
	# subida a la cubierta de arriba
	cuarto(-4, 4, -52, -30, y, 12.5, _casco, _casco2, [["s", 0, 6], ["n", 0, 5]], _casco, 10.2)
	caja(-2.5, 2.5, y, ARRIBA - 0.5, -52, -51.5, _casco2)
	caja(-3, 3, y + 4.2, y + 10.2, -30.5, -30, _casco2)
	rampa(Vector3(0, y, -31), Vector3(0, ARRIBA, -45), 6, _casco2)
	piso(-3.5, 3.5, -52, -45, ARRIBA, _casco2)
	caja(-4, -3.5, ARRIBA, ARRIBA + 5, -45, -38, _casco2)
	# cubierta de arriba y cabina
	cuarto(-12, 12, -72, -52, ARRIBA, 6, _casco, _casco2, [["s", 0, 5], ["n", 0, 6]], _casco, 4.2)
	caja(-4, -2.5, ARRIBA, ARRIBA + 6.5, -52.2, -51.8, _casco2)
	caja(2.5, 4, ARRIBA, ARRIBA + 6.5, -52.2, -51.8, _casco2)
	cuarto(-10, 10, -90, -72, ARRIBA, 7, _casco2, _casco2, [["s", 0, 6], ["n", 0, 16]], _casco, 5.6)
	caja(-8, 8, ARRIBA - 0.5, ARRIBA + 1.2, -90, -89.4, _casco2)
	limite(-8, 8, ARRIBA, ARRIBA + 6, -90, -89.6)
	# lo que se ve por el vidrio
	caja(-60, 60, ARRIBA - 40, ARRIBA + 46, -141, -140, _color(Color("03040c"), true), false)
	var azar := RandomNumberGenerator.new()
	azar.seed = 8
	for i in 90:
		_bloque(Vector3(azar.randf_range(-50, 50), ARRIBA + azar.randf_range(-20, 30), -139), Vector3.ONE * azar.randf_range(0.15, 0.5), _color(Color("e8f4ff"), true))
	var tierra := Voxel.new()
	for x in range(-22, 23):
		for h in range(-22, 23):
			if x * x + h * h < 480:
				var c := Color("2f8a55") if sin(x * 0.35) + cos(h * 0.4 + x * 0.2) > 0.7 else Color("1f6f9a")
				tierra.caja(Vector3i(x, h, 0), Vector3i(x, h, 0), Color("e4f2f4") if absi(h) > 19 else c, true)
	var t := MeshInstance3D.new()
	t.mesh = tierra.malla(0.8)
	t.position = Vector3(8, ARRIBA - 4, -136)
	add_child(t)
	# muebles
	for c in [[-9, 14, 2.4], [-9, 11, 1.6], [9, 15, 2.6], [10, 9, 1.4], [-6, -9, 1.8], [7, -10, 2.0], [-19, 14, 1.8], [21, 2, 1.8], [-9, -56, 1.6], [9, -68, 1.8], [9.5, -56, 1.4]]:
		var base: float = y if c[1] > -40 else ARRIBA
		caja(c[0] - c[2] / 2, c[0] + c[2] / 2, base, base + c[2], c[1] - c[2] / 2, c[1] + c[2] / 2, _material_pixel([Color("a8783a"), Color("4a7a8a"), Color("7a5a8a")][int(c[2] * 10) % 3], 1.4, 0.1))
	for i in 2:                                              # motores
		var p: Vector3 = [Vector3(-24, y, 8), Vector3(23, y, -4)][i]
		caja(p.x - 2, p.x + 2, y, y + 5.4, p.z - 2, p.z + 2, _casco)
		for h in 4:
			caja(p.x - 2.1, p.x + 2.1, y + 0.8 + h * 1.2, y + 1.1 + h * 1.2, p.z - 2.1, p.z + 2.1, _color(Color("6affff"), true), false)
		var l: Vector3 = LLAVES[i]
		caja(l.x + (-3.6 if i == 0 else 3.0), l.x + (-3.0 if i == 0 else 3.6), y, y + 2.4, l.z - 0.8, l.z + 0.8, _oscuro)
		caja(l.x + (-3.0 if i == 0 else 2.9), l.x + (-2.9 if i == 0 else 3.0), y + 1.3, y + 1.8, l.z - 0.3, l.z + 0.3, _color(Color("ffb02e"), true), false)
		lampara(p + Vector3(0, 3, 5), Color("6affff"), 11, 1.6)
	caja(TERMINAL.x - 0.7, TERMINAL.x + 0.7, y, y + 1.5, -29.6, -29.0, _oscuro)
	caja(TERMINAL.x - 0.55, TERMINAL.x + 0.55, y + 1.5, y + 2.4, -29.5, -29.3, _color(Color("6aff9a"), true), false)
	for x in [-3.0, 0.0, 3.0]:                               # tableros y butacas de la cabina
		caja(x - 1.1, x + 1.1, ARRIBA, ARRIBA + 1.0, -88.6, -87.4, _oscuro)
		caja(x - 0.9, x + 0.9, ARRIBA + 1.0, ARRIBA + 1.1, -88.5, -87.5, _color([Color("6affff"), Color("ffb02e"), Color("6aff9a")][int(x) / 3 + 1], true), false)
	for x in [-1.6, 1.6]:
		caja(x - 0.5, x + 0.5, ARRIBA, ARRIBA + 0.7, -86.2, -85.2, _claro)
		caja(x - 0.5, x + 0.5, ARRIBA + 0.7, ARRIBA + 1.9, -85.4, -85.1, _claro, false)
	for p in [[0, 14, y], [0, 2, y], [0, -8, y], [-20, 12, y], [20, -8, y], [0, -22, y], [0, -40, y + 5], [0, -58, ARRIBA], [0, -67, ARRIBA], [0, -80, ARRIBA]]:
		var l := lampara(Vector3(p[0], p[2] + 5, p[1]), Color("a0e8ff"), 12, 1.5, p[2] > y + 5 or p[1] > -10 and absf(p[0]) < 5)
		_bloque(Vector3(p[0], p[2] + 5.9, p[1]), Vector3(2.4, 0.12, 0.5), _color(Color("d8faff"), true))
		luces.append(l)
	porton = Objetos.Persiana.crear(self, Vector3(0, y + 4.6, 19.2), 7, 4.4)
	caja(-3.5, 3.5, y, y + 4.4, 19.4, 19.5, _color(Color("ffe0d0"), true), false)
	puerta = Objetos.Persiana.crear(self, Vector3(0, y, -30), 6, 4.2)


func dar_energia() -> void:
	for l in luces:
		l.visible = true


func alarma(si: bool) -> void:
	for l in luces:
		l.light_color = Color("ff5a4a") if si else Color("a0e8ff")


# ============================================================================
func _vacio() -> void:
	var azar := RandomNumberGenerator.new()
	azar.seed = 4
	for i in 380:
		var d := Vector3(azar.randfn(0, 1), azar.randfn(0, 1), azar.randfn(0, 1)).normalized()
		var e := _bloque(ESPACIO + d * 380, Vector3.ONE * azar.randf_range(0.6, 2.0), _color(Color("d8ecff").lerp(Color("ffd9a0"), azar.randf()), true))
		e.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for p: Array in [[Vector3(-210, 90, -260), 20, "7a5ab8", 3.4], [Vector3(230, -60, -240), 11, "e8a06a", 3.0], [Vector3(90, 130, -300), 5, "e0e8f0", 3.0]]:
		var a := astro(ESPACIO + p[0], p[1], Color(p[2]), p[3], 0.18)
		a.look_at_from_position(ESPACIO + p[0], ESPACIO, Vector3.UP, true)
	var estelas := CPUParticles3D.new()                       # las que pasan al lado: dan la velocidad
	estelas.mesh = BoxMesh.new()
	estelas.mesh.size = Vector3(0.07, 0.07, 2.6)
	estelas.material_override = Efectos.luz(Color(0.8, 0.95, 1.0, 0.7))
	estelas.amount = 170
	estelas.lifetime = 2.2
	estelas.preprocess = 2.2
	estelas.direction = Vector3.BACK
	estelas.spread = 0.0
	estelas.gravity = Vector3.ZERO
	estelas.initial_velocity_min = 55.0
	estelas.initial_velocity_max = 80.0
	estelas.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	estelas.emission_box_extents = Vector3(60, 36, 4)
	estelas.position = ESPACIO + Vector3(0, 0, -110)
	estelas.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(estelas)
