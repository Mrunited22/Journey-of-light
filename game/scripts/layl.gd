extends CharacterBody2D

signal footstep(side)
## Layl, unta sahabat Hamza: mengikuti dengan jarak wajar, menunggu
## dengan tenang, dan bereaksi kecil saat dipanggil.
## Titik asal node adalah titik kaki.

const PlaceholderFigure := preload("res://scripts/placeholder_figure.gd")
const SpriteVisual := preload("res://scripts/sprite_visual.gd")

const GRAVITY := 900.0
const FOLLOW_OFFSET := 76.0
const MAX_SPEED := 140.0
const CRUISE_SPEED := 104.0

var mode: String = "follow" # follow | wait
var target = null # Node2D Hamza
var facing: int = 1

var _visual = null
var _reaction_label: Label
var _reaction_timer: float = 0.0
var _walk_phase: float = 0.0
var _stuck_timer: float = 0.0
var _last_x: float = 0.0
var _following_active: bool = false # histeresis agar tidak maju-mundur kecil
var _stand_timer: float = 0.0 # jeda berdiri dari duduk sebelum ikut
var _idle_affection_timer: float = 0.0


func _ready() -> void:
	collision_layer = 4
	collision_mask = 1
	floor_snap_length = 7.0
	var shape := CollisionShape2D.new()
	shape.name = "Collision"
	var rect := RectangleShape2D.new()
	rect.size = Vector2(52, 40)
	shape.shape = rect
	shape.position = Vector2(0, -20)
	add_child(shape)
	_visual = SpriteVisual.new() if SpriteVisual.has_sprite("layl") else PlaceholderFigure.new()
	_visual.name = "Visual"
	_visual.setup("layl")
	_visual.foot_contact.connect(func(side: int) -> void:
		if is_on_floor():
			emit_signal("footstep", side))
	add_child(_visual)
	_reaction_label = Label.new()
	_reaction_label.position = Vector2(-16, -86)
	_reaction_label.size = Vector2(32, 24)
	_reaction_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_reaction_label.add_theme_font_size_override("font_size", 18)
	_reaction_label.add_theme_color_override("font_color", Color(0.78, 0.36, 0.20))
	_reaction_label.visible = false
	add_child(_reaction_label)
	_last_x = global_position.x


func set_waiting(waiting: bool) -> void:
	mode = "wait" if waiting else "follow"
	if waiting:
		_visual.set_state("sitting")
		_following_active = false
	else:
		# Berdiri dulu sebentar (pose transisi v3 bila ada), baru ikut.
		_stand_timer = 0.38
		_visual.set_state("transition")
	_show_reaction("♪" if waiting else "♥")


func is_waiting() -> bool:
	return mode == "wait"


func react() -> void:
	_show_reaction("♥")
	_visual.apply_squash(-0.3)
	if is_on_floor() and mode != "wait":
		velocity.y = -120.0 # lompatan kecil gembira saat dipanggil


func show_affection() -> void:
	_show_reaction("♥")


func teleport_near(at_position: Vector2) -> void:
	global_position = at_position
	velocity = Vector2.ZERO
	mode = "follow"
	_visual.set_state("idle")
	_show_reaction("♥")


func _show_reaction(text: String) -> void:
	_reaction_label.text = text
	_reaction_label.visible = true
	_reaction_timer = 1.4


func _physics_process(delta: float) -> void:
	if _reaction_timer > 0.0:
		_reaction_timer -= delta
		_reaction_label.position.y = -86.0 - (1.4 - _reaction_timer) * 8.0
		if _reaction_timer <= 0.0:
			_reaction_label.visible = false

	if not is_on_floor():
		velocity.y = minf(velocity.y + GRAVITY * delta, 520.0)
	elif velocity.y > 0.0:
		velocity.y = 0.0

	var desired_x := global_position.x
	var wants_move := false
	if _stand_timer > 0.0:
		_stand_timer -= delta
		velocity.x = move_toward(velocity.x, 0.0, 900.0 * delta)
		if _stand_timer <= 0.0:
			_visual.set_state("idle")
	elif mode == "follow" and target != null:
		desired_x = target.global_position.x - float(target.facing) * FOLLOW_OFFSET
		var dx: float = desired_x - global_position.x
		var dy: float = target.global_position.y - global_position.y
		# Histeresis: mulai jalan bila cukup jauh, berhenti bila sudah dekat,
		# supaya Layl tidak gelisah maju-mundur di samping Hamza.
		if absf(dx) > 92.0:
			_following_active = true
		elif absf(dx) < 34.0:
			_following_active = false
		# Bila Hamza di atap jauh di atas, Layl menunggu di bawah dengan
		# tenang alih-alih menembus platform mengejarnya.
		if _following_active and dy > -72.0:
			wants_move = true
			# Kecepatan tujuan sebanding jarak: mendekat melambat halus,
			# jauh berjalan tenang, sangat jauh baru bergegas terbatas.
			var speed := clampf(absf(dx) * 1.55, 0.0, MAX_SPEED)
			if absf(dx) > 240.0:
				speed = MAX_SPEED
			elif absf(dx) > 110.0:
				speed = minf(speed, CRUISE_SPEED + 24.0)
			var desired_velocity := signf(dx) * speed
			velocity.x = lerpf(velocity.x, desired_velocity,
				1.0 - exp(-delta * 3.4))
			facing = 1 if dx > 0.0 else -1
		else:
			velocity.x = lerpf(velocity.x, 0.0, 1.0 - exp(-delta * 4.2))
			if absf(velocity.x) < 3.0:
				velocity.x = 0.0
			if absf(target.global_position.x - global_position.x) > 30.0:
				facing = 1 if target.global_position.x > global_position.x else -1
		# Momen sahabat: Hamza diam lama di dekat Layl -> Layl menyapa kecil.
		var target_still: bool = absf(target.velocity.x) < 8.0 \
			and target.is_on_floor()
		if target_still and not _following_active \
				and global_position.distance_to(target.global_position) < 150.0:
			_idle_affection_timer += delta
			if _idle_affection_timer > 6.0:
				_idle_affection_timer = 0.0
				_show_reaction("♥")
		else:
			_idle_affection_timer = 0.0
	else:
		velocity.x = move_toward(velocity.x, 0.0, 760.0 * delta)

	# Lompat kecil bila tersangkut tepi/celah saat mengikuti.
	if wants_move and is_on_floor():
		if absf(global_position.x - _last_x) < 0.4 and absf(velocity.x) > 40.0:
			_stuck_timer += delta
			if _stuck_timer > 0.28:
				velocity.y = -300.0
				_stuck_timer = 0.0
		else:
			_stuck_timer = 0.0
	_last_x = global_position.x

	move_and_slide()

	var moving := absf(velocity.x) > 16.0
	if moving:
		_walk_phase += absf(velocity.x) * delta / 52.0 * PI
	else:
		_walk_phase += delta * 1.4
	_visual.set_facing(facing)
	_visual.set_ground_speed(absf(velocity.x))
	_visual.set_motion(_walk_phase, moving)
