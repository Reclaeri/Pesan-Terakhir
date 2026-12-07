class_name GroupRescue
extends MiniGameBase
## GROUP CHAT RESCUE (Level 2): simpan bukti perundungan dan laporkan pesan yang tidak pantas.

var cfg: Dictionary = {}
var _msgs: Dictionary = {}
var _saved: Dictionary = {}
var _reported: Dictionary = {}
var _need_save: int = 2
var _need_report: int = 2
var _mistakes: int = 0
var _save_btns: Dictionary = {}
var _rep_btns: Dictionary = {}
var _save_label: Label
var _rep_label: Label
var _done: bool = false


func build() -> void:
	cfg = UIKit.read_json("res://data/minigames/group_rescue.json")
	set_header(String(cfg.get("title", "Group Chat Rescue")), String(cfg.get("instruction", "")))
	_need_save = int(cfg.get("need_save", 2))
	_need_report = int(cfg.get("need_report", 2))
	var chat := Panel.new()
	chat.add_theme_stylebox_override("panel", UIKit.box(Color("#F7F6FF"), 28, Color("#B6BEFF"), 4))
	chat.position = Vector2(0, 0)
	chat.size = Vector2(1100, 680)
	content.add_child(chat)
	var head := UIKit.label("KELAS 7 CERIA (12)", 30, UIKit.PURPLE_DARK)
	head.position = Vector2(26, 10)
	head.size = Vector2(700, 44)
	chat.add_child(head)
	var sc := ScrollContainer.new()
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	sc.position = Vector2(14, 60)
	sc.size = Vector2(1072, 606)
	chat.add_child(sc)
	var col := VBoxContainer.new()
	col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	col.add_theme_constant_override("separation", 10)
	sc.add_child(col)
	for m in cfg.get("messages", []):
		_msgs[String(m["id"])] = m
		col.add_child(_make_row(m))
	# panel misi di kanan
	var side := Panel.new()
	side.add_theme_stylebox_override("panel", UIKit.box(Color("#FFF8DC"), 28, UIKit.YELLOW_DARK, 5, true))
	side.position = Vector2(1140, 0)
	side.size = Vector2(520, 420)
	content.add_child(side)
	var st := UIKit.label("Tugas Utama", 34, UIKit.PURPLE_DARK)
	st.position = Vector2(26, 16)
	st.size = Vector2(460, 44)
	side.add_child(st)
	var sd := UIKit.label("Hentikan perundungan dan dukung Bima!", 28, UIKit.INK, HORIZONTAL_ALIGNMENT_LEFT, true)
	sd.position = Vector2(26, 70)
	sd.size = Vector2(470, 90)
	side.add_child(sd)
	_save_label = UIKit.label("", 28, UIKit.INK)
	_save_label.position = Vector2(26, 190)
	_save_label.size = Vector2(470, 40)
	side.add_child(_save_label)
	_rep_label = UIKit.label("", 28, UIKit.INK)
	_rep_label.position = Vector2(26, 240)
	_rep_label.size = Vector2(470, 40)
	side.add_child(_rep_label)
	var tip := UIKit.label("Ingat: bukti membantu orang dewasa memahami masalah. Jangan ikut mengejek.", 24, Color("#55657A"), HORIZONTAL_ALIGNMENT_LEFT, true)
	tip.position = Vector2(26, 300)
	tip.size = Vector2(470, 100)
	side.add_child(tip)
	_refresh_counts()
	show_feedback("Tekan Simpan bukti atau Laporkan pada pesan yang menurutmu merundung.", true, false)


