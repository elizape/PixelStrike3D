class_name Capitulo14
extends Historia
## Capítulo 14: El que cuenta. El discurso, la subida, el Rey Malgar y Brandt. Final de la Parte 3.

const CUATRO := ["byte", "jade", "bellum", "ferox"]

var mapa: Mapa14
var cubren: Array = []                   # quién quedó en cada puerta


func _init() -> void:
	numero = 14
	con_escala = 10
	musica = "musica_ciudad"
	nombre = "El que cuenta"
	fondo = -12.0
	tramos = [_altavoces, _subida, _trono]
	inicios = [[Vector3(0, 0.05, 32), 0.0], [Vector3(0, 0.05, -30), 0.0], [Vector3(0, 24.05, -163), 0.0]]


func _escenario() -> Node3D:
	mapa = Mapa14.new()
	return mapa


# ============================================================================
# La verdad
# ============================================================================
func _altavoces() -> void:
	formar_equipo(CUATRO)
	corazones([Vector3(-27, 0, 16), Vector3(27, 0, 20), Vector3(28, 8, -4)])
	cristales_en([Vector3(-27, 0, -10), Vector3(26, 0, -14), Vector3(28, 8, 12), Vector3(-18, 0, 32), Vector3(18, 0, 32)])
	barriles([Vector3(-10, 0, 4), Vector3(8, 0, 12), Vector3(-20, 0, -14), Vector3(14, 0, 26)])
	var parados: Array = []                                    # Klein y Brandt acompañan hasta la tribuna
	for x in [["klein", Vector3(-3.4, 0.05, 27.5)], ["brandt", Vector3(-4.6, 0.05, 28.4)]]:
		var m := Modelo.new(x[0])
		m.position = x[1]
		m.rotation.y = -2.5
		mundo.add_child(m)
		m.desarmar()
		actores[x[0]] = m
		parados.append(m)
	await hablar([
		["klein", "Necesito que me escuche toda la ciudad. En campaña uso cuarenta altavoces."],
		["jade", "Hay tres. Están apagados."],
		["klein", "Con tres alcanza. Esta vez no hay que repetirlo."],
		["byte", "Presidente, ¿está seguro? Si sube ahí, lo ve todo el mundo."],
		["klein", "Hunter, es lo único que sé hacer. Que por una vez sirva."]])
	for m: Modelo in parados:
		m.queue_free()
	actores.erase("klein")
	actores.erase("brandt")
	apostar([["cornudo", Vector3(-6, 0.05, -4)], ["diablillo", Vector3(-16, 0.05, 2)], ["diablillo", Vector3(-22, 0.05, 0)], ["diablillo", Vector3(-15, 0.05, 10)], ["brujo", Vector3(4, 0.05, -14)]])
	await usar_todos([[Mapa14.ALTAVOCES[0] + Vector3(1.6, 0, 0), "conectar el altavoz", func(): pass]], "Conectá el primer altavoz")
	await hackear(5, 6.0, "ALTAVOZ")
	_prender(0)
	radio("bellum", "Uno. El segundo está arriba de esa terraza.")
	await trepar([mapa.argolla], "Subí a la terraza con el gancho")
	objetivo = "Despejá la terraza"
	await oleada(["gargola", "diablillo", "diablillo", "gargola"], [Vector3(20, 8.05, -7), Vector3(28, 8.05, -7), Vector3(28, 8.05, 6)], 0.6, 4)
	await usar_todos([[Mapa14.ALTAVOCES[1] + Vector3(-1.6, 0, 0), "conectar el altavoz", func(): pass]], "Conectá el segundo altavoz")
	await hackear(6, 6.5, "ALTAVOZ")
	_prender(1)
	apoyo = null
	await mandar([{lugar = Mapa14.ALTAVOCES[2] + Vector3(0, 0, -1.8), quien = "ferox", texto = "conectá ese altavoz", radio = 24.0, tarda = 2.0, hacer = func():
		_prender(2)
		radio("ferox", "¿El cable rojo con el rojo? ¡Listo! ¡Anduvo! ¡Me dio una patada, pero anduvo!")}], "Mandá a Ferox al tercer altavoz")
	objetivo = "¡Aguantá hasta que Klein llegue a la tribuna!"
	await oleada(["diablillo", "diablillo", "cornudo", "diablillo", "brujo", "diablillo", "cornudo", "diablillo"], [Vector3(-24, 0.05, 28), Vector3(24, 0.05, 28), Vector3(-24, 0.05, -20), Vector3(26, 0.05, -20)], 0.8, 6)
	objetivo = ""
	await _discurso()


