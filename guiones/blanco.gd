class_name Blanco
extends StaticBody3D
## Cosas del mapa que se rompen a tiros: balizas que traen tropas, celdas, huevos y nervios del nido.

## vida, radio, alto y tamaño de cada cubito
const DATOS := {
	baliza = {vida = 90.0, radio = 0.9, alto = 3.4, cubo = 0.12, color = Color("35e8e8")},
	celda = {vida = 70.0, radio = 1.3, alto = 3.2, cubo = 0.12, color = Color("6affff")},
	huevo = {vida = 20.0, radio = 0.75, alto = 1.7, cubo = 0.1, color = Color("9cff3a")},
	nervio = {vida = 110.0, radio = 1.2, alto = 3.6, cubo = 0.14, color = Color("ff5a8a")},
	sirena = {vida = 40.0, radio = 0.6, alto = 3.0, cubo = 0.1, color = Color("ff4a4a")},
	generador = {vida = 120.0, radio = 1.3, alto = 2.6, cubo = 0.13, color = Color("ffb02e")},
	cajon = {vida = 16.0, radio = 1.15, alto = 2.3, cubo = 0.115, color = Color("c89a5a")},
	cristal = {vida = 60.0, radio = 0.8, alto = 2.6, cubo = 0.12, color = Color("ff7a1e")},
}

static var _mallas := {}

var juego: Juego
var que := ""
var vida := 1.0
var vivo := true
var tipos: Array = []                   # lo que trae la baliza, o lo que sale del huevo
var cada := 4.2
var tope := 4                           # tropas vivas a la vez
var al_romper := Callable()
var adentro: Modelo                     # quien está en la celda
var _t := 0.0
var _t_tropa := 1.2
var _turno := 0
var _malla := MeshInstance3D.new()
var _barra: MeshInstance3D
var _destello := 0.0


static func crear(en: Juego, cual: String, lugar: Vector3, tropas := [], romper := Callable()) -> Blanco:
	var b := Blanco.new()
	b.juego = en
	b.que = cual
	b.vida = DATOS[cual].vida
	b.tipos = tropas
	b.al_romper = romper
	b.position = lugar
	en.mundo.add_child(b)
	return b


func _ready() -> void:
	add_to_group("blancos")
	collision_layer = Bala.PUERTA                        # se pueden romper: no cortan los caminos
	var d: Dictionary = DATOS[que]
	var forma := CollisionShape3D.new()
	forma.shape = CylinderShape3D.new()
	forma.shape.radius = d.radio
	forma.shape.height = d.alto
	forma.position.y = d.alto / 2.0
	add_child(forma)
	if not _mallas.has(que):
		_mallas[que] = call("_dibujo_" + que).malla(d.cubo)
	_malla.mesh = _mallas[que]
	add_child(_malla)
	var luz := OmniLight3D.new()
	luz.light_color = d.color
	luz.omni_range = 7.0 if que != "huevo" else 3.5
	luz.light_energy = 1.6 if que != "huevo" else 0.8
	luz.position.y = d.alto * 0.7
	if que != "cajon":
		add_child(luz)
	_t = randf() * 5.0


func centro() -> Vector3:
	return global_position + Vector3.UP * DATOS[que].alto * 0.5


func _physics_process(dt: float) -> void:
	_t += dt
	if _destello > 0.0:
		_destello -= dt
		if _destello <= 0.0:
			_malla.material_override = null
	match que:
		"baliza":
			_malla.rotation.y = _t * 0.6
			if tipos and juego.jugador.global_position.distance_to(global_position) < 45.0:
				_t_tropa -= dt
				if _t_tropa <= 0.0 and juego.quedan() < tope:
					_t_tropa = cada
					var d := juego.jugador.global_position - global_position
					var rumbo := (d * Vector3(1, 0, 1)).normalized().rotated(Vector3.UP, randf_range(-1.0, 1.0))
					juego.lanzar(tipos[_turno % tipos.size()], _lugar_libre(rumbo))
					_turno += 1
		"huevo":
			var cerca := juego.jugador.global_position.distance_to(global_position)
			_malla.scale = Vector3.ONE * (1.0 + 0.05 * sin(_t * (2.5 if cerca > 9.0 else 14.0)))
			if cerca < 9.0 and tipos and absf(juego.jugador.global_position.y - global_position.y) < 3.0:
				_t_tropa -= dt
				if _t_tropa <= 0.0:                          # se despertó: sale la cría
					var tropa: String = tipos[0]
					vivo = false
					Efectos.estallar(juego.mundo, centro(), DATOS.huevo.color, 24, 6.0, 0.14)
					Enemigo.crear(juego, tropa, global_position + Vector3.UP * 0.05, juego.escala)
					queue_free()
		"nervio":
			_malla.scale = Vector3(1.0 + 0.06 * sin(_t * 5.0), 1.0, 1.0 + 0.06 * sin(_t * 5.0))
		"sirena", "cristal":
			_malla.rotation.y = _t * 2.0


