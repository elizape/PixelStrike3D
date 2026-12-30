class_name Mapa8
extends Escenario
## Hangar enorme y casi a oscuras: pasarelas arriba, contenedores, un cuarto de control y la única nave.

const NAVE := Vector3(0, 0, -24)
const CELDAS := [Vector3(31, 6.05, 16), Vector3(-29, 0.05, 33), Vector3(29, 0.05, 33)]
const TERMINAL := Vector3(8, 0.05, -16)
const CENTRO := Vector3(0, 0.05, 11)
const BOCAS := [Vector3(-32, 0.05, 18), Vector3(32, 0.05, 6), Vector3(-20, 0.05, -34), Vector3(20, 0.05, -34), Vector3(0, 0.05, 37)]
## consola -> dónde pega la luz
const REFLECTORES := [[Vector3(-18, 0.05, 3), Vector3(-8, 0, 5)], [Vector3(18, 0.05, 3), Vector3(8, 0, 5)], [Vector3(-18, 0.05, 20), Vector3(-8, 0, 18)], [Vector3(18, 0.05, 20), Vector3(8, 0, 18)]]

var salida: MeshInstance3D
var _lamparas: Array = []
var _focos: Array = []
var _acero: StandardMaterial3D
var _oxido: StandardMaterial3D
var _zona := {ambiente = Color("8a88c0"), energia = 0.5, niebla = Color("0a0814"), densidad = 0.013, sol = 0.0, fondo = Color("04030a")}


func _ready() -> void:
	_ambiente({fondo = Color("04030a"), ambiente = Color("8a88c0"), energia = 0.5, niebla = Color("0a0814"), densidad = 0.013, luz = Color("a8a0ff"), fuerza = 0.0})
	zona(AABB(Vector3(-60, -20, -60), Vector3(120, 60, 120)), _zona)
	_acero = _material_pixel(Color("4a4c60"), 2.4, 0.1)
	_oxido = _material_pixel(Color("6e4a48"), 1.8, 0.12)
	var suelo := _material_pixel(Color("3c3a4c"), 3.0, 0.1)
	cuarto(-36, 36, -40, 40, 0, 17, suelo, _acero, [], _acero)
	for x in [-24.0, 0.0, 24.0]:                             # vigas del techo
		_bloque(Vector3(x, 15.8, 0), Vector3(1.2, 1.2, 79), _oxido)
	for z in range(-32, 40, 16):
		_bloque(Vector3(0, 14.8, z), Vector3(71, 0.9, 0.9), _oxido)
	# compuerta al cielo
	caja(-14, 14, 0, 13, -40, -39.2, _material_pixel(Color("2a2838"), 1.6, 0.1))
	for i in 5:
		_bloque(Vector3(0, 1.5 + i * 2.6, -39.1), Vector3(27, 0.25, 0.1), _color(Color("ffb02e"), true))
	_pasarelas()
	_nave()
	_cosas()


func _pasarelas() -> void:
	rampa(Vector3(-32.5, 0, 6), Vector3(-32.5, 6, -9), 3, _oxido)
	piso(-35.5, -30, -38.5, -9, 6, _oxido)
	piso(-30, -14.5, -38.5, -34, 6, _oxido)
	piso(14.5, 30, -38.5, -34, 6, _oxido)
	piso(-14.5, 14.5, -34.5, -31.5, 6, _oxido)
	piso(-17, -14.5, -34, -31.5, 6, _oxido)
	piso(14.5, 17, -34, -31.5, 6, _oxido)
	piso(30, 35.5, -38.5, 19, 6, _oxido)
	for v in [[-30.2, -30, -34, -9], [30, 30.2, -34, 19], [30, 35.5, 18.8, 19], [-30, -17, -34.2, -34], [17, 30, -34.2, -34], [-17, 17, -31.7, -31.5]]:
		caja(v[0], v[1], 6, 7.0, v[2], v[3], _acero)
	for p in [[-30.5, -20], [30.5, -20], [30.5, 0], [30.5, 18], [-30.5, -34], [30.5, -34]]:
		caja(p[0] - 0.4, p[0] + 0.4, 0, 5, p[1] - 0.4, p[1] + 0.4, _acero)


