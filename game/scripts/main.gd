extends Node2D
## Journey of Light — perakit vertical slice Mission 1 (Agen 3 Gameplay).
##
## Membaca level JSON kontrak v1 (atau layout bawaan bila file Agen 2
## belum ada), membangun dunia placeholder, lalu menghubungkan Hamza,
## Layl, penjaga, dialog, air, tawanan, gerbang, checkpoint, HUD, dan
## tombol sentuh. Logika tiap bagian ada di skrip modularnya masing-masing.

const InputSetup := preload("res://scripts/input_setup.gd")
const LevelLoader := preload("res://scripts/level_loader.gd")
const StoryState := preload("res://scripts/story_state.gd")
const SaveSystem := preload("res://scripts/save_system.gd")
const PlayerScript := preload("res://scripts/player.gd")
const LaylScript := preload("res://scripts/layl.gd")
const GuardScript := preload("res://scripts/guard.gd")
const InteractableScript := preload("res://scripts/interactable.gd")
const PlaceholderFigure := preload("res://scripts/placeholder_figure.gd")
const PlatformView := preload("res://scripts/platform_view.gd")
const BackgroundLayer := preload("res://scripts/background_layer.gd")
const DialogSystem := preload("res://scripts/dialog_system.gd")
const TouchControls := preload("res://scripts/touch_controls.gd")
const HudScript := preload("res://scripts/hud.gd")
const AudioDirector := preload("res://scripts/audio_director.gd")
const EffectsScript := preload("res://scripts/effects.gd")
const AmbientScript := preload("res://scripts/ambient_environment.gd")
const ForegroundScript := preload("res://scripts/foreground_occlusion.gd")

const INTERACT_RANGE := 62.0

var state = null
var level: Dictionary = {}
var level_width: float = 3200.0
var platforms: Array = []
var player = null
var layl = null
var camera: Camera2D
var dialog = null
var touch = null
var hud = null
var audio = null
var effects = null
var ambient = null
var foreground = null
var _npc_ambient: Array = []
var guards: Array = []
var interactables: Array = []
var triggers: Array = []
var goal_data: Dictionary = {}
var current_interactable = null
var _used_triggers: Dictionary = {}
var _goal_note_shown: bool = false
var _goal_hint_cooldown: float = 0.0
var _camel_hint_shown: bool = false
var _completed: bool = false
var _shown_dialogs: Dictionary = {}
var _step_timer: float = 0.0
var _layl_step_timer: float = 0.0
var _camera_shake: float = 0.0
var _hitstop_timer: float = 0.0
var _respawning: bool = false


func _ready() -> void:
	InputSetup.ensure_actions()
	state = StoryState.new()
	var loaded := SaveSystem.load_into(state)
	if loaded and state.completed:
		# Slice yang sudah tamat dimulai segar pada buka berikutnya;
		# pilihan kesulitan/suara tetap dipertahankan.
		var difficulty: String = state.difficulty
		var sound_mode: String = state.sound_mode
		state = StoryState.new()
		state.apply_difficulty(difficulty)
		state.sound_mode = sound_mode
		state.health = state.max_health
		SaveSystem.clear()
	elif not loaded:
		state.health = state.max_health

	level = LevelLoader.load_level()
	level_width = float(level.get("width_px", 3200))
	platforms = level.get("platforms", [])
	goal_data = level.get("goal", {})

	_build_background()
	_build_platforms_and_climbables()
	_build_entities()
	_build_ambient_environment()
	effects = EffectsScript.new()
	effects.name = "Effects"
	effects.z_index = 20
	effects.set_quality(state.ambient_quality)
	add_child(effects)
	_build_player_and_layl()
	_build_camera()
	_build_ui()
	_apply_loaded_flags()
	_refresh_hud()
	_update_objective(true)
	if str(level.get("_source", "")) == "fallback":
		print("Journey of Light: memakai layout bawaan Agen 3 ",
			"(file level Agen 2 belum ada/valid).")
	else:
		print("Journey of Light: memakai level JSON Agen 2.")


# ---------------------------------------------------------------- dunia

