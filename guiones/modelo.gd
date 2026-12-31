class_name Modelo
extends Node3D
## Personaje vóxel armado con piezas articuladas. Mira hacia -Z y tiene los pies en y = 0.
## Los colores salen de los sprites del juego 2D.

const CIVILES := ["civil_1", "civil_2", "civil_3"]
const CAPA := 2                          # la luz que solo alumbra a los personajes (ver jugador.gd)
const CUBO := 0.055                      # metros por cubito

## Posturas para las cinemáticas: hacia dónde va cada pieza, cuánto baja el cuerpo y cuánto se acuesta.
const POSTURAS := {
	firme = {brazo_d = Vector3(0.05, 0, 0.12), brazo_i = Vector3(0.05, 0, -0.12), baja = 0.0, acuesta = 0.0},
	sentado = {brazo_d = Vector3(0.75, -0.1, 0.15), brazo_i = Vector3(0.75, 0.1, -0.15), pierna_d = Vector3(1.25, -0.22, 0), pierna_i = Vector3(1.25, 0.22, 0),
		cabeza = Vector3(-0.12, 0, 0), baja = 0.0, acuesta = 0.0},
	reposera = {brazo_d = Vector3(0.45, 0, 0.2), brazo_i = Vector3(0.45, 0, -0.2), pierna_d = Vector3(1.2, -0.12, 0), pierna_i = Vector3(1.2, 0.12, 0),
		cabeza = Vector3(-0.22, 0, 0), baja = 0.0, acuesta = 0.38},
	rodilla = {brazo_d = Vector3(0.5, 0.3, 0), brazo_i = Vector3(0.15, 0, -0.15), pierna_d = Vector3(0.95, 0, 0), pierna_i = Vector3(-1.2, 0, 0),
		cabeza = Vector3(-0.15, 0, 0), baja = 0.3, acuesta = 0.0},
	colgado = {brazo_d = Vector3(2.85, 0, 0.12), brazo_i = Vector3(2.85, 0, -0.12), pierna_d = Vector3(0.12, 0, 0), pierna_i = Vector3(-0.1, 0, 0),
		cabeza = Vector3(0.1, 0, 0), baja = 0.0, acuesta = 0.0},
	caido = {brazo_d = Vector3(0.2, 0, 1.1), brazo_i = Vector3(-0.1, 0, -0.8), pierna_d = Vector3(0.1, 0, 0.2), pierna_i = Vector3(-0.05, 0, -0.15),
		cabeza = Vector3(0, 0.5, 0), baja = 0.72, acuesta = 1.5},
}

static var _mallas := {}                 # las mallas se arman una sola vez por personaje

var tipo := ""
var base := ""                           # el cuerpo que usa: las variantes comparten el de otro
var piezas := {}
var eje: Node3D                          # centro del cuerpo: gira al rodar
var fase := 0.0
var andar := 0.0                         # 0 = quieto, 1 = a toda velocidad
var retroceso := 0.0
var inclinacion := 0.0                   # hacia arriba o abajo, para apuntar
var postura := ""
var peso := 1.0                         # cuánto de la postura: baja a 0 para levantarse
var habla := false                      # mueve la cabeza y una mano
var sin_arma := false
var ovillo := 0.0                        # 1 = hecho una bola, en la vuelta carnero
var _rodando := false
var _t_habla := 0.0
var _brazos := []
var _destello := 0.0
var _blanco: StandardMaterial3D


