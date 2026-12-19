extends Node2D

signal foot_contact(side)
## Visual sprite Agen 4 (game/assets/) dengan API yang sama seperti
## placeholder_figure.gd, supaya pemilik entitas tidak berubah.
## Titik asal node adalah titik kaki; frame sheet berbaseline y=47
## sesuai art-source/ASSET_MANIFEST.md.
##
## Bila aset belum ada (mis. koordinator menggabung gameplay lebih
## dulu), has_sprite() mengembalikan false dan pemilik memakai
## placeholder bentuk/warna.

var kind: String = "npc"
var role: String = ""
var entity_id: String = ""
var facing: int = 1
var state: String = "idle"
var attack_phase: float = 0.0
var crouching: bool = false

var _sprite: AnimatedSprite2D
var _pose: String = "idle"
var _moving: bool = false
var _base_scale: float = 1.0
var _squash: float = 0.0 # -1..1, memantul kembali ke 0
var _flash: float = 0.0
var _speed_ratio: float = 1.0
var _target_speed_ratio: float = 1.0
var _ground_speed: float = 0.0
var _cycle_distance: float = 88.0 # jarak tanah per satu siklus jalan penuh
var _walk_frames: int = 6
var _gait_phase: float = 0.0
var _last_walk_frame: int = -1
var _contact_frames: Array = [] # kosong = awal & tengah siklus
var _air_height: float = 0.0
var crouch_amount: float = 0.0 # 0 berdiri .. 1 tunduk penuh, bertransisi halus
var _light_warmth: float = 0.0 # 0 cahaya fajar .. 1 dekat api/lentera
var _light_target: float = 0.0
const DAWN_TINT := Color(1.0, 0.975, 0.93) # menyatu cahaya fajar latar
const FIRE_TINT := Color(1.12, 0.94, 0.76)

