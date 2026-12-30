class_name Jefe
extends Enemigo
## Jefes de la historia. Usan los números de Ajustes.JEFES.

var titulo := ""
var vida_max := 1.0
var quieto := false                     # mientras se presenta
var refuerzos: Array = []               # lugares por donde pide ayuda
var _turno := 0
var _paso_plan := 0
var _t_plan := 1.0
var _tiros := 0
var _rumbo := Vector3.ZERO


static func aparecer(en: Juego, que: String, nombre: String, lugar: Vector3) -> Jefe:
	var j := Jefe.new()
	j.juego = en
	j.tipo = que
	j.titulo = nombre
	j.datos = Ajustes.JEFES[que]
	j._escala = en.escala
	j.vida = j.datos.vida
	j.vida_max = j.vida
	j.position = lugar
	en.mundo.add_child(j)
	j.modelo.scale = Vector3.ONE * 1.4
	return j


func enojado() -> bool:
	return vida < vida_max / 2.0


func aturdir(segundos: float) -> void:
	super(segundos * 0.4)


## Vorr: se mueve de costado, tira ráfagas, abre un abanico y cada tanto pide refuerzos.
func _jefe(dt: float, dist: float, frente: Vector3) -> Vector3:
	if quieto:
		return Vector3.ZERO
	_t_plan -= dt
	match _paso_plan:
		0:                                      # camina buscando ángulo
			if _t_plan <= 0.0 and _ve_al_jugador():
				_turno += 1
				_paso_plan = 2 if _turno % 3 == 0 else 1
				_tiros = (5 if enojado() else 3) if _paso_plan == 1 else (2 if enojado() else 1)
				_t_plan = 0.55
				Efectos.estallar(juego.mundo, centro() + Vector3.UP * 0.5 - modelo.global_basis.z, Color("ff4a4a") if _paso_plan == 2 else Color("00f0f0"), 14, 3.0, 0.13, 0.5)
				if _turno % 4 == 0 and juego.quedan() < 3:
					_pedir_ayuda()
				return Vector3.ZERO
			_t_lado -= dt
			if _t_lado <= 0.0:
				_t_lado = randf_range(0.8, 1.8)
				_lado = [-1.0, 1.0].pick_random()
			var rumbo := frente.cross(Vector3.UP) * _lado
			if dist > 15.0 or not _ve_al_jugador():
				rumbo = frente
			elif dist < 6.0:
				rumbo = rumbo - frente * 0.7
			return _rodear(rumbo) * datos.velocidad * (1.3 if enojado() else 1.0)
		1:                                      # ráfaga: seguí moviéndote
			if _t_plan <= 0.0:
				_tirar(0.0)
				_tiros -= 1
				_t_plan = 0.2
				if _tiros <= 0:
					_descansar()
		2:                                      # abanico: siempre deja huecos, o esquivalo
			if _t_plan <= 0.0:
				for i in range(-4, 5):
					_tirar(i * 13.0 + (6.5 if _tiros == 1 else 0.0))
				_tiros -= 1
				_t_plan = 0.6
				if _tiros <= 0:
					_descansar()
	return Vector3.ZERO


func _descansar() -> void:
	_paso_plan = 0
	_t_plan = datos.cadencia * (0.7 if enojado() else 1.0)


func _tirar(grados: float) -> void:
	var desde := centro()
	var rumbo := (juego.jugador.global_position + Vector3.UP - desde).normalized().rotated(Vector3.UP, deg_to_rad(grados))
	modelo.retroceso = 1.0
	Bala.crear(juego, desde + rumbo * 1.1, rumbo * datos.bala, datos.danio, false, "plasma")
	juego.sonido.sonar(["rifle_4"], -12.0, 0.7)


func _pedir_ayuda() -> void:
	if refuerzos.is_empty():
		return
	juego.lanzar("raptor", refuerzos.pick_random())
	if enojado():
		juego.lanzar("zyrak", refuerzos.pick_random())
