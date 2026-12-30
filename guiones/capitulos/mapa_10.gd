class_name Mapa10
extends Infierno
## El museo, el interior de la nave, la Garganta y el cañón donde se estrellan. Son cuatro lugares separados.

const NAVE := Vector3(0, 1.1, -14)
const ADENTRO := Vector3(0, -60, 0)
const ESPACIO := Vector3(0, 1200, 0)
const CANION := Vector3(700, 0, 0)
const TABLERO := Vector3(-21, 6.05, -24)
const CELDAS := [Vector3(20, 0.05, 20), Vector3(19, 6.05, -10)]
const RONDAS := [[Vector3(-14, 0, 14), Vector3(12, 0, 14)], [Vector3(10, 0, -4), Vector3(10, 0, -28), Vector3(-10, 0, -28), Vector3(-10, 0, -4)], [Vector3(-24.4, 6, 14), Vector3(-24.4, 6, -14), Vector3(-17.8, 6, -14), Vector3(-17.8, 6, 14)]]
const BOTON := ADENTRO + Vector3(3.2, 0.05, -14.4)

var techo: Array = []
var argollas: Array = []
var luces_nave: Array = []
var _anillos: Array = []
var velocidad := 55.0


func _ready() -> void:
	_materiales()
	_ambiente({fondo = Color("1a2038"), ambiente = Color("c8ccd8"), energia = 0.55, niebla = Color("3a4058"), densidad = 0.003, luz = Color("e8e4ff"), fuerza = 0.35})
	_museo()
	_interior()
	_garganta()
	_canion()


