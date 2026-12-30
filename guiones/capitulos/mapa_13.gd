class_name Mapa13
extends Infierno
## La Gran Boca: el cráter con la grúa y el camino en espiral, la chimenea por donde se escapa y el borde.

const BALCON := Vector3(0, 40, -27)
const CHIMENEA := Vector3(0, 0, 900)
const BORDE := Vector3(900, 0, 0)
const CARRILES := [-7.0, 0.0, 7.0]
const RADIO := 33.0

var pendulo := Node3D.new()
var gente := {}                          # quién -> Modelo colgado
var angulo := 0.0
var giro_vel := 0.0
var largo := 16.0
var humo: Array = []                     # por carril: [aviso, columna]
var espiral: Array = []                  # puntos del camino
var lava_boca: Node3D
var lava_chimenea: Node3D
var argollas: Array = []
var _eslabones: Array = []
var _t := 0.0


func _ready() -> void:
	_materiales()
	_ambiente({fondo = Color("4a1420"), ambiente = Color("d08a78"), energia = 0.5, niebla = Color("8a2a1c"), densidad = 0.007, luz = Color("ff9a6a"), fuerza = 0.45, giro = Vector3(-1.0, 0.5, 0)})
	cielo_de_abaddon(Vector3.ZERO, Vector3(0, 0, -1), 1.0, false)
	_crater()
	_grua()
	_chimenea()
	_borde()
	clima(Color(1.0, 0.6, 0.25, 0.9), 150, Vector3(0.06, 0.06, 0.06), 0.8, Vector3(0.2, 0, 0.1))


func _crater() -> void:
	var tonos := [_material_pixel(Color("6a2a26"), 3.0, 0.16), _material_pixel(Color("5a2428"), 3.0, 0.16), roca]
	for i in 40:
		var a := i * TAU / 40.0
		for k in 6:
			var r := 40.0 + k * 1.6 + sin(i * 2.7 + k) * 1.4
			var b := _bloque(Vector3(cos(a) * r, k * 12.0 + 3.0, sin(a) * r), Vector3(7, 12.6, 7.6), tonos[(i + k) % 3])
			b.rotation.y = -a + sin(i * 1.3) * 0.1
		if i % 4 == 0:
			var rio := _bloque(Vector3(cos(a) * 37.4, 34, sin(a) * 37.4), Vector3(0.6, 56, 1.4 + (i % 3) * 0.6), _color(Color("ff7a2a"), true))
			rio.rotation.y = -a
	var plana := agua(-46, 46, -46, 46, 2.0, Color(1.0, 0.36, 0.08, 1.0))
	plana.material_override.set_shader_parameter("brillo", 0.9)
	lava_boca = plana
	for p in [[0, 0], [22, 14], [-22, 12], [18, -20], [-18, -20]]:
		lampara(Vector3(p[0], 9, p[1]), Color("ff6a2a"), 34, 3.4)
	# camino en espiral
	var vueltas := 2.6
	var n := 170
	for i in n:
		var k := float(i) / (n - 1)
		var a := PI * 0.5 + k * vueltas * TAU
		espiral.append(Vector3(cos(a) * RADIO, 8.0 + k * 46.0, sin(a) * RADIO))
	for i in n - 1:
		var p: Vector3 = espiral[i]
		var q: Vector3 = espiral[i + 1]
		var cuerpo := pared(Vector3.ZERO, Vector3(9.4, 1.0, p.distance_to(q) + 0.5))
		cuerpo.look_at_from_position((p + q) / 2.0, q)
		cuerpo.position -= cuerpo.basis.y * 0.5
		var m := MeshInstance3D.new()
		m.mesh = BoxMesh.new()
		m.mesh.size = Vector3(9.4 + sin(i * 1.9) * 0.5, 1.2 + (i % 3) * 0.3, p.distance_to(q) + 0.6)
		m.material_override = ceniza if i % 2 else roca
		cuerpo.add_child(m)
		if i % 24 == 10:
			lampara(p + Vector3.UP * 3.0 - p.normalized() * 1.0, Color("ffa04a"), 14, 1.6)


