class_name ChatRescue
extends RefCounted
## Aturan Group Rescue (Level 2) yang dijalankan di dalam aplikasi Chat.
## Aturannya sama dengan scripts/minigames/group_rescue.gd (scene lama dipertahankan, tetapi tidak dipakai Level 2 lagi).
## Data: res://data/minigames/group_rescue.json (id pesan m1..m6 + jenis pesan: ok, bully, support, hurt).
## Status disimpan di Smartphone.pending_activity["state"] supaya utuh saat Chat ditutup lalu dibuka lagi.


static func make_state() -> Dictionary:
	return {"saved": {}, "reported": {}, "mistakes": 0, "done": false, "feedback": {}}


static func kind_of(cfg: Dictionary, rid: String) -> String:
	for m in cfg.get("messages", []):
		if String(m.get("id", "")) == rid:
			return String(m.get("kind", "ok"))
	return ""


## Jenis pesan yang menjadi sasaran aktivitas (default "bully" untuk Level 2; Level 4 memakai "key").
static func target_kind(cfg: Dictionary) -> String:
	return String(cfg.get("target_kind", "bully"))


static func _count(cfg: Dictionary, bucket: Dictionary) -> int:
	var n: int = 0
	for rid in bucket:
		if kind_of(cfg, String(rid)) == target_kind(cfg):
			n += 1
	return n


static func need_save(cfg: Dictionary) -> int:
	return int(cfg.get("need_save", 2))


static func need_report(cfg: Dictionary) -> int:
	return int(cfg.get("need_report", 2))


static func saved_count(cfg: Dictionary, state: Dictionary) -> int:
	return _count(cfg, state["saved"])


static func reported_count(cfg: Dictionary, state: Dictionary) -> int:
	return _count(cfg, state["reported"])


static func progress_text(cfg: Dictionary, state: Dictionary) -> String:
	return "Bukti tersimpan: %d / %d    Pesan dilaporkan: %d / %d" % [
		mini(saved_count(cfg, state), need_save(cfg)), need_save(cfg),
		mini(reported_count(cfg, state), need_report(cfg)), need_report(cfg)]


static func _wrong_text(cfg: Dictionary, kind: String) -> String:
	return String(cfg.get("why_" + kind, cfg.get("why_default", "Pesan ini bukan perundungan.")))


static func _set_feedback(state: Dictionary, text: String, good: bool) -> void:
	state["feedback"] = {"text": text, "good": good}


## Simpan bukti. msg: pesan di Chat (untuk nama pengirim dan isi). Mengembalikan true jika ada perubahan.
static func save_evidence(cfg: Dictionary, state: Dictionary, rid: String, msg: Dictionary) -> bool:
	if bool(state["done"]):
		return false
	if state["saved"].has(rid):
		_set_feedback(state, "Bukti pesan ini sudah tersimpan.", true)
		return false
	var kind: String = kind_of(cfg, rid)
	if kind == "ok" or kind == "support":
		state["mistakes"] = int(state["mistakes"]) + 1
		_set_feedback(state, _wrong_text(cfg, kind), false)
		return false
	state["saved"][rid] = true
	var who: String = DialogueManager.name_of(String(msg.get("from", "")))
	GameManager.add_note(2, "Bukti: %s menulis \"%s\"" % [who, String(msg.get("text", ""))], "Group Chat Rescue")
	DigitalFootprintManager.record(2, "Menyimpan bukti", "Menyimpan pesan %s sebagai bukti." % who, 0)
	if kind == "hurt":
		_set_feedback(state, _wrong_text(cfg, "hurt"), true)
	else:
		_set_feedback(state, "Bukti tersimpan. Pesan ini menyakiti Bima.", true)
	_check_done(cfg, state)
	return true


