class_name Modelo
extends Node3D
## Personaje vóxel armado con piezas articuladas. Mira hacia -Z y tiene los pies en y = 0.
## Los colores salen de los sprites del juego 2D.

const CAPA := 2                          # la luz que solo alumbra a las tropas (ver jugador.gd)
const CUBO := 0.055                      # metros por cubito

static var _mallas := {}                 # las mallas se arman una sola vez por personaje

var tipo := ""
var piezas := {}
var eje: Node3D                          # centro del cuerpo: gira al rodar
var fase := 0.0
var andar := 0.0                         # 0 = quieto, 1 = a toda velocidad
var retroceso := 0.0
var inclinacion := 0.0                   # hacia arriba o abajo, para apuntar
var _destello := 0.0
var _blanco: StandardMaterial3D


func _init(que: String) -> void:
	tipo = que
	if not _mallas.has(tipo):
		_mallas[tipo] = call("_mallas_" + tipo)
	eje = Node3D.new()
	add_child(eje)
	match tipo:
		"byte", "raptor":
			eje.position.y = 0.95
			_pieza("torso", eje, Vector3(0, 12, 0))
			_pieza("cabeza", piezas.torso, Vector3(0, 11, 0))
			_pieza("brazo_d", piezas.torso, Vector3(7, 9, 0), "brazo")
			_pieza("brazo_i", piezas.torso, Vector3(-7, 9, 0), "brazo")
			_pieza("arma", piezas.torso, Vector3(3, 5, -7))
			_pieza("pierna_d", eje, Vector3(3, 12, 0), "pierna")
			_pieza("pierna_i", eje, Vector3(-3, 12, 0), "pierna")
			piezas.brazo_d.rotation = Vector3(1.05, 0.35, 0)
			piezas.brazo_i.rotation = Vector3(1.25, -0.75, 0)
			for p in [piezas.torso, piezas.pierna_d, piezas.pierna_i]:
				p.position.y -= eje.position.y
		"crawler":
			_pieza("torso", eje, Vector3(0, 15, 2))
			_pieza("cabeza", piezas.torso, Vector3(0, 14, -7))
			_pieza("brazo_d", piezas.torso, Vector3(6, 7, -7), "brazo")
			_pieza("brazo_i", piezas.torso, Vector3(-6, 7, -7), "brazo")
			_pieza("cola", piezas.torso, Vector3(0, 0, 8))
			_pieza("cola2", piezas.cola, Vector3(0, -3, 10))
			_pieza("pierna_d", eje, Vector3(5, 15, 3), "pierna")
			_pieza("pierna_i", eje, Vector3(-5, 15, 3), "pierna")
		"zyrak":
			_pieza("torso", eje, Vector3(0, 13, 0))
			_pieza("cabeza", piezas.torso, Vector3(0, 2, -11))
			_pieza("cola", piezas.torso, Vector3(0, 1, 11))
			_pieza("cola2", piezas.cola, Vector3(0, 2, 10))
			_pieza("pata_dd", eje, Vector3(5, 13, -8), "pata")
			_pieza("pata_di", eje, Vector3(-5, 13, -8), "pata")
			_pieza("pata_td", eje, Vector3(5, 13, 8), "pata")
			_pieza("pata_ti", eje, Vector3(-5, 13, 8), "pata")


func _pieza(nombre: String, padre: Node3D, lugar: Vector3, malla := "") -> void:
	var m := MeshInstance3D.new()
	m.mesh = _mallas[tipo][malla if malla else nombre]
	m.position = lugar * CUBO
	m.layers = 1 if tipo == "byte" else 1 | CAPA      # las tropas reciben además la luz de relleno
	padre.add_child(m)
	piezas[nombre] = m


