extends CanvasLayer
## HUD sangat minimal: hati + air kecil di kiri atas, tujuan singkat
## yang muncul seperlunya, toast, panel pengaturan (kesulitan & suara),
## dan panel selesai vertical slice.

signal difficulty_selected(value)
signal sound_selected(value)
signal ambient_quality_selected(value)
signal restart_checkpoint
signal new_game
signal settings_open_changed(open)

var settings_open: bool = false

var _status_label: Label
var _objective_label: Label
var _objective_panel: Panel
var _toast_label: Label
var _settings_panel: Panel
var _completion_panel: Panel
var _difficulty_buttons: Dictionary = {}
var _sound_buttons: Dictionary = {}
var _ambient_buttons: Dictionary = {}
var _objective_timer: Timer
var _toast_timer: Timer
var _vignette: ColorRect
var _fade_rect: ColorRect
var _status_panel: Panel


func _ready() -> void:
	layer = 40
	_build_overlays()
	_build_status()
	_build_objective()
	_build_toast()
	_build_settings()
	_build_completion()
	_objective_timer = Timer.new()
	_objective_timer.one_shot = true
	_objective_timer.timeout.connect(func() -> void: _objective_panel.visible = false)
	add_child(_objective_timer)
	_toast_timer = Timer.new()
	_toast_timer.one_shot = true
	_toast_timer.timeout.connect(func() -> void: _toast_label.visible = false)
	add_child(_toast_timer)


func set_health(health: int, max_health: int) -> void:
	_refresh_status(health, max_health, -1, -1)


func set_water(water: int, max_water: int) -> void:
	_refresh_status(-1, -1, water, max_water)


var _health: int = 3
var _max_health: int = 3
var _water: int = 0
var _max_water: int = 3


func _refresh_status(health: int, max_health: int, water: int, max_water: int) -> void:
	if health >= 0:
		_health = health
		_max_health = max_health
	if water >= 0:
		_water = water
		_max_water = max_water
	var hearts := ""
	for i in range(_max_health):
		hearts += "♥" if i < _health else "♡"
	var drops := ""
	for i in range(_max_water):
		drops += "●" if i < _water else "○"
	_status_label.text = "%s   Air %s" % [hearts, drops]
	_status_label.add_theme_color_override("font_color",
		Color(1.0, 0.55, 0.45) if _health <= 1 else Color(1.0, 0.88, 0.72))
	# Pop kecil setiap hati/air berubah agar perubahan terasa.
	if _status_panel != null:
		_status_panel.pivot_offset = _status_panel.size * 0.5
		_status_panel.scale = Vector2(1.07, 1.07)
		var tween := create_tween()
		tween.tween_property(_status_panel, "scale", Vector2.ONE, 0.22)\
			.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func show_objective(text: String, seconds: float = 5.0) -> void:
	_objective_label.text = text
	_objective_panel.visible = true
	_objective_timer.start(seconds)


func show_toast(text: String, seconds: float = 2.6) -> void:
	_toast_label.text = text
	_toast_label.visible = true
	_toast_timer.start(seconds)


func set_difficulty(value: String) -> void:
	for key in _difficulty_buttons.keys():
		(_difficulty_buttons[key] as Button).modulate = (
			Color(1.18, 1.05, 0.75) if key == value else Color.WHITE)


func set_sound_mode(value: String) -> void:
	for key in _sound_buttons.keys():
		(_sound_buttons[key] as Button).modulate = (
			Color(1.18, 1.05, 0.75) if key == value else Color.WHITE)


func show_completion() -> void:
	_completion_panel.visible = true


func hide_completion() -> void:
	_completion_panel.visible = false


func set_ambient_quality(value: String) -> void:
	for key in _ambient_buttons.keys():
		(_ambient_buttons[key] as Button).modulate = (
			Color(1.15, 1.08, 0.82) if key == value else Color.WHITE)


func toggle_settings() -> void:
	set_settings_open(not settings_open)


func set_settings_open(open: bool) -> void:
	settings_open = open
	_settings_panel.visible = open
	emit_signal("settings_open_changed", open)