func _init(que: String) -> void:
	tipo = que
	base = Bestiario.VARIANTES[que][0] if Bestiario.VARIANTES.has(que) else que
	if not _mallas.has(tipo):
		_mallas[tipo] = Abaddon.mallas(tipo) if Abaddon.CUERPOS.has(tipo) else armar(tipo) if base == tipo and tipo not in Bestiario.COSAS else Bestiario.mallas(tipo)
	eje = Node3D.new()
	add_child(eje)
	match _cuerpo():
		"humano":
			eje.position.y = 0.95
			_pieza("torso", eje, Vector3(0, 12, 0))
			_pieza("cabeza", piezas.torso, Vector3(0, 11, 0))
			_pieza("brazo_d", piezas.torso, Vector3(7, 9, 0), "brazo")
			_pieza("brazo_i", piezas.torso, Vector3(-7, 9, 0), "brazo")
			_pieza("arma", piezas.torso, Vector3(3, 5, -7))
			_pieza("pierna_d", eje, Vector3(3, 12, 0), "pierna")
			_pieza("pierna_i", eje, Vector3(-3, 12, 0), "pierna")
			if tipo in CIVILES:
				piezas.arma.visible = false
			else:
				piezas.brazo_d.rotation = Vector3(1.05, 0.35, 0)
				piezas.brazo_i.rotation = Vector3(1.25, -0.75, 0)
			if _mallas[tipo].has("gorra"):
				_pieza("gorra", piezas.cabeza, Vector3.ZERO)
			_brazos = [piezas.brazo_d.rotation, piezas.brazo_i.rotation]
			for p in [piezas.torso, piezas.pierna_d, piezas.pierna_i]:
				p.position.y -= eje.position.y
		"cosa":
			_pieza("torso", eje, Vector3.ZERO)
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


static func armar(cual: String) -> Dictionary:
	return _mallas_civil(CIVILES.find(cual)) if cual in CIVILES else load("res://guiones/modelo.gd").call("_mallas_" + cual)


## La malla del arma de la tienda: cada personaje ya trae la suya modelada.
static func malla_arma(arma: String) -> Mesh:
	var de: String = Ajustes.ARMAS[arma].modelo
	if not _mallas.has(de):
		_mallas[de] = armar(de)
	return _mallas[de].arma


## Cambia el arma en mano; "" = la propia del personaje.
func poner_arma(arma: String) -> void:
	if piezas.has("arma"):
		piezas.arma.mesh = malla_arma(arma) if Ajustes.ARMAS.has(arma) else _mallas[tipo].arma


func _cuerpo() -> String:
	return Abaddon.CUERPOS[tipo] if Abaddon.CUERPOS.has(tipo) else "cosa" if tipo in Bestiario.COSAS else base if base in ["crawler", "zyrak"] else "humano"


func _pieza(nombre: String, padre: Node3D, lugar: Vector3, malla := "") -> void:
	var m := MeshInstance3D.new()
	m.mesh = _mallas[tipo][malla if malla else nombre]
	m.position = lugar * CUBO
	m.layers = 1 | CAPA                      # todos reciben además la luz de relleno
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
	match _cuerpo():
		"humano":
			piezas.pierna_d.rotation.x = paso * 0.75
			piezas.pierna_i.rotation.x = -paso * 0.75
			piezas.torso.position.y = 12 * CUBO - eje.position.y + absf(cos(fase)) * 0.05 * andar + respira
			piezas.torso.rotation = Vector3(inclinacion * 0.75 - andar * 0.08, paso * 0.06, 0)
			piezas.cabeza.rotation.x = inclinacion * 0.25
			piezas.arma.position.z = (-7 + retroceso * 3.0) * CUBO
			piezas.brazo_d.position.z = retroceso * 2.0 * CUBO
			piezas.brazo_i.position.z = retroceso * 2.0 * CUBO
			if tipo in CIVILES or sin_arma and postura == "":
				piezas.brazo_d.rotation.x = -paso * 0.7
				piezas.brazo_i.rotation.x = paso * 0.7
		"cosa":
			piezas.torso.rotation.z = sin(fase * 0.4) * 0.08
			if tipo in ["asteroide", "resto"]:
				piezas.torso.rotation = Vector3(fase * 0.35, fase * 0.25, 0)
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
	if _brazos and (postura or habla):
		_posar(dt)
	if _rodando or ovillo > 0.0:
		_ovillarse(dt)
	if _destello > 0.0:
		_destello -= dt
		if _destello <= 0.0:
			_cubrir(null)


## Lo deja quieto y derecho en el acto, haya estado corriendo, apuntando o rodando.
func parar() -> void:
	if postura:
		return
	_rodando = false
	ovillo = 0.0
	andar = 0.0
	retroceso = 0.0
	inclinacion = 0.0
	eje.rotation = Vector3.ZERO
	if _brazos:
		poner_postura("")
	animar(0.0, 0.0, 1.0)


