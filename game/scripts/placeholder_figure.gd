extends Node2D

signal foot_contact(side)
## Visual placeholder berbentuk/warna rapi untuk semua entitas slice.
##
## Titik asal node adalah titik kaki (tengah bawah). Ukuran mengikuti
## SPESIFIKASI_VISUAL: manusia ±32x48, unta ±64x48.
##
## Mengganti dengan sprite Agen 4 nanti cukup mengganti node "Visual"
## pada pemiliknya dengan Sprite2D/AnimatedSprite2D berjangkar kaki,
## tanpa mengubah logika gameplay.

var kind: String = "npc" # hamza | layl | guard | captive | npc | objek...
var role: String = ""
var facing: int = 1
var walk_phase: float = 0.0
var moving: bool = false
var state: String = "idle" # idle|sitting|bound|freed|fainted|fleeing|open|locked|active|used
var attack_phase: float = 0.0 # 0..1 selama ayunan pedang Hamza
var crouching: bool = false
var crouch_amount: float = 0.0

const SKIN := Color(0.72, 0.47, 0.30)
const SKIN_DARK := Color(0.58, 0.36, 0.22)
const CREAM := Color(0.98, 0.90, 0.74)
const TEAL := Color(0.13, 0.45, 0.45)
const TEAL_DARK := Color(0.08, 0.32, 0.34)
const RUST := Color(0.78, 0.36, 0.20)
const GOLD := Color(0.95, 0.68, 0.25)
const BROWN := Color(0.42, 0.27, 0.16)
const DARK := Color(0.20, 0.14, 0.10)
const CAMEL := Color(0.82, 0.60, 0.36)
const CAMEL_DARK := Color(0.66, 0.45, 0.25)
const STONE := Color(0.76, 0.62, 0.45)
const STONE_DARK := Color(0.58, 0.45, 0.32)
const WATER := Color(0.25, 0.62, 0.78)
const LEAF := Color(0.24, 0.52, 0.30)


func setup(p_kind: String, p_role: String = "", _p_id: String = "") -> void:
	kind = p_kind
	role = p_role
	queue_redraw()


func set_pose(_pose: String) -> void:
	pass # Placeholder tidak punya frame lompat/panjat terpisah.


func apply_squash(amount: float) -> void:
	scale = Vector2(1.0 + amount * 0.14, 1.0 - amount * 0.18)


func flash() -> void:
	modulate = Color(1.8, 1.8, 1.8)


func set_speed_ratio(_value: float) -> void:
	pass


func set_ground_speed(_value: float) -> void:
	pass


func set_air_height(_value: float) -> void:
	pass


func set_light_warmth(_value: float) -> void:
	pass


func light_warmth() -> float:
	return 0.0


func set_facing(value: int) -> void:
	if value != 0 and value != facing:
		facing = value
		queue_redraw()


func set_motion(phase: float, is_moving: bool) -> void:
	walk_phase = phase
	moving = is_moving
	queue_redraw()


func set_state(value: String) -> void:
	if value != state:
		state = value
		queue_redraw()


func _bob() -> float:
	if moving:
		return -absf(sin(walk_phase)) * 2.0
	return sin(walk_phase * 0.35) * 0.6


func _draw() -> void:
	# Bayangan lembut di kaki untuk semua placeholder darat.
	draw_ellipse_shadow(Vector2(0, 1), 20.0 if kind == "layl" else 13.0)
	match kind:
		"layl":
			_draw_camel()
		"water_source":
			_draw_water_source()
		"supplies":
			_draw_supplies()
		"gate":
			_draw_gate()
		"checkpoint":
			_draw_checkpoint()
		"camel_rest":
			_draw_camel_rest()
		"goal":
			_draw_goal()
		_:
			_draw_humanoid()


func draw_ellipse_shadow(center: Vector2, radius: float) -> void:
	var points := PackedVector2Array()
	for i in range(20):
		var angle := TAU * float(i) / 20.0
		points.append(center + Vector2(cos(angle) * radius, sin(angle) * radius * 0.22))
	draw_colored_polygon(points, Color(0.25, 0.15, 0.08, 0.25))


