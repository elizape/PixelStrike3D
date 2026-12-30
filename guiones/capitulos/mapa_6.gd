class_name Mapa6
extends Escenario
## Un barrio de Khar: el callejón de los Caídos (con techo y sótano), las calles que patrullan, el
## recorrido de la persecución y la plaza de la estatua.

const PLANO := [
	"#################",      # plaza
	"##ppppppppppppp##",
	"##ppppppppppppp##",
	"##ppppppppppppp##",
	"##ppppppppppppp##",
	"##ppppppppppppp##",
	"##ppppppppppppp##",
	"##ppppppppppppp##",
	"#######..########",      # persecución
	"#######..########",
	"###......########",
	"###......########",
	"###..############",
	"###..############",
	"###.........#####",
	"###.........#####",
	"##########..#####",
	"###.........#####",
	"###.........#####",
	"###..############",
	"###..############",
	"##.............##",      # patrullas
	"##.##..##.##.#.##",
	"##.##..##.##.#.##",
	"##.............##",
	"##.###.###.##..##",
	"##.###.###.##.###",
	"##.............##",
	"#######..########",
	"#.....#..#......#",      # el callejón
	"#.###.#..#.####.#",
	"#.###......####.#",
	"#.....RR.......##",
	"###.##RR...##..##",
	"#...........#..##",
	"#.##.##..##.#..##",
	"#.##.##..##....##",
	"#OOO.##..####.###",
	"####.##..####.###",
	"####..........###",
	"#######..########",
	"#######..########",
	"#################"]
const RUTA := [Vector3(-18, 0, 0), Vector3(-18, 0, -14), Vector3(10, 0, -14), Vector3(10, 0, -26), Vector3(-18, 0, -26), Vector3(-18, 0, -42), Vector3(-2, 0, -42), Vector3(-2, 0, -57)]
const PLAZA := Vector3(0, 0.05, -68)

var estatua: Modelo


func _ready() -> void:
	_ambiente({fondo = Color("140a26"), ambiente = Color("9a88c8"), energia = 0.62, niebla = Color("2a1a48"), densidad = 0.01, luz = Color("c8c0ff"), fuerza = 0.8,
		giro = Vector3(-0.95, 0.5, 0), edificios = [Color("2e2444"), Color("243048"), Color("3a2440"), Color("20383f")]})
	boveda([Color("6a3a78"), Color("50307a"), Color("382870"), Color("281e5c"), Color("1c1648"), Color("120e34")])
	astro(Vector3(-120, 150, -260), 11, Color("e8d8ff"), 3.0, 0.15)
	astro(Vector3(-50, 190, -270), 6, Color("ffb890"), 3.0, 0.15)
	_horizonte(Vector3(0, 0, 0), 150.0, [Color("3a2a5e"), Color("2c2250")], false, Color("ff7a5a"))
	var sucio := _material_pixel(Color("4a3e4c"), 3.0, 0.16)
	var limpio := _material_pixel(Color("a098b8"), 4.0, 0.05)
	plano(PLANO, 4.0, Vector3(-34, 0, -86), {"." = sucio, "p" = limpio, "O" = null, "R" = sucio}, [9.0, 19.0])
	_callejon()
	_patrullas()
	_plaza()