## La caja que ocupa el cuerpo tal como está puesto, desde el eje.
func _medir() -> AABB:
	var cuerpo := AABB()
	for cual in ["torso", "cabeza", "brazo_d", "brazo_i", "pierna_d", "pierna_i"]:
		var p: MeshInstance3D = piezas[cual]
		var t: Transform3D = p.transform if p.get_parent() == eje else piezas.torso.transform * p.transform
		var caja: AABB = Transform3D(eje.basis, Vector3.ZERO) * t * p.mesh.get_aabb()
		cuerpo = caja if cual == "torso" else cuerpo.merge(caja)
	return cuerpo


## Se sienta con el cuerpo apoyado a esa altura (la de arriba del asiento).
func sentar(altura: float, cual := "reposera") -> void:
	poner_postura(cual)
	animar(0.0, 0.0, 1.0)
	position.y = altura - (eje.position.y + _medir().position.y) * scale.y


## Vuelta carnero: `k` va de 0 a 1. Se llama en cada cuadro, antes de animar().
func rodar(k: float) -> void:
	_rodando = true
	k = clampf(k, 0.0, 1.0)
	eje.rotation.x = -TAU * lerpf(k, smoothstep(0.0, 1.0, k), 0.4)      # arranca despacio, mientras se agacha


## Mentón al pecho, rodillas recogidas y el arma abrazada. Lo más bajo del cuerpo siempre toca el piso.
func _ovillarse(dt: float) -> void:
	ovillo = move_toward(ovillo, 1.0 if _rodando else 0.0, dt * (14.0 if _rodando else 7.0))
	_rodando = false
	if not _brazos or postura:
		return
	var o := smoothstep(0.0, 1.0, ovillo)
	piezas.torso.position.y = 12 * CUBO - 0.95
	piezas.torso.rotation = piezas.torso.rotation.lerp(Vector3(-0.95, 0, 0), o)
	piezas.cabeza.rotation.x = lerpf(piezas.cabeza.rotation.x, -0.75, o)
	piezas.pierna_d.rotation.x = lerpf(piezas.pierna_d.rotation.x, 1.75, o)
	piezas.pierna_i.rotation.x = lerpf(piezas.pierna_i.rotation.x, 1.75, o)
	for i in 2:
		var brazo: Node3D = piezas[["brazo_d", "brazo_i"][i]]
		var suelto := Vector3(brazo.rotation.x if sin_arma or tipo in CIVILES else _brazos[i].x, _brazos[i].y, _brazos[i].z)
		brazo.rotation = suelto.lerp(Vector3(0.9, 0.3 - 0.6 * i, 0), o)
	piezas.arma.position.z = lerpf(piezas.arma.position.z, -3.0 * CUBO, o)
	piezas.arma.scale = Vector3.ONE * lerpf(1.0, 0.35, o)      # que no atraviese el piso
	var cuerpo := _medir()
	eje.position.y = lerpf(0.95, -cuerpo.position.y, minf(1.0, ovillo * 3.0))
	eje.position.z = -cuerpo.get_center().z * o             # gira sobre el centro de la bola


func poner_postura(cual: String, con_arma := false) -> void:
	if not _brazos:                          # las bestias no posan
		return
	postura = cual
	peso = 1.0
	ovillo = 0.0
	eje.position.z = 0.0
	piezas.arma.scale = Vector3.ONE
	piezas.arma.visible = (con_arma or cual == "") and tipo not in CIVILES and not sin_arma
	if cual == "":
		eje.position.y = 0.95
		eje.rotation.x = 0.0
		piezas.brazo_d.rotation = _brazos[0]
		piezas.brazo_i.rotation = _brazos[1]


## Guarda el arma y baja los brazos.
func desarmar(si := true) -> void:
	if not _brazos or si == sin_arma:
		return
	sin_arma = si
	if si:
		set_meta("brazos", _brazos)
		_brazos = [Vector3.ZERO, Vector3.ZERO]
	else:
		_brazos = get_meta("brazos")
	poner_postura("")


