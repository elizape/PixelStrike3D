class_name HudArcade
extends Hud
## Oleada, récord y cuántos quedan.


func _del_modo(_medio: Vector2) -> void:
	var a: Arcade = juego
	var x := size.x - 178
	_texto("OLEADA %d" % a.oleada, 28, DORADO, Vector2(x, 126))
	_texto("Récord: %d" % a.record, 18, Color.WHITE, Vector2(x, 154))
	_texto("Cristales: %d" % a.cristales, 18, ENERGIA, Vector2(x, 180))
	if a.quedan() > 0:
		_texto("Quedan: %d" % a.quedan(), 18, Color.WHITE, Vector2(x, 206))


func _resumen() -> String:
	return "Oleada %d  -  %s" % [juego.oleada, super()]


func _dibujar_derrota(medio: Vector2) -> void:
	_texto("Cristales ganados: %d" % juego.cristales, 24, Color("82f0ff"), medio + Vector2(0, 175))
	if juego.oleada > juego.record_previo:
		_texto("¡NUEVO RÉCORD!", 34, ENERGIA, medio + Vector2(0, 55))
