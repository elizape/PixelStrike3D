class_name Abaddon
extends RefCounted
## Los modelos de la Parte 3: Brandt, Klein y la gente (y las bestias) de Abaddon.

## nombre -> esqueleto que usa para moverse
const CUERPOS := {brandt = "humano", klein = "humano", skarn = "humano", malgar = "humano", malgar_caido = "humano", vieja = "humano", demonio = "humano", demonio_2 = "humano",
	diablillo = "humano", brujo = "humano", gargola = "humano", cornudo = "zyrak", oyente = "crawler",
	byte_playa = "humano", jade_playa = "humano"}


static func _v(x: int, y: int, z: int) -> Vector3i:
	return Vector3i(x, y, z)


static func mallas(cual: String) -> Dictionary:
	return load("res://guiones/abaddon.gd").call("_" + cual)


static func _palo() -> Voxel:
	return Voxel.new().caja(_v(0, 0, 0), _v(0, 0, 0), Color.BLACK)


## Comandante Arno Brandt: canoso, bigote, uniforme verde con tapado.
static func _brandt() -> Dictionary:
	var verde := Color("4a5a44")
	var oscuro := Color("2e3a2c")
	var piel := Color("d8a888")
	var canas := Color("c8c8cc")
	var cabeza: Voxel = Modelo._cabeza(piel, canas, Color("2a3a4a"))
	cabeza.caja(_v(-3, 3, -6), _v(3, 3, -6), canas).caja(_v(-3, 2, -6), _v(-2, 2, -6), canas).caja(_v(2, 2, -6), _v(3, 2, -6), canas)
	cabeza.caja_redonda(_v(-6, 10, -6), _v(6, 14, 6), oscuro).caja(_v(-5, 10, -8), _v(5, 10, -6), Color("1a201a")).caja(_v(-1, 11, -7), _v(1, 13, -7), Color("ffcf4a"))
	var torso: Voxel = Modelo._torso(verde, oscuro, Color("5a4028"), 5)
	torso.caja(_v(-6, -8, 2), _v(6, 10, 4), oscuro).caja_redonda(_v(-7, 9, -3), _v(-4, 12, 3), Color("ffcf4a")).caja_redonda(_v(4, 9, -3), _v(7, 12, 3), Color("ffcf4a"))
	for i in 3:
		torso.caja(_v(1 + i, 7, -5), _v(1 + i, 8, -5), [Color("c23a3a"), Color("3a7ac2"), Color("e8d84a")][i])
	var arma := Voxel.new().caja(_v(-1, 0, -9), _v(1, 2, 3), Color("3a3a3e")).caja(_v(0, 1, -11), _v(0, 1, -10), Color("ffd98a"), true)
	return Modelo._humanoide(torso, cabeza, verde, oscuro, Color("231a14"), piel, arma)


## Presidente Waldo Klein: traje, banda y jopo.
static func _klein() -> Dictionary:
	var traje := Color("2c3a6a")
	var piel := Color("f0c0a0")
	var jopo := Color("f0c84a")
	var cabeza: Voxel = Modelo._cabeza(piel, jopo, Color("3a5a8a"))
	cabeza.caja_redonda(_v(-6, 11, -7), _v(6, 15, 4), jopo).caja(_v(-3, 15, -8), _v(6, 17, -3), jopo).caja(_v(-4, 0, -6), _v(4, 1, -4), piel)
	var torso: Voxel = Modelo._torso(traje, Color("f4f4f4"), Color("1a1a24"), 6)
	torso.caja_redonda(_v(-6, 0, -5), _v(6, 6, -3), traje).caja(_v(0, 4, -5), _v(0, 9, -5), Color("c22a3a"))
	for i in 11:                                                # la banda
		torso.caja(_v(-5 + i, 11 - i, -6), _v(-4 + i, 11 - i, -5), [Color("e8c83a"), Color("f4f4f4")][i % 2])
	return Modelo._humanoide(torso, cabeza, traje, Color("f4f4f4"), Color("16161c"), piel, _palo())


static func _cuernos(c: Voxel, y: int, largo: int, color: Color, abre := 1) -> void:
	for lado in [-1, 1]:
		for i in largo:
			var g := 1 if i < largo / 2 else 0
			c.caja(_v(lado * (5 + i * abre / 2) - g, y + i, -1 - g), _v(lado * (5 + i * abre / 2) + g, y + i, -1 + g + i / 3), color)


