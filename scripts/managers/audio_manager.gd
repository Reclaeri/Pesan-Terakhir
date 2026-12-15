extends Node
## Audio terpusat dengan fallback aman bila aset belum terimpor atau tidak tersedia.

const NOTES := {
	"hover": [[1250.0, 0.025]],
	"transition": [[420.0, 0.07], [560.0, 0.09]],
}
const FILES := {
	"click": "tombol_diklik", "correct": "jawaban_benar", "wrong": "jawaban_salah",
	"level_complete": "level_selesai", "app_open": "membuka_aplikasi",
	"reward": "mendapatkan_reward", "sent": "mengirim_pesan", "notif": "notifikasi_pesan",
}

signal mute_changed(muted: bool)

var music_volume: float = 0.7
var sfx_volume: float = 0.8
## Status mute terpisah dari slider: mengubahnya tidak menyentuh music_volume/sfx_volume.
var muted: bool = false
var _music: AudioStreamPlayer
var _sfx: Array[AudioStreamPlayer] = []
var _cache: Dictionary = {}
var _current_music: String = ""
var _music_tween: Tween
var _voice: AudioStreamPlayer
var _voice_queue: Array = []
var _voice_once: Dictionary = {}
var _last_feedback_voice: String = ""


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_ensure_buses()
	_music = AudioStreamPlayer.new()
	_music.bus = "Music"
	add_child(_music)
	for _i in 6:
		var player := AudioStreamPlayer.new()
		player.bus = "SFX"
		add_child(player)
		_sfx.append(player)
	_apply_music_volume()
	_apply_mute()


func _ensure_buses() -> void:
	if AudioServer.get_bus_index("Music") < 0:
		AudioServer.add_bus()
		AudioServer.set_bus_name(AudioServer.bus_count - 1, "Music")
	if AudioServer.get_bus_index("SFX") < 0:
		AudioServer.add_bus()
		AudioServer.set_bus_name(AudioServer.bus_count - 1, "SFX")


func set_music_volume(value: float) -> void:
	music_volume = clampf(value, 0.0, 1.0)
	_apply_music_volume()


func set_sfx_volume(value: float) -> void:
	sfx_volume = clampf(value, 0.0, 1.0)
	if sfx_volume <= 0.001:
		for player in _sfx:
			player.stop()


## Mute global untuk musik dan SFX. Nilai slider tidak berubah; saat mute dimatikan
## volume kembali ke pengaturan sebelumnya.
func set_muted(value: bool, persist: bool = true) -> void:
	if muted == value:
		return
	muted = value
	_apply_mute()
	mute_changed.emit(muted)
	if persist:
		SaveManager.save_settings_only()


func toggle_muted() -> void:
	set_muted(not muted)


func _apply_mute() -> void:
	for bus_name in ["Music", "SFX"]:
		var idx := AudioServer.get_bus_index(bus_name)
		if idx >= 0:
			AudioServer.set_bus_mute(idx, muted)


func _music_db() -> float:
	return -80.0 if music_volume <= 0.001 else linear_to_db(music_volume) - 6.0


func _apply_music_volume() -> void:
	if _music == null:
		return
	if _music_tween and _music_tween.is_valid():
		_music_tween.kill()
	if music_volume <= 0.001:
		_music.stop()
		return
	if _music.stream != null and not _music.playing:
		_music.play()
	_music.volume_db = _music_db()


func _find(kind: String, id: String) -> AudioStream:
	var filename := String(FILES.get(id, id))
	for ext in ["ogg", "mp3", "wav"]:
		var path := "res://assets/audio/%s/%s.%s" % [kind, filename, ext]
		if ResourceLoader.exists(path):
			var stream := load(path)
			if stream is AudioStream:
				return stream
	return null


func play_music(id: String) -> void:
	if id == _current_music and _music != null and _music.playing:
		return
	var stream := _find("music", id)
	if stream == null:
		# Jangan mengubah id aktif atau menghentikan BGM lama saat aset gagal dimuat.
		push_warning("BGM tidak ditemukan: %s" % id)
		return
	if stream is AudioStreamMP3:
		(stream as AudioStreamMP3).loop = true
	_current_music = id
	if _music_tween and _music_tween.is_valid():
		_music_tween.kill()
	_music.stop()
	_music.stream = stream
	if music_volume <= 0.001:
		return
	_music.volume_db = -80.0
	_music.play()
	_music_tween = create_tween()
	_music_tween.tween_property(_music, "volume_db", _music_db(), 0.35)


