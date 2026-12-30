class_name Mapa4
extends Escenario
## La ciudad en llamas y la nave nodriza. Se cruza por los techos, trepando edificios caídos,
## y se sube por la rampa hasta la sala del trono (y = 14).

const NAVE := 14.0
const TERRAZA_1 := 9.0
const TERRAZA_2 := 12.5
const BALIZAS := [Vector3(-24, -4, -92), Vector3(25, 5, -98)]
const TRONO := Vector3(0, NAVE, -222)
const SALA := Vector3(0, NAVE, -198)
const PORTALES := [Vector3(-26, 0.05, 6), Vector3(24, 0.05, 14), Vector3(-6, 0.05, -16), Vector3(26, 0.05, 40)]
const REFUGIOS := [Vector3(4, 0, 52), Vector3(-22, 0, 40), Vector3(20, 0, 28), Vector3(-2, 0, 12), Vector3(-26, 0, 2)]

var escudo: MeshInstance3D
var _choque_escudo: StaticBody3D
var _asfalto: StandardMaterial3D
var _cemento: StandardMaterial3D
var _casco: StandardMaterial3D
var _casco2: StandardMaterial3D
var _oro: StandardMaterial3D
var _negro: StandardMaterial3D


func _ready() -> void:
	_ambiente({fondo = Color("2a0a10"), ambiente = Color("d87a60"), energia = 0.55, niebla = Color("5a1a18"), densidad = 0.009, luz = Color("ff9a6a"), fuerza = 0.95,
		giro = Vector3(-0.8, 0.5, 0), edificios = [Color("3a1e24"), Color("2e1a26"), Color("442420"), Color("331c2c")]})
	boveda([Color("ff8a3a"), Color("d8502a"), Color("a03028"), Color("6a1e28"), Color("421426"), Color("2a0e20"), Color("1a0a18")], Vector3(0, 0, -80))
	_asfalto = _material_pixel(Color("3a2a2e"), 4.0)
	_cemento = _material_pixel(Color("6e5450"), 2.0)
	_casco = _material_pixel(Color("33222e"), 2.0, 0.12)
	_casco2 = _material_pixel(Color("4a2a34"), 2.0, 0.12)
	_oro = _color(Color("c8902c"))
	_negro = _color(Color("170c12"))
	_barrio()
	_techos()
	_campo()
	_rampa_nave()
	_trono()
	clima(Color(1.0, 0.5, 0.2, 0.8), 150, Vector3(0.09, 0.09, 0.09), 4.0, Vector3(2, 0, 1))
	_horizonte(Vector3(0, 0, -80), 215.0, [Color("5a1e24"), Color("481822")], false)
	zona(AABB(Vector3(-32, 12, -240), Vector3(64, 24, 89)), {ambiente = Color("c87a78"), energia = 0.75, niebla = Color("2a0a10"), densidad = 0.008, sol = 0.0})


func refugio(p: Vector3) -> void:
	for x in [-3.0, 3.0]:
		for z in [-2.6, 2.6]:
			caja(p.x + x - 0.4, p.x + x + 0.4, p.y, p.y + 3.4, p.z + z - 0.4, p.z + z + 0.4, _cemento)
	caja(p.x - 4, p.x + 4, p.y + 3.4, p.y + 4.2, p.z - 3.6, p.z + 3.6, _cemento)
	caja(p.x - 3.9, p.x + 3.9, p.y + 3.5, p.y + 3.9, p.z + 3.6, p.z + 3.65, _color(Color("5affc8"), true), false)
	lampara(p + Vector3.UP * 2.8, Color("7affd8"), 8, 1.3)