func _nave() -> void:
	salida = MeshInstance3D.new()
	salida.mesh = Bestiario.nave_prestada()
	salida.scale = Vector3.ONE * 3.0
	salida.position = NAVE + Vector3(0, 2.2, 0)
	add_child(salida)
	pared(NAVE + Vector3(0, 1.6, 0.5), Vector3(4.4, 3.2, 8.6))
	pared(NAVE + Vector3(0, 1.2, 2), Vector3(9.8, 1.4, 4))
	for a in 14:
		var ang := a * TAU / 14
		_bloque(NAVE + Vector3(cos(ang) * 7.5, 0.02, sin(ang) * 7.5), Vector3(1.8, 0.04, 0.4), _color(Color("ffc83c"), true)).rotation.y = -ang + PI / 2
	_lamparas.append(lampara(NAVE + Vector3(0, 7, 3), Color("8affff"), 17, 2.4))
	caja(TERMINAL.x - 0.7, TERMINAL.x + 0.7, 0, 1.4, TERMINAL.z - 1.6, TERMINAL.z - 1.0, _color(Color("1a1626")))
	caja(TERMINAL.x - 0.6, TERMINAL.x + 0.6, 1.4, 2.4, TERMINAL.z - 1.5, TERMINAL.z - 1.3, _color(Color("6aff9a"), true))


func _cosas() -> void:
	# cuarto de control: vidrio, consolas y la segunda celda
	cuarto(-35.5, -22, 26, 39.5, 0, 5, _acero, _oxido, [["e", 30, 4]], _acero, 3.6)
	for i in 3:
		caja(-35, -34, 0, 1.2, 28 + i * 3.4, 30.4 + i * 3.4, _color(Color("1a1626")))
		_bloque(Vector3(-34.8, 2.0, 29.2 + i * 3.4), Vector3(0.1, 0.9, 2.0), _color([Color("ff5a5a"), Color("6affff"), Color("ffb02e")][i], true))
	_lamparas.append(lampara(Vector3(-29, 3.6, 33), Color("ff8a6a"), 11, 1.6))
	# laberinto de contenedores alrededor de la tercera
	for c in [[20, 27, 0], [20, 34, 0], [26, 26, 1], [33, 27, 1], [25, 37.6, 1], [33, 37.4, 1], [24.6, 32, 0], [-14, 31, 1], [12, 34, 0], [-28, 16, 0], [26, 12, 1], [-22, -18, 0], [22, -20, 0], [-27, 21, 1], [24, -8, 1]]:
		var t := Vector3(6, 3, 2.6) if c[2] == 1 else Vector3(2.6, 3, 6)
		var color: Color = [Color("6a3a5a"), Color("3a5a6a"), Color("7a5a3a"), Color("4a4a7a")][absi(c[0] + c[1]) % 4 as int]
		caja(c[0] - t.x / 2, c[0] + t.x / 2, 0, 3, c[1] - t.z / 2, c[1] + t.z / 2, _material_pixel(color, 1.4, 0.1))
		if absi(c[0] * 3 + c[1]) % 3 == 0:
			caja(c[0] - t.x / 2 + 0.4, c[0] + t.x / 2 - 0.4, 3, 6, c[1] - t.z / 2, c[1] + t.z / 2, _material_pixel(color.darkened(0.3), 1.4, 0.1))
	for r in REFLECTORES:                                    # consolas y focos apagados
		var p: Vector3 = r[0]
		caja(p.x - 0.5, p.x + 0.5, 0, 1.3, p.z - 0.5, p.z + 0.5, _color(Color("1a1626")))
		_bloque(p + Vector3(0, 1.4, 0), Vector3(0.7, 0.2, 0.7), _color(Color("ffe08a"), true))
		var foco := _bloque(p + Vector3(0, 12, 0), Vector3(1.6, 1.2, 2.0), _color(Color("d8d8e8")))
		foco.look_at(r[1])
		var luz := SpotLight3D.new()
		luz.position = p + Vector3(0, 11.6, 0)
		luz.spot_range = 26
		luz.spot_angle = 34
		luz.light_energy = 0.0
		luz.light_color = Color("fff4d8")
		luz.shadow_enabled = false
		add_child(luz)
		luz.look_at(r[1])
		_focos.append(luz)
	for p in [[-12, 12, "8a7aff"], [12, 12, "8a7aff"], [0, 30, "6a8aff"], [-29, -20, "ff8a6a"], [31, 4, "ff8a6a"], [27, 32, "6affc8"]]:
		var l := lampara(Vector3(p[0], 8 if absf(p[0]) < 25 else 9 if p[1] < 10 else 4, p[1]), Color(p[2]), 17, 1.5)
		_lamparas.append(l)
	for i in 9:                                              # cables que cuelgan
		var p := Vector3(-28 + (i * 23) % 57, 0, -30 + (i * 17) % 61)
		_bloque(p + Vector3.UP * (12.5 + i % 3), Vector3(0.1, 6, 0.1), _color(Color("16141f")))


func oscurecer(si: bool) -> void:
	_zona.energia = 0.05 if si else 0.5
	for l: OmniLight3D in _lamparas:
		l.visible = not si


func prender(i: int, segundos: float) -> void:
	var l: SpotLight3D = _focos[i]
	l.light_energy = 14.0
	l.create_tween().tween_property(l, "light_energy", 0.0, 0.8).set_delay(segundos)