# kind/role -> [path sheet, lebar frame, tinggi frame, skala]
const SHEETS := {
	"hamza": ["res://assets/sprites/hamza_sheet.png", 32, 48, 1.0],
	"layl": ["res://assets/sprites/layl_sheet.png", 64, 48, 1.0],
	"guard": ["res://assets/sprites/penjaga_sheet.png", 32, 48, 1.0],
	"captive": ["res://assets/sprites/tawanan_sheet.png", 32, 48, 1.0],
	"tetua_aka": ["res://assets/sprites/tetua_aka_sheet.png", 32, 48, 1.0],
	"thirsty_child": ["res://assets/sprites/anak_kecil_sheet.png", 32, 48, 1.0],
	"villager": ["res://assets/sprites/warga_sheet.png", 32, 48, 1.0],
}
# Versi visual TIDAK dikunci final. Pemilik menolak bukti terpadu v3
# (masih tempelan); Agen 4 membuat v4 mendasar. Jalur menerima v4:
# ProjectSettings "journey/visual_version" = "v1" | "v3" | "v4"
# (bawaan v1; saklar lama "journey/visual_v3" tetap dihormati).
# Bila file versi terpilih belum ada, otomatis turun ke versi di
# bawahnya tanpa mengubah gameplay. Skala v3/v4 dihitung dari tinggi
# tampil target agar ukuran karakter konsisten berapa pun sel asetnya.
const SHEETS_V3 := {
	"hamza": ["res://assets/sprites_v3/hamza_v3_sheet.png", 96, 128, 0.375],
	"layl": ["res://assets/sprites_v3/layl_v3_sheet.png", 176, 128, 0.375],
}
# Konvensi aset v4 Agen 4: sheet per karakter di sprites_v4/, sel
# boleh berbeda; elemen ke-4 adalah tinggi tampil target di dunia
# 640x360 (manusia 48, Layl 52), skala = target / tinggi sel.
const SHEETS_V4 := {
	"hamza": ["res://assets/sprites_v4/hamza_idle_v4.png", 96, 128, 56.0],
	"layl": ["res://assets/sprites_v4/layl_v4.png", 176, 128, 60.0],
	"guard": ["res://assets/sprites_v4/penjaga_v4.png", 96, 128, 56.0],
	"captive": ["res://assets/sprites_v4/tawanan_v4.png", 128, 128, 56.0],
	"tetua_aka": ["res://assets/sprites_v4/tetua_aka_v4.png", 96, 128, 56.0],
	"thirsty_child": ["res://assets/sprites_v4/anak_kecil_v4.png", 96, 128, 52.0],
	"villager": ["res://assets/sprites_v4/warga_v4.png", 96, 128, 56.0],
}
const SHEETS_V5 := {
	"hamza": ["res://assets/sprites_v5/hamza_v5_sheet.png", 96, 128, 56.0],
	"layl": ["res://assets/sprites_v5/layl_v5_sheet.png", 176, 128, 60.0],
	"guard": ["res://assets/sprites_v5/penjaga_v5_sheet.png", 96, 128, 56.0],
	"captive": ["res://assets/sprites_v5/tawanan_v5_sheet.png", 96, 128, 56.0],
	"tetua_aka": ["res://assets/sprites_v5/tetua_aka_v5_sheet.png", 96, 128, 56.0],
	"thirsty_child": ["res://assets/sprites_v5/anak_kecil_v5_sheet.png", 96, 128, 52.0],
	"villager": ["res://assets/sprites_v5/warga_v5_sheet.png", 96, 128, 56.0],
}
# Gait v5 pose kunci tegas: sheet jalan terpisah + timing JSON.
# Kontrak timing (gait_timing_v5.json):
# {"hamza": {"frames": 12, "cell": [144, 192], "fps": 12,
#   "cycle_distance_world_px": 96, "contact_frames": [0, 6],
#   "frame_durations": [1.3, 1, 1, ...]}}  # durasi relatif, pose
# kunci boleh ditahan lebih lama agar terbaca seperti Permata.
const GAIT_SHEETS_V5 := {
	"hamza": "res://assets/sprites_v4/hamza_walk8key_sheet.png",
	"layl": "res://assets/sprites_v4/layl_walk8key_sheet.png",
}
const GAIT_TIMING_V5 := "res://assets/sprites_v4/walk_timing_v5.json"
# Jarak siklus dunia hasil audit: timing Agen 4 (122px/dtk pada
# tinggi render 124, siklus 0,9dtk) setara siklus ±50px dunia;
# kecepatan jalan diturunkan ke 112 dan siklus dipakai 68px agar
# pose kunci terbaca ±13fps efektif tanpa kaki meluncur.
const GAIT_CYCLE_WORLD := {"hamza": 68.0, "layl": 84.0}
const PROPS := {
	"well": ["res://assets/props/prop_well.png", 64, 80, 1.0],
	"water_jar": ["res://assets/oasis_original/prop_kendi_air.png", 128, 128, 0.28],
	"supplies": ["res://assets/oasis_original/prop_peti_kurma.png", 128, 128, 0.28],
	"gate": ["res://assets/props/prop_gate.png", 72, 88, 1.0],
	"checkpoint": ["res://assets/props/prop_lantern.png", 16, 24, 2.0],
}


static func _sheet_key(p_kind: String, p_role: String, p_id: String) -> String:
	if p_kind == "npc":
		return p_role if SHEETS.has(p_role) else "villager"
	if p_kind == "water_source":
		return "well" if "well" in p_id else "water_jar"
	return p_kind


static func visual_version() -> String:
	var version := str(ProjectSettings.get_setting("journey/visual_version", ""))
	if version in ["v1", "v3", "v4", "v5"]:
		return version
	return "v3" if bool(ProjectSettings.get_setting("journey/visual_v3", false)) else "v1"


static func visual_v3_enabled() -> bool:
	return visual_version() in ["v3", "v4", "v5"]


