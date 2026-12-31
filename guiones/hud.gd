class_name Hud
extends Control
## Interfaz común, con el estilo de hud.py: paneles de neón, retrato y barras.

const CIAN := Color8(40, 205, 205)
const FONDO := Color8(4, 20, 28, 225)
const VACIO := Color8(36, 48, 62)
const DORADO := Color8(255, 217, 59)
const GRIS := Color8(190, 190, 190)
const ENERGIA := Color8(130, 240, 255)

var juego: Juego
var t_estado := 0.0
var _fuente: Font = load("res://imagenes/fuente.ttf")
var _iconos := {}
var _avisos: Array = []                # [texto, color, s que quedan]
var _cartel: Array = []
var _acierto := 0.0
var _golpe := 0.0
var _desde := Vector3.ZERO
var _t := 0.0


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	for clave in Ajustes.POWERUPS:
		_iconos[clave] = load("res://imagenes/icono_%s.png" % clave)


func _process(dt: float) -> void:
	_t += dt
	t_estado += dt
	if juego.estado != Juego.PAUSA:
		_acierto -= dt
		_golpe -= dt
		for a in _avisos:
			a[2] -= dt
		_avisos = _avisos.filter(func(a): return a[2] > 0.0)
		if _cartel:
			_cartel[2] -= dt
			if _cartel[2] <= 0.0:
				_cartel = []
	queue_redraw()


func avisar(texto: String, color: Color) -> void:
	_avisos.push_front([texto, color, 2.0])
	if _avisos.size() > 4:
		_avisos.pop_back()


func anunciar(titulo: String, detalle: String) -> void:
	_cartel = [titulo, detalle, 3.6]


func marcar_acierto() -> void:
	_acierto = 0.13


func golpe(desde: Vector3) -> void:
	_golpe = 0.7
	_desde = desde


# ============================================================================
# Dibujo
# ============================================================================
func _draw() -> void:
	var medio := size / 2.0
	if _golpe > 0.0:
		_dibujar_golpe(medio)
	_panel_jugador()
	_panel_powerups()
	_texto("XP: %d" % juego.xp, 26, DORADO, Vector2(medio.x, 36))
	for i in _avisos.size():
		_texto(_avisos[i][0], 20, Color(_avisos[i][1], minf(1.0, _avisos[i][2] * 2.0)), Vector2(medio.x, 70 + i * 26))
	if juego.estado == Juego.JUGANDO:
		_mira(medio)
		_flechas(medio)
	_del_modo(medio)
	if _cartel and juego.estado == Juego.JUGANDO:
		_texto(_cartel[0], 64, DORADO, Vector2(medio.x, 250))
		_texto(_cartel[1], 26, Color.WHITE, Vector2(medio.x, 300))
	match juego.estado:
		Juego.PAUSA:
			_velo(0.6)
			_panel(Rect2(medio - Vector2(330, 330), Vector2(660, 700)), CIAN)
			_texto("PAUSA", 60, DORADO, medio + Vector2(0, -250))
			_texto("Enter o clic: continuar", 26, Color.WHITE, medio + Vector2(0, -190))
			_texto(_texto_reintentar(), 26, Color.WHITE, medio + Vector2(0, -150))
			_texto("T: volver al menú", 26, Color.WHITE, medio + Vector2(0, -110))
			_dibujar_volumenes(medio + Vector2(-280, -55))
			_texto(_resumen(), 22, ENERGIA, medio + Vector2(0, 335))
		Juego.DERROTA:
			draw_rect(Rect2(Vector2.ZERO, size), Color(0.12, 0.0, 0.02, minf(0.6, t_estado)))
			_texto("HAS MUERTO", 90, Color8(226, 40, 48), medio + Vector2(0, -70))
			_texto(_resumen(), 30, DORADO, medio)
			_dibujar_derrota(medio)
			if fmod(_t, 1.0) < 0.65:
				_texto("Enter o R: volver a intentar     T: menú", 26, Color.WHITE, medio + Vector2(0, 120))