func _lugar_libre(rumbo: Vector3) -> Vector3:
	var espacio := get_world_3d().direct_space_state
	for i in 8:
		var d := rumbo.rotated(Vector3.UP, i * TAU / 8.0)
		var desde := global_position + Vector3.UP
		var rayo := PhysicsRayQueryParameters3D.create(desde, desde + d * 5.5, Bala.MUNDO)
		rayo.exclude = [get_rid()]
		if espacio.intersect_ray(rayo).is_empty():
			return global_position + d * 4.0 + Vector3.UP * 0.05
	return global_position + rumbo * 1.8 + Vector3.UP * 0.05


func recibir_danio(cantidad: float) -> void:
	if not vivo:
		return
	vida -= cantidad
	_malla.material_override = Efectos.luz(Color.WHITE)
	_destello = 0.07
	juego.sonido.sonar(["impacto_1", "impacto_2", "impacto_3"], -12.0, 0.7)
	_dibujar_barra()
	if vida > 0.0:
		return
	vivo = false
	var color: Color = DATOS[que].color
	Efectos.estallar(juego.mundo, centro(), color, 44, 8.0, 0.2, 1.1)
	if que != "huevo":
		Efectos.fogonazo(juego.mundo, centro(), color)
		juego.sonido.sonar(["explosion"], -7.0, 1.2)
		juego.jugador.sacudir(10.0)
	if al_romper.is_valid():
		al_romper.call()
	queue_free()


func _dibujar_barra() -> void:
	if que in ["huevo", "cajon"]:
		return
	if not _barra:
		_barra = MeshInstance3D.new()
		_barra.mesh = QuadMesh.new()
		_barra.mesh.size = Vector2(1.8, 0.16)
		var m := StandardMaterial3D.new()
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		m.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
		m.billboard_keep_scale = true
		m.albedo_color = Color("ff5a3a")
		_barra.material_override = m
		_barra.position.y = DATOS[que].alto + 0.5
		add_child(_barra)
	_barra.scale.x = maxf(0.02, vida / DATOS[que].vida)


# ============================================================================
static func _dibujo_baliza() -> Voxel:
	var v := Voxel.new().caja_redonda(Vector3i(-6, 0, -6), Vector3i(6, 2, 6), Color("22303c"))
	v.caja_redonda(Vector3i(-3, 2, -3), Vector3i(3, 16, 3), Color("2e4250"))
	for i in 4:
		var x := [-1, 1, -1, 1][i] as int
		var z := [-1, -1, 1, 1][i] as int
		v.caja(Vector3i(x * 5, 2, z * 5), Vector3i(x * 5, 20 - i, z * 5), Color("3c5868"))
		v.caja(Vector3i(x * 5, 21 - i, z * 5), Vector3i(x * 5, 22 - i, z * 5), Color("ff5a4a"), true)
	for y in [5, 9, 13]:
		v.caja(Vector3i(-3, y, -4), Vector3i(3, y, 4), Color("35e8e8"), true).caja(Vector3i(-4, y, -3), Vector3i(4, y, 3), Color("35e8e8"), true)
	return v.elipsoide(Vector3(0, 22, 0), Vector3(4, 5, 4), Color("a8ffff"), true)


