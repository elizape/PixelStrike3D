class_name Mapa14
extends Infierno
## El palacio de Malgar: la explanada de los altavoces, la subida por tres salones y el trono sobre la boca del volcán.

const ALTAVOCES := [Vector3(-20, 0.05, 6), Vector3(23, 8.05, 2), Vector3(-4, 0.05, 26)]
const TRIBUNA := Vector3(0, 3.05, -19)
const PUERTAS := [Vector3(0, 0.05, -66), Vector3(0, 8.05, -104), Vector3(0, 16.05, -146)]
const TRONO := Vector3(0, 24, -190)
const ALTURAS := [24.0, 0.0, -24.0]

var persianas: Array = []
var entrada: Objetos.Persiana
var argolla: Argolla
var altavoces: Array = []
var pisos: Array = []
var trono: Node3D
var lava_trono: Node3D
var cadena: Node3D
var multitud: Array = []
var enojada := false
var _t := 0.0
var _marmol: StandardMaterial3D


func _ready() -> void:
	_materiales()
	_ambiente({fondo = Color("4a1a38"), ambiente = Color("b88aa0"), energia = 0.5, niebla = Color("6a2434"), densidad = 0.008, luz = Color("ffb890"), fuerza = 0.55, giro = Vector3(-0.8, -0.6, 0),
		edificios = [Color("a89878"), Color("8a7664"), Color("b8a888"), Color("7a5e58")]})
	cielo_de_abaddon(Vector3(0, 0, -40), Vector3(0, 0, -1), 0.8)
	_marmol = _material_pixel(Color("6a3a48"), 2.0, 0.1)
	_explanada()
	_salones()
	_salon_del_trono()
	clima(Color(1.0, 0.55, 0.25, 0.9), 110, Vector3(0.07, 0.07, 0.07), 0.8, Vector3(0.3, 0, 0.1))


func _explanada() -> void:
	piso(-30, 30, -26, 36, 0, ladrillo)
	casa(-42, -30, -26, 2, 0, 20)
	casa(-42, -30, 2, 36, 0, 14)
	casa(30, 42, -26, 8, 0, 24)
	casa(30, 42, 8, 36, 0, 16)
	casa(-30, -4, 36, 46, 0, 18)
	casa(4, 30, 36, 46, 0, 13)
	limite(-4, 4, 0, 8, 36, 37)
	_bloque(Vector3(0, 4, 37), Vector3(8, 8, 0.6), hueso)
	# fachada del palacio
	for lado in [-1, 1]:
		caja(lado * 18 - 12, lado * 18 + 12, 0, 26, -34, -26, _marmol)
		for i in 5:
			_bloque(Vector3(lado * (8 + i * 5), 11, -25.6), Vector3(1.6, 22, 1.6), hueso)
		aguja(Vector3(lado * 28, 22, -30), 26, 8, false, hueso)
		aguja(Vector3(lado * 14, 24, -30), 18, 6, false, hueso)
	caja(-6, 6, 7, 26, -34, -26, _marmol)
	craneo(Vector3(0, 9, -26), 6.5)
	costilla(Vector3(-6.4, 0, -25.4), Vector3(6.4, 0, -25.4), 7, 1.6)
	entrada = Objetos.Persiana.crear(self, Vector3(0, 0, -27), 12, 7)
	# la tribuna: ahí sube Klein
	caja(-10, -6, 0, 3, -24, -16, hueso)
	caja(6, 10, 0, 3, -24, -16, hueso)
	piso(-6, 6, -21, -16.4, 3, hueso)
	for i in 5:
		_bloque(Vector3(-4.8 + i * 2.4, 1.2, -16.2), Vector3(0.4, 2.4, 0.4), hueso)
	rampa(Vector3(16, 0, -20), Vector3(9.5, 3, -20), 5, ladrillo)
	_bloque(TRIBUNA + Vector3(0, 0.45, 1.5), Vector3(0.12, 0.9, 0.12), hueso)
	_bloque(TRIBUNA + Vector3(0, 0.98, 1.5), Vector3(0.24, 0.2, 0.2), _color(Color("d8a03a")))
	# la terraza del costado
	piso(17, 30, -10, 14, 8, ladrillo)
	caja(17, 30, 0, 7, -10, 14, _edificios[1])
	for z in [-9.4, 13.4]:
		_bloque(Vector3(17.4, 9, z), Vector3(1, 2.4, 1), hueso)
	argolla = Argolla.crear(self, Vector3(22, 13, 9), Vector3(21, 8.05, 9), 30)
	_bloque(Vector3(25, 13.6, 9), Vector3(7, 0.4, 0.4), hueso)
	for a: Vector3 in ALTAVOCES:
		var n := Node3D.new()
		n.position = a
		add_child(n)
		_bloque(Vector3(0, 2.4, 0), Vector3(0.35, 4.8, 0.35), hueso).reparent(n, false)
		for k in 4:
			var g := k * PI / 2.0
			for j in 3:
				_bloque(Vector3(sin(g), 0, cos(g)) * (0.6 + j * 0.35) + Vector3.UP * 4.9, Vector3.ONE * (0.6 + j * 0.35), _color(Color("d8a03a").darkened(0.12 * j))).reparent(n, false)
		pared(a + Vector3.UP, Vector3(0.6, 2, 0.6))
		altavoces.append(n)
	for p in [[-14, -8], [12, 18], [-12, 16], [10, -4]]:
		caja(p[0] - 1.6, p[0] + 1.6, 0, 2.2, p[1] - 0.6, p[1] + 0.6, hueso)
	for p in [[-27, -22], [27, -22], [-27, 32], [27, 32], [-13, -14], [13, -13]]:
		antorcha(Vector3(p[0], 0, p[1]))
	antorcha(Vector3(28, 8, -8))
	letrero(Vector3(0, 22.5, -25.9), 0, "MALGAR, EL ETERNO", Color("ffc23a"), 1.7)


