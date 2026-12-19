extends Node2D
## Environment hidup hemat HP lemah: awan, burung, daun angin, debu
## melayang, api/asap/percik, cahaya lentera berdenyut, kain berkibar,
## rumput bergoyang. Semua digambar prosedural dalam satu node (tanpa
## node per partikel), fase tiap elemen berbeda, hanya yang dekat kamera
## yang digambar, dan laju update dibatasi menurut kualitas.
##
## Aturan menyatu (koreksi pemilik, gaya Metal Slug): sprite pohon
## utuh TIDAK pernah digerakkan/dirotasi — itu yang membuat pohon
## ketara tempelan. Hanya pelepah/daun halus yang boleh bergerak bila
## Agen 4 menyediakan aset pelepahnya (register_frond_anchor), dengan
## rotasi sangat kecil di mahkota. Elemen prosedural memakai warna
## palet adegan yang diredam, bayangan kontak, dan alpha berkabut
## hangat agar duduk di kedalaman yang sama dengan latar. Elemen yang
## belum menyatu dapat dimatikan lewat overlay_enabled / kualitas
## Ringan tanpa mematikan seluruh environment.

const BUDGETS := {
	"rendah": {"clouds": 3, "birds": 0, "leaves": 0, "motes": 6,
		"smoke": 0, "sparks": 0, "update_hz": 15.0},
	"sedang": {"clouds": 5, "birds": 3, "leaves": 12, "motes": 14,
		"smoke": 7, "sparks": 5, "update_hz": 24.0},
	"tinggi": {"clouds": 7, "birds": 5, "leaves": 24, "motes": 24,
		"smoke": 13, "sparks": 10, "update_hz": 40.0},
}

var quality: String = "sedang"
var level_width: float = 3200.0
var view_center: Vector2 = Vector2(320, 180)
var fire_anchors: Array = [] # Vector2 titik api unggun
var lantern_anchors: Array = [] # Vector2 lentera checkpoint
var cloth_anchors: Array = [] # Vector2 tenda/kain pasar
var grass_anchors: Array = [] # Vector2 rumpun rumput/tanaman
var frond_anchors: Array = [] # {pos, texture, phase} pelepah saja
var overlay_enabled: bool = true # fallback matikan elemen tempelan

var _time: float = 0.0
var _accumulator: float = 0.0
var _clouds: Array = []
var _birds: Array = []
var _particles: Array = [] # {kind,pos,vel,life,max_life,phase,size}
var _rng := RandomNumberGenerator.new()


func setup(width: float, quality_value: String) -> void:
	level_width = width
	_rng.seed = 20261219 # deterministik: fase sama di semua perangkat
	set_quality(quality_value)


## Daftarkan aset pelepah kurma Agen 4 (bukan pohon utuh). Batang
## tetap milik latar statis; hanya pelepah berayun ±0,6 derajat.
func register_frond_anchor(pos: Vector2, texture: Texture2D) -> void:
	frond_anchors.append({"pos": pos, "texture": texture,
		"phase": randf_range(0.0, TAU)})


func set_overlay_enabled(value: bool) -> void:
	overlay_enabled = value
	queue_redraw()


## Kekuatan angin 0..1, satu fase bersama untuk rumput, kain,
## pelepah, dan volume desis daun di audio — gerak dan bunyi sefase.
func wind_strength() -> float:
	return 0.5 + 0.5 * sin(_time * 0.55) * sin(_time * 0.23 + 1.3)


func set_quality(value: String) -> void:
	quality = value if BUDGETS.has(value) else "sedang"
	_rebuild()


func particle_count() -> int:
	return _particles.size()


func element_count() -> int:
	return _clouds.size() + _birds.size() + _particles.size() \
		+ fire_anchors.size() + lantern_anchors.size() \
		+ cloth_anchors.size() + grass_anchors.size()


func _budget(key: String) -> int:
	return int(BUDGETS[quality].get(key, 0))


func _rebuild() -> void:
	_clouds.clear()
	_birds.clear()
	_particles.clear()
	for i in range(_budget("clouds")):
		_clouds.append({
			"x": _rng.randf_range(0.0, level_width),
			"y": _rng.randf_range(26.0, 92.0),
			"speed": _rng.randf_range(4.0, 9.0),
			"scale": _rng.randf_range(0.7, 1.5),
			"phase": _rng.randf_range(0.0, TAU),
		})
	for i in range(_budget("birds")):
		_birds.append({
			"x": _rng.randf_range(0.0, level_width),
			"y": _rng.randf_range(52.0, 118.0),
			"speed": _rng.randf_range(22.0, 34.0),
			"phase": _rng.randf_range(0.0, TAU),
		})
	for i in range(_budget("leaves")):
		_particles.append(_make_particle("leaf", true))
	for i in range(_budget("motes")):
		_particles.append(_make_particle("mote", true))
	for i in range(_budget("smoke")):
		_particles.append(_make_particle("smoke", true))
	for i in range(_budget("sparks")):
		_particles.append(_make_particle("spark", true))
	queue_redraw()


