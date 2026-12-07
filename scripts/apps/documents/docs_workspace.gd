class_name DocsWorkspace
extends RefCounted
## Aturan Collaborative Workspace (Level 5) yang dijalankan di dalam aplikasi Dokumen.
## Tiga fase: 0 = Anggota (undang + akses), 1 = Tugas (seret tugas ke anggota), 2 = Hasil (status kerja).
## Data: res://data/minigames/workspace.json. Status disimpan di Smartphone.pending_activity["state"];
## hasil akhir ditulis ke GameManager.doc_state (ikut tersimpan oleh SaveManager).

const ACCESS_NAMES := ["Tanpa akses", "Lihat", "Editor"]
const PROGRESS_NAMES := ["Belum dimulai", "Sedang dikerjakan", "Selesai"]


static func make_state(cfg: Dictionary) -> Dictionary:
	var st: Dictionary = {
		"members": [], "skills": {}, "roles": {}, "names": {}, "lines": {}, "access": {}, "assign": {},
		"wrong": {}, "tried": {}, "mistakes": 0, "done": false, "feedback": {}, "status": "",
		"phase": 0, "max_phase": 0, "selected": "", "selected_kind": "",
	}
	for m in cfg.get("members", []):
		_add_member(st, m, 2)
	return st


static func _add_member(st: Dictionary, m: Dictionary, access: int) -> void:
	var id: String = String(m["id"])
	st["members"].append(id)
	st["skills"][id] = String(m.get("skill", ""))
	st["roles"][id] = String(m.get("role", "Anggota"))
	st["names"][id] = String(m.get("name", DialogueManager.name_of(id)))
	st["lines"][id] = {"ok": String(m.get("ok_line", "")), "bad": String(m.get("bad_line", ""))}
	st["access"][id] = access


static func name_of(st: Dictionary, id: String) -> String:
	return String(st["names"].get(id, DialogueManager.name_of(id)))


## speaker + quote = reaksi karakter yang tampil di panel umpan balik.
static func _fb(st: Dictionary, text: String, good: bool, speaker: String = "", quote: String = "") -> void:
	st["feedback"] = {"text": text, "good": good, "speaker": speaker, "quote": quote}


static func load_of(st: Dictionary, id: String) -> int:
	var n: int = 0
	for tid in st["assign"]:
		if String(st["assign"][tid]) == id:
			n += 1
	return n


static func task_of(st: Dictionary, id: String) -> Array:
	var out: Array = []
	for tid in st["assign"]:
		if String(st["assign"][tid]) == id:
			out.append(String(tid))
	return out


static func _task(cfg: Dictionary, tid: String) -> Dictionary:
	for t in cfg.get("tasks", []):
		if String(t["id"]) == tid:
			return t
	return {}


static func _is_fit(cfg: Dictionary, tid: String, who: String) -> bool:
	return (_task(cfg, tid).get("fit", []) as Array).has(who)


static func go_phase(st: Dictionary, p: int) -> void:
	if p <= int(st["max_phase"]):
		st["phase"] = p
		st["selected"] = ""
		st["selected_kind"] = ""


# ------------------------------------------------------------------ fase 0: anggota
static func invite(st: Dictionary, cfg: Dictionary, cid: String) -> void:
	if bool(st["done"]):
		return
	var entry: Dictionary = {}
	for c in cfg.get("invite", []):
		if String(c["id"]) == cid:
			entry = c
	if entry.is_empty() or st["members"].has(cid):
		return
	if not bool(entry.get("ok", false)):
		st["mistakes"] = int(st["mistakes"]) + 1
		_fb(st, String(entry.get("why", "Undangan ini tidak tepat.")), false)
		DigitalFootprintManager.record(5, "Akun asing ditolak", "Tidak memberi akses dokumen kepada akun tidak dikenal.", 0)
		return
	_add_member(st, entry, 1)
	DigitalFootprintManager.record(5, "Mengundang anggota", "Mengundang %s ke dokumen kelompok." % name_of(st, cid), 0)
	_fb(st, "%s sudah diundang, tetapi aksesnya baru Lihat. Ubah menjadi Editor supaya ia bisa mengerjakan tugas." % name_of(st, cid), true)


static func set_access(st: Dictionary, id: String, lvl: int) -> void:
	if bool(st["done"]) or id == "raka" or not st["access"].has(id):
		return
	lvl = clampi(lvl, 0, 2)
	st["access"][id] = lvl
	if id == "bima":
		DigitalFootprintManager.record(5, "Akses dokumen", "Mengatur akses dokumen untuk Bima: %s." % String(ACCESS_NAMES[lvl]), 0)
	if lvl < 2:
		for tid in task_of(st, id):
			st["assign"].erase(tid)
			st["wrong"].erase(tid)
		_fb(st, "%s tidak bisa mengerjakan tugas tanpa akses Editor." % name_of(st, id), false)
	else:
		_fb(st, "%s sekarang Editor dan bisa ikut mengerjakan dokumen." % name_of(st, id), true, id, String(st["lines"][id]["ok"]) if id != "bima" else "Aku sudah bisa buka dokumennya!")


## Lanjut dari fase Anggota ke fase Tugas.
static func finish_members(st: Dictionary) -> bool:
	if not st["members"].has("bima"):
		st["mistakes"] = int(st["mistakes"]) + 1
		_fb(st, "Bima belum diundang ke dokumen. Seret kontak Bima ke kotak Anggota Kelompok.", false)
		return false
	if int(st["access"]["bima"]) < 2:
		st["mistakes"] = int(st["mistakes"]) + 1
		_fb(st, "Bima sudah diundang, tetapi aksesnya belum Editor. Ketuk Editor pada baris Bima.", false)
		return false
	for id in st["members"]:
		if int(st["access"][id]) < 2:
			_fb(st, "%s belum Editor. Semua anggota perlu akses Editor untuk memegang tugas." % name_of(st, String(id)), false)
			return false
	st["max_phase"] = maxi(int(st["max_phase"]), 1)
	st["phase"] = 1
	_fb(st, "Semua anggota sudah punya akses. Sekarang seret setiap tugas ke anggota yang paling cocok.", true)
	return true


