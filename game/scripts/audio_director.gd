extends Node
## Soundscape dinamis Agen 5 (game/assets/audio/, audio_modes.json v4):
## angin oasis/daun, burung jauh, api unggun, air sumur, pasar/warga,
## kain angin, napas Layl, oud/ney, langkah pasir/batu, lonceng, dan
## SFX momen (pedang, gerbang, percik, kurma, checkpoint, dialog).
## Volume & pan tiap lapisan lingkungan mengikuti jarak/posisi sumber
## dengan fade halus; dialog meredam latar ±6 dB; bunyi sejenis tidak
## menumpuk. Mode pemain: alam | alam_musik | musik.
## Bila file audio belum ada, lapisan itu diam-diam tidak berbunyi.

const AUDIO_DIR := "res://assets/audio/"
const SILENT_DB := -60.0

var mode: String = "alam_musik"
var ducked: bool = false

var _players: Dictionary = {}
var _targets: Dictionary = {}
var _proximity: Dictionary = {} # key -> 0 jauh .. 1 dekat sumber
var _pan: Dictionary = {}
var _pan_current: Dictionary = {}
var _panners: Dictionary = {}
var _step_index: int = 0
var _stone_step_index: int = 0
var _sfx_players: Array = []
var _sfx_keys: Array = [] # key yang sedang dimainkan tiap player pool
var _sfx_cooldowns: Dictionary = {}

# key -> [file, volume_db, bus, positional]
const LOOPS := {
	"angin": ["angin_oasis_loop.wav", -9.0, "alam", false],
	"angin_daun": ["angin_daun_loop.wav", -13.0, "alam", false],
	"burung": ["burung_jauh_loop.wav", -14.0, "alam", false],
	"air": ["air_sumur_loop.wav", -11.0, "alam", true],
	"api": ["api_unggun_loop.wav", -10.0, "alam", true],
	"pasar": ["pasar_warga_loop.wav", -13.0, "alam", true],
	"kain": ["kain_angin_loop.wav", -15.0, "alam", true],
	"napas": ["napas_layl_loop.wav", -16.0, "sfx", true],
	"oud": ["oud_petikan_loop.wav", -3.0, "musik", false],
	"ney": ["ney_lembut_loop.wav", -8.0, "musik", false],
}
const SFX := {
	"langkah_pasir_1": ["langkah_pasir_hamza_01.wav", -6.0],
	"langkah_pasir_2": ["langkah_pasir_hamza_02.wav", -6.0],
	"langkah_batu_1": ["langkah_batu_hamza_01.wav", -7.0],
	"langkah_batu_2": ["langkah_batu_hamza_02.wav", -7.0],
	"langkah_layl": ["langkah_pasir_layl_01.wav", -7.0],
	"lonceng": ["lonceng_layl.wav", -5.0],
	"pedang": ["ayunan_pedang.wav", -6.0],
	"penjaga": ["penjaga_pingsan.wav", -5.0],
	"percik": ["percik_air.wav", -6.0],
	"gerbang": ["gerbang_sumur.wav", -4.0],
	"kurma": ["momen_kurma.wav", -7.0],
	"checkpoint": ["checkpoint_lentera.wav", -7.0],
	"dialog": ["dialog_lanjut.wav", -12.0],
}
const SFX_COOLDOWN := {
	"langkah_pasir": 0.16, "langkah_batu": 0.16, "langkah_layl": 0.22,
	"percik": 0.35, "dialog": 0.12, "lonceng": 0.6,
}


func _ready() -> void:
	_ensure_buses()
	for key in LOOPS.keys():
		var spec: Array = LOOPS[key]
		var stream := _load_stream(str(spec[0]), true)
		if stream == null:
			continue
		var player := AudioStreamPlayer.new()
		player.name = "Loop_" + key
		player.stream = stream
		player.volume_db = SILENT_DB
		if bool(spec[3]):
			player.bus = _make_positional_bus(key, str(spec[2]))
		else:
			player.bus = str(spec[2])
		add_child(player)
		_players[key] = player
		_targets[key] = SILENT_DB
		_proximity[key] = 1.0
		_pan[key] = 0.0
		_pan_current[key] = 0.0
		player.play()
	for i in range(8):
		var sfx := AudioStreamPlayer.new()
		sfx.name = "Sfx_%d" % i
		sfx.bus = "sfx"
		add_child(sfx)
		_sfx_players.append(sfx)
		_sfx_keys.append("")
	_apply_targets()


