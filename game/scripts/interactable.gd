extends Node2D
## Entitas yang dapat diajak berinteraksi / penanda dunia dari JSON:
## NPC, tawanan, sumber air, perbekalan, gerbang, checkpoint,
## tempat Layl menunggu, dan tujuan keluar.
## Titik asal node adalah titik kaki (gerbang: tengah bawah).

const PlaceholderFigure := preload("res://scripts/placeholder_figure.gd")
const SpriteVisual := preload("res://scripts/sprite_visual.gd")

var entity_id: String = ""
var kind: String = ""
var role: String = ""
var amount: int = 1
var locked: bool = false
var used: bool = false

var _visual = null
var _icon_label: Label
var _gate_body: StaticBody2D
var _gate_shape: CollisionShape2D
var _time: float = 0.0


func setup(data: Dictionary) -> void:
	entity_id = str(data.get("id", ""))
	kind = str(data.get("kind", ""))
	role = str(data.get("role", ""))
	amount = int(data.get("amount", 1))
	locked = bool(data.get("locked", false))


func _ready() -> void:
	_visual = SpriteVisual.new() if SpriteVisual.has_sprite(kind, role, entity_id) \
		else PlaceholderFigure.new()
	_visual.name = "Visual"
	_visual.setup(kind, role, entity_id)
	if kind == "captive":
		_visual.set_state("bound")
	if kind == "gate":
		_visual.set_state("locked" if locked else "open")
	add_child(_visual)

	if kind == "gate":
		_gate_body = StaticBody2D.new()
		_gate_body.name = "GateCollision"
		_gate_body.collision_layer = 1
		_gate_body.collision_mask = 0
		_gate_shape = CollisionShape2D.new()
		var rect := RectangleShape2D.new()
		rect.size = Vector2(30, 96)
		_gate_shape.shape = rect
		_gate_shape.position = Vector2(0, -48)
		_gate_shape.disabled = not locked
		_gate_body.add_child(_gate_shape)
		add_child(_gate_body)

	_icon_label = Label.new()
	_icon_label.position = Vector2(-20, -84)
	_icon_label.size = Vector2(40, 24)
	_icon_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_icon_label.add_theme_font_size_override("font_size", 17)
	_icon_label.add_theme_color_override("font_color", Color(0.98, 0.82, 0.40))
	_icon_label.add_theme_color_override("font_shadow_color", Color(0.25, 0.15, 0.08, 0.8))
	_icon_label.add_theme_constant_override("shadow_offset_x", 1)
	_icon_label.add_theme_constant_override("shadow_offset_y", 1)
	_icon_label.text = _default_icon()
	_icon_label.visible = _icon_label.text != ""
	add_child(_icon_label)


func _default_icon() -> String:
	match kind:
		"npc":
			return "!"
		"captive":
			return "!"
		"water_source":
			return "◆"
		"supplies":
			return "●"
		"checkpoint":
			return ""
		"camel_rest":
			return "♪"
		"goal":
			return "✦"
		_:
			return ""


func set_icon(text: String) -> void:
	_icon_label.text = text
	_icon_label.visible = text != ""


func set_facing(value: int) -> void:
	if _visual != null:
		_visual.set_facing(value)


func set_motion_phase(phase: float, moving: bool) -> void:
	if _visual != null:
		_visual.set_ground_speed(20.0 if moving else 0.0)
		_visual.set_motion(phase, moving)


func set_visual_state(value: String) -> void:
	_visual.set_state(value)


func open_gate() -> void:
	locked = false
	_visual.set_state("open")
	if _gate_shape != null:
		_gate_shape.set_deferred("disabled", true)
	set_icon("")


func mark_used() -> void:
	used = true
	_visual.set_state("used")
	set_icon("")


func _process(delta: float) -> void:
	_time += delta
	if _icon_label != null and _icon_label.visible:
		_icon_label.position.y = -84.0 + sin(_time * 2.6) * 3.0