func _build_background() -> void:
	var parallax := ParallaxBackground.new()
	parallax.name = "Parallax"
	add_child(parallax)
	# Latar final: oasis ORISINAL berlapis gambar ulang Agen 4 (tanpa
	# piksel referensi pemilik). Konvensi: assets/oasis_original/
	# manifest.json {"layers":[{"file":"01_sky.png","factor":0.0}]}
	# atau nama baku di bawah. Plat referensi hanya cadangan sementara
	# selama lapisan orisinal belum masuk, bukan latar final.
	if _build_original_background(parallax):
		return
	push_warning("Lapisan oasis orisinal belum ada; plat referensi sementara.")
	var plate_path := "res://assets/environment_v1/oasis_plate_v4_unified.png"
	var version_now := str(ProjectSettings.get_setting(
		"journey/visual_version", "v5"))
	if version_now in ["v4", "v5"] and ResourceLoader.exists(plate_path):
		var layer := ParallaxLayer.new()
		layer.motion_scale = Vector2(0.7, 0.0)
		layer.motion_mirroring = Vector2(1280, 0)
		for flip in [false, true]:
			var sprite := Sprite2D.new()
			sprite.texture = load(plate_path) as Texture2D
			sprite.centered = false
			sprite.flip_h = flip
			sprite.position.x = 640.0 if flip else 0.0
			sprite.scale = Vector2(0.5, 0.5)
			sprite.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
			layer.add_child(sprite)
		parallax.add_child(layer)
		return
	# Versi visual tidak dikunci: v4 -> v3 -> v1 per lapisan, sesuai
	# file yang benar-benar ada. Faktor parallax dilembutkan
	# (0,18/0,42) agar lapisan tidak terasa pisah dari tanah.
	var version := str(ProjectSettings.get_setting("journey/visual_version", ""))
	if version not in ["v1", "v3", "v4"]:
		version = "v3" if bool(ProjectSettings.get_setting(
			"journey/visual_v3", false)) else "v1"
	var layer_files := {
		"sky": ["oasis_01_sky.png", "oasis_v3_01_sky.png", "oasis_v4_01_sky.png"],
		"far": ["oasis_02_far.png", "oasis_v3_02_far.png", "oasis_v4_02_far.png"],
		"mid": ["oasis_03_mid.png", "oasis_v3_03_mid.png", "oasis_v4_03_mid.png"],
	}
	var layers: Array = []
	for entry in [["sky", 0.0], ["far", 0.18], ["mid", 0.42]]:
		var names: Array = layer_files[entry[0]]
		var candidates: Array = []
		if version == "v4":
			candidates = ["res://assets/parallax_v4/" + names[2],
				"res://assets/parallax_v3/" + names[1],
				"res://assets/parallax/" + names[0]]
		elif version == "v3":
			candidates = ["res://assets/parallax_v3/" + names[1],
				"res://assets/parallax/" + names[0]]
		else:
			candidates = ["res://assets/parallax/" + names[0]]
		var chosen := str(candidates[-1])
		for candidate in candidates:
			if ResourceLoader.exists(str(candidate)):
				chosen = str(candidate)
				break
		layers.append([entry[0], entry[1], chosen])
	for spec in layers:
		var layer := ParallaxLayer.new()
		layer.motion_scale = Vector2(float(spec[1]), 0.0)
		if ResourceLoader.exists(str(spec[2])):
			layer.motion_mirroring = Vector2(640, 0)
			var sprite := Sprite2D.new()
			sprite.texture = load(str(spec[2])) as Texture2D
			sprite.centered = false
			var detailed := sprite.texture.get_width() > 640
			if detailed:
				# Lapisan detail 1280x720 dirender skala 0.5 ke 640x360
				# dengan filter lembut: nearest pada downscale membuat
				# tepi berkilau/halo dan terasa tempelan.
				sprite.scale = Vector2(0.5, 0.5)
			sprite.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS \
				if detailed else CanvasItem.TEXTURE_FILTER_NEAREST
			layer.add_child(sprite)
		else:
			layer.motion_mirroring = Vector2(1280, 0)
			var view = BackgroundLayer.new()
			view.setup(str(spec[0]))
			layer.add_child(view)
		parallax.add_child(layer)


func _build_original_background(parallax: ParallaxBackground) -> bool:
	var base := "res://assets/oasis_original/"
	var layers: Array = []
	var manifest_path := base + "oasis_original_manifest.json"
	if not FileAccess.file_exists(manifest_path):
		manifest_path = base + "manifest.json"
	if FileAccess.file_exists(manifest_path):
		var parsed = JSON.parse_string(
			FileAccess.get_file_as_string(manifest_path))
		if parsed is Dictionary and parsed.get("layers") is Array:
			for entry in parsed["layers"]:
				if entry is Dictionary and entry.has("file"):
					layers.append([base + str(entry["file"]),
						float(entry.get("factor", 0.5)),
						float(entry.get("y", 0.0))])
	if layers.is_empty():
		# Aset aktual Agen 4: lapisan peta 3200x720, diskala 0,5 ke
		# dunia 1600x360 dan diulang; platform hampir secepat kamera
		# agar jalur lukisan menyatu collision JSON.
		for spec in [["layer_tajam_soft_sky.png", 0.0],
				["layer_tajam_soft_far.png", 0.18],
				["layer_tajam_soft_mid.png", 0.42],
				["layer_tajam_soft_platform.png", 0.85],
				["layer_tajam_soft_foreground.png", 1.0],
				["layer_01_sky.png", 0.0], ["layer_02_far.png", 0.18],
				["layer_03_mid.png", 0.42], ["layer_04_platform.png", 0.85],
				["layer_05_foreground.png", 1.0],
				["01_sky.png", 0.0], ["02_far.png", 0.18],
				["03_mid.png", 0.42], ["04_near.png", 0.7],
				["05_ground.png", 1.0]]:
			if ResourceLoader.exists(base + spec[0]):
				layers.append([base + spec[0], spec[1], 0.0])
	var has_soft := false
	for spec in layers:
		if "tajam_soft" in str(spec[0]) and ResourceLoader.exists(str(spec[0])):
			has_soft = true
	if has_soft:
		var soft_layers: Array = []
		for spec in layers:
			if "tajam_soft" in str(spec[0]):
				soft_layers.append(spec)
		layers = soft_layers
	var built := 0
	for spec in layers:
		if not ResourceLoader.exists(str(spec[0])):
			continue
		var layer := ParallaxLayer.new()
		layer.motion_scale = Vector2(float(spec[1]), 0.0)
		var sprite := Sprite2D.new()
		sprite.texture = load(str(spec[0])) as Texture2D
		sprite.centered = false
		sprite.position.y = float(spec[2])
		var tex_w := float(sprite.texture.get_width())
		var tex_h := float(sprite.texture.get_height())
		var scale := 360.0 / tex_h if tex_h > 360.0 else 1.0
		sprite.scale = Vector2(scale, scale)
		layer.motion_mirroring = Vector2(tex_w * scale, 0)
		sprite.texture_filter = \
			CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC \
			if tex_w > 640.0 else CanvasItem.TEXTURE_FILTER_NEAREST
		layer.add_child(sprite)
		parallax.add_child(layer)
		built += 1
	return built > 0


func _build_platforms_and_climbables() -> void:
	var world := Node2D.new()
	world.name = "World"
	add_child(world)
	for data in platforms:
		var rect := Rect2(
			float(data.get("x", 0)), float(data.get("y", 0)),
			float(data.get("w", 32)), float(data.get("h", 32)))
		var body := StaticBody2D.new()
		body.collision_layer = 1
		body.collision_mask = 0
		body.position = rect.position
		var shape := CollisionShape2D.new()
		var box := RectangleShape2D.new()
		box.size = rect.size
		shape.shape = box
		shape.one_way_collision = str(data.get("kind", "ground")) != "ground"
		shape.position = rect.size * 0.5
		body.add_child(shape)
		var view = PlatformView.new()
		view.setup(rect.size, str(data.get("kind", "ground")))
		body.add_child(view)
		world.add_child(body)


