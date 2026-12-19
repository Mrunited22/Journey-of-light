extends Node2D
## Lapisan parallax placeholder oasis fajar (640x360, berulang 1280px).
## Diganti lapisan sprite Agen 4 nanti tanpa mengubah struktur scene.

var layer_kind: String = "sky" # sky | far | mid
const WIDTH := 1280.0
const HEIGHT := 360.0


func setup(p_kind: String) -> void:
	layer_kind = p_kind
	queue_redraw()


func _draw() -> void:
	match layer_kind:
		"sky":
			_draw_sky()
		"far":
			_draw_far()
		"mid":
			_draw_mid()


func _draw_sky() -> void:
	# Gradasi fajar keemasan dari referensi Mission 1.
	var bands := [
		Color(0.62, 0.72, 0.86), Color(0.86, 0.76, 0.72),
		Color(0.98, 0.76, 0.52), Color(0.99, 0.84, 0.58),
	]
	var band_h := HEIGHT / float(bands.size())
	for i in range(bands.size()):
		draw_rect(Rect2(Vector2(0, band_h * i), Vector2(WIDTH, band_h + 1)), bands[i])
	# Matahari fajar + halo.
	draw_circle(Vector2(980, 118), 58.0, Color(1.0, 0.86, 0.55, 0.35))
	draw_circle(Vector2(980, 118), 38.0, Color(1.0, 0.90, 0.66))
	# Awan tipis.
	for cloud in [Vector2(180, 70), Vector2(520, 48), Vector2(820, 86), Vector2(1160, 58)]:
		draw_circle(cloud, 20.0, Color(1, 1, 1, 0.35))
		draw_circle(cloud + Vector2(28, 4), 15.0, Color(1, 1, 1, 0.30))
		draw_circle(cloud + Vector2(-28, 5), 14.0, Color(1, 1, 1, 0.28))
	# Burung jauh.
	for bird in [Vector2(300, 96), Vector2(340, 82), Vector2(700, 110)]:
		draw_arc(bird + Vector2(-7, 0), 7.0, PI * 1.15, PI * 1.85, 8,
			Color(0.30, 0.26, 0.28, 0.7), 2.0)
		draw_arc(bird + Vector2(7, 0), 7.0, PI * 1.15, PI * 1.85, 8,
			Color(0.30, 0.26, 0.28, 0.7), 2.0)


func _draw_far() -> void:
	# Bukit pasir + menara/bangunan jauh, siluet lembut.
	var hill := Color(0.88, 0.64, 0.44, 0.85)
	draw_colored_polygon(PackedVector2Array([
		Vector2(0, 320), Vector2(0, 250), Vector2(220, 205), Vector2(460, 252),
		Vector2(700, 218), Vector2(940, 258), Vector2(1160, 222), Vector2(1280, 248),
		Vector2(1280, 320),
	]), hill)
	var building := Color(0.80, 0.58, 0.40, 0.9)
	for spec in [[120.0, 190.0, 70.0], [250.0, 165.0, 54.0], [760.0, 180.0, 80.0],
			[1020.0, 158.0, 48.0]]:
		var x: float = spec[0]
		var top: float = spec[1]
		var w: float = spec[2]
		draw_rect(Rect2(Vector2(x, top), Vector2(w, 320.0 - top)), building)
		draw_colored_polygon(PackedVector2Array([
			Vector2(x - 4, top), Vector2(x + w + 4, top), Vector2(x + w * 0.5, top - 26),
		]), Color(0.70, 0.48, 0.34, 0.9))
		draw_rect(Rect2(Vector2(x + w * 0.38, top + 26), Vector2(12, 20)),
			Color(0.98, 0.80, 0.48, 0.85))


func _draw_mid() -> void:
	# Bangunan bata pasir, tenda pasar, dan kurma lapisan tengah.
	var wall := Color(0.84, 0.63, 0.42)
	var wall_dark := Color(0.70, 0.50, 0.33)
	for spec in [[40.0, 238.0, 150.0], [430.0, 252.0, 120.0], [880.0, 242.0, 160.0]]:
		var x: float = spec[0]
		var top: float = spec[1]
		var w: float = spec[2]
		draw_rect(Rect2(Vector2(x, top), Vector2(w, 320.0 - top)), wall)
		draw_rect(Rect2(Vector2(x - 6, top - 8), Vector2(w + 12, 10)), wall_dark)
		for wx in [x + 24.0, x + w - 44.0]:
			draw_rect(Rect2(Vector2(wx, top + 24), Vector2(20, 28)),
				Color(0.42, 0.30, 0.20))
			draw_rect(Rect2(Vector2(wx + 3, top + 27), Vector2(14, 10)),
				Color(0.98, 0.78, 0.44, 0.8))
	# Tenda pasar kain.
	for tent_x in [250.0, 640.0, 1100.0]:
		draw_colored_polygon(PackedVector2Array([
			Vector2(tent_x - 62, 320), Vector2(tent_x, 258), Vector2(tent_x + 62, 320),
		]), Color(0.72, 0.40, 0.28))
		draw_colored_polygon(PackedVector2Array([
			Vector2(tent_x - 62, 320), Vector2(tent_x, 258), Vector2(tent_x - 18, 320),
		]), Color(0.82, 0.50, 0.34))
		draw_line(Vector2(tent_x, 258), Vector2(tent_x, 240), wall_dark, 3.0)
		draw_colored_polygon(PackedVector2Array([
			Vector2(tent_x, 240), Vector2(tent_x + 18, 246), Vector2(tent_x, 252),
		]), Color(0.20, 0.52, 0.52))
	# Pohon kurma.
	for palm_x in [360.0, 800.0, 1210.0]:
		var base := Vector2(palm_x, 322)
		var top := Vector2(palm_x + 14, 218)
		draw_line(base, top, Color(0.52, 0.36, 0.22), 9.0)
		for angle in [-2.9, -2.4, -1.9, -1.4, -0.9, -0.4]:
			var tip := top + Vector2(cos(angle) * 58.0, sin(angle) * 30.0 + 14.0)
			draw_line(top, tip, Color(0.26, 0.52, 0.30), 6.0)
		draw_circle(top + Vector2(-6, 10), 6.0, Color(0.85, 0.58, 0.22))
		draw_circle(top + Vector2(7, 12), 6.0, Color(0.85, 0.58, 0.22))