# ============================================================================
# Volúmenes y lado de la cámara: en la pausa y en el menú
# ============================================================================
var _canal := 0
var _donde_volumen := Vector2.ZERO


func _barra_volumen(i: int) -> Rect2:
	return Rect2(_donde_volumen + Vector2(210, 8 + i * 50), Vector2(290, 28))


func _dibujar_volumenes(lugar: Vector2) -> void:
	_donde_volumen = lugar
	var canales := Sonido.NOMBRES.keys()
	for i in canales.size():
		var v := Sonido.volumen(canales[i])
		var r := _barra_volumen(i)
		var color := DORADO if i == _canal else Color.WHITE
		_texto(Sonido.NOMBRES[canales[i]], 22, color, Vector2(lugar.x, r.position.y + 22), HORIZONTAL_ALIGNMENT_LEFT)
		for k in 10:
			draw_rect(Rect2(r.position + Vector2(k * 29, 0), Vector2(25, 28)), (color if i == _canal else CIAN) if k < roundi(v * 10.0) else VACIO)
		_texto("%d" % roundi(v * 100.0), 20, color, Vector2(r.end.x + 14, r.position.y + 22), HORIZONTAL_ALIGNMENT_LEFT)
	var esta := _canal == canales.size()
	var fila := _barra_volumen(canales.size())
	_texto("CÁMARA", 22, DORADO if esta else Color.WHITE, Vector2(lugar.x, fila.position.y + 22), HORIZONTAL_ALIGNMENT_LEFT)
	for i in 2:
		var r := Rect2(fila.position + Vector2(i * 145, 0), Vector2(141, 28))
		var puesta := (i == 0) == (Jugador.lado_camara < 0.0)
		draw_rect(r, (DORADO if esta else CIAN) if puesta else VACIO)
		_texto(["izquierda", "derecha"][i], 18, Color.WHITE if puesta else GRIS, r.get_center() + Vector2(0, 6))
	_texto("W / S: elegir    A / D o mouse: cambiar", 17, GRIS, lugar + Vector2(280, 328))


func _poner_camara(izquierda: bool) -> void:
	if izquierda != (Jugador.lado_camara < 0.0):
		Jugador.cambiar_hombro()


## Devuelve true si la tecla o el clic eran para los volúmenes o la cámara.
func volumen_con(evento: InputEvent) -> bool:
	var canales := Sonido.NOMBRES.keys()
	var apretado: bool = evento is InputEventMouseButton and evento.pressed and evento.button_index == MOUSE_BUTTON_LEFT
	if apretado or (evento is InputEventMouseMotion and evento.button_mask & MOUSE_BUTTON_MASK_LEFT):
		var p := get_local_mouse_position()
		for i in canales.size():
			var r := _barra_volumen(i).grow_individual(18, 8, 8, 8)
			if r.has_point(p):
				_canal = i
				Sonido.cambiar_volumen(canales[i], ceilf((p.x - r.position.x - 18.0) / 29.0) / 10.0)
				return true
		var camara := _barra_volumen(canales.size())
		if camara.has_point(p):
			_canal = canales.size()
			_poner_camara(p.x < camara.get_center().x)
			return true
		return false
	if evento.is_action_pressed("adelante") or evento.is_action_pressed("arriba"):
		_canal = posmod(_canal - 1, canales.size() + 1)
	elif evento.is_action_pressed("atras") or evento.is_action_pressed("abajo"):
		_canal = posmod(_canal + 1, canales.size() + 1)
	elif evento.is_action_pressed("izquierda") or evento.is_action_pressed("ui_left") or evento.is_action_pressed("derecha") or evento.is_action_pressed("ui_right"):
		var sube := evento.is_action_pressed("derecha") or evento.is_action_pressed("ui_right")
		if _canal == canales.size():
			_poner_camara(not sube)
		else:
			Sonido.cambiar_volumen(canales[_canal], Sonido.volumen(canales[_canal]) + (0.1 if sube else -0.1))
	else:
		return false
	if Sonido.actual:
		Sonido.actual.sonar(["cosas/mover"], -4.0)
	return true


