extends CharacterBody2D
## Hamza: gerak, lompat, panjat, tunduk menyusup, pedang ringan.
## Titik asal node adalah titik kaki. Visual anak bernama "Visual"
## (placeholder sekarang, sprite Agen 4 nanti).

signal sword_swung
signal landed(impact_speed)
signal skidded
signal jumped
signal footstep(side)

const PlaceholderFigure := preload("res://scripts/placeholder_figure.gd")
const SpriteVisual := preload("res://scripts/sprite_visual.gd")

const SPEED := 112.0
const SNEAK_SPEED := 56.0
const ACCELERATION := 1500.0
const FRICTION := 1700.0
const GRAVITY_RISE := 830.0
const GRAVITY_FALL := 1180.0
const GRAVITY_APEX := 520.0 # melayang sebentar di puncak lompatan
const MAX_FALL_SPEED := 540.0
const JUMP_VELOCITY := -372.0
const CLIMB_SPEED := 108.0
const COYOTE_TIME := 0.11
const JUMP_BUFFER_TIME := 0.12
const SWORD_COOLDOWN := 0.38
const SWORD_RANGE := 58.0

var controls_enabled: bool = true
var facing: int = 1
var is_sneaking: bool = false
var is_climbing: bool = false
var climb_rects: Array = [] # Array[Rect2] dari data level
var touch_axis: float = 0.0
var touch_climb_axis: float = 0.0
var touch_sneak: bool = false

var _visual = null
var _coyote: float = 0.0
var _jump_buffer: float = 0.0
var _sword_cooldown: float = 0.0
var _attack_timer: float = 0.0
var _invulnerable: float = 0.0
var _walk_phase: float = 0.0
var _was_on_floor: bool = true
var _jump_cut_done: bool = true
var _skid_cooldown: float = 0.0
var _fall_speed_before_land: float = 0.0
var _smoothed_axis: float = 0.0
var _sneak_blend: float = 0.0
var _last_ground_y: float = 320.0


func _ready() -> void:
	collision_layer = 2
	collision_mask = 1
	floor_snap_length = 7.0
	var shape := CollisionShape2D.new()
	shape.name = "Collision"
	var rect := RectangleShape2D.new()
	rect.size = Vector2(24, 48)
	shape.shape = rect
	shape.position = Vector2(0, -24)
	add_child(shape)
	_visual = SpriteVisual.new() if SpriteVisual.has_sprite("hamza") else PlaceholderFigure.new()
	_visual.name = "Visual"
	_visual.setup("hamza")
	_visual.foot_contact.connect(func(side: int) -> void:
		if is_on_floor() and not is_climbing:
			emit_signal("footstep", side))
	add_child(_visual)


func press_jump() -> void:
	_jump_buffer = JUMP_BUFFER_TIME


func release_jump() -> void:
	if velocity.y < -140.0 and not _jump_cut_done:
		velocity.y *= 0.55
		_jump_cut_done = true


func try_sword() -> bool:
	if not controls_enabled or _sword_cooldown > 0.0 or is_climbing:
		return false
	_sword_cooldown = SWORD_COOLDOWN
	_attack_timer = 0.22
	# Langkah kecil ke depan menyertai ayunan agar terasa berbobot.
	if is_on_floor():
		velocity.x += float(facing) * 96.0
	_visual.apply_squash(0.35)
	emit_signal("sword_swung")
	return true


func hurt(from_x: float) -> bool:
	if _invulnerable > 0.0:
		return false
	_invulnerable = 1.1
	velocity.x = (180.0 if global_position.x >= from_x else -180.0)
	velocity.y = -170.0
	is_climbing = false
	return true


func respawn(at_position: Vector2) -> void:
	global_position = at_position
	velocity = Vector2.ZERO
	is_climbing = false
	_invulnerable = 1.5
	visible = true


func near_climbable() -> bool:
	return _current_climb_rect() != Rect2()