static func _cabeza_demonio(piel: Color, ojos: Color) -> Voxel:
	var c := Voxel.new().caja_redonda(_v(-5, 0, -5), _v(5, 11, 5), piel).caja(_v(-3, -2, -6), _v(3, 1, -3), piel.darkened(0.2))
	for lado in [-1, 1]:
		c.pintar(_v(lado * 3 - 1, 5, -5), _v(lado * 3, 6, -5), ojos, true)
		c.caja(_v(lado * 3 - 1, 7, -6), _v(lado * 3 + 1, 7, -6), piel.darkened(0.45))
		c.caja(_v(lado * 6, 4, -1), _v(lado * 7, 7, 1), piel.darkened(0.15))
		c.caja(_v(lado * 2, -1, -7), _v(lado * 2, 1, -7), Color("f0e8d0"))
	return c


static func _diablillo() -> Dictionary:
	var piel := Color("c2382e")
	var cabeza := _cabeza_demonio(piel, Color("ffe84a"))
	_cuernos(cabeza, 10, 5, Color("e8d8b0"))
	var torso := Voxel.new().caja_redonda(_v(-4, 0, -3), _v(4, 11, 3), piel).caja(_v(-3, 3, -4), _v(3, 9, -4), piel.lightened(0.15))
	for i in 8:                                                 # cola en punta
		torso.caja(_v(0, i / 2, 3 + i), _v(0, 1 + i / 2, 4 + i), piel.darkened(0.2))
	torso.caja(_v(-1, 4, 11), _v(1, 5, 12), Color("ff9a2a"), true)
	var arma := Voxel.new().caja(_v(0, 0, -12), _v(0, 0, 8), Color("4a2a20"))
	for x in [-2, 0, 2]:
		arma.caja(_v(x, 0, -17), _v(x, 0, -13), Color("ffb03a"), true)
	arma.caja(_v(-2, 0, -13), _v(2, 0, -13), Color("6a5a5a"))
	return Modelo._humanoide(torso, cabeza, piel, piel.darkened(0.3), Color("3a1410"), piel.darkened(0.2), arma)


static func _demonio(color := Color("a8503a"), ropa := Color("4a3a5a")) -> Dictionary:
	var cabeza := _cabeza_demonio(color, Color("ffd04a"))
	_cuernos(cabeza, 9, 6, Color("d8c8a0"), 2)
	return Modelo._humanoide(Modelo._torso(ropa, ropa.lightened(0.2), Color("8a6a3a"), 5), cabeza, ropa, ropa.darkened(0.2), Color("2a1a18"), color, _palo())


static func _demonio_2() -> Dictionary:
	return _demonio(Color("6a5a8a"), Color("7a3a2a"))


static func _vieja() -> Dictionary:
	var piel := Color("a8707a")
	var cabeza := _cabeza_demonio(piel, Color("ffc87a"))
	_cuernos(cabeza, 8, 4, Color("b8a890"), 3)
	cabeza.caja_redonda(_v(-6, 8, -2), _v(6, 13, 7), Color("d8d0d0")).elipsoide(Vector3(0, 13, 6), Vector3(4, 4, 4), Color("d8d0d0"))
	var torso: Voxel = Modelo._torso(Color("5a3a4a"), Color("8a6a5a"), Color("3a2430"), 5)
	torso.caja_redonda(_v(-6, -10, -5), _v(6, 1, 5), Color("5a3a4a")).caja_redonda(_v(-7, 7, -4), _v(7, 12, 5), Color("a88a5a"))
	return Modelo._humanoide(torso, cabeza, Color("5a3a4a"), Color("8a6a5a"), Color("2a1a20"), piel, _palo())