func _museo() -> void:
	var piedra := _material_pixel(Color("b8b0a8"), 3.0, 0.05)
	var suelo := _material_pixel(Color("8a7a70"), 3.4, 0.1)
	var madera := _material_pixel(Color("7a5238"), 1.6, 0.12)
	cuarto(-28, 28, -36, 36, 0, 15, suelo, piedra, [["s", 0, 6]], null, 4.4)
	piso(-3, 3, 36, 42, 0, suelo)
	caja(-3, 3, 0, 5, 41.5, 42, _color(Color("ffe8c0"), true))
	limite(-28, 28, 15, 15.5, -36, 36)
	for i in 6:                                               # techo que se abre al medio
		techo.append(_bloque(Vector3(-14 if i % 2 else 14, 15.2, -24 + (i / 2) * 24), Vector3(28, 0.5, 24), _material_pixel(Color("5a6070"), 3, 0.08)))
	# galería alta en U
	piso(-27.5, -15, -35.5, 24, 6, madera)
	piso(15, 27.5, -35.5, 24, 6, madera)
	for v in [[-15.2, -15, -35.5, 24], [15, 15.2, -35.5, 24]]:
		caja(v[0], v[1], 6, 7.0, v[2], v[3], _color(Color("d8a83a")))
	rampa(Vector3(-21, 0, 34.8), Vector3(-21, 6, 24), 5, madera)
	rampa(Vector3(21, 0, 34.8), Vector3(21, 6, 24), 5, madera)
	for x in [-15.6, 15.6]:
		for z in [-30, -15, 0, 15, 23]:
			caja(x - 0.4, x + 0.4, 0, 5, z - 0.4, z + 0.4, piedra)
	# la nave
	for i in 16:
		var a := i * TAU / 16
		_bloque(Vector3(NAVE.x + cos(a) * 7.5, 0.35, NAVE.z + sin(a) * 7.5), Vector3(1.8, 0.7, 3.1), piedra).rotation.y = -a
		_bloque(Vector3(NAVE.x + cos(a) * 9.0, 0.5, NAVE.z + sin(a) * 9.0), Vector3(0.12, 1.0, 0.12), _color(Color("d8a83a")))
	pared(Vector3(NAVE.x, 0.35, NAVE.z), Vector3(11, 0.7, 11))
	nave = MeshInstance3D.new()
	nave.mesh = Bestiario.nave_prestada()
	nave.scale = Vector3.ONE * 3.0
	nave.position = NAVE + Vector3(0, 1.9, 0)
	add_child(nave)
	pared(NAVE + Vector3(0, 1.6, 0.5), Vector3(4.4, 3.2, 8.6))
	lampara(NAVE + Vector3(0, 8, 2), Color("e0f4ff"), 20, 2.4)
	# piezas de la colección
	for v in [["vorr", -11, 26, "La gorra de Vorr"], ["raptor", -5, 27, ""], ["crawler", 5, 27, ""], ["zyrak", 11, 26, ""], ["kratos", 20, 2, ""], ["guardia", -20, 4, ""], ["drax", -21, -8, ""]]:
		var arriba := 0.0
		var p := Vector3(v[1], arriba, v[2])
		caja(p.x - 1.3, p.x + 1.3, 0, 0.5, p.z - 1.3, p.z + 1.3, _color(Color("2c3448")))
		var m := Modelo.new(v[0])
		m.position = p + Vector3.UP * 0.5
		m.rotation.y = PI if v[2] > 10 else (PI / 2 if v[1] > 0 else -PI / 2)
		add_child(m)
		m.animar(0.1, 0, 1)
		var vidrio := _bloque(p + Vector3.UP * 1.9, Vector3(2.6, 2.8, 2.6), Efectos.luz(Color(0.6, 0.85, 1.0, 0.12)))
		vidrio.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		pared(p + Vector3.UP * 1.5, Vector3(2.6, 3, 2.6))
	for x in [-1, 1]:                                         # esqueleto colgado
		for i in 7:
			costilla(Vector3(-4.5 + i * 1.5, 11.5, 4), Vector3(-4.5 + i * 1.5, 11.5, 8), 2.2, 0.35)
	_bloque(Vector3(0, 13.4, 6), Vector3(14, 0.5, 0.5), hueso)
	craneo(Vector3(-9, 11.4, 6), 1.3, PI / 2)
	for p in [[-26, 6, 10], [26, 6, 12], [-26, 6, -8], [26, 6, -26]]:                   # vitrinas de arriba
		caja(p[0] - 1, p[0] + 1, p[1], p[1] + 1.2, p[2] - 2, p[2] + 2, _color(Color("2c3448")))
		_bloque(Vector3(p[0], p[1] + 1.6, p[2]), Vector3(1.6, 0.7, 3.4), Efectos.luz(Color(0.6, 0.85, 1.0, 0.2)))
	caja(TABLERO.x - 1.4, TABLERO.x + 1.4, 6, 8.4, TABLERO.z - 1.4, TABLERO.z - 0.9, _color(Color("1a1626")))
	_bloque(TABLERO + Vector3(0, 1.6, -0.85), Vector3(2.2, 1.0, 0.1), _color(Color("6affff"), true))
	for c: Vector3 in CELDAS:
		caja(c.x - 0.5, c.x + 0.5, c.y - 0.05, c.y + 0.7, c.z - 1.6, c.z - 0.9, _color(Color("2c3448")))
	for p in [[-18, 4, 28], [18, 4, 28], [-21, 10, 0], [21, 10, 0], [-21, 10, -24], [21, 10, -24], [0, 9, 20], [-21, 3.8, 6], [21, 3.8, 10], [0, 9, -30]]:
		lampara(Vector3(p[0], p[1], p[2]), Color("ffe8c0"), 15, 1.4)
	for p in [[0, 30, 1], [-10, 5, 0], [9, 8, 0]]:             # bancos para esconderse
		caja(p[0] - 2.4, p[0] + 2.4, 0, 1.5, p[1] - 0.7, p[1] + 0.7, madera)
	caja(-21.6, -20.4, 6, 8.8, -11, 11, _color(Color("2c3448")))       # mampara con fotos de la guerra: tapa la vista
	for i in 5:
		for x in [-21.65, -20.35]:
			_bloque(Vector3(x, 7.6, -9 + i * 4.4), Vector3(0.05, 1.3, 2.4), _color([Color("5a8a9a"), Color("9a5a5a"), Color("8a8a5a")][i % 3]))
	for i in 5:
		neon(Vector3(-27.4, 10, -28 + i * 13), PI / 2, [Color("ff5a8a"), Color("6affc8"), Color("ffb02e")][i % 3], 3)