static func _spec_for(key: String) -> Array:
	var version := visual_version()
	if version == "v5" and SHEETS_V5.has(key) \
			and ResourceLoader.exists(str(SHEETS_V5[key][0])):
		return SHEETS_V5[key]
	if version in ["v4", "v5"] and SHEETS_V4.has(key) \
			and ResourceLoader.exists(str(SHEETS_V4[key][0])):
		return SHEETS_V4[key]
	if version in ["v3", "v4", "v5"] and SHEETS_V3.has(key) \
			and ResourceLoader.exists(str(SHEETS_V3[key][0])):
		return SHEETS_V3[key]
	return SHEETS.get(key, PROPS.get(key, []))


static func spec_is_detailed(key: String) -> bool:
	# Sheet detail (v3/v4) yang diskala turun: filter lembut anti-halo.
	var spec := _spec_for(key)
	return not spec.is_empty() and int(spec[2]) > 64


static func has_sprite(p_kind: String, p_role: String = "",
		p_id: String = "") -> bool:
	var key := _sheet_key(p_kind, p_role, p_id)
	var spec = _spec_for(key)
	if spec.is_empty():
		return false
	return ResourceLoader.exists(str(spec[0]))


func setup(p_kind: String, p_role: String = "", p_id: String = "") -> void:
	kind = p_kind
	role = p_role
	entity_id = p_id
	var key := _sheet_key(kind, role, entity_id)
	var spec = _spec_for(key)
	var is_v3 := spec_is_detailed(key)
	_sprite = AnimatedSprite2D.new()
	_sprite.name = "Sprite"
	if spec.is_empty() or not ResourceLoader.exists(str(spec[0])):
		add_child(_sprite)
		return
	var texture := load(str(spec[0])) as Texture2D
	var frame_w := int(spec[1])
	var frame_h := int(spec[2])
	var frames := SpriteFrames.new()
	frames.remove_animation("default")
	var frame_count := int(texture.get_width()) / frame_w
	if is_v3 and kind == "hamza":
		# animation_data_v3.json: idle4, jalan8, lompat2, panjat2.
		_add_animation(frames, texture, "idle", _range(0, 4), frame_w, frame_h, 4.0)
		_add_animation(frames, texture, "walk", _range(4, 12), frame_w, frame_h, 12.0)
		_add_animation(frames, texture, "jump_up", [12], frame_w, frame_h, 1.0)
		_add_animation(frames, texture, "jump_down", [13], frame_w, frame_h, 1.0)
		_add_animation(frames, texture, "climb", [14, 15], frame_w, frame_h, 6.0)
	elif is_v3 and kind == "layl":
		# idle4, jalan8, duduk2, transisi1.
		_add_animation(frames, texture, "idle", _range(0, 4), frame_w, frame_h, 4.0)
		_add_animation(frames, texture, "walk", _range(4, 12), frame_w, frame_h, 12.0)
		_add_animation(frames, texture, "sitting", [12, 13], frame_w, frame_h, 3.0)
		_add_animation(frames, texture, "transition", [14], frame_w, frame_h, 1.0)
	else:
		_add_animation(frames, texture, "idle", _range(0, mini(2, frame_count)),
			frame_w, frame_h, 2.4)
		if frame_count >= 8:
			_add_animation(frames, texture, "walk", _range(2, 8),
				frame_w, frame_h, 9.0)
		if kind == "hamza" and frame_count >= 14:
			_add_animation(frames, texture, "jump_up", [8], frame_w, frame_h, 1.0)
			_add_animation(frames, texture, "jump_down", [9], frame_w, frame_h, 1.0)
			_add_animation(frames, texture, "climb", _range(10, 14),
				frame_w, frame_h, 7.0)
		if kind == "layl" and frame_count >= 9:
			_add_animation(frames, texture, "sitting", [8], frame_w, frame_h, 1.0)
	if kind == "checkpoint" and frame_count >= 2:
		_add_animation(frames, texture, "active", [1], frame_w, frame_h, 1.0)
	_sprite.sprite_frames = frames
	_sprite.animation = "idle"
	# Jangkar kaki: tengah frame digeser naik setengah tinggi frame.
	match kind:
		"hamza":
			_cycle_distance = 96.0 if is_v3 else 84.0
			_walk_frames = 8 if is_v3 else 6
		"layl":
			_cycle_distance = 104.0 if is_v3 else 96.0
			_walk_frames = 8 if is_v3 else 6
		"guard":
			_cycle_distance = 76.0
			_walk_frames = 6
		_:
			_cycle_distance = 80.0
			_walk_frames = 6
	_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS \
		if is_v3 else CanvasItem.TEXTURE_FILTER_NEAREST
	_sprite.modulate = DAWN_TINT
	_sprite.offset = Vector2(0, -frame_h * 0.5)
	if visual_version() in ["v4", "v5"] and int(spec[2]) > 64:
		_base_scale = float(spec[3]) / float(frame_h)
	else:
		_base_scale = float(spec[3])
	# Gait v5 menimpa animasi jalan + skala/offset sel gait-nya.
	_apply_gait_v5(frames, key)
	_sprite.scale = Vector2.ONE * _base_scale
	add_child(_sprite)
	_sprite.play("idle")


