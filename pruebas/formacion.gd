extends "res://pruebas/base.gd"
## Antes de cada diálogo todos van a su lugar, parados y mirándose, los agarre como los agarre.
## godot --headless --path . --fixed-fps 60 -s pruebas/formacion.gd -- [carpeta para capturas, con ventana]

var mando := {mover = Vector2.ZERO, disparar = false, apuntar = false, esquivar = false, especial = false}


func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	carpeta = args[0] if args.size() > 0 else ""
	await _con_equipo()
	await _con_otro()
	terminar()


func _abrir(numero: int) -> Historia:
	var h := Principal.capitulo_nuevo(numero)
	h.con_intro = false
	h.guardar = false
	root.add_child(h)
	await esperar(10)
	h._cerrar_dialogo()
	await esperar(5)
	for e in h.enemigos():
		e.free()
	h.jugador.bot = func(): return mando
	return h


## Lo agarra corriendo y a mitad de una vuelta carnero.
func _desordenar(h: Historia, giro: float) -> void:
	h.jugador.giro = giro
	h.jugador.espera_esquive = 0.0
	mando.mover = Vector2(1, 0.4)
	await esperar(6)
	mando.esquivar = true
	await esperar(1)
	mando.esquivar = false
	await esperar(8)
	mando.mover = Vector2.ZERO


func _mira(quien: Node3D, a: Vector3) -> bool:
	var m: Modelo = quien.modelo if not quien is Modelo else quien
	var d := (a - m.global_position) * Vector3(1, 0, 1)
	return d.normalized().dot(-m.global_basis.z.normalized()) > 0.97


func _parado(m: Modelo) -> bool:
	return m.ovillo == 0.0 and m.eje.rotation.length() < 0.01 and absf(m.eje.position.y - 0.95) < 0.01


func _con_equipo() -> void:
	var h := await _abrir(3)
	var j := h.jugador
	var jade: Aliado = h.acompanar("jade")
	var poses := []
	for giro: float in [0.0, 2.0, 4.0]:
		var punto := Vector3(0, 12.05, 60)
		j.global_position = punto + Vector3(1.5, 0, 1.0)
		jade.global_position = punto + Vector3(-3, 0, 6)
		await esperar(5)
		await _desordenar(h, giro)
		revisar(not _parado(j.modelo), "lo agarra a mitad de la vuelta")
		h.llegar(punto, 9.0)
		await process_frame
		h.hablar([["jade", "Una línea bastante larga para probar cómo quedan."], ["byte", "Quedamos bien parados."]])
		await foto("equipo_%d" % poses.size())
		revisar(h.estado == Juego.DIALOGO and _parado(j.modelo) and j.esquivando == 0.0, "queda derecho y quieto")
		revisar(Vector2(j.global_position.x - punto.x, j.global_position.z - punto.z).length() < 0.05, "en el punto de llegada")
		var d := j.global_position.distance_to(jade.global_position)
		revisar(d > 1.4 and d < 3.2, "Jade al lado (%.1f m)" % d)
		revisar((j.global_position - jade.global_position).normalized().dot(-jade.modelo.global_basis.z.normalized()) > 0.3, "Jade mira hacia la ronda")
		poses.append((jade.global_position - j.global_position).rotated(Vector3.UP, -j.giro))
		h._cerrar_dialogo()
		await esperar(5)
	revisar(poses.all(func(p): return p.distance_to(poses[0]) < 0.1), "siempre la misma formación")
	h.queue_free()
	paused = false
	await esperar(3)


func _con_otro() -> void:
	var h := await _abrir(1)
	var j := h.jugador
	var aca := Vector3(3, 6.05, 66)
	var v := Gente.Vecino.crear(h, "civil_1", aca + Vector3(0, 0, -3), 90, func(): pass)
	for giro: float in [0.0, 3.0]:
		j.global_position = aca
		await esperar(3)
		await _desordenar(h, giro)
		h.mirarse(v)
		h.hablar([["civil_1", "¿Me hablás a mí?"], ["byte", "Te estoy mirando."]])
		await foto("vecino_%d" % int(giro))
		revisar(_parado(j.modelo) and _mira(j, v.global_position), "mira al vecino, derecho")
		revisar(_mira(v, j.global_position), "el vecino lo mira")
		revisar(_mira(j, j.global_position + Vector3.FORWARD.rotated(Vector3.UP, j.giro)), "la cámara queda detrás de él al terminar")
		revisar(j.global_position.distance_to(v.global_position) > 1.5, "no quedan encimados")
		h._cerrar_dialogo()
		await esperar(5)
	h.queue_free()
	await esperar(3)
