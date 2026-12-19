extends CharacterBody2D
## Penjaga sumur: patroli, curiga (?), mengejar (!), lalu pingsan/kabur
## terkena pedang ringan. Tanpa darah, sesuai keputusan pemilik.
## Titik asal node adalah titik kaki.

signal spotted
signal hit_player(guard)
signal defeated(guard)

const PlaceholderFigure := preload("res://scripts/placeholder_figure.gd")
const SpriteVisual := preload("res://scripts/sprite_visual.gd")

const GRAVITY := 900.0
const PATROL_SPEED := 56.0
const CHASE_SPEED := 108.0
const DETECTION_RANGE := 178.0
const ATTACK_RANGE := 40.0

var guard_id: String = ""
var patrol_min: float = 0.0
var patrol_max: float = 0.0
var facing: int = -1
var reaction: String = "faint" # faint | flee
var speed_scale: float = 1.0
var detection_scale: float = 1.0
var target = null # Hamza
var state: String = "patrol" # patrol|pause|investigate|chase|telegraph|stun|fainted|fleeing
var alert_level: float = 0.0

var _visual = null
var _alert_label: Label
var _collision: CollisionShape2D
var _hp: int = 2
var _stun_timer: float = 0.0
var _attack_cooldown: float = 0.0
var _lose_timer: float = 0.0
var _flee_timer: float = 0.0
var _walk_phase: float = 0.0
var _defeated_emitted: bool = false
var _pause_timer: float = 0.0
var _look_timer: float = 0.0
var _telegraph_timer: float = 0.0
var _last_seen_x: float = 0.0
var _investigate_timer: float = 0.0


func setup(data: Dictionary) -> void:
	guard_id = str(data.get("id", "guard"))
	var patrol = data.get("patrol", {})
	if patrol is Dictionary:
		patrol_min = float(patrol.get("x_min", global_position.x - 120.0))
		patrol_max = float(patrol.get("x_max", global_position.x + 120.0))
	else:
		patrol_min = global_position.x - 120.0
		patrol_max = global_position.x + 120.0
	facing = -1 if int(data.get("facing", -1)) < 0 else 1
	# Kontrak belum mewajibkan reaction: penjaga pertama kabur (lebih
	# lembut), berikutnya pingsan, kecuali data menentukan sendiri.
	reaction = str(data.get("reaction",
		"flee" if guard_id.ends_with("_1") else "faint"))
	_hp = 1 if reaction == "flee" else 2


func _ready() -> void:
	collision_layer = 8
	collision_mask = 1
	floor_snap_length = 7.0
	_collision = CollisionShape2D.new()
	_collision.name = "Collision"
	var rect := RectangleShape2D.new()
	rect.size = Vector2(24, 48)
	_collision.shape = rect
	_collision.position = Vector2(0, -24)
	add_child(_collision)
	_visual = SpriteVisual.new() if SpriteVisual.has_sprite("guard") else PlaceholderFigure.new()
	_visual.name = "Visual"
	_visual.setup("guard")
	add_child(_visual)
	_alert_label = Label.new()
	_alert_label.position = Vector2(-14, -92)
	_alert_label.size = Vector2(28, 28)
	_alert_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_alert_label.add_theme_font_size_override("font_size", 24)
	_alert_label.visible = false
	add_child(_alert_label)


func is_defeated() -> bool:
	return state in ["fainted", "fleeing"]


func calm_down() -> void:
	# Setelah Hamza kembali ke checkpoint, penjaga yang belum kalah
	# kembali patroli agar pemain bisa mencoba jalur lain.
	if is_defeated():
		return
	state = "patrol"
	alert_level = 0.0
	_lose_timer = 0.0
	_telegraph_timer = 0.0


func take_hit(from_x: float) -> void:
	if is_defeated():
		return
	_hp -= 1
	_visual.flash()
	_visual.apply_squash(0.5)
	velocity.x = 190.0 if global_position.x >= from_x else -190.0
	velocity.y = -150.0
	if reaction == "flee" or _hp <= 0:
		if reaction == "flee":
			state = "fleeing"
			_flee_timer = 2.6
			facing = 1 if global_position.x >= from_x else -1
			_visual.set_state("fleeing")
		else:
			state = "fainted"
			_visual.set_state("fainted")
			_collision.set_deferred("disabled", true)
		alert_level = 0.0
		if not _defeated_emitted:
			_defeated_emitted = true
			emit_signal("defeated", self)
	else:
		state = "stun"
		_stun_timer = 0.75
		alert_level = 1.0


func _can_see_target() -> bool:
	if target == null or is_defeated() or state == "stun":
		return false
	var dx: float = target.global_position.x - global_position.x
	var dy: float = target.global_position.y - global_position.y
	var range_now := DETECTION_RANGE * detection_scale
	if target.is_sneaking:
		range_now *= 0.55
	if absf(dx) > range_now or absf(dy) > 72.0:
		return false
	# Kerucut pandang ke arah hadap; sangat dekat tetap terasa.
	return signf(dx) == float(facing) or absf(dx) < 44.0