func _exit_tree() -> void:
	for player in _players.values():
		player.stop()
		player.stream = null
	for player in _sfx_players:
		player.stop()
		player.stream = null
	for bus_name in _panners.keys():
		var index := AudioServer.get_bus_index("pos_" + str(bus_name))
		if index > 0:
			AudioServer.remove_bus(index)
	for bus_name in ["sfx", "musik", "alam"]:
		var index := AudioServer.get_bus_index(bus_name)
		if index > 0:
			AudioServer.remove_bus(index)


func set_mode(value: String) -> void:
	mode = value
	_apply_targets()


func set_ducked(value: bool) -> void:
	ducked = value
	_apply_targets()


## Kedekatan sumber lingkungan: 0 jauh (hening) .. 1 di sumbernya.
func set_proximity(key: String, value: float) -> void:
	_proximity[key] = clampf(value, 0.0, 1.0)
	_apply_targets()


func set_water_proximity(value: float) -> void:
	set_proximity("air", value)


## Pan stereo sumber: -1 kiri .. 1 kanan, berubah halus.
func set_pan(key: String, value: float) -> void:
	_pan[key] = clampf(value, -1.0, 1.0)


func proximity_of(key: String) -> float:
	return float(_proximity.get(key, 0.0))


func target_db_of(key: String) -> float:
	return float(_targets.get(key, SILENT_DB))


func active_loop_count() -> int:
	var count := 0
	for key in _targets.keys():
		if float(_targets[key]) > SILENT_DB + 1.0:
			count += 1
	return count


func play_footstep_hamza(surface: String = "pasir", intensity: float = 1.0) -> void:
	if surface == "batu":
		_stone_step_index = 1 - _stone_step_index
		_play_sfx("langkah_batu_%d" % (_stone_step_index + 1),
			"langkah_batu", intensity)
	else:
		_step_index = 1 - _step_index
		_play_sfx("langkah_pasir_%d" % (_step_index + 1),
			"langkah_pasir", intensity)


func play_footstep_layl(intensity: float = 1.0) -> void:
	_play_sfx("langkah_layl", "langkah_layl", intensity)


func play_bell() -> void:
	_play_sfx("lonceng", "lonceng")


func play_sword() -> void:
	_play_sfx("pedang", "pedang")


func play_guard_down() -> void:
	_play_sfx("penjaga", "penjaga")


func play_splash() -> void:
	_play_sfx("percik", "percik")


func play_gate() -> void:
	_play_sfx("gerbang", "gerbang", 1.0, true)


func play_dates_moment() -> void:
	_play_sfx("kurma", "kurma", 1.0, true)


func play_checkpoint() -> void:
	_play_sfx("checkpoint", "checkpoint", 1.0, true)


func play_dialog_blip() -> void:
	_play_sfx("dialog", "dialog")


func _layer_active(bus: String) -> bool:
	match mode:
		"alam":
			return bus in ["alam", "sfx"]
		"musik":
			# Napas Layl & SFX aksi tetap hidup; lingkungan alam mati.
			return bus in ["musik", "sfx"]
		_:
			return true


func _apply_targets() -> void:
	for key in _players.keys():
		var spec: Array = LOOPS[key]
		if not _layer_active(str(spec[2])):
			_targets[key] = SILENT_DB
			continue
		var volume := float(spec[1])
		if bool(spec[3]):
			# Lapisan posisional: dari hampir hening di kejauhan
			# ke volume penuh di sumbernya, kurva lembut.
			var prox := pow(float(_proximity.get(key, 1.0)), 0.75)
			volume = lerpf(volume - 24.0, volume, prox)
			if prox <= 0.01:
				volume = SILENT_DB
		if ducked:
			volume -= 6.0
			if key in ["pasar", "napas"]:
				volume -= 3.0 # gumaman/napas tidak menutupi dialog
		_targets[key] = volume


func _process(delta: float) -> void:
	# Fade eksponensial ±0,5-1 detik antar-area/mode/dialog: tidak ada
	# bunyi yang muncul atau hilang mendadak, tidak ada letup.
	var weight := 1.0 - exp(-delta * 3.2)
	for key in _players.keys():
		var player: AudioStreamPlayer = _players[key]
		var target := float(_targets.get(key, SILENT_DB))
		player.volume_db = lerpf(player.volume_db, target, weight)
		if _panners.has(key):
			_pan_current[key] = lerpf(float(_pan_current[key]),
				float(_pan.get(key, 0.0)), weight)
			(_panners[key] as AudioEffectPanner).pan = float(_pan_current[key])
	for key in _sfx_cooldowns.keys():
		_sfx_cooldowns[key] = maxf(float(_sfx_cooldowns[key]) - delta, 0.0)