static func _brujo() -> Dictionary:
	var ceniza := Color("6a6468")
	var hueso := Color("e0d8c0")
	var cabeza := Voxel.new().caja_redonda(_v(-4, 0, -5), _v(4, 10, 4), hueso, 0.04).caja_redonda(_v(-6, 4, -3), _v(6, 13, 6), ceniza).caja(_v(-3, 13, 0), _v(3, 17, 5), ceniza)
	cabeza.caja(_v(-6, -1, 0), _v(6, 5, 6), ceniza)
	for lado in [-1, 1]:
		cabeza.pintar(_v(lado * 2 - 1, 5, -5), _v(lado * 2, 7, -5), Color("6aff5a"), true)
	cabeza.pintar(_v(-2, 1, -5), _v(2, 1, -5), Color("2a2428"))
	var torso: Voxel = Modelo._torso(ceniza, Color("4a4448"), hueso, 5)
	torso.caja_redonda(_v(-6, -11, -5), _v(6, 2, 5), ceniza).caja(_v(-1, -10, -6), _v(1, 9, -5), Color("8a2a2a"))
	for i in 3:
		torso.caja(_v(-3 + i * 3, 9, -5), _v(-2 + i * 3, 10, -5), hueso)
	var arma := Voxel.new().caja(_v(0, -1, -10), _v(1, 0, 14), Color("4a3828")).elipsoide(Vector3(0.5, -0.5, -13), Vector3(3, 3, 3), Color("6aff5a"), true)
	return Modelo._humanoide(torso, cabeza, ceniza, Color("4a4448"), Color("2a2428"), hueso, arma)


static func _gargola() -> Dictionary:
	var piedra := Color("8a8a94")
	var cabeza := _cabeza_demonio(piedra, Color("ff7a3a"))
	_cuernos(cabeza, 10, 4, Color("6a6a74"), 2)
	var torso := Voxel.new().caja_redonda(_v(-5, 0, -4), _v(5, 12, 4), piedra)
	for lado in [-1, 1]:                                         # alas
		for i in 15:
			torso.caja(_v(lado * (4 + i), 12 + i / 3 - absi(i - 9) / 2, 4), _v(lado * (4 + i), 14 + i / 3, 5), Color("6a6a74"))
			torso.caja(_v(lado * (4 + i), 2 + i / 2 + (i * 5) % 4, 5), _v(lado * (4 + i), 11 + i / 3, 5), piedra.darkened(0.15))
	return Modelo._humanoide(torso, cabeza, piedra, piedra.darkened(0.2), piedra.darkened(0.35), piedra.darkened(0.2), _palo())


static func _cornudo() -> Dictionary:
	var pelaje := Color("7a3a2a")
	var oscuro := Color("4a2018")
	var hueso := Color("efe4c8")
	var torso := Voxel.new().elipsoide(Vector3(0, 3, -5), Vector3(8, 8, 9), pelaje).elipsoide(Vector3(0, 1, 6), Vector3(6, 6, 8), pelaje)
	for i in 7:
		torso.caja(_v(-1, 10 - i / 2, -10 + i * 3), _v(1, 13 - i / 2, -8 + i * 3), oscuro)
	for p: Vector3i in torso.celdas.keys():
		if (p.x * 2 + p.z * 3 + p.y) % 11 == 0 and absi(p.x) > 4:
			torso.pintar(p, p, Color("ff7a2a"), true)
	var cabeza := Voxel.new().elipsoide(Vector3(0, 0, -3), Vector3(5, 5, 6), pelaje).caja_redonda(_v(-3, -4, -11), _v(3, 1, -4), oscuro)
	for lado in [-1, 1]:
		cabeza.caja(_v(lado * 3, 1, -9), _v(lado * 4, 2, -7), Color("ffd04a"), true)
		for i in 12:                                             # los cuernos con los que se clava
			var g := 1 if i < 8 else 0
			cabeza.caja(_v(lado * (5 + mini(i, 5)) - g, 3 + i / 4, -3 - i - g), _v(lado * (5 + mini(i, 5)) + g, 4 + i / 4 + g, -3 - i), hueso)
	var pata := Voxel.new().caja_redonda(_v(-3, -9, -3), _v(3, 2, 3), pelaje).caja(_v(-3, -13, -4), _v(3, -10, 3), oscuro)
	var cola := Voxel.new().caja(_v(0, 0, 0), _v(1, 1, 8), oscuro)
	var cola2 := Voxel.new().elipsoide(Vector3(0, 0, 3), Vector3(2, 2, 4), Color("ff7a2a"), true)
	var m := {torso = torso, cabeza = cabeza, pata = pata, cola = cola, cola2 = cola2}
	for k: String in m:
		m[k] = m[k].malla(Modelo.CUBO)
	return m