func _physics_process(delta: float) -> void:
	_attack_cooldown = maxf(_attack_cooldown - delta, 0.0)
	if not is_on_floor():
		velocity.y = minf(velocity.y + GRAVITY * delta, 520.0)
	elif velocity.y > 0.0:
		velocity.y = 0.0

	match state:
		"fainted":
			velocity.x = move_toward(velocity.x, 0.0, 700.0 * delta)
		"fleeing":
			_flee_timer -= delta
			velocity.x = float(facing) * 196.0
			if _flee_timer <= 0.0:
				modulate.a = maxf(modulate.a - delta * 1.6, 0.0)
				if modulate.a <= 0.02:
					visible = false
					set_physics_process(false)
		"stun":
			_stun_timer -= delta
			velocity.x = move_toward(velocity.x, 0.0, 700.0 * delta)
			if _stun_timer <= 0.0:
				state = "chase"
		_:
			_update_perception(delta)
			if state == "telegraph":
				# Ancang-ancang serangan yang terbaca: pemain sempat menghindar.
				velocity.x = move_toward(velocity.x, 0.0, 900.0 * delta)
				_telegraph_timer -= delta
				modulate = Color(1.25, 0.92, 0.82)
				if _telegraph_timer <= 0.0:
					modulate = Color.WHITE
					state = "chase"
					_attack_cooldown = 1.15 / speed_scale
					if target != null and absf(
							target.global_position.x - global_position.x) < 56.0 \
							and absf(target.global_position.y
								- global_position.y) < 58.0:
						velocity.x = float(facing) * 130.0
						emit_signal("hit_player", self)
			elif state == "chase" and target != null:
				var dx: float = target.global_position.x - global_position.x
				facing = 1 if dx >= 0.0 else -1
				if absf(dx) > ATTACK_RANGE:
					velocity.x = float(facing) * CHASE_SPEED * speed_scale
				else:
					velocity.x = move_toward(velocity.x, 0.0, 900.0 * delta)
					if _attack_cooldown <= 0.0 and absf(
							target.global_position.y - global_position.y) < 58.0:
						state = "telegraph"
						_telegraph_timer = 0.38 / detection_scale
						_visual.apply_squash(-0.4)
			elif state == "investigate":
				# Pergi memeriksa titik terakhir Hamza terlihat, lalu menyerah.
				var idx := _last_seen_x - global_position.x
				if absf(idx) > 14.0:
					facing = 1 if idx > 0.0 else -1
					velocity.x = float(facing) * 72.0 * speed_scale
				else:
					velocity.x = move_toward(velocity.x, 0.0, 900.0 * delta)
					_investigate_timer -= delta
					_look_timer -= delta
					if _look_timer <= 0.0:
						_look_timer = 0.55
						facing = -facing
					if _investigate_timer <= 0.0:
						state = "patrol"
						alert_level = 0.2
			elif state == "pause":
				# Berhenti di ujung patroli dan menoleh, terasa hidup & adil:
				# pemain bisa membaca irama untuk menyusup.
				velocity.x = move_toward(velocity.x, 0.0, 900.0 * delta)
				_pause_timer -= delta
				_look_timer -= delta
				if _look_timer <= 0.0 and _pause_timer > 0.35:
					_look_timer = 0.6
					facing = -facing
				if _pause_timer <= 0.0:
					state = "patrol"
			else:
				# Patroli bolak-balik di rentang JSON.
				velocity.x = float(facing) * PATROL_SPEED * speed_scale
				if global_position.x <= patrol_min and facing < 0:
					facing = 1
					state = "pause"
					_pause_timer = 1.25
					_look_timer = 0.6
				elif global_position.x >= patrol_max and facing > 0:
					facing = -1
					state = "pause"
					_pause_timer = 1.25
					_look_timer = 0.6

	move_and_slide()
	# Jaga patroli tetap di rentangnya walau terdorong.
	if state in ["patrol", "pause"]:
		global_position.x = clampf(global_position.x, patrol_min - 4.0, patrol_max + 4.0)

	var moving := absf(velocity.x) > 12.0
	if moving:
		_walk_phase += absf(velocity.x) * delta / 38.0 * PI
	else:
		_walk_phase += delta * 1.4
	_visual.set_facing(facing)
	_visual.set_ground_speed(absf(velocity.x))
	_visual.set_motion(_walk_phase, moving)
	_update_alert_label()


func _update_perception(delta: float) -> void:
	if state == "telegraph":
		return
	if _can_see_target():
		var was_chasing := state == "chase"
		if target != null:
			_last_seen_x = target.global_position.x
		alert_level = minf(alert_level + delta / 0.65, 1.0)
		_lose_timer = 0.0
		if alert_level > 0.35 and target != null:
			var dx: float = target.global_position.x - global_position.x
			if absf(dx) > 8.0:
				facing = 1 if dx > 0.0 else -1
		if alert_level >= 1.0 and not was_chasing:
			state = "chase"
			emit_signal("spotted")
	else:
		if state == "chase":
			_lose_timer += delta
			# Tali kekang: penjaga tidak mengejar tanpa batas dari posnya.
			var home_center := (patrol_min + patrol_max) * 0.5
			if _lose_timer > 2.6 or absf(global_position.x - home_center) > 430.0:
				state = "investigate"
				_investigate_timer = 1.6
				_look_timer = 0.4
				alert_level = 0.55
				_lose_timer = 0.0
		else:
			alert_level = maxf(alert_level - delta * 0.55, 0.0)


func _update_alert_label() -> void:
	if state in ["chase", "telegraph"]:
		_alert_label.text = "!"
		_alert_label.add_theme_color_override("font_color", Color(0.85, 0.22, 0.16))
		_alert_label.visible = true
	elif alert_level > 0.12 and not is_defeated():
		_alert_label.text = "?"
		_alert_label.add_theme_color_override("font_color", Color(0.92, 0.62, 0.14))
		_alert_label.visible = true
	else:
		_alert_label.visible = false
