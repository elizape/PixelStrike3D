class_name Item
extends Node3D
## Power up en el piso: se junta pasando por encima.

var juego: Juego
var clave := ""
var _resta := Ajustes.DURACION_ITEM
var _dibujo := Sprite3D.new()


static func crear(en: Juego, que: String, lugar: Vector3) -> void:
	var i := Item.new()
	i.juego = en
	i.clave = que
	i.position = Vector3(lugar.x, 0, lugar.z)
	en.mundo.add_child(i)


func _ready() -> void:
	_dibujo.texture = load("res://imagenes/item_%s.png" % clave)
	_dibujo.pixel_size = 0.009
	_dibujo.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_dibujo.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	add_child(_dibujo)
	var luz := OmniLight3D.new()
	luz.light_color = Color("ffd93b")
	luz.omni_range = 4.0
	luz.position.y = 1.0
	add_child(luz)


func _physics_process(dt: float) -> void:
	_resta -= dt
	_dibujo.position.y = 1.0 + sin(_resta * 3.0) * 0.15
	_dibujo.visible = _resta > 3.0 or fmod(_resta, 0.3) > 0.12
	if _resta <= 0.0:
		queue_free()
	elif juego.jugador.vida > 0.0 and juego.jugador.global_position.distance_to(global_position) < 1.6:
		juego.jugador.efectos[clave] = Ajustes.POWERUPS[clave]
		juego.sonido.sonar(["powerup"], -6.0)
		juego.hud.avisar({cadencia = "¡Disparo rápido!", danio = "¡Daño doble!", defensa = "¡Inmune al daño!"}[clave], Color("ffd93b"))
		queue_free()
