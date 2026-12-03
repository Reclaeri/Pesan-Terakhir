class_name Workspace
extends MiniGameBase
## COLLABORATIVE WORKSPACE (Level 5): undang Bima ke dokumen kelompok, atur akses dokumen,
## bagi tugas secara adil, lalu pastikan info tugas diterima semua anggota.

const ACCESS_NAMES := ["Tidak ada akses", "Hanya lihat", "Bisa edit"]

var cfg: Dictionary = {}
var _members: Array = []
var _skills: Dictionary = {}
var _roles: Dictionary = {}
var _access: Dictionary = {}
var _assign: Dictionary = {}
var _mistakes: int = 0
var _max_load: int = 2
var _members_box: HBoxContainer
var _tasks_box: VBoxContainer
var _access_box: VBoxContainer
var _status: Label
var _popup: Control = null
var _done: bool = false


func build() -> void:
	cfg = UIKit.read_json("res://data/minigames/workspace.json")
	set_header(String(cfg.get("title", "Collaborative Workspace")), String(cfg.get("instruction", "")))
	_max_load = int(cfg.get("max_load", 2))
	for m in cfg.get("members", []):
		var id: String = String(m["id"])
		_members.append(id)
		_skills[id] = String(m.get("skill", ""))
		_roles[id] = String(m.get("role", "Anggota"))
		_access[id] = 2
	var doc := Panel.new()
	doc.add_theme_stylebox_override("panel", UIKit.box(Color("#F7F6FF"), 28, Color("#8F9BF2"), 5, true))
	doc.size = Vector2(1660, 680)
	content.add_child(doc)
	var pt := UIKit.label(String(cfg.get("project", "")), 34, UIKit.PURPLE_DARK)
	pt.position = Vector2(26, 12)
	pt.size = Vector2(1100, 46)
	doc.add_child(pt)
	var ml := UIKit.label("Anggota:", 26, UIKit.INK)
	ml.position = Vector2(26, 62)
	ml.size = Vector2(200, 34)
	doc.add_child(ml)
	_members_box = HBoxContainer.new()
	_members_box.position = Vector2(26, 98)
	_members_box.size = Vector2(1608, 112)
	_members_box.add_theme_constant_override("separation", 12)
	doc.add_child(_members_box)
	var tl := UIKit.label("Tugas kelompok:", 26, UIKit.INK)
	tl.position = Vector2(26, 224)
	tl.size = Vector2(400, 34)
	doc.add_child(tl)
	_tasks_box = VBoxContainer.new()
	_tasks_box.position = Vector2(26, 262)
	_tasks_box.size = Vector2(940, 330)
	_tasks_box.add_theme_constant_override("separation", 6)
	doc.add_child(_tasks_box)
	var al := UIKit.label("Kelola Akses dokumen:", 26, UIKit.INK)
	al.position = Vector2(1000, 224)
	al.size = Vector2(500, 34)
	doc.add_child(al)
	_access_box = VBoxContainer.new()
	_access_box.position = Vector2(1000, 262)
	_access_box.size = Vector2(634, 330)
	_access_box.add_theme_constant_override("separation", 6)
	doc.add_child(_access_box)
	_status = UIKit.label("", 24, UIKit.BLUE_DARK, HORIZONTAL_ALIGNMENT_LEFT, true)
	_status.position = Vector2(26, 606)
	_status.size = Vector2(1150, 64)
	doc.add_child(_status)
	var send := UIKit.button("Kirim info tugas", "yellow", 30, Vector2(420, 66))
	send.position = Vector2(1214, 604)
	send.size = Vector2(420, 66)
	send.pressed.connect(_send_info)
	doc.add_child(send)
	_rebuild()
	show_feedback(String(cfg.get("start_msg", "")), true, false)


func _rebuild() -> void:
	_rebuild_members()
	_rebuild_tasks()
	_rebuild_access()


func _rebuild_members() -> void:
	UIKit.clear_children(_members_box)
	for id in _members:
		var chip := Panel.new()
		chip.custom_minimum_size = Vector2(230, 108)
		chip.add_theme_stylebox_override("panel", UIKit.box(Color.WHITE, 22, Color("#C9CFFF"), 3))
		var av := UIKit.avatar(String(id), 70)
		av.position = Vector2(10, 18)
		chip.add_child(av)
		var nm := UIKit.label(DialogueManager.name_of(String(id)), 26, UIKit.INK)
		nm.position = Vector2(90, 10)
		nm.size = Vector2(134, 34)
		chip.add_child(nm)
		var rl := UIKit.label(String(_roles.get(id, "")), 20, UIKit.PURPLE_DARK)
		rl.position = Vector2(90, 42)
		rl.size = Vector2(134, 28)
		chip.add_child(rl)
		var sk := UIKit.label(String(_skills.get(id, "")), 17, Color("#6B7785"), HORIZONTAL_ALIGNMENT_LEFT, true)
		sk.position = Vector2(90, 66)
		sk.size = Vector2(134, 40)
		chip.add_child(sk)
		_members_box.add_child(chip)
	var inv := UIKit.button("+ Undang", "purple", 28, Vector2(200, 108))
	inv.pressed.connect(_open_invite)
	_members_box.add_child(inv)