## Capa con capucha, para pasar por alguien del barrio.
func encapuchar(color := Color("6a5238")) -> void:
	if piezas.torso.has_node("capa"):
		return
	for cual in ["cabeza", "torso"]:
		var c: AABB = piezas[cual].mesh.get_aabb()
		var de := Vector3i((c.position / CUBO).floor()) - Vector3i.ONE
		var a := Vector3i((c.end / CUBO).ceil()) + Vector3i(0, 1, 1)
		if cual == "torso":
			de += Vector3i(-3, -11, 0)
			a += Vector3i(3, 0, 1)
		var v := Voxel.new().caja_redonda(de, a, color)
		for p: Vector3i in v.celdas.keys():                 # hueca, abierta adelante y con los bordes gastados
			var adentro := p.x > de.x + 1 and p.x < a.x - 1 and p.z < a.z - 1 and p.y < a.y - 1
			var frente: bool = p.z < de.z + 3 and p.x > de.x + 3 and p.x < a.x - 3 and p.y < a.y - (2 if cual == "cabeza" else 6)
			var ruedo: bool = cual == "torso" and p.y < de.y + (p.x * 7 + p.z * 3) % 3
			if adentro or frente or ruedo:
				v.celdas.erase(p)
			elif (p.x + p.z * 2) % 5 == 0:
				v.celdas[p] = color.darkened(0.2)
		var m := MeshInstance3D.new()
		m.name = "capa"
		m.mesh = v.malla(CUBO)
		m.layers = 1 | CAPA
		piezas[cual].add_child(m)


## El disfraz de Abaddon: un cráneo con cuernos encima de la cabeza.
func poner_craneo() -> void:
	if piezas.cabeza.has_node("capa"):
		return
	var m := MeshInstance3D.new()
	m.name = "capa"
	m.mesh = Infierno.malla_craneo()
	m.scale = Vector3.ONE * 0.57
	m.position = Vector3(0, -0.12, -0.02)
	m.layers = 1 | CAPA
	piezas.cabeza.add_child(m)


func quitar_capa() -> void:
	for cual in ["cabeza", "torso"]:
		for n in piezas[cual].get_children():
			if n.name.begins_with("capa"):
				n.queue_free()


func _posar(dt: float) -> void:
	_t_habla = _t_habla + dt if habla else 0.0
	if tipo not in CIVILES:
		piezas.brazo_d.rotation = _brazos[0]
		piezas.brazo_i.rotation = _brazos[1]
	if postura:
		var p: Dictionary = POSTURAS[postura]
		for cual: String in p:
			if piezas.has(cual):
				piezas[cual].rotation = piezas[cual].rotation.lerp(p[cual], peso)
		eje.position.y = 0.95 - p.baja * peso
		eje.rotation.x = p.acuesta * peso
	if habla:
		piezas.cabeza.rotation.x += sin(_t_habla * 7.0) * 0.05
		piezas.cabeza.rotation.y = sin(_t_habla * 2.3) * 0.12
		if postura in ["firme", "sentado", "reposera"] or tipo in CIVILES:
			piezas.brazo_d.rotation.x += (0.6 + sin(_t_habla * 4.0) * 0.25) * minf(1.0, _t_habla * 3.0)
	else:
		piezas.cabeza.rotation.y = 0.0


## Se pinta de blanco un instante al recibir un golpe.
func destello(segundos := 0.08) -> void:
	if not _blanco:
		_blanco = StandardMaterial3D.new()
		_blanco.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		_blanco.albedo_color = Color.WHITE
	_destello = segundos
	_cubrir(_blanco)


