class_name Mapa11
extends Infierno
## La quebrada de dos alturas, el Bosque de Ceniza, las Costillas y el lomo de Gólgota.

const CRISTAL_1 := Vector3(-27, 8, 40)
const CRISTAL_2 := Vector3(-18, 14, 26)
const TORNOS := [Vector3(11, 0.05, 22), Vector3(-5.5, 0.05, 6)]
const PASO := Vector3(3, 0.05, 30)
const PAPELES := [Vector3(-26, 0.05, -42), Vector3(12, 0.05, -56), Vector3(-22, 0.05, -76), Vector3(10, 0.05, -92)]
const OYENTES := [Vector3(-16, 0.05, -36), Vector3(-8, 0.05, -50), Vector3(2, 0.05, -47), Vector3(18, 0.05, -64), Vector3(-4, 0.05, -65), Vector3(-29, 0.05, -66), Vector3(-10, 0.05, -83), Vector3(1, 0.05, -87), Vector3(20, 0.05, -98)]
const SALIDA := Vector3(-4, 0.05, -108)
const JAULAS := [Vector3(-20, 0.05, -138), Vector3(18, 0.05, -132), Vector3(-2, 0.05, -160)]
const BESTIA := Vector3(600, 0, 0)

var porton: Objetos.Persiana
var puente: Node3D
var rejas: Array = []
var presos: Array = []
var argolla_alta: Argolla
var subida: Array = []
var golgota := Node3D.new()
var _patas: Array = []
var _suelo: Array = []
var _cabeza: Node3D
var _t := 0.0
var cae := 0.0                            # segundos desde que se derrumba


func _ready() -> void:
	_materiales()
	_ambiente({fondo = Color("5a203c"), ambiente = Color("c08a90"), energia = 0.6, niebla = Color("8a3a3c"), densidad = 0.008, luz = Color("ffc0a0"), fuerza = 0.75, giro = Vector3(-0.8, -0.7, 0)})
	cielo_de_abaddon(Vector3(0, 0, -50))
	_quebrada()
	_bosque()
	_costillas()
	_bestia()


