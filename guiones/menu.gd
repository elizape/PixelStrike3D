class_name Menu
extends Node3D
## Menú principal, con el cruce de Nova Baires de fondo y el personaje elegido adelante.

const PERSONAJES := ["byte", "jade", "kratos", "bellum", "ferox"]
const CONTROLES := [["W A S D", "moverse"], ["Mouse", "mirar"], ["Clic izquierdo o P", "disparar"], ["Clic derecho", "apuntar"], ["V", "pasar la cámara al otro hombro"],
	["Espacio", "esquivar"], ["E", "usar lo que está cerca / habilidad especial"], ["Q", "gancho, cuando se marca una argolla"], ["TAB", "relevarse con otro del equipo"],
	["F", "dar una orden / linterna"], ["SHIFT", "caminar despacio, sin ruido"], ["M o Esc", "pausa"], ["F11", "pantalla completa"]]

const TITULOS := ["PRIMER CONTACTO", "EL NIDO", "LA JAURÍA", "EL TRONO DE FUEGO", "LA NAVE EQUIVOCADA", "LOS EXTRANJEROS", "CERO SIGILO",
	"EL QUE VOLVIÓ DE LAS SOMBRAS", "TRES AÑOS, DOS REPOSERAS", "UN VIAJE LARGO Y CORTO", "TERRENO AJENO", "LOS INVITADOS", "LA GRAN BOCA", "EL QUE CUENTA"]

var principal: Principal
var pagina := "inicio"
var indice := 0
var elegido := 0
var _t := 0.0
var _camara := Camera3D.new()
var _modelo: Modelo
var _lienzo: Lienzo
var _fotos := {}                       # arma -> imagen
var _vista := ""                       # arma que lleva el modelo de la tienda
var _tienda := Historia.tienda()       # se relee al entrar y al comprar, no en cada cuadro
var _guardado := Historia.guardado()   # lo mismo: se relee al cambiar de página
var _porcentaje := Historia.porcentaje()


func _ready() -> void:
	add_child(Calle.new())
	_camara.fov = 45
	add_child(_camara)
	_camara.current = true
	var sonido := Sonido.new()
	sonido.musica_inicial = "musica_menu"
	add_child(sonido)
	sonido.name = "Sonido"
	var capa := CanvasLayer.new()
	add_child(capa)
	_lienzo = Lienzo.new()
	_lienzo.menu = self
	capa.add_child(_lienzo)
	_poner_modelo()
	_hacer_fotos()


## Una imagen de cada arma: se dibuja una vez en un viewport aparte.
func _hacer_fotos() -> void:
	for k: String in Ajustes.ARMAS:
		var malla := Modelo.malla_arma(k)
		var caja := malla.get_aabb()
		var vp := SubViewport.new()
		vp.size = Vector2i(256, 160)
		vp.own_world_3d = true
		vp.transparent_bg = true
		vp.render_target_update_mode = SubViewport.UPDATE_ONCE
		var ambiente := WorldEnvironment.new()
		ambiente.environment = Environment.new()
		ambiente.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
		ambiente.environment.ambient_light_color = Color.WHITE
		ambiente.environment.ambient_light_energy = 0.7
		vp.add_child(ambiente)
		var sol := DirectionalLight3D.new()
		sol.rotation_degrees = Vector3(-40, 30, 0)
		vp.add_child(sol)
		var m := MeshInstance3D.new()
		m.mesh = malla
		vp.add_child(m)
		var cam := Camera3D.new()
		cam.projection = Camera3D.PROJECTION_ORTHOGONAL
		cam.size = maxf(caja.size.z / 1.6, caja.size.y) * 1.5
		vp.add_child(cam)
		add_child(vp)
		cam.look_at_from_position(caja.get_center() + Vector3(10, 4, 5), caja.get_center())
		_fotos[k] = vp.get_texture()


## El arma que se ve en mano: en la tienda, la que está apuntada.
func _arma_vista() -> String:
	if pagina == "personajes":
		return _equipada()
	if pagina != "tienda":
		return ""
	var armas := Ajustes.ARMAS.keys()
	return "" if indice == 0 else armas[indice - 1] if indice <= armas.size() else _equipada()