func _interior() -> void:
	var o := ADENTRO
	var casco := _material_pixel(Color("3e6a74"), 2.2, 0.08)
	var casco2 := _material_pixel(Color("28454e"), 1.8, 0.1)
	cuarto(o.x - 5, o.x + 5, -18, -8, o.y, 4.4, casco2, casco, [["s", 0, 3]], casco, 3.2)            # cabina
	cuarto(o.x - 2.5, o.x + 2.5, -8, 10, o.y, 4.0, casco2, casco, [["n", 0, 3], ["s", 0, 3], ["e", 0, 3], ["o", 4, 3]], casco, 3.2)
	cuarto(2.5, 11, -5, 6, o.y, 4.0, casco2, casco, [["o", 0, 3]], casco, 3.2)          # camarote
	cuarto(-11, -2.5, -1, 9, o.y, 4.0, casco2, casco, [["e", 4, 3]], casco, 3.2)       # depósito
	cuarto(-6, 6, 10, 21, o.y, 4.4, casco2, casco, [["n", 0, 3]], casco, 3.2)           # motores
	caja(-3.6, 3.6, o.y + 1.2, o.y + 3.6, -17.7, -17.4, _color(Color("0a0418"), true), false)
	for i in 14:
		_bloque(Vector3(-3.2 + (i * 7 % 13) * 0.5, o.y + 1.5 + (i * 5 % 9) * 0.22, -17.35), Vector3(0.05, 0.05, 0.02), _color(Color("ffd8e8"), true))
	for x in [-3.0, -1.0, 1.0]:
		caja(x - 0.8, x + 0.8, o.y, o.y + 1.0, -17.2, -16.2, _color(Color("1a1626")))
		_bloque(Vector3(x, o.y + 1.05, -16.7), Vector3(1.3, 0.1, 0.7), _color([Color("6affff"), Color("ffb02e"), Color("6aff9a")][int(x + 3) / 2], true))
	for x in [-1.8, 1.6]:
		caja(x - 0.5, x + 0.5, o.y, o.y + 0.7, -14.6, -13.7, casco)
		caja(x - 0.5, x + 0.5, o.y + 0.7, o.y + 1.8, -13.9, -13.6, casco, false)
	caja(BOTON.x + 0.6, BOTON.x + 1.6, o.y, o.y + 1.1, BOTON.z - 0.6, BOTON.z + 0.6, _color(Color("1a1626")))
	_bloque(BOTON + Vector3(1.1, 1.15, 0), Vector3(0.5, 0.25, 0.5), _color(Color("ff3a3a"), true))
	# cuchetas, cajas, cartel del museo
	for z in [-3.5, 4.0]:
		caja(8, 10.6, o.y, o.y + 0.6, z - 0.9, z + 0.9, casco2)
		_bloque(Vector3(9.3, o.y + 0.7, z), Vector3(2.4, 0.2, 1.6), _color(Color("c85a5a")))
	for c in [[-9.5, 0.6, 1.4], [-9.3, 7.4, 1.8], [-5, 0.4, 1.0], [-7.4, 7.8, 1.2]]:
		caja(c[0] - c[2] / 2, c[0] + c[2] / 2, o.y, o.y + c[2], c[1] - c[2] / 2, c[1] + c[2] / 2, _material_pixel(Color("a8783a"), 1.4, 0.1))
	for x in [-3.2, 3.2]:
		caja(x - 1.2, x + 1.2, o.y, o.y + 3.0, 17, 20, casco)
		for h in 3:
			_bloque(Vector3(x, o.y + 0.7 + h, 18.5), Vector3(2.5, 0.25, 3.1), _color(Color("6affff"), true))
	for p in [[0, -13], [0, -3], [0, 7], [7, 0], [-7, 4], [0, 15]]:
		luces_nave.append(lampara(Vector3(p[0], o.y + 3.5, p[1]), Color("c0f0ff"), 10, 1.5))
		_bloque(Vector3(p[0], o.y + 3.95, p[1]), Vector3(1.6, 0.1, 0.4), _color(Color("d8faff"), true))
	zona(AABB(o + Vector3(-20, -3, -25), Vector3(40, 14, 55)), {ambiente = Color("a8c8d8"), energia = 0.4, sol = 0.0, fondo = Color("05020c"), densidad = 0.004})