# ============================================================================
# Animación
# ============================================================================
func animar(dt: float, velocidad: float, maxima: float) -> void:
	andar = move_toward(andar, clampf(velocidad / maxima, 0.0, 1.0), dt * 8.0)
	fase += dt * (3.0 + velocidad * 1.75)
	retroceso = move_toward(retroceso, 0.0, dt * 6.0)
	var paso := sin(fase) * andar
	var respira := sin(fase * 0.7) * 0.012 * (1.0 - andar)
	match tipo:
		"byte", "raptor":
			piezas.pierna_d.rotation.x = paso * 0.75
			piezas.pierna_i.rotation.x = -paso * 0.75
			piezas.torso.position.y = 12 * CUBO - eje.position.y + absf(cos(fase)) * 0.05 * andar + respira
			piezas.torso.rotation = Vector3(inclinacion * 0.75 - andar * 0.08, paso * 0.06, 0)
			piezas.cabeza.rotation.x = inclinacion * 0.25
			piezas.arma.position.z = (-7 + retroceso * 3.0) * CUBO
			piezas.brazo_d.position.z = retroceso * 2.0 * CUBO
			piezas.brazo_i.position.z = retroceso * 2.0 * CUBO
		"crawler":
			piezas.pierna_d.rotation.x = paso * 0.6
			piezas.pierna_i.rotation.x = -paso * 0.6
			piezas.torso.rotation = Vector3(-retroceso * 0.35, 0, paso * 0.06)
			piezas.torso.position.y = 15 * CUBO + absf(cos(fase)) * 0.06 * andar + respira
			piezas.cabeza.rotation.x = sin(fase * 0.5) * 0.08 + retroceso * 0.5
			piezas.brazo_d.rotation.x = 0.5 + sin(fase) * 0.2
			piezas.brazo_i.rotation.x = 0.5 - sin(fase) * 0.2
			piezas.cola.rotation.y = sin(fase * 0.6) * 0.25
			piezas.cola2.rotation.y = sin(fase * 0.6 - 0.8) * 0.35
		"zyrak":
			piezas.pata_dd.rotation.x = sin(fase) * andar * 0.95
			piezas.pata_di.rotation.x = sin(fase + 0.6) * andar * 0.95
			piezas.pata_td.rotation.x = sin(fase + PI) * andar * 0.95
			piezas.pata_ti.rotation.x = sin(fase + PI + 0.6) * andar * 0.95
			piezas.torso.position.y = (13 + sin(fase * 2.0) * andar * 1.2) * CUBO + respira
			piezas.torso.rotation.x = cos(fase) * andar * 0.1
			piezas.cabeza.rotation.x = -cos(fase) * andar * 0.12
			piezas.cola.rotation.y = sin(fase * 0.5) * 0.3
			piezas.cola2.rotation.y = sin(fase * 0.5 - 0.8) * 0.4
	if _destello > 0.0:
		_destello -= dt
		if _destello <= 0.0:
			_cubrir(null)


## Se pinta de blanco un instante al recibir un golpe.
func destello(segundos := 0.08) -> void:
	if not _blanco:
		_blanco = StandardMaterial3D.new()
		_blanco.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		_blanco.albedo_color = Color.WHITE
	_destello = segundos
	_cubrir(_blanco)


func _cubrir(material: Material) -> void:
	for p in piezas.values():
		p.material_override = material


# ============================================================================
# Dibujo de cada personaje, pieza por pieza (el origen de cada una es su articulación)
# ============================================================================
static func _v(x: int, y: int, z: int) -> Vector3i:
	return Vector3i(x, y, z)