# ------------------------------------------------------------------ fase 1: tugas
## Pindahkan tugas ke anggota. from_id = pemegang lama ("" jika dari daftar tugas).
static func assign(st: Dictionary, cfg: Dictionary, tid: String, target: String, from_id: String = "") -> void:
	if bool(st["done"]) or not st["members"].has(target) or _task(cfg, tid).is_empty():
		return
	if from_id == target:
		return
	var max_load: int = int(cfg.get("max_load", 2))
	var title: String = String(_task(cfg, tid)["title"])
	if int(st["access"][target]) < 2:
		_fb(st, "%s belum Editor, jadi belum bisa memegang tugas. Atur akses di tab Anggota." % name_of(st, target), false)
		return
	if load_of(st, target) >= max_load:
		var held: Array = task_of(st, target)
		if from_id != "" and max_load == 1 and held.size() == 1:
			var other: String = String(held[0])
			st["assign"][tid] = target
			st["assign"][other] = from_id
			_mark(st, cfg, tid, target)
			_mark(st, cfg, other, from_id)
			_fb(st, "Tugas ditukar supaya tidak ada yang memegang dua tugas.", true)
			return
		_fb(st, "%s sudah memegang satu tugas. Satu orang satu tugas supaya adil. Pindahkan tugasnya dulu." % name_of(st, target), false)
		return
	st["assign"][tid] = target
	_mark(st, cfg, tid, target)
	if bool(st["wrong"].get(tid, false)):
		var key: String = tid + ":" + target
		if not st["tried"].has(key):
			st["tried"][key] = true
			st["mistakes"] = int(st["mistakes"]) + 1
		_fb(st, String(_task(cfg, tid).get("why", "Coba cocokkan dengan kelebihan anggota.")), false, target, String(st["lines"][target]["bad"]))
	else:
		_fb(st, "\"%s\" cocok untuk %s." % [title, name_of(st, target)], true, target, String(st["lines"][target]["ok"]))


static func _mark(st: Dictionary, cfg: Dictionary, tid: String, who: String) -> void:
	if _is_fit(cfg, tid, who):
		st["wrong"].erase(tid)
	else:
		st["wrong"][tid] = true


static func unassign(st: Dictionary, tid: String) -> void:
	if bool(st["done"]):
		return
	st["assign"].erase(tid)
	st["wrong"].erase(tid)


## Kirim info tugas. true bila semua syarat terpenuhi (fase pindah ke Hasil, doc_state ditulis).
static func send_info(st: Dictionary, cfg: Dictionary) -> bool:
	if bool(st["done"]):
		return true
	var tasks: Array = cfg.get("tasks", [])
	for t in tasks:
		if not st["assign"].has(String(t["id"])):
			st["mistakes"] = int(st["mistakes"]) + 1
			_fb(st, "Masih ada tugas yang belum punya pemegang: %s." % String(t["title"]), false)
			return false
	for id in st["members"]:
		if load_of(st, String(id)) == 0:
			st["mistakes"] = int(st["mistakes"]) + 1
			_fb(st, "%s belum kebagian tugas. Semua anggota harus punya peran." % name_of(st, String(id)), false)
			return false
	for t in tasks:
		var tid: String = String(t["id"])
		if bool(st["wrong"].get(tid, false)):
			st["mistakes"] = int(st["mistakes"]) + 1
			_fb(st, String(t.get("why", "Pembagian ini belum cocok.")), false, String(st["assign"][tid]), String(st["lines"][String(st["assign"][tid])]["bad"]))
			return false
	st["done"] = true
	var bima_task: String = ""
	for t in tasks:
		if String(st["assign"][String(t["id"])]) == "bima":
			bima_task = String(t["title"]).to_lower()
	st["fits"] = tasks.size()
	st["bima_task"] = bima_task
	var doc_tasks: Array = []
	for dt in tasks:
		doc_tasks.append({"id": String(dt["id"]), "title": String(dt["title"]), "progress": int(dt.get("progress", 0))})
	GameManager.doc_state = {"project": String(cfg.get("project", "Proyek Kelompok")), "members": st["members"].duplicate(), "access": st["access"].duplicate(), "assign": st["assign"].duplicate(), "tasks": doc_tasks}
	DigitalFootprintManager.record(5, "Info tugas", "Mengirim pembagian tugas ke semua anggota, termasuk Bima.", 0)
	st["max_phase"] = 2
	st["phase"] = 2
	var names := PackedStringArray()
	for id in st["members"]:
		names.append(name_of(st, String(id)))
	st["status"] = "Info tugas diterima: " + ", ".join(names)
	_fb(st, "Semua anggota menerima info tugas. Tidak ada yang tertinggal!", true, "bima", "Aku mulai memeriksa ejaan dan data sekarang!")
	return true


## Hasil untuk Level 5.
static func result(st: Dictionary) -> Dictionary:
	var mistakes: int = int(st["mistakes"])
	return {"score": clampi(100 - 7 * mistakes, 40, 100), "bima_included": true, "bima_task": String(st.get("bima_task", "")), "fits": int(st.get("fits", 0)), "mistakes": mistakes}
