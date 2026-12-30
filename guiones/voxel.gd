class_name Voxel
extends RefCounted
## Grilla de cubitos de colores. Se dibuja con cajas y elipsoides y después se convierte en una malla.

const CARAS := [
	[Vector3i(1, 0, 0), Vector3(0, 1, 0), Vector3(0, 0, 1)],
	[Vector3i(-1, 0, 0), Vector3(0, 0, 1), Vector3(0, 1, 0)],
	[Vector3i(0, 1, 0), Vector3(0, 0, 1), Vector3(1, 0, 0)],
	[Vector3i(0, -1, 0), Vector3(1, 0, 0), Vector3(0, 0, 1)],
	[Vector3i(0, 0, 1), Vector3(1, 0, 0), Vector3(0, 1, 0)],
	[Vector3i(0, 0, -1), Vector3(0, 1, 0), Vector3(1, 0, 0)],
]

static var _mate: StandardMaterial3D
static var _luz: StandardMaterial3D

static var tinte := Callable()        # cambia los colores al armar la malla (ver bestiario.gd)

var celdas := {}          # Vector3i -> Color
var brillan := {}         # Vector3i -> true: se ven con su color pleno aunque esté oscuro


## Caja con las dos esquinas incluidas.
func caja(a: Vector3i, b: Vector3i, color: Color, brilla := false, ruido := 0.09) -> Voxel:
	for x in range(a.x, b.x + 1):
		for y in range(a.y, b.y + 1):
			for z in range(a.z, b.z + 1):
				_poner(Vector3i(x, y, z), color, brilla, ruido)
	return self


## Caja sin las aristas, para que no parezca un ladrillo.
func caja_redonda(a: Vector3i, b: Vector3i, color: Color, ruido := 0.09) -> Voxel:
	for x in range(a.x, b.x + 1):
		for y in range(a.y, b.y + 1):
			for z in range(a.z, b.z + 1):
				var bordes := int(x == a.x or x == b.x) + int(y == a.y or y == b.y) + int(z == a.z or z == b.z)
				if bordes < 2:
					_poner(Vector3i(x, y, z), color, false, ruido)
	return self


func elipsoide(centro: Vector3, radio: Vector3, color: Color, brilla := false, ruido := 0.09) -> Voxel:
	var a := Vector3i((centro - radio).floor())
	var b := Vector3i((centro + radio).ceil())
	for x in range(a.x, b.x + 1):
		for y in range(a.y, b.y + 1):
			for z in range(a.z, b.z + 1):
				if ((Vector3(x, y, z) - centro) / radio).length_squared() <= 1.0:
					_poner(Vector3i(x, y, z), color, brilla, ruido)
	return self


## Repinta los cubitos que ya existen dentro de la caja, sin agregar nuevos.
func pintar(a: Vector3i, b: Vector3i, color: Color, brilla := false) -> Voxel:
	for x in range(a.x, b.x + 1):
		for y in range(a.y, b.y + 1):
			for z in range(a.z, b.z + 1):
				if celdas.has(Vector3i(x, y, z)):
					_poner(Vector3i(x, y, z), color, brilla, 0.06)
	return self


func _poner(p: Vector3i, color: Color, brilla: bool, ruido: float) -> void:
	var azar := (hash(p) % 1000) / 1000.0
	if brilla:
		brillan[p] = true
	else:
		brillan.erase(p)
		color = color.lightened(ruido * azar) if azar > 0.5 else color.darkened(ruido * 2.0 * (0.5 - azar) * 2.0)
	celdas[p] = color


## `tam`: metros que mide cada cubito.
func malla(tam: float) -> ArrayMesh:
	var mate := SurfaceTool.new()
	var luz := SurfaceTool.new()
	mate.begin(Mesh.PRIMITIVE_TRIANGLES)
	luz.begin(Mesh.PRIMITIVE_TRIANGLES)
	var hay_mate := false
	var hay_luz := false
	for p: Vector3i in celdas:
		var brilla: bool = brillan.has(p)
		var st := luz if brilla else mate
		for cara in CARAS:
			var n: Vector3i = cara[0]
			if celdas.has(p + n):
				continue
			if brilla:
				hay_luz = true
			else:
				hay_mate = true
			var u: Vector3 = cara[1]
			var v: Vector3 = cara[2]
			var base := Vector3(p) + (Vector3(n) - u - v) * 0.5
			st.set_color(tinte.call(celdas[p]) if tinte.is_valid() else celdas[p])
			st.set_normal(Vector3(n))
			for q in [base, base + u + v, base + u, base, base + v, base + u + v]:
				st.add_vertex(q * tam)
	var m := ArrayMesh.new()
	if hay_mate:
		mate.commit(m)
		m.surface_set_material(m.get_surface_count() - 1, material_mate())
	if hay_luz:
		luz.commit(m)
		m.surface_set_material(m.get_surface_count() - 1, material_luz())
	return m


static func material_mate() -> StandardMaterial3D:
	if not _mate:
		_mate = StandardMaterial3D.new()
		_mate.vertex_color_use_as_albedo = true
		_mate.vertex_color_is_srgb = true
		_mate.roughness = 0.9
	return _mate


static func material_luz() -> StandardMaterial3D:
	if not _luz:
		_luz = StandardMaterial3D.new()
		_luz.vertex_color_use_as_albedo = true
		_luz.vertex_color_is_srgb = true
		_luz.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	return _luz
