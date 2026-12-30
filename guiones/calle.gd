class_name Calle
extends Escenario
## Un cruce de avenidas de Nova Baires, de noche. Todo se arma por código.

const LARGO := 42.0            # del centro a cada barricada
const ANCHO := 9.0             # media calzada
const VEREDA := 4.5
const BORDE := ANCHO + VEREDA  # donde empiezan los edificios
const ENTRADAS := [Vector3(38, 0, 0), Vector3(-38, 0, 0), Vector3(0, 0, 38), Vector3(0, 0, -38),
	Vector3(22, 0, 5), Vector3(-22, 0, -5), Vector3(5, 0, -22), Vector3(-5, 0, 22)]

func _ready() -> void:
	_ambiente()
	_suelo()
	_manzanas()
	_barricadas()
	_faroles()
	_autos()
	_horizonte()


# ============================================================================
# La calle
# ============================================================================
func _suelo() -> void:
	var asfalto := _material_pixel(Color("17333c"), 4.0)
	var vereda := _material_pixel(Color("2b5660"), 3.0)
	var piso := pared(Vector3(0, -0.5, 0), Vector3(140, 1, 140))
	piso.name = "Piso"
	# En baldosas: cada malla admite pocas luces a la vez
	for x in range(-7, 8):
		for z in range(-7, 8):
			if absi(x) <= 1 or absi(z) <= 1:
				_bloque(Vector3(x * 9.0, -0.1, z * 9.0), Vector3(9, 0.2, 9), asfalto)
	var linea := _color(Color("1fb5b5"))
	var i := 12.5
	while i < 60.0:
		for s in [-1, 1]:
			_bloque(Vector3(i * s, 0.012, 0), Vector3(3, 0.02, 0.3), linea)
			_bloque(Vector3(0, 0.012, i * s), Vector3(0.3, 0.02, 3), linea)
		i += 6.0
	var senda := _color(Color("7fb3b8"))
	for k in range(-4, 5):
		for s in [-1, 1]:
			_bloque(Vector3(k * 1.9, 0.01, s * (ANCHO + 1.4)), Vector3(0.9, 0.02, 2.2), senda)
			_bloque(Vector3(s * (ANCHO + 1.4), 0.01, k * 1.9), Vector3(2.2, 0.02, 0.9), senda)
	for sx in [-1, 1]:
		for sz in [-1, 1]:
			for t in 6:                      # veredas a lo largo de las dos avenidas
				var a := BORDE + 4.5 + t * 9.0
				_bloque(Vector3(sx * a, 0.0, sz * (ANCHO + VEREDA / 2)), Vector3(9, 0.16, VEREDA), vereda)
				_bloque(Vector3(sx * (ANCHO + VEREDA / 2), 0.0, sz * a), Vector3(VEREDA, 0.16, 9), vereda)
			_bloque(Vector3(sx * (ANCHO + VEREDA / 2), 0.0, sz * (ANCHO + VEREDA / 2)), Vector3(VEREDA, 0.16, VEREDA), vereda)


func _manzanas() -> void:
	var azar := RandomNumberGenerator.new()
	azar.seed = 7
	for sx in [-1, 1]:
		for sz in [-1, 1]:
			for i in 5:
				for j in 5:
					if i > 0 and j > 0:
						continue             # solo los que dan a la calle
					var alto := azar.randf_range(10, 30) if i + j < 3 else azar.randf_range(18, 40)
					var c := Vector3(sx * (BORDE + 5.5 + i * 11.0), alto / 2, sz * (BORDE + 5.5 + j * 11.0))
					var material := _edificios[azar.randi() % 4]
					_bloque(c, Vector3(10.6, alto, 10.6), material, true)
					_bloque(c + Vector3.UP * (alto / 2 + 0.3), Vector3(11, 0.6, 11), _color(Color("0a2f38")))
					_frente(c, sx, sz, i, j, azar)
			# el hueco entre un edificio y otro no es un pasaje
			pared(Vector3(sx * (BORDE + 27), 5, sz * (BORDE + 5.5)), Vector3(54, 10, 10.4))
			pared(Vector3(sx * (BORDE + 5.5), 5, sz * (BORDE + 27)), Vector3(10.4, 10, 54))