## Lo vuelve una proyección de luz, de un solo color y con renglones que bajan.
func holograma(color: Color) -> void:
	var codigo := Shader.new()
	codigo.code = """shader_type spatial;
render_mode unshaded, depth_draw_always, shadows_disabled, fog_disabled;
uniform vec4 tono : source_color;
varying float alto;
void vertex() { alto = (MODEL_MATRIX * vec4(VERTEX, 1.0)).y; }
void fragment() {
	float claro = dot(COLOR.rgb, vec3(0.3, 0.6, 0.1));
	float renglon = step(0.35, fract(alto * 4.0 + TIME * 0.7));
	ALBEDO = tono.rgb * (0.12 + claro * 1.3) * (0.7 + 0.3 * renglon);
	ALPHA = 0.8;
}"""
	var m := ShaderMaterial.new()
	m.shader = codigo
	m.set_shader_parameter("tono", color)
	_cubrir(m)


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


# --- gente ------------------------------------------------------------------
static func _cabeza(piel: Color, pelo: Color, ojos := Color("2a1a18")) -> Voxel:
	var c := Voxel.new().caja_redonda(_v(-5, 0, -5), _v(5, 11, 5), piel, 0.03)
	c.caja_redonda(_v(-6, 7, -4), _v(6, 12, 6), pelo).caja(_v(-5, 9, -6), _v(5, 11, -5), pelo)
	c.caja(_v(-6, 3, 1), _v(6, 8, 5), pelo)
	for lado in [-1, 1]:
		c.pintar(_v(lado * 3 - 1, 4, -5), _v(lado * 3, 6, -5), ojos)
		c.pintar(_v(lado * 3 - 1, 7, -5), _v(lado * 3 + 1, 7, -5), pelo)
	c.pintar(_v(-1, 2, -5), _v(1, 2, -5), piel.darkened(0.3))
	return c


static func _torso(tela: Color, detalle: Color, cinto: Color, ancho := 4) -> Voxel:
	var t := Voxel.new().caja_redonda(_v(-ancho, 0, -3), _v(ancho, 11, 3), tela)
	t.caja(_v(-ancho, 0, -3), _v(ancho, 1, 3), cinto).caja(_v(-ancho + 1, 4, -4), _v(ancho - 1, 9, -4), detalle)
	return t


static func _mallas_jade() -> Dictionary:
	var gris := Color("7c858f")
	var oscuro := Color("3c434c")
	var pelo := Color("8a5226")
	var cabeza := _cabeza(Color("f2bd94"), pelo, Color("2f6b3a"))
	cabeza.elipsoide(Vector3(0, 9, 9), Vector3(2.6, 3, 3.4), pelo).elipsoide(Vector3(0, 4, 11), Vector3(2, 5, 2.2), pelo)
	cabeza.caja(_v(-2, 9, 7), _v(2, 10, 7), Color("6adf8a"), true)
	var torso := _torso(gris, oscuro, Color("23282e"))
	torso.caja(_v(-3, 3, 4), _v(3, 8, 5), oscuro).caja(_v(2, 7, -5), _v(3, 8, -5), Color("6adf8a"), true)
	var arma := Voxel.new().caja(_v(-1, 0, -5), _v(1, 2, 2), oscuro).caja(_v(0, 1, -8), _v(0, 2, -6), Color("8cff96"), true)
	arma.caja(_v(-1, -3, 0), _v(1, -1, 2), Color("23282e"))
	return _humanoide(torso, cabeza, gris, oscuro, Color("23282e"), Color("f2bd94"), arma)


