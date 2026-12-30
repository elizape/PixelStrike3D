class_name Argolla
extends Node3D
## Punto donde se clava el gancho (Q). `llegada` es donde se apoyan los pies.

var llegada := Vector3.ZERO
var alcance := 24.0
var activa := true
var _aro := MeshInstance3D.new()


static func crear(padre: Node, lugar: Vector3, hasta: Vector3, alcance_ := 24.0) -> Argolla:
	var a := Argolla.new()
	a.position = lugar
	a.llegada = hasta
	a.alcance = alcance_
	padre.add_child(a)
	return a


func _ready() -> void:
	add_to_group("argollas")
	_aro.mesh = TorusMesh.new()
	_aro.mesh.inner_radius = 0.28
	_aro.mesh.outer_radius = 0.45
	_aro.mesh.rings = 8
	_aro.mesh.ring_segments = 4
	_aro.material_override = Efectos.luz(Color("ffcf4a"))
	_aro.rotation.x = PI / 2
	add_child(_aro)


func _process(dt: float) -> void:
	_aro.rotation.y += dt * 1.5
