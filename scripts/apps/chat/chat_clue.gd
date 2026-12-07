class_name ChatClue
extends RefCounted
## Aktivitas "Cari Kejanggalan" (Level 1) langsung di Chat: pemain mengetuk bagian pesan yang mencurigakan.
## Data: res://data/minigames/chat_clue_l1.json (potongan pesan "segments" + bagian tambahan "extras").
## Status disimpan di Smartphone.pending_activity["state"] supaya utuh saat Chat ditutup lalu dibuka lagi.


static func make_state() -> Dictionary:
	return {"found": {}, "tapped": {}, "wrong": 0, "done": false, "feedback": {}}


static func required(cfg: Dictionary) -> int:
	return int(cfg.get("required", 3))


## Cari potongan (segments atau extras) berdasarkan id.
static func segment(cfg: Dictionary, sid: String) -> Dictionary:
	for key in ["segments", "extras"]:
		for s in cfg.get(key, []):
			if String(s.get("id", "")) == sid:
				return s
	return {}


## True bila potongan ini adalah kejanggalan yang sudah ditemukan.
static func is_marked(cfg: Dictionary, state: Dictionary, sid: String) -> bool:
	var seg: Dictionary = segment(cfg, sid)
	var clue: String = String(seg.get("clue", ""))
	return clue != "" and state["found"].has(clue)


static func progress_text(cfg: Dictionary, state: Dictionary) -> String:
	return "Kejanggalan ditemukan: %d / %d" % [mini(state["found"].size(), required(cfg)), required(cfg)]


## Teks pesan dengan bagian yang bisa diketuk (BBCode [url]). Kejanggalan yang sudah ditemukan diberi warna hijau.
static func bbcode(cfg: Dictionary, state: Dictionary) -> String:
	var out: String = ""
	for s in cfg.get("segments", []):
		var sid: String = String(s["id"])
		var txt: String = String(s["text"])
		if is_marked(cfg, state, sid):
			txt = "[bgcolor=#BDEFD0]%s[/bgcolor]" % txt
		out += "[url=%s]%s[/url]" % [sid, txt]
	return out


static func _set_feedback(state: Dictionary, text: String, good: bool) -> void:
	state["feedback"] = {"text": text, "good": good}


## Pemain mengetuk satu potongan. Mengembalikan true bila menemukan kejanggalan BARU.
static func tap(cfg: Dictionary, state: Dictionary, sid: String, phone: Smartphone) -> bool:
	if bool(state["done"]):
		return false
	var seg: Dictionary = segment(cfg, sid)
	if seg.is_empty():
		return false
	var clue: String = String(seg.get("clue", ""))
	if clue == "":
		state["wrong"] = int(state["wrong"]) + 1
		var msg: String = String(seg.get("why", "Bagian ini bukan kejanggalan."))
		if int(state["wrong"]) >= 2:
			msg += " Petunjuk: " + String(cfg.get("hint", ""))
		_set_feedback(state, msg, false)
		return false
	var info: Dictionary = cfg.get("clues", {}).get(clue, {})
	if state["found"].has(clue):
		_set_feedback(state, "Kejanggalan ini sudah kamu temukan. Cari yang lain.", true)
		return false
	state["found"][clue] = true
	_set_feedback(state, String(info.get("why", "Tepat! Ini kejanggalan.")), true)
	GameManager.add_note(1, String(info.get("note", "Kejanggalan ditemukan di pesan Caca.")), "Chat")
	DigitalFootprintManager.record(1, "Menemukan kejanggalan", String(info.get("label", "")), 0)
	phone.add_evidence("clue_" + clue, String(info.get("label", "Kejanggalan pesan")))
	if state["found"].size() >= required(cfg):
		state["done"] = true
		_set_feedback(state, "Hebat! Tiga kejanggalan sudah ketemu. Kabar ini belum bisa dipercaya.", true)
	return true


static func result(state: Dictionary) -> Dictionary:
	return {"score": clampi(100 - 10 * int(state["wrong"]), 40, 100), "found": state["found"].size(), "wrong": int(state["wrong"])}
