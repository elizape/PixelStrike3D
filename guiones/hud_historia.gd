class_name HudHistoria
extends Hud
## Objetivo, rombo que marca adónde ir, diálogos, cinemáticas y barra del jefe.

const LETRAS_POR_SEGUNDO := 48.0

var t_plano := 0.0
var _letras := 0.0
var _t_fundido := 0.0
var _radio: Array = []                 # [quién, texto, s que quedan]
var _dicho := 0                        # letras de la radio que ya sonaron
var _t_silaba := 0.0
var _objetivo := ""
var _t_objetivo := 0.0


func _process(dt: float) -> void:
	super(dt)
	_letras += dt * LETRAS_POR_SEGUNDO
	t_plano += dt
	var h: Historia = juego
	if h.objetivo != _objetivo:
		_objetivo = h.objetivo
		_t_objetivo = 0.0
		if _objetivo:
			h.sonido.sonar(["cosas/objetivo"], -12.0)
	_hablar(dt)
	_t_objetivo += dt
	_t_fundido = maxf(0.0, _t_fundido - dt)
	if _radio and juego.estado == Juego.JUGANDO:
		_radio[2] -= dt
		if _radio[2] <= 0.0:
			_radio = []


## Balbucea mientras aparecen las letras. Pregunta: termina más agudo. Mayúsculas: grita.
func _hablar(dt: float) -> void:
	var h: Historia = juego
	_t_silaba -= dt
	if _t_silaba > 0.0:
		return
	var linea: Array = []
	var por := 0
	if h.estado == Juego.DIALOGO and not h.lineas.is_empty() and not linea_completa():
		linea = h.lineas[0]
		por = int(_letras)
	elif h.estado == Juego.JUGANDO and _radio and _dicho < _radio[1].length() and _dicho < 70:      # por radio dice el principio y listo
		linea = _radio
		por = _dicho
		_dicho += 5
	if linea.is_empty() or por >= linea[1].length():
		return
	var texto: String = linea[1]
	var letra := texto[por]
	_t_silaba = 0.105
	if letra in " .,;:¿?¡!«»…-":
		_t_silaba = 0.05
		return
	var animo := 1.0
	if texto.length() - por < 9 and texto.ends_with("?"):
		animo = 1.16
	elif texto == texto.to_upper():
		animo = 1.2
	h.sonido.silaba(linea[0], animo, (-6.0 if animo < 1.2 else -2.0) if h.estado == Juego.DIALOGO else -12.0)


## Pantalla en negro un instante, para cambiar de lugar.
func fundir() -> void:
	_t_fundido = 1.2


func radio(quien: String, texto: String) -> void:
	_dicho = 0
	_radio = [quien, texto, 2.5 + texto.length() / 16.0]


func empezar_linea() -> void:
	_letras = 0.0


func linea_completa() -> bool:
	return _letras >= juego.lineas[0][1].length()


func completar_linea() -> void:
	_letras = 9999.0


func empezar_plano() -> void:
	t_plano = 0.0


func _draw() -> void:
	var h: Historia = juego
	if not h.plano.is_empty():
		_dibujar_plano(h.plano)
	elif h.estado != Juego.DIALOGO:
		super()
	if _t_fundido > 0.0:
		draw_rect(Rect2(Vector2.ZERO, size), Color(0, 0, 0, clampf(1.7 - absf(_t_fundido - 0.6) * 3.0, 0.0, 1.0)))
	if h.estado == Juego.DIALOGO and h.plano.is_empty():
		draw_rect(Rect2(0, 0, size.x, 70), Color.BLACK)
		draw_rect(Rect2(0, size.y - 70, size.x, 70), Color.BLACK)
	if h.estado == Juego.DIALOGO and not h.lineas.is_empty():
		_dibujar_dialogo(h.lineas[0])


func _dibujar_hackeo(k: Hackeo, medio: Vector2) -> void:
	_velo(0.35)
	var ancho := maxf(620.0, k.secuencia.size() * 96.0 + 90.0)
	_panel(Rect2(medio - Vector2(ancho / 2, 140), Vector2(ancho, 270)), Color8(255, 90, 80) if k.t_error > 0.0 else CIAN)
	_texto(k.titulo, 32, DORADO, medio + Vector2(0, -88))
	for i in k.secuencia.size():
		var p := medio + Vector2((i - (k.secuencia.size() - 1) / 2.0) * 96.0, -10)
		var hecha := i < k.indice
		draw_rect(Rect2(p - Vector2(36, 36), Vector2(72, 72)), Color8(20, 90, 60) if hecha else VACIO)
		if i == k.indice:
			_marco(Rect2(p - Vector2(40, 40), Vector2(80, 80)), DORADO)
		_texto(Hackeo.ACCIONES[k.secuencia[i]], 40, Color8(120, 255, 150) if hecha else Color.WHITE, p + Vector2(0, 14))
	draw_rect(Rect2(medio + Vector2(-ancho / 2 + 30, 62), Vector2(ancho - 60, 14)), VACIO)
	draw_rect(Rect2(medio + Vector2(-ancho / 2 + 30, 62), Vector2((ancho - 60) * k.restante / k.segundos, 14)), ENERGIA)
	_texto("Repetí la secuencia con W A S D", 18, GRIS, medio + Vector2(0, 108))


