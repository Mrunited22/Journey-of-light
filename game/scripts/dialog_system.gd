extends CanvasLayer
## Kotak dialog bawah layar: nama pembicara, teks berangsur muncul,
## maju dengan tombol Aksi / E / ketuk panel.
## Data mengikuti kontrak dialog v1; dialog khusus singkat juga bisa
## diberikan langsung oleh gameplay (pengingat NPC dan sejenisnya).

signal dialog_started(dialog_id)
signal dialog_finished(dialog_id)

var dialogs: Dictionary = {}
var active: bool = false
var current_id: String = ""

var _panel: Panel
var _speaker_label: Label
var _text_label: Label
var _hint_label: Label
var _lines: Array = []
var _index: int = 0
var _revealed: float = 0.0
var _advance_cooldown: float = 0.0

const SPEAKER_COLORS := {
	"Hamza": Color(0.55, 0.92, 0.88),
	"Tetua Aka": Color(0.98, 0.80, 0.46),
	"Anak Kecil": Color(1.0, 0.72, 0.50),
	"Tawanan": Color(0.82, 0.86, 0.95),
	"Warga": Color(0.85, 0.95, 0.70),
	"Catatan Perjalanan": Color(0.95, 0.88, 0.66),
}


func _ready() -> void:
	layer = 20
	_panel = Panel.new()
	_panel.position = Vector2(64, 246)
	_panel.size = Vector2(512, 102)
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.16, 0.11, 0.08, 0.88)
	style.border_color = Color(0.95, 0.72, 0.38, 0.9)
	style.set_border_width_all(2)
	style.set_corner_radius_all(14)
	style.set_content_margin_all(14)
	_panel.add_theme_stylebox_override("panel", style)
	_panel.visible = false
	_panel.mouse_filter = Control.MOUSE_FILTER_STOP
	_panel.gui_input.connect(_on_panel_input)
	add_child(_panel)

	_speaker_label = Label.new()
	_speaker_label.position = Vector2(18, 10)
	_speaker_label.size = Vector2(476, 24)
	_speaker_label.add_theme_font_size_override("font_size", 17)
	_speaker_label.add_theme_color_override("font_color", Color(0.98, 0.80, 0.46))
	_panel.add_child(_speaker_label)

	_text_label = Label.new()
	_text_label.position = Vector2(18, 36)
	_text_label.size = Vector2(476, 46)
	_text_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_text_label.add_theme_font_size_override("font_size", 17)
	_text_label.add_theme_color_override("font_color", Color(0.99, 0.95, 0.88))
	_panel.add_child(_text_label)

	_hint_label = Label.new()
	_hint_label.position = Vector2(356, 78)
	_hint_label.size = Vector2(138, 20)
	_hint_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_hint_label.text = "Aksi / E  ▸"
	_hint_label.add_theme_font_size_override("font_size", 13)
	_hint_label.add_theme_color_override("font_color", Color(0.92, 0.82, 0.66, 0.85))
	_panel.add_child(_hint_label)


func start_dialog(dialog_id: String) -> bool:
	var entry = dialogs.get(dialog_id, {})
	if not (entry is Dictionary):
		return false
	var lines = entry.get("lines", [])
	if not (lines is Array) or lines.is_empty():
		return false
	return _start(dialog_id, lines)


func start_custom(dialog_id: String, lines: Array) -> bool:
	if lines.is_empty():
		return false
	return _start(dialog_id, lines)


func _start(dialog_id: String, lines: Array) -> bool:
	if active:
		return false
	current_id = dialog_id
	_lines = lines.duplicate()
	_index = 0
	active = true
	_panel.visible = true
	_advance_cooldown = 0.22
	# Panel meluncur naik halus, tidak muncul mendadak.
	_panel.position.y = 272.0
	_panel.modulate.a = 0.0
	var tween := create_tween().set_parallel(true)
	tween.tween_property(_panel, "position:y", 246.0, 0.28)\
		.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tween.tween_property(_panel, "modulate:a", 1.0, 0.22)
	_show_line()
	emit_signal("dialog_started", current_id)
	return true


func advance() -> void:
	if not active or _advance_cooldown > 0.0:
		return
	_advance_cooldown = 0.16
	var full_text := str((_lines[_index] as Dictionary).get("text", ""))
	if _revealed < float(full_text.length()):
		_revealed = float(full_text.length())
		_text_label.visible_characters = full_text.length()
		return
	_index += 1
	if _index >= _lines.size():
		var finished_id := current_id
		active = false
		current_id = ""
		_panel.visible = false
		emit_signal("dialog_finished", finished_id)
	else:
		_show_line()


func _show_line() -> void:
	var line: Dictionary = _lines[_index]
	_speaker_label.text = str(line.get("speaker", ""))
	_speaker_label.add_theme_color_override("font_color",
		SPEAKER_COLORS.get(_speaker_label.text, Color(0.98, 0.80, 0.46)))
	_text_label.text = str(line.get("text", ""))
	_revealed = 0.0
	_text_label.visible_characters = 0


func _process(delta: float) -> void:
	_advance_cooldown = maxf(_advance_cooldown - delta, 0.0)
	if not active:
		return
	var full_length := _text_label.text.length()
	if _revealed < float(full_length):
		_revealed = minf(_revealed + delta * 52.0, float(full_length))
		_text_label.visible_characters = int(_revealed)


func _on_panel_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed:
		advance()
	elif event is InputEventScreenTouch and event.pressed:
		advance()