func _prender(i: int) -> void:
	sonido.sonar(["powerup"], -2.0, 0.6)
	Efectos.onda(mundo, Mapa14.ALTAVOCES[i] + Vector3.UP * 4.9, Color("ffd98a"), 14.0)
	mapa.lampara(Mapa14.ALTAVOCES[i] + Vector3.UP * 5.6, Color("ffd98a"), 14, 2.2)


func _discurso() -> void:
	sonido.poner_musica("")
	var p := Mapa14.TRIBUNA
	var e: Escenas14.Discurso = await cambiar_escena(Escenas14.Discurso.new())
	await mostrar({escena = e, segundos = 6.0, camara = [Vector3(-14, 9, 22), Vector3(0, 4, -18), Vector3(-6, 5, 10), Vector3(0, 5, -20)]})
	await mostrar({escena = e, dialogo = [
		["klein", "Osario. Buenas noches. Soy Waldo Klein. El hombre más poderoso del mundo."],
		["klein", "Mentira. Era un eslogan. Lo dije cuarenta veces en un día y por eso estoy acá."],
		["klein", "Les voy a leer una lista. No la escribí yo, así que esta vez es verdad."],
		["klein", "Ubor de Talmat. Ninna de Oriel. Varro. Dusk de Karn. Los reyes de Issil. Waldo Klein."],
		["klein", "¿Escucharon algún rey de Abaddon? Yo tampoco."],
		["klein", "El volcán pide un rey cada mil años. El de ustedes tiene tres mil. Hagan la cuenta. Yo la hice con los dedos."]]})
	await mostrar({escena = e, segundos = 4.0, camara = [p + Vector3(3, 3, -3), Vector3(0, 1, 6), p + Vector3(1.5, 2.6, -2.4), Vector3(0, 1, 4)]})
	await mostrar({escena = e, dialogo = [
		["klein", "Yo también mandé a otros en mi lugar. Muchas veces. Uno está parado acá al lado, con las manos quemadas."],
		["klein", "Eso es todo. No tengo chiste para el final."],
		["vieja", "Tres mil años. Tres mil años le llevé flores a esa piedra."],
		["vieja", "¡QUE BAJE EL REY!"]]})
	mapa.enojada = true
	sonido.poner_musica("musica_jefe")
	await mostrar({escena = e, segundos = 4.5, sonido = "explosion", cortes = [[0.0, Vector3(6, 2.2, -12), Vector3(0, 1.4, 2), Vector3(4, 1.8, -10), Vector3(0, 1.4, 2)], [2.4, Vector3(-16, 12, 18), Vector3(0, 6, -26), Vector3(-10, 14, 12), Vector3(0, 14, -30)]]})
	await mostrar({escena = e, dialogo = [
		["brandt", "Buen discurso, señor presidente."],
		["klein", "¿Se notó que me temblaban las piernas?"],
		["brandt", "Sí."],
		["byte", "El palacio está abierto. Arriba."]]})
	terminar_cine()