## Planta baja: persiana, toldo o cartel de neón.
func _frente(c: Vector3, sx: int, sz: int, i: int, j: int, azar: RandomNumberGenerator) -> void:
	var neones := [Color("ff4fb4"), Color("28e0e0"), Color("ffb02e"), Color("7dff6a")]
	for eje in 2:
		if (eje == 0 and j > 0) or (eje == 1 and i > 0):
			continue
		var afuera := Vector3(0, 0, -sz) if eje == 0 else Vector3(-sx, 0, 0)
		var lado := Vector3(1, 0, 0) if eje == 0 else Vector3(0, 0, 1)
		var base := Vector3(c.x, 0, c.z) + afuera * 5.35
		_bloque(base + Vector3.UP * 1.6, (lado * 9.4 + Vector3.UP * 3.2 + afuera.abs() * 0.2), _color(Color("0a262e")))
		for k in 3:
			var persiana := Color("1d5560") if azar.randf() < 0.7 else Color("6b3a2a")
			_bloque(base + lado * (k - 1) * 3.1 + Vector3.UP * 1.3, lado * 2.6 + Vector3.UP * 2.5 + afuera.abs() * 0.34, _color(persiana))
		if azar.randf() < 0.65:
			var neon: Color = neones[azar.randi() % 4]
			var alto := azar.randf_range(4.2, 6.0)
			var donde := base + lado * azar.randf_range(-3, 3) + Vector3.UP * alto + afuera * 0.5
			_bloque(donde, lado * 2.6 + Vector3.UP * 1.0 + afuera.abs() * 0.3, _color(Color("06181e")))
			for k in 5:                      # letras que nadie sabe leer
				_bloque(donde + lado * (k - 2) * 0.45 + afuera * 0.18,
					lado * 0.26 + Vector3.UP * [0.6, 0.35, 0.6, 0.2, 0.5][(k + i + j) % 5] + afuera.abs() * 0.06, _color(neon, true))


func _barricadas() -> void:
	var cemento := _material_pixel(Color("3d6670"), 2.0)
	for d in [Vector3(1, 0, 0), Vector3(-1, 0, 0), Vector3(0, 0, 1), Vector3(0, 0, -1)]:
		var lado := Vector3(absf(d.z), 0, absf(d.x))
		pared(d * (LARGO + 1.0) + Vector3.UP * 5, lado * BORDE * 2 + Vector3.UP * 10 + d.abs() * 1.6)
		for k in range(-4, 5):
			var p: Vector3 = d * (LARGO + 0.6) + lado * k * 3.0
			_bloque(p + Vector3.UP * 0.35, lado * 2.8 + Vector3.UP * 0.7 + d.abs() * 1.1, cemento)
			_bloque(p + Vector3.UP * 1.0, lado * 2.8 + Vector3.UP * 0.7 + d.abs() * 0.5, cemento)
			if k % 2 == 0:
				_bloque(p + Vector3.UP * 1.5, Vector3(0.3, 0.3, 0.3), _color(Color("ff4a30"), true))
		var luz := OmniLight3D.new()
		luz.position = d * (LARGO - 1.5) + Vector3.UP * 2.5
		luz.light_color = Color("ff5030")
		luz.omni_range = 9
		luz.light_energy = 1.4
		add_child(luz)


func _faroles() -> void:
	var metal := _color(Color("0c3038"))
	for a in [16.0, 32.0]:
		for s in [-1, 1]:
			for donde in [Vector3(a * s, 0, (ANCHO + 0.8) * s), Vector3((ANCHO + 0.8) * -s, 0, a * s)]:
				var p: Vector3 = donde
				var al_centro := Vector3(0, 0, -signf(p.z)) if absf(p.x) > absf(p.z) else Vector3(-signf(p.x), 0, 0)
				_bloque(p + Vector3.UP * 3, Vector3(0.22, 6, 0.22), metal)
				pared(p + Vector3.UP * 2, Vector3(0.3, 4, 0.3))
				_bloque(p + al_centro * 1.1 + Vector3.UP * 6, al_centro.abs() * 2.4 + Vector3(0.18, 0.18, 0.18), metal)
				_bloque(p + al_centro * 2.0 + Vector3.UP * 5.85, Vector3(0.7, 0.14, 0.7), _color(Color("ffd9a0"), true))
				var luz := OmniLight3D.new()
				luz.position = p + al_centro * 2.0 + Vector3.UP * 5.2
				luz.light_color = Color("ffc27a")
				luz.omni_range = 12
				luz.light_energy = 1.9
				add_child(luz)


## Autos abandonados: la cobertura del nivel.
func _autos() -> void:
	var colores := [Color("a33a2e"), Color("2a7f8c"), Color("c08a2c"), Color("56607a")]
	var mallas: Array[ArrayMesh] = []
	for c in colores:
		mallas.append(_malla_auto(c))
	var lugares := [[15, -5, 0.2], [24, 4, 1.4], [-14, 5, -0.25], [-26, -3, 1.8], [5, 17, 1.4], [-4, 27, 0.4],
		[-5, -16, 1.7], [4, -27, -0.3], [-33, 5, 0.1], [33, -5, 3.0]]
	for i in lugares.size():
		var l: Array = lugares[i]
		var cuerpo := pared(Vector3(l[0], 0.75, l[1]), Vector3(2.1, 1.5, 4.5))
		cuerpo.rotation.y = l[2]
		var m := MeshInstance3D.new()
		m.mesh = mallas[i % 4]
		m.position.y = -0.75
		cuerpo.add_child(m)