## La que lleva el personaje que se está viendo; "" = la suya.
func _equipada() -> String:
	return _tienda.equipadas.get(PERSONAJES[elegido], "")


func _poner_modelo() -> void:
	_vista = ""
	if _modelo:
		_modelo.queue_free()
	_modelo = Modelo.new(PERSONAJES[elegido])
	add_child(_modelo)
	if not disponible(PERSONAJES[elegido]):          # todavía no: se ve la silueta
		var negro := StandardMaterial3D.new()
		negro.albedo_color = Color("14101e")
		negro.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		for m: MeshInstance3D in _modelo.find_children("*", "MeshInstance3D", true, false):
			m.material_override = negro


## A quiénes se les puede cambiar el arma.
static func en_tienda(quien: String) -> bool:
	return Historia.guardado().maximo >= Ajustes.EN_TIENDA[quien]


static func disponible(quien: String) -> bool:
	return Historia.guardado().maximo >= Ajustes.DESBLOQUEO[quien]


func opciones() -> Array:
	match pagina:
		"inicio": return ["MODO HISTORIA", "MODO ARCADE", "TIENDA", "CONTROLES", "OPCIONES", "SALIR"]
		"tienda":
			var lista := ["ARMA DEL PERSONAJE" + ("   [EQUIPADA]" if _equipada() == "" else "")]
			for k: String in Ajustes.ARMAS:
				var a: Dictionary = Ajustes.ARMAS[k]
				lista.append("%s   %s" % [a.nombre, "[EQUIPADA]" if _equipada() == k else "comprada" if k in _tienda.compradas else "%d cristales" % a.precio])
			return lista + ["VOLVER"]
		"historia":
			var g := _guardado
			var empezada: bool = g.capitulo > 1 or g.tramo > 0
			return ["CONTINUAR: CAPÍTULO %d" % g.capitulo if empezada else "CAPÍTULO 1: " + TITULOS[0], "ELEGIR CAPÍTULO", "VOLVER"]
	return []


func _process(dt: float) -> void:
	_t += dt
	_modelo.visible = pagina != "capitulos"
	_modelo.animar(dt, 0.0, 1.0)
	if _arma_vista() != _vista:
		_vista = _arma_vista()
		_modelo.poner_arma(_vista)
	_modelo.rotation.y = PI + 0.35 + sin(_t * 0.5) * 0.35
	var lugar := Vector3(1.5, 1.35, 5.4) if pagina == "personajes" else Vector3(-0.3, 1.4, 5.8) if pagina == "tienda" else Vector3(-1.5, 1.4, 5.8)
	_camara.position = _camara.position.lerp(lugar, 1.0 - exp(-5.0 * dt)) if _t > 0.1 else lugar
	_camara.rotation = Vector3(-0.03, 0, 0)


func _input(evento: InputEvent) -> void:
	if evento is InputEventMouseButton and evento.pressed and evento.button_index == MOUSE_BUTTON_LEFT:
		if pagina == "sonido":
			if not _lienzo.volumen_con(evento):
				_ir("inicio")
		elif pagina == "controles":
			_ir("inicio")
		elif pagina == "personajes":
			var x := _lienzo.get_local_mouse_position().x / _lienzo.size.x
			if x < 0.3:
				_girar(-1)
			elif x > 0.7:
				_girar(1)
			else:
				_elegir()
		elif pagina == "capitulos":
			if _lienzo.sobre_volver():
				_ir("historia")
			else:
				var lado := _lienzo.lado_carrusel()
				if lado == 0:
					_elegir()
				elif absi(lado) == 1:
					_pasar(lado)
		elif pagina == "tienda" and _lienzo.flecha() != 0:
			_girar(_lienzo.flecha())
		elif _lienzo.apuntado() >= 0:
			indice = _lienzo.apuntado()
			_elegir()
		return
	if pagina == "sonido" and _lienzo.volumen_con(evento):
		return
	if evento is InputEventMouseMotion:
		var sobre := _lienzo.apuntado()
		if sobre >= 0:
			indice = sobre
	elif evento.is_action_pressed("ui_accept"):
		_elegir()
	elif evento.is_action_pressed("pausa") and pagina != "inicio":
		_ir("historia" if pagina == "capitulos" else "inicio")
	elif pagina in ["personajes", "tienda", "capitulos"] and (evento.is_action_pressed("izquierda") or evento.is_action_pressed("derecha") or evento.is_action_pressed("ui_left") or evento.is_action_pressed("ui_right")):
		var paso := -1 if evento.is_action_pressed("izquierda") or evento.is_action_pressed("ui_left") else 1
		if pagina == "capitulos":
			_pasar(paso)
		else:
			_girar(paso)
	elif opciones():
		if evento.is_action_pressed("adelante") or evento.is_action_pressed("arriba"):
			indice = posmod(indice - 1, opciones().size())
			$Sonido.sonar(["cosas/mover"], -6.0)
		elif evento.is_action_pressed("atras") or evento.is_action_pressed("abajo"):
			indice = posmod(indice + 1, opciones().size())
			$Sonido.sonar(["cosas/mover"], -6.0)