func _salones() -> void:
	# cada salón: [z de atrás, z de adelante, altura]
	piso(-6, 6, -40, -26, 0, _marmol)
	cuarto(-15, 15, -68, -38, 0, 8, _marmol, ladrillo, [["s", 0, 9], ["n", 0, 7]], _marmol, 5)
	rampa(Vector3(0, 0, -67.5), Vector3(0, 8, -80), 7, _marmol)
	cuarto(-15, 15, -106, -80, 8, 8, ceniza, ladrillo, [["s", 0, 7], ["n", 0, 7]], _marmol, 5)
	rampa(Vector3(0, 8, -105.5), Vector3(0, 16, -118), 7, _marmol)
	cuarto(-15, 15, -148, -118, 16, 9, _marmol, ladrillo, [["s", 0, 7], ["n", 0, 7]], _marmol, 5)
	rampa(Vector3(0, 16, -147.5), Vector3(0, 24, -160), 7, _marmol)
	for r in [[-80, -68, 0, 17], [-118, -106, 8, 25], [-168, -148, 16, 33]]:           # paredes de las escaleras
		for x in [-4.2, 4.2]:
			caja(x - 0.6, x + 0.6, r[2] - 2, r[3], r[0], r[1], ladrillo)
		caja(-4.2, 4.2, r[3] - 1, r[3], r[0], r[1], _marmol, false)
		lampara(Vector3(0, r[2] + 8.5, (r[0] + r[1]) / 2.0), Color("ffa85a"), 12, 1.6)
	for i in 3:
		var p: Vector3 = PUERTAS[i]
		persianas.append(Objetos.Persiana.crear(self, Vector3(0, p.y - 0.05, [-67.7, -105.7, -147.7][i]), 7, 5))
		costilla(p + Vector3(-4, 0, -0.8), p + Vector3(4, 0, -0.8), 5.4, 0.8)
		var y: float = [0.0, 8.0, 16.0][i]
		var z: float = [-53.0, -93.0, -133.0][i]
		for lado in [-1, 1]:
			for k in [-8, 0, 8]:
				if i != 1:
					caja(lado * 9 - 0.8, lado * 9 + 0.8, y, y + 8, z + k - 0.8, z + k + 0.8, hueso)
				lampara(Vector3(lado * 12, y + 4.5, z + k), Color("ffa04a") if i != 2 else Color("ff6a3a"), 11, 1.5)
				_bloque(Vector3(lado * 14.3, y + 4.5, z + k), Vector3(0.3, 0.8, 0.4), _color(Color("ffb03a"), true))
				_bloque(Vector3(lado * 14.35, y + 4.6, z + k + 3.8), Vector3(0.1, 5, 2.6), _color(Color("8a1e2e")))
		zona(AABB(Vector3(-16, y - 1, z - 24), Vector3(32, 10, 42)), {ambiente = Color("b8808a"), energia = 0.5, sol = 0.04, densidad = 0.006})
	# el comedor
	caja(-3, 3, 8, 9.1, -100, -86, _material_pixel(Color("6a4434"), 1.4, 0.13))
	for i in 9:
		_bloque(Vector3(-2 + (i % 3) * 2, 9.35, -99 + i * 1.5), Vector3(0.9, 0.4, 0.9), _color([Color("d8a03a"), Color("8a3a2a"), Color("6a9a4a")][i % 3]))
		if i % 2:
			_bloque(Vector3(1.0, 9.6, -98.6 + i * 1.5), Vector3(0.2, 0.7, 0.2), _color(Color("ffcf6a"), true))
	craneo(Vector3(0, 9.1, -87), 1.0, PI)
	# la galería: dos zanjas de lava
	for x in [-6, 6]:
		_bloque(Vector3(x, 16.04, -133), Vector3(2.6, 0.12, 22), _color(Color("3a1210")))
		lava(x - 1.1, x + 1.1, -143.5, -122.5, 16.12)
	# los retratos de los que mandó
	for i in 4:
		for lado in [-1, 1]:
			_bloque(Vector3(lado * 14.3, 19.6, -141 + i * 5.4), Vector3(0.2, 3.0, 2.2), _color(Color("d8a03a")))
			_bloque(Vector3(lado * 14.15, 19.6, -141 + i * 5.4), Vector3(0.2, 2.5, 1.7), _color(Color("241418")))
			craneo(Vector3(lado * 14.0, 19.0, -141 + i * 5.4), 0.62, -lado * PI / 2.0 + PI)