func _quebrada() -> void:
	# el camino de arriba, partido
	piso(-30, -14, 20, 66, 8, roca)
	piso(-30, -14, -10, 8, 8, roca)
	rampa(Vector3(-22, 8, -10), Vector3(-22, 0, -28), 7, roca)
	for v in [[-30, -14, 20, 66], [-30, -14, -10, 8]]:
		caja(v[0], v[1], -1, 7, v[2], v[3], roca)
	piso(-20.5, -15.5, 23, 29, 14, ceniza)
	aguja(Vector3(-18, -2, 26), 15.4, 5.5, false)
	pared(Vector3(-18, 10.5, 26), Vector3(4.4, 5, 4.4))
	argolla_alta = Argolla.crear(self, Vector3(-18, 19, 27), Vector3(-18, 14.05, 27.4), 26)
	_bloque(Vector3(-18, 19.6, 27), Vector3(3, 0.4, 0.4), hueso)
	_bloque(Vector3(-19.4, 16.8, 27), Vector3(0.35, 5.6, 0.35), hueso)
	caja(-36, -30, -1, 16, -12, 68, roca)
	caja(-30, 16, -1, 14, 66, 70, roca)
	for i in 7:
		aguja(Vector3(-33, 14, 62 - i * 11), 9 + (i * 5) % 7, 6, false)
	for z in [20, 8]:
		for x in [-27.5, -16.5]:
			_bloque(Vector3(x, 9.4, z), Vector3(0.5, 3, 0.5), hueso)
	limite(-14.2, -14, 8, 11, -10, 8)
	limite(-14.2, -14, 8, 11, 20, 66)
	bultos(Vector3(-14.2, 8, 48), Vector3(0.3, 0.4, 16), 26, 0.8, roca, 3)
	bultos(Vector3(-14.2, 8, 0), Vector3(0.3, 0.4, 7), 12, 0.8, roca, 5)
	# el puente que levantan los de abajo
	puente = Node3D.new()
	add_child(puente)
	var cuerpo := pared(Vector3(-22, 7.7, 14), Vector3(4, 0.6, 12.6))
	cuerpo.reparent(puente)
	for i in 12:
		_bloque(Vector3(-22, 7.75, 8.5 + i), Vector3(4, 0.5, 0.85), hueso).reparent(puente)
	# el camino de abajo
	piso(-14, 16, -28, 66, 0, ceniza)
	caja(16, 22, -1, 13, -30, 68, roca)
	for i in 8:
		aguja(Vector3(19, 11, 62 - i * 12), 8 + (i * 7) % 9, 6, false)
	caja(-14, -4, 0, 6.5, 42, 45, roca)
	caja(4, 16, 0, 6.5, 42, 45, roca)
	porton = Objetos.Persiana.crear(self, Vector3(0, 0, 43.5), 8, 5)
	craneo(Vector3(0, 6.2, 43.5), 3.4, PI)
	caja(-14, -1, 0, 3.6, 28, 31, roca)                       # codo: obliga a pasar por el costado
	caja(6, 16, 0, 3.6, 26, 29, roca)
	caja(-14, 2, 0, 3.4, 12, 14.5, roca)
	for t: Vector3 in TORNOS:
		caja(t.x - 0.5, t.x + 0.5, 0, 1.2, t.z - 1.6, t.z - 1.0, hueso)
		_bloque(t + Vector3(0, 1.5, -1.3), Vector3(1.8, 0.25, 0.25), _color(Color("8a6240")))
		_bloque(t + Vector3(0, 1.5, -1.3), Vector3(0.25, 1.8, 0.25), _color(Color("8a6240")))
	for p in [[-10, 58, 0.8], [12, 52, -0.6], [10, 8, 2.2], [-10, -6, 0.4]]:
		craneo(Vector3(p[0], 0, p[1]), 1.7, p[2], true)
	for p in [[-12, 64], [14, 47], [-12, 35], [14, 16], [-3, 1], [12, -16]]:
		antorcha(Vector3(p[0], 0, p[1]))
	for p in [[-28.5, 62], [-15.5, 34], [-28.5, 24], [-28.5, 2]]:
		antorcha(Vector3(p[0], 8, p[1]), Color("6aff7a"))
	for p in [[6, 60, 5], [-9, 50, 4], [13, 36, 6], [9, 0, 7], [-8, -18, 6]]:
		aguja(Vector3(p[0], 0, p[1]), p[2], 2.4)


func _bosque() -> void:
	piso(-36, 28, -112, -28, 0, ceniza)
	caja(-42, -36, -1, 9, -114, -28, roca)
	caja(28, 34, -1, 9, -114, -28, roca)
	caja(16, 28, -1, 9, -30, -28, roca)
	caja(-36, -30, -1, 9, -30, -28, roca)
	caja(-36, -9, -1, 9, -114, -112, roca)
	caja(1, 28, -1, 9, -114, -112, roca)
	var azar := RandomNumberGenerator.new()
	azar.seed = 31
	var libres: Array = OYENTES + PAPELES + [SALIDA, Vector3(-22, 0, -30), Vector3(0, 0, -30)]
	var negro := _color(Color("241a20"))
	var n := 0
	var intentos := 0
	while n < 78 and intentos < 600:
		intentos += 1
		var p := Vector3(azar.randf_range(-34, 26), 0, azar.randf_range(-110, -31))
		if libres.any(func(q): return Vector2(q.x - p.x, q.z - p.z).length() < 3.2):
			continue
		libres.append(p)
		arbol(p, azar.randf_range(6, 11), negro)
		n += 1
	for i in 14:
		bultos(Vector3(azar.randf_range(-33, 25), 0, azar.randf_range(-108, -32)), Vector3(1.4, 0.15, 1.4), 5, 0.5, roca, i)
	for p: Vector3 in PAPELES:
		lampara(p + Vector3.UP * 1.6, Color("ffcf6a"), 6, 1.4)
	for p in [[-4, -110], [-30, -52], [22, -80]]:
		antorcha(Vector3(p[0], 0, p[1]), Color("6aff9a"), 8)
	zona(AABB(Vector3(-36, -4, -112), Vector3(64, 20, 82)), {ambiente = Color("7a7a98"), energia = 0.34, densidad = 0.045, niebla = Color("2a2030"), sol = 0.16, fondo = Color("1e1624")})
	clima(Color(0.7, 0.66, 0.68, 0.8), 180, Vector3(0.07, 0.03, 0.07), 1.3, Vector3(0.4, 0, 0.2))


