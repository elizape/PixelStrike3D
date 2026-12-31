extends "res://pruebas/base.gd"
## Revisa que exista cada sonido que nombra el código, y la música, las voces y los ambientes de cada capítulo.
## godot --headless --path . -s pruebas/audio.gd

func _initialize() -> void:
	Sonido.preparar()
	var re := RegEx.create_from_string("(?:sonar|en)\\([^\\[\\n]*\\[([^\\]]*)\\]|sonido = \"([^\"]+)\"")
	var n := 0
	for d in ["res://guiones/", "res://guiones/capitulos/"]:
		for f in DirAccess.get_files_at(d):
			if not f.ends_with(".gd"): continue
			for m in re.search_all(FileAccess.get_file_as_string(d + f)):
				for x in (m.get_string(1) + "," + ('"%s"' % m.get_string(2) if m.get_string(2) else "")).split(","):
					x = x.strip_edges()
					if x.begins_with('"') and x.ends_with('"'):
						n += 1
						if Sonido.cargar(x.trim_prefix('"').trim_suffix('"')) == null: revisar(false, "%s: %s" % [f, x])
	for t in Ajustes.ENEMIGOS.keys() + Ajustes.JEFES.keys():
		for q in ["aviso", "ataque_1", "ataque_2", "dolor_1", "dolor_2", "muerte", "grunido_1", "grunido_2"]:
			if Sonido.cargar("bestias/%s_%s" % [t, q]) == null: print("sin voz ", t); break
	for q in Retratos.GENTE:
		if not Sonido.HABLA.has(q): revisar(false, "sin habla " + q)
	for h in Sonido.HABLA.values():
		revisar(Sonido.cargar("voces/habla_%s_8" % h[0]) != null, h[0]) if Sonido.cargar("voces/habla_%s_8" % h[0]) == null else null
	for q in Ajustes.PERSONAJES:
		for x in ["voces/%s_dolor_3", "voces/%s_esfuerzo_2", "voces/%s_especial", "voces/%s_muerte", "armas/esp_%s"]:
			if Sonido.cargar(x % q) == null: revisar(false, x % q)
	for d in Sonido.DISPAROS.values():
		for x in (Sonido.varios(d[0], d[1]) if d.size() == 2 and d[1] is int else d):
			if Sonido.cargar(x) == null: revisar(false, x)
	for c in Sonido.BANDAS:
		var b: Dictionary = Sonido.BANDAS[c]
		for t in b.tramos + [b.intro, b.get("jefe", "musica_jefe")] + b.get("alias", {}).values():
			if Sonido.cargar(t) == null and Sonido.cargar("musica/%s_a" % t) == null: revisar(false, "tema " + t)
		for t in b.ambiente:
			if t and Sonido.cargar("ambiente/" + t) == null: revisar(false, "ambiente " + t)
	print(n, " nombres revisados")
	terminar()