static func _dibujo_celda() -> Voxel:
	var v := Voxel.new().caja_redonda(Vector3i(-10, 0, -10), Vector3i(10, 1, 10), Color("22303c"))
	v.caja_redonda(Vector3i(-10, 25, -10), Vector3i(10, 27, 10), Color("22303c"))
	for i in 20:                                         # barrotes de energía
		var ang := i * TAU / 20
		var p := Vector3i(roundi(cos(ang) * 9), 2, roundi(sin(ang) * 9))
		if i % 2 == 0:
			v.caja(p, p + Vector3i(0, 22, 0), Color("6affff") if i % 4 else Color("d8ffff"), true)
	return v


static func _dibujo_huevo() -> Voxel:
	var v := Voxel.new().elipsoide(Vector3(0, 8, 0), Vector3(5.5, 8.5, 5.5), Color("3a5a2a"))
	for c: Vector3i in v.celdas.keys():
		if (c.x * 3 + c.y * 2 + c.z * 5) % 7 == 0:
			v.pintar(c, c, Color("9cff3a"), true)
	for i in 6:
		var ang := i * TAU / 6
		v.elipsoide(Vector3(cos(ang) * 6, 1, sin(ang) * 6), Vector3(2, 2, 2), Color("40202e"))
	return v


static func _dibujo_nervio() -> Voxel:
	var v := Voxel.new().elipsoide(Vector3(0, 12, 0), Vector3(6, 7, 6), Color("8a2a4a"))
	for c: Vector3i in v.celdas.keys():
		if (c.x + c.y * 2 + c.z) % 5 == 0:
			v.pintar(c, c, Color("ff7aa0"), true)
	for i in 7:
		var ang := i * TAU / 7
		for h in 10:
			v.elipsoide(Vector3(cos(ang) * (8 - h * 0.45), h, sin(ang) * (8 - h * 0.45)), Vector3(1.3, 1.3, 1.3), Color("5a1c34"))
			v.elipsoide(Vector3(cos(ang + 0.3) * (3 + h * 0.4), 16 + h, sin(ang + 0.3) * (3 + h * 0.4)), Vector3(1.1, 1.1, 1.1), Color("5a1c34"))
	return v


static func _dibujo_sirena() -> Voxel:
	var v := Voxel.new().caja_redonda(Vector3i(-3, 0, -3), Vector3i(3, 1, 3), Color("2a3038")).caja(Vector3i(-1, 1, -1), Vector3i(1, 20, 1), Color("58626e"))
	v.caja_redonda(Vector3i(-4, 20, -4), Vector3i(4, 22, 4), Color("2a3038")).elipsoide(Vector3(0, 25, 0), Vector3(3.4, 4, 3.4), Color("ff4a4a"), true)
	return v.caja(Vector3i(-1, 23, -5), Vector3i(1, 27, -3), Color("ffd0c0"), true)


static func _dibujo_generador() -> Voxel:
	var v := Voxel.new().caja_redonda(Vector3i(-9, 0, -8), Vector3i(9, 13, 8), Color("4a4438"))
	for x in [-6, 0, 6]:
		v.caja(Vector3i(x - 1, 3, -9), Vector3i(x + 1, 10, -9), Color("ffb02e"), true).caja(Vector3i(x - 1, 3, 9), Vector3i(x + 1, 10, 9), Color("ffb02e"), true)
	return v.caja_redonda(Vector3i(-4, 13, -4), Vector3i(4, 19, 4), Color("2e2c28")).caja(Vector3i(-3, 16, -5), Vector3i(3, 17, 5), Color("ffd98a"), true)


static func _dibujo_cajon() -> Voxel:
	var v := Voxel.new().caja(Vector3i(-9, 0, -9), Vector3i(9, 18, 9), Color("8a6236"))
	for c: Vector3i in v.celdas.keys():
		var orillas := int(absi(c.x) > 7) + int(absi(c.z) > 7) + int(c.y < 2 or c.y > 16)
		if orillas > 1 or absi(c.x) == absi(c.y - 9) and absi(c.z) > 8:
			v.pintar(c, c, Color("b8864a"))
	return v


static func _dibujo_cristal() -> Voxel:
	var v := Voxel.new()
	for y in 20:
		var a := int(minf(y * 0.5 + 1.0, (20 - y) * 0.45))
		v.caja(Vector3i(-a, y, -a), Vector3i(a, y, a), Color("ff7a1e") if y % 3 else Color("ffc23a"), true)
	return v