func _grua() -> void:
	# el balcón de Skarn y la viga de hueso
	piso(-9, 9, -40, -24, 40, ladrillo)
	for x in [-8.4, 8.4]:
		caja(x - 0.6, x + 0.6, 40, 41.2, -40, -24, hueso)
	caja(-8, 8, 40, 41.0, -24.6, -24, hueso)
	craneo(Vector3(0, 36.4, -24), 2.4, 0.0)
	_bloque(Vector3(0, 51.0, -14), Vector3(1.6, 1.8, 32), hueso)
	for x in [-4, 4]:
		var v := _bloque(Vector3(x * 1.1, 45.5, -26), Vector3(1.0, 12.5, 1.0), hueso)
		v.rotation.z = x * 0.17
	var rueda := _bloque(Vector3(0, 49.6, 0), Vector3(1.0, 2.2, 2.2), _color(Color("3a2a2a")))
	rueda.rotation.x = PI / 4
	for x in [-7, 7]:
		antorcha(Vector3(x, 40, -26), Color("6aff9a"))
	pendulo.position = Vector3(0, 49.4, 0)
	add_child(pendulo)
	for i in 44:
		var e := _bloque(Vector3(0, -0.45 - i * 0.9, 0), Vector3(0.5, 0.75, 0.16) if i % 2 else Vector3(0.16, 0.75, 0.5), _color(Color("8a8078") if i % 2 else Color("6a625c")))
		e.reparent(pendulo, false)
		_eslabones.append(e)
	var i := 0
	for q in ["byte", "jade", "bellum", "ferox", "brandt", "klein"]:
		var m := Modelo.new(q)
		pendulo.add_child(m)
		m.desarmar()
		m.poner_postura("colgado")
		m.set_meta("lugar", Vector3(-1.25 if i % 2 == 0 else 1.25, -2.35 * (i / 2), 0))
		m.rotation.y = PI + (0.25 if i % 2 == 0 else -0.25)
		gente[q] = m
		i += 1
	for x: float in CARRILES:
		var aviso := Node3D.new()
		var columna := Node3D.new()
		for n: Node3D in [aviso, columna]:
			n.position = Vector3(x, 2, 0)
			add_child(n)
			n.visible = false
		for k in 5:
			_bloque(Vector3(sin(k * 2.0) * 1.0, 0.4, cos(k * 2.0) * 1.0), Vector3(1.6, 0.9, 1.6), _color(Color("ffd24a"), true)).reparent(aviso, false)
		_bloque(Vector3(0, 24, 0), Vector3(0.12, 48, 0.12), _color(Color("ff5a1f"), true)).reparent(aviso, false)
		for k in 22:
			var b := _bloque(Vector3(sin(k * 1.7) * 0.7, 1.0 + k * 2.2, cos(k * 2.3) * 0.7), Vector3(3.8, 2.6, 3.8), _color([Color("4a2a2e"), Color("6a3a36"), Color("ff8a3a")][0 if k % 5 else 2], k % 5 == 0))
			b.rotation.y = k * 0.8
			b.reparent(columna, false)
		humo.append([aviso, columna])
	acomodar()


## Pone la cadena y a los seis según el largo y el ángulo.
func acomodar() -> void:
	pendulo.rotation.z = angulo
	for i in _eslabones.size():
		_eslabones[i].visible = i * 0.9 < largo
	for m: Modelo in gente.values():
		var l: Vector3 = m.get_meta("lugar")
		m.position = Vector3(l.x, -largo + l.y - 2.1, l.z)


func hamacar(fuerza: float, dt: float) -> void:
	giro_vel += (-1.25 * sin(angulo) + fuerza * 0.62 - giro_vel * 0.45) * dt
	angulo += giro_vel * dt


## Dónde quedó el medio del grupo.
func grupo() -> Vector3:
	return pendulo.global_transform * Vector3(0, -largo - 3.0, 0)


func columna(i: int, estado_: int) -> void:
	humo[i][0].visible = estado_ == 1
	humo[i][1].visible = estado_ == 2


