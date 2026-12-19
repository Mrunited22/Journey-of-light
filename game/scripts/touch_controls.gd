extends CanvasLayer
## Tombol sentuh HP besar & sederhana (viewport dasar 640x360).
## Kiri: jalan + tunduk. Kanan: Aksi kontekstual, Lompat, Layl.
## Tombol panjat ▲ hanya muncul di dekat tangga.
## Keyboard tetap bekerja lewat aksi input (lihat input_setup.gd).

signal action_pressed
signal jump_pressed
signal jump_released
signal call_pressed

var _left_held: bool = false
var _right_held: bool = false
var _up_held: bool = false
var _down_held: bool = false
var _action_button: Button
var _call_button: Button
var _up_button: Button
var _jump_button: Button


func _ready() -> void:
	layer = 30
	_make_hold_button("◀", Vector2(14, 278), Vector2(64, 64), "_left_held")
	_make_hold_button("▶", Vector2(88, 278), Vector2(64, 64), "_right_held")
	_make_hold_button("Tunduk", Vector2(162, 292), Vector2(58, 50), "_down_held", 13)
	_up_button = _make_hold_button("▲\nPanjat", Vector2(51, 202), Vector2(64, 64),
		"_up_held", 14)
	_up_button.visible = false

	_call_button = _make_tap_button("Layl\nTunggu", Vector2(452, 196), Vector2(64, 58), 14)
	_call_button.pressed.connect(func() -> void: emit_signal("call_pressed"))
	_jump_button = _make_button("Lompat", Vector2(452, 278), Vector2(72, 64), 15)
	_jump_button.button_down.connect(func() -> void: emit_signal("jump_pressed"))
	_jump_button.button_up.connect(func() -> void: emit_signal("jump_released"))
	add_child(_jump_button)
	_action_button = _make_tap_button("Aksi", Vector2(536, 262), Vector2(90, 80), 17)
	_action_button.pressed.connect(func() -> void: emit_signal("action_pressed"))


func get_axis() -> float:
	return (1.0 if _right_held else 0.0) - (1.0 if _left_held else 0.0)


func get_climb_axis() -> float:
	# Tombol ▲ untuk naik, Tunduk (▼) untuk turun tangga.
	return (1.0 if _down_held else 0.0) - (1.0 if _up_held else 0.0)


func is_sneak_held() -> bool:
	return _down_held


func set_action_label(text: String, highlighted: bool) -> void:
	if _action_button.text != text:
		_action_button.text = text
		_action_button.pivot_offset = _action_button.size * 0.5
		_action_button.scale = Vector2(1.08, 1.08)
		var tween := create_tween()
		tween.tween_property(_action_button, "scale", Vector2.ONE, 0.18)\
			.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_action_button.modulate = Color(1.15, 1.08, 0.82) if highlighted else Color.WHITE


func set_call_label(waiting: bool) -> void:
	_call_button.text = "Layl\nIkut" if waiting else "Layl\nTunggu"


func set_climb_available(available: bool) -> void:
	_up_button.visible = available
	if not available:
		_up_held = false


func _make_hold_button(text: String, pos: Vector2, size: Vector2, flag: String,
		font_size: int = 22) -> Button:
	var button := _make_button(text, pos, size, font_size)
	button.button_down.connect(func() -> void: set(flag, true))
	button.button_up.connect(func() -> void: set(flag, false))
	add_child(button)
	return button


func _make_tap_button(text: String, pos: Vector2, size: Vector2,
		font_size: int = 16) -> Button:
	var button := _make_button(text, pos, size, font_size)
	add_child(button)
	return button


func _make_button(text: String, pos: Vector2, size: Vector2,
		font_size: int = 16) -> Button:
	var button := Button.new()
	button.text = text
	button.position = pos
	button.size = size
	button.focus_mode = Control.FOCUS_NONE
	button.add_theme_font_size_override("font_size", font_size)
	button.add_theme_color_override("font_color", Color(0.99, 0.95, 0.88))
	button.add_theme_color_override("font_pressed_color", Color(0.20, 0.14, 0.08))
	var normal := StyleBoxFlat.new()
	normal.bg_color = Color(0.16, 0.11, 0.08, 0.42)
	normal.border_color = Color(0.98, 0.84, 0.58, 0.62)
	normal.set_border_width_all(2)
	normal.set_corner_radius_all(16)
	var pressed := normal.duplicate() as StyleBoxFlat
	pressed.bg_color = Color(0.98, 0.80, 0.46, 0.92)
	button.add_theme_stylebox_override("normal", normal)
	button.add_theme_stylebox_override("hover", normal)
	button.add_theme_stylebox_override("pressed", pressed)
	button.pivot_offset = size * 0.5
	button.button_down.connect(func() -> void:
		button.scale = Vector2(0.93, 0.93))
	button.button_up.connect(func() -> void:
		var tween := create_tween()
		tween.tween_property(button, "scale", Vector2.ONE, 0.14)\
			.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT))
	return button