## El compañero con el que se puede alternar.
func _dibujar_reserva(h: Historia) -> void:
	var y := 160.0
	for q: String in h.reserva:
		var d: Dictionary = Ajustes.PERSONAJES[q]
		_panel(Rect2(12, y, 250, 44), d.color)
		_texto("TAB: " + d.nombre.get_slice(" ", 0), 16, d.color, Vector2(28, y + 28), HORIZONTAL_ALIGNMENT_LEFT)
		draw_rect(Rect2(146, y + 16, 100, 12), VACIO)
		draw_rect(Rect2(146, y + 16, 100.0 * h.reserva[q][0] / d.vida, 12), Color8(226, 40, 48))
		y += 50.0


func _del_modo(medio: Vector2) -> void:
	var h: Historia = juego
	if h.hackeo:
		_dibujar_hackeo(h.hackeo, medio)
	if h.impulso_ahora:
		_dibujar_impulso(h.impulso_ahora, medio)
	if h.equipo.size() > 1 and not h.jugador.nave:
		_dibujar_reserva(h)
	if h.sospecha > 0.0 and h.estado == Juego.JUGANDO:
		_texto("TE ESTÁN VIENDO", 22, Color8(255, 90, 60), medio + Vector2(0, 170))
		draw_rect(Rect2(medio + Vector2(-150, 184), Vector2(300, 16)), VACIO)
		draw_rect(Rect2(medio + Vector2(-147, 187), Vector2(294 * minf(1.0, h.sospecha), 10)), Color8(255, 90, 60))
	var x := size.x - 178
	_texto("CAPÍTULO %d" % h.numero, 24, DORADO, Vector2(x, 122))
	_texto("Cristales: %d" % h.cristales + ("    Chapas: %d/3" % h.chapas if h.hay_chapas else ""), 17, ENERGIA, Vector2(x, 150))
	if h.estado == Juego.VICTORIA:
		_velo(minf(0.75, t_estado))
		_texto("CAPÍTULO %d COMPLETO" % h.numero, 70, DORADO, medio + Vector2(0, -130))
		_texto(h.nombre, 34, Color.WHITE, medio + Vector2(0, -70))
		_texto(_resumen(), 28, ENERGIA, medio + Vector2(0, 0))
		_texto("Cristales: %d" % h.cristales + ("     Chapas del escuadrón: %d de 3" % h.chapas if h.hay_chapas else ""), 26, Color.WHITE, medio + Vector2(0, 45))
		if h.nuevos:
			var nombres := " Y ".join(h.nuevos.map(func(q): return Ajustes.PERSONAJES[q].nombre))
			_texto("NUEVO EN EL ARCADE: " + nombres, 30, Ajustes.PERSONAJES[h.nuevos[-1]].color, medio + Vector2(0, 92))
		if fmod(_t, 1.0) < 0.65:
			_texto(("Enter: capítulo %d     T: volver al menú" % (h.numero + 1) if h.numero < Principal.CAPITULOS else "Enter: volver al menú"), 26, Color.WHITE, medio + Vector2(0, 150))
		return
	if h.estado != Juego.JUGANDO:
		return
	if h.objetivo:
		var brillo := 1.0 if _t_objetivo > 1.2 or fmod(_t_objetivo, 0.3) < 0.18 else 0.3
		_texto(h.objetivo, 24, Color(ENERGIA, brillo), Vector2(medio.x, size.y - 96))
	if h.marca != null:
		_rombo(h.marca)
	var u := h.usable()
	var arg := h.argolla()
	if arg and h.jugador._gancho.is_empty():
		_dibujar_argolla(arg)
	var o := h.orden()
	if o:
		_texto("F: %s, %s" % [Retratos.nombre(o.quien).capitalize(), o.texto], 24, Ajustes.PERSONAJES[o.quien].color, medio + Vector2(0, 158))
	elif h.piedras:
		_texto("F: que Ferox tire una piedra adonde mirás", 18, GRIS, Vector2(medio.x, size.y - 130))
	if h.con_ruido:
		_dibujar_ruido(h.volumen)
	if u:
		_texto("E: " + u.texto, 26, DORADO, medio + Vector2(0, 120))
	if h.jefe and is_instance_valid(h.jefe):
		_barra_jefe(h.jefe, medio)
	if _radio:
		var largo := _fuente.get_string_size(_radio[1], HORIZONTAL_ALIGNMENT_LEFT, -1, 20).x + _fuente.get_string_size(Retratos.nombre(_radio[0]) + ":  ", HORIZONTAL_ALIGNMENT_LEFT, -1, 20).x
		var medida := clampf(largo + 40.0, 500.0, 1500.0)          # la caja se ajusta al texto
		var r := Rect2(medio.x - medida / 2.0, size.y - 74, medida, 58)
		draw_rect(r, FONDO)
		_texto(Retratos.nombre(_radio[0]) + ":", 20, Retratos.color(_radio[0]), Vector2(r.position.x + 18, r.position.y + 36), HORIZONTAL_ALIGNMENT_LEFT)
		var ancho := _fuente.get_string_size(Retratos.nombre(_radio[0]) + ":  ", HORIZONTAL_ALIGNMENT_LEFT, -1, 20).x
		_texto(_radio[1], 20, Color.WHITE, Vector2(r.position.x + 18 + ancho, r.position.y + 36), HORIZONTAL_ALIGNMENT_LEFT)