# ============================================================================
# La subida: en cada puerta se queda uno
# ============================================================================
func _subida() -> void:
	if equipo.size() < 4:
		formar_equipo(CUATRO)
	if mapa.multitud.is_empty():
		mapa.juntar_gente()
		mapa.enojada = true
	mapa.entrada.abrir()
	hud.fundir()
	jugador.global_position = Vector3(0, 0.05, -31)
	jugador.giro = 0.0
	jugador.reset_physics_interpolation()
	_firmes = []
	sonido.poner_musica("musica_jefe")
	corazones([Vector3(-13, 0, -64), Vector3(13, 8, -103), Vector3(-13, 16, -145)])
	cristales_en([Vector3(13, 0, -64), Vector3(-13, 8, -103), Vector3(13, 16, -145), Vector3(13, 0, -41)])
	await llegar(Vector3(0, 0, -44), 4.0, "Entrá al palacio")
	objetivo = "Primer salón: los guardias"
	await oleada(["cornudo", "diablillo", "diablillo", "diablillo", "cornudo", "gargola"], [Vector3(-12, 0.05, -62), Vector3(12, 0.05, -62), Vector3(0, 0.05, -63)], 0.8, 5)
	await _puerta(0, "Atrás nuestro viene media guardia. Alguien tiene que cerrar esta puerta y quedarse.")
	await llegar(Vector3(0, 8, -83), 3.5, "Subí")
	objetivo = "Segundo salón: el comedor"
	await oleada(["brujo", "diablillo", "diablillo", "gargola", "brujo", "diablillo", "diablillo"], [Vector3(-11, 8.05, -102), Vector3(11, 8.05, -102), Vector3(-11, 8.05, -92), Vector3(11, 8.05, -92)], 0.8, 5)
	await _puerta(1, "Otra puerta. Otro que se queda.")
	await llegar(Vector3(0, 16, -121), 3.5, "Subí")
	objetivo = "Tercer salón: la galería"
	await oleada(["cornudo", "gargola", "diablillo", "brujo", "diablillo", "cornudo"], [Vector3(0, 16.05, -143), Vector3(-11, 16.05, -141), Vector3(11, 16.05, -141)], 0.9, 5)
	await _puerta(2, "La última. Del otro lado está él.")
	await llegar(Vector3(0, 24, -162), 3.0, "Subí al trono")


## El que se queda se elige acercándose y apretando E. El que se maneja es el que sigue.
func _puerta(i: int, texto: String) -> void:
	var p: Vector3 = Mapa14.PUERTAS[i]
	await llegar(p + Vector3(0, 0, 4), 4.0, "Llegá a la puerta")
	await hablar([[jugador.clave, texto]])
	var antes := equipo
	equipo = []                                              # mientras se elige no se cambia de personaje
	var elegido := [""]
	var opciones: Array = []
	var n := 0
	for a: Aliado in aliados:
		if a.clave in cubren:
			continue
		var lugar := p + Vector3([-3.6, 3.6, 0.0][n], 0, [2.6, 2.6, 7.6][n])
		a.puesto = lugar
		var quien := a.clave
		var it := Interactivo.crear(mundo, lugar, "que %s cubra la puerta" % Retratos.nombre(quien).capitalize(), func(): elegido[0] = quien)
		it.radio = 2.6
		opciones.append(it)
		n += 1
	objetivo = "Elegí quién cubre esta puerta"
	marca = opciones[0].global_position
	await hasta(func(): return elegido[0] != "")
	marca = null
	for it: Interactivo in opciones:
		it.queue_free()
	var frases := {byte = "Vayan. Yo cuento hasta que vuelvan.", jade = "De acá no pasa nadie. Apúrense.", bellum = "Para esto escribí el capítulo doce: «Puertas».", ferox = "¿Quedarme quieto? ...Bueno. Por ustedes, sí."}
	for a: Aliado in aliados:
		if a.clave == elegido[0]:
			a.puesto = p + Vector3(0, 0, 1.2)
			mirarse(a)
		elif a.clave not in cubren:
			a.puesto = null
	await hablar([[elegido[0], frases[elegido[0]]]])
	cubren.append(elegido[0])
	reserva.erase(elegido[0])
	equipo = antes.filter(func(q): return q not in cubren)
	mapa.persianas[i].abrir()
	sonido.sonar(["powerup"], -8.0, 0.6)
	if i < 2:
		_pelea_de_atras(elegido[0], i)


func _pelea_de_atras(quien: String, i: int) -> void:
	await esperar(14.0)
	radio(quien, ["¡Acá todo bien! ¡Son como veinte! ¡Todo bien!", "¡La gente de la plaza está entrando! ¡Están de nuestro lado!"][i])