func _make_particle(kind: String, random_age: bool = false) -> Dictionary:
	var pos := Vector2(_rng.randf_range(0.0, level_width),
		_rng.randf_range(120.0, 318.0))
	var vel := Vector2.ZERO
	var life := _rng.randf_range(3.0, 7.0)
	match kind:
		"leaf":
			vel = Vector2(_rng.randf_range(14.0, 30.0), _rng.randf_range(4.0, 12.0))
		"mote":
			vel = Vector2(_rng.randf_range(5.0, 13.0), _rng.randf_range(-3.0, 3.0))
			life = _rng.randf_range(5.0, 10.0)
		"smoke":
			if not fire_anchors.is_empty():
				pos = fire_anchors[_rng.randi() % fire_anchors.size()] \
					+ Vector2(_rng.randf_range(-4.0, 4.0), -8.0)
			vel = Vector2(_rng.randf_range(3.0, 9.0), _rng.randf_range(-20.0, -13.0))
			life = _rng.randf_range(2.4, 4.2)
		"spark":
			if not fire_anchors.is_empty():
				pos = fire_anchors[_rng.randi() % fire_anchors.size()] \
					+ Vector2(_rng.randf_range(-6.0, 6.0), -4.0)
			vel = Vector2(_rng.randf_range(-7.0, 10.0), _rng.randf_range(-34.0, -20.0))
			life = _rng.randf_range(0.7, 1.5)
	return {"kind": kind, "pos": pos, "vel": vel,
		"life": life * (_rng.randf_range(0.15, 1.0) if random_age else 1.0),
		"max_life": life, "phase": _rng.randf_range(0.0, TAU),
		"size": _rng.randf_range(1.4, 2.8)}


func _process(delta: float) -> void:
	# Batasi laju update menurut kualitas; gerak tetap lembut karena
	# memakai waktu terakumulasi, bukan langkah per frame render.
	_accumulator += delta
	var step := 1.0 / float(BUDGETS[quality].get("update_hz", 24.0))
	if _accumulator < step:
		return
	var dt := _accumulator
	_accumulator = 0.0
	_time += dt
	for cloud in _clouds:
		cloud.x = fmod(cloud.x + cloud.speed * dt, level_width + 240.0) - 120.0
	for bird in _birds:
		bird.x = fmod(bird.x + bird.speed * dt, level_width + 160.0) - 80.0
	for i in range(_particles.size()):
		var particle: Dictionary = _particles[i]
		particle.life -= dt
		if particle.life <= 0.0:
			_particles[i] = _make_particle(str(particle.kind))
			continue
		var sway: float = sin(_time * 1.7 + float(particle.phase)) * 9.0
		particle.pos += (particle.vel + Vector2(0, sway * 0.35)) * dt
		if particle.pos.x > level_width + 30.0:
			particle.pos.x = -20.0
	queue_redraw()


func _near_view(pos: Vector2, margin: float = 420.0) -> bool:
	return absf(pos.x - view_center.x) < margin


func _draw() -> void:
	_draw_clouds_and_birds()
	_draw_fronds()
	_draw_glows()
	if overlay_enabled and quality != "rendah":
		_draw_cloth_and_grass()
	_draw_particles()


func _draw_fronds() -> void:
	if not overlay_enabled:
		return
	for frond in frond_anchors:
		var pos: Vector2 = frond.pos
		if not _near_view(pos, 520.0):
			continue
		var texture: Texture2D = frond.texture
		if texture == null:
			continue
		# Ayunan pelepah sangat halus di mahkota, batang tidak bergerak.
		var angle := sin(_time * 0.9 + float(frond.phase)) \
			* deg_to_rad(0.6) * (0.5 + wind_strength())
		draw_set_transform(pos, angle, Vector2.ONE)
		draw_texture(texture, Vector2(-texture.get_width() * 0.5,
			-texture.get_height() * 0.85),
			Color(1.0, 0.97, 0.92, 0.96))
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


func _draw_clouds_and_birds() -> void:
	for cloud in _clouds:
		var pos := Vector2(cloud.x, cloud.y + sin(_time * 0.16 + cloud.phase) * 3.0)
		if not _near_view(pos, 520.0):
			continue
		var s: float = cloud.scale
		var color := Color(0.99, 0.90, 0.80, 0.26)
		draw_circle(pos, 17.0 * s, color)
		draw_circle(pos + Vector2(19, 3) * s, 13.0 * s, color)
		draw_circle(pos + Vector2(-19, 4) * s, 12.0 * s, color)
		draw_rect(Rect2(pos + Vector2(-28, 2) * s, Vector2(56, 10) * s), color)
	for bird in _birds:
		var pos := Vector2(bird.x, bird.y + sin(_time * 0.9 + bird.phase) * 5.0)
		if not _near_view(pos):
			continue
		# Sayap mengepak lembut: dua lengkung yang membuka-menutup.
		var flap := sin(_time * 7.0 + bird.phase) * 3.2
		var color := Color(0.42, 0.33, 0.28, 0.55)
		draw_line(pos, pos + Vector2(-6, -2.0 - flap), color, 1.6)
		draw_line(pos, pos + Vector2(6, -2.0 - flap), color, 1.6)


