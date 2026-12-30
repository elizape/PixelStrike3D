class_name Infierno
extends Escenario
## Piezas de Abaddon que comparten los mapas de la Parte 3: rocas, huesos, estatuas y el volcán de fondo.

var roca: StandardMaterial3D
var ceniza: StandardMaterial3D
var hueso: StandardMaterial3D
var ladrillo: StandardMaterial3D


func _materiales() -> void:
	roca = _material_pixel(Color("5a3438"), 2.4, 0.14)
	ceniza = _material_pixel(Color("6e6468"), 2.6, 0.1)
	hueso = _material_pixel(Color("d8ccb0"), 1.8, 0.07)
	ladrillo = _material_pixel(Color("7a4a44"), 1.4, 0.12)


## Cielo, lunas y la Gran Boca a lo lejos. `boca`: hacia dónde queda el volcán.
func cielo_de_abaddon(centro := Vector3.ZERO, boca := Vector3(0, 0, -1), tam := 1.0, con_volcan := true) -> void:
	boveda([Color("e8683a"), Color("b8403a"), Color("862c3e"), Color("5a203c"), Color("361634"), Color("1c0e26")], centro, 400.0, 400.0)
	var costado := boca.cross(Vector3.UP)
	mirar(astro(centro - boca * 120 + costado * 300 + Vector3.UP * 170, 9, Color("ffd0a0"), 3.0, 0.2), centro)
	mirar(astro(centro + boca * 260 - costado * 210 + Vector3.UP * 210, 14, Color("c8a0c8"), 3.0, 0.2), centro)
	if con_volcan:
		mirar(_lejano(malla_volcan(), centro + boca * 330 * tam + Vector3.DOWN * 46), centro)
	var llano := _bloque(centro + Vector3.DOWN * 40, Vector3(790, 1, 790), _color(Color("451a2e"), true))
	llano.material_override.disable_fog = true
	llano.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


func mirar(m: MeshInstance3D, centro: Vector3) -> void:
	m.look_at(Vector3(centro.x, m.global_position.y, centro.z), Vector3.UP, true)


static var _volcan: ArrayMesh


static func malla_volcan() -> ArrayMesh:
	if not _volcan:
		var v := Voxel.new()
		for y in 34:
			var ancho := int(44.0 - y * 1.15 + sin(y * 0.9) * 1.5)
			if y > 30:
				ancho -= 2
			for x in range(-ancho, ancho + 1):
				if y > 29 and absi(x) < 5 + (y - 29):
					continue
				var rio := absf(x - sin(y * 0.35) * 5.0 - 3.0) < 1.2 or absf(x + 9 + sin(y * 0.5) * 3.0) < 0.8 and y < 22
				v.caja(Vector3i(x, y, 0), Vector3i(x, y, 0), Color("ff8a2a") if rio else Color("3a1626").lightened(0.05 * float((x + y) % 3 == 0)), true, 0.0)
		for x in range(-6, 7):
			v.caja(Vector3i(x, 29, 0), Vector3i(x, 30, 0), Color("ffd06a"), true)
		for i in 16:                                          # columna de humo
			v.elipsoide(Vector3(sin(i * 0.7) * 3.0 + i * 0.8, 36 + i * 3, 0), Vector3(5 + i * 0.8, 3.4, 0.6), Color("5a2638").lightened(0.02 * (i % 3)), true)
		_volcan = v.malla(3.4)
	return _volcan


## Aguja de piedra, más ancha abajo.
func aguja(p: Vector3, alto: float, ancho := 3.0, solida := true, material: Material = null) -> void:
	var m: Material = material if material else roca
	var n := 5
	for i in n:
		var k := 1.0 - float(i) / n * 0.78
		var b := _bloque(p + Vector3(sin(i * 2.3 + p.x) * 0.3 * ancho * 0.3, alto * (i + 0.5) / n, cos(i * 1.7 + p.z) * 0.1 * ancho), Vector3(ancho * k, alto / n + 0.1, ancho * k), m)
		b.rotation.y = i * 0.5 + p.x
	if solida:
		pared(p + Vector3.UP * alto * 0.3, Vector3(ancho * 0.9, alto * 0.6, ancho * 0.9))


## Costilla gigante: un arco de huesos entre dos puntos.
func costilla(de: Vector3, a: Vector3, alto: float, grosor := 1.2, solida := false) -> void:
	var antes := de
	for i in range(1, 11):
		var k := i / 10.0
		var p := de.lerp(a, k) + Vector3.UP * sin(k * PI) * alto
		var b := _bloque((p + antes) / 2.0, Vector3(grosor * (0.75 + 0.45 * sin(k * PI)), grosor, p.distance_to(antes) + grosor * 0.4), hueso)
		b.look_at((p + antes) / 2.0 + (p - antes), Vector3.UP if absf((p - antes).normalized().y) < 0.98 else Vector3.RIGHT)
		if solida and k < 0.35 or solida and k > 0.75:
			pared((p + antes) / 2.0, Vector3(grosor, p.distance_to(antes) + grosor, grosor))
		antes = p


static var _craneo: ArrayMesh