func _climb_rects() -> Array:
	var rects: Array = []
	for data in level.get("climbables", []):
		rects.append(Rect2(
			float(data.get("x", 0)), float(data.get("y", 0)),
			float(data.get("w", 32)), float(data.get("h", 96))))
	return rects


func _build_climbable_views(parent: Node2D) -> void:
	for rect in _climb_rects():
		var view = PlatformView.new()
		view.position = (rect as Rect2).position
		view.z_index = 2
		view.setup((rect as Rect2).size, "ladder")
		parent.add_child(view)


func _snap_to_ground(x: float, y: float) -> Vector2:
	# Entitas JSON adalah titik kaki; contoh kontrak memberi y=288 untuk
	# tanah y=320, jadi tempelkan ke permukaan terdekat di bawahnya.
	var best_top := -1.0
	for data in platforms:
		var px := float(data.get("x", 0))
		var py := float(data.get("y", 0))
		var pw := float(data.get("w", 0))
		if x >= px - 4.0 and x <= px + pw + 4.0 and py >= y - 6.0 and py <= y + 88.0:
			if best_top < 0.0 or py < best_top:
				best_top = py
	if best_top >= 0.0:
		return Vector2(x, best_top)
	return Vector2(x, y)


func _build_entities() -> void:
	var entities_node := Node2D.new()
	entities_node.name = "Entities"
	add_child(entities_node)
	_build_climbable_views(entities_node)
	for data in level.get("entities", []):
		var kind := str(data.get("kind", ""))
		var x := float(data.get("x", 0))
		var y := float(data.get("y", 0))
		if kind == "guard":
			var guard = GuardScript.new()
			guard.name = str(data.get("id", "Guard"))
			guard.position = _snap_to_ground(x, y)
			guard.z_index = 8
			guard.setup(data)
			guard.speed_scale = state.guard_speed_scale()
			guard.detection_scale = state.guard_detection_scale()
			guard.hit_player.connect(_on_guard_hit_player)
			guard.defeated.connect(_on_guard_defeated)
			guard.spotted.connect(func() -> void:
				hud.show_toast("Ketahuan! Kabur atau lawan dengan pedang ringan."))
			entities_node.add_child(guard)
			guards.append(guard)
		elif kind in ["npc", "captive", "water_source", "supplies", "gate",
				"checkpoint", "camel_rest"]:
			var item = InteractableScript.new()
			item.name = str(data.get("id", kind))
			item.setup(data)
			if kind == "gate":
				# Contoh kontrak: gerbang y=256, dasar di tanah y=320.
				var bottom := y + 64.0 if y < 300.0 else y
				item.position = Vector2(x, bottom)
			else:
				item.position = _snap_to_ground(x, y)
			item.z_index = 5
			entities_node.add_child(item)
			interactables.append(item)
	# Penanda tujuan keluar dari goal JSON.
	if not goal_data.is_empty():
		var goal_item = InteractableScript.new()
		goal_item.name = "Goal"
		goal_item.setup({"id": "goal", "kind": "goal"})
		goal_item.position = _snap_to_ground(float(goal_data.get("x", level_width - 120)), 320)
		goal_item.z_index = 4
		entities_node.add_child(goal_item)
		interactables.append(goal_item)
	for data in level.get("triggers", []):
		triggers.append(data)


func _build_ambient_environment() -> void:
	ambient = AmbientScript.new()
	ambient.name = "AmbientEnvironment"
	ambient.z_index = 6 # di atas platform, di bawah Hamza/Layl/penjaga
	# Jangkar dari entitas level: lentera checkpoint, kain tenda pasar,
	# api di tempat istirahat unta & dekat tetua, rumput sepanjang jalur.
	for item in interactables:
		match item.kind:
			"checkpoint":
				ambient.lantern_anchors.append(item.position + Vector2(14, -44))
			"camel_rest":
				ambient.fire_anchors.append(item.position + Vector2(-34, 0))
			"supplies":
				ambient.cloth_anchors.append(item.position + Vector2(-24, -16))
			"npc":
				if item.role == "tetua_aka":
					ambient.fire_anchors.append(item.position + Vector2(38, 0))
				elif item.role == "villager":
					# Warga ambient: jalan pendek/berbicara di sekitar rumahnya.
					_npc_ambient.append({"item": item, "home_x": item.position.x,
						"phase": randf_range(0.0, TAU), "state": "idle",
						"timer": randf_range(1.5, 4.0), "target_x": item.position.x})
	for x in range(140, int(level_width), 230):
		ambient.grass_anchors.append(Vector2(float(x), 320.0))
	ambient.setup(level_width, state.ambient_quality)
	foreground = ForegroundScript.new()
	foreground.name = "ForegroundOcclusion"
	foreground.z_index = 12 # di depan kaki karakter, di bawah efek/HUD
	foreground.setup(level_width)
	foreground.enabled = state.ambient_quality != "rendah"
	add_child(foreground)
	# Fallback koordinator: matikan elemen overlay yang belum menyatu
	# tanpa mematikan awan/burung/debu/cahaya.
	ambient.set_overlay_enabled(bool(
		ProjectSettings.get_setting("journey/ambient_overlay", true)))
	add_child(ambient)