## Corre el carrusel de capítulos; en las puntas no da la vuelta.
func _pasar(paso: int) -> void:
	var antes := indice
	indice = clampi(indice + paso, 0, Principal.CAPITULOS - 1)
	if indice != antes:
		_lienzo.pulso[paso] = 1.0
		$Sonido.sonar(["cosas/mover"], -6.0)


func _alcanzado(i: int) -> bool:
	return i < _guardado.maximo


func _girar(paso: int) -> void:
	var antes := elegido
	elegido = posmod(elegido + paso, PERSONAJES.size())
	while pagina == "tienda" and not en_tienda(PERSONAJES[elegido]):       # Byte siempre está
		elegido = posmod(elegido + paso, PERSONAJES.size())
	if elegido == antes:
		return
	_poner_modelo()
	$Sonido.sonar(["clic"])


func _ir(a: String) -> void:
	pagina = a
	indice = 0
	_tienda = Historia.tienda()
	_guardado = Historia.guardado()
	_porcentaje = Historia.porcentaje()
	if a == "capitulos":                               # arranca en el que se está jugando
		indice = _guardado.capitulo - 1
		_lienzo.corrido = indice
	if a != "personajes" and elegido != 0:
		elegido = 0
		_poner_modelo()


func _elegir() -> void:
	$Sonido.sonar(["clic"])
	# El cambio de modo se difiere: este menú se borra
	match pagina:
		"inicio":
			match indice:
				0: _ir("historia")
				1: _ir("personajes")
				2: _ir("tienda")
				3: _ir("controles")
				4: _ir("sonido")
				5: get_tree().quit()
		"tienda":
			var armas := Ajustes.ARMAS.keys()
			if indice == armas.size() + 1:
				_ir("inicio")
				return
			var k: String = "" if indice == 0 else armas[indice - 1]
			if k == "" or k in _tienda.compradas:
				Historia.equipar(k, PERSONAJES[elegido])
			elif not Historia.comprar(k, PERSONAJES[elegido]):
				$Sonido.sonar(["impacto_1"], -8.0, 0.6)
			_tienda = Historia.tienda()
		"historia":
			var op: String = opciones()[indice]
			if op.begins_with("CONTINUAR"):
				var g := _guardado
				principal.jugar_historia.call_deferred(g.capitulo, g.tramo, g.tramo == 0)
			elif op == "VOLVER":
				_ir("inicio")
			elif op == "ELEGIR CAPÍTULO":
				_ir("capitulos")
			else:
				principal.jugar_historia.call_deferred(1)
		"capitulos":
			if not _alcanzado(indice):
				$Sonido.sonar(["impacto_1"], -8.0, 0.6)
			else:
				principal.jugar_historia.call_deferred(indice + 1)
		"personajes":
			if not disponible(PERSONAJES[elegido]):
				$Sonido.sonar(["impacto_1"], -8.0, 0.6)
				return
			principal.jugar_arcade.call_deferred(PERSONAJES[elegido])
		"controles", "sonido":
			_ir("inicio")


