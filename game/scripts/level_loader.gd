extends RefCounted
## Pembaca JSON kontrak v1 (docs/KONTRAK_JSON.md).
##
## Level Agen 2 dibaca dari game/data/levels/mission_1_layout.json.
## Bila file itu belum ada / belum valid, gameplay memakai layout bawaan
## di bawah ini supaya vertical slice tetap bisa dimainkan dan diuji.
## Dialog dibaca dari game/data/dialog/mission_1_dialog.json.

const LEVEL_PATH := "res://data/levels/mission_1_layout.json"
const DIALOG_PATH := "res://data/dialog/mission_1_dialog.json"


static func load_level() -> Dictionary:
	var data := _read_json(LEVEL_PATH)
	if _is_valid_level(data):
		data["_source"] = "file"
		return data
	var fallback := fallback_level()
	fallback["_source"] = "fallback"
	return fallback


static func load_dialogs() -> Dictionary:
	var data := _read_json(DIALOG_PATH)
	if int(data.get("version", 0)) == 1 and data.get("dialogs", {}) is Dictionary:
		return data["dialogs"]
	return {}


static func _read_json(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		return {}
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		return {}
	var parsed = JSON.parse_string(file.get_as_text())
	file.close()
	if parsed is Dictionary:
		return parsed
	return {}


static func _is_valid_level(data: Dictionary) -> bool:
	if int(data.get("version", 0)) != 1:
		return false
	if not (data.get("spawn", {}) is Dictionary):
		return false
	if not (data.get("platforms", []) is Array):
		return false
	if (data.get("platforms", []) as Array).is_empty():
		return false
	return true


## Layout bawaan Agen 3. Koordinat mengikuti kontrak: piksel dunia,
## asal kiri-atas, y membesar ke bawah, permukaan tanah utama y=320.
## Posisi entitas adalah titik kaki/berdiri; pembaca menempelkannya ke
## permukaan platform terdekat di bawahnya bila Agen 2 memberi y di atas
## tanah (contoh kontrak memakai y=288 untuk tanah y=320).
static func fallback_level() -> Dictionary:
	return {
		"version": 1,
		"mission_id": "mission_1",
		"title": "Oasis Journey",
		"width_px": 3200,
		"spawn": {"x": 80, "y": 320},
		"camel_spawn": {"x": 160, "y": 320},
		"platforms": [
			# Tanah utama dengan celah jembatan rusak kecil untuk belajar lompat.
			{"x": -64, "y": 320, "w": 684, "h": 48, "kind": "ground"},
			{"x": 620, "y": 320, "w": 36, "h": 14, "kind": "broken_bridge"},
			{"x": 700, "y": 320, "w": 2564, "h": 48, "kind": "ground"},
			{"x": 600, "y": 372, "w": 140, "h": 24, "kind": "ground"},
			# Pijakan belajar lompat + kurma opsional.
			{"x": 400, "y": 272, "w": 128, "h": 16, "kind": "roof"},
			{"x": 560, "y": 224, "w": 128, "h": 16, "kind": "roof"},
			# Jalur atap menyusup melewati penjaga pertama.
			{"x": 1120, "y": 224, "w": 560, "h": 24, "kind": "roof"},
			# Pijakan kecil sebelum gerbang sumur.
			{"x": 2080, "y": 272, "w": 112, "h": 16, "kind": "aqueduct"},
		],
		"climbables": [
			{"x": 1076, "y": 224, "w": 32, "h": 96, "kind": "ladder"},
			{"x": 516, "y": 224, "w": 32, "h": 96, "kind": "ladder"},
		],
		"entities": [
			{"id": "tetua_aka", "kind": "npc", "role": "tetua_aka", "x": 230, "y": 320},
			{"id": "water_1", "kind": "water_source", "x": 430, "y": 320, "amount": 1},
			{"id": "kurma_1", "kind": "supplies", "x": 624, "y": 224, "amount": 1},
			{"id": "anak_kecil", "kind": "npc", "role": "thirsty_child", "x": 790, "y": 320},
			{"id": "camel_wait", "kind": "camel_rest", "x": 1000, "y": 320},
			{"id": "checkpoint_1", "kind": "checkpoint", "x": 1040, "y": 320},
			{
				"id": "guard_1", "kind": "guard", "x": 1450, "y": 320,
				"patrol": {"x_min": 1310, "x_max": 1590},
				"facing": -1, "reaction": "flee",
			},
			{
				"id": "guard_2", "kind": "guard", "x": 1800, "y": 320,
				"patrol": {"x_min": 1700, "x_max": 1900},
				"facing": 1, "reaction": "faint",
			},
			{"id": "captive_1", "kind": "captive", "x": 2010, "y": 320},
			{"id": "checkpoint_2", "kind": "checkpoint", "x": 2110, "y": 320},
			{"id": "well_gate", "kind": "gate", "x": 2280, "y": 256, "locked": true},
			{"id": "well_water", "kind": "water_source", "x": 2420, "y": 320, "amount": 3},
			{"id": "warga_1", "kind": "npc", "role": "villager", "x": 2540, "y": 320},
			{"id": "kurma_2", "kind": "supplies", "x": 2680, "y": 320, "amount": 1},
		],
		"triggers": [
			{"id": "intro_oasis", "x": 150, "w": 120, "dialog_id": "m1_intro", "once": true},
		],
		"goal": {"x": 3030, "kind": "exit", "requires": ["captive_freed", "well_open"]},
	}