func _chimenea() -> void:
	var c := CHIMENEA
	var h := _material_pixel(Color("4a2428"), 2.6, 0.16)
	piso(c.x - 10, c.x + 10, c.z - 10, c.z + 10, 0, roca)
	for k in 5:
		for v in [[-14, 14, -14, -10], [-14, 14, 10, 14], [-14, -10, -10, 10], [10, 14, -10, 10]]:
			caja(c.x + v[0], c.x + v[1], -10 + k * 14, 4 + k * 14, c.z + v[2], c.z + v[3], h if k % 2 else roca, k != 3 or v[3] != -10)
	# cornisas
	for r in [[-10, -2, -10, 10, 7], [2, 10, -10, 10, 15], [-10, -2, -10, 10, 24], [2, 10, -10, 10, 33]]:
		piso(c.x + r[0], c.x + r[1], c.z + r[2], c.z + r[3], r[4], ceniza if int(r[4]) % 2 else ladrillo)
	piso(c.x - 10, c.x + 10, c.z - 13, c.z - 3, 42, ladrillo)
	for a in [[Vector3(-5, 13, 6), Vector3(-5, 7.05, 6)], [Vector3(5, 21, -6), Vector3(5, 15.05, -6)], [Vector3(-5, 30, 6), Vector3(-5, 24.05, 6)], [Vector3(5, 39, -6), Vector3(5, 33.05, -4)], [Vector3(-2, 48, -2), Vector3(-2, 42.05, -5)]]:
		argollas.append(Argolla.crear(self, c + a[0], c + a[1], 30.0))
		_bloque(c + a[0] + Vector3(signf(a[0].x) * 2.6, 0.7, 0), Vector3(6.0, 0.4, 0.4), hueso)
	for p in [[-9, 7, -8], [9, 15, 8], [-9, 24, -8], [9, 33, 8], [-9, 42, -9], [9, 42, -9]]:
		antorcha(c + Vector3(p[0], p[1], p[2]), Color("ffb04a"), 13)
	for i in 9:
		var a := i * 1.9
		_bloque(c + Vector3(9.9 * signf(cos(a)), 8 + i * 4, sin(a) * 8), Vector3(0.4, 7, 1.2), _color(Color("ff7a2a"), true))
	costilla(c + Vector3(-6, 42, -12.6), c + Vector3(6, 42, -12.6), 6, 1.2)
	var l := agua(c.x - 10, c.x + 10, c.z - 10, c.z + 10, -6.0, Color(1.0, 0.36, 0.08, 1.0))
	l.material_override.set_shader_parameter("brillo", 0.9)
	var luz := lampara(Vector3.ZERO, Color("ff6a2a"), 24, 3.4)
	luz.reparent(l)
	luz.position = Vector3(0, 4, 0)
	lava_chimenea = l
	zona(AABB(c + Vector3(-14, -12, -14), Vector3(28, 66, 28)), {ambiente = Color("d89080"), energia = 0.75, sol = 0.05, densidad = 0.008})


func _borde() -> void:
	var b := BORDE
	cielo_de_abaddon(b, Vector3(0, 0, -1), 1.0, false)
	piso(b.x - 19, b.x + 19, b.z - 19, b.z + 19, 0, roca)
	piso(b.x - 5, b.x + 5, b.z + 19, b.z + 32, 0, ladrillo)
	for i in 36:                                              # el labio del cráter, y adentro la lava
		var a := i * TAU / 36.0
		var bl := _bloque(b + Vector3(cos(a) * 62, -9 + sin(i * 2.1) * 2.0, -70 + sin(a) * 46), Vector3(12, 16, 12), roca)
		bl.rotation.y = i * 0.7
	var l := agua(b.x - 60, b.x + 60, b.z - 115, b.z - 24, -8, Color(1.0, 0.36, 0.08, 1.0))
	l.material_override.set_shader_parameter("brillo", 0.9)
	for i in 14:
		_bloque(b + Vector3(sin(i * 0.7) * 5.0 + i, 8 + i * 9, -70), Vector3(16 + i * 2.5, 10, 14), _color(Color("5a2638").lightened(0.02 * (i % 3)), true)).rotation.y = i * 0.5
	for p in [[-11, -11], [11, -11], [-11, 9], [11, 9]]:
		caja(b.x + p[0] - 1.3, b.x + p[0] + 1.3, 0, 4.4, b.z + p[1] - 1.3, b.z + p[1] + 1.3, ladrillo)
		craneo(b + Vector3(p[0], 4.4, p[1]), 1.5, PI if p[1] < 0 else 0.0)
	for lado in [-1, 1]:
		for i in 7:
			aguja(b + Vector3(lado * (20 + (i % 2) * 2), -3, -17 + i * 6), 8 + (i * 5) % 6, 4.2, false)
		limite(b.x + lado * 19 - 0.3, b.x + lado * 19 + 0.3, 0, 6, b.z - 19, b.z + 19)
		limite(b.x + lado * 12 - 7, b.x + lado * 12 + 7, 0, 6, b.z + 18.8, b.z + 19.2)
		limite(b.x + lado * 5 - 0.2, b.x + lado * 5 + 0.2, 0, 5, b.z + 19, b.z + 32)
	limite(b.x - 19, b.x + 19, 0, 6, b.z - 19.3, b.z - 18.9)
	limite(b.x - 5, b.x + 5, 0, 5, b.z + 31.8, b.z + 32.2)
	caja(b.x - 19, b.x + 19, 0, 1.0, b.z - 19.4, b.z - 18.4, hueso)
	for p in [[-16, -16], [16, -16], [-16, 16], [16, 16], [-4, 28], [4, 28]]:
		antorcha(b + Vector3(p[0], 0, p[1]))
	lampara(b + Vector3(0, 6, -17), Color("ff7a3a"), 30, 3.0)
	lampara(b + Vector3(0, 9, 4), Color("ffb07a"), 24, 1.6)


func _process(dt: float) -> void:
	super(dt)
	_t += dt
	for h: Array in humo:
		if h[1].visible:
			h[1].rotation.y = _t * 1.4
		h[0].scale = Vector3(1, 1, 1) * (1.0 + 0.2 * sin(_t * 14.0)) if h[0].visible else Vector3.ONE