static func _mallas_byte() -> Dictionary:
	var azul := Color("3f6288")
	var medio := Color("2f4b6e")
	var oscuro := Color("1b2a42")
	var claro := Color("5d86ad")
	var piel := Color("f0b890")
	var pelo := Color("7a4a26")
	var torso := Voxel.new().caja_redonda(_v(-5, 0, -3), _v(5, 11, 3), azul)
	torso.caja(_v(-5, 0, -3), _v(5, 1, 3), oscuro)                              # cinturón
	torso.caja(_v(-1, 0, -4), _v(1, 1, -4), Color("8a93a3"))
	torso.caja(_v(-4, 3, -4), _v(4, 9, -4), medio)                              # chaleco
	torso.caja(_v(-4, 3, -5), _v(-2, 5, -5), claro).caja(_v(2, 3, -5), _v(4, 5, -5), claro)
	torso.caja(_v(-4, 2, 4), _v(4, 9, 6), oscuro)                               # mochila
	torso.caja(_v(-3, 7, 7), _v(3, 8, 7), Color("28cdcd"), true)                # luz de la mochila
	torso.caja(_v(-7, 9, -2), _v(-5, 11, 2), claro).caja(_v(5, 9, -2), _v(7, 11, 2), claro)
	var cabeza := Voxel.new().caja_redonda(_v(-6, 0, -6), _v(6, 12, 6), azul)
	cabeza.caja_redonda(_v(-7, 2, -2), _v(7, 7, 2), medio)                      # orejeras
	cabeza.caja(_v(-6, 8, -7), _v(6, 9, -5), oscuro)                            # visera
	cabeza.caja(_v(-4, 2, -6), _v(4, 7, -6), piel, false, 0.03)
	cabeza.caja(_v(-4, 7, -6), _v(4, 7, -6), pelo)
	cabeza.pintar(_v(-3, 4, -6), _v(-2, 5, -6), Color("2a1a18")).pintar(_v(2, 4, -6), _v(3, 5, -6), Color("2a1a18"))
	cabeza.pintar(_v(-1, 2, -6), _v(1, 2, -6), Color("c98a66"))
	cabeza.caja(_v(-2, 13, -4), _v(2, 13, 4), claro)
	cabeza.pintar(_v(-6, 1, -5), _v(6, 1, 6), oscuro)
	return _humanoide(torso, cabeza, azul, medio, oscuro, oscuro, _arma_byte())


static func _arma_byte() -> Voxel:
	var gris := Color("4a5058")
	var arma := Voxel.new().caja(_v(-1, 0, -5), _v(1, 2, 5), gris)
	arma.caja(_v(0, 1, -13), _v(0, 2, -6), Color("2b2f36"))
	arma.caja(_v(-1, -3, -2), _v(1, -1, 0), Color("2b2f36")).caja(_v(0, -3, 3), _v(0, -1, 4), Color("2b2f36"))
	arma.caja(_v(0, 3, -3), _v(0, 3, 1), Color("747c88")).caja(_v(-1, 0, 6), _v(1, 1, 9), Color("2b2f36"))
	return arma


static func _mallas_raptor() -> Dictionary:
	var rosa := Color("d64aa6")
	var claro := Color("ee74c6")
	var sombra := Color("8e2174")
	var traje := Color("272b44")
	var oscuro := Color("15172a")
	var gris := Color("3d445f")
	var torso := Voxel.new().caja_redonda(_v(-4, 0, -3), _v(4, 11, 3), traje)
	torso.caja(_v(-4, 0, -3), _v(4, 1, 3), oscuro)
	torso.caja(_v(-3, 4, -4), _v(3, 9, -4), gris).caja(_v(-1, 6, -4), _v(1, 7, -4), Color("00e8f0"), true)
	torso.caja(_v(-6, 8, -2), _v(-4, 11, 2), gris).caja(_v(4, 8, -2), _v(6, 11, 2), gris)
	var cabeza := Voxel.new().elipsoide(Vector3(0, 10, 1), Vector3(7.6, 8.2, 8.0), rosa)
	cabeza.elipsoide(Vector3(0, 3, -2), Vector3(4.6, 4.6, 4.6), rosa)            # mandíbula angosta
	for p: Vector3i in cabeza.celdas.keys():
		if p.y >= 15:
			cabeza.pintar(p, p, claro)
		elif p.y <= 2 or p.z >= 7:
			cabeza.pintar(p, p, sombra)
	for lado in [-1, 1]:                                                        # ojos negros, grandes y caídos
		for x in range(1, 7):
			for y in range(5, 12):
				if Vector2((x - 3.6) / 2.7, (y - 8.0 - (x - 3.6) * 0.5) / 2.9).length() <= 1.0:
					for z in range(-9, -1):
						var p := _v(x * lado, y, z)
						if cabeza.celdas.has(p):
							cabeza.pintar(p, p, Color("0a0312"))
							break
	var cian := Color("00f0f0")
	var arma := Voxel.new().caja_redonda(_v(-2, -1, -5), _v(2, 4, 7), traje)
	arma.caja(_v(-3, 1, -2), _v(3, 2, 1), cian, true).caja(_v(-1, 0, -8), _v(1, 3, -6), gris)
	arma.caja(_v(-1, 0, -13), _v(1, 2, -9), cian, true).caja(_v(0, 1, -15), _v(0, 1, -14), Color("b0ffff"), true)
	return _humanoide(torso, cabeza, traje, gris, oscuro, rosa, arma)