func _current_climb_rect() -> Rect2:
	# Titik acuan dekat kaki dan rentang atas diperluas, supaya tangga
	# bisa dimasuki dari atap (turun) maupun dari tanah (naik).
	var point := global_position + Vector2(0, -12)
	for rect in climb_rects:
		if (rect as Rect2).grow_individual(10.0, 30.0, 10.0, 10.0).has_point(point):
			return rect
	return Rect2()


func _physics_process(delta: float) -> void:
	_skid_cooldown = maxf(_skid_cooldown - delta, 0.0)
	_coyote = maxf(_coyote - delta, 0.0)
	_jump_buffer = maxf(_jump_buffer - delta, 0.0)
	_sword_cooldown = maxf(_sword_cooldown - delta, 0.0)
	_invulnerable = maxf(_invulnerable - delta, 0.0)
	if _attack_timer > 0.0:
		_attack_timer = maxf(_attack_timer - delta, 0.0)
		_visual.attack_phase = 1.0 - (_attack_timer / 0.22)
		_visual.queue_redraw()
	elif _visual.attack_phase != 0.0:
		_visual.attack_phase = 0.0
		_visual.queue_redraw()

	var axis := 0.0
	var climb_axis := 0.0
	var sneak_input := false
	if controls_enabled:
		var raw_axis := clampf(
			Input.get_axis("move_left", "move_right") + touch_axis, -1.0, 1.0)
		# Sumbu dihaluskan agar mulai/berhenti/berbalik tidak menyentak,
		# tetapi tetap responsif (konstanta waktu ±70ms).
		_smoothed_axis = lerpf(_smoothed_axis, raw_axis, 1.0 - exp(-delta * 14.0))
		if absf(_smoothed_axis) < 0.02 and raw_axis == 0.0:
			_smoothed_axis = 0.0
		axis = _smoothed_axis
		climb_axis = clampf(
			Input.get_axis("climb_up", "climb_down") + touch_climb_axis, -1.0, 1.0)
		sneak_input = Input.is_action_pressed("climb_down") or touch_sneak
		if Input.is_action_just_pressed("jump"):
			press_jump()
		if Input.is_action_just_released("jump"):
			release_jump()

	var climb_rect := _current_climb_rect()
	if controls_enabled and climb_rect != Rect2() and not is_climbing:
		# Naik hanya bila belum di puncak, turun hanya bila belum di dasar;
		# tombol Tunduk di dasar tangga tetap berfungsi menyusup.
		if (climb_axis < 0.0 and global_position.y > climb_rect.position.y + 4.0) \
				or (climb_axis > 0.0 and global_position.y \
					< climb_rect.position.y + climb_rect.size.y - 4.0):
			is_climbing = true
	if is_climbing and (climb_rect == Rect2() or not controls_enabled):
		is_climbing = false
	# Selama memanjat, tabrakan platform dimatikan sementara supaya bisa
	# naik menembus tepi atap dan turun dari atap melewati tangga;
	# jalur tangga dijaga clamp horizontal di bawah.
	collision_mask = 0 if is_climbing else 1

	if is_climbing:
		is_sneaking = false
		velocity.x = axis * SPEED * 0.45
		velocity.y = climb_axis * CLIMB_SPEED
		# Sampai puncak: melangkah naik ke permukaan atap/platform.
		if climb_axis <= 0.0 and global_position.y <= climb_rect.position.y + 8.0:
			global_position.y = climb_rect.position.y
			velocity.y = 0.0
			is_climbing = false
		elif climb_axis >= 0.0 and global_position.y \
				>= climb_rect.position.y + climb_rect.size.y - 2.0:
			global_position.y = climb_rect.position.y + climb_rect.size.y
			velocity.y = 0.0
			is_climbing = false
		if _jump_buffer > 0.0:
			is_climbing = false
			velocity.y = JUMP_VELOCITY * 0.82
			_jump_buffer = 0.0
			_jump_cut_done = false
	else:
		is_sneaking = sneak_input and is_on_floor() and climb_rect == Rect2()
		# Transisi tunduk <-> jalan biasa berbaur, kecepatan & postur ikut halus.
		_sneak_blend = lerpf(_sneak_blend, 1.0 if is_sneaking else 0.0,
			1.0 - exp(-delta * 9.0))
		var speed_cap := lerpf(SPEED, SNEAK_SPEED, _sneak_blend)
		var target_speed := axis * speed_cap
		# Berbalik arah saat berlari terasa seperti mengerem (skid).
		var turning := axis != 0.0 and signf(axis) != signf(velocity.x) \
			and absf(velocity.x) > 96.0 and is_on_floor()
		if turning and _skid_cooldown <= 0.0:
			_skid_cooldown = 0.3
			emit_signal("skidded")
		# Akselerasi eksponensial: cepat di awal, melunak mendekati target;
		# berhenti pun meluncur pendek dan natural, tidak berhenti mendadak.
		var response := 11.0 if axis != 0.0 else 9.0
		if turning:
			response = 15.0
		if not is_on_floor():
			response = 5.5 # kendali udara lebih lembut
		velocity.x = lerpf(velocity.x, target_speed, 1.0 - exp(-delta * response))
		if axis == 0.0 and absf(velocity.x) < 3.0:
			velocity.x = 0.0
		if not is_on_floor():
			var gravity := GRAVITY_RISE if velocity.y < 0.0 else GRAVITY_FALL
			if absf(velocity.y) < 62.0:
				gravity = GRAVITY_APEX
			velocity.y = minf(velocity.y + gravity * delta, MAX_FALL_SPEED)
		elif velocity.y > 0.0:
			velocity.y = 0.0
		if _jump_buffer > 0.0 and (is_on_floor() or _coyote > 0.0):
			velocity.y = JUMP_VELOCITY
			_jump_buffer = 0.0
			_coyote = 0.0
			_jump_cut_done = false
			_visual.apply_squash(-0.45) # meregang saat melompat
			emit_signal("jumped")

	if axis != 0.0:
		facing = 1 if axis > 0.0 else -1

	var was_on_floor := is_on_floor()
	_fall_speed_before_land = velocity.y
	move_and_slide()
	if is_climbing and climb_rect != Rect2():
		# Tetap di jalur tangga selama memanjat agar tidak jatuh menembus
		# tepi atap satu arah; keluar menyamping lewat lompat.
		var ladder_center := climb_rect.position.x + climb_rect.size.x * 0.5
		global_position.x = clampf(global_position.x,
			ladder_center - 12.0, ladder_center + 12.0)
	if was_on_floor and not is_on_floor() and velocity.y >= 0.0:
		_coyote = COYOTE_TIME
	if not _was_on_floor and is_on_floor():
		_visual.apply_squash(clampf(_fall_speed_before_land / 620.0, 0.15, 0.85))
		emit_signal("landed", _fall_speed_before_land)
	_was_on_floor = is_on_floor()

	# Visual placeholder mengikuti gerak.
	var moving := absf(velocity.x) > 14.0 or (is_climbing and absf(velocity.y) > 8.0)
	if is_on_floor():
		_last_ground_y = global_position.y
		_visual.set_air_height(0.0)
	else:
		_visual.set_air_height(maxf(_last_ground_y - global_position.y, 0.0))
	if moving:
		# Fase langkah maju per jarak tanah (setengah siklus per langkah).
		var stride := 40.0 if is_sneaking else 48.0
		_walk_phase += absf(velocity.x) * delta / stride * PI
	else:
		_walk_phase += delta * 1.6
	_visual.set_facing(facing)
	_visual.crouching = is_sneaking
	_visual.crouch_amount = _sneak_blend
	if is_climbing:
		_visual.set_pose("climb")
	elif not is_on_floor():
		_visual.set_pose("jump_up" if velocity.y < 0.0 else "jump_down")
	else:
		_visual.set_pose("idle")
	_visual.set_ground_speed(absf(velocity.x))
	_visual.set_motion(_walk_phase, moving)
	# Kedip singkat saat kebal setelah terkena penjaga.
	visible = _invulnerable <= 0.0 or int(_invulnerable * 12.0) % 2 == 0
