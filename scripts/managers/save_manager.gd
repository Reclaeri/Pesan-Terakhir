extends Node
## Save JSON berversi: divalidasi, dibackup sebelum ditulis, dan aman terhadap file rusak.

const SAVE_VERSION := 2
const SAVE_PATH := "user://pesan_terakhir_save.json"
const BACKUP_PATH := "user://pesan_terakhir_save.backup.json"


func _read(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		return {}
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		return {}
	var text := file.get_as_text()
	file.close()
	var json := JSON.new()
	if json.parse(text) != OK or typeof(json.data) != TYPE_DICTIONARY:
		push_warning("Save tidak dapat dibaca: %s" % path)
		return {}
	return json.data as Dictionary


func _backup_existing() -> void:
	if not FileAccess.file_exists(SAVE_PATH):
		return
	var source := FileAccess.open(SAVE_PATH, FileAccess.READ)
	var target := FileAccess.open(BACKUP_PATH, FileAccess.WRITE)
	if source and target:
		target.store_string(source.get_as_text())
	if source:
		source.close()
	if target:
		target.close()


func _valid_progress(data: Dictionary) -> bool:
	return data.has("levels") and typeof(data.get("levels")) == TYPE_DICTIONARY


func _dict_value(data: Dictionary, key: String) -> Dictionary:
	var value = data.get(key, {})
	return value as Dictionary if typeof(value) == TYPE_DICTIONARY else {}


func has_save() -> bool:
	return _valid_progress(_read(SAVE_PATH))


func _snapshot() -> Dictionary:
	return {
		"version": SAVE_VERSION,
		"levels": LevelManager.to_dict(), "score": ScoreManager.to_dict(),
		"badges": AchievementManager.to_dict(), "game": GameManager.to_dict(),
		"relationships": RelationshipManager.to_dict(),
		"settings": {"music": AudioManager.music_volume, "sfx": AudioManager.sfx_volume, "muted": AudioManager.muted},
	}


func _write(data: Dictionary, keep_backup: bool = true) -> bool:
	if keep_backup:
		_backup_existing()
	var file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file == null:
		push_warning("Gagal menyimpan progres.")
		return false
	file.store_string(JSON.stringify(data, "\t"))
	file.close()
	return true


func save_game() -> bool:
	return _write(_snapshot())


func _migrate(data: Dictionary) -> Dictionary:
	var version := int(data.get("version", 1))
	if version > SAVE_VERSION:
		push_warning("Versi save lebih baru; progres tidak diubah.")
		return {}
	if version < 2:
		data["version"] = SAVE_VERSION
	if typeof(data.get("settings")) != TYPE_DICTIONARY:
		data["settings"] = {}
	return data


func load_game() -> bool:
	var data := _migrate(_read(SAVE_PATH))
	if not _valid_progress(data):
		return false
	LevelManager.from_dict(_dict_value(data, "levels"))
	ScoreManager.from_dict(_dict_value(data, "score"))
	AchievementManager.from_dict(_dict_value(data, "badges"))
	GameManager.from_dict(_dict_value(data, "game"))
	RelationshipManager.from_dict(_dict_value(data, "relationships"))
	var settings := _dict_value(data, "settings")
	AudioManager.set_music_volume(float(settings.get("music", 0.7)))
	AudioManager.set_sfx_volume(float(settings.get("sfx", 0.8)))
	AudioManager.set_muted(bool(settings.get("muted", false)), false)
	return true


func load_settings() -> void:
	var data := _migrate(_read(SAVE_PATH))
	if data.is_empty():
		return
	var settings := _dict_value(data, "settings")
	AudioManager.set_music_volume(float(settings.get("music", 0.7)))
	AudioManager.set_sfx_volume(float(settings.get("sfx", 0.8)))
	AudioManager.set_muted(bool(settings.get("muted", false)), false)


func reset_progress() -> void:
	_backup_existing()
	LevelManager.reset()
	ScoreManager.reset()
	AchievementManager.reset()
	GameManager.reset_state()
	RelationshipManager.reset()
	_write({"version": SAVE_VERSION, "settings": {"music": AudioManager.music_volume, "sfx": AudioManager.sfx_volume, "muted": AudioManager.muted}}, false)


func save_settings_only() -> void:
	var data := _read(SAVE_PATH)
	if data.is_empty() and FileAccess.file_exists(SAVE_PATH):
		_backup_existing()
	data["version"] = SAVE_VERSION
	data["settings"] = {"music": AudioManager.music_volume, "sfx": AudioManager.sfx_volume, "muted": AudioManager.muted}
	_write(data, false)