func _salon_del_trono() -> void:
	var o := TRONO
	var tonos := [_material_pixel(Color("5a2428"), 3.0, 0.16), roca]
	piso(-3.6, 3.6, -170, -160, 24, _marmol)
	for i in 36:                                              # el pozo
		var a := i * TAU / 36.0
		for k in 8:
			var y := -46.0 + k * 13.0
			if k in [5, 6] and Vector2(sin(a), cos(a) - 1.0).length() < 0.35:      # la entrada
				continue
			var b := _bloque(Vector3(o.x + sin(a) * 30, y, o.z + cos(a) * 30), Vector3(6.4, 13.4, 5.0), tonos[(i + k) % 2])
			b.rotation.y = a
		if i % 3 == 0 and i != 0:
			_bloque(Vector3(o.x + sin(a) * 27.3, -8, o.z + cos(a) * 27.3), Vector3(1.0, 90, 0.6), _color(Color("ff7a2a"), true)).rotation.y = a
	for i in 3:
		var y: float = ALTURAS[i]
		var n := Node3D.new()
		add_child(n)
		pisos.append(n)
		var antes := get_child_count()
		var lado: float = [21.0, 20.0, 17.0][i]
		piso(o.x - lado, o.x + lado, o.z - lado, o.z + lado, y, [_marmol, ladrillo, roca][i])
		for x in [-1, 1]:
			limite(o.x + x * lado - 0.3, o.x + x * lado + 0.3, y, y + 7, o.z - lado, o.z + lado)
			limite(o.x - lado, o.x + lado, y, y + 7, o.z + x * lado - 0.3, o.z + x * lado + 0.3) if i > 0 or x < 0 else null
			for z in [-1, 1]:
				caja(o.x + x * 11 - 1.2, o.x + x * 11 + 1.2, y, y + (9.0 if i < 2 else 2.4), o.z + z * 11 - 1.2, o.z + z * 11 + 1.2, hueso)
				if i < 2:
					craneo(Vector3(o.x + x * 11, y + 9, o.z + z * 11), 1.4, PI if z < 0 else 0.0)
				antorcha(Vector3(o.x + x * 18, y, o.z + z * 16) if i < 2 else Vector3(o.x + x * 15, y, o.z + z * 15), Color("ff8a3a"), 13)
		if i == 0:
			limite(o.x - 21, o.x - 3.6, y, y + 7, o.z + 20.7, o.z + 21.3)
			limite(o.x + 3.6, o.x + 21, y, y + 7, o.z + 20.7, o.z + 21.3)
		for k in 14:
			var a := k * TAU / 14.0
			_bloque(Vector3(o.x + sin(a) * (lado + 1.5), y - 1.6, o.z + cos(a) * (lado + 1.5)), Vector3(5, 3.4, 5), roca).rotation.y = a * 2.0
		lampara(Vector3(o.x, y + 9, o.z), Color("ffa06a"), 32, 2.4)
		for m in get_children().slice(antes):
			m.reparent(n)
	trono = Node3D.new()
	trono.position = o + Vector3(0, 0, -13)
	pisos[0].add_child(trono)
	respaldo(trono, 1.0)
	_bloque(Vector3(0, 1.0, 0.4), Vector3(6, 2.0, 4), hueso).reparent(trono, false)
	# la araña de luces, con la cadena que después hace falta
	cadena = Node3D.new()
	cadena.position = o + Vector3(6, 42, 4)
	add_child(cadena)
	for i in 93:
		_bloque(Vector3(0, -i * 0.95, 0), Vector3(0.5, 0.8, 0.16) if i % 2 else Vector3(0.16, 0.8, 0.5), _color(Color("a89078") if i % 2 else Color("7a685a"))).reparent(cadena, false)
	lava_trono = agua(o.x - 32, o.x + 32, o.z - 32, o.z + 32, -38, Color(1.0, 0.36, 0.08, 1.0))
	lava_trono.material_override.set_shader_parameter("brillo", 0.9)
	var l := lampara(Vector3.ZERO, Color("ff6a2a"), 44, 3.2)
	l.reparent(lava_trono)
	l.position = Vector3(0, 6, 0)
	zona(AABB(o - Vector3(33, 70, 33), Vector3(66, 130, 66)), {ambiente = Color("c8807a"), energia = 0.62, sol = 0.1, densidad = 0.006, niebla = Color("7a2418")})