## Laporkan pesan. Hanya pesan perundungan (bully) yang benar untuk dilaporkan.
static func report_message(cfg: Dictionary, state: Dictionary, rid: String, msg: Dictionary) -> bool:
	if bool(state["done"]):
		return false
	if state["reported"].has(rid):
		_set_feedback(state, "Pesan ini sudah dilaporkan.", true)
		return false
	var kind: String = kind_of(cfg, rid)
	if kind != "bully":
		state["mistakes"] = int(state["mistakes"]) + 1
		_set_feedback(state, _wrong_text(cfg, kind), false)
		return false
	state["reported"][rid] = true
	DigitalFootprintManager.record(2, "Melaporkan pesan", "Melaporkan pesan perundungan dari %s." % DialogueManager.name_of(String(msg.get("from", ""))), 0)
	_set_feedback(state, "Laporan terkirim. Melaporkan pesan yang menyakiti membantu menjaga grup tetap aman.", true)
	_check_done(cfg, state)
	return true


## Mode "recognize" (awal Level 2): pemain hanya menandai pesan yang merundung dan membaca dampaknya.
static func is_recognize(cfg: Dictionary) -> bool:
	return String(cfg.get("mode", "")) == "recognize"


static func recognize_progress(cfg: Dictionary, state: Dictionary) -> String:
	var need: int = int(cfg.get("need", 2))
	return "%s: %d / %d" % [String(cfg.get("progress_label", "Pesan perundungan ditemukan")), mini(_count(cfg, state["saved"]), need), need]


static func _impact_of(cfg: Dictionary, rid: String) -> String:
	for m in cfg.get("messages", []):
		if String(m.get("id", "")) == rid:
			return String(m.get("impact", ""))
	return ""


## Tandai satu pesan. Level 2: pesan perundungan. Level 4: pesan kunci yang menyinggung/menjelaskan perasaan.
## Teks, tingkat level, dan jenis sasaran bisa diatur lewat cfg (level, record_title, record_text, done_text, target_kind).
## Mengembalikan true bila benar dan baru.
static func recognize(cfg: Dictionary, state: Dictionary, rid: String, msg: Dictionary) -> bool:
	if bool(state["done"]):
		return false
	if state["saved"].has(rid):
		_set_feedback(state, "Pesan ini sudah kamu tandai.", true)
		return false
	var kind: String = kind_of(cfg, rid)
	if kind != target_kind(cfg):
		state["mistakes"] = int(state["mistakes"]) + 1
		_set_feedback(state, _wrong_text(cfg, kind), false)
		return false
	state["saved"][rid] = true
	var impact: String = _impact_of(cfg, rid)
	var who: String = DialogueManager.name_of(String(msg.get("from", "")))
	var rec_text: String = String(cfg.get("record_text", "Menandai pesan %s sebagai perundungan."))
	DigitalFootprintManager.record(int(cfg.get("level", 2)), String(cfg.get("record_title", "Mengenali perundungan")), rec_text % who if rec_text.contains("%s") else rec_text, 0)
	_set_feedback(state, ("Tepat! " + impact).strip_edges(), true)
	if _count(cfg, state["saved"]) >= int(cfg.get("need", 2)):
		state["done"] = true
		_set_feedback(state, ("Tepat! " + impact + " " + String(cfg.get("done_text", "Semua pesan perundungan sudah kamu temukan."))).strip_edges(), true)
	return true


static func _check_done(cfg: Dictionary, state: Dictionary) -> void:
	if saved_count(cfg, state) >= need_save(cfg) and reported_count(cfg, state) >= need_report(cfg):
		state["done"] = true
		_set_feedback(state, "Bukti sudah aman dan laporan terkirim. Sekarang waktunya mendukung Bima.", true)


## Hasil untuk Level 2 (bentuknya sama dengan hasil minigame lama).
static func result(state: Dictionary) -> Dictionary:
	return {"score": clampi(100 - 10 * int(state["mistakes"]), 40, 100), "mistakes": int(state["mistakes"]),
		"saved": state["saved"].size(), "reported": state["reported"].size()}
