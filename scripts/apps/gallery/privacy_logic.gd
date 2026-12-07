class_name PrivacyLogic
extends RefCounted
## Aturan aktivitas Privacy Editor di Gallery (Level 3), tiga fase di satu foto:
##   "inspect" (ketuk bagian foto yang memuat info pribadi) -> "edit" (seret alat penyamar) -> "compare" (sebelum/sesudah).
## Data foto: dictionary Gallery dengan "regions" (lihat data/minigames/privacy_editor_l3.json).
## Status disimpan di Smartphone.pending_activity["state"].


static func make_state() -> Dictionary:
	return {"phase": "inspect", "found": {}, "applied": {}, "protected": {}, "tool": "", "mistakes": 0, "after": true, "feedback": {}}


static func region(photo: Dictionary, rid: String) -> Dictionary:
	for r in photo.get("regions", []):
		if String(r["id"]) == rid:
			return r
	return {}


static func sensitive_total(photo: Dictionary) -> int:
	var n: int = 0
	for r in photo.get("regions", []):
		if bool(r.get("sensitive", false)):
			n += 1
	return n


static func _fb(st: Dictionary, text: String, good: bool) -> void:
	st["feedback"] = {"text": text, "good": good}


## Fase inspect: ketuk satu bagian foto. Mengembalikan true bila menemukan informasi pribadi BARU.
static func inspect_tap(photo: Dictionary, st: Dictionary, rid: String, done_text: String = "Semua informasi pribadi sudah ketemu!") -> bool:
	var r: Dictionary = region(photo, rid)
	if r.is_empty():
		return false
	if not bool(r.get("sensitive", false)):
		st["mistakes"] = int(st["mistakes"]) + 1
		_fb(st, String(r.get("not_needed", "Bagian ini bukan informasi pribadi.")), false)
		return false
	if st["found"].has(rid):
		_fb(st, String(r.get("explain", "")), true)
		return false
	st["found"][rid] = true
	_fb(st, String(r.get("explain", "Ini informasi pribadi yang perlu dilindungi.")), true)
	if st["found"].size() >= sensitive_total(photo):
		_fb(st, String(r.get("explain", "")) + " " + done_text, true)
	return true


## Fase edit: jatuhkan alat ke satu bagian foto. Mengembalikan true bila bagian itu kini terlindungi.
static func apply_tool(photo: Dictionary, st: Dictionary, rid: String, tool: String) -> bool:
	var r: Dictionary = region(photo, rid)
	if r.is_empty():
		return false
	if tool == "":
		_fb(st, "Pilih atau seret alat dulu: Blur, Pixelate, Sensor, atau Hapus info.", false)
		return false
	if not bool(r.get("sensitive", false)):
		st["mistakes"] = int(st["mistakes"]) + 1
		_fb(st, String(r.get("not_needed", "Bagian ini tidak perlu disamarkan.")), false)
		return false
	st["applied"][rid] = tool
	var ok_tools: Array = r.get("ok", ["sensor"])
	if ok_tools.has(tool):
		st["protected"][rid] = tool
		DigitalFootprintManager.record(3, "Menyamarkan foto", "Menyamarkan %s sebelum foto dibagikan." % String(r.get("label", "bagian foto")), 0)
		_fb(st, String(r.get("good", "Informasi pribadi tersamarkan.")), true)
		return true
	st["protected"].erase(rid)
	st["mistakes"] = int(st["mistakes"]) + 1
	_fb(st, String(r.get("weak", "Cara ini belum cukup aman.")), false)
	return false


static func reset(st: Dictionary) -> void:
	st["protected"] = {}
	st["applied"] = {}
	_fb(st, "Semua efek dihapus. Coba lagi dengan alat yang lebih tepat.", true)


static func all_found(photo: Dictionary, st: Dictionary) -> bool:
	return st["found"].size() >= sensitive_total(photo)


static func all_protected(photo: Dictionary, st: Dictionary) -> bool:
	return st["protected"].size() >= sensitive_total(photo)


static func result(photo: Dictionary, st: Dictionary) -> Dictionary:
	return {"score": clampi(100 - 10 * int(st["mistakes"]), 40, 100), "mistakes": int(st["mistakes"]), "protected": st["protected"].size()}