## Las costillas del respaldo. En la fase 2 se ve que eran de Malgar.
func espalda(m: Modelo) -> void:
	var n := Node3D.new()                    # los modelos miran al revés que el trono
	n.rotation.y = PI
	m.piezas.torso.add_child(n)
	respaldo(n, 0.42)


func respaldo(en: Node3D, tam: float) -> void:
	for i in 7:
		var k := i - 3
		var b := _bloque(Vector3.ZERO, Vector3(0.7, 6.5 - absf(k) * 0.9, 0.7) * tam, hueso)
		b.reparent(en, false)
		b.position = Vector3(k * 0.95, 3.6 - absf(k) * 0.35, -1.6) * tam
		b.rotation = Vector3(0.12, 0, -k * 0.16)
	for lado in [-1, 1]:
		var c := MeshInstance3D.new()
		c.mesh = malla_craneo()
		c.scale = Vector3.ONE * 0.9 * tam
		c.position = Vector3(lado * 3.2, 1.8, 0.8) * tam
		c.rotation.y = PI
		en.add_child(c)


func chispas(si: bool) -> void:
	for n in get_children():
		if n is Escenario.Clima:
			n.visible = si


func hundir(i: int) -> void:
	if is_instance_valid(pisos[i]):
		pisos[i].queue_free()
	lava_trono.position.y = [-30.0, -29.0][i]


## Los que escuchan el discurso y después suben a pelear.
func juntar_gente() -> void:
	var azar := RandomNumberGenerator.new()
	azar.seed = 4
	for i in 30:
		var m := Modelo.new(["demonio", "demonio_2", "vieja", "demonio", "diablillo"][i % 5] if i != 2 else "vieja")
		m.position = Vector3(azar.randf_range(-13, 13), 0, azar.randf_range(-10, 10))
		m.scale = Vector3.ONE * (0.7 if i % 5 == 4 else azar.randf_range(0.92, 1.08))
		m.rotation.y = atan2(m.position.x, m.position.z + 20.0)
		add_child(m)
		m.desarmar()
		multitud.append(m)


func mover_gente(dt: float) -> void:
	_t += dt
	for i in multitud.size():
		var m: Modelo = multitud[i]
		m.animar(dt, 0.0, 6.0)
		if enojada and m.piezas.has("brazo_d"):
			m.position.y = absf(sin(_t * 6.0 + i)) * 0.2
			m.piezas.brazo_d.rotation.x = 2.6 + sin(_t * 9.0 + i) * 0.4


func _process(dt: float) -> void:
	super(dt)
	mover_gente(dt)