func _eligible() -> Array:
	var out: Array = []
	for id in _members:
		if int(_access[id]) >= 2:
			out.append(id)
	return out


func _rebuild_tasks() -> void:
	UIKit.clear_children(_tasks_box)
	for t in cfg.get("tasks", []):
		var tid: String = String(t["id"])
		var row := Panel.new()
		row.custom_minimum_size = Vector2(940, 50)
		var held: bool = _assign.has(tid)
		row.add_theme_stylebox_override("panel", UIKit.box(Color("#E6F6EC") if held else Color.WHITE, 16, UIKit.GREEN if held else Color("#C9CFFF"), 3))
		var dot := Panel.new()
		dot.add_theme_stylebox_override("panel", UIKit.box(UIKit.GREEN if held else Color("#D5DBE1"), 14, Color.WHITE, 2))
		dot.position = Vector2(12, 11)
		dot.size = Vector2(28, 28)
		dot.mouse_filter = Control.MOUSE_FILTER_IGNORE
		row.add_child(dot)
		var tt := UIKit.label(String(t["title"]), 26, UIKit.INK)
		tt.position = Vector2(54, 4)
		tt.size = Vector2(560, 42)
		tt.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		tt.clip_text = true
		row.add_child(tt)
		var who: String = String(_assign.get(tid, ""))
		var b := UIKit.button(DialogueManager.name_of(who) if who != "" else "Pilih pemegang", "soft" if who == "" else "green", 24, Vector2(300, 42))
		b.position = Vector2(630, 4)
		b.size = Vector2(296, 42)
		b.pressed.connect(func(): _cycle_task(tid))
		row.add_child(b)
		_tasks_box.add_child(row)


func _rebuild_access() -> void:
	UIKit.clear_children(_access_box)
	for id in _members:
		var row := Panel.new()
		row.custom_minimum_size = Vector2(634, 50)
		row.add_theme_stylebox_override("panel", UIKit.box(Color.WHITE, 16, Color("#C9CFFF"), 3))
		var nm := UIKit.label(DialogueManager.name_of(String(id)), 26, UIKit.INK)
		nm.position = Vector2(16, 4)
		nm.size = Vector2(200, 42)
		nm.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		row.add_child(nm)
		var acc: int = int(_access[id])
		var b := UIKit.button(String(ACCESS_NAMES[acc]) if String(id) != "raka" else "Admin", "purple" if acc == 2 else ("yellow" if acc == 1 else "red"), 24, Vector2(380, 42))
		b.position = Vector2(236, 4)
		b.size = Vector2(380, 42)
		if String(id) == "raka":
			b.disabled = true
		else:
			var mid: String = String(id)
			b.pressed.connect(func(): _cycle_access(mid))
		row.add_child(b)
		_access_box.add_child(row)


func _cycle_access(id: String) -> void:
	_access[id] = (int(_access[id]) + 1) % 3
	if id == "bima" or id == "asing":
		DigitalFootprintManager.record(5, "Akses dokumen", "Mengatur akses dokumen untuk %s: %s." % [DialogueManager.name_of(id), String(ACCESS_NAMES[int(_access[id])])], 0)
	if int(_access[id]) < 2:
		for tid in _assign.keys():
			if String(_assign[tid]) == id:
				_assign.erase(tid)
	_rebuild()


func _cycle_task(tid: String) -> void:
	var el: Array = _eligible()
	if el.is_empty():
		return
	var cur: String = String(_assign.get(tid, ""))
	var idx: int = el.find(cur)
	var nxt: int = idx + 1
	if nxt >= el.size():
		_assign.erase(tid)
	else:
		_assign[tid] = String(el[nxt])
	_rebuild()
	if not _members.has("bima"):
		_status.text = "Perhatikan: Bima belum diundang, jadi belum bisa dapat tugas."
	else:
		_status.text = ""