func _update_character_light() -> void:
	# Cahaya api/lentera menghangatkan badan karakter di dekatnya,
	# berdenyut halus sefase cahaya ambient, agar karakter duduk di
	# ruang cahaya yang sama dengan latar, bukan stiker di atasnya.
	if ambient == null:
		return
	var flicker := 0.85 + 0.15 * sin(Time.get_ticks_msec() * 0.006)
	var characters: Array = [player, layl]
	characters.append_array(guards)
	for item in interactables:
		if item.kind in ["npc", "captive"]:
			characters.append(item)
	for character in characters:
		if character == null or character._visual == null:
			continue
		var warmth := 0.0
		for anchor in ambient.fire_anchors:
			var distance: float = character.position.distance_to(anchor)
			warmth = maxf(warmth, clampf(1.0 - distance / 190.0, 0.0, 1.0))
		for anchor in ambient.lantern_anchors:
			var distance: float = character.position.distance_to(anchor)
			warmth = maxf(warmth, 0.7 * clampf(1.0 - distance / 150.0, 0.0, 1.0))
		character._visual.set_light_warmth(warmth * flicker)


func _update_npc_ambient(delta: float) -> void:
	# Warga hidup: diam bernapas, sesekali berjalan pendek atau
	# "berbicara" (ikon …), selalu kembali ke sekitar titik rumahnya.
	# Tidak menyentuh collision/jalur/dialog.
	for entry in _npc_ambient:
		var item = entry.item
		if absf(item.position.x - camera.position.x) > 520.0:
			continue
		entry.timer -= delta
		match str(entry.state):
			"walk":
				var dx: float = entry.target_x - item.position.x
				if absf(dx) < 3.0 or entry.timer <= 0.0:
					entry.state = "idle"
					entry.timer = randf_range(2.0, 5.0)
					item.set_motion_phase(0.0, false)
				else:
					item.position.x += signf(dx) * 14.0 * delta
					item.set_facing(1 if dx > 0.0 else -1)
					item.set_motion_phase(
						Time.get_ticks_msec() * 0.006 + entry.phase, true)
			"talk":
				if entry.timer <= 0.0:
					entry.state = "idle"
					entry.timer = randf_range(2.5, 6.0)
					item.set_icon("")
			_:
				if entry.timer <= 0.0:
					if randf() < 0.55:
						entry.state = "walk"
						entry.target_x = entry.home_x + randf_range(-42.0, 42.0)
						entry.timer = 5.0
					else:
						entry.state = "talk"
						entry.timer = randf_range(1.6, 3.0)
						item.set_icon("…")


func _build_player_and_layl() -> void:
	var spawn_data: Dictionary = level.get("spawn", {"x": 80, "y": 320})
	var spawn := _snap_to_ground(
		float(spawn_data.get("x", 80)), float(spawn_data.get("y", 320)))
	if state.checkpoint_id != "" and state.checkpoint_position != Vector2.ZERO:
		spawn = state.checkpoint_position
	else:
		state.checkpoint_position = spawn
	player = PlayerScript.new()
	player.name = "Hamza"
	player.position = spawn
	player.z_index = 10
	player.climb_rects = _climb_rects()
	player.landed.connect(func(impact: float) -> void:
		if impact > 240.0:
			effects.spawn_dust(player.position, 8, 52.0)
			_camera_shake = maxf(_camera_shake, 1.6))
	player.jumped.connect(func() -> void:
		effects.spawn_dust(player.position, 5, 36.0))
	player.skidded.connect(func() -> void:
		effects.spawn_dust(player.position, 7, 46.0))
	player.footstep.connect(func(side: int) -> void:
		# Debu + bunyi tepat pada kontak kaki frame animasi.
		effects.spawn_dust(player.position + Vector2(side * 6.0, 0), 2, 18.0)
		if audio != null and not player.is_sneaking:
			var surface := "batu" if player.position.y < 300.0 else "pasir"
			audio.play_footstep_hamza(surface,
				clampf(absf(player.velocity.x) / 148.0, 0.45, 1.0)))
	add_child(player)

	var camel_data: Dictionary = level.get("camel_spawn", {"x": 160, "y": 320})
	layl = LaylScript.new()
	layl.name = "Layl"
	layl.position = _snap_to_ground(
		float(camel_data.get("x", 160)), float(camel_data.get("y", 320)))
	if spawn.distance_to(layl.position) > 420.0:
		layl.position = _snap_to_ground(spawn.x + 76.0, spawn.y)
	layl.z_index = 9
	layl.target = player
	layl.footstep.connect(func(side: int) -> void:
		effects.spawn_dust(layl.position + Vector2(side * 16.0, 0), 3, 22.0)
		if audio != null:
			audio.play_footstep_layl(
				clampf(absf(layl.velocity.x) / 150.0, 0.4, 1.0)))
	add_child(layl)
	for guard in guards:
		guard.target = player


func _build_camera() -> void:
	camera = Camera2D.new()
	camera.name = "Camera"
	camera.position = Vector2(clampf(player.position.x + 60.0, 320.0,
		maxf(level_width - 320.0, 320.0)), 180)
	camera.position_smoothing_enabled = true
	camera.position_smoothing_speed = 6.0
	camera.limit_left = 0
	camera.limit_right = int(level_width)
	camera.limit_top = 0
	camera.limit_bottom = 400
	add_child(camera)
	camera.make_current()


func _build_ui() -> void:
	dialog = DialogSystem.new()
	dialog.name = "Dialog"
	dialog.dialogs = LevelLoader.load_dialogs()
	dialog.dialog_started.connect(func(_id: String) -> void:
		if audio != null:
			audio.set_ducked(true))
	dialog.dialog_finished.connect(_on_dialog_finished)
	add_child(dialog)

	touch = TouchControls.new()
	touch.name = "TouchControls"
	touch.action_pressed.connect(_on_action_pressed)
	touch.jump_pressed.connect(func() -> void:
		if _controls_free():
			player.press_jump())
	touch.jump_released.connect(func() -> void: player.release_jump())
	touch.call_pressed.connect(_on_call_layl)
	add_child(touch)

	hud = HudScript.new()
	hud.name = "HUD"
	hud.difficulty_selected.connect(_on_difficulty_selected)
	hud.sound_selected.connect(_on_sound_selected)
	hud.ambient_quality_selected.connect(_on_ambient_quality_selected)
	hud.restart_checkpoint.connect(_respawn_at_checkpoint)
	hud.new_game.connect(_new_game)
	hud.settings_open_changed.connect(func(_open: bool) -> void: _sync_controls_lock())
	add_child(hud)
	hud.set_difficulty(state.difficulty)
	hud.set_sound_mode(state.sound_mode)
	hud.set_ambient_quality(state.ambient_quality)
	audio = AudioDirector.new()
	audio.name = "Audio"
	add_child(audio)
	audio.set_mode(state.sound_mode)


