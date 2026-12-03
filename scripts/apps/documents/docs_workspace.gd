class_name DocsWorkspace
extends RefCounted
## Aturan Collaborative Workspace (Level 5) yang dijalankan di dalam aplikasi Dokumen.
## Aturannya sama dengan scripts/minigames/workspace.gd (scene lama dipertahankan, tetapi tidak dipakai Level 5 lagi).
## Data: res://data/minigames/workspace.json. Status disimpan di Smartphone.pending_activity["state"];
## hasil akhir ditulis ke GameManager.doc_state (format lama, ikut tersimpan oleh SaveManager).

const ACCESS_NAMES := ["Tidak ada akses", "Hanya lihat", "Bisa edit"]


static func make_state(cfg: Dictionary) -> Dictionary:
	var st: Dictionary = {"members": [], "skills": {}, "roles": {}, "access": {}, "assign": {}, "mistakes": 0, "done": false, "feedback": {}, "status": ""}
	for m in cfg.get("members", []):
		var id: String = String(m["id"])
		st["members"].append(id)
		st["skills"][id] = String(m.get("skill", ""))
		st["roles"][id] = String(m.get("role", "Anggota"))
		st["access"][id] = 2
	return st


static func _fb(st: Dictionary, text: String, good: bool) -> void:
	st["feedback"] = {"text": text, "good": good}


## Anggota yang boleh memegang tugas (akses Bisa edit).
static func eligible(st: Dictionary) -> Array:
	var out: Array = []
	for id in st["members"]:
		if int(st["access"][id]) >= 2:
			out.append(id)
	return out


static func cycle_access(st: Dictionary, id: String) -> void:
	if bool(st["done"]) or not st["access"].has(id):
		return
	st["access"][id] = (int(st["access"][id]) + 1) % 3
	if id == "bima" or id == "asing":
		DigitalFootprintManager.record(5, "Akses dokumen", "Mengatur akses dokumen untuk %s: %s." % [DialogueManager.name_of(id), String(ACCESS_NAMES[int(st["access"][id])])], 0)
	if int(st["access"][id]) < 2:
		for tid in st["assign"].keys():
			if String(st["assign"][tid]) == id:
				st["assign"].erase(tid)


static func cycle_task(st: Dictionary, tid: String) -> void:
	if bool(st["done"]):
		return
	var el: Array = eligible(st)
	if el.is_empty():
		return
	var cur: String = String(st["assign"].get(tid, ""))
	var nxt: int = el.find(cur) + 1
	if nxt >= el.size():
		st["assign"].erase(tid)
	else:
		st["assign"][tid] = String(el[nxt])
	if not st["members"].has("bima"):
		st["status"] = "Perhatikan: Bima belum diundang, jadi belum bisa dapat tugas."
	else:
		st["status"] = ""


static func invite(st: Dictionary, cfg: Dictionary, cid: String) -> void:
	if bool(st["done"]):
		return
	var entry: Dictionary = {}
	for c in cfg.get("invite", []):
		if String(c["id"]) == cid:
			entry = c
	if entry.is_empty():
		return
	if not bool(entry.get("ok", false)):
		st["mistakes"] = int(st["mistakes"]) + 1
		_fb(st, String(entry.get("why", "Undangan ini tidak tepat.")), false)
		return
	if st["members"].has(cid):
		return
	st["members"].append(cid)
	st["skills"][cid] = String(entry.get("skill", ""))
	st["roles"][cid] = String(entry.get("role", "Anggota"))
	st["access"][cid] = 1
	DigitalFootprintManager.record(5, "Mengundang anggota", "Mengundang %s ke dokumen kelompok." % String(entry.get("name", cid)), 0)
	_fb(st, "%s sudah diundang. Sekarang atur aksesnya di Kelola Akses supaya ia bisa ikut mengedit." % String(entry.get("name", cid)), true)


## Kirim info tugas. Mengembalikan true jika semua syarat terpenuhi (status "done" menjadi true dan doc_state ditulis).
static func send_info(st: Dictionary, cfg: Dictionary) -> bool:
	if bool(st["done"]):
		return true
	var max_load: int = int(cfg.get("max_load", 2))
	if not st["members"].has("bima"):
		st["mistakes"] = int(st["mistakes"]) + 1
		_fb(st, "Bima belum diundang ke dokumen. Tanpa undangan ia tidak tahu ada tugas kelompok.", false)
		return false
	if int(st["access"]["bima"]) < 2:
		st["mistakes"] = int(st["mistakes"]) + 1
		_fb(st, "Bima sudah diundang, tetapi aksesnya belum Bisa edit. Ubah di Kelola Akses.", false)
		return false
	var tasks: Array = cfg.get("tasks", [])
	for t in tasks:
		if not st["assign"].has(String(t["id"])):
			st["mistakes"] = int(st["mistakes"]) + 1
			_fb(st, "Masih ada tugas yang belum punya pemegang: %s." % String(t["title"]), false)
			return false
	var load_of: Dictionary = {}
	for id in st["members"]:
		load_of[id] = 0
	for tid in st["assign"]:
		var w: String = String(st["assign"][tid])
		load_of[w] = int(load_of.get(w, 0)) + 1
	for id in st["members"]:
		if int(load_of[id]) == 0:
			st["mistakes"] = int(st["mistakes"]) + 1
			_fb(st, "%s belum kebagian tugas. Semua anggota harus punya peran." % DialogueManager.name_of(String(id)), false)
			return false
		if int(load_of[id]) > max_load:
			st["mistakes"] = int(st["mistakes"]) + 1
			_fb(st, "%s memegang terlalu banyak tugas. Maksimal %d tugas per orang." % [DialogueManager.name_of(String(id)), max_load], false)
			return false
	st["done"] = true
	var fits: int = 0
	var bima_task: String = ""
	for t in tasks:
		var holder: String = String(st["assign"][String(t["id"])])
		if (t.get("fit", []) as Array).has(holder):
			fits += 1
		if holder == "bima" and bima_task == "":
			bima_task = String(t["title"]).to_lower()
	st["fits"] = fits
	st["bima_task"] = bima_task
	var names := PackedStringArray()
	for id in st["members"]:
		names.append(DialogueManager.name_of(String(id)))
	st["status"] = "Info tugas diterima oleh: " + ", ".join(names)
	var doc_tasks: Array = []
	for dt in tasks:
		doc_tasks.append({"id": String(dt["id"]), "title": String(dt["title"])})
	GameManager.doc_state = {"project": String(cfg.get("project", "Proyek Kelompok")), "members": st["members"].duplicate(), "access": st["access"].duplicate(), "assign": st["assign"].duplicate(), "tasks": doc_tasks}
	DigitalFootprintManager.record(5, "Info tugas", "Mengirim pembagian tugas ke semua anggota, termasuk Bima.", 0)
	_fb(st, "Semua anggota menerima info tugas dan punya akses yang sesuai. Tidak ada yang tertinggal!", true)
	return true


## Hasil untuk Level 5 (bentuknya sama dengan hasil minigame lama).
static func result(st: Dictionary) -> Dictionary:
	var fits: int = int(st.get("fits", 0))
	var mistakes: int = int(st["mistakes"])
	return {"score": clampi(64 + 6 * fits - 8 * mistakes, 40, 100), "bima_included": true, "bima_task": String(st.get("bima_task", "")), "fits": fits, "mistakes": mistakes}