func _palette() -> Dictionary:
	match kind:
		"hamza":
			return {"robe": TEAL, "robe_dark": TEAL_DARK, "wrap": CREAM, "sash": GOLD}
		"guard":
			return {"robe": Color(0.45, 0.24, 0.20), "robe_dark": Color(0.32, 0.16, 0.14),
				"wrap": Color(0.62, 0.30, 0.22), "sash": DARK}
		"captive":
			return {"robe": Color(0.62, 0.55, 0.42), "robe_dark": Color(0.48, 0.42, 0.32),
				"wrap": Color(0.85, 0.78, 0.62), "sash": BROWN}
		_:
			if role == "tetua_aka":
				return {"robe": Color(0.92, 0.84, 0.66), "robe_dark": Color(0.74, 0.64, 0.46),
					"wrap": CREAM, "sash": TEAL}
			if role == "thirsty_child":
				return {"robe": Color(0.88, 0.62, 0.28), "robe_dark": Color(0.70, 0.46, 0.20),
					"wrap": Color(0.55, 0.34, 0.20), "sash": RUST}
			return {"robe": Color(0.70, 0.48, 0.34), "robe_dark": Color(0.54, 0.36, 0.25),
				"wrap": Color(0.88, 0.76, 0.55), "sash": TEAL_DARK}


func _draw_humanoid() -> void:
	var colors := _palette()
	var scale_factor := 0.72 if role == "thirsty_child" else 1.0
	var bob := _bob()
	if state == "fainted":
		# Tumbang menyamping, tanpa darah: musuh pingsan.
		draw_set_transform(Vector2(-4.0 * facing, -5.0), -1.25 * facing, Vector2.ONE)
		_draw_humanoid_body(colors, scale_factor, 0.0)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		# Bintang pusing kecil.
		for offset in [Vector2(-10, -16), Vector2(0, -20), Vector2(10, -16)]:
			draw_circle(offset, 2.0, GOLD)
		return
	if crouching:
		draw_set_transform(Vector2(0, 0), 0.0, Vector2(1.05, 0.86))
		_draw_humanoid_body(colors, scale_factor, bob)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		return
	_draw_humanoid_body(colors, scale_factor, bob)


