class_name Sonido
extends Node
## Reproduce los efectos y la música del juego 2D.

var _sueltos: Array[AudioStreamPlayer] = []
var musica := AudioStreamPlayer.new()
var musica_inicial := "musica_ciudad"


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for i in 16:
		var p := AudioStreamPlayer.new()
		add_child(p)
		_sueltos.append(p)
	add_child(musica)
	musica.volume_db = -13.0
	poner_musica(musica_inicial)


func poner_musica(cual: String) -> void:
	if cual == "":
		musica.stop()
		return
	musica.stream = load("res://sonidos/%s.mp3" % cual)
	musica.stream.loop = true
	musica.play()


## Si se pasan varios nombres, elige uno al azar.
func sonar(nombres: Array, volumen := -6.0, tono := 1.0) -> void:
	for p in _sueltos:
		if not p.playing:
			p.stream = load("res://sonidos/%s.mp3" % nombres.pick_random())
			p.volume_db = volumen
			p.pitch_scale = tono * randf_range(0.95, 1.05)
			p.play()
			return
