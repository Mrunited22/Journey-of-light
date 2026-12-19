extends Node2D
## Umpan balik visual ringan: debu langkah/mendarat, kilau air &
## checkpoint, hati kecil, dan teks melayang. Semua partikel digambar
## sendiri dengan pool terbatas (maks ±90) agar HP lemah tetap ringan;
## tidak ada tekstur dan tidak ada alokasi per-frame yang besar.

const MAX_PARTICLES := 90

var budget: int = 90 # mengikuti kualitas environment pemain

var _particles: Array = [] # {pos, vel, life, max_life, radius, color, gravity}
var _texts: Array = [] # {pos, text, life, color}


func set_quality(value: String) -> void:
	budget = {"rendah": 36, "sedang": 64, "tinggi": 90}.get(value, 64)
	while _particles.size() > budget:
		_particles.pop_back()


func spawn_dust(at: Vector2, count: int = 6, spread: float = 34.0,
		tint: Color = Color(0.92, 0.78, 0.56)) -> void:
	for i in range(count):
		if _particles.size() >= mini(budget, MAX_PARTICLES):
			return
		var angle := randf_range(-PI, 0.0)
		var speed := randf_range(10.0, spread)
		_particles.append({
			"pos": at + Vector2(randf_range(-8.0, 8.0), randf_range(-3.0, 0.0)),
			"vel": Vector2(cos(angle) * speed, sin(angle) * speed * 0.45),
			"life": 0.0,
			"max_life": randf_range(0.35, 0.7),
			"radius": randf_range(2.0, 4.5),
			"color": tint,
			"gravity": -14.0, # debu pasir melayang naik perlahan lalu hilang
		})


func spawn_sparkle(at: Vector2, count: int = 10,
		tint: Color = Color(1.0, 0.86, 0.45)) -> void:
	for i in range(count):
		if _particles.size() >= mini(budget, MAX_PARTICLES):
			return
		var angle := randf_range(0.0, TAU)
		var speed := randf_range(14.0, 46.0)
		_particles.append({
			"pos": at,
			"vel": Vector2(cos(angle) * speed, sin(angle) * speed - 22.0),
			"life": 0.0,
			"max_life": randf_range(0.4, 0.85),
			"radius": randf_range(1.6, 3.2),
			"color": tint,
			"gravity": 30.0,
		})


func spawn_hearts(at: Vector2, count: int = 3) -> void:
	for i in range(count):
		_texts.append({
			"pos": at + Vector2(randf_range(-14.0, 14.0), randf_range(-8.0, 4.0)),
			"text": "♥",
			"life": 0.0,
			"color": Color(0.92, 0.42, 0.38),
		})


func spawn_text(at: Vector2, text: String,
		tint: Color = Color(1.0, 0.90, 0.68)) -> void:
	_texts.append({"pos": at, "text": text, "life": 0.0, "color": tint})


func active_count() -> int:
	return _particles.size() + _texts.size()


func _process(delta: float) -> void:
	if _particles.is_empty() and _texts.is_empty():
		return
	for particle in _particles:
		particle["life"] = float(particle["life"]) + delta
		var vel: Vector2 = particle["vel"]
		vel.y += float(particle["gravity"]) * delta
		vel *= maxf(1.0 - delta * 2.4, 0.0)
		particle["vel"] = vel
		particle["pos"] = (particle["pos"] as Vector2) + vel * delta
	_particles = _particles.filter(
		func(p) -> bool: return float(p["life"]) < float(p["max_life"]))
	for item in _texts:
		item["life"] = float(item["life"]) + delta
		item["pos"] = (item["pos"] as Vector2) + Vector2(0, -26.0) * delta
	_texts = _texts.filter(func(t) -> bool: return float(t["life"]) < 1.15)
	queue_redraw()


func _draw() -> void:
	for particle in _particles:
		var ratio := 1.0 - float(particle["life"]) / float(particle["max_life"])
		var color: Color = particle["color"]
		color.a = 0.55 * ratio
		draw_circle(particle["pos"], float(particle["radius"]) * (1.6 - ratio * 0.6),
			color)
	var font := ThemeDB.fallback_font
	for item in _texts:
		var ratio := 1.0 - float(item["life"]) / 1.15
		var color: Color = item["color"]
		color.a = clampf(ratio * 1.6, 0.0, 1.0)
		draw_string(font, (item["pos"] as Vector2) + Vector2(-10, 0),
			str(item["text"]), HORIZONTAL_ALIGNMENT_CENTER, 20.0, 17, color)