func _apply_loaded_flags() -> void:
	for item in interactables:
		match item.kind:
			"captive":
				if state.has_flag("captive_freed"):
					item.set_visual_state("freed")
					item.set_icon("")
			"gate":
				if state.has_flag("well_open"):
					item.open_gate()
			"npc":
				if item.role == "thirsty_child" and state.has_flag("child_helped"):
					item.set_icon("♥")
				if item.role == "tetua_aka" and state.has_flag("amanah_received"):
					item.set_icon("")
			"checkpoint":
				if item.entity_id == state.checkpoint_id:
					item.set_visual_state("active")


# ---------------------------------------------------------------- loop

func _controls_free() -> bool:
	return not dialog.active and not hud.settings_open and not _completed


func _sync_controls_lock() -> void:
	player.controls_enabled = _controls_free()


var _npc_walkers: Array = []


func _process(delta: float) -> void:
	_update_npc_walkers(delta)
	_goal_hint_cooldown = maxf(_goal_hint_cooldown - delta, 0.0)
	if _hitstop_timer > 0.0:
		_hitstop_timer -= delta / maxf(Engine.time_scale, 0.001)
		if _hitstop_timer <= 0.0:
			Engine.time_scale = 1.0
	# Kamera mengikuti Hamza: pandang depan mengikuti kecepatan,
	# penghalusan eksponensial stabil di segala frame rate.
	var look_ahead := clampf(player.velocity.x * 0.34, -72.0, 72.0)
	var desired := Vector2(
		clampf(player.position.x + look_ahead, 320.0,
			maxf(level_width - 320.0, 320.0)),
		clampf(player.position.y - 132.0, 150.0, 196.0))
	var weight := 1.0 - exp(-delta * 4.6)
	camera.position = camera.position.lerp(desired, weight)
	if ambient != null:
		ambient.view_center = camera.position
	if foreground != null:
		foreground.view_center = camera.position
		foreground.wind_strength = ambient.wind_strength() if ambient != null else 0.5
	_update_character_light()
	_update_npc_ambient(delta)
	if _camera_shake > 0.05:
		camera.offset = Vector2(randf_range(-_camera_shake, _camera_shake),
			randf_range(-_camera_shake, _camera_shake) * 0.7)
		_camera_shake = move_toward(_camera_shake, 0.0, delta * 26.0)
	else:
		camera.offset = Vector2.ZERO

	player.touch_axis = touch.get_axis()
	player.touch_climb_axis = touch.get_climb_axis()
	player.touch_sneak = touch.is_sneak_held()
	touch.set_climb_available(player.near_climbable())
	_sync_controls_lock()

	if Input.is_action_just_pressed("settings"):
		hud.toggle_settings()
	if dialog.active:
		if Input.is_action_just_pressed("interact"):
			dialog.advance()
	elif _controls_free():
		if Input.is_action_just_pressed("interact"):
			_on_action_pressed()
		elif Input.is_action_just_pressed("sword"):
			_swing_sword()
		elif Input.is_action_just_pressed("call_layl"):
			_on_call_layl()

	_update_ambient_audio(delta)
	_update_current_interactable()
	_check_triggers()
	_check_checkpoints_and_hints()
	_check_goal()


func _nearest_anchor(anchors: Array) -> Vector2:
	var best := Vector2(99999, 0)
	var best_distance := 99999.0
	for anchor in anchors:
		var distance: float = player.position.distance_to(anchor)
		if distance < best_distance:
			best_distance = distance
			best = anchor
	return best


func _set_positional_audio(key: String, anchor: Vector2, range_px: float) -> void:
	if anchor.x > 90000.0:
		audio.set_proximity(key, 0.0)
		return
	var distance: float = player.position.distance_to(anchor)
	audio.set_proximity(key, clampf(1.0 - distance / range_px, 0.0, 1.0))
	audio.set_pan(key, clampf((anchor.x - player.position.x) / 360.0, -0.8, 0.8))


func _update_ambient_audio(_delta: float) -> void:
	if audio == null:
		return
	var water_anchors: Array = []
	var market_anchors: Array = []
	for item in interactables:
		if item.kind == "water_source":
			water_anchors.append(item.position)
		elif item.kind == "npc" and item.role == "villager":
			market_anchors.append(item.position)
	_set_positional_audio("air", _nearest_anchor(water_anchors), 460.0)
	if ambient != null:
		_set_positional_audio("api", _nearest_anchor(ambient.fire_anchors), 420.0)
		_set_positional_audio("kain", _nearest_anchor(ambient.cloth_anchors), 380.0)
	_set_positional_audio("pasar", _nearest_anchor(market_anchors), 520.0)
	# Napas Layl hanya saat ia dekat; pan mengikuti sisinya.
	_set_positional_audio("napas", layl.position, 300.0)
	# Burung lebih hidup di oasis/pasar, mereda di area penjaga.
	var guard_area := clampf(1.0 - absf(player.position.x - 1650.0) / 650.0, 0.0, 1.0)
	audio.set_proximity("burung", lerpf(1.0, 0.35, guard_area))
	# Desis daun sefase persis dengan angin visual (rumput/kain/pelepah).
	var wind: float = ambient.wind_strength() if ambient != null else 0.5
	audio.set_proximity("angin_daun", 0.62 + 0.38 * wind)
	# Langkah/debu tidak lagi memakai timer: keduanya dipicu sinyal
	# kontak kaki dari animasi (lihat player.footstep / layl.footstep).