## Un tubo de carne y piedra entre los dos mundos, lleno de naves rotas.
func _garganta() -> void:
	var azar := RandomNumberGenerator.new()
	azar.seed = 9
	var tonos := [Color("6a1e3a"), Color("8a2a3a"), Color("4a1636"), Color("a83a34")]
	for i in 15:
		var aro := Node3D.new()
		aro.position = ESPACIO + Vector3(0, 0, 20 - i * 16)
		add_child(aro)
		for k in 18:
			var a := k * TAU / 18 + i * 0.17
			var r := 40.0 + azar.randf_range(-4, 5)
			var b := _bloque(Vector3(cos(a) * r, sin(a) * r * 0.75, azar.randf_range(-3, 3)), Vector3(azar.randf_range(8, 15), azar.randf_range(9, 16), 17), _color(tonos[(k + i) % 4]))
			b.rotation.z = a
			b.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			b.reparent(aro, false)
			if (k * 5 + i * 3) % 11 == 0:
				var v := _bloque(Vector3(cos(a) * (r - 6), sin(a) * (r - 6) * 0.75, 0), Vector3(1.2, 1.2, 9), _color(Color("ff8a4a"), true))
				v.reparent(aro, false)
		if i % 3 == 1:                                      # una nave que no llegó
			var n := MeshInstance3D.new()
			n.mesh = [Bestiario.nave_prestada(), Bestiario.mallas("caza").torso, Bestiario.mallas("resto").torso][(i / 3) % 3]
			n.scale = Vector3.ONE * azar.randf_range(3.0, 5.0)
			n.position = Vector3([-24, 25, -20, 22, 0][i / 3], [-12, 10, 14, -14, 20][i / 3], 0)
			n.rotation = Vector3(azar.randf() * 3, azar.randf() * 3, azar.randf() * 3)
			aro.add_child(n)
		_anillos.append(aro)
	_bloque(ESPACIO + Vector3(0, 0, -232), Vector3(70, 50, 1), _color(Color("ff9a5a"), true))
	zona(AABB(ESPACIO - Vector3(300, 300, 300), Vector3(600, 600, 600)), {ambiente = Color("e8a0a8"), energia = 0.75, sol = 0.5, niebla = Color("c04a3a"), densidad = 0.006, fondo = Color("7a2430")})


