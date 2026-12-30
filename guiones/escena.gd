class_name Escena
extends Escenario
## Decorado de una cinemática: lugar, personajes y lo que se mueve. Las escenas viven aparte del
## mapa (o encima de él) y corren aunque el juego esté en pausa.

var juego: Historia
var entorno: Environment                # si se define, reemplaza el cielo y la niebla mientras se ve
var actores := {}                       # nombre -> Modelo
var tomas := {}                         # quién habla -> [desde, mira]; "" es la toma general
var t := 0.0


func _init() -> void:
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF


func _ready() -> void:
	_armar()


## Lo define cada escena: el decorado.
func _armar() -> void:
	pass


## Lo define cada escena: se llama en cada cuadro.
func _mover(_dt: float) -> void:
	pass


func _process(dt: float) -> void:
	t += dt
	for a: Modelo in actores.values():
		a.animar(dt, a.get_meta("paso", 0.0), 6.0)
	_mover(dt)


## `giro` en grados: 0 mira hacia -Z.
func actor(nombre: String, que: String, lugar: Vector3, giro := 0.0, postura := "", tam := 1.0) -> Modelo:
	var m := Modelo.new(que)
	m.position = lugar
	m.rotation.y = deg_to_rad(giro)
	m.scale = Vector3.ONE * tam
	add_child(m)
	if postura:
		m.poner_postura(postura)
	actores[nombre] = m
	return m


func habla(quien: String) -> void:
	for nombre: String in actores:
		actores[nombre].habla = nombre == quien


## True una sola vez, cuando la escena pasa por ese segundo.
func justo(segundo: float, dt: float) -> bool:
	return t >= segundo and t - dt < segundo


func cielo(fondo: Color, ambiente: Color, energia: float, niebla := 0.0, color_niebla := Color.BLACK) -> void:
	entorno = Environment.new()
	entorno.background_mode = Environment.BG_COLOR
	entorno.background_color = fondo
	entorno.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	entorno.ambient_light_color = ambiente
	entorno.ambient_light_energy = energia
	entorno.fog_enabled = niebla > 0.0
	entorno.fog_density = niebla
	entorno.fog_light_color = color_niebla
	entorno.fog_sky_affect = 0.0
	entorno.glow_enabled = true
	entorno.glow_intensity = 0.55
	entorno.glow_bloom = 0.04
	entorno.glow_hdr_threshold = 0.85


func malla(m: Mesh, lugar: Vector3, tam := 1.0) -> MeshInstance3D:
	var i := MeshInstance3D.new()
	i.mesh = m
	i.position = lugar
	i.scale = Vector3.ONE * tam
	add_child(i)
	return i


## Rayo de luz que dura un instante.
func rayo(desde: Vector3, hasta: Vector3, color: Color, ancho := 0.25, segundos := 0.18) -> void:
	var r := MeshInstance3D.new()
	r.mesh = BoxMesh.new()
	r.mesh.size = Vector3(ancho, ancho, desde.distance_to(hasta))
	r.material_override = Efectos.luz(color)
	r.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(r)
	r.look_at_from_position((desde + hasta) / 2.0, hasta, Vector3.UP if absf(desde.direction_to(hasta).y) < 0.99 else Vector3.RIGHT)
	var tw := r.create_tween()
	tw.tween_property(r, "scale", Vector3(0.1, 0.1, 1.0), segundos)
	tw.tween_callback(r.queue_free)


func boom(lugar: Vector3, tam := 1.0) -> void:
	Efectos.estallar(self, lugar, Color("ff8a2a"), 40, 10.0 * tam, 0.4 * tam, 1.2)
	Efectos.estallar(self, lugar, Color("ffe08a"), 18, 6.0 * tam, 0.3 * tam, 0.8)
	var luz := lampara(lugar + Vector3.UP, Color("ff8a3a"), 22.0 * tam, 6.0)
	var tw := luz.create_tween()
	tw.tween_property(luz, "light_energy", 0.0, 0.6)
	tw.tween_callback(luz.queue_free)
	juego.sonido.sonar(["explosion"], -12.0, randf_range(0.7, 1.1))