## Sin ojos y con orejas enormes.
static func _oyente() -> Dictionary:
	Voxel.tinte = func(c: Color) -> Color: return Color.from_hsv(0.08, 0.14, clampf(c.v * 1.5 + 0.12, 0.0, 0.85))
	var m: Dictionary = Modelo._mallas_crawler()
	Voxel.tinte = Callable()
	var piel := Color("c8b8a8")
	var cabeza := Voxel.new().elipsoide(Vector3(0, 1, -4), Vector3(5, 5, 7), piel).caja(_v(-3, -4, -11), _v(3, -2, -2), Color("5a2a2a"))
	for i in 4:
		cabeza.caja(_v(-3 + i * 2, -2, -11), _v(-3 + i * 2, -1, -10), Color("f4ead8"))
	for lado in [-1, 1]:
		for i in 13:
			var ancho := 4 - absi(i - 6) / 2
			cabeza.caja(_v(lado * (5 + i / 2), 1 + i, -2 - ancho), _v(lado * (5 + i / 2), 1 + i, -2 + ancho), piel.darkened(0.12))
			if ancho > 2:
				cabeza.pintar(_v(lado * (5 + i / 2), 1 + i, -4), _v(lado * (5 + i / 2), 1 + i, 0), Color("d87a7a"))
	m.cabeza = cabeza.malla(Modelo.CUBO)
	return m


## Skarn, el Heraldo: flaco, túnica negra y dorada, corona de cuernos y la lista.
static func _skarn() -> Dictionary:
	var piel := Color("8a94a8")
	var tela := Color("241c2c")
	var oro := Color("d8a83a")
	var cabeza := Voxel.new().caja_redonda(_v(-4, 0, -4), _v(4, 13, 4), piel, 0.04).caja(_v(-2, -3, -5), _v(2, 0, -3), piel)
	for lado in [-1, 1]:
		cabeza.pintar(_v(lado * 2 - 1, 6, -4), _v(lado * 2, 7, -4), Color("ff4a3a"), true)
	for i in 5:
		cabeza.caja(_v(-4 + i * 2, 13, -4), _v(-4 + i * 2, 16 + [3, 1, 5, 1, 3][i], -3), oro)
	cabeza.caja(_v(-5, 12, -5), _v(5, 13, 5), oro)
	var torso: Voxel = Modelo._torso(tela, oro, oro, 5)
	torso.caja_redonda(_v(-6, -11, -5), _v(6, 1, 5), tela).caja(_v(-1, -10, -6), _v(1, 2, -5), oro)
	torso.caja_redonda(_v(-10, 8, -4), _v(-5, 14, 4), tela).caja_redonda(_v(5, 8, -4), _v(10, 14, 4), tela)
	torso.caja(_v(-10, 14, -3), _v(-6, 14, 3), oro).caja(_v(6, 14, -3), _v(10, 14, 3), oro)
	var lista := Voxel.new().caja(_v(-3, 0, -10), _v(4, 0, -6), Color("e8dcb8")).caja(_v(-3, -9, -10), _v(4, 0, -10), Color("e8dcb8"))
	for i in 4:
		lista.caja(_v(-2, -8 + i * 2, -11), _v(3 - i % 2, -8 + i * 2, -11), Color("a82a2a"), true)
	lista.caja(_v(-4, 0, -11), _v(5, 1, -10), oro)
	return Modelo._humanoide(torso, cabeza, tela, oro, Color("16121c"), piel, lista)


## Rey Malgar: tres mil años de comer bien.
## Después de la pelea, con la corona rota.
static func _malgar_caido() -> Dictionary:
	return _malgar(false)