func stop_music() -> void:
	_current_music = ""
	if _music_tween and _music_tween.is_valid():
		_music_tween.kill()
	if _music:
		_music.stop()


func play_sfx(id: String) -> void:
	if muted or sfx_volume <= 0.001:
		return
	var stream: AudioStream = _cache.get(id, null)
	if stream == null:
		stream = _find("sfx", id)
		if stream == null and NOTES.has(id):
			stream = _tone(NOTES[id])
		if stream != null:
			_cache[id] = stream
	if stream == null:
		push_warning("SFX tidak ditemukan: %s" % id)
		return
	for player in _sfx:
		if not player.playing:
			player.stream = stream
			player.volume_db = linear_to_db(sfx_volume) - (10.0 if id == "hover" else 4.0)
			player.play()
			return


## Voice-over: res://assets/audio/voice/<id>.(ogg|mp3|wav). Bila file belum ada, diam (tanpa error);
## subtitle tetap menjadi sumber informasi. Mengikuti mute dan volume SFX.
func play_voice(id: String) -> void:
	if id == "":
		return
	if muted or sfx_volume <= 0.001:
		print("[Voice] ", id, " tidak diputar: mute=", muted, ", volume SFX=", sfx_volume)
		return
	var stream: AudioStream = _find("voice", id)
	if stream == null:
		push_warning("[Voice] File tidak ditemukan/belum diimpor: res://assets/audio/voice/%s.ogg (cek folder dan tunggu impor Godot selesai)" % id)
		return
	print("[Voice] memutar ", id)
	if _voice == null:
		_voice = AudioStreamPlayer.new()
		_voice.bus = "SFX"
		add_child(_voice)
	_voice.stop()
	_voice.stream = stream
	_voice.volume_db = linear_to_db(sfx_volume)
	_voice.play()


func stop_voice() -> void:
	_voice_queue.clear()
	if _voice != null:
		_voice.stop()


## Putar beberapa voice-over berurutan (tidak saling memotong).
func queue_voice(ids: Array) -> void:
	_voice_queue = ids.duplicate()
	_next_voice()


func _next_voice() -> void:
	if _voice_queue.is_empty():
		return
	var id: String = String(_voice_queue.pop_front())
	play_voice(id)
	if _voice != null and _voice.playing:
		if not _voice.finished.is_connected(_next_voice):
			_voice.finished.connect(_next_voice, CONNECT_ONE_SHOT)
	else:
		_next_voice()


## Voice-over yang hanya sekali per sesi permainan (mis. sapaan pembuka).
func play_voice_once(id: String) -> void:
	if _voice_once.has(id):
		return
	_voice_once[id] = true
	play_voice(id)


## Suara feedback: pilih acak dan tidak mengulang yang sama berturut-turut.
func play_feedback_voice(good: bool) -> void:
	var pool: Array = ["vo_09", "vo_16", "vo_17"] if good else ["vo_10", "vo_18"]
	var pick: String = String(pool[randi() % pool.size()])
	if pick == _last_feedback_voice:
		pick = String(pool[(pool.find(pick) + 1) % pool.size()])
	_last_feedback_voice = pick
	_voice_queue.clear()
	play_voice(pick)


func _tone(notes: Array) -> AudioStreamWAV:
	var rate := 22050
	var total := 0
	for note in notes:
		total += int(rate * float(note[1]))
	var data := PackedByteArray()
	data.resize(total * 2)
	var index := 0
	for note in notes:
		var freq: float = float(note[0])
		var count: int = int(rate * float(note[1]))
		for sample in count:
			var env: float = minf(1.0, float(sample) / 150.0) * (1.0 - float(sample) / float(count))
			data.encode_s16(index * 2, int(sin(TAU * freq * float(sample) / float(rate)) * 0.4 * env * 32767.0))
			index += 1
	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = rate
	wav.stereo = false
	wav.data = data
	return wav
