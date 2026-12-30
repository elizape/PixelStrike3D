class_name Bestiario
extends RefCounted
## Los personajes de Khar: la mayoría son los de siempre con otros colores, igual que las variantes del 2D.

## Reglas: [tono desde, tono hasta, saturación mínima, color nuevo, brillo]. Todo color que cae en la regla se cambia.
const VARIANTES := {
	guardia = ["raptor", [[0.78, 0.98, 0.3, Color("e8b838"), 1.05], [0.55, 0.72, 0.1, Color("9c2434"), 1.9]]],
	escudo = ["raptor", [[0.78, 0.98, 0.3, Color("4aa8e8"), 1.05], [0.55, 0.72, 0.1, Color("2a4a9c"), 1.8]]],
	elite = ["raptor", [[0.78, 0.98, 0.3, Color("b0a8a8"), 0.85], [0.55, 0.72, 0.1, Color("4a3a5a"), 0.9]]],
	tuk = ["raptor", [[0.78, 0.98, 0.3, Color("5ad87a"), 1.0], [0.55, 0.72, 0.1, Color("a8783a"), 2.1]]],
	iri = ["raptor", [[0.78, 0.98, 0.3, Color("ff9a4a"), 1.0], [0.55, 0.72, 0.1, Color("4a5a8a"), 1.8]]],
	mon = ["raptor", [[0.78, 0.98, 0.3, Color("6ad0d8"), 1.0], [0.55, 0.72, 0.1, Color("8a5aa8"), 1.9]]],
	vecino = ["raptor", [[0.78, 0.98, 0.3, Color("8ab8f0"), 1.0], [0.55, 0.72, 0.1, Color("5a8a5a"), 1.9]]],
	igneo = ["zyrak", [[0.45, 0.64, 0.5, Color("ff6a1e"), 1.05], [0.55, 0.75, 0.05, Color("5a2a24"), 1.0]]],
	pipo = ["zyrak", [[0.45, 0.64, 0.5, Color("4affa8"), 1.0], [0.55, 0.75, 0.05, Color("7a9a9a"), 1.7]]],
	oru = ["crawler", [[0.2, 0.5, 0.2, Color("7aa0e8"), 1.5], [0.9, 1.0, 0.2, Color("a87ad0"), 1.8]]],
	drax = ["vorr", [[0.78, 0.98, 0.3, Color("4aa8e8"), 1.0], [0.55, 0.72, 0.1, Color("3a5aa8"), 1.7], [0.94, 1.0, 0.6, Color("2a3a9c"), 1.2]]],
	sarn = ["vorr", [[0.78, 0.98, 0.3, Color("c8b8b8"), 0.9], [0.55, 0.72, 0.1, Color("3a2a48"), 1.1], [0.94, 1.0, 0.6, Color("5a1a6a"), 1.1]]],
	sombra = ["kratos", [[0.0, 0.1, 0.5, Color("8a3aff"), 0.8], [0.03, 0.16, 0.15, Color("4a3a68"), 0.6]]],
}
## Las que no caminan: una sola pieza.
const COSAS := ["dron", "caza", "asteroide", "cazadora", "resto", "avispa"]


static func _v(x: int, y: int, z: int) -> Vector3i:
	return Vector3i(x, y, z)


static func mallas(cual: String) -> Dictionary:
	if cual in COSAS:
		return {torso = load("res://guiones/bestiario.gd").call("_" + cual).malla(Modelo.CUBO * {dron = 1.0, caza = 2.0, asteroide = 3.2, cazadora = 5.0, resto = 3.0, avispa = 1.9}[cual])}
	var reglas: Array = VARIANTES[cual][1]
	Voxel.tinte = func(c: Color) -> Color:
		for r: Array in reglas:
			if c.h >= r[0] and c.h <= r[1] and c.s >= r[2]:
				var n: Color = r[3]
				return Color.from_hsv(n.h, n.s, clampf(c.v * r[4], 0.05, 1.0))
		return c
	var m: Dictionary = Modelo.armar(VARIANTES[cual][0])
	Voxel.tinte = Callable()
	return m


static func _dron() -> Voxel:
	var v := Voxel.new().elipsoide(Vector3(0, 0, 0), Vector3(8, 6, 8), Color("3a4a5e"))
	v.caja(_v(-3, -2, -9), _v(3, 2, -7), Color("10161c")).caja(_v(-1, -1, -10), _v(1, 1, -9), Color("ff4a5a"), true)
	for lado in [-1, 1]:
		v.caja(_v(lado * 9 - 1, 0, -2), _v(lado * 9 + 1, 1, 2), Color("5a6e84")).caja_redonda(_v(lado * 13 - 3, 1, -4), _v(lado * 13 + 3, 3, 4), Color("2a3440"))
		v.caja(_v(lado * 13 - 1, 0, -1), _v(lado * 13 + 1, 0, 1), Color("78c8ff"), true)
	return v.caja(_v(0, 6, 0), _v(0, 10, 0), Color("5a6e84")).caja(_v(0, 11, 0), _v(0, 11, 0), Color("ff4a5a"), true)


