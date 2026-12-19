extends RefCounted
## Mendaftarkan aksi input keyboard saat runtime.
## Cara ini menghindari serialisasi InputEvent yang rapuh di project.godot
## dan membuat tombol keyboard mudah diaudit di satu tempat.

const ACTIONS := {
	"move_left": [KEY_A, KEY_LEFT],
	"move_right": [KEY_D, KEY_RIGHT],
	"climb_up": [KEY_W, KEY_UP],
	"climb_down": [KEY_S, KEY_DOWN],
	"jump": [KEY_SPACE, KEY_K],
	"interact": [KEY_E, KEY_ENTER],
	"sword": [KEY_X, KEY_J],
	"call_layl": [KEY_C, KEY_L],
	"settings": [KEY_P, KEY_ESCAPE],
}


static func ensure_actions() -> void:
	for action_name in ACTIONS.keys():
		if not InputMap.has_action(action_name):
			InputMap.add_action(action_name)
		if InputMap.action_get_events(action_name).is_empty():
			for keycode in ACTIONS[action_name]:
				var event := InputEventKey.new()
				event.physical_keycode = keycode
				InputMap.action_add_event(action_name, event)