func _apply_gait_v5(frames: SpriteFrames, key: String) -> void:
	# Hanya saat versi v5 dipilih dan sheet gait benar-benar ada;
	# visual menyatu v4 tidak diubah sama sekali oleh jalur ini.
	if visual_version() not in ["v4", "v5"] or not GAIT_SHEETS_V5.has(key):
		return
	var sheet_path := str(GAIT_SHEETS_V5[key])
	if not ResourceLoader.exists(sheet_path):
		return
	var timing := _load_gait_timing(key)
	var cell: Array = timing.get("cell", [144, 192])
	var cell_w := int(cell[0])
	var cell_h := int(cell[1])
	var gait_texture := load(sheet_path) as Texture2D
	if gait_texture == null:
		return
	var frame_count := int(timing.get("frames",
		gait_texture.get_width() / maxi(cell_w, 1)))
	var fps := float(timing.get("fps", 12.0))
	var durations: Array = timing.get("frame_durations", [])
	if frames.has_animation("walk"):
		frames.remove_animation("walk")
	frames.add_animation("walk")
	frames.set_animation_speed("walk", fps)
	frames.set_animation_loop("walk", true)
	for index in range(frame_count):
		var atlas := AtlasTexture.new()
		atlas.atlas = gait_texture
		atlas.region = Rect2(index * cell_w, 0, cell_w, cell_h)
		var duration := float(durations[index]) if index < durations.size() else 1.0
		frames.add_frame("walk", atlas, clampf(duration, 0.4, 2.5))
	_walk_frames = frame_count
	_cycle_distance = float(timing.get("cycle_distance_world_px",
		GAIT_CYCLE_WORLD.get(key, 80.0)))
	_contact_frames = timing.get("contact_frames", [0, frame_count / 2])
	# Skala gait mengikuti tinggi tampil target yang sama dengan sheet.
	var target_h := 56.0 if key == "hamza" else 60.0
	_base_scale = target_h / float(cell_h)
	_sprite.offset = Vector2(0, -cell_h * 0.5)


static func _load_gait_timing(key: String) -> Dictionary:
	if not FileAccess.file_exists(GAIT_TIMING_V5):
		return {}
	var parsed = JSON.parse_string(
		FileAccess.get_file_as_string(GAIT_TIMING_V5))
	if parsed is Dictionary and parsed.get(key) is Dictionary:
		return parsed[key]
	return {}


func _range(from: int, to: int) -> Array:
	var result: Array = []
	for i in range(from, to):
		result.append(i)
	return result


