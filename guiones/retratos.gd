class_name Retratos
extends RefCounted
## Quién es quién en los diálogos: nombre, color y retrato.

const GENTE := {
	byte = ["BYTE HUNTER", Color8(90, 170, 255), "byte_hunter", Rect2(0, 0, 112, 112)],
	jade = ["JADE", Color8(140, 255, 150), "jade", Rect2(0, 0, 112, 112)],
	kratos = ["KRATOS", Color8(255, 90, 60), "kratos", Rect2(72, 0, 130, 130)],
	vorr = ["GENERAL VORR", Color8(255, 105, 200), "vorr", Rect2(58, 0, 122, 122)],
	central = ["CENTRAL", Color8(255, 217, 59), "", Rect2()],
	bellum = ["BELLUM", Color8(255, 120, 110), "retrato_bellum", Rect2(0, 0, 112, 112)],
	ferox = ["FEROX", Color8(80, 255, 224), "retrato_ferox", Rect2(0, 0, 112, 112)],
	vecina = ["VECINA", Color8(200, 160, 230), "retrato_vecina", Rect2(0, 0, 112, 112)],
}

# Si nadie guarda la textura, se libera antes de que termine de dibujarse el cuadro
static var _cargadas := {}


static func imagen(archivo: String) -> Texture2D:
	if not _cargadas.has(archivo):
		_cargadas[archivo] = load("res://imagenes/%s.png" % archivo)
	return _cargadas[archivo]


static func nombre(quien: String) -> String:
	return GENTE[quien][0]


static func color(quien: String) -> Color:
	return GENTE[quien][1]


## [textura, recorte], o vacío si habla por radio y no se le ve la cara.
static func de(quien: String) -> Array:
	if GENTE[quien][2] == "":
		return []
	return [imagen(GENTE[quien][2]), GENTE[quien][3]]