## Lo propio de cada modo, en hud_arcade.gd y hud_historia.gd.
func _del_modo(_medio: Vector2) -> void:
	pass


func _dibujar_derrota(_medio: Vector2) -> void:
	pass


func _resumen() -> String:
	return "%d bajas  -  %d XP" % [juego.bajas, juego.xp]


func _texto_reintentar() -> String:
	return "R: reiniciar"


func _velo(alfa: float) -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color(0, 0.04, 0.06, alfa))


func _panel_jugador() -> void:
	var j := juego.jugador
	_panel(Rect2(12, 8, 520, 138), CIAN)
	_cara(j.clave, Rect2(26, 22, 110, 110))
	_texto(j.datos.nombre, 20, j.datos.color, Vector2(152, 40), HORIZONTAL_ALIGNMENT_LEFT)
	_texto("%d/%d" % [ceili(j.vida), int(j.vida_max)], 20, Color.WHITE, Vector2(514, 40), HORIZONTAL_ALIGNMENT_RIGHT)
	var critica := j.vida <= Ajustes.VIDA_CRITICA and fmod(_t, 0.4) < 0.2
	draw_rect(Rect2(152, 50, 362, 22), VACIO)
	draw_rect(Rect2(155, 53, 356 * j.vida / j.vida_max, 16), Color8(255, 122, 116) if critica else Color8(226, 40, 48))
	draw_rect(Rect2(155, 53, 356 * j.vida / j.vida_max, 3), Color8(255, 122, 116))
	var partes := int(j.vida_max / 10.0)
	for i in range(1, partes):
		draw_rect(Rect2(154 + 356.0 / partes * i, 53, 2, 16), VACIO)
	var llena := j.energia >= Ajustes.ENERGIA_MAX
	draw_rect(Rect2(152, 78, 362, 18), VACIO)
	draw_rect(Rect2(155, 81, 356 * j.energia / Ajustes.ENERGIA_MAX, 12),
		Color.WHITE if llena and fmod(_t, 0.34) < 0.17 else ENERGIA if llena else CIAN)
	_texto("E: " + j.datos.especial, 17, ENERGIA if llena else GRIS, Vector2(152, 122), HORIZONTAL_ALIGNMENT_LEFT)
	var listo := 1.0 - j.espera_esquive / Ajustes.ESQUIVE_ESPERA
	draw_rect(Rect2(352, 104, 162, 6), VACIO)
	draw_rect(Rect2(352, 104, 162 * listo, 6), Color8(140, 255, 150))
	_texto("ESPACIO: ESQUIVE", 14, Color8(140, 255, 150) if listo >= 1.0 else GRIS, Vector2(514, 128), HORIZONTAL_ALIGNMENT_RIGHT)


func _panel_powerups() -> void:
	var x := size.x - 324
	_panel(Rect2(x, 8, 292, 82), CIAN)
	var i := 0
	for clave: String in _iconos:
		var resta: float = juego.jugador.efectos.get(clave, 0.0)
		var se_ve := resta > 3.0 or (resta > 0.0 and fmod(resta, 0.4) < 0.2)
		draw_texture_rect(_iconos[clave], Rect2(x + 24 + i * 92, 18, 62, 62), false, Color.WHITE if se_ve else Color(0.6, 0.68, 0.75, 0.6))
		i += 1


func _mira(c: Vector2) -> void:
	var abre := 9.0 + juego.jugador.modelo.retroceso * 8.0
	for d in [Vector2.UP, Vector2.DOWN, Vector2.LEFT, Vector2.RIGHT]:
		var p: Vector2 = c + d * abre
		var t := Vector2(4, 12) if d.x == 0 else Vector2(12, 4)
		draw_rect(Rect2(p + d * 6 - t / 2 - Vector2(1, 1), t + Vector2(2, 2)), Color(0, 0, 0, 0.5))
		draw_rect(Rect2(p + d * 6 - t / 2, t), ENERGIA)
	draw_rect(Rect2(c - Vector2(2, 2), Vector2(4, 4)), Color.WHITE)
	if _acierto > 0.0:
		for d in [Vector2(1, 1), Vector2(-1, 1), Vector2(1, -1), Vector2(-1, -1)]:
			draw_line(c + d * 9, c + d * 19, DORADO, 4.0)