# ============================================================================
# El Rey Malgar
# ============================================================================
func _trono() -> void:
	fondo = -80.0
	var o := Mapa14.TRONO
	for p: Objetos.Persiana in mapa.persianas:
		if empezo == 2:
			p.position.y += 4.8
	if aliados.size() > 0 and equipo.size() != 1:                   # por si se reintenta desde acá
		formar_equipo([jugador.clave])
	var solo := jugador.clave
	for a: Aliado in aliados.duplicate():
		despedir(a.clave)
	equipo = []
	reserva.clear()
	jugador.vida = jugador.vida_max
	corazones([o + Vector3(-17, 0, 10), o + Vector3(17, 0, 10)])
	await llegar(o + Vector3(0, 0, 12), 5.0, "Entrá al salón del trono")
	var e := Escenas14.Trono.new()
	e.solo = solo
	await cambiar_escena(e)
	sonido.poner_musica("")
	await mostrar({escena = e, segundos = 6.0, camara = [o + Vector3(0, 9, 19), o + Vector3(0, 6, -10), o + Vector3(0, 3, 9), o + Vector3(0, 5, -12)], titulo = "REY MALGAR", subtitulo = "El que nunca pagó"})
	await mostrar({escena = e, dialogo = [
		["malgar", "¡Visitas! Pasen, pasen. ¿Comieron? Perdonen el desorden, me están haciendo una revolución."],
		["byte", "Vinimos a buscar al que falta."],
		["malgar", "Ah, la lista. Skarn era muy prolijo. Se los digo sin vueltas: el volcán tiene que comer hoy. Les ofrezco un trato."],
		["malgar", "Se vuelven todos menos uno."],
		["malgar", "Uno solo. Elijan ustedes. Siempre eligen, y siempre dicen que les dolió."],
		["byte", "Somos seis."],
		["malgar", "Eso dicen al principio."]]})
	terminar_cine()
	var m := Jefe.aparecer(self, "malgar", "REY MALGAR", o + Vector3(0, 1.45, -11))
	m.modelo.poner_postura("sentado", true)
	m.refuerzos = [o + Vector3(-16, 0.05, -12), o + Vector3(16, 0.05, -12)]
	m.centro_pelea = o
	await pelear(m, [["malgar", "No me levanto, si no les molesta. Hace como mil años que no me levanto."]],
		[[0.68, func(): await _se_hunde(1)], [0.36, func(): await _se_hunde(2)], [0.03, _final]])


func _se_hunde(i: int) -> void:
	var o := Mapa14.TRONO
	limpiar_balas()
	for en: Enemigo in enemigos():
		if en != jefe:
			en.recibir_danio(9999.0)
	var e := Escenas14.Trono.new()
	e.nivel = i - 1
	e.solo = jugador.clave if i == 1 else ""
	await cambiar_escena(e)
	var y: float = Mapa14.ALTURAS[i - 1]
	var b := Vector3(o.x, y, o.z)
	if i == 1:
		await mostrar({escena = e, dialogo = [["malgar", "Tienen razón. Es de mala educación pelear sentado."]]})
		e.actores.malgar.poner_postura("")
		mapa.espalda(e.actores.malgar)
		if is_instance_valid(mapa.trono):
			mapa.trono.visible = false
		await mostrar({escena = e, segundos = 4.0, sonido = "bestias/malgar_aviso", texto = "El trono no era un trono. Era la espalda.", camara = [b + Vector3(-5, 1.6, 0), b + Vector3(0, 4, -11), b + Vector3(-7, 1.2, 2), b + Vector3(0, 6, -11)]})
	else:
		await mostrar({escena = e, dialogo = [
			["malgar", "Este salón lo hice yo. Las tres veces."],
			["jade", "¿Las tres veces qué?"],
			["malgar", "Que se hundió."]]})
	e.hundir()
	await mostrar({escena = e, segundos = 4.0, sonido = "explosion", camara = [b + Vector3(16, 12, 16), b, b + Vector3(12, 14, 14), b + Vector3(0, -18, 0)]})
	mapa.hundir(i - 1)
	terminar_cine()
	hud.fundir()
	var piso := Vector3(o.x, Mapa14.ALTURAS[i], o.z)
	fondo = piso.y - 14.0
	jugador.global_position = piso + Vector3(0, 0.1, 11)
	jugador.velocity = Vector3.ZERO
	jugador.giro = 0.0
	jugador.reset_physics_interpolation()
	apoyo = piso + Vector3(0, 0.1, 11)
	_firmes = []
	var m := jefe as Jefe
	m.global_position = piso + Vector3(0, 0.1, -8)
	m.reset_physics_interpolation()
	m.centro_pelea = piso
	m.refuerzos = [piso + Vector3(-15, 0.05, -10), piso + Vector3(15, 0.05, -10)] if i == 1 else []
	corazones([piso + Vector3(-14, 0, 6), piso + Vector3(14, 0, 6)])
	if i == 1:
		m.modelo.poner_postura("")
		mapa.espalda(m.modelo)
		formar_equipo([jugador.clave] + CUATRO.filter(func(q): return q != jugador.clave))
		await esperar(0.4)
		await hablar([
			["ferox" if jugador.clave != "ferox" else "bellum", "¡Llegamos! ¡La gente de la plaza se quedó con las puertas!"],
			["jade" if jugador.clave != "jade" else "byte", "¿Ese es el rey? ¿El sillón es parte de él?"]])
		hud.avisar("TAB: relevarse", Color("ffd98a"))
	else:
		await hablar([["byte", "No queda más piso. Nos vamos relevando: el que se cansa, sale."], ["bellum", "¡Uno!"], ["ferox", "¡Dos!"], ["jade", "Tres."], ["voz", "Cuatro. Cinco."], ["malgar", "Ah. También la escuchan."]])