static func _humanoide(torso: Voxel, cabeza: Voxel, tela: Color, detalle: Color, bota: Color, mano: Color, arma: Voxel) -> Dictionary:
	var brazo := Voxel.new().caja_redonda(_v(-2, -10, -2), _v(2, 1, 2), tela)
	brazo.caja(_v(-2, -6, -2), _v(2, -5, 2), detalle).caja(_v(-1, -12, -1), _v(1, -10, 1), mano)
	var pierna := Voxel.new().caja_redonda(_v(-2, -11, -2), _v(2, 0, 2), tela)
	pierna.caja(_v(-2, -6, -3), _v(2, -4, -3), detalle)
	pierna.caja(_v(-2, -12, -4), _v(2, -10, 2), bota)
	return {torso = torso.malla(CUBO), cabeza = cabeza.malla(CUBO), brazo = brazo.malla(CUBO),
		pierna = pierna.malla(CUBO), arma = arma.malla(CUBO)}


static func _mallas_crawler() -> Dictionary:
	var verde := Color("1f6636")
	var claro := Color("348a4a")
	var oscuro := Color("0f3a20")
	var marron := Color("45202a")
	var torso := Voxel.new().elipsoide(Vector3(0, 1, 2), Vector3(6.5, 7, 8), verde)
	torso.elipsoide(Vector3(0, 8, -3), Vector3(7, 7.5, 7), verde).elipsoide(Vector3(0, 12, -6), Vector3(5, 5, 5), verde)
	for p: Vector3i in torso.celdas.keys():
		if p.z < -6 and p.y < 9:
			torso.pintar(p, p, oscuro)
		elif (p.y + p.z) % 5 == 0 and absi(p.x) > 2:
			torso.pintar(p, p, claro)                                           # rayas de la piel
	for i in 6:                                                                 # cresta del lomo
		torso.caja(_v(0, 16 - i * 2, 0 + i * 2), _v(0, 18 - i * 2, 1 + i * 2), claro)
	var cabeza := Voxel.new().elipsoide(Vector3(0, 1, -4), Vector3(5.4, 5, 7.5), verde)
	cabeza.elipsoide(Vector3(0, -3, -6), Vector3(4, 2.4, 6), oscuro)
	cabeza.caja(_v(-3, 5, -2), _v(3, 6, 1), claro)
	for lado in [-1, 1]:
		cabeza.caja_redonda(_v(lado * 5 - 1, 0, -8), _v(lado * 5 + 1, 4, -4), oscuro)
		cabeza.caja(_v(lado * 6, 1, -7), _v(lado * 6, 3, -5), Color("9cff6a"), true)
		cabeza.caja(_v(lado * 4, 1, -9), _v(lado * 5, 3, -9), Color("9cff6a"), true)
		for i in 3:
			cabeza.caja(_v(lado * 3, -2, -10 + i * 2), _v(lado * 3, -1, -10 + i * 2), Color("e8e2c8"))
	var brazo := Voxel.new().caja_redonda(_v(-2, -8, -2), _v(1, 1, 1), marron)
	brazo.caja(_v(-1, -10, -5), _v(0, -8, 0), marron).caja(_v(-1, -10, -6), _v(0, -10, -6), Color("e8e2c8"))
	var pierna := Voxel.new().elipsoide(Vector3(0, -3, 0), Vector3(3.6, 6, 4.6), verde)
	pierna.caja_redonda(_v(-2, -13, 0), _v(2, -6, 4), marron).caja(_v(-2, -15, -4), _v(2, -13, 3), oscuro)
	pierna.caja(_v(-2, -15, -6), _v(-2, -15, -5), Color("e8e2c8")).caja(_v(0, -15, -6), _v(0, -15, -5), Color("e8e2c8"))
	pierna.caja(_v(2, -15, -6), _v(2, -15, -5), Color("e8e2c8"))
	var cola := Voxel.new().elipsoide(Vector3(0, -1, 5), Vector3(4, 4, 7.5), verde).caja(_v(0, 3, 1), _v(0, 4, 6), claro)
	var cola2 := Voxel.new().elipsoide(Vector3(0, -2, 6), Vector3(2.4, 2.4, 8), oscuro)
	return {torso = torso.malla(CUBO), cabeza = cabeza.malla(CUBO), brazo = brazo.malla(CUBO),
		pierna = pierna.malla(CUBO), cola = cola.malla(CUBO), cola2 = cola2.malla(CUBO)}