func _update_current_interactable() -> void:
	current_interactable = null
	var best_distance := INTERACT_RANGE
	for item in interactables:
		if item.kind in ["checkpoint", "goal"]:
			continue
		if item.kind == "supplies" and item.used:
			continue
		var distance: float = player.position.distance_to(item.position)
		if distance < best_distance:
			best_distance = distance
			current_interactable = item
	if dialog.active:
		touch.set_action_label("Lanjut ▸", true)
	elif current_interactable != null:
		touch.set_action_label(_action_label_for(current_interactable), true)
	elif _nearest_guard_in_sword_range() != null:
		touch.set_action_label("Pedang", true)
	else:
		touch.set_action_label("Aksi", false)
	touch.set_call_label(layl.is_waiting())


func _action_label_for(item) -> String:
	match item.kind:
		"npc":
			if item.role == "thirsty_child" and not state.has_flag("child_helped"):
				return "Beri Air" if state.water > 0 else "Bicara"
			return "Bicara"
		"water_source":
			return "Ambil Air"
		"supplies":
			return "Ambil Kurma"
		"captive":
			return "Bicara" if state.has_flag("captive_freed") else "Bebaskan"
		"gate":
			if state.has_flag("well_open"):
				return "Aksi"
			return "Buka Gerbang" if state.has_flag("captive_freed") else "Terkunci"
		"camel_rest":
			return "Layl Ikut" if layl.is_waiting() else "Layl Tunggu"
		_:
			return "Aksi"


func _check_triggers() -> void:
	if dialog.active or not _controls_free():
		return
	for data in triggers:
		var trigger_id := str(data.get("id", ""))
		if bool(data.get("once", true)) and _used_triggers.has(trigger_id):
			continue
		var x := float(data.get("x", 0))
		var w := float(data.get("w", 64))
		if player.position.x >= x and player.position.x <= x + w:
			_used_triggers[trigger_id] = true
			var dialog_id := str(data.get("dialog_id", ""))
			if dialog_id == "m1_intro" and state.has_flag("amanah_received"):
				continue
			if dialog_id == "m1_child" and state.has_flag("child_helped"):
				continue
			if dialog_id == "m1_captive" and state.has_flag("captive_freed"):
				continue
			if dialog_id == "m1_well_open" and not state.has_flag("well_open"):
				continue
			_play_dialog(dialog_id)
			break


func _check_checkpoints_and_hints() -> void:
	for item in interactables:
		if item.kind == "checkpoint":
			if player.position.distance_to(item.position) < 46.0:
				if state.checkpoint_id != item.entity_id:
					state.checkpoint_id = item.entity_id
					state.checkpoint_position = item.position
					for other in interactables:
						if other.kind == "checkpoint":
							other.set_visual_state(
								"active" if other == item else "idle")
					effects.spawn_sparkle(item.position + Vector2(14, -44), 12)
					if audio != null:
						audio.play_checkpoint()
					hud.show_toast("✦ Checkpoint — lentera menyala")
					_save()
		elif item.kind == "camel_rest" and not _camel_hint_shown:
			if player.position.distance_to(item.position) < 90.0:
				_camel_hint_shown = true
				hud.show_objective(
					"Tempat aman: Layl bisa menunggu di sini (tombol Layl).", 5.0)


func _check_goal() -> void:
	if goal_data.is_empty() or _completed or dialog.active:
		return
	if player.position.x < float(goal_data.get("x", level_width)):
		return
	var missing: Array = []
	for requirement in goal_data.get("requires", []):
		if not state.has_flag(str(requirement)):
			missing.append(str(requirement))
	if not missing.is_empty():
		if _goal_hint_cooldown <= 0.0:
			_goal_hint_cooldown = 4.0
			hud.show_objective(_missing_objective_text(missing), 4.0)
		player.position.x = float(goal_data.get("x", level_width)) - 8.0
		return
	if not _goal_note_shown:
		_goal_note_shown = true
		if _play_dialog("m1_note"):
			return
	_finish_slice()


func _missing_objective_text(missing: Array) -> String:
	if "captive_freed" in missing:
		return "Belum bisa pergi: bebaskan tawanan dulu."
	if "well_open" in missing:
		return "Belum bisa pergi: buka gerbang sumur dulu."
	return "Selesaikan urusan di oasis dulu."


func _finish_slice() -> void:
	_completed = true
	state.completed = true
	_save()
	hud.show_completion()
	_sync_controls_lock()


# ---------------------------------------------------------------- aksi

func _on_action_pressed() -> void:
	if dialog.active:
		if audio != null:
			audio.play_dialog_blip()
		dialog.advance()
		return
	if not _controls_free():
		return
	if current_interactable != null:
		_interact(current_interactable)
	else:
		_swing_sword()


func _swing_sword() -> void:
	if not player.try_sword():
		return
	if audio != null:
		audio.play_sword()
	var guard = _nearest_guard_in_sword_range()
	if guard != null:
		guard.take_hit(player.position.x)
		effects.spawn_sparkle(guard.position + Vector2(0, -30), 7,
			Color(1.0, 0.92, 0.70))
		# Hitstop sangat singkat agar ayunan terasa mengenai sasaran.
		Engine.time_scale = 0.08
		_hitstop_timer = 0.045
		_camera_shake = maxf(_camera_shake, 2.2)


func _nearest_guard_in_sword_range():
	var best = null
	var best_distance := PlayerScript.SWORD_RANGE + 22.0
	for guard in guards:
		if guard.is_defeated():
			continue
		var dx: float = guard.position.x - player.position.x
		var dy: float = guard.position.y - player.position.y
		if absf(dy) > 62.0:
			continue
		if signf(dx) != float(player.facing) and absf(dx) > 18.0:
			continue
		if absf(dx) < best_distance:
			best_distance = absf(dx)
			best = guard
	return best


