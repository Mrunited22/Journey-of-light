extends RefCounted
## Keadaan cerita dan pilihan pemain untuk vertical slice.
## Bendera minimum mengikuti docs/KONTRAK_JSON.md.

var flags: Dictionary = {}
var water: int = 0
var max_water: int = 3
var health: int = 3
var max_health: int = 3
var difficulty: String = "biasa" # tenang | biasa | berani
var sound_mode: String = "alam_musik" # alam | alam_musik | musik
var ambient_quality: String = "sedang" # rendah | sedang | tinggi
var checkpoint_position: Vector2 = Vector2.ZERO
var checkpoint_id: String = ""
var completed: bool = false
var lantern_oil: int = 0
var dates: int = 0


func has_flag(flag_name: String) -> bool:
	return bool(flags.get(flag_name, false))


func set_flag(flag_name: String, value: bool = true) -> void:
	flags[flag_name] = value


func apply_difficulty(value: String) -> void:
	difficulty = value
	match difficulty:
		"tenang":
			max_health = 4
		"berani":
			max_health = 3
		_:
			difficulty = "biasa"
			max_health = 3
	health = clampi(health, 1, max_health)


func guard_speed_scale() -> float:
	match difficulty:
		"tenang":
			return 0.85
		"berani":
			return 1.12
		_:
			return 1.0


func guard_detection_scale() -> float:
	match difficulty:
		"tenang":
			return 0.72
		"berani":
			return 1.25
		_:
			return 1.0


func difficulty_label() -> String:
	match difficulty:
		"tenang":
			return "Perjalanan Tenang"
		"berani":
			return "Perjalanan Berani"
		_:
			return "Perjalanan Biasa"


func ambient_quality_label() -> String:
	match ambient_quality:
		"rendah":
			return "Environment ringan (HP lemah)"
		"tinggi":
			return "Environment maksimal"
		_:
			return "Environment seimbang"


func sound_label() -> String:
	match sound_mode:
		"alam":
			return "Suara alam saja"
		"musik":
			return "Musik saja"
		_:
			return "Oud/ney + suara alam"


func to_dict() -> Dictionary:
	return {
		"flags": flags,
		"water": water,
		"health": health,
		"difficulty": difficulty,
		"sound_mode": sound_mode,
		"ambient_quality": ambient_quality,
		"checkpoint_id": checkpoint_id,
		"checkpoint": {"x": checkpoint_position.x, "y": checkpoint_position.y},
		"completed": completed,
		"lantern_oil": lantern_oil,
		"dates": dates,
	}


func from_dict(data: Dictionary) -> void:
	var saved_flags = data.get("flags", {})
	if saved_flags is Dictionary:
		flags = saved_flags.duplicate()
	water = clampi(int(data.get("water", 0)), 0, max_water)
	apply_difficulty(str(data.get("difficulty", "biasa")))
	health = clampi(int(data.get("health", max_health)), 1, max_health)
	sound_mode = str(data.get("sound_mode", "alam_musik"))
	if sound_mode not in ["alam", "alam_musik", "musik"]:
		sound_mode = "alam_musik"
	ambient_quality = str(data.get("ambient_quality", "sedang"))
	if ambient_quality not in ["rendah", "sedang", "tinggi"]:
		ambient_quality = "sedang"
	checkpoint_id = str(data.get("checkpoint_id", ""))
	var saved_checkpoint = data.get("checkpoint", {})
	if saved_checkpoint is Dictionary:
		checkpoint_position = Vector2(
			float(saved_checkpoint.get("x", 0.0)),
			float(saved_checkpoint.get("y", 0.0))
		)
	completed = bool(data.get("completed", false))
	lantern_oil = maxi(int(data.get("lantern_oil", 0)), 0)
	dates = maxi(int(data.get("dates", 0)), 0)