func _panel_style(alpha: float = 0.82) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.16, 0.11, 0.08, alpha)
	style.border_color = Color(0.95, 0.72, 0.38, 0.85)
	style.set_border_width_all(2)
	style.set_corner_radius_all(14)
	return style


func _make_label(text: String, pos: Vector2, size: Vector2, font_size: int,
		color: Color = Color(0.99, 0.95, 0.88)) -> Label:
	var label := Label.new()
	label.text = text
	label.position = pos
	label.size = size
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	label.add_theme_color_override("font_shadow_color", Color(0.25, 0.15, 0.08, 0.75))
	label.add_theme_constant_override("shadow_offset_x", 1)
	label.add_theme_constant_override("shadow_offset_y", 1)
	return label


func _make_button(text: String, pos: Vector2, size: Vector2,
		font_size: int = 15) -> Button:
	var button := Button.new()
	button.text = text
	button.position = pos
	button.size = size
	button.focus_mode = Control.FOCUS_NONE
	button.add_theme_font_size_override("font_size", font_size)
	button.add_theme_color_override("font_color", Color(0.99, 0.95, 0.88))
	button.add_theme_color_override("font_pressed_color", Color(0.20, 0.14, 0.08))
	var normal := StyleBoxFlat.new()
	normal.bg_color = Color(0.30, 0.20, 0.13, 0.92)
	normal.border_color = Color(0.98, 0.84, 0.58, 0.8)
	normal.set_border_width_all(2)
	normal.set_corner_radius_all(12)
	var pressed := normal.duplicate() as StyleBoxFlat
	pressed.bg_color = Color(0.98, 0.80, 0.46, 0.95)
	button.add_theme_stylebox_override("normal", normal)
	button.add_theme_stylebox_override("hover", normal)
	button.add_theme_stylebox_override("pressed", pressed)
	return button


func flash_hurt() -> void:
	_vignette.color.a = 0.34
	var tween := create_tween()
	tween.tween_property(_vignette, "color:a", 0.0, 0.55)


func fade_out(seconds: float = 0.32) -> void:
	_fade_rect.mouse_filter = Control.MOUSE_FILTER_STOP
	var tween := create_tween()
	tween.tween_property(_fade_rect, "color:a", 1.0, seconds)


func fade_in(seconds: float = 0.42) -> void:
	var tween := create_tween()
	tween.tween_property(_fade_rect, "color:a", 0.0, seconds)
	tween.tween_callback(func() -> void:
		_fade_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE)


func _build_overlays() -> void:
	_vignette = ColorRect.new()
	_vignette.color = Color(0.72, 0.16, 0.10, 0.0)
	_vignette.position = Vector2.ZERO
	_vignette.size = Vector2(640, 360)
	_vignette.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_vignette)
	_fade_rect = ColorRect.new()
	_fade_rect.color = Color(0.10, 0.07, 0.05, 0.0)
	_fade_rect.position = Vector2.ZERO
	_fade_rect.size = Vector2(640, 360)
	_fade_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_fade_rect)


func _build_status() -> void:
	var panel := Panel.new()
	_status_panel = panel
	panel.position = Vector2(12, 10)
	panel.size = Vector2(196, 38)
	panel.add_theme_stylebox_override("panel", _panel_style(0.55))
	add_child(panel)
	_status_label = _make_label("♥♥♥   Air ○○○", Vector2(14, 7), Vector2(180, 26), 17,
		Color(1.0, 0.88, 0.72))
	panel.add_child(_status_label)
	var settings_button := _make_button("⚙ Atur", Vector2(556, 10), Vector2(72, 38), 15)
	settings_button.pressed.connect(toggle_settings)
	add_child(settings_button)


func _build_objective() -> void:
	_objective_panel = Panel.new()
	_objective_panel.position = Vector2(216, 10)
	_objective_panel.size = Vector2(328, 40)
	_objective_panel.add_theme_stylebox_override("panel", _panel_style(0.62))
	_objective_panel.visible = false
	add_child(_objective_panel)
	_objective_label = _make_label("", Vector2(10, 4), Vector2(308, 34), 15)
	_objective_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_objective_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_objective_panel.add_child(_objective_label)


func _build_toast() -> void:
	_toast_label = _make_label("", Vector2(120, 58), Vector2(400, 30), 17,
		Color(1.0, 0.90, 0.68))
	_toast_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_toast_label.visible = false
	add_child(_toast_label)