static func _mallas_bellum() -> Dictionary:
	var bordo := Color("8c2f3c")
	var acero := Color("a9adb8")
	var oscuro := Color("35181f")
	var piel := Color("8a5a3c")
	var pelo := Color("2a1c1a")
	var cabeza := Voxel.new().caja_redonda(_v(-5, 0, -5), _v(5, 11, 5), piel, 0.03)
	cabeza.caja_redonda(_v(-5, 10, -5), _v(5, 13, 5), pelo).caja(_v(-5, 8, 2), _v(5, 11, 5), pelo)      # pelo corto
	for lado in [-1, 1]:
		cabeza.pintar(_v(lado * 3 - 1, 5, -5), _v(lado * 3, 7, -5), Color("1a1210"))
		cabeza.pintar(_v(lado * 3 - 1, 8, -5), _v(lado * 3 + 1, 8, -5), pelo)
	cabeza.pintar(_v(-1, 2, -5), _v(1, 2, -5), piel.darkened(0.4))
	cabeza.caja(_v(-6, 9, -6), _v(6, 9, 5), Color("ffcf4a"))                                             # vincha de cadete
	var torso := _torso(bordo, acero, oscuro, 5)
	torso.caja_redonda(_v(-9, 7, -3), _v(-5, 12, 3), acero).caja_redonda(_v(5, 7, -3), _v(9, 12, 3), acero)
	torso.caja(_v(-1, 5, -5), _v(1, 7, -5), Color("ffcf4a"), true).caja(_v(-4, 2, 4), _v(4, 10, 6), oscuro)
	var arma := Voxel.new().caja(_v(-2, 0, -12), _v(2, 3, 2), Color("4c4650")).caja(_v(-1, 1, -13), _v(1, 2, -13), Color("ff8a3c"), true)
	arma.caja(_v(-2, -1, -8), _v(2, -1, -4), Color("8a5a2c")).caja(_v(-1, -2, 3), _v(1, 2, 9), Color("8a5a2c"))
	return _humanoide(torso, cabeza, bordo, acero, oscuro, piel, arma)


static func _mallas_ferox() -> Dictionary:
	var naranja := Color("e0862a")
	var negro := Color("26232b")
	var pelo := Color("28c7b0")
	var piel := Color("e8b48c")
	var cabeza := _cabeza(piel, pelo, Color("20302e"))
	for i in 5:                                                                 # cresta despeinada
		cabeza.caja(_v(-1, 12, -5 + i * 2), _v(1, 14 + [1, 3, 2, 3, 1][i], -4 + i * 2), pelo)
	var torso := _torso(naranja, negro, negro)
	torso.caja_redonda(_v(-5, 9, -4), _v(5, 12, 4), Color("f2efe6"))            # bufanda
	torso.caja(_v(2, 2, 4), _v(4, 10, 5), Color("f2efe6"))
	var arma := Voxel.new().caja(_v(-1, 0, -4), _v(1, 1, 4), negro)
	for x in range(-5, 6):
		for z in range(-5, 6):
			if x * x + z * z <= 27:
				arma.caja(_v(x, 2, z - 8), _v(x, 2, z - 8), Color("50ffe0") if x * x + z * z > 14 else negro, x * x + z * z > 14)
	return _humanoide(torso, cabeza, naranja, negro, negro, piel, arma)


static func _mallas_civil(cual: int) -> Dictionary:
	var ropa: Color = [Color("4f7d5a"), Color("7a5a94"), Color("a8763a")][cual]
	var piel: Color = [Color("f0b890"), Color("9a6a48"), Color("d9a07a")][cual]
	var pelo: Color = [Color("c8c4bc"), Color("1e1a1c"), Color("5a3420")][cual]
	return _humanoide(_torso(ropa, ropa.lightened(0.15), Color("2e2a28")), _cabeza(piel, pelo), ropa, ropa.darkened(0.2),
		Color("2e2a28"), piel, _arma_byte())


## El General Vorr: un Raptor con capa, charreteras y gorra.
static func _mallas_vorr() -> Dictionary:
	var m := _mallas_raptor()
	var oro := Color("e8b838")
	var rojo := Color("7c1424")
	var torso := _torso(Color("272b44"), Color("3d445f"), oro)
	torso.caja_redonda(_v(-9, 8, -3), _v(-4, 12, 3), oro).caja_redonda(_v(4, 8, -3), _v(9, 12, 3), oro)
	torso.caja(_v(-6, -9, 4), _v(6, 11, 5), rojo).caja(_v(-3, 6, -5), _v(-1, 8, -5), oro).caja(_v(0, 6, -5), _v(1, 8, -5), Color("ff4a4a"), true)
	m.torso = torso.malla(CUBO)
	var gorra := Voxel.new().caja_redonda(_v(-8, 17, -7), _v(8, 21, 8), rojo).caja(_v(-7, 16, -11), _v(7, 17, -6), Color("15172a"))
	gorra.caja(_v(-1, 18, -8), _v(1, 20, -8), oro)
	m.gorra = gorra.malla(CUBO)
	return m


