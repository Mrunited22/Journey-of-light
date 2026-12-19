extends Node2D
## Foreground tipis untuk kedalaman: rumpun rumput/batu kecil di tepi
## bawah layar yang sesekali menutupi kaki karakter, seperti lapisan
## depan Metal Slug. Jarang, rendah, dan tembus pandang agar tidak
## pernah mengganggu jalur atau menyembunyikan aksi. Bergerak sedikit
## lebih cepat dari kamera (parallax depan) dan bergoyang sefase angin.

var level_width: float = 3200.0
var view_center: Vector2 = Vector2(320, 180)
var wind_strength: float = 0.5
var enabled: bool = true

var _time: float = 0.0
var _tufts: Array = [] # {x, height, phase, kind}


func setup(width: float) -> void:
	level_width = width
	var rng := RandomNumberGenerator.new()
	rng.seed = 19122026
	_tufts.clear()
	var x := 90.0
	while x < level_width:
		_tufts.append({"x": x, "height": rng.randf_range(12.0, 22.0),
			"phase": rng.randf_range(0.0, TAU),
			"kind": "grass" if rng.randf() < 0.72 else "stone"})
		x += rng.randf_range(210.0, 340.0)
	queue_redraw()


func tuft_count() -> int:
	return _tufts.size()


func _process(delta: float) -> void:
	_time += delta
	queue_redraw()


func _draw() -> void:
	if not enabled:
		return
	# Parallax depan: bergeser melawan kamera lebih dari dunia,
	# tetapi hanya ±18px agar tidak terasa meluncur.
	var parallax_shift := -fmod(view_center.x * 0.06, 36.0)
	for tuft in _tufts:
		var x: float = float(tuft.x) + parallax_shift
		if absf(x - view_center.x) > 430.0:
			continue
		var base_y := 359.0
		if str(tuft.kind) == "stone":
			draw_circle(Vector2(x, base_y - 3.0), 9.0,
				Color(0.46, 0.34, 0.24, 0.42))
			draw_circle(Vector2(x + 8.0, base_y - 2.0), 6.0,
				Color(0.52, 0.39, 0.28, 0.38))
		else:
			for blade in range(6):
				var lean := sin(_time * 1.6 + float(tuft.phase)
					+ float(blade) * 0.6) * 2.4 * (0.5 + wind_strength)
				var base := Vector2(x + float(blade - 3) * 3.2, base_y)
				draw_line(base, base + Vector2(lean,
					-float(tuft.height) - float(blade % 3) * 3.0),
					Color(0.34, 0.46, 0.30, 0.46), 2.2)