func _make_row(m: Dictionary) -> Control:
	var id: String = String(m["id"])
	var from_key: String = String(m["from"])
	var row := Panel.new()
	row.custom_minimum_size = Vector2(1040, 146)
	row.add_theme_stylebox_override("panel", UIKit.box(Color.WHITE, 24, Color("#DCE0FF"), 3))
	var av := UIKit.avatar(from_key, 76)
	av.position = Vector2(14, 28)
	row.add_child(av)
	var nm := UIKit.label(DialogueManager.name_of(from_key), 24, DialogueManager.color_of(from_key))
	nm.position = Vector2(104, 8)
	nm.size = Vector2(300, 32)
	row.add_child(nm)
	var tx := UIKit.label(String(m["text"]), 27, UIKit.INK, HORIZONTAL_ALIGNMENT_LEFT, true)
	tx.position = Vector2(104, 42)
	tx.size = Vector2(580, 96)
	row.add_child(tx)
	var bs := UIKit.button("Simpan bukti", "soft", 24, Vector2(300, 54))
	bs.position = Vector2(716, 16)
	bs.size = Vector2(300, 54)
	bs.pressed.connect(func(): _on_save(id))
	row.add_child(bs)
	_save_btns[id] = bs
	var br := UIKit.button("Laporkan", "red", 24, Vector2(300, 54))
	br.position = Vector2(716, 76)
	br.size = Vector2(300, 54)
	br.pressed.connect(func(): _on_report(id))
	row.add_child(br)
	_rep_btns[id] = br
	return row


func _refresh_counts() -> void:
	_save_label.text = "Bukti tersimpan: %d / %d" % [mini(_saved.size(), _need_save), _need_save]
	_rep_label.text = "Pesan dilaporkan: %d / %d" % [mini(_count_reported_bully(), _need_report), _need_report]


func _count_saved_bully() -> int:
	var n: int = 0
	for id in _saved:
		if String(_msgs[id]["kind"]) == "bully":
			n += 1
	return n


func _count_reported_bully() -> int:
	var n: int = 0
	for id in _reported:
		if String(_msgs[id]["kind"]) == "bully":
			n += 1
	return n


func _wrong_text(kind: String) -> String:
	return String(cfg.get("why_" + kind, "Pesan ini bukan perundungan."))


func _on_save(id: String) -> void:
	if _done or _saved.has(id):
		return
	var m: Dictionary = _msgs[id]
	var kind: String = String(m["kind"])
	if kind == "ok" or kind == "support":
		_mistakes += 1
		show_feedback(_wrong_text(kind), false)
		return
	_saved[id] = true
	(_save_btns[id] as Button).text = "Bukti tersimpan"
	(_save_btns[id] as Button).disabled = true
	var who: String = DialogueManager.name_of(String(m["from"]))
	GameManager.add_note(2, "Bukti: %s menulis \"%s\"" % [who, String(m["text"])], "Group Chat Rescue")
	DigitalFootprintManager.record(2, "Menyimpan bukti", "Menyimpan pesan %s sebagai bukti." % who, 0)
	if kind == "hurt":
		show_feedback(_wrong_text("hurt"), true)
	else:
		show_feedback("Bukti tersimpan. Pesan ini menyakiti Bima.", true)
	_refresh_counts()
	_check_done()


func _on_report(id: String) -> void:
	if _done or _reported.has(id):
		return
	var m: Dictionary = _msgs[id]
	var kind: String = String(m["kind"])
	if kind != "bully":
		_mistakes += 1
		show_feedback(_wrong_text(kind), false)
		return
	_reported[id] = true
	(_rep_btns[id] as Button).text = "Sudah dilaporkan"
	(_rep_btns[id] as Button).disabled = true
	DigitalFootprintManager.record(2, "Melaporkan pesan", "Melaporkan pesan perundungan dari %s." % DialogueManager.name_of(String(m["from"])), 0)
	show_feedback("Laporan terkirim. Melaporkan pesan yang menyakiti membantu menjaga grup tetap aman.", true)
	_refresh_counts()
	_check_done()


func _check_done() -> void:
	if _count_saved_bully() < _need_save or _count_reported_bully() < _need_report:
		return
	_done = true
	await get_tree().create_timer(0.5).timeout
	show_feedback("Bukti sudah aman dan laporan terkirim. Sekarang waktunya mendukung Bima.", true, false)
	await wait_continue("Lanjut")
	complete({"score": clampi(100 - 10 * _mistakes, 40, 100), "mistakes": _mistakes, "saved": _saved.size(), "reported": _reported.size()})
