class_name Muralla
extends Node3D
## El especial de Bellum: una cúpula de luz que frena balas y empuja a los enemigos hacia afuera.

var juego: Juego
var _resta := Ajustes.MURALLA_DURACION


static func crear(en: Juego, lugar: Vector3) -> void:
	var m := Muralla.new()
	m.juego = en
	m.position = lugar
	en.mundo.add_child(m)


func _ready() -> void:
	add_to_group("murallas")
	var r := Ajustes.MURALLA_RADIO
	for fila in 5:                             # paneles, como una armadura
		var alto := fila * PI / 10.0
		var cuantos := [16, 15, 12, 8, 4][fila] as int
		for i in cuantos:
			var ang := (i + fila * 0.5) * TAU / cuantos
			var panel := MeshInstance3D.new()
			var caja := BoxMesh.new()
			caja.size = Vector3(1.35, 1.15, 0.05)
			panel.mesh = caja
			panel.position = Vector3(cos(ang) * cos(alto), sin(alto), sin(ang) * cos(alto)) * r + Vector3.UP * 0.5
			panel.material_override = Efectos.luz(Color(1.0, 0.78, 0.3, 0.22))
			panel.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			add_child(panel)
			panel.look_at_from_position(panel.position, Vector3.UP * 0.5, Vector3.UP if fila < 4 else Vector3.RIGHT)
	scale = Vector3.ONE * 0.1
	create_tween().tween_property(self, "scale", Vector3.ONE, 0.2).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func cubre(punto: Vector3) -> bool:
	return punto.distance_to(global_position) < Ajustes.MURALLA_RADIO


func _physics_process(dt: float) -> void:
	_resta -= dt
	visible = _resta > 1.0 or fmod(_resta, 0.2) > 0.08
	if _resta <= 0.0:
		queue_free()
		return
	for e: Enemigo in juego.enemigos():
		var d := e.global_position - global_position
		d.y = 0.0
		if d.length() < Ajustes.MURALLA_RADIO + 0.6:
			e.move_and_collide((d.normalized() if d.length() > 0.1 else Vector3.RIGHT) * dt * 14.0)