## No cae: mientras no pague, el volcán lo mantiene vivo.
func _final() -> void:
	limpiar_balas()
	sonido.poner_musica("")
	var o := Mapa14.TRONO
	o.y = Mapa14.ALTURAS[2]
	jefe.visible = false
	var e: Escenas14.Cadena = await cambiar_escena(Escenas14.Cadena.new())
	await mostrar({escena = e, segundos = 4.5, sonido = "explosion", camara = [o + Vector3(3.4, 0.8, -3.6), o + Vector3(1.6, 0.2, -6.0), o + Vector3(2.6, 1.6, -2.4), o + Vector3(0, 2.6, -9)], texto = "La corona se rompió. El rey no."})
	await mostrar({escena = e, dialogo = [
		["malgar", "¿Terminaron? Otros también llegaron hasta acá. No me muero. Mientras no pague, no me deja."],
		["jade", "El volcán lo mantiene vivo. Lo está guardando."],
		["bellum", "¡La lava sube! ¡Se va a llevar todo! ¡A nosotros, a la ciudad, a todo!"],
		["malgar", "Entonces decidan rápido. Uno y se calma. Siempre fue así de fácil."],
		["klein", "Quería a un rey. Yo ya no soy ni presidente. Conmigo no alcanza, ¿no?"],
		["brandt", "No, señor. Con usted no."]]})
	e.atar()
	sonido.poner_musica("triste")
	sonido.sonar(["impacto_2"], 0.0, 0.5)
	await mostrar({escena = e, segundos = 4.5, camara = [o + Vector3(5.5, 2.2, -3.0), o + Vector3(0.6, 1.8, -8), o + Vector3(4.4, 1.8, -3.6), o + Vector3(0.9, 1.6, -7.4)], texto = "Brandt había bajado por la cadena de la araña. Le dio dos vueltas al rey. La otra punta se la ató él."})
	await mostrar({escena = e, dialogo = [
		["byte", "Comandante. ¿Qué está haciendo?"],
		["brandt", "Cuentas, Hunter."],
		["brandt", "Uno. Dos. Tres. Cuatro. El presidente. Unidad completa."],
		["byte", "Se olvidó de contarse, comandante."],
		["brandt", "No me olvidé."],
		["byte", "...Esa voz. La de la playa. La del bosque. Era usted."],
		["brandt", "Acá el tiempo no viene en orden. Se ve que los voy a seguir contando un rato largo."],
		["jade", "Tiene que haber otra forma."],
		["brandt", "La estuve buscando. Desde la celda. Alguien lo tiene que llevar, y él solo no va a ir."],
		["ferox", "Comandante, yo abrí la puerta. Tendría que ser yo."],
		["brandt", "Usted va a abrir muchas puertas más, cadete. Mire quién hay del otro lado y ábralas igual."],
		["brandt", "Hunter. Tome. Es el último."]]})
	await mostrar({escena = e, segundos = 5.0, camara = [o + Vector3(-2.2, 1.9, -1.2), o + Vector3(-1.0, 1.3, 2.0), o + Vector3(-1.9, 1.7, -0.4), o + Vector3(-1.0, 1.2, 2.0)], texto = "Un caramelo de miel, con el papel doblado en cuatro."})
	await mostrar({escena = e, dialogo = [
		["brandt", "Nadie vuelve solo."],
		["byte", "Tampoco se va solo."],
		["brandt", "No voy solo. Voy con un rey."]]})
	e.saltar()
	sonido.poner_musica("")
	sonido.sonar(["cosas/cadena"], 2.0, 0.8)
	await mostrar({escena = e, segundos = 4.6, cortes = [[0.0, o + Vector3(12, 5, -6), o + Vector3(1, 1.6, -12), o + Vector3(12.5, 4.5, -8), o + Vector3(1.4, 1.0, -15)], [2.7, o + Vector3(-3, 3.4, 5.4), o + Vector3(1, 0.8, -16), o + Vector3(-3, 3.2, 5.0), o + Vector3(1, -2, -20)]]})
	e.calmar()
	sonido.poner_ambiente("")
	mapa.lava_trono.create_tween().set_process_mode(Tween.TWEEN_PROCESS_IDLE).tween_property(mapa.lava_trono, "position:y", -44.0, 0.1)
	await mostrar({escena = e, segundos = 5.0, camara = [o + Vector3(0, 3.0, 8.0), o + Vector3(0, 0.6, -16), o + Vector3(0, 2.6, 6.4), o + Vector3(0, 0.6, -16)], texto = "La lava bajó. No quedó nada para escuchar."})
	await mostrar({escena = e, dialogo = [["byte", "Uno."], ["jade", "Dos."], ["bellum", "Tres."], ["ferox", "Cuatro."]]})
	await mostrar({escena = e, segundos = 5.0, camara = [o + Vector3(-1, 2.0, -5.0), o + Vector3(0, 1.3, 2.6), o + Vector3(-1, 2.2, -7.0), o + Vector3(0, 1.3, 2.6)]})
	await mostrar({escena = e, segundos = 4.0, camara = [o + Vector3(-1, 2.2, -7.0), o + Vector3(0, 1.3, 2.6), o + Vector3(-1, 2.6, -9.5), o + Vector3(0, 1.3, 2.6)], texto = "Por primera vez, nadie agregó un número."})
	terminar_cine()
	_saltando = false
	if is_instance_valid(jefe):
		jefe.vivo = false
		jefe.queue_free()