func _add_animation(frames: SpriteFrames, texture: Texture2D, anim_name: String,
		indices: Array, frame_w: int, frame_h: int, fps: float) -> void:
	frames.add_animation(anim_name)
	frames.set_animation_speed(anim_name, fps)
	frames.set_animation_loop(anim_name, indices.size() > 1)
	for index in indices:
		var atlas := AtlasTexture.new()
		atlas.atlas = texture
		atlas.region = Rect2(int(index) * frame_w, 0, frame_w, frame_h)
		frames.add_frame(anim_name, atlas)


func _draw() -> void:
	# Bayangan kontak di tanah: saat melompat bayangan tetap di permukaan,
	# mengecil dan memudar mengikuti ketinggian, bukan ikut naik badan.
	if kind in ["gate", "checkpoint", "camel_rest", "goal"]:
		return
	var radius := 26.0 if kind == "layl" else 13.0
	if kind == "water_source":
		radius = 24.0
	var height_ratio := clampf(_air_height / 150.0, 0.0, 0.55)
	radius *= 1.0 - height_ratio * 0.55
	# Dua lapis elips: tepi lunak menyatu tanah, inti kontak di kaki.
	for layer in range(2):
		var layer_radius := radius * (1.35 if layer == 0 else 1.0)
		var alpha := (0.13 if layer == 0 else 0.26) * (1.0 - height_ratio * 0.8)
		var points := PackedVector2Array()
		for i in range(20):
			var angle := TAU * float(i) / 20.0
			points.append(Vector2(cos(angle) * layer_radius,
				1.0 + _air_height + sin(angle) * layer_radius * 0.20))
		draw_colored_polygon(points, Color(0.34, 0.22, 0.12, alpha))


## Kehangatan cahaya api/lentera pada badan, berubah halus.
func set_light_warmth(value: float) -> void:
	_light_target = clampf(value, 0.0, 1.0)


func light_warmth() -> float:
	return _light_warmth


func set_air_height(value: float) -> void:
	if absf(value - _air_height) > 1.5:
		_air_height = maxf(value, 0.0)
		queue_redraw()


func apply_squash(amount: float) -> void:
	_squash = clampf(amount, -1.0, 1.0)


func flash() -> void:
	_flash = 1.0


func set_speed_ratio(value: float) -> void:
	_target_speed_ratio = clampf(value, 0.4, 1.7)


## Sinkronisasi utama: kecepatan tanah (px/detik dunia) diubah menjadi
## laju animasi dari panjang siklus langkah sprite, sehingga kaki yang
## menapak tidak meluncur di tanah pada kecepatan berapa pun.
func set_ground_speed(px_per_second: float) -> void:
	_ground_speed = absf(px_per_second)
	if _sprite == null or _sprite.sprite_frames == null \
			or not _sprite.sprite_frames.has_animation("walk"):
		return
	var fps := _sprite.sprite_frames.get_animation_speed("walk")
	var reference_speed := _cycle_distance * fps / float(_walk_frames)
	if reference_speed > 0.0:
		_target_speed_ratio = clampf(_ground_speed / reference_speed, 0.42, 1.65)