func _canion() -> void:
	var c := CANION
	cielo_de_abaddon(c, Vector3(0, 0, -1), 0.95)
	zona(AABB(c - Vector3(200, 60, 200), Vector3(400, 200, 400)), {ambiente = Color("d08a88"), energia = 0.6, sol = 0.75, niebla = Color("a8443a"), densidad = 0.006, fondo = Color("5a203c")})
	piso(c.x - 12, c.x + 14, 10, 44, 0, ceniza)                # donde cayó la mitad de la nave
	piso(c.x - 10, c.x + 10, -22, -6, 7, roca)                 # primera cornisa
	piso(c.x + 14, c.x + 26, -44, -26, 13, roca)               # segunda
	piso(c.x - 22, c.x + 8, -78, -56, 18, ceniza)             # la de arriba
	for v in [[-10, 10, 7, -22, -6], [14, 26, 13, -44, -26], [-22, 8, 18, -78, -56], [-12, 14, 0, 10, 44]]:      # lo que sostiene cada cornisa
		for i in 3:
			_bloque(Vector3(c.x + lerpf(v[0], v[1], (i + 0.5) / 3.0), v[2] - 13, (v[3] + v[4]) / 2.0), Vector3((v[1] - v[0]) / 3.2, 24, (v[4] - v[3]) * 0.8), roca)
	lava(c.x - 90, c.x + 90, -140, 90, -16)
	for i in 14:
		var lado := -1.0 if i % 2 else 1.0
		aguja(Vector3(c.x + lado * (38 + (i * 7) % 12), -18, 40 - i * 10), 40 + (i * 11) % 22, 15, false)
	for p in [[-9, 40, 9], [11, 34, 11], [-10, 20, 8], [12, 14, 6]]:
		aguja(Vector3(c.x + p[0], 0, p[1]), p[2], 3.6)
	for p in [[-8, 7, -19, 5], [24, 13, -41, 7], [-19, 18, -74, 9], [5, 18, -75, 7]]:
		aguja(Vector3(c.x + p[0], p[1], p[2]), p[3], 2.6)
	limite(c.x - 13, c.x - 12, 0, 6, 10, 44)
	limite(c.x + 14, c.x + 15, 0, 6, 10, 44)
	limite(c.x - 12, c.x + 14, 0, 6, 44, 45)
	# media nave clavada en la ceniza
	var n := MeshInstance3D.new()
	n.mesh = Bestiario.nave_prestada()
	n.scale = Vector3.ONE * 3.4
	n.position = Vector3(c.x + 1, 1.6, 38)
	n.rotation = Vector3(0.35, 0.5, 0.5)
	add_child(n)
	pared(Vector3(c.x + 1, 1.6, 38), Vector3(7, 4, 7))
	fogata(Vector3(c.x + 5.5, 0, 34), 1.3)
	fogata(Vector3(c.x - 4, 0, 36), 0.9)
	bultos(Vector3(c.x, 0, 32), Vector3(9, 0.3, 5), 16, 0.8, _material_pixel(Color("3e6a74"), 1.5, 0.1), 4)
	craneo(Vector3(c.x - 5, 0, 16), 2.0, 0.6, true)
	for i in 4:
		costilla(Vector3(c.x - 21, 18, -58 - i * 4.5), Vector3(c.x + 7, 18, -58 - i * 4.5), 11, 1.3)
	for a in [[Vector3(0, 12.5, -9), Vector3(0, 7.05, -9)], [Vector3(20, 19, -31), Vector3(20, 13.05, -31)], [Vector3(-3, 25.5, -60), Vector3(-3, 18.05, -60)]]:
		var arg := Argolla.crear(self, c + a[0], c + a[1], 30.0)
		argollas.append(arg)
		var poste: Vector3 = c + a[0]
		_bloque(poste + Vector3.UP * 0.7, Vector3(4.4, 0.5, 0.5), hueso)
		for x in [-2.0, 2.0]:
			_bloque(poste + Vector3(x, -2.4, 0), Vector3(0.4, 6.6, 0.4), hueso)
	antorcha(c + Vector3(6, 7, -20))
	antorcha(c + Vector3(-12, 18, -60))
	clima(Color(0.75, 0.65, 0.65, 0.9), 160, Vector3(0.06, 0.06, 0.06), 2.0, Vector3(0.8, 0, 0.3))


func abrir_techo() -> void:
	for i in techo.size():
		techo[i].create_tween().tween_property(techo[i], "position:x", techo[i].position.x * 3.2, 3.0)


func _process(dt: float) -> void:
	super(dt)
	for a: Node3D in _anillos:                               # la Garganta corre hacia atrás
		a.position.z += velocidad * dt
		if a.position.z > ESPACIO.z + 24.0:
			a.position.z -= 240.0
