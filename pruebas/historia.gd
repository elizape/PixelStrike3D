extends "res://pruebas/base.gd"
## Un jugador automático juega un capítulo: va adonde marca el rombo, usa lo que haya y pelea.
## godot --headless --path . --fixed-fps 60 -s pruebas/historia.gd -- capítulo [tramo inicial] [semilla] [carpeta para capturas] [intro]
## Con ARMA=escopeta adelante, todos llevan esa arma de la tienda.

var juego: Historia
var _t_e := 0.0
var _antes := Vector3.ZERO
var _t_antes := 0.0
var _desvio := 0.0
var _signo := 1.0
var _quieto := 0.0                       # s sin avanzar en el objetivo
var _t_calculo := 0.0
var _rumbo := Vector3.ZERO


func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	juego = Principal.capitulo_nuevo(int(args[0]))
	juego.tramo = int(args[1]) if args.size() > 1 else 0
	var inicial := juego.tramo
	seed(int(args[2]) if args.size() > 2 else 1)
	carpeta = args[3] if args.size() > 3 else ""
	juego.con_intro = args.size() > 4
	juego.guardar = false
	if OS.get_environment("ARMA"):                        # todos con esa arma de la tienda
		for q: String in Ajustes.PERSONAJES:
			juego.armas[q] = OS.get_environment("ARMA")
	root.add_child(juego)
	await process_frame
	juego.jugador.bot = mando
	if carpeta:
		RenderingServer.render_loop_enabled = false
	var curas := 0
	var golpes := 0
	var vida := 100.0
	var tipos := {}
	var proxima := 0.0
	var salir := InputEventAction.new()
	salir.action = "ui_accept"
	salir.pressed = true
	var t_linea := 0.0
	var clave := ""
	var t_tramo := 0.0
	var tramo := juego.tramo
	var solo := OS.get_environment("SOLO") != "" and carpeta != ""      # en las capturas alcanza con un tramo
	while t < 900.0 and not (solo and juego.tramo != inicial) and juego.estado != Juego.VICTORIA:
		await physics_frame
		await process_frame
		t += 1.0 / 60.0
		t_linea += 1.0 / 60.0
		if juego.jugador.bot != mando:                  # cambió de personaje
			juego.jugador.bot = mando
		if juego.estado == Juego.HACKEO:
			if t_linea > 0.25:
				t_linea = 0.0
				if juego.hackeo.indice == 2:
					await foto("t%d_%03d_hackeo" % [juego.tramo, int(t)])
				juego.hackeo.apretar(juego.hackeo.secuencia[juego.hackeo.indice])
				if juego.hackeo.completo():
					juego.hackeo_listo.emit()
			continue
		if juego.estado == Juego.IMPULSO:
			if t_linea > 1.2:
				t_linea = 0.0
				await foto("t%d_%03d_impulso" % [juego.tramo, int(t)])
				var freno := OS.get_environment("FRENO")
				juego.impulso_listo.emit(freno == "1" if freno else randf() < 0.5)
			continue
		if juego.estado in [Juego.DIALOGO, Juego.CINE]:
			if t_linea > (1.4 if juego.estado == Juego.DIALOGO or not carpeta else 2.6):
				if carpeta and not (juego.estado == Juego.DIALOGO and juego.hud.linea_completa() == false):
					await foto("t%d_%03d_dialogo" % [juego.tramo, int(t)])
				juego._entrada(salir)
				t_linea = 0.0
			continue
		for e in juego.enemigos():
			tipos[e.tipo] = true
		var v := juego.jugador.vida
		if v < vida:
			golpes += 1
		if v < 35.0:
			juego.jugador.vida = juego.jugador.vida_max
			curas += 1
		vida = juego.jugador.vida
		if carpeta and t > proxima:
			proxima = t + 9.0
			await foto("t%d_%03d" % [juego.tramo, int(t)])
		if juego.tramo != tramo:
			print("  tramo %d: %d s" % [tramo, int(t - t_tramo)])
			tramo = juego.tramo
			t_tramo = t
		var ahora := "%d %s %s %s" % [juego.tramo, juego.objetivo, juego.quedan(), juego.jefe.vida if is_instance_valid(juego.jefe) else 0.0]
		_quieto = 0.0 if ahora != clave else _quieto + 1.0 / 60.0
		clave = ahora
		if _quieto > 60.0:
			revisar(false, "trabado en el tramo %d, en %s; objetivo: %s; marca %s; quedan %s" % [juego.tramo, juego.jugador.global_position.round(), juego.objetivo, juego.marca,
				juego.enemigos().map(func(e): return [e.tipo, e.global_position.round(), e.dormido])])
			await foto("trabado")
			break
	print("  tramo %d: %d s" % [tramo, int(t - t_tramo)])
	print("capítulo %s desde el tramo %d: %d s, bajas %d, golpes %d, curas %d, tipos %s, hechos %s" % [args[0], inicial, int(t), juego.bajas, golpes, curas, tipos.keys(), juego.hechos.keys()])
	revisar(solo or juego.estado == Juego.VICTORIA, "termina el capítulo")
	await esperar(100)
	await foto("victoria")
	terminar()


