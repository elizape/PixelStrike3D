class_name Objetos
extends RefCounted
## Cosas sueltas del modo historia: barriles, corazones, cristales, chapas y persianas.


class Barril extends StaticBody3D:
	var juego: Juego
	var roto := false

	static func crear(en: Juego, lugar: Vector3) -> Barril:
		var b := Barril.new()
		b.juego = en
		b.position = lugar
		var forma := CollisionShape3D.new()
		forma.shape = CylinderShape3D.new()
		forma.shape.radius = 0.5
		forma.shape.height = 1.4
		forma.position.y = 0.7
		b.add_child(forma)
		var v := Voxel.new()
		for y in range(0, 13):
			for x in range(-5, 5):
				for z in range(-5, 5):
					if Vector2(x + 0.5, z + 0.5).length() < 5.0:
						v.caja(Vector3i(x, y, z), Vector3i(x, y, z), Color("5a1512") if y in [0, 4, 8, 12] else Color("c23a26"))
		v.pintar(Vector3i(-2, 5, -5), Vector3i(1, 7, -4), Color("ffd93b"), true)
		var m := MeshInstance3D.new()
		m.mesh = v.malla(0.105)
		b.add_child(m)
		en.mundo.add_child(b)
		return b

	func recibir_danio(_cantidad: float) -> void:
		if roto:
			return
		roto = true
		collision_layer = 0
		visible = false
		# Un instante de demora: así los barriles vecinos explotan en cadena
		await get_tree().create_timer(0.08, false).timeout
		for n in juego.mundo.get_children():
			if n is Barril and n != self and not n.roto and n.position.distance_to(position) < 4.5:
				n.recibir_danio(1.0)
		juego.explotar(global_position + Vector3.UP * 0.7, 4.8, 45.0, 18.0)
		queue_free()


## Se junta pasando por encima. `que`: "corazon", "cristal" o "chapa".
class Junta extends Node3D:
	var juego: Historia
	var que := ""
	var nombre := ""
	var _t := randf() * 6.0
	var _malla := MeshInstance3D.new()

	static func crear(en: Historia, cual: String, lugar: Vector3, de := "") -> Junta:
		var j := Junta.new()
		j.juego = en
		j.que = cual
		j.nombre = de
		j.position = lugar
		en.mundo.add_child(j)
		return j

	func _ready() -> void:
		var v := Voxel.new()
		match que:
			"corazon":
				for f in [[-1, 1, 0], [-2, 2, 1], [-3, 3, 2], [-3, 3, 3], [-3, -1, 4], [1, 3, 4]]:
					v.caja(Vector3i(f[0], f[2], 0), Vector3i(f[1], f[2], 1), Color("ff3a44"), true)
			"cristal":
				for y in range(-4, 5):
					var a := (4 - absi(y)) / 2
					v.caja(Vector3i(-a, y, -a), Vector3i(a, y, a), Color("58e6ff") if y % 2 else Color("b8f6ff"), true)
			"chapa":
				v.caja(Vector3i(-2, -3, 0), Vector3i(2, 3, 0), Color("ffd93b"), true).caja(Vector3i(-1, -1, -1), Vector3i(1, 1, -1), Color("8a6a10"), true)
				v.caja(Vector3i(0, 4, 0), Vector3i(0, 6, 0), Color("d8dce4"), true)
		_malla.mesh = v.malla(0.085)
		_malla.position.y = 0.9
		add_child(_malla)

	func _physics_process(dt: float) -> void:
		_t += dt
		_malla.rotation.y = _t * 1.8
		_malla.position.y = 0.9 + sin(_t * 2.5) * 0.12
		var j := juego.jugador
		if j.vida <= 0.0 or j.global_position.distance_to(global_position) > 1.5:
			return
		match que:
			"corazon":
				if j.vida >= j.vida_max:
					return
				j.vida = minf(j.vida_max, j.vida + 30.0)
				juego.hud.avisar("+30 de vida", Color("8cff96"))
			"cristal":
				juego.cobrar(Historia.lugar_de(position))
				juego.hud.avisar("Cristal", Color("82f0ff"))
			"chapa":
				juego.chapas += 1
				juego.encontrar_chapa(nombre)
		juego.sonido.sonar(["cosas/" + que], -4.0)
		queue_free()


## Puerta de chapa que sube.
class Persiana extends StaticBody3D:
	var alto := 3.0

	static func crear(padre: Node3D, base: Vector3, ancho: float, alto_: float, giro := 0.0) -> Persiana:
		var p := Persiana.new()
		p.alto = alto_
		p.position = base
		p.rotation.y = giro
		p.collision_layer = Bala.PUERTA
		var forma := CollisionShape3D.new()
		forma.shape = BoxShape3D.new()
		forma.shape.size = Vector3(ancho, alto_, 0.4)
		forma.position.y = alto_ / 2.0
		p.add_child(forma)
		var chapa := StandardMaterial3D.new()
		chapa.albedo_color = Color("2b6d78")
		var raya := StandardMaterial3D.new()
		raya.albedo_color = Color("18434c")
		var n := int(alto_ / 0.4)
		for i in n:
			var m := MeshInstance3D.new()
			var caja := BoxMesh.new()
			caja.size = Vector3(ancho, alto_ / n, 0.3 if i % 2 else 0.2)
			m.mesh = caja
			m.material_override = raya if i % 2 else chapa
			m.position.y = (i + 0.5) * alto_ / n
			p.add_child(m)
		padre.add_child(p)
		return p

	func abrir(segundos := 1.4) -> void:
		if Sonido.actual:
			Sonido.actual.en(global_position + Vector3.UP, ["cosas/persiana"], 2.0)
		create_tween().tween_property(self, "position:y", position.y + alto - 0.15, segundos)