static func _caza() -> Voxel:
	var v := Voxel.new().elipsoide(Vector3(0, 0, 0), Vector3(4, 3, 10), Color("6a3a34"))
	v.caja(_v(-1, 1, -6), _v(1, 3, -2), Color("ffb02e"), true)
	for lado in [-1, 1]:
		for i in 11:
			v.caja(_v(lado * (4 + i), -1, -4 + i), _v(lado * (4 + i), 0, 5 + i / 3), Color("8a4a3c") if i % 3 else Color("4a2a2a"))
		v.caja(_v(lado * 14, -2, -2), _v(lado * 15, 1, 9), Color("4a2a2a")).caja(_v(lado * 14, -1, -4), _v(lado * 14, 0, -3), Color("ff5a3a"), true)
	return v.caja(_v(-2, -1, 10), _v(2, 1, 11), Color("ff8a2a"), true)


static func _asteroide() -> Voxel:
	var v := Voxel.new().elipsoide(Vector3.ZERO, Vector3(7, 6, 6.5), Color("7a6a62"), false, 0.2)
	v.elipsoide(Vector3(4, 3, 2), Vector3(4, 4, 4), Color("6a5a54"), false, 0.2).elipsoide(Vector3(-4, -2, -3), Vector3(4.5, 3.5, 4), Color("857468"), false, 0.2)
	return v


## Pedazo de una nave que no llegó.
static func _resto() -> Voxel:
	var v := Voxel.new().elipsoide(Vector3(0, 0, 0), Vector3(5, 4, 10), Color("5a5a68"))
	for c: Vector3i in v.celdas.keys():
		if c.z > 4 + (c.x * 3 + c.y * 5) % 4 or c.y > 1 and c.z < -2:
			v.celdas.erase(c)
		elif (c.x + c.z * 2) % 7 == 0:
			v.celdas[c] = Color("3a3440")
	for i in 9:
		v.caja(_v(5 + i, -1, -3 + i / 2), _v(5 + i, 0, 4 - i / 3), Color("6e6a78"))
	return v.caja(_v(-1, 1, 2), _v(1, 2, 3), Color("ff8a3a"), true)


## Bicho volador de la Garganta.
static func _avispa() -> Voxel:
	var v := Voxel.new().elipsoide(Vector3(0, 0, 2), Vector3(4, 4, 8), Color("7a2a3a"))
	v.elipsoide(Vector3(0, 1, -7), Vector3(4, 4, 4), Color("a83a3a"))
	for lado in [-1, 1]:
		v.caja(_v(lado * 2 - 1, 2, -11), _v(lado * 2, 3, -10), Color("ffe84a"), true)
		for i in 12:
			v.caja(_v(lado * (3 + i), 3 + i / 3, -3 + i / 3), _v(lado * (3 + i), 3 + i / 3, 5 + (i * 5) % 4), Color("d86a4a") if i % 3 else Color("5a1a2a"))
		for i in 5:
			v.caja(_v(lado * (3 + i / 2), 5 + i, -7), _v(lado * (3 + i / 2), 5 + i, -6), Color("e8d8b0"))
	return v.caja(_v(-1, -1, 10), _v(1, 1, 15), Color("ffb03a"), true)


static func _cazadora() -> Voxel:
	var v := Voxel.new().elipsoide(Vector3(0, 0, 2), Vector3(9, 5, 15), Color("4a2430"))
	v.elipsoide(Vector3(0, 4, 6), Vector3(5, 4, 7), Color("6a343c")).caja(_v(-3, 3, -9), _v(3, 5, -5), Color("ffb02e"), true)
	for lado in [-1, 1]:
		for i in 14:
			v.caja(_v(lado * (8 + i), -1 - i / 5, -10 + i), _v(lado * (8 + i), 1 - i / 6, 10 + i / 2), Color("6a343c") if i % 4 else Color("2e1620"))
		v.caja_redonda(_v(lado * 14 - 2, -5, -14), _v(lado * 14 + 2, -2, 4), Color("2e1620")).caja(_v(lado * 14 - 1, -4, -16), _v(lado * 14 + 1, -3, -14), Color("ff5a2a"), true)
		v.caja(_v(lado * 5 - 2, -1, 17), _v(lado * 5 + 2, 2, 19), Color("ff8a2a"), true)
	return v


## La nave que "toman prestada" en el capítulo 5.
static func nave_prestada() -> ArrayMesh:
	var v := Voxel.new().elipsoide(Vector3(0, 0, 0), Vector3(6, 4, 13), Color("3a7a86"))
	v.elipsoide(Vector3(0, 3, -4), Vector3(3.4, 3, 5), Color("0d3b46")).caja(_v(-1, 5, -6), _v(1, 5, -4), Color("8affff"), true)
	for lado in [-1, 1]:
		for i in 10:
			v.caja(_v(lado * (5 + i), -1, -2 + i / 2), _v(lado * (5 + i), 0, 8 + i / 3), Color("4a96a0") if i % 3 else Color("28545e"))
		v.caja_redonda(_v(lado * 8 - 2, -3, 2), _v(lado * 8 + 2, 1, 13), Color("28545e")).caja(_v(lado * 8 - 1, -2, 14), _v(lado * 8 + 1, 0, 15), Color("6affff"), true)
		v.caja(_v(lado * 14, -2, -4), _v(lado * 14, 1, 6), Color("28545e"))
	return v.malla(0.11)