# ============================================================================
func _barrio() -> void:
	piso(-38, 38, -56, 74, 0, _asfalto)
	for i in 9:
		var z := -56 + i * 14.6
		edificio(-52, -38, z, z + 14, [22.0, 14.0, 27.0, 18.0, 11.0, 24.0, 30.0, 16.0, 21.0][i])
		edificio(38, 52, z, z + 14, [16.0, 25.0, 12.0, 28.0, 20.0, 15.0, 23.0, 18.0, 27.0][i])
	for i in 6:
		edificio(-38 + i * 12.8, -25.6 + i * 12.8, 74, 86, [18.0, 26.0, 14.0, 22.0, 17.0, 29.0][i])
	for r in REFUGIOS:
		refugio(r)
	# grietas con lava: se cruzan por las losas
	for l in [[-38, -8, 26, 30], [2, 38, 40, 43.5], [8, 38, -2, 2], [-14, 6, 20, 22.6]]:
		lava(l[0], l[1], l[2], l[3], 0.06)
		lampara(Vector3((l[0] + l[1]) / 2.0, 1.6, (l[2] + l[3]) / 2.0), Color("ff6a2a"), 14, 2.0)
	for l in [[-24, -19, 25.6, 30.4], [12, 17, 39.6, 43.9], [28, 33, 39.6, 43.9], [20, 25, -2.4, 2.4], [-6, -2, 19.6, 23]]:
		var losa := caja(l[0], l[1], -0.6, 0.12, l[2], l[3], _cemento, false)
		pared(losa.position, losa.mesh.size)
	for a in [[-10, 60, 0.4, "6a2a2a"], [12, 62, 1.3, "4a4a5a"], [-30, 52, 0.1, "8a5a2a"], [28, 52, 1.7, "6a2a2a"], [10, 18, 0.7, "4a4a5a"], [-30, 14, 1.2, "8a5a2a"], [30, 12, 0.3, "4a4a5a"], [-14, 6, 1.5, "6a2a2a"]]:
		auto(Vector3(a[0], 0, a[1]), a[2], Color(a[3]))
	for f in [[-10, 61, 1.1], [28, 53, 1.2], [-31, 14, 1.0], [14, -8, 1.3], [-34, 60, 1.4], [33, 24, 1.2], [6, 32, 0.9]]:
		fogata(Vector3(f[0], 1.0, f[1]), f[2])
	for b in [[-14, 48, 3], [20, 56, 4], [32, 34, 5], [-34, 34, 6], [8, 8, 7], [32, -10, 8]]:
		bultos(Vector3(b[0], 0, b[1]), Vector3(2.2, 1.0, 1.8), 12, 1.6, _cemento, b[2], true)
	# la autopista caída que corta la calle: solo se pasa por los techos
	caja(-38, 38, 0, 8.5, -47, -41, _cemento)
	bultos(Vector3(0, 0, -40), Vector3(36, 3, 1.6), 46, 2.6, _cemento, 12)
	bultos(Vector3(0, 7, -44), Vector3(36, 2, 2), 30, 2.4, _cemento, 13)


func _techos() -> void:
	# primer edificio caído: la fachada quedó como rampa
	rampa(Vector3(-26, 0, -6), Vector3(-26, TERRAZA_1, -24), 9, _edificios[1])
	caja(-30, -22, 0, 5.5, -24, -17, _cemento)
	caja(-37.5, -8, 0, TERRAZA_1, -40, -24, _edificios[0])
	for b in [[-37.5, -30.6, -24.4, -24], [-21.4, -8, -24.4, -24], [-37.5, -37.1, -40, -24], [-8.4, -8, -29, -24], [-8.4, -8, -40, -34.5]]:
		caja(b[0], b[1], TERRAZA_1, TERRAZA_1 + 1.0, b[2], b[3], _cemento)
	caja(-34, -31, TERRAZA_1, TERRAZA_1 + 2.6, -37, -33, _negro)
	refugio(Vector3(-16, TERRAZA_1, -35))
	# puente: un cartel caído entre dos terrazas
	rampa(Vector3(-8.2, TERRAZA_1, -31.7), Vector3(6.2, TERRAZA_2, -31.7), 4.6, _color(Color("8a5a2a")))
	caja(6, 34, 0, TERRAZA_2, -40, -18, _edificios[2])
	for b in [[6, 34, -18.4, -18], [33.6, 34, -40, -18], [6, 6.4, -29, -18], [6, 6.4, -40, -34.5]]:
		caja(b[0], b[1], TERRAZA_2, TERRAZA_2 + 1.0, b[2], b[3], _cemento)
	refugio(Vector3(14, TERRAZA_2, -25))
	caja(26, 29, TERRAZA_2, TERRAZA_2 + 3, -24, -21, _negro)
	for i in 5:
		_bloque(Vector3(30, TERRAZA_2 + 1 + i * 2, -36), Vector3(0.5, 2, 0.5), _color(Color("c8443a") if i % 2 else Color("e0d0c8")))
	lampara(Vector3(24, TERRAZA_2 + 4, -30), Color("ff9a5a"), 14, 1.8)
	lampara(Vector3(-22, TERRAZA_1 + 4, -32), Color("ff9a5a"), 14, 1.8)
	# segundo edificio caído, del otro lado de la autopista
	rampa(Vector3(24, TERRAZA_2, -39.8), Vector3(24, 0, -66), 8, _edificios[3])
	for x in [19.6, 28.0]:
		limite(x, x + 0.4, 6, 16, -48, -40)