func _draw_humanoid_body(colors: Dictionary, scale_factor: float, bob: float) -> void:
	var f := float(facing)
	var leg_swing := sin(walk_phase) * 6.0 if moving else 0.0
	var hip := Vector2(0, -20.0 * scale_factor + bob)
	# Kaki / sepatu.
	draw_line(hip, Vector2(-5.0 + leg_swing, -1), colors["robe_dark"], 5.0)
	draw_line(hip, Vector2(5.0 - leg_swing, -1), colors["robe_dark"], 5.0)
	draw_circle(Vector2(-5.0 + leg_swing + 2.0 * f, -1), 3.0, BROWN)
	draw_circle(Vector2(5.0 - leg_swing + 2.0 * f, -1), 3.0, BROWN)
	# Jubah.
	var shoulder_y := -38.0 * scale_factor + bob
	draw_colored_polygon(PackedVector2Array([
		Vector2(-8, shoulder_y), Vector2(8, shoulder_y),
		Vector2(11, -14.0 * scale_factor + bob), Vector2(-11, -14.0 * scale_factor + bob),
	]), colors["robe"])
	draw_line(Vector2(-8, shoulder_y + 4), Vector2(8, shoulder_y + 4), colors["sash"], 4.0)
	# Lengan.
	var arm_swing := -leg_swing * 0.7
	if state == "bound":
		draw_line(Vector2(6 * f, shoulder_y + 4), Vector2(12 * f, shoulder_y + 14), SKIN_DARK, 4.5)
		draw_line(Vector2(-6 * f, shoulder_y + 4), Vector2(10 * f, shoulder_y + 16), SKIN, 4.5)
		# Tali ikatan tawanan.
		draw_line(Vector2(-10, shoulder_y + 10), Vector2(10, shoulder_y + 16), BROWN, 3.0)
		draw_line(Vector2(-10, shoulder_y + 17), Vector2(10, shoulder_y + 11), BROWN, 3.0)
	elif state == "freed":
		draw_line(Vector2(7 * f, shoulder_y + 3), Vector2(14 * f, shoulder_y - 10), SKIN, 4.5)
		draw_line(Vector2(-7 * f, shoulder_y + 3), Vector2(-13 * f, shoulder_y - 8), SKIN_DARK, 4.5)
	else:
		draw_line(Vector2(7 * f, shoulder_y + 3),
			Vector2(12 * f + arm_swing, shoulder_y + 15), SKIN, 4.5)
		draw_line(Vector2(-7 * f, shoulder_y + 3),
			Vector2(-11 * f - arm_swing, shoulder_y + 14), SKIN_DARK, 4.5)
	# Kepala + sorban/penutup kepala.
	var head := Vector2(1.5 * f, -44.0 * scale_factor + bob)
	draw_circle(head, 7.0 * scale_factor, SKIN)
	draw_arc(head + Vector2(0, -1), 7.5 * scale_factor, PI * 0.95, PI * 2.05, 16,
		colors["wrap"], 5.0)
	draw_circle(head + Vector2(0, -6.0 * scale_factor), 4.0 * scale_factor, colors["wrap"])
	# Mata sederhana menghadap arah jalan.
	draw_circle(head + Vector2(3.5 * f, 0), 1.2, DARK)
	if role == "tetua_aka":
		# Janggut putih + tongkat.
		draw_colored_polygon(PackedVector2Array([
			head + Vector2(-4, 3), head + Vector2(5, 3), head + Vector2(1, 13),
		]), Color(0.95, 0.93, 0.88))
		draw_line(Vector2(14 * f, shoulder_y - 4), Vector2(16 * f, -1), BROWN, 3.5)
	if kind == "hamza":
		# Kantong amanah kecil di punggung + lentera padam di pinggang (siang/fajar).
		draw_circle(Vector2(-9 * f, shoulder_y + 10), 6.0, Color(0.78, 0.58, 0.32))
		draw_rect(Rect2(Vector2(9 * f - 3, shoulder_y + 16), Vector2(6, 8)), GOLD)
		draw_rect(Rect2(Vector2(9 * f - 2, shoulder_y + 18), Vector2(4, 4)),
			Color(0.55, 0.42, 0.22))
		if attack_phase > 0.0:
			_draw_sword_swing(f, shoulder_y)
	if kind == "guard":
		# Tombak + perisai kecil membedakan siluet penjaga.
		var spear_x := 15.0 * f
		draw_line(Vector2(spear_x, -58), Vector2(spear_x, -2), BROWN, 3.0)
		draw_colored_polygon(PackedVector2Array([
			Vector2(spear_x - 3, -58), Vector2(spear_x + 3, -58), Vector2(spear_x, -68),
		]), Color(0.75, 0.78, 0.80))
		draw_colored_polygon(PackedVector2Array([
			Vector2(-13 * f, shoulder_y + 2), Vector2(-6 * f, shoulder_y + 2),
			Vector2(-6 * f, shoulder_y + 18), Vector2(-9.5 * f, shoulder_y + 23),
			Vector2(-13 * f, shoulder_y + 18),
		]), Color(0.55, 0.38, 0.24))


func _draw_sword_swing(f: float, shoulder_y: float) -> void:
	# Ayunan pedang ringan: busur terang + bilah pendek, tanpa efek kekerasan.
	var hand := Vector2(12.0 * f, shoulder_y + 10)
	var angle := lerpf(-1.15, 0.75, attack_phase) * f
	var tip := hand + Vector2(cos(angle) * 30.0 * f, sin(angle) * 30.0)
	draw_arc(Vector2(4.0 * f, shoulder_y + 10), 34.0,
		-1.2 if f > 0 else PI - 0.75, 0.8 if f > 0 else PI + 1.2,
		20, Color(1.0, 0.92, 0.70, 0.45), 5.0)
	draw_line(hand, tip, Color(0.88, 0.90, 0.92), 3.5)
	draw_line(hand, hand + Vector2(-4.0 * f, 3), GOLD, 4.0)