func _on_call_layl() -> void:
	if not _controls_free():
		return
	if audio != null:
		audio.play_bell()
	if layl.is_waiting():
		if layl.position.distance_to(player.position) > 460.0:
			layl.teleport_near(_snap_to_ground(
				player.position.x - float(player.facing) * 76.0, player.position.y))
			hud.show_toast("Layl datang ♥")
		else:
			layl.set_waiting(false)
			layl.react()
			hud.show_toast("Layl ikut ♥")
	else:
		layl.set_waiting(true)
		hud.show_toast("Layl menunggu dengan tenang ♪")
	touch.set_call_label(layl.is_waiting())


func _interact(item) -> void:
	match item.kind:
		"npc":
			_interact_npc(item)
		"water_source":
			if state.water >= state.max_water:
				hud.show_toast("Kantong air sudah penuh.")
			else:
				state.water = mini(state.water + maxi(item.amount, 1), state.max_water)
				effects.spawn_sparkle(item.position + Vector2(0, -26), 10,
					Color(0.55, 0.85, 1.0))
				if audio != null:
					audio.play_splash()
				hud.show_toast("Air diambil ◆  (%d/%d)" % [state.water, state.max_water])
				_refresh_hud()
				_update_objective()
				_save()
		"supplies":
			item.mark_used()
			if state.health < state.max_health:
				state.health = mini(state.health + maxi(item.amount, 1), state.max_health)
				hud.show_toast("Kurma manis — tenaga pulih ♥")
			else:
				hud.show_toast("Kurma disimpan untuk perjalanan.")
			_refresh_hud()
			_save()
		"captive":
			if state.has_flag("captive_freed"):
				dialog.start_custom("custom_captive_free", [
					{"speaker": "Tawanan",
						"text": "Terima kasih. Sekarang buka gerbang sumurnya, ya."},
				])
			else:
				_free_captive(item)
		"gate":
			if state.has_flag("well_open"):
				hud.show_toast("Gerbang sumur sudah terbuka.")
			elif state.has_flag("captive_freed"):
				state.set_flag("well_open")
				if audio != null:
					audio.play_gate()
				effects.spawn_dust(item.position, 14, 70.0)
				effects.spawn_sparkle(item.position + Vector2(0, -52), 12,
					Color(0.55, 0.85, 1.0))
				_camera_shake = maxf(_camera_shake, 2.6)
				item.open_gate()
				_play_dialog("m1_well_open")
				_update_objective()
				_save()
			else:
				hud.show_objective(
					"Gerbang terkunci. Bebaskan tawanan; ia tahu cara membukanya.", 4.0)
		"camel_rest":
			_on_call_layl()


func _interact_npc(item) -> void:
	match item.role:
		"tetua_aka":
			if not state.has_flag("amanah_received"):
				_play_dialog("m1_intro")
			else:
				dialog.start_custom("custom_aka", [
					{"speaker": "Tetua Aka",
						"text": "Jaga surat ibumu dan benih itu, Hamza. Layl menjagamu."},
				])
		"thirsty_child":
			if state.has_flag("child_helped"):
				dialog.start_custom("custom_child", [
					{"speaker": "Anak Kecil",
						"text": "Kak Hamza! Airnya sudah mengalir lagi!"},
				])
			elif state.water > 0:
				state.water -= 1
				state.set_flag("child_helped")
				if audio != null:
					audio.play_splash()
					audio.play_dates_moment()
				effects.spawn_hearts(item.position + Vector2(0, -52), 4)
				_layl_celebrate()
				item.set_icon("♥")
				_play_dialog("m1_child_helped")
				_refresh_hud()
				_update_objective()
				_save()
			else:
				_play_dialog("m1_child")
				_update_objective()
		_:
			_interact_villager(item)


func _free_captive(item) -> void:
	# Urutan orisinal: bebas -> terima kasih -> hadiah berguna ->
	# petunjuk gerbang -> pergi bertemu warga di sumur.
	state.set_flag("captive_freed")
	effects.spawn_sparkle(item.position + Vector2(0, -34), 14)
	effects.spawn_hearts(item.position + Vector2(0, -52), 3)
	_layl_celebrate()
	item.set_visual_state("freed")
	item.set_icon("♥")
	var gift_text := ""
	if state.health < state.max_health:
		state.health += 1
		gift_text = "Ambillah kurma ini, tenagamu pulih. ♥"
	elif state.water < state.max_water:
		state.water += 1
		gift_text = "Ambillah air ini untuk perjalananmu. ◆"
	else:
		state.lantern_oil += 1
		gift_text = "Ambillah minyak lentera ini, untuk malam nanti. ✦"
	dialog.start_custom("custom_captive_gift", [
		{"speaker": "Tawanan", "text": "Terima kasih, Nak. Kau membebaskanku."},
		{"speaker": "Tawanan", "text": gift_text},
		{"speaker": "Tawanan",
			"text": "Gerbang sumur di depan sana. Kuncinya sudah longgar, dorong saja."},
	])
	_npc_walkers.append({"item": item, "target_x": 2464.0,
		"speed": 46.0, "phase": 0.0, "done_text": "Tawanan bertemu warga di sumur ♥"})
	_refresh_hud()
	_update_objective()
	_save()