func _callejon() -> void:
	var ladrillo := _material_pixel(Color("5a3a4a"), 1.6, 0.12)
	var chapa := _material_pixel(Color("3e5a62"), 1.8, 0.12)
	# el techo del taller, con su rampa de chapas
	caja(-10, -2, 0, 4, 42, 50, ladrillo)
	caja(-10.2, -1.8, 3.9, 4.0, 41.8, 50.2, chapa, false)
	rampa(Vector3(4, 0, 51), Vector3(-4, 4, 51), 1.8, chapa)
	caja(-7, -4, 3.6, 4.0, 50, 51.9, chapa)
	caja(-10, -8.5, 4, 5.4, 42, 43.5, chapa)
	bultos(Vector3(-3.5, 4.2, 43.5), Vector3(0.8, 0.3, 0.6), 5, 0.6, ladrillo, 5)
	# el sótano: se baja por la rampa del fondo
	rampa(Vector3(-18, 0, 64), Vector3(-25.5, -4, 64), 3.8, sucio_())
	piso(-30, -25, 62, 66, -4, sucio_())
	caja(-30.5, -18, -4.5, 0, 61.5, 62, ladrillo)
	caja(-30.5, -30, -4.5, 0, 62, 66, ladrillo)
	caja(-30, -18, -0.6, 0.02, 66, 66.5, ladrillo)
	caja(-30, -18.4, 0, 1.0, 61.8, 62, chapa)
	limite(-30, -18, 0, 4, 61.8, 62)
	cuarto(-30, -18.5, 66, 78, -4, 3.4, sucio_(), ladrillo, [["n", -27.5, 3.6]], chapa, 3.0)
	for i in 4:
		caja(-29.6, -28.8, -4, -2.4 - 0.3 * (i % 2), 68 + i * 2.4, 69.6 + i * 2.4, chapa)
		_bloque(Vector3(-28.9, -2.9, 68.8 + i * 2.4), Vector3(0.1, 0.4, 0.8), _color([Color("6aff9a"), Color("ffb02e"), Color("6affff")][i % 3], true))
	caja(-23, -20, -4, -3.1, 76.4, 77.4, _color(Color("5a4030")))
	lampara(Vector3(-24, -1.6, 72), Color("ffb070"), 11, 2.0)
	lampara(Vector3(-24, 2.6, 64), Color("6affff"), 9, 1.5)
	# feria
	for p in [[-14, 52.8, 180, "3cb478"], [8, 46, 270, "dc8232"], [-2.8, 37.5, 90, "c84878"], [14, 37, 180, "5a78dc"], [2.8, 60, 270, "c8a03c"], [22, 56, 270, "8a5ac8"], [-6, 73.8, 180, "3cb4b4"]]:
		puesto(Vector3(p[0], 0, p[1]), p[2], Color(p[3]))
	for s in [[-28, 50, 1], [-15, 74, 2], [20, 68, 3], [27, 34, 4], [-27, 34, 5], [10, 58, 6], [-3, 80, 7], [22, 47, 8], [-22, 45, 9], [6, 32, 10]]:
		bultos(Vector3(s[0], 0, s[1]), Vector3(0.9, 0.7, 0.9), 8, 0.7, [ladrillo, chapa, sucio_()][s[2] % 3], s[2])
	for g in [[-14, 6, 45, 47], [-6, 4, 55, 60], [-12, 14, 38, 36], [-5.5, 1.5, 66, 64], [18, 26, 42, 40]]:
		guirnalda(Vector3(g[0], 5.2, g[2]), Vector3(g[1], 5.2, g[3]))
	for i in 9:                                             # ropa colgada entre edificios
		var z := 30.0 + i * 5.6
		_bloque(Vector3(-5.8 + (i % 3) * 1.3, 6.2, z), Vector3(0.9, 1.3, 0.06), _color([Color("8a5a5a"), Color("5a7a8a"), Color("a89a6a")][i % 3]))
	for i in 16:                                            # caños en las paredes y charcos raros
		var p: Array = [[-5.9, 58], [1.9, 66], [-5.9, 70], [-17.9, 58], [-14.1, 70], [17.9, 70], [21.9, 62], [-29.9, 40]][i % 8]
		if i < 8:
			_bloque(Vector3(p[0], 4, p[1]), Vector3(0.3, 8, 0.3), chapa)
		else:
			_bloque(Vector3(p[0] + (1.4 if p[0] < 0 else -1.4), 0.02, p[1] + 2), Vector3(1.6, 0.03, 1.2), _color(Color("3a8a5a"), true))
	neon(Vector3(-1.9, 6, 56), -PI / 2, Color("ff4a8a"), 3)
	neon(Vector3(-9.9, 5.6, 55.9), PI, Color("6affc8"), 4)
	neon(Vector3(14, 6, 38.1), 0, Color("ffb02e"), 4)