func _open_invite() -> void:
	if _popup != null and is_instance_valid(_popup):
		return
	var p := Panel.new()
	p.add_theme_stylebox_override("panel", UIKit.box(Color.WHITE, 30, UIKit.PURPLE, 6, true))
	p.position = Vector2(520, 130)
	p.size = Vector2(620, 380)
	content.add_child(p)
	_popup = p
	var t := UIKit.label("Undang ke dokumen", 34, UIKit.PURPLE_DARK)
	t.position = Vector2(30, 18)
	t.size = Vector2(560, 46)
	p.add_child(t)
	var y: float = 84.0
	for c in cfg.get("invite", []):
		var cid: String = String(c["id"])
		var b := UIKit.button(String(c["name"]), "green" if bool(c.get("ok", false)) else "soft", 30, Vector2(560, 72))
		b.position = Vector2(30, y)
		b.size = Vector2(560, 72)
		b.pressed.connect(func(): _do_invite(cid))
		p.add_child(b)
		y += 88.0
	var cancel := UIKit.button("Batal", "white", 28, Vector2(560, 64))
	cancel.position = Vector2(30, y + 6.0)
	cancel.size = Vector2(560, 64)
	cancel.pressed.connect(func(): _close_popup())
	p.add_child(cancel)


func _close_popup() -> void:
	if _popup != null and is_instance_valid(_popup):
		_popup.queue_free()
	_popup = null


func _do_invite(cid: String) -> void:
	var entry: Dictionary = {}
	for c in cfg.get("invite", []):
		if String(c["id"]) == cid:
			entry = c
	_close_popup()
	if entry.is_empty():
		return
	if not bool(entry.get("ok", false)):
		_mistakes += 1
		show_feedback(String(entry.get("why", "Undangan ini tidak tepat.")), false)
		return
	if _members.has(cid):
		return
	_members.append(cid)
	_skills[cid] = String(entry.get("skill", ""))
	_roles[cid] = String(entry.get("role", "Anggota"))
	_access[cid] = 1
	DigitalFootprintManager.record(5, "Mengundang anggota", "Mengundang %s ke dokumen kelompok." % String(entry.get("name", cid)), 0)
	show_feedback("%s sudah diundang. Sekarang atur aksesnya di Kelola Akses supaya ia bisa ikut mengedit." % String(entry.get("name", cid)), true)
	_rebuild()


func _send_info() -> void:
	if _done:
		return
	if not _members.has("bima"):
		_mistakes += 1
		show_feedback("Bima belum diundang ke dokumen. Tanpa undangan ia tidak tahu ada tugas kelompok.", false)
		return
	if int(_access["bima"]) < 2:
		_mistakes += 1
		show_feedback("Bima sudah diundang, tetapi aksesnya belum Bisa edit. Ubah di Kelola Akses.", false)
		return
	var tasks: Array = cfg.get("tasks", [])
	for t in tasks:
		if not _assign.has(String(t["id"])):
			_mistakes += 1
			show_feedback("Masih ada tugas yang belum punya pemegang: %s." % String(t["title"]), false)
			return
	var load_of: Dictionary = {}
	for id in _members:
		load_of[id] = 0
	for tid in _assign:
		var w: String = String(_assign[tid])
		load_of[w] = int(load_of.get(w, 0)) + 1
	for id in _members:
		if int(load_of[id]) == 0:
			_mistakes += 1
			show_feedback("%s belum kebagian tugas. Semua anggota harus punya peran." % DialogueManager.name_of(String(id)), false)
			return
		if int(load_of[id]) > _max_load:
			_mistakes += 1
			show_feedback("%s memegang terlalu banyak tugas. Maksimal %d tugas per orang." % [DialogueManager.name_of(String(id)), _max_load], false)
			return
	_done = true
	var fits: int = 0
	var bima_task: String = ""
	for t in tasks:
		var tid2: String = String(t["id"])
		var holder: String = String(_assign[tid2])
		if (t.get("fit", []) as Array).has(holder):
			fits += 1
		if holder == "bima" and bima_task == "":
			bima_task = String(t["title"]).to_lower()
	var names: PackedStringArray = PackedStringArray()
	for id in _members:
		names.append(DialogueManager.name_of(String(id)))
	_status.text = "Info tugas diterima oleh: " + ", ".join(names)
	var doc_tasks: Array = []
	for dt in tasks:
		doc_tasks.append({"id": String(dt["id"]), "title": String(dt["title"])})
	GameManager.doc_state = {"project": String(cfg.get("project", "Proyek Kelompok")), "members": _members.duplicate(), "access": _access.duplicate(), "assign": _assign.duplicate(), "tasks": doc_tasks}
	DigitalFootprintManager.record(5, "Info tugas", "Mengirim pembagian tugas ke semua anggota, termasuk Bima.", 0)
	show_feedback("Semua anggota menerima info tugas dan punya akses yang sesuai. Tidak ada yang tertinggal!", true)
	await wait_continue("Selesai")
	var score: int = clampi(64 + 6 * fits - 8 * _mistakes, 40, 100)
	complete({"score": score, "bima_included": true, "bima_task": bima_task, "fits": fits, "mistakes": _mistakes})