func _interact_villager(item) -> void:
	var gift_flag: String = "gift_" + item.entity_id
	if not state.has_flag(gift_flag):
		state.set_flag(gift_flag)
		effects.spawn_hearts(item.position + Vector2(0, -52), 2)
		var kind := absi(item.entity_id.hash()) % 4
		var text := ""
		match kind:
			0:
				state.dates += 1
				text = "Kurma dari kebunku, untuk bekalmu. ●"
			1:
				state.water = mini(state.water + 1, state.max_water)
				text = "Seteguk air untukmu dan untamu. ◆"
			2:
				state.lantern_oil += 1
				text = "Sedikit minyak lentera, jaga cahayamu. ✦"
			_:
				text = "Lewat atap pasar lebih sepi dari penjaga. Hati-hati, ya."
		dialog.start_custom("custom_villager_gift", [
			{"speaker": "Warga", "text": text}])
		_refresh_hud()
		_save()
	elif state.has_flag("well_open"):
		dialog.start_custom("custom_villager_open", [
			{"speaker": "Warga", "text": "Airnya mengalir lagi. Terima kasih, Nak."}])
	else:
		dialog.start_custom("custom_villager", [
			{"speaker": "Warga",
				"text": "Penjaga menguasai sumur. Kami tidak bebas mengambil air."}])


func _update_npc_walkers(delta: float) -> void:
	for walker in _npc_walkers.duplicate():
		var item = walker["item"]
		var dx: float = walker["target_x"] - item.position.x
		if absf(dx) < 6.0:
			item.set_motion_phase(0.0, false)
			item.set_icon("♥")
			hud.show_toast(str(walker["done_text"]))
			_npc_walkers.erase(walker)
			continue
		var step := clampf(dx, -walker["speed"] * delta, walker["speed"] * delta)
		item.position.x += step
		walker["phase"] = float(walker["phase"]) + delta * 6.0
		item.set_facing(1 if dx > 0.0 else -1)
		item.set_motion_phase(float(walker["phase"]), true)


func _play_dialog(dialog_id: String) -> bool:
	if _shown_dialogs.has(dialog_id):
		return false
	if dialog.start_dialog(dialog_id):
		_shown_dialogs[dialog_id] = true
		return true
	return false


func _on_dialog_finished(dialog_id: String) -> void:
	if audio != null:
		audio.set_ducked(false)
	match dialog_id:
		"m1_intro":
			if not state.has_flag("amanah_received"):
				state.set_flag("amanah_received")
				for item in interactables:
					if item.kind == "npc" and item.role == "tetua_aka":
						item.set_icon("")
				hud.show_toast("Amanah diterima ✦")
				_update_objective()
				_save()
		"m1_note":
			_finish_slice()
	_sync_controls_lock()


func _on_guard_hit_player(guard) -> void:
	if dialog.active or _completed:
		return
	if not player.hurt(guard.position.x):
		return
	state.health -= 1
	hud.flash_hurt()
	_camera_shake = maxf(_camera_shake, 4.2)
	if layl.position.distance_to(player.position) < 320.0:
		layl.show_affection()
	_refresh_hud()
	if state.health <= 0:
		hud.show_toast("Hamza beristirahat... kembali ke checkpoint.")
		_respawn_at_checkpoint()
	else:
		hud.show_toast("Aduh! Jaga jarak dari penjaga. ♥ %d" % state.health)
	_save()


func _on_guard_defeated(guard) -> void:
	if audio != null:
		audio.play_guard_down()
	if guard.reaction == "flee":
		hud.show_toast("Penjaga kabur!")
	else:
		hud.show_toast("Penjaga pingsan. Jalan aman.")


func _layl_celebrate() -> void:
	if layl.position.distance_to(player.position) < 340.0:
		layl.show_affection()
		effects.spawn_hearts(layl.position + Vector2(0, -58), 3)


func _respawn_at_checkpoint() -> void:
	if _respawning:
		return
	_respawning = true
	hud.fade_out(0.30)
	await get_tree().create_timer(0.32).timeout
	state.health = state.max_health
	player.respawn(state.checkpoint_position)
	layl.teleport_near(_snap_to_ground(
		state.checkpoint_position.x + 76.0, state.checkpoint_position.y))
	for guard in guards:
		guard.calm_down()
	_refresh_hud()
	_save()
	hud.fade_in(0.42)
	_respawning = false


func _new_game() -> void:
	SaveSystem.clear()
	get_tree().reload_current_scene()


func _on_difficulty_selected(value: String) -> void:
	state.apply_difficulty(value)
	state.health = mini(state.health, state.max_health)
	for guard in guards:
		guard.speed_scale = state.guard_speed_scale()
		guard.detection_scale = state.guard_detection_scale()
	hud.set_difficulty(value)
	hud.show_toast(state.difficulty_label())
	_refresh_hud()
	_save()


func _on_ambient_quality_selected(value: String) -> void:
	state.ambient_quality = value
	if ambient != null:
		ambient.set_quality(value)
	if effects != null:
		effects.set_quality(value)
	if foreground != null:
		foreground.enabled = value != "rendah"
	hud.set_ambient_quality(value)
	hud.show_toast(state.ambient_quality_label())
	_save()


func _on_sound_selected(value: String) -> void:
	state.sound_mode = value
	if audio != null:
		audio.set_mode(value)
	hud.set_sound_mode(value)
	hud.show_toast(state.sound_label())
	_save()


# ---------------------------------------------------------------- bantu

func _refresh_hud() -> void:
	hud.set_health(state.health, state.max_health)
	hud.set_water(state.water, state.max_water)


func _update_objective(first: bool = false) -> void:
	var text := ""
	if not state.has_flag("amanah_received"):
		text = "Temui Tetua Aka di oasis."
	elif not state.has_flag("child_helped"):
		text = ("Beri air kepada anak kecil yang kehausan." if state.water > 0
			else "Ambil air, lalu tolong anak kecil yang kehausan.")
	elif not state.has_flag("captive_freed"):
		text = "Lewati penjaga (menyusup lewat atap / pedang ringan), bebaskan tawanan."
	elif not state.has_flag("well_open"):
		text = "Buka gerbang sumur."
	else:
		text = "Berangkat bersama Layl ke kanan ✦"
	hud.show_objective(text, 7.0 if first else 5.0)


func _save() -> void:
	SaveSystem.save_state(state)