func _costillas() -> void:
	piso(-32, 28, -174, -114, 0, roca)
	piso(-9, 1, -115, -111, 0, ceniza)
	for i in 8:
		costilla(Vector3(-31, -1, -118 - i * 7), Vector3(27, -1, -118 - i * 7), 21, 2.4)
	for i in 9:                                               # la espina, arriba
		_bloque(Vector3(-2, 21.4, -115 - i * 6.6), Vector3(4, 2.6, 4.6), hueso)
		_bloque(Vector3(-2, 23.6, -115 - i * 6.6), Vector3(1.4, 3, 1.6), hueso)
	for v in [[-34, -32, -174, -112], [28, 30, -174, -112]]:
		caja(v[0], v[1], -1, 5, v[2], v[3], roca)
	caja(-32, 28, -1, 5, -176, -174, roca)
	for j: Vector3 in JAULAS:
		var raiz := j
		for i in 4:
			for k in 6:
				var a: Vector3 = [Vector3(-2 + k * 0.8, 0, -2), Vector3(2, 0, -2 + k * 0.8), Vector3(-2 + k * 0.8, 0, 2), Vector3(-2, 0, -2 + k * 0.8)][i]
				if i != 2:
					_bloque(raiz + a + Vector3.UP * 1.5, Vector3(0.18, 3, 0.18), hueso)
		_bloque(raiz + Vector3.UP * 3.1, Vector3(4.6, 0.3, 4.6), hueso)
		pared(raiz + Vector3(0, 1.5, -2), Vector3(4.4, 3, 0.3))
		pared(raiz + Vector3(-2, 1.5, 0), Vector3(0.3, 3, 4.4))
		pared(raiz + Vector3(2, 1.5, 0), Vector3(0.3, 3, 4.4))
		rejas.append(Objetos.Persiana.crear(self, raiz + Vector3(0, 0, 2), 4.2, 3))
		lampara(raiz + Vector3(0, 2.6, 3), Color("6affc8"), 8, 1.6)
		for k in 2:
			var m := Modelo.new([["mon", "guardia"], ["tuk", "vecino"], ["elite", "mon"]][JAULAS.find(j)][k])
			m.position = raiz + Vector3(-0.8 + k * 1.6, 0, 0.2)
			m.rotation.y = PI
			add_child(m)
			m.desarmar()
			presos.append(m)
	for p in [[-27, -122], [22, -120], [-14, -150], [12, -150], [24, -168], [-28, -168]]:
		antorcha(Vector3(p[0], 0, p[1]))
	for p in [[-8, -128, 5], [8, -142, 6], [-26, -156, 7], [20, -152, 5]]:
		aguja(Vector3(p[0], 0, p[1]), p[2], 2.6)
	bultos(Vector3(2, 0, -170), Vector3(12, 1, 2), 22, 1.5, hueso, 8)