## Una flecha en el borde de la mira por cada enemigo que está fuera de la vista.
func _flechas(c: Vector2) -> void:
	var cam := juego.jugador.camara
	for e: Enemigo in juego.enemigos():
		if cam.is_position_in_frustum(e.centro()):
			continue
		var d := _direccion(e.global_position)
		var p := c + d * 210.0
		var lado := d.orthogonal() * 13.0
		draw_colored_polygon(PackedVector2Array([p + d * 20.0, p + lado, p - lado]), Color(e.datos.color, 0.85))


## Hacia dónde queda un punto, visto desde arriba y con la cámara mirando al norte.
func _direccion(punto: Vector3) -> Vector2:
	var d := (punto - juego.jugador.global_position).rotated(Vector3.UP, -juego.jugador.giro)
	return Vector2(d.x, d.z).normalized()


func _dibujar_golpe(c: Vector2) -> void:
	var a := _golpe / 0.7
	for i in 5:
		draw_rect(Rect2(Vector2.ONE * i * 16.0, size - Vector2.ONE * i * 32.0), Color(0.9, 0.05, 0.08, a * (0.42 - i * 0.08)), false, 16.0)
	var ang := _direccion(_desde).angle()
	draw_arc(c, 150.0, ang - 0.4, ang + 0.4, 12, Color(1.0, 0.2, 0.15, a), 12.0)


## Retrato con marco. Los que no tienen dibujo propio salen con la foto de su modelo vóxel (retratos.gd).
func _cara(quien: String, r: Rect2) -> void:
	draw_rect(r.grow(-3), Color8(6, 44, 54))
	var foto := Retratos.de(quien)
	if not foto.is_empty():
		draw_texture_rect_region(foto[0], r.grow(-4), foto[1])
	_marco(r, Retratos.color(quien))


func _panel(r: Rect2, color: Color) -> void:
	draw_rect(r.grow(-6), FONDO)
	_marco(r, color)


## Borde con las esquinas escalonadas, como dibujado con píxeles grandes.
func _marco(r: Rect2, color: Color) -> void:
	var g := 4.0
	var e := 12.0
	for y in [r.position.y, r.end.y - g]:
		draw_rect(Rect2(r.position.x + e, y, r.size.x - 2 * e, g), color)
	for x in [r.position.x, r.end.x - g]:
		draw_rect(Rect2(x, r.position.y + e, g, r.size.y - 2 * e), color)
	for x in [r.position.x + 5, r.end.x - 11]:
		for y in [r.position.y + 5, r.end.y - 11]:
			draw_rect(Rect2(x, y, 6, 6), color)


## `donde`: línea de base del texto; centrado, o contra ese punto si se pide otra alineación.
func _texto(texto: String, tam: int, color: Color, donde: Vector2, lado := HORIZONTAL_ALIGNMENT_CENTER) -> void:
	var ancho := _fuente.get_string_size(texto, HORIZONTAL_ALIGNMENT_LEFT, -1, tam).x
	if lado == HORIZONTAL_ALIGNMENT_CENTER:
		donde.x -= ancho / 2.0
	elif lado == HORIZONTAL_ALIGNMENT_RIGHT:
		donde.x -= ancho
	draw_string(_fuente, donde + Vector2(2, 2), texto, HORIZONTAL_ALIGNMENT_LEFT, -1, tam, Color(0, 0, 0, color.a * 0.7))
	draw_string(_fuente, donde, texto, HORIZONTAL_ALIGNMENT_LEFT, -1, tam, color)