static func _malgar(corona := true) -> Dictionary:
	var piel := Color("a83a2a")
	var manto := Color("4a1a3a")
	var oro := Color("ffc23a")
	var cabeza := _cabeza_demonio(piel, Color("fff06a"))
	cabeza.caja_redonda(_v(-7, -4, -7), _v(7, 3, 3), piel.lightened(0.08)).caja(_v(-4, 0, -8), _v(4, 0, -8), Color("3a1010"))
	_cuernos(cabeza, 6, 14, Color("e8d8b0"), 2)
	if corona:
		cabeza.caja(_v(-6, 11, -6), _v(6, 13, 6), oro)
	for i in 4 if corona else 0:
		cabeza.caja(_v(-6 + i * 4, 14, -6), _v(-6 + i * 4, 17, -6), oro).caja(_v(-6 + i * 4, 15, -7), _v(-6 + i * 4, 15, -7), Color("ff4a4a"), true)
	var torso := Voxel.new().elipsoide(Vector3(0, 5, -1), Vector3(11, 9, 8), piel).caja_redonda(_v(-13, 7, -5), _v(13, 14, 7), manto)
	torso.caja(_v(-11, -10, 5), _v(11, 12, 8), manto).caja(_v(-2, 8, -8), _v(2, 12, -6), oro).caja(_v(-1, 9, -9), _v(1, 11, -9), Color("ff5a2a"), true)
	for x in range(-12, 13, 3):
		torso.caja(_v(x, 13, -5), _v(x + 1, 15, 7), Color("f0e8d8"))
	var arma := Voxel.new().caja(_v(-1, -1, -20), _v(1, 1, 10), Color("5a3a2a")).elipsoide(Vector3(0, 0, -23), Vector3(5, 5, 5), Color("ff7a1e"), true).caja(_v(-5, -1, -19), _v(5, 1, -18), oro)
	var m: Dictionary = Modelo._humanoide(torso, cabeza, piel, oro, Color("3a1a14"), piel, arma)
	var brazo := Voxel.new().caja_redonda(_v(-4, -11, -4), _v(4, 2, 4), piel).caja(_v(-4, -8, -4), _v(4, -6, 4), oro).caja_redonda(_v(-3, -14, -3), _v(3, -10, 3), piel)
	m.brazo = brazo.malla(Modelo.CUBO)
	return m


## De vacaciones: camisa floreada, malla y ojotas.
static func _byte_playa() -> Dictionary:
	return _de_playa(Color("7a4a26"), Color("f0b890"), Color("ffcf4a"), Color("e8503a"), Color("2f6b9e"), false)


static func _jade_playa() -> Dictionary:
	return _de_playa(Color("8a5226"), Color("f2bd94"), Color("4ad8a0"), Color("fff4d8"), Color("d8407a"), true)


static func _de_playa(pelo: Color, piel: Color, camisa: Color, flor: Color, malla_: Color, cola: bool) -> Dictionary:
	var cabeza: Voxel = Modelo._cabeza(piel, pelo, Color("2a1a18"))
	cabeza.caja(_v(-6, 9, -6), _v(6, 10, -5), Color("16161c")).caja(_v(-5, 9, -7), _v(-1, 11, -6), Color("16161c")).caja(_v(1, 9, -7), _v(5, 11, -6), Color("16161c"))
	if cola:
		cabeza.elipsoide(Vector3(0, 9, 9), Vector3(2.6, 3, 3.4), pelo).elipsoide(Vector3(0, 4, 11), Vector3(2, 5, 2.2), pelo)
	var torso := Voxel.new().caja_redonda(_v(-5, 0, -3), _v(5, 11, 3), camisa)
	for p: Vector3i in torso.celdas.keys():
		if (p.x * 3 + p.y * 5 + p.z * 7) % 13 < 2:
			torso.pintar(p, p, flor)
	torso.caja(_v(-1, 6, -4), _v(1, 11, -4), piel)
	if not cola:                                              # el transmisor de la Parte 1, de recuerdo
		torso.caja(_v(-1, 3, -5), _v(1, 5, -4), Color("3a4048")).caja(_v(0, 4, -6), _v(0, 4, -6), Color("6aff8a"), true)
	var m: Dictionary = Modelo._humanoide(torso, cabeza, camisa, flor, Color("c8a878"), piel, _palo())
	var brazo := Voxel.new().caja_redonda(_v(-2, -4, -2), _v(2, 1, 2), camisa).caja(_v(-1, -12, -1), _v(1, -4, 1), piel)
	var pierna := Voxel.new().caja_redonda(_v(-2, -5, -2), _v(2, 0, 2), malla_).caja(_v(-1, -11, -1), _v(1, -5, 1), piel).caja(_v(-2, -12, -4), _v(2, -11, 2), Color("8a5a3a"))
	m.brazo = brazo.malla(Modelo.CUBO)
	m.pierna = pierna.malla(Modelo.CUBO)
	return m