## El campo frente a la nave: un cráter, un pedazo de casco y la rampa cerrada por un escudo.
func _campo() -> void:
	piso(-44, -36, -112, -56, 0, _asfalto)
	piso(-36, -12, -80, -56, 0, _asfalto)
	piso(-12, 44, -112, -56, 0, _asfalto)
	piso(-36, -12, -112, -104, 0, _asfalto)
	piso(-44, 44, -124, -112, 0, _asfalto)
	piso(-36, -12, -104, -80, -4, _asfalto)
	for v in [[-36.5, -36, -104, -80], [-12, -11.5, -104, -80], [-36, -12, -104.5, -104]]:
		caja(v[0], v[1], -4.5, -0.02, v[2], v[3], _cemento)
	caja(-36, -29, -4.5, -0.02, -80, -79.5, _cemento)
	caja(-19, -12, -4.5, -0.02, -80, -79.5, _cemento)
	rampa(Vector3(-24, 0, -79.8), Vector3(-24, -4, -89), 10, _cemento)
	lava(-35.5, -29, -103.5, -90, -3.92)
	lava(-19, -12.5, -103.5, -90, -3.92)
	lampara(Vector3(-24, 0, -96), Color("ff6a2a"), 18, 2.2)
	# pedazo de casco: se sube por atrás
	piso(16, 34, -104, -92, 5, _casco2)
	caja(16, 34, 0, 4.2, -104, -92, _casco)
	rampa(Vector3(38, 0, -84), Vector3(38, 5, -98), 5, _casco2)
	piso(34, 40.5, -104, -98, 5, _casco2)
	caja(34, 40.5, 0, 4.2, -104, -98, _casco)
	for i in 6:
		_bloque(Vector3(17 + i * 3, 5.6 + (i % 3) * 0.7, -103), Vector3(1.4, 2.6 + i % 3, 1.0), _casco).rotation.z = 0.3 * (i % 3 - 1)
	for z in [-126.0]:
		caja(-44, -6, 0, 14, z, z + 2, _casco)
		caja(6, 44, 0, 14, z, z + 2, _casco)
	for x in [-44.0, 44.0]:
		limite(x - 0.4, x + 0.4, 0, 10, -126, -56)
		bultos(Vector3(x * 1.04, 0, -90), Vector3(2, 7, 34), 40, 5.0, _cemento, int(x) + 60)
	caja(-38, 10, 0, 3, -56.5, -56, _cemento, false)
	for f in [[-6, -72, 1.2], [10, -92, 1.4], [-40, -100, 1.3], [40, -70, 1.3], [4, -106, 1.0]]:
		fogata(Vector3(f[0], 0.4, f[1]), f[2])
	for r in [Vector3(0, 0, -84), Vector3(8, 0, -66)]:
		refugio(r)
	for b in [[-8, -96, 14], [12, -78, 15], [-30, -66, 16], [30, -76, 17]]:
		bultos(Vector3(b[0], 0, b[1]), Vector3(1.8, 1.0, 1.8), 10, 1.8, _casco, b[2], true)


func abrir_escudo() -> void:
	escudo.visible = false
	_choque_escudo.collision_layer = 0
	Efectos.estallar(self, escudo.position, Color("ff4a5a"), 60, 9.0, 0.3, 1.0)