## Kratos: calvo, barba, tatuaje rojo y la espada en llamas del sprite 2D.
static func _mallas_kratos() -> Dictionary:
	var piel := Color("d6a878")
	var rojo := Color("b3221a")
	var cuero := Color("4a3216")
	var negro := Color("2c1c10")
	var torso := Voxel.new().caja_redonda(_v(-6, 0, -4), _v(6, 12, 4), piel)
	torso.caja(_v(-5, 6, -5), _v(-1, 10, -5), piel).caja(_v(1, 6, -5), _v(5, 10, -5), piel)              # pecho
	torso.caja_redonda(_v(-9, 8, -3), _v(-5, 13, 3), piel).caja_redonda(_v(5, 8, -3), _v(9, 13, 3), piel)
	torso.caja(_v(-6, 0, -4), _v(6, 2, 4), cuero).caja(_v(-1, 0, -5), _v(1, 2, -5), Color("e8b838"))
	torso.pintar(_v(2, 2, -5), _v(4, 13, -4), rojo).pintar(_v(2, 3, 4), _v(4, 13, 4), rojo).pintar(_v(5, 11, -3), _v(9, 13, 3), rojo)
	for i in 5:                                                                 # faldón
		torso.caja(_v(-6 + i * 3, -7 + absi(i - 2), -5), _v(-5 + i * 3, 0, -4), rojo if i % 2 == 0 else cuero)
		torso.caja(_v(-6 + i * 3, -7 + absi(i - 2), 4), _v(-5 + i * 3, 0, 5), rojo if i % 2 == 0 else cuero)
	var cabeza := Voxel.new().caja_redonda(_v(-5, 0, -5), _v(5, 12, 5), piel, 0.04).caja(_v(-3, 13, -3), _v(3, 13, 3), piel)
	cabeza.caja(_v(-5, -1, -6), _v(5, 2, -3), negro).caja(_v(-3, -4, -7), _v(3, -1, -4), negro)          # barba
	cabeza.pintar(_v(-5, 0, -4), _v(-5, 5, 1), negro).pintar(_v(5, 0, -4), _v(5, 5, 1), negro)
	cabeza.caja(_v(-3, 3, -6), _v(3, 3, -6), negro).pintar(_v(-1, 2, -6), _v(1, 2, -6), Color("8a4a38"))
	cabeza.caja(_v(-1, 4, -6), _v(1, 5, -6), piel)
	for lado in [-1, 1]:
		cabeza.pintar(_v(lado * 3 - 1, 6, -5), _v(lado * 3, 6, -5), Color("ffb02e"), true)
		cabeza.caja(_v(lado * 3 - 1, 8, -6), _v(lado * 3 + 1, 8, -6), negro)
	cabeza.pintar(_v(2, 9, -6), _v(4, 13, 5), rojo).pintar(_v(3, 3, -5), _v(3, 5, -5), rojo)              # tatuaje
	var arma := Voxel.new().caja(_v(-1, -1, -3), _v(0, 1, 4), cuero).caja(_v(-3, 0, -5), _v(2, 1, -4), Color("8a6a2c"))
	for i in 18:
		var ancho := 2 if i < 13 else 1
		arma.caja(_v(-ancho, 0, -6 - i), _v(ancho - 1, 1, -6 - i), Color("6a4a30") if i % 4 else Color("ff7a1a"), i % 4 == 0)
		arma.caja(_v(-1, 2, -6 - i), _v(0, 2 + (i * 7) % 4, -6 - i), Color("ff8a1a") if i % 2 else Color("ffc23a"), true)
	var m := _humanoide(torso, cabeza, piel, cuero, negro, piel, arma)
	var brazo := Voxel.new().caja_redonda(_v(-2, -10, -3), _v(2, 2, 2), piel).caja(_v(-3, -9, -3), _v(2, -5, 2), cuero)
	brazo.caja(_v(-1, -13, -1), _v(1, -10, 1), piel)
	m.brazo = brazo.malla(CUBO)
	return m
