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
	nave = ["NAVE", Color8(120, 230, 255), "", Rect2()],
	tuk = ["TUK", Color8(120, 230, 140), "retrato_tuk", Rect2(0, 0, 112, 112)],
	iri = ["IRI", Color8(255, 180, 100), "retrato_iri", Rect2(0, 0, 112, 112)],
	mon = ["MON", Color8(140, 220, 230), "retrato_mon", Rect2(0, 0, 112, 112)],
	vecino = ["VECINO", Color8(140, 180, 240), "retrato_vecino", Rect2(0, 0, 112, 112)],
	oru = ["ABUELA ORU", Color8(150, 170, 255), "retrato_oru", Rect2(0, 0, 112, 112)],
	guardia = ["GUARDIA DE KHAR", Color8(255, 210, 90), "retrato_guardia", Rect2(0, 0, 112, 112)],
	drax = ["CAPITÁN DRAX", Color8(90, 190, 255), "retrato_drax", Rect2(0, 0, 112, 112)],
	sarn = ["COMANDANTE SARN", Color8(210, 190, 215), "retrato_sarn", Rect2(0, 0, 112, 112)],
	brandt = ["BRANDT", Color8(255, 214, 120), "retrato_brandt", Rect2(0, 0, 112, 112)],
	klein = ["PRESIDENTE KLEIN", Color8(150, 180, 255), "retrato_klein", Rect2(0, 0, 112, 112)],
	skarn = ["SKARN", Color8(216, 168, 58), "retrato_skarn", Rect2(0, 0, 112, 112)],
	malgar = ["REY MALGAR", Color8(255, 110, 70), "retrato_malgar", Rect2(0, 0, 112, 112)],
	vieja = ["VIEJA DEMONIA", Color8(230, 160, 170), "retrato_vieja", Rect2(0, 0, 112, 112)],
	demonio = ["DEMONIO", Color8(240, 150, 110), "retrato_demonio", Rect2(0, 0, 112, 112)],
	demonio_2 = ["DEMONIO", Color8(170, 150, 220), "retrato_demonio_2", Rect2(0, 0, 112, 112)],
	civil_1 = ["CHURRERO", Color8(255, 200, 110), "retrato_civil_1", Rect2(0, 0, 112, 112)],
	civil_2 = ["ARQUITECTA", Color8(255, 170, 200), "retrato_civil_2", Rect2(0, 0, 112, 112)],
	civil_3 = ["VERANEANTE", Color8(170, 220, 255), "retrato_civil_3", Rect2(0, 0, 112, 112)],
	voz = ["...", Color8(170, 180, 190), "", Rect2()],
	sombra = ["KRATOS", Color8(170, 100, 255), "retrato_sombra", Rect2(0, 0, 112, 112)],
}

# Si nadie guarda la textura, se libera antes de que termine de dibujarse el cuadro
static var apodos := {}                  # en cada capítulo un civil puede ser otra persona
static var _cargadas := {}


static func imagen(archivo: String) -> Texture2D:
	if not _cargadas.has(archivo):
		_cargadas[archivo] = load("res://imagenes/%s.png" % archivo)
	return _cargadas[archivo]


static func nombre(quien: String) -> String:
	return apodos.get(quien, GENTE[quien][0])


static func color(quien: String) -> Color:
	return GENTE[quien][1]


## [textura, recorte], o vacío si habla por radio y no se le ve la cara.
static func de(quien: String) -> Array:
	if GENTE[quien][2] == "":
		return []
	return [imagen(GENTE[quien][2]), GENTE[quien][3]]