static func malla_craneo() -> ArrayMesh:
	if not _craneo:
		var h := Color("dccfb0")
		var v := Voxel.new().elipsoide(Vector3(0, 9, 1), Vector3(8, 8, 9), h).caja_redonda(Vector3i(-5, 0, -9), Vector3i(5, 6, 2), h)
		for lado in [-1, 1]:
			for i in 9:
				v.elipsoide(Vector3(lado * (7 + i), 13 + i * 0.9, 1 - i * 0.4), Vector3.ONE * (2.4 - i * 0.2), h.darkened(0.18))
			for c: Vector3i in v.celdas.keys():
				if Vector2(c.x - lado * 4, c.y - 8).length() < 2.6 and c.z < -2:
					v.celdas.erase(c)
		for c: Vector3i in v.celdas.keys():
			if c.y < 3 and c.z < -6 and c.x % 2 == 0 or absi(c.x) < 2 and c.y in [4, 5, 6] and c.z < -6:
				v.celdas.erase(c)
		v.elipsoide(Vector3(0, 8, 1), Vector3(5, 5, 5), Color("2a1418"))
		_craneo = v.malla(0.1)
	return _craneo


func craneo(p: Vector3, tam := 1.0, giro := 0.0, solido := false) -> MeshInstance3D:
	var m := MeshInstance3D.new()
	m.mesh = malla_craneo()
	m.position = p
	m.scale = Vector3.ONE * tam
	m.rotation.y = giro
	add_child(m)
	if solido:
		pared(p + Vector3.UP * 0.8 * tam, Vector3(1.6, 1.6, 1.8) * tam)
	return m


## Estatua de verdad: tiene siglos de polvo encima. Las Gárgolas vivas están limpias.
func estatua(p: Vector3, giro := 0.0, solida := true) -> void:
	var m := Modelo.new("gargola")
	m.position = p
	m.rotation.y = giro
	add_child(m)
	m.desarmar()
	m.poner_postura("rodilla")
	m.animar(0.1, 0, 1)
	var polvo := _color(Color("e0d8c8"))
	for d in [[Vector3(0, 1.72, 0), Vector3(0.6, 0.1, 0.6)], [Vector3(-0.42, 1.14, 0), Vector3(0.28, 0.1, 0.3)], [Vector3(0.42, 1.14, 0), Vector3(0.28, 0.1, 0.3)], [Vector3(0.75, 1.3, 0.25), Vector3(0.5, 0.08, 0.18)], [Vector3(-0.75, 1.3, 0.25), Vector3(0.5, 0.08, 0.18)]]:
		var b := _bloque(d[0], d[1], polvo)
		b.reparent(m, false)
	if solida:
		pared(p + Vector3.UP * 0.8, Vector3(0.9, 1.6, 0.9))


## Antorcha de hueso con llama verde o naranja.
func antorcha(p: Vector3, color := Color("ff8a3a"), alcance := 10.0) -> void:
	_bloque(p + Vector3.UP * 0.9, Vector3(0.16, 1.8, 0.16), hueso)
	_bloque(p + Vector3.UP * 1.9, Vector3(0.34, 0.4, 0.34), _color(color, true))
	_bloque(p + Vector3.UP * 2.15, Vector3(0.18, 0.3, 0.18), _color(color.lightened(0.5), true))
	lampara(p + Vector3.UP * 2.3, color, alcance, 1.8)


## Árbol quemado, sin hojas.
func arbol(p: Vector3, alto := 7.0, material: Material = null) -> void:
	var m: Material = material if material else _color(Color("2c2228"))
	_bloque(p + Vector3.UP * alto * 0.35, Vector3(0.55, alto * 0.7, 0.55), m)
	_bloque(p + Vector3(0.12, alto * 0.82, 0), Vector3(0.36, alto * 0.4, 0.36), m)
	for i in 4:
		var a := i * 1.7 + p.x
		var r := _bloque(p + Vector3(cos(a) * alto * 0.12, alto * (0.5 + i * 0.12), sin(a) * alto * 0.12), Vector3(0.2, 0.2, alto * 0.32), m)
		r.look_at(p + Vector3(cos(a) * alto, alto * (0.85 + i * 0.12), sin(a) * alto))
	pared(p + Vector3.UP * 1.5, Vector3(0.6, 3, 0.6))


## Casa de huesos: la fachada con ventanas, columnas de fémur en las esquinas y cuernos arriba.
func casa(x0: float, x1: float, z0: float, z1: float, y0: float, y1: float) -> void:
	caja(x0, x1, y0, y1, z0, z1, _edificios[absi(int(x0 * 3 + z0 * 7)) % 4])
	for x in [x0, x1]:
		for z in [z0, z1]:
			_bloque(Vector3(x, (y0 + y1) / 2.0, z), Vector3(0.9, y1 - y0 + 0.8, 0.9), hueso)
			_bloque(Vector3(x, y1 + 0.4, z), Vector3(1.5, 0.9, 1.5), hueso)
	_bloque(Vector3((x0 + x1) / 2, y1 + 0.2, (z0 + z1) / 2), Vector3(x1 - x0 + 0.6, 0.5, z1 - z0 + 0.6), hueso)