static func _mallas_zyrak() -> Dictionary:
	var negro := Color("23263a")
	var gris := Color("565c78")
	var hueso := Color("9aa6bc")
	var azul := Color("0a78f0")
	var cian := Color("20c8ff")
	var torso := Voxel.new().elipsoide(Vector3(0, 1, -5), Vector3(5, 5.4, 7.5), negro)
	torso.elipsoide(Vector3(0, 1, 5), Vector3(4.2, 4.4, 8), negro)
	for p: Vector3i in torso.celdas.keys():
		if absi(p.x) >= 3 and posmod(p.z, 4) == 0 and p.y > -3 and p.y < 5:
			torso.pintar(p, p, hueso if p.z < 3 else gris)                      # costillas
		elif absi(p.x) >= 3 and posmod(p.z, 8) == 2 and p.y == 0:
			torso.pintar(p, p, cian, true)
	for i in 5:                                                                 # púas del lomo
		var z := -10 + i * 5
		var alto := [5, 7, 7, 6, 4][i] as int
		for h in alto:
			torso.caja(_v(0, 5 + h, z + h / 2), _v(0, 5 + h, z + 2 + h / 3), azul if h < alto - 2 else cian, true)
	var cabeza := Voxel.new().elipsoide(Vector3(0, 1, -3), Vector3(4, 4, 5.4), negro)
	cabeza.caja_redonda(_v(-3, -1, -12), _v(3, 2, -5), negro).caja(_v(-2, -5, -11), _v(2, -4, -3), gris)
	for i in 4:
		for lado in [-3, 3]:
			cabeza.caja(_v(lado, -3, -12 + i * 2), _v(lado, -2, -12 + i * 2), Color("f0f4ff"))
	for lado in [-1, 1]:
		cabeza.caja(_v(lado * 3, 2, -8), _v(lado * 4, 3, -5), Color("50ffff"), true)
		for i in 9:                                                             # antenas
			cabeza.caja(_v(lado * (2 + i / 3), 4 + i, i / 2), _v(lado * (2 + i / 3), 4 + i, i / 2 + 1), negro if i < 7 else cian, i >= 7)
	var pata := Voxel.new().elipsoide(Vector3(0, -2, 0), Vector3(2.6, 4.6, 3.4), negro)
	pata.caja(_v(-1, -11, 0), _v(1, -5, 2), negro).caja(_v(-1, -8, -1), _v(1, -7, -1), gris)
	pata.caja(_v(-2, -13, -3), _v(2, -12, 2), negro)
	for x in [-2, 0, 2]:
		pata.caja(_v(x, -13, -5), _v(x, -12, -4), cian, true)
	var cola := Voxel.new().elipsoide(Vector3(0, 1, 5), Vector3(1.9, 1.9, 6.5), negro)
	var cola2 := Voxel.new().elipsoide(Vector3(0, 1, 4), Vector3(1.6, 1.6, 6), negro).caja(_v(0, 0, 8), _v(0, 3, 13), azul, true)
	return {torso = torso.malla(CUBO), cabeza = cabeza.malla(CUBO), pata = pata.malla(CUBO),
		cola = cola.malla(CUBO), cola2 = cola2.malla(CUBO)}