func _draw_camel() -> void:
	var f := float(facing)
	var bob := _bob()
	var sitting := state == "sitting"
	var body_y := -30.0 + bob + (8.0 if sitting else 0.0)
	# Kaki.
	if sitting:
		draw_line(Vector2(-16, body_y + 10), Vector2(-22, -2), CAMEL_DARK, 6.0)
		draw_line(Vector2(14, body_y + 10), Vector2(24, -2), CAMEL_DARK, 6.0)
	else:
		var swing := sin(walk_phase) * 7.0 if moving else 0.0
		for leg in [[-18.0, swing], [-10.0, -swing], [12.0, -swing], [20.0, swing]]:
			draw_line(Vector2(leg[0], body_y + 8), Vector2(leg[0] + leg[1], -1),
				CAMEL_DARK, 5.5)
	# Badan + punuk.
	draw_colored_polygon(PackedVector2Array([
		Vector2(-26, body_y), Vector2(-18, body_y - 12), Vector2(8, body_y - 14),
		Vector2(24, body_y - 6), Vector2(26, body_y + 8), Vector2(12, body_y + 14),
		Vector2(-16, body_y + 14), Vector2(-26, body_y + 8),
	]), CAMEL)
	draw_circle(Vector2(-4, body_y - 13), 10.0, CAMEL)
	# Pelana + perbekalan + gulungan.
	draw_rect(Rect2(Vector2(-14, body_y - 22), Vector2(22, 10)), RUST)
	draw_rect(Rect2(Vector2(-14, body_y - 22), Vector2(22, 3)), GOLD)
	draw_circle(Vector2(-20, body_y - 8), 7.0, TEAL)
	draw_circle(Vector2(14, body_y - 10), 6.0, Color(0.78, 0.58, 0.32))
	# Leher + kepala tenang.
	var neck_base := Vector2(22.0 * f, body_y - 8)
	var head := Vector2(38.0 * f, body_y - 30 + (4.0 if sitting else 0.0))
	draw_line(neck_base, head, CAMEL, 11.0)
	draw_circle(head, 8.0, CAMEL)
	draw_colored_polygon(PackedVector2Array([
		head + Vector2(4 * f, -4), head + Vector2(16 * f, 0), head + Vector2(5 * f, 5),
	]), CAMEL_DARK)
	draw_circle(head + Vector2(3 * f, -2), 1.5, DARK)
	# Telinga + lonceng kecil.
	draw_line(head + Vector2(-4 * f, -6), head + Vector2(-7 * f, -12), CAMEL_DARK, 3.0)
	draw_circle(Vector2(28.0 * f, body_y - 12), 3.5, GOLD)
	# Ekor.
	draw_line(Vector2(-26, body_y - 2), Vector2(-32, body_y + 14), CAMEL_DARK, 4.0)
	draw_circle(Vector2(-32, body_y + 16), 3.5, BROWN)


func _draw_water_source() -> void:
	# Sumur/jar air batu dengan permukaan biru.
	draw_rect(Rect2(Vector2(-22, -26), Vector2(44, 26)), STONE)
	draw_rect(Rect2(Vector2(-22, -26), Vector2(44, 6)), STONE_DARK)
	draw_rect(Rect2(Vector2(-17, -24), Vector2(34, 5)), WATER)
	for x in [-14.0, 0.0, 14.0]:
		draw_line(Vector2(x, -18), Vector2(x, -2), STONE_DARK, 2.0)
	# Tiang + ember.
	draw_line(Vector2(-20, -26), Vector2(-20, -52), BROWN, 4.0)
	draw_line(Vector2(20, -26), Vector2(20, -52), BROWN, 4.0)
	draw_line(Vector2(-22, -52), Vector2(22, -52), BROWN, 4.0)
	draw_line(Vector2(0, -52), Vector2(0, -36), BROWN, 2.0)
	draw_rect(Rect2(Vector2(-6, -36), Vector2(12, 9)), Color(0.62, 0.42, 0.24))
	# Kilau air.
	draw_line(Vector2(-12, -22), Vector2(-4, -22), Color(0.85, 0.96, 1.0), 2.0)
	draw_line(Vector2(4, -21), Vector2(13, -21), Color(0.85, 0.96, 1.0), 2.0)