func _dibujar_impulso(i: Array, medio: Vector2) -> void:
	_velo(0.4)
	var color: Color = Ajustes.PERSONAJES[i[0]].color
	_panel(Rect2(medio - Vector2(430, 120), Vector2(860, 230)), color)
	_texto("IMPULSO", 24, GRIS, medio + Vector2(0, -80))
	_texto(i[1], 32, color, medio + Vector2(0, -32))
	_texto("E: frenarlo", 34, DORADO if fmod(_t, 0.4) < 0.28 else Color.WHITE, medio + Vector2(0, 24))
	draw_rect(Rect2(medio + Vector2(-390, 56), Vector2(780, 18)), VACIO)
	draw_rect(Rect2(medio + Vector2(-390, 56), Vector2(780.0 * maxf(0.0, i[2]) / i[3], 18)), color)
	_texto("Dejalo y que sea lo que sea", 17, GRIS, medio + Vector2(0, 98))


func _dibujar_argolla(a: Argolla) -> void:
	var cam := juego.jugador.camara
	if cam.is_position_behind(a.global_position):
		return
	var p := cam.unproject_position(a.global_position) * (size / get_viewport_rect().size)
	draw_arc(p, 26.0 + sin(_t * 7.0) * 3.0, 0, TAU, 24, DORADO, 4.0)
	_texto("Q", 28, DORADO, p + Vector2(0, 10))


## Cuánto se escucha: verde despacio, rojo corriendo o tirando.
func _dibujar_ruido(volumen: float) -> void:
	var c := Vector2(size.x / 2.0 - 90, size.y - 214)
	_texto("RUIDO", 16, GRIS, c + Vector2(-34, 14))
	for i in 9:
		var llega := volumen > i * 2.6 + 0.4
		var alto := 8.0 + i * 2.2
		draw_rect(Rect2(c + Vector2(i * 22, 16 - alto), Vector2(15, alto)), (Color8(110, 255, 140) if i < 1 else Color8(255, 210, 80) if i < 3 else Color8(255, 90, 70)) if llega else VACIO)
	_texto("SHIFT: caminar despacio", 16, GRIS, c + Vector2(94, 38))


func _texto_reintentar() -> String:
	return "R: volver al punto de control"


## Marca adónde hay que ir; si queda fuera de la vista, se pega al borde.
func _rombo(lugar: Vector3) -> void:
	var cam := juego.jugador.camara
	var medio := size / 2.0
	var p: Vector2
	var arriba := lugar + Vector3.UP * 1.6
	if cam.is_position_behind(arriba):
		p = medio + _direccion(lugar) * 5000.0
	else:
		p = cam.unproject_position(arriba) * (size / get_viewport_rect().size)
	var borde := Rect2(70, 170, size.x - 140, size.y - 320)
	if not borde.has_point(p):
		var d := p - medio
		var k := minf(absf(borde.size.x / 2.0 / d.x) if d.x else 9999.0, absf(borde.size.y / 2.0 / d.y) if d.y else 9999.0)
		p = borde.get_center() + d * minf(k, 1.0)
	var l := 11.0 + sin(_t * 5.0) * 2.0
	draw_colored_polygon(PackedVector2Array([p + Vector2(0, -l - 3), p + Vector2(l + 3, 0), p + Vector2(0, l + 3), p + Vector2(-l - 3, 0)]), Color(0, 0, 0, 0.6))
	draw_colored_polygon(PackedVector2Array([p + Vector2(0, -l), p + Vector2(l, 0), p + Vector2(0, l), p + Vector2(-l, 0)]), DORADO)
	_texto("%d m" % juego.jugador.global_position.distance_to(lugar), 17, Color.WHITE, p + Vector2(0, 36))