class Lienzo extends Hud:
	var menu: Menu
	var _titulo: Texture2D = load("res://imagenes/titulo.png")
	var _capitulos := range(1, Principal.CAPITULOS + 1).map(func(n): return load("res://imagenes/capitulos/%d.jpg" % n))
	var pulso := {-1: 0.0, 1: 0.0}     # lado -> 1 recién apretada la flecha, y baja hasta 0
	var corrido := 0.0                 # qué capítulo está en el centro; se desliza hasta el elegido

	func _ready() -> void:
		super()
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST_WITH_MIPMAPS      # las fotos se achican a los costados

	func _process(dt: float) -> void:
		_t += dt
		for lado: int in pulso:
			pulso[lado] = maxf(0.0, pulso[lado] - dt / 0.25)
		corrido = lerpf(corrido, menu.indice, 1.0 - exp(-11.0 * dt)) if menu.pagina == "capitulos" else 0.0
		queue_redraw()

	func _caja(i: int) -> Rect2:
		if menu.pagina == "tienda":
			return Rect2(110, 330 + i * 62, 640, 54)
		return Rect2(110, 370 + i * 78, 620, 62)

	func apuntado() -> int:
		for i in menu.opciones().size():
			if _caja(i).has_point(get_local_mouse_position()):
				return i
		return -1

	## Las flechas de la tienda para cambiar de personaje: -1, 1 o 0 si el mouse no está sobre ninguna.
	func flecha() -> int:
		for lado: int in [-1, 1]:
			if _caja_flecha(lado).has_point(get_local_mouse_position()):
				return lado
		return 0

	func _caja_flecha(lado: int) -> Rect2:
		return Rect2(925 + lado * 130 - 30, 730, 60, 60)

	## La tarjeta del capítulo `i`: la foto, y abajo el título. Las de los costados se ven más chicas.
	func _tarjeta(i: int) -> Rect2:
		var d := i - corrido
		var tam := Vector2(720, 505) * lerpf(1.0, 0.68, minf(absf(d), 1.0))
		return Rect2(Vector2(size.x / 2.0 + d * 640.0, 552) - tam / 2.0, tam)

	func _flecha_carrusel(lado: int) -> Rect2:
		return Rect2(size.x / 2.0 + lado * 410 - 32, 520, 64, 64)

	## A qué está apuntando el mouse: 0 = la tarjeta del centro, -1 o 1 = la flecha o la tarjeta de ese lado, 2 = nada.
	func lado_carrusel() -> int:
		var p := get_local_mouse_position()
		for lado: int in [-1, 1]:
			if _flecha_carrusel(lado).has_point(p):
				return lado
		for d: int in [0, -1, 1]:
			var i := menu.indice + d
			if i >= 0 and i < Principal.CAPITULOS and _tarjeta(i).has_point(p):
				return d
		return 2

	func _caja_volver() -> Rect2:
		return Rect2(110, 826, 190, 44)

	func sobre_volver() -> bool:
		return _caja_volver().has_point(get_local_mouse_position())

	func _dibujar_carrusel() -> void:
		var orden := range(Principal.CAPITULOS).filter(func(i): return absf(i - corrido) < 2.5)
		orden.sort_custom(func(a, b): return absf(a - corrido) > absf(b - corrido))      # la del centro, encima
		for i: int in orden:
			var r := _tarjeta(i)
			var k := r.size.x / 720.0
			var cerca := 1.0 - minf(absf(i - corrido), 1.0)
			var hay: bool = menu._alcanzado(i)
			draw_rect(r.grow(-6), Color(FONDO, 1.0))
			var foto := Rect2(r.position + Vector2(12, 12) * k, Vector2(696, 391.5) * k)
			if hay:
				draw_texture_rect(_capitulos[i], foto, false)
			else:                                      # sin foto ni título: no se adelanta nada
				draw_rect(foto, Color("14101e"))
				_texto("?", int(150 * k), VACIO, foto.get_center() + Vector2(0, 50 * k))
			var medio := r.get_center().x
			_texto("CAPÍTULO %d" % (i + 1), int(20 * k), ENERGIA if hay else GRIS, Vector2(medio, r.position.y + 436 * k))
			_texto(TITULOS[i] if hay else "BLOQUEADO", int(32 * k), DORADO if hay else GRIS, Vector2(medio, r.position.y + 477 * k))
			draw_rect(r.grow(-6), Color(0, 0.04, 0.06, 0.6 * (1.0 - cerca)))
			_marco(r, CIAN.lerp(DORADO if hay else GRIS, cerca))
		for lado: int in [-1, 1]:
			var u: float = pulso[lado]
			if u == 0.0 and (menu.indice + lado < 0 or menu.indice + lado >= Principal.CAPITULOS):
				continue                               # en la punta se va recién cuando termina el pulso
			# Al apretarla salta hacia su lado, crece y se enciende
			var caja := _flecha_carrusel(lado).grow(8.0 * u)
			caja.position.x += 12.0 * lado * u
			_panel(caja, DORADO.lerp(Color.WHITE, u))
			draw_rect(caja.grow(-6), Color(DORADO, 0.4 * u))
			var f := caja.get_center()
			var k := 1.0 + 0.3 * u
			draw_colored_polygon(PackedVector2Array([f + Vector2(14 * lado, 0) * k, f + Vector2(-9 * lado, -16) * k, f + Vector2(-9 * lado, 16) * k]), DORADO.lerp(Color.WHITE, u))
		_texto("Esc: volver", 21, DORADO if sobre_volver() else GRIS, Vector2(122, 855), HORIZONTAL_ALIGNMENT_LEFT)
		_texto("A / D: cambiar de capítulo     Enter: jugar" if menu._alcanzado(menu.indice) else "Terminá el capítulo anterior para jugarlo", 21, GRIS, Vector2(size.x / 2.0, 855))

	## Cuánto se jugó de la historia, arriba a la derecha.
	func _dibujar_porcentaje() -> void:
		var r := Rect2(size.x - 510, 110, 400, 110)
		_panel(r, CIAN)
		_texto("HISTORIA JUGADA", 20, Color.WHITE, r.position + Vector2(26, 47), HORIZONTAL_ALIGNMENT_LEFT)
		_texto("%d%%" % menu._porcentaje, 32, DORADO, r.position + Vector2(374, 51), HORIZONTAL_ALIGNMENT_RIGHT)
		draw_rect(Rect2(r.position + Vector2(26, 68), Vector2(348, 20)), VACIO)
		draw_rect(Rect2(r.position + Vector2(29, 71), Vector2(342 * menu._porcentaje / 100.0, 14)), DORADO)

	func _draw() -> void:
		if menu.pagina == "capitulos":
			_velo(0.55)
		var tam := _titulo.get_size() * 1.2
		draw_texture_rect(_titulo, Rect2(Vector2(110, 110), tam), false)
		_texto("3D", 60, ENERGIA, Vector2(110, 270), HORIZONTAL_ALIGNMENT_LEFT)
		if menu.pagina in ["historia", "capitulos"]:
			_dibujar_porcentaje()
		if menu.pagina == "capitulos":
			_dibujar_carrusel()
			return
		if menu.pagina == "personajes":
			_dibujar_personaje()
			return
		if menu.pagina == "controles":
			_panel(Rect2(100, 330, 900, 480), CIAN)
			for i in CONTROLES.size():
				_texto(CONTROLES[i][0], 21, DORADO, Vector2(135, 370 + i * 35), HORIZONTAL_ALIGNMENT_LEFT)
				_texto(CONTROLES[i][1], 21, Color.WHITE, Vector2(420, 370 + i * 35), HORIZONTAL_ALIGNMENT_LEFT)
			_texto("Enter: volver", 22, ENERGIA, Vector2(110, 850), HORIZONTAL_ALIGNMENT_LEFT)
			return
		if menu.pagina == "sonido":
			_panel(Rect2(100, 350, 680, 420), CIAN)
			_dibujar_volumenes(Vector2(140, 385))
			_texto("Enter: volver", 22, ENERGIA, Vector2(110, 850), HORIZONTAL_ALIGNMENT_LEFT)
			return
		var ops := menu.opciones()
		for i in ops.size():
			var r := _caja(i)
			var este: bool = i == menu.indice
			draw_rect(r.grow(-6), Color(FONDO, 0.9 if este else 0.55))
			if este:
				_marco(r, DORADO)
			_texto(ops[i], 28 if r.size.y > 55 else 22, DORADO if este else Color.WHITE, r.position + Vector2(28, r.size.y / 2 + 10), HORIZONTAL_ALIGNMENT_LEFT)
			if menu.pagina == "tienda" and i >= 1 and i <= menu._fotos.size():
				draw_texture_rect(menu._fotos[Ajustes.ARMAS.keys()[i - 1]], Rect2(r.end.x - 100, r.position.y + 3, 80, 48), false)
		if menu.pagina == "tienda":
			_dibujar_tienda()
			return
		_texto("W / S o mouse para elegir, Enter o clic para entrar", 18, GRIS, Vector2(110, 850), HORIZONTAL_ALIGNMENT_LEFT)

	func _dibujar_tienda() -> void:
		var armas := Ajustes.ARMAS.keys()
		var cuadro := Rect2(size.x - 280, 40, 240, 70)           # saldo, arriba a la derecha
		_panel(cuadro, CIAN)
		var c := cuadro.position + Vector2(48, 35)
		draw_colored_polygon(PackedVector2Array([c + Vector2(0, -22), c + Vector2(16, -6), c + Vector2(0, 22), c + Vector2(-16, -6)]), Color("82f0ff"))
		draw_colored_polygon(PackedVector2Array([c + Vector2(0, -22), c + Vector2(16, -6), c + Vector2(0, -2), c + Vector2(-16, -6)]), Color("d8fbff"))
		_texto(str(menu._tienda.cristales), 34, Color.WHITE, cuadro.position + Vector2(86, 47), HORIZONTAL_ALIGNMENT_LEFT)
		_texto("Enter: comprar o equipar     A / D: cambiar de personaje     Esc: volver", 21, GRIS, Vector2(110, 850), HORIZONTAL_ALIGNMENT_LEFT)
		var d: Dictionary = Ajustes.PERSONAJES[PERSONAJES[menu.elegido]]
		draw_rect(Rect2(825, 735, 200, 50), Color(FONDO, 0.8))
		_texto(d.nombre, 26, d.color, Vector2(925, 769))
		if PERSONAJES.filter(Menu.en_tienda).size() > 1:
			for lado: int in [-1, 1]:
				var f := _caja_flecha(lado).get_center()
				draw_colored_polygon(PackedVector2Array([f + Vector2(16 * lado, 0), f + Vector2(-10 * lado, -18), f + Vector2(-10 * lado, 18)]), DORADO)
		if menu.indice > armas.size():                 # sobre VOLVER no hay nada que mostrar
			return
		var r := Rect2(size.x - 500, 300, 400, 480)
		_panel(r, CIAN)
		var p := r.position
		if menu.indice >= 1 and menu.indice <= armas.size():
			var a: Dictionary = Ajustes.ARMAS[armas[menu.indice - 1]]
			var t: Dictionary = a.tiro
			_texto(a.nombre, 32, DORADO, p + Vector2(30, 100), HORIZONTAL_ALIGNMENT_LEFT)
			_texto("Valor: %d cristales" % a.precio, 22, Color("82f0ff"), p + Vector2(30, 135), HORIZONTAL_ALIGNMENT_LEFT)
			draw_texture_rect(menu._fotos[armas[menu.indice - 1]], Rect2(p + Vector2(40, 150), Vector2(320, 200)), false)
			_texto("Daño %.0f x %d     Cadencia %.2f s" % [t.danio, t.perdigones, t.cadencia], 19, Color.WHITE, p + Vector2(30, 375), HORIZONTAL_ALIGNMENT_LEFT)
			var y := 410.0
			var renglon := ""
			for palabra in (a.detalle as String).split(" "):
				if _fuente.get_string_size(renglon + palabra, HORIZONTAL_ALIGNMENT_LEFT, -1, 17).x > 340:
					_texto(renglon, 17, GRIS, p + Vector2(30, y), HORIZONTAL_ALIGNMENT_LEFT)
					renglon = ""
					y += 26
				renglon += palabra + " "
			_texto(renglon, 17, GRIS, p + Vector2(30, y), HORIZONTAL_ALIGNMENT_LEFT)
		elif menu.indice == 0:
			_texto("SU PROPIA ARMA", 32, DORADO, p + Vector2(30, 100), HORIZONTAL_ALIGNMENT_LEFT)
			_texto("Daño %.1f x %d     Cadencia %.2f s" % [d.danio, d.perdigones, d.cadencia], 19, Color.WHITE, p + Vector2(30, 150), HORIZONTAL_ALIGNMENT_LEFT)
			_texto("Cada personaje lleva la suya.", 17, GRIS, p + Vector2(30, 200), HORIZONTAL_ALIGNMENT_LEFT)
			_texto("Las compradas sirven para todos.", 17, GRIS, p + Vector2(30, 226), HORIZONTAL_ALIGNMENT_LEFT)


	func _dibujar_personaje() -> void:
		var d := Ajustes.con_arma(PERSONAJES[menu.elegido], menu._equipada())
		var r := Rect2(size.x - 760, 250, 660, 470)
		_panel(r, d.color)
		var p := r.position
		var quien: String = PERSONAJES[menu.elegido]
		if not Menu.disponible(quien):
			_texto("???", 46, d.color, p + Vector2(34, 68), HORIZONTAL_ALIGNMENT_LEFT)
			_texto("BLOQUEADO", 34, Color.WHITE, p + Vector2(34, 190), HORIZONTAL_ALIGNMENT_LEFT)
			_texto("Terminá el capítulo %d de la historia" % (Ajustes.DESBLOQUEO[quien] - 1), 24, ENERGIA, p + Vector2(34, 240), HORIZONTAL_ALIGNMENT_LEFT)
			_texto("para jugar con este personaje.", 24, ENERGIA, p + Vector2(34, 274), HORIZONTAL_ALIGNMENT_LEFT)
			_texto("A / D: cambiar     Esc: volver", 21, GRIS, Vector2(r.get_center().x, 770))
			return
		_texto(d.nombre, 46, d.color, p + Vector2(34, 68), HORIZONTAL_ALIGNMENT_LEFT)
		var barras := [["VIDA", d.vida / 150.0], ["VELOCIDAD", d.velocidad / 8.4],
			["DAÑO", d.danio * d.perdigones / d.cadencia / 48.0], ["ALCANCE", minf(1.0, d.bala[0] * d.bala[1] / 90.0)]]
		for i in barras.size():
			_texto(barras[i][0], 21, Color.WHITE, p + Vector2(34, 130 + i * 44), HORIZONTAL_ALIGNMENT_LEFT)
			draw_rect(Rect2(p + Vector2(230, 113 + i * 44), Vector2(390, 20)), VACIO)
			draw_rect(Rect2(p + Vector2(233, 116 + i * 44), Vector2(384 * clampf(barras[i][1], 0, 1), 14)), d.color)
		if menu._equipada():
			_texto("ARMA: " + Ajustes.ARMAS[menu._equipada()].nombre, 21, DORADO, p + Vector2(626, 68), HORIZONTAL_ALIGNMENT_RIGHT)
		_texto("ESPECIAL: " + d.especial, 23, ENERGIA, p + Vector2(34, 325), HORIZONTAL_ALIGNMENT_LEFT)
		var y := 365.0
		var renglon := ""
		for palabra in (d.detalle as String).split(" "):
			if _fuente.get_string_size(renglon + palabra, HORIZONTAL_ALIGNMENT_LEFT, -1, 19).x > 590:
				_texto(renglon, 19, Color.WHITE, p + Vector2(34, y), HORIZONTAL_ALIGNMENT_LEFT)
				renglon = ""
				y += 28
			renglon += palabra + " "
		_texto(renglon, 19, Color.WHITE, p + Vector2(34, y), HORIZONTAL_ALIGNMENT_LEFT)
		_texto("A / D: cambiar     Enter: jugar     Esc: volver", 21, GRIS, Vector2(r.get_center().x, 770))