func _build_settings() -> void:
	_settings_panel = Panel.new()
	_settings_panel.position = Vector2(150, 42)
	_settings_panel.size = Vector2(340, 336)
	_settings_panel.add_theme_stylebox_override("panel", _panel_style(0.94))
	_settings_panel.visible = false
	add_child(_settings_panel)
	_settings_panel.add_child(_make_label("Pengaturan Perjalanan",
		Vector2(20, 12), Vector2(300, 28), 19, Color(0.98, 0.80, 0.46)))
	_settings_panel.add_child(_make_label("Kesulitan",
		Vector2(20, 48), Vector2(300, 22), 15))
	var difficulties := [
		["tenang", "Tenang"], ["biasa", "Biasa"], ["berani", "Berani"],
	]
	for i in range(difficulties.size()):
		var value: String = difficulties[i][0]
		var button := _make_button(difficulties[i][1],
			Vector2(20 + i * 104, 74), Vector2(96, 40), 15)
		button.pressed.connect(func() -> void: emit_signal("difficulty_selected", value))
		_settings_panel.add_child(button)
		_difficulty_buttons[value] = button
	_settings_panel.add_child(_make_label("Suara",
		Vector2(20, 126), Vector2(300, 22), 15))
	var sounds := [
		["alam", "Alam saja"], ["alam_musik", "Oud/ney + alam"], ["musik", "Musik saja"],
	]
	for i in range(sounds.size()):
		var value: String = sounds[i][0]
		var button := _make_button(sounds[i][1],
			Vector2(20 + i * 104, 152), Vector2(96, 44), 13)
		button.pressed.connect(func() -> void: emit_signal("sound_selected", value))
		_settings_panel.add_child(button)
		_sound_buttons[value] = button
	_settings_panel.add_child(_make_label("Environment hidup",
		Vector2(20, 204), Vector2(300, 22), 15))
	var qualities := [
		["rendah", "Ringan"], ["sedang", "Seimbang"], ["tinggi", "Maksimal"],
	]
	for i in range(qualities.size()):
		var qvalue: String = qualities[i][0]
		var qbutton := _make_button(qualities[i][1],
			Vector2(20 + i * 104, 228), Vector2(96, 38), 14)
		qbutton.pressed.connect(func() -> void:
			emit_signal("ambient_quality_selected", qvalue))
		_settings_panel.add_child(qbutton)
		_ambient_buttons[qvalue] = qbutton
	var restart := _make_button("Kembali ke checkpoint",
		Vector2(20, 278), Vector2(196, 42), 14)
	restart.pressed.connect(func() -> void:
		set_settings_open(false)
		emit_signal("restart_checkpoint"))
	_settings_panel.add_child(restart)
	var fresh := _make_button("Mulai baru", Vector2(224, 278), Vector2(96, 42), 14)
	fresh.pressed.connect(func() -> void: emit_signal("new_game"))
	_settings_panel.add_child(fresh)
	var close := _make_button("Tutup", Vector2(270, 10), Vector2(56, 32), 14)
	close.pressed.connect(func() -> void: set_settings_open(false))
	_settings_panel.add_child(close)


func _build_completion() -> void:
	_completion_panel = Panel.new()
	_completion_panel.position = Vector2(140, 78)
	_completion_panel.size = Vector2(360, 196)
	_completion_panel.add_theme_stylebox_override("panel", _panel_style(0.94))
	_completion_panel.visible = false
	add_child(_completion_panel)
	var title := _make_label("✦  Oasis Journey selesai  ✦",
		Vector2(20, 18), Vector2(320, 30), 20, Color(0.98, 0.80, 0.46))
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_completion_panel.add_child(title)
	var body := _make_label(
		"Hamza dan Layl berangkat membawa amanah.\nAir oasis kembali untuk warga.",
		Vector2(24, 58), Vector2(312, 58), 16)
	body.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_completion_panel.add_child(body)
	var again := _make_button("Main lagi dari awal", Vector2(82, 132), Vector2(196, 44), 15)
	again.pressed.connect(func() -> void: emit_signal("new_game"))
	_completion_panel.add_child(again)