func _barra_jefe(j: Jefe, medio: Vector2) -> void:
	var r := Rect2(medio.x - 360, 150, 720, 84)
	_panel(r, Color8(255, 90, 60))
	_texto(j.titulo, 22, Color8(255, 90, 60), r.position + Vector2(22, 32), HORIZONTAL_ALIGNMENT_LEFT)
	_texto("%d/%d" % [ceili(maxf(0, j.vida)), int(j.vida_max)], 22, Color.WHITE, r.position + Vector2(698, 32), HORIZONTAL_ALIGNMENT_RIGHT)
	draw_rect(Rect2(r.position + Vector2(22, 44), Vector2(676, 26)), VACIO)
	draw_rect(Rect2(r.position + Vector2(25, 47), Vector2(670 * maxf(0, j.vida) / j.vida_max, 20)), Color8(226, 40, 48))


func _dibujar_dialogo(linea: Array) -> void:
	var r := Rect2(size.x / 2.0 - 670, size.y - 252, 1340, 212)
	_panel(r, CIAN)
	_cara(linea[0], Rect2(r.position + Vector2(24, 24), Vector2(164, 164)))
	if Retratos.de(linea[0]).is_empty():                  # solo se escucha la voz
		for i in 9:
			var alto := 14.0 + 50.0 * absf(sin(_t * 9.0 + i * 1.3)) * (0.2 if linea_completa() else 1.0)
			draw_rect(Rect2(r.position + Vector2(48 + i * 13, 106 - alto / 2), Vector2(8, alto)), Retratos.color(linea[0]))
	_texto(Retratos.nombre(linea[0]), 26, Retratos.color(linea[0]), r.position + Vector2(214, 50), HORIZONTAL_ALIGNMENT_LEFT)
	_parrafo(linea[1].left(int(_letras)), linea[1], 24, r.position + Vector2(214, 96), 1080)
	if linea_completa() and fmod(_t, 0.8) < 0.5:
		_texto("Enter", 18, DORADO, r.end - Vector2(24, 20), HORIZONTAL_ALIGNMENT_RIGHT)


## Escribe `visto` cortando los renglones según el texto `entero`, para que no salten al escribirse.
func _parrafo(visto: String, entero: String, tam: int, donde: Vector2, ancho: float, centrado := false) -> void:
	var renglones: Array[String] = [""]
	for palabra in entero.split(" "):
		var prueba := (renglones[-1] + " " + palabra).strip_edges()
		if _fuente.get_string_size(prueba, HORIZONTAL_ALIGNMENT_LEFT, -1, tam).x > ancho:
			renglones.append(palabra)
		else:
			renglones[-1] = prueba
	var quedan := visto.length()
	for i in renglones.size():
		_texto(renglones[i].left(maxi(0, quedan)), tam, Color.WHITE, donde + Vector2(0, i * tam * 1.5),
			HORIZONTAL_ALIGNMENT_CENTER if centrado else HORIZONTAL_ALIGNMENT_LEFT)
		quedan -= renglones[i].length() + 1


func _dibujar_plano(p: Dictionary) -> void:
	var medio := size / 2.0
	var barra := 92.0
	draw_rect(Rect2(0, 0, size.x, barra), Color.BLACK)
	draw_rect(Rect2(0, size.y - barra * 1.6, size.x, barra * 1.6), Color.BLACK)
	if p.has("titulo"):
		var a := minf(1.0, t_plano * 1.5)
		_texto(p.titulo, 92, Color(DORADO, a), medio + Vector2(0, -10))
		_texto(p.get("subtitulo", ""), 40, Color(1, 1, 1, a), medio + Vector2(0, 60))
	if p.has("texto"):
		_parrafo(p.texto.left(int(t_plano * 40.0)), p.texto, 24, Vector2(medio.x, size.y - 92), 1300, true)
	_texto("Enter: seguir     Esc: saltar", 16, GRIS, Vector2(size.x - 30, 54), HORIZONTAL_ALIGNMENT_RIGHT)
	draw_rect(Rect2(Vector2.ZERO, size), Color(0, 0, 0, (maxf(0.0, 0.6 - t_plano) / 0.6) if not p.get("sigue", false) else 0.0))