func sucio_() -> StandardMaterial3D:
	return _material_pixel(Color("54464e"), 2.4, 0.16)


func _patrullas() -> void:
	for p in [[-12, 25.4, 0, "c84878"], [8, 12.8, 90, "5a78dc"], [-20, 12, 90, "dc8232"], [14, 24, 90, "3cb478"], [-10, 1.6, 0, "8a5ac8"], [20, 2, 90, "c8a03c"], [2, 0.6, 90, "3cb4b4"], [-4.5, 13.4, 0, "a05050"]]:
		puesto(Vector3(p[0], 0, p[1]), p[2], Color(p[3]), true)
	for i in 6:
		var p := Vector3(-22 + i * 9, 0, [27.6, 14.6, -1.6][i % 3])
		_bloque(p + Vector3.UP * 2.2, Vector3(0.16, 4.4, 0.16), _color(Color("1a1626")), true)
		_bloque(p + Vector3.UP * 4.4, Vector3(0.5, 0.4, 0.5), _color(Color("ffb0d8"), true))
		lampara(p + Vector3.UP * 4, Color("ff9ad0"), 10, 1.5)
	neon(Vector3(-18, 5, -1.9), PI, Color("ff4a5a"), 5)
	for z in [-12.0, -26.0, -42.0]:
		lampara(Vector3(-16, 4, z), Color("ff5a5a"), 14, 2.0)
		lampara(Vector3(4, 4, z - 1), Color("ff5a5a"), 14, 2.0)


func _plaza() -> void:
	var marmol := _material_pixel(Color("c8c0dc"), 2.0, 0.05)
	var pasto := _material_pixel(Color("3a7a5a"), 2.0, 0.12)
	caja(-4, 4, 0, 0.6, -80, -73, marmol)
	caja(-2.8, 2.8, 0.6, 2.4, -79, -74, marmol)
	estatua = Modelo.new("kratos")
	estatua.position = Vector3(0, 2.4, -76.5)
	estatua.rotation.y = PI
	estatua.scale = Vector3.ONE * 4.2
	add_child(estatua)
	estatua.poner_postura("firme", true)
	estatua.animar(0.1, 0, 1)
	estatua._cubrir(_color(Color("9a94aa")))
	lampara(Vector3(0, 5, -70), Color("ffd98a"), 13, 2.0)
	for x in [-19.0, 19.0]:                                 # canteros, fuentes y columnas
		for z in [-76.0, -60.0]:
			caja(x - 3, x + 3, 0, 0.7, z - 2.4, z + 2.4, marmol)
			_bloque(Vector3(x, 0.72, z), Vector3(5.4, 0.2, 4.2), pasto)
			for i in 6:
				_bloque(Vector3(x - 2 + i * 0.8, 1.0, z + sin(i * 2.0) * 1.4), Vector3(0.3, 0.6, 0.3), _color([Color("ff9ad0"), Color("ffe08a"), Color("9ad0ff")][i % 3]))
		caja(x - 1.6, x + 1.6, 0, 0.9, -69.6, -66.4, marmol)
		_bloque(Vector3(x, 0.92, -68), Vector3(2.6, 0.06, 2.6), _color(Color("6ad8ff"), true))
		lampara(Vector3(x, 2.4, -68), Color("6ad8ff"), 10, 1.6)
	for x in [-10.0, 10.0]:
		for z in [-78.0, -58.0]:
			caja(x - 0.6, x + 0.6, 0, 6, z - 0.6, z + 0.6, marmol)
			_bloque(Vector3(x, 6.4, z), Vector3(0.9, 0.9, 0.9), _color(Color("ffe0a0"), true))
	_bloque(Vector3(22, 0.03, -57), Vector3(2, 0.06, 2), _color(Color("0a0810")))
	_bloque(Vector3(22, 0.05, -58.2), Vector3(2.4, 0.12, 0.3), _color(Color("4a4458")))