func _draw_supplies() -> void:
	if state == "used":
		return
	# Keranjang kurma.
	draw_colored_polygon(PackedVector2Array([
		Vector2(-14, -14), Vector2(14, -14), Vector2(10, 0), Vector2(-10, 0),
	]), Color(0.72, 0.50, 0.26))
	draw_line(Vector2(-14, -14), Vector2(14, -14), BROWN, 3.0)
	for pos in [Vector2(-8, -17), Vector2(0, -20), Vector2(8, -17), Vector2(-4, -15),
			Vector2(5, -15)]:
		draw_circle(pos, 4.5, Color(0.48, 0.24, 0.14))
	draw_line(Vector2(0, -20), Vector2(4, -27), LEAF, 3.0)


func _draw_gate() -> void:
	# Gerbang kayu tinggi; asal di tengah bawah, tinggi ±112.
	draw_rect(Rect2(Vector2(-24, -112), Vector2(10, 112)), STONE_DARK)
	draw_rect(Rect2(Vector2(14, -112), Vector2(10, 112)), STONE_DARK)
	draw_rect(Rect2(Vector2(-28, -120), Vector2(56, 12)), STONE)
	if state == "open":
		# Daun pintu terbuka ke samping.
		draw_rect(Rect2(Vector2(-34, -104), Vector2(10, 104)), Color(0.55, 0.36, 0.20))
		draw_rect(Rect2(Vector2(24, -104), Vector2(10, 104)), Color(0.55, 0.36, 0.20))
	else:
		draw_rect(Rect2(Vector2(-14, -104), Vector2(14, 104)), Color(0.62, 0.42, 0.24))
		draw_rect(Rect2(Vector2(0, -104), Vector2(14, 104)), Color(0.56, 0.38, 0.21))
		for y in [-88.0, -56.0, -24.0]:
			draw_line(Vector2(-14, y), Vector2(14, y), BROWN, 4.0)
		# Rantai + gembok.
		draw_line(Vector2(-14, -58), Vector2(14, -48), Color(0.35, 0.35, 0.38), 3.0)
		draw_rect(Rect2(Vector2(-6, -56), Vector2(12, 14)), GOLD)
		draw_circle(Vector2(0, -49), 2.5, DARK)


func _draw_checkpoint() -> void:
	# Tiang lentera checkpoint; menyala hangat bila aktif.
	draw_line(Vector2(0, 0), Vector2(0, -56), BROWN, 5.0)
	draw_line(Vector2(0, -56), Vector2(14, -56), BROWN, 4.0)
	var lit := state == "active"
	if lit:
		draw_circle(Vector2(14, -44), 18.0, Color(1.0, 0.78, 0.35, 0.28))
	draw_rect(Rect2(Vector2(7, -54), Vector2(14, 18)), DARK)
	draw_rect(Rect2(Vector2(10, -51), Vector2(8, 12)),
		Color(1.0, 0.82, 0.42) if lit else Color(0.62, 0.55, 0.42))
	draw_circle(Vector2(0, -2), 7.0, STONE_DARK)


func _draw_camel_rest() -> void:
	# Tikar + mangkuk air: tanda tempat aman Layl menunggu.
	draw_rect(Rect2(Vector2(-34, -5), Vector2(68, 5)), RUST)
	draw_rect(Rect2(Vector2(-34, -5), Vector2(68, 2)), GOLD)
	draw_colored_polygon(PackedVector2Array([
		Vector2(18, -12), Vector2(36, -12), Vector2(32, -4), Vector2(22, -4),
	]), TEAL_DARK)
	draw_rect(Rect2(Vector2(20, -13), Vector2(14, 3)), WATER)
	# Kurma penanda.
	draw_circle(Vector2(-24, -9), 4.0, Color(0.48, 0.24, 0.14))
	draw_circle(Vector2(-16, -9), 4.0, Color(0.48, 0.24, 0.14))


func _draw_goal() -> void:
	# Lengkung kurma penanda jalan keluar oasis.
	for side in [-1.0, 1.0]:
		var base := Vector2(34.0 * side, 0)
		draw_line(base, base + Vector2(-8.0 * side, -92), BROWN, 8.0)
		var top := base + Vector2(-8.0 * side, -92)
		for angle in [-2.6, -2.0, -1.4, -0.8, -0.2]:
			var tip := top + Vector2(cos(angle + (0.5 if side > 0 else 0.0)) * 42.0,
				sin(angle) * 24.0 - 8.0)
			draw_line(top, tip, LEAF, 5.0)
		draw_circle(top + Vector2(0, 6), 5.0, GOLD)