func _rampa_nave() -> void:
	var casco := MeshInstance3D.new()                       # la nodriza, aterrizada sobre la ciudad
	casco.mesh = Escenario.malla_nave()
	casco.scale = Vector3.ONE * 2.2
	casco.position = Vector3(0, 53, -196)
	add_child(casco)
	for x in [-30.0, 30.0]:
		for z in [-160.0, -225.0]:
			caja(x - 3, x + 3, 0, 36, z - 3, z + 3, _casco)
	rampa(Vector3(0, 0, -113), Vector3(0, NAVE, -146), 11, _casco2)
	for x in [-6.2, 5.6]:
		for i in 9:
			var k := i / 8.0
			var y := k * NAVE
			caja(x, x + 0.6, y - 1, y + 1.6, -146 + (1 - k) * 33 - 2.2, -146 + (1 - k) * 33 + 2.2, _casco)
			if i % 2 == 0:
				caja(x + 0.1, x + 0.5, y + 1.6, y + 1.9, -146 + (1 - k) * 33 - 0.4, -146 + (1 - k) * 33 + 0.4, _color(Color("ff4a3a"), true), false)
	_choque_escudo = pared(Vector3(0, 5, -114.5), Vector3(12, 12, 0.5))
	_choque_escudo.collision_layer = Bala.PUERTA
	escudo = _bloque(Vector3(0, 4, -114.5), Vector3(11.4, 9, 0.2), Efectos.luz(Color(1.0, 0.25, 0.3, 0.35)))
	for x in [-6.6, 6.6]:
		caja(x - 0.7, x + 0.7, 0, 9, -115.2, -113.8, _casco)
	# vestíbulo
	cuarto(-10, 10, -170, -145.8, NAVE, 9, _casco, _casco2, [["s", 0, 10], ["n", 0, 7]], _casco, 6.5)
	for z in [-150.0, -158.0, -166.0]:
		for x in [-9.0, 9.0]:
			caja(x - 0.8, x + 0.8, NAVE, NAVE + 9, z - 0.8, z + 0.8, _casco)
			caja(x - 0.85, x + 0.85, NAVE + 3, NAVE + 3.3, z - 0.85, z + 0.85, _color(Color("ff4a3a"), true), false)
		lampara(Vector3(0, NAVE + 7, z), Color("ff6a5a"), 12, 1.7)


func _trono() -> void:
	cuarto(-28, 28, -234, -170, NAVE, 18, _casco, _casco2, [["s", 0, 7]], _casco, 6.5)
	caja(-2.2, 2.2, NAVE, NAVE + 0.04, -216, -170, _color(Color("8a1a20")), false)
	for lado in [-1, 1]:
		caja(lado * 2.3 - 0.12, lado * 2.3 + 0.12, NAVE, NAVE + 0.05, -216, -170, _oro, false)
		for j in 4:
			var z := -180.0 - j * 11.0
			caja(lado * 17 - 1.3, lado * 17 + 1.3, NAVE, NAVE + 18, z - 1.3, z + 1.3, _casco2)
			caja(lado * 17 - 1.6, lado * 17 + 1.6, NAVE, NAVE + 1, z - 1.6, z + 1.6, _oro, false)
			caja(lado * 17 - 0.8, lado * 17 + 0.8, NAVE + 7, NAVE + 14, z + 1.3, z + 1.4, _color(Color("a01c22")), false)
			fogata(Vector3(lado * 23.5, NAVE + 0.6, z - 5), 1.2)
		lava(lado * 25.5 - 2.0, lado * 25.5 + 2.0, -233, -171, NAVE + 0.08)
	for i in 4:                                             # tarima baja, para subirla caminando
		caja(-9 + i, 9 - i, NAVE + i * 0.1, NAVE + 0.1 + i * 0.1, -233, -218 - i * 0.8, _casco2 if i % 2 else _casco, false)
	# ventanal del fondo: la ciudad ardiendo
	caja(-14, 14, NAVE + 5, NAVE + 15, -233.6, -233.4, _color(Color("ff7a2a"), true), false)
	for i in 9:
		caja(-14 + i * 3.2, -11.6 + i * 3.2, NAVE + 5, NAVE + 7 + (i * 5) % 6, -233.4, -233.3, _color(Color("3a1018"), true), false)
	for x in [-14.0, -4.7, 4.7, 14.0]:
		caja(x - 0.3, x + 0.3, NAVE + 4.6, NAVE + 15.4, -233.5, -233, _oro, false)
	# el trono
	caja(-1.9, 1.9, NAVE, NAVE + 1.35, -227, -224.4, _casco)
	caja(-1.9, 1.9, NAVE + 1.35, NAVE + 6.4, -227.3, -226.4, _casco)
	for lado in [-1, 1]:
		caja(lado * 1.7 - 0.3, lado * 1.7 + 0.3, NAVE + 1.35, NAVE + 2.2, -226.6, -224.4, _oro, false)
		for i in 4:
			caja(lado * (0.4 + i * 0.5) - 0.18, lado * (0.4 + i * 0.5) + 0.18, NAVE + 6.4, NAVE + 8.8 - i * 0.6, -227.1, -226.7, _oro, false)
	lampara(Vector3(0, NAVE + 6, -219), Color("ff9a5a"), 15, 2.6)
	lampara(Vector3(0, NAVE + 10, -198), Color("ff7a5a"), 24, 1.8)
	lampara(Vector3(0, NAVE + 8, -178), Color("ff7a5a"), 16, 1.5)