func _play_sfx(key: String, group: String, intensity: float = 1.0,
		priority: bool = false) -> void:
	if float(_sfx_cooldowns.get(group, 0.0)) > 0.0:
		return # anti menumpuk bunyi sejenis
	var spec = SFX.get(key, [])
	if spec.is_empty():
		return
	var stream := _load_stream(str(spec[0]), false)
	if stream == null:
		return
	var chosen := -1
	for i in range(_sfx_players.size()):
		if not _sfx_players[i].playing:
			chosen = i
			break
		if _sfx_keys[i] == group:
			return # bunyi sejenis sedang berbunyi
	if chosen < 0:
		if not priority:
			return
		chosen = 0 # momen besar mengambil alih slot pertama
	var player: AudioStreamPlayer = _sfx_players[chosen]
	player.stream = stream
	player.volume_db = float(spec[1]) + linear_to_db(clampf(intensity, 0.15, 1.0)) \
		- (6.0 if ducked and group == "dialog" else 0.0)
	player.pitch_scale = randf_range(0.97, 1.03)
	player.play()
	_sfx_keys[chosen] = group
	_sfx_cooldowns[group] = float(SFX_COOLDOWN.get(group, 0.05))


func _make_positional_bus(key: String, send_to: String) -> String:
	var bus_name := "pos_" + key
	if AudioServer.get_bus_index(bus_name) < 0:
		AudioServer.add_bus()
		var index := AudioServer.bus_count - 1
		AudioServer.set_bus_name(index, bus_name)
		AudioServer.set_bus_send(index, send_to)
		var panner := AudioEffectPanner.new()
		AudioServer.add_bus_effect(index, panner)
		_panners[key] = panner
	return bus_name


func _load_stream(file_name: String, loop: bool) -> AudioStream:
	var path := AUDIO_DIR + file_name
	var stream: AudioStream = null
	if ResourceLoader.exists(path):
		stream = load(path) as AudioStream
	if stream == null:
		# Cadangan untuk file WAV Agen 5 yang belum ter-import editor.
		stream = _load_wav_manually(path)
	if stream == null:
		return null
	if loop and stream is AudioStreamWAV:
		var wav := (stream as AudioStreamWAV).duplicate() as AudioStreamWAV
		wav.loop_mode = AudioStreamWAV.LOOP_FORWARD
		wav.loop_begin = 0
		# Ujung loop tepat di sampel terakhir agar tidak patah/klik.
		var bytes_per_frame := (2 if wav.format == AudioStreamWAV.FORMAT_16_BITS else 1) \
			* (2 if wav.stereo else 1)
		wav.loop_end = wav.data.size() / maxi(bytes_per_frame, 1)
		return wav
	return stream


func _load_wav_manually(path: String) -> AudioStream:
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		return null
	var bytes := file.get_buffer(file.get_length())
	if bytes.size() < 44 or bytes.slice(0, 4).get_string_from_ascii() != "RIFF":
		return null
	var channels := 1
	var mix_rate := 22050
	var bits := 16
	var data_start := -1
	var data_size := 0
	var offset := 12
	while offset + 8 <= bytes.size():
		var chunk_id := bytes.slice(offset, offset + 4).get_string_from_ascii()
		var chunk_size := bytes.decode_u32(offset + 4)
		if chunk_id == "fmt ":
			channels = bytes.decode_u16(offset + 10)
			mix_rate = bytes.decode_u32(offset + 12)
			bits = bytes.decode_u16(offset + 22)
		elif chunk_id == "data":
			data_start = offset + 8
			data_size = mini(chunk_size, bytes.size() - data_start)
			break
		offset += 8 + chunk_size + (chunk_size % 2)
	if data_start < 0:
		return null
	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS if bits == 16 \
		else AudioStreamWAV.FORMAT_8_BITS
	wav.mix_rate = mix_rate
	wav.stereo = channels >= 2
	wav.data = bytes.slice(data_start, data_start + data_size)
	return wav


func _ensure_buses() -> void:
	for bus_name in ["alam", "musik", "sfx"]:
		if AudioServer.get_bus_index(bus_name) < 0:
			AudioServer.add_bus()
			var index := AudioServer.bus_count - 1
			AudioServer.set_bus_name(index, bus_name)
			AudioServer.set_bus_send(index, "Master")