## Gólgota: la bestia está quieta y lo que camina es el suelo.
func _bestia() -> void:
	var b := BESTIA
	cielo_de_abaddon(b, Vector3(0, 0, -1), 0.95)
	add_child(golgota)
	var antes := get_child_count()
	var cuero := _material_pixel(Color("6a3a3c"), 3.0, 0.16)
	var placa := _material_pixel(Color("8a5a50"), 2.2, 0.12)
	# lomo: por acá se camina
	piso(b.x - 9, b.x + 9, -19, 19, 20, placa)
	for i in 10:
		var z := -21.0 + i * 4.6
		var ancho := 19.0 + sin((i + 1) * 0.31) * 5.0
		_bloque(b + Vector3(0, 13.6, z), Vector3(ancho, 11.6, 4.8), cuero)
		_bloque(b + Vector3(0, 7.4, z), Vector3(ancho * 0.7, 2.4, 4.8), cuero)
		for lado in [-1, 1]:
			_bloque(b + Vector3(lado * (ancho / 2.0 + 0.2), 15, z), Vector3(0.8, 7, 1.6), hueso)
	for lado in [-1, 1]:
		for i in 7:
			var p := _bloque(b + Vector3(lado * 9.6, 21, -16 + i * 5.4), Vector3(1.0, 3.2, 1.6), hueso)
			p.rotation.z = -lado * 0.35
		limite(b.x + lado * 9 - 0.2, b.x + lado * 9 + 0.2, 20, 22.2, -19, 11 if lado > 0 else 19)
	for k in 4:
		var pata := Node3D.new()
		pata.position = b + Vector3([-9, 9, -9, 9][k], 13, [-13, -13, 14, 14][k])
		golgota.add_child(pata)
		for i in 4:
			var m := _bloque(Vector3(0, -2.4 - i * 3.6, sin(i * 1.3) * 0.8), Vector3(6.4 - i * 0.7, 4.2, 6.6 - i * 0.7), cuero if i < 3 else hueso)
			m.reparent(pata, false)
		pata.set_meta("fase", [0.0, PI, PI, 0.0][k])
		_patas.append(pata)
	_cabeza = Node3D.new()
	_cabeza.position = b + Vector3(0, 13, -24)
	golgota.add_child(_cabeza)
	var cr := craneo(Vector3(0, -7, -5), 9.0)
	cr.reparent(_cabeza, false)
	for lado in [-1, 1]:
		_bloque(Vector3(lado * 3.6, 0.4, -12.2), Vector3(1.6, 1.6, 0.6), _color(Color("ff7a2a"), true)).reparent(_cabeza, false)
	_cabeza.add_child(_luz_suelta(Vector3(0, 0, -15), Color("ff8a3a"), 22, 3.0))
	# cola: el arranque
	piso(b.x - 4, b.x + 4, 25, 37, 3, hueso)
	for i in 8:
		_bloque(b + Vector3(0, 9.5 - i * 1.0, 23 + i * 2.3), Vector3(6.5 - i * 0.5, 3, 2.6), cuero if i % 2 else hueso) if i < 1 else null
		_bloque(b + Vector3(0, 1.4 - i * 0.12, 26 + i * 2.6), Vector3(7 - i * 0.6, 2.2, 2.4), cuero)
	_bloque(b + Vector3(0, 5.4, 23.4), Vector3(5, 9, 3), cuero)
	# repisas del costado
	piso(b.x + 11, b.x + 16, 14, 21, 6, hueso)
	_bloque(b + Vector3(11.5, 5, 17.5), Vector3(3, 1.4, 5), cuero)
	piso(b.x + 10.5, b.x + 15, -13, 10, 12, hueso)
	for z in [-11, -3, 5]:
		var v := _bloque(b + Vector3(11.4, 9.6, z), Vector3(0.6, 5.4, 0.6), hueso)
		v.rotation.z = 0.5
	limite(b.x + 15, b.x + 15.3, 12, 14.4, -13, 10)
	# templo
	var sangre := _material_pixel(Color("7a1e2a"), 1.6, 0.12)
	piso(b.x - 5.5, b.x + 5.5, -7, 7, 28, ladrillo)
	for x in [-4.8, 4.8]:
		for z in [-6.2, -2, 2.2, 6.2]:
			caja(b.x + x - 0.55, b.x + x + 0.55, 20, 27, z - 0.55, z + 0.55, hueso)
	for i in 3:
		_bloque(b + Vector3(0, 27.4 - i * 0.5, 0), Vector3(12.4 - i, 0.5, 15.4 - i), sangre)
	caja(b.x - 1.4, b.x + 1.4, 20, 21.4, -1, 1, ladrillo)
	_bloque(b + Vector3(0, 22.2, 0), Vector3(1.6, 1.6, 1.6), _color(Color("ff7a2a"), true))
	lampara(b + Vector3(0, 23.6, 0), Color("ff8a3a"), 16, 2.6)
	for x in [-5.2, 5.2]:
		for z in [-6.6, 6.6]:
			caja(b.x + x - 0.4, b.x + x + 0.4, 28, 30.2, z - 0.4, z + 0.4, hueso)
			_bloque(b + Vector3(x, 30.6, z), Vector3(0.7, 0.8, 0.7), _color(Color("ffb03a"), true))
		_bloque(b + Vector3(x * 1.02, 24, 0), Vector3(0.12, 4.4, 2.4), _color(Color("a82a3a")))
	lampara(b + Vector3(0, 31, 0), Color("ffa04a"), 14, 2.0)
	lampara(b + Vector3(13, 15, 0), Color("ffa04a"), 14, 1.8)
	lampara(b + Vector3(0, 23, 15), Color("ffa04a"), 14, 1.6)
	lampara(b + Vector3(0, 23, -15), Color("ffa04a"), 14, 1.6)
	for a in [[Vector3(13.5, 12, 17.5), Vector3(13.5, 6.05, 17.5)], [Vector3(13, 18, 7), Vector3(13, 12.05, 7)], [Vector3(6, 26, 14), Vector3(5, 20.05, 14.5)], [Vector3(0, 34, 3), Vector3(0, 28.05, 4)]]:
		var arg := Argolla.crear(golgota, b + a[0], b + a[1], 30.0)
		subida.append(arg)
		_bloque(b + a[0] + Vector3.UP * 0.7, Vector3(2.4, 0.4, 0.4), hueso)
		_bloque(b + a[0] + Vector3(-1.2, -2.6, 0), Vector3(0.35, 6.8, 0.35), hueso)
	for n in get_children().slice(antes):                      # todo lo de la bestia se mueve junto
		n.reparent(golgota)
	# el bosque que pasa por abajo
	var azar := RandomNumberGenerator.new()
	azar.seed = 5
	var oscuro := _material_pixel(Color("4a3a40"), 5.0, 0.14)
	_bloque(b + Vector3(0, -1.6, 0), Vector3(300, 1, 320), oscuro)
	for i in 70:
		var x: float = azar.randf_range(12, 120) * [-1.0, 1.0][i % 2]
		var d := Node3D.new()
		d.position = b + Vector3(x, -1.2, azar.randf_range(-150, 150))
		add_child(d)
		var alto := azar.randf_range(5, 11)
		if i % 5 == 0:
			for k in 3:
				_bloque(Vector3(0, alto * (0.2 + k * 0.3), 0), Vector3(5 - k * 1.4, alto * 0.34, 5 - k * 1.4), roca).reparent(d, false)
		else:
			_bloque(Vector3(0, alto / 2, 0), Vector3(0.6, alto, 0.6), _color(Color("241a20"))).reparent(d, false)
			for k in 3:
				var r := _bloque(Vector3(cos(k * 2.1) * 1.2, alto * (0.6 + k * 0.15), sin(k * 2.1) * 1.2), Vector3(0.25, 0.25, 3), _color(Color("241a20")))
				r.rotation = Vector3(0.6, k * 2.1, 0)
				r.reparent(d, false)
		_suelo.append(d)


func _luz_suelta(p: Vector3, color: Color, alcance: float, fuerza: float) -> OmniLight3D:
	var l := lampara(p, color, alcance, fuerza)
	remove_child(l)
	return l


func listo() -> void:
	puente.position.y = -12.0


func subir_puente() -> void:
	puente.create_tween().tween_property(puente, "position:y", 0.0, 2.6)


func _process(dt: float) -> void:
	super(dt)
	mover_bestia(dt)
	for m: Modelo in presos:
		m.animar(dt, m.get_meta("paso", 0.0), 6.0)


func mover_bestia(dt: float) -> void:
	_t += dt
	var paso := 7.5 * maxf(0.0, 1.0 - cae)
	for d: Node3D in _suelo:
		d.position.z += paso * dt
		if d.position.z > 150.0:
			d.position.z -= 300.0
	for p: Node3D in _patas:
		p.rotation.x = sin(_t * 1.5 + p.get_meta("fase")) * 0.34 * maxf(0.0, 1.0 - cae)
	_cabeza.rotation = Vector3(sin(_t * 0.75) * 0.06 + minf(cae, 1.0) * 0.5, sin(_t * 0.4) * 0.12, 0)
