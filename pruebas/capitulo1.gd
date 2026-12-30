extends "res://pruebas/base.gd"
## Un jugador automático recorre el capítulo 1 de punta a punta.
## godot --headless --path . --fixed-fps 60 -s pruebas/capitulo1.gd -- [tramo inicial] [semilla] [carpeta para capturas]

## Camino de cada tramo. "usar" aprieta E ahí; "limpio" espera a que no queden enemigos.
const CAMINOS := [
	[Vector3(1, 6, 66), Vector3(1.2, 6, 59.5), Vector3(5, 6, 56.5), Vector3(4.5, 6, 50), Vector3(2.5, 6, 45), "limpio", Vector3(2.5, 6, 33), Vector3(0, 6, 26), Vector3(0, 0, 3)],
	[Vector3(-12, 0, 3), Vector3(-12, 0, 27), "limpio", Vector3(-3, 0, 33.5), Vector3(-3, 0, 35), "usar", Vector3(10, 0, 29), Vector3(11, 0, 20), Vector3(26, 0, 22.5),
		Vector3(26, 5, 1), Vector3(27, 5, -6), Vector3(28.6, 5, -9), "usar", Vector3(27, 5, -1), Vector3(26, 5, 1.5), Vector3(26, 0, 22.5), Vector3(12.8, 0, 19), Vector3(12.3, 0, 7), Vector3(9, 0, 1),
		Vector3(-10, 0, -1), Vector3(-20, 0, -1), Vector3(-22, 0, -3.5), "usar", Vector3(-21.5, 0, -8), Vector3(-29.2, 0, -7.6), "usar", Vector3(-21.5, 0, -8), Vector3(-20, 0, -1),
		"limpio", Vector3(5.5, 0, -2), Vector3(5, 0, -20), Vector3(5.5, 0, -23.5), "usar", Vector3(0, 0, -23.5), Vector3(0, 0, -27), Vector3(0, -7, -46.5)],
	[Vector3(5.3, -7, -52.5), Vector3(5.3, -7, -64), "limpio", Vector3(-9, -7, -64), Vector3(-14, -7, -60), Vector3(-15, -7, -58.5), "limpio", Vector3(-22, -7, -58), "limpio",
		Vector3(-36, -7, -58), "limpio", Vector3(-36, -7, -67), Vector3(-36, 0, -92)],
	[Vector3(-40, 0, -94), Vector3(-40, 0, -101), Vector3(-40, 0, -106)],
]

var juego: Capitulo1
var paso := 0
var caminando := -1                    # tramo cuyo camino se está siguiendo
var _t_paso := 0.0
var _t_e := 0.0
var _limpio := 0.0
var _antes := Vector3.ZERO
var _t_antes := 0.0
var _desvio := 0.0
var fotos := {}


func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	juego = Capitulo1.new()
	juego.tramo = int(args[0]) if args.size() > 0 else 0
	seed(int(args[1]) if args.size() > 1 else 1)
	carpeta = args[2] if args.size() > 2 else ""
	juego.guardar = false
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
	while t < 420.0 and juego.estado != Juego.VICTORIA:
		await physics_frame
		await process_frame
		t += 1.0 / 60.0
		t_linea += 1.0 / 60.0
		if juego.estado in [Juego.DIALOGO, Juego.CINE]:
			if t_linea > 1.4:
				if not (juego.estado == Juego.DIALOGO and juego.hud.linea_completa() == false):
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
			juego.jugador.vida = 100.0
			curas += 1
		vida = juego.jugador.vida
		if carpeta and t > proxima:
			proxima = t + 6.0
			await foto("t%d_%03d" % [juego.tramo, int(t)])
		if juego.jefe:
			_t_paso = 0.0
		if _t_paso > 50.0:
			revisar(false, "trabado en el tramo %d, paso %d, en %s; objetivo: %s; quedan %s" % [juego.tramo, paso, juego.jugador.global_position, juego.objetivo,
				juego.enemigos().map(func(e): return [e.tipo, e.global_position.round(), e.dormido])])
			break
	print("%d s, bajas %d, golpes %d, curas %d, cristales %d, chapas %d, tipos %s, hechos %s" % [int(t), juego.bajas, golpes, curas, juego.cristales, juego.chapas, tipos.keys(), juego.hechos.keys()])
	revisar(juego.estado == Juego.VICTORIA, "termina el capítulo")
	await esperar(100)
	await foto("victoria")
	terminar()


func mando() -> Dictionary:
	var j := juego.jugador
	var m := {mover = Vector2.ZERO, disparar = false, apuntar = false, esquivar = false, especial = false}
	if juego.tramo != caminando:
		caminando = juego.tramo
		paso = 0
		_t_paso = 0.0
	var peleando := pelear(juego, m)
	m.especial = false
	_t_paso += 1.0 / 60.0
	_t_e -= 1.0 / 60.0
	_limpio = 0.0 if juego.quedan() > 0 and peleando else _limpio + 1.0 / 60.0
	var camino: Array = CAMINOS[juego.tramo]
	if peleando:                                          # se mueve de costado mientras tira
		m.mover = Vector2(sin(t * 1.9), 0) * 0.7
		m.esquivar = fmod(t, 3.0) < 0.02
		if juego.jefe == null and _t_paso < 30.0:
			return m
	if paso >= camino.size():
		if not peleando:
			_ir(m, camino[-1] + Vector3(sin(t * 0.3) * 6, 0, cos(t * 0.3) * 6 + 2))
		return m
	var que = camino[paso]
	if que is String and que == "limpio":
		if _limpio > 1.0:
			_avanzar()
	elif que is String:
		var u := juego.usable()
		if u and _t_e <= 0.0:
			m.especial = true
			_t_e = 1.0
			_avanzar()
	else:
		_ir(m, que)
		if j.global_position.distance_to(que) < 1.3:
			_avanzar()
	return m


func _avanzar() -> void:
	paso += 1
	_t_paso = 0.0


func _ir(m: Dictionary, a: Vector3) -> void:
	var j := juego.jugador
	var d := a - j.global_position
	if not m.disparar:
		j.giro = lerp_angle(j.giro, atan2(-d.x, -d.z), 0.1)
		j.altura = lerpf(j.altura, -0.12, 0.05)
	if d.y > 1.5 and Vector2(d.x, d.z).length() < 4.0 and paso > 0 and camino_vuelve():      # se cayó de una rampa
		paso -= 1
	_t_antes += 1.0 / 60.0
	if _t_antes > 1.0:                                    # se trabó contra algo: prueba de costado
		if j.global_position.distance_to(_antes) < 0.6:
			_desvio = 0.8
		_antes = j.global_position
		_t_antes = 0.0
	_desvio -= 1.0 / 60.0
	d = d.rotated(Vector3.UP, -j.giro + (1.6 if _desvio > 0.0 else 0.0))
	m.mover = Vector2(d.x, d.z).normalized()


func camino_vuelve() -> bool:
	return CAMINOS[juego.tramo][paso - 1] is Vector3