func mando() -> Dictionary:
	var j := juego.jugador
	var m := {mover = Vector2.ZERO, disparar = false, apuntar = false, esquivar = false, especial = false}
	_t_e -= 1.0 / 60.0
	if j.nave:
		return _volar(m)
	if j.montura:
		return _montar(m)
	if juego.orden() and _t_e <= 0.0:
		_t_e = 1.0
		juego.dar_orden()
	if juego.numero > 9 and juego.argolla():
		m.gancho = true
	var peleando := pelear(juego, m) or _romper(m)
	m.especial = m.especial and juego.usable() == null
	var u := juego.usable()
	if u and _t_e <= 0.0 and (u.una_vez or u.usos == 0 or juego.marca != null and u.global_position.distance_to(juego.marca) < 3.5) and (juego.marca == null or u.global_position.distance_to(juego.marca) < 3.5 or not peleando):
		m.especial = true
		_t_e = 1.0
	if juego.has_method("mando_bot") and juego.call("mando_bot", self, m):
		return m
	var destino = juego.marca
	if destino == null and juego.enemigos() and not peleando:
		var cerca: Array = juego.enemigos()
		cerca.sort_custom(func(a, b): return a.global_position.distance_to(j.global_position) < b.global_position.distance_to(j.global_position))
		destino = cerca[0].global_position
	if peleando:                                          # se mueve de costado mientras tira
		var d: float = j.global_position.distance_to(destino) if destino != null else 0.0
		m.esquivar = fmod(t, 2.2) < 0.02
		if juego.jefe or d < 9.0 or fmod(t, 6.0) < 3.0:
			m.mover = Vector2(sin(t * 1.9), 0.25 * sin(t * 0.7))
			return m
	if destino != null and (j.global_position.distance_to(destino) > 0.9):
		_ir(m, destino)
	return m


## Le tira a lo que haya que romper, si lo ve.
func _romper(m: Dictionary) -> bool:
	var j := juego.jugador
	var cerca: Node3D = null
	for b: Node3D in juego.blancos():
		if b.global_position.distance_to(j.global_position) > 26.0:
			continue
		var rayo := PhysicsRayQueryParameters3D.create(j.global_position + Vector3.UP * 1.4, b.centro(), Bala.MUNDO)
		var choque := j.get_world_3d().direct_space_state.intersect_ray(rayo)
		if (choque.is_empty() or choque.collider == b) and (cerca == null or b.global_position.distance_to(j.global_position) < cerca.global_position.distance_to(j.global_position)):
			cerca = b
	if cerca == null:
		return false
	apuntar(cerca.centro())
	m.disparar = true
	return true


func apuntar(a: Vector3) -> void:
	var j := juego.jugador
	var d := a - j.camara.global_position
	j.giro = lerp_angle(j.giro, atan2(-d.x, -d.z), 0.12)
	j.altura = lerpf(j.altura, atan2(d.y, Vector2(d.x, d.z).length()), 0.2)


func _ir(m: Dictionary, a: Vector3) -> void:
	var j := juego.jugador
	_t_calculo -= 1.0 / 60.0
	if _t_calculo <= 0.0:
		_t_calculo = 0.15
		_rumbo = juego.rumbo_a(j.global_position, a)
	var d := _rumbo
	if not m.disparar:
		j.giro = lerp_angle(j.giro, atan2(-d.x, -d.z), 0.12)
		j.altura = lerpf(j.altura, -0.12, 0.05)
	_t_antes += 1.0 / 60.0
	if _t_antes > 1.0:                                    # se trabó contra algo: prueba de costado
		if j.global_position.distance_to(_antes) < 0.6:
			_desvio = 0.6
			_signo = -_signo
		_antes = j.global_position
		_t_antes = 0.0
	_desvio -= 1.0 / 60.0
	d = d.rotated(Vector3.UP, -j.giro + (1.6 * _signo if _desvio > 0.0 else 0.0))
	m.mover = Vector2(d.x, d.z).normalized()


## Montado: esquiva los estorbos que vienen y salta los que cruzan todo el camino.
func _montar(m: Dictionary) -> Dictionary:
	pelear(juego, m)
	var p := juego.jugador.montura
	for e: Array in p.estorbos:
		var falta: float = e[0] - p.avance
		if falta > 0.0 and falta < 14.0 and absf(e[1] - p.costado) < e[3] + 1.2:
			if e[3] > 3.0:
				m.esquivar = falta < 5.0
			else:
				m.mover.x = 1.0 if e[1] < 0.0 or p.costado > e[1] and p.costado < Montura.ANCHO - 0.4 else -1.0
			break
	return m


## En la nave: le tira al más cercano y se corre de lo que le viene encima.
func _volar(m: Dictionary) -> Dictionary:
	pelear(juego, m)
	var j := juego.jugador
	m.mover = Vector2(sin(t * 0.8), cos(t * 1.1)) * 0.6
	for n in juego.mundo.get_children():
		if (n is Bala and not n.del_jugador) or (n is Enemigo and n.tipo == "asteroide"):
			var d: Vector3 = n.global_position - j.global_position
			if d.z > -22.0 and d.z < 2.0 and Vector2(d.x, d.y).length() < 4.0:
				m.mover = Vector2(-signf(d.x), signf(d.y))
				m.esquivar = d.z > -8.0
	return m