func _draw_glows() -> void:
	# Cahaya api & lentera berdenyut dengan fase berbeda tiap titik.
	for i in range(fire_anchors.size()):
		var pos: Vector2 = fire_anchors[i]
		if not _near_view(pos):
			continue
		# Bayangan kontak agar api duduk di tanah, bukan melayang.
		draw_circle(pos + Vector2(0, 1), 13.0, Color(0.30, 0.19, 0.10, 0.30))
		var pulse := 0.82 + 0.18 * sin(_time * 5.3 + float(i) * 1.7) \
			+ 0.07 * sin(_time * 11.0 + float(i))
		draw_circle(pos + Vector2(0, -8), 30.0 * pulse,
			Color(1.0, 0.62, 0.25, 0.13))
		draw_circle(pos + Vector2(0, -8), 16.0 * pulse,
			Color(1.0, 0.74, 0.34, 0.18))
		# Api kecil berlapis yang bergoyang tertiup angin.
		var sway := sin(_time * 6.0 + float(i) * 2.3) * 2.4
		draw_colored_polygon(PackedVector2Array([
			pos + Vector2(-7, 0), pos + Vector2(7, 0),
			pos + Vector2(sway, -19.0 * pulse)]),
			Color(0.95, 0.48, 0.16, 0.9))
		draw_colored_polygon(PackedVector2Array([
			pos + Vector2(-4, 0), pos + Vector2(4, 0),
			pos + Vector2(sway * 0.7, -12.0 * pulse)]),
			Color(1.0, 0.80, 0.38, 0.95))
	for i in range(lantern_anchors.size()):
		var pos: Vector2 = lantern_anchors[i]
		if not _near_view(pos):
			continue
		var pulse := 0.88 + 0.12 * sin(_time * 3.1 + float(i) * 2.1)
		draw_circle(pos, 20.0 * pulse, Color(1.0, 0.82, 0.45, 0.14))
		draw_circle(pos, 5.0 * pulse, Color(1.0, 0.88, 0.55, 0.5))


func _draw_cloth_and_grass() -> void:
	# Kain/pennant pasar berkibar: segitiga kecil bergelombang angin.
	for i in range(cloth_anchors.size()):
		var pos: Vector2 = cloth_anchors[i]
		if not _near_view(pos):
			continue
		for j in range(4):
			var base := pos + Vector2(j * 13.0, sin(_time * 2.2
				+ float(i * 4 + j) * 0.8) * 1.6)
			var wave := sin(_time * 3.4 + float(i * 4 + j) * 1.1) \
				* 2.0 * (0.5 + wind_strength())
			var colors := [Color(0.78, 0.46, 0.34, 0.88),
				Color(0.88, 0.72, 0.46, 0.88), Color(0.42, 0.60, 0.56, 0.88),
				Color(0.66, 0.52, 0.66, 0.88)]
			draw_colored_polygon(PackedVector2Array([
				base, base + Vector2(11, 0),
				base + Vector2(5.5 + wave, 10)]), colors[j])
	# Rumpun rumput/tanaman bergoyang, tiap rumpun fase sendiri.
	for i in range(grass_anchors.size()):
		var pos: Vector2 = grass_anchors[i]
		if not _near_view(pos):
			continue
		draw_circle(pos + Vector2(0, 1), 9.0, Color(0.30, 0.19, 0.10, 0.22))
		for j in range(5):
			var lean := sin(_time * 1.9 + float(i) * 1.3 + float(j) * 0.7) \
				* 2.2 * (0.5 + wind_strength())
			var base := pos + Vector2((j - 2) * 3.4, 0)
			draw_line(base, base + Vector2(lean, -11.0 - float(j % 3) * 2.4),
				Color(0.44, 0.58, 0.38, 0.80), 1.7)


func _draw_particles() -> void:
	for particle in _particles:
		var pos: Vector2 = particle.pos
		if not _near_view(pos):
			continue
		var life_ratio: float = clampf(float(particle.life) / float(particle.max_life), 0.0, 1.0)
		var fade := sin(life_ratio * PI)
		match str(particle.kind):
			"leaf":
				var angle: float = _time * 2.4 + float(particle.phase)
				var dir: Vector2 = Vector2(cos(angle), sin(angle)) * float(particle.size) * 1.7
				draw_line(pos - dir, pos + dir,
					Color(0.45, 0.66, 0.36, 0.75 * fade), 2.0)
			"mote":
				draw_circle(pos, particle.size * 0.62,
					Color(1.0, 0.90, 0.70, 0.34 * fade))
			"smoke":
				var radius: float = lerpf(9.0, 3.0, life_ratio)
				draw_circle(pos, radius, Color(0.62, 0.58, 0.55, 0.20 * fade))
			"spark":
				draw_circle(pos, particle.size * 0.55,
					Color(1.0, 0.76, 0.34, 0.9 * fade))