func _process(delta: float) -> void:
	if _sprite == null:
		return
	# Fase gait maju mengikuti jarak tanah, bukan waktu semata.
	if _moving and _ground_speed > 4.0:
		_gait_phase = fmod(_gait_phase + _ground_speed * delta / _cycle_distance, 1.0)
	# Laju animasi berubah halus mengikuti akselerasi badan.
	if absf(_speed_ratio - _target_speed_ratio) > 0.004:
		_speed_ratio = lerpf(_speed_ratio, _target_speed_ratio,
			1.0 - exp(-delta * 7.0))
		_refresh_animation()
	# Kontak kaki: frame tumpuan siklus (awal & tengah) memicu debu/langkah.
	if _sprite.animation == "walk" and _sprite.is_playing():
		var frame := _sprite.frame
		if frame != _last_walk_frame:
			_last_walk_frame = frame
			var contact_frames := _contact_frames if not _contact_frames.is_empty() \
				else [0, _walk_frames / 2]
			if frame in contact_frames and _ground_speed > 36.0:
				emit_signal("foot_contact", 1 if frame == 0 else -1)
	else:
		_last_walk_frame = -1
	if absf(_light_warmth - _light_target) > 0.004:
		_light_warmth = lerpf(_light_warmth, _light_target,
			1.0 - exp(-delta * 5.0))
		if _flash <= 0.0:
			_sprite.modulate = DAWN_TINT.lerp(FIRE_TINT, _light_warmth)
	var dirty := false
	if absf(_squash) > 0.003:
		_squash = move_toward(_squash, 0.0, delta * 5.5)
		dirty = true
	if _flash > 0.0:
		_flash = maxf(_flash - delta * 6.0, 0.0)
		dirty = true
	if dirty:
		_apply_transform()


func _apply_transform() -> void:
	if _sprite == null:
		return
	var crouch_factor := lerpf(1.0, 0.86, clampf(crouch_amount, 0.0, 1.0))
	_sprite.scale = Vector2(
		_base_scale * (1.0 + _squash * 0.16),
		_base_scale * crouch_factor * (1.0 - _squash * 0.20))
	var base_tint := DAWN_TINT.lerp(FIRE_TINT, _light_warmth)
	_sprite.modulate = Color(base_tint.r + _flash * 0.9,
		base_tint.g + _flash * 0.9, base_tint.b + _flash * 0.9, 1.0)


func set_facing(value: int) -> void:
	if value != 0:
		facing = value
		if _sprite != null:
			_sprite.flip_h = facing < 0


func set_motion(_phase: float, is_moving: bool) -> void:
	_moving = is_moving
	_refresh_animation()


func set_pose(pose: String) -> void:
	# idle | jump_up | jump_down | climb (Hamza)
	if pose != _pose:
		_pose = pose
		_refresh_animation()


func set_state(value: String) -> void:
	state = value
	if _sprite == null:
		return
	match state:
		"fainted":
			_sprite.rotation = -1.35 * float(facing)
			_sprite.position = Vector2(-6.0 * facing, -4)
		"open":
			# Daun gerbang digeser membuka; collision dimatikan pemilik.
			_sprite.position.x = -30.0
			_sprite.modulate.a = 0.88
		"used":
			visible = false
		_:
			_sprite.rotation = 0.0
			_sprite.position = Vector2.ZERO
			_sprite.modulate.a = 1.0
			visible = true
	_refresh_animation()


func _refresh_animation() -> void:
	if _sprite == null or _sprite.sprite_frames == null:
		return
	var wanted := "idle"
	if state == "transition" and _sprite.sprite_frames.has_animation("transition"):
		wanted = "transition"
	elif state == "sitting" and _sprite.sprite_frames.has_animation("sitting"):
		wanted = "sitting"
	elif state == "active" and _sprite.sprite_frames.has_animation("active"):
		wanted = "active"
	elif _pose in ["jump_up", "jump_down", "climb"] and \
			_sprite.sprite_frames.has_animation(_pose):
		wanted = _pose
	elif (_moving or state == "fleeing") and \
			_sprite.sprite_frames.has_animation("walk"):
		wanted = "walk"
	if _sprite.animation != wanted:
		_sprite.play(wanted)
		if wanted == "walk":
			_sprite.frame = int(_gait_phase * float(_walk_frames)) % _walk_frames
			_last_walk_frame = _sprite.frame
	# Kecepatan animasi mengikuti kecepatan gerak agar kaki tidak meluncur.
	_sprite.speed_scale = (1.7 if state == "fleeing" else 1.0) * _speed_ratio
	_apply_transform()