# ============================================================================
func _intro() -> void:
	var e: Escenas14.Discurso = await cambiar_escena(Escenas14.Discurso.new())
	for a in ["klein", "brandt", "byte", "jade", "bellum", "ferox"]:
		e.actores[a].visible = false
	for m: Modelo in mapa.multitud:
		m.visible = false
	await mostrar({escena = e, segundos = 7.0, camara = [Vector3(22, 30, 34), Vector3(0, 8, -26), Vector3(12, 16, 28), Vector3(0, 12, -30)],
		texto = "El palacio del rey está construido sobre la boca del volcán. Los arquitectos preguntaron si era buena idea. Una vez."})
	await mostrar({escena = e, segundos = 5.0, titulo = "CAPÍTULO 14", subtitulo = "El que cuenta", sonido = "oleada", camara = [Vector3(0, 1.4, 14), Vector3(0, 10, -26), Vector3(0, 1.8, 10), Vector3(0, 13, -26)]})
	for m: Modelo in mapa.multitud:
		m.queue_free()
	mapa.multitud = []
	terminar_cine()


func _cierre() -> void:
	await _epilogo()
	terminar_cine()


func _epilogo() -> void:
	var o := Escenas14.Renuncia.O
	sonido.poner_musica("musica_menu")
	sonido.poner_ambiente("ciudad")
	var r := await cambiar_escena(Escenas14.Renuncia.new())
	await mostrar({escena = r, segundos = 6.0, camara = [o + Vector3(-14, 8, 16), o + Vector3(0, 3, -6), o + Vector3(-8, 5, 11), o + Vector3(0, 3, -6)], texto = "Volvieron un martes, otra vez."})
	await mostrar({escena = r, dialogo = [
		["klein", "Renuncio."],
		["klein", "Y el feriado de hoy se va a llamar Arno Brandt. No «Día de la Patria». Arno Brandt, con nombre y apellido."],
		["civil_2", "¿Y qué hacemos con sus afiches, presidente? Hay cuarenta mil."],
		["klein", "Den vuelta el papel. Atrás se puede escribir. Mi cara no la pongan en ningún lado."]]})
	if _saltando:
		return
	sonido.poner_musica("")
	sonido.poner_ambiente("mar")
	var p := await cambiar_escena(Escenas14.Playa.new())
	await mostrar({escena = p, segundos = 6.0, camara = [o + Vector3(-13, 5, 9), o + Vector3(0, 1, 0), o + Vector3(-8, 2.4, 2), o + Vector3(0, 1, 0)], texto = "Playa Kriegland. Cinco reposeras."})
	await mostrar({escena = p, dialogo = [["bellum", "Byte. El conteo. Le toca a usted."], ["byte", "Uno, dos, tres, cuatro."]]})
	await mostrar({escena = p, segundos = 6.0, camara = [o + Vector3(-2.6, 1.5, 3.0), o + Vector3(-0.1, 0.6, 4.4), o + Vector3(-1.7, 1.1, 3.5), o + Vector3(-0.1, 0.58, 4.4)]})
	await mostrar({escena = p, dialogo = [["ferox", "Cinco."]]})
	await mostrar({escena = p, segundos = 7.0, camara = [o + Vector3(6, 2.6, 0), o + Vector3(-20, 1.6, 0), o + Vector3(10, 5.0, 0), o + Vector3(-20, 2.6, 0)], texto = "Nadie lo corrigió."})
	sonido.poner_musica("musica_menu")
	await mostrar({escena = p, segundos = 6.0, titulo = "PIXEL STRIKE", subtitulo = "Fin de la Parte 3", camara = [o + Vector3(10, 5, 0), o + Vector3(-20, 4, 0), o + Vector3(12, 8, 0), o + Vector3(-30, 14, 0)]})
	await mostrar({escena = p, segundos = 6.0, titulo = "UNIDAD COMPLETA", subtitulo = "Byte, Jade, Bellum, Ferox, Iri, Pipo, Waldo Klein y Arno Brandt", camara = [o + Vector3(12, 8, 0), o + Vector3(-30, 14, 0), o + Vector3(13, 10, 0), o + Vector3(-30, 24, 0)]})
	if _saltando:
		return
	# después de los créditos
	sonido.poner_musica("")
	sonido.poner_ambiente("lava")
	var c := await cambiar_escena(Escenas14.Corona.new())
	await mostrar({escena = c, segundos = 12.0, cortes = [[0.0, o + Vector3(-7, 2.6, 8), o + Vector3(0, 28, -120), o + Vector3(-5, 2.2, 6), o + Vector3(0, 14, -60)], [3.0, o + Vector3(2.6, 1.3, 2.2), o + Vector3(0.3, 0.5, -2), o + Vector3(1.6, 1.2, 1.2), o + Vector3(0.5, 0.8, -2)]]})
	if _saltando:
		return
	var n := Escenas14.Playa.new()
	n.noche = true
	sonido.poner_ambiente("mar")
	await cambiar_escena(n)
	await mostrar({escena = n, segundos = 5.0, camara = [o + Vector3(-7, 2.4, 2), o + Vector3(0, 0.8, -2), o + Vector3(-3.4, 1.6, -2.6), o + Vector3(-0.3, 0.6, -3.9)]})
	n.prender()
	sonido.sonar(["clic"], -4.0, 0.6)
	await mostrar({escena = n, dialogo = [["voz", "Uno..."], ["voz", "...dos... tres... cuatro..."]]})
	await mostrar({escena = n, segundos = 4.0, camara = [o + Vector3(-1.8, 1.2, -4.4), o + Vector3(-0.3, 0.6, -3.9), o + Vector3(-1.2, 0.95, -4.1), o + Vector3(-0.32, 0.6, -3.9)]})
	await mostrar({escena = n, segundos = 4.0, titulo = "FIN", camara = [o + Vector3(-1.2, 0.95, -4.1), o + Vector3(-0.32, 0.6, -3.9), o + Vector3(-1.1, 0.9, -4.1), o + Vector3(-0.32, 0.6, -3.9)]})
