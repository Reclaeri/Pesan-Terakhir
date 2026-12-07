class_name CrimeScene
extends MiniGameBase
## DIGITAL CRIME SCENE (Level 6): kumpulkan bukti (Chat/Gallery/Notes), susun timeline,
## dan analisis asal penyebaran screenshot. Tiga tab: Bukti, Timeline, Analisis.

var cfg: Dictionary = {}
var _tabs: Dictionary = {}
var _tab_btns: Dictionary = {}
var _collected: Dictionary = {}
var _need: int = 4
var _mistakes: int = 0
var _order: Array = []
var _q_index: int = 0
var _ev_done: bool = false
var _tl_done: bool = false
var _an_done: bool = false
var _ev_label: Label
var _tl_box: VBoxContainer
var _an_box: VBoxContainer
var _conclusion: Label
var _go_btn: Button
var _prog: Dictionary = {}


func build() -> void:
	cfg = UIKit.read_json("res://data/minigames/crime_scene.json")
	set_header(String(cfg.get("title", "Digital Crime Scene")), String(cfg.get("instruction", "")))
	_need = int(cfg.get("need_evidence", 4))
	var x: float = 0.0
	for t in [["bukti", "Bukti"], ["timeline", "Timeline"], ["analisis", "Analisis"]]:
		var key: String = String(t[0])
		var b := UIKit.button(String(t[1]), "soft", 30, Vector2(220, 64))
		b.position = Vector2(x, 0)
		b.size = Vector2(220, 64)
		b.pressed.connect(func(): _select(key))
		content.add_child(b)
		_tab_btns[key] = b
		x += 236.0
	for key in ["bukti", "timeline", "analisis"]:
		var c := Control.new()
		c.position = Vector2(0, 80)
		c.size = Vector2(1100, 600)
		content.add_child(c)
		_tabs[key] = c
	_build_evidence(_tabs["bukti"])
	_build_timeline(_tabs["timeline"])
	_build_analysis(_tabs["analisis"])
	_build_side()
	_select("bukti")
	show_feedback("Mulai dari tab Bukti: kumpulkan hanya bukti yang berhubungan dengan penyebaran screenshot.", true, false)


func _select(key: String) -> void:
	for k in _tabs:
		(_tabs[k] as Control).visible = k == key
		UIKit.style_button(_tab_btns[k], "yellow" if k == key else "soft")


func _build_side() -> void:
	var side := Panel.new()
	side.add_theme_stylebox_override("panel", UIKit.box(Color("#FFF1F0"), 28, UIKit.RED, 5, true))
	side.position = Vector2(1140, 0)
	side.size = Vector2(520, 680)
	content.add_child(side)
	var st := UIKit.label("Kesimpulan:", 34, Color("#B73E37"))
	st.position = Vector2(26, 16)
	st.size = Vector2(460, 46)
	side.add_child(st)
	_conclusion = UIKit.label("Selesaikan ketiga tab untuk menyusun kesimpulan penyelidikanmu.", 28, UIKit.INK, HORIZONTAL_ALIGNMENT_LEFT, true)
	_conclusion.position = Vector2(26, 76)
	_conclusion.size = Vector2(470, 300)
	side.add_child(_conclusion)
	var y: float = 400.0
	for p in [["bukti", "Bukti terkumpul"], ["timeline", "Timeline benar"], ["analisis", "Analisis selesai"]]:
		var l := UIKit.label("- " + String(p[1]) + ": belum", 26, Color("#6B7785"))
		l.position = Vector2(26, y)
		l.size = Vector2(470, 36)
		side.add_child(l)
		_prog[String(p[0])] = l
		y += 40.0
	_go_btn = UIKit.button("Lanjutkan", "yellow", 34, Vector2(440, 88))
	_go_btn.position = Vector2(40, 560)
	_go_btn.size = Vector2(440, 88)
	_go_btn.disabled = true
	_go_btn.pressed.connect(_finish)
	side.add_child(_go_btn)


func _mark(key: String, title: String) -> void:
	var l: Label = _prog[key]
	l.text = "- %s: selesai" % title
	l.add_theme_color_override("font_color", UIKit.GREEN)
	if _ev_done and _tl_done and _an_done:
		_conclusion.text = String(cfg.get("conclusion", ""))
		_go_btn.disabled = false
		show_feedback("Semua bukti, urutan, dan analisis sudah lengkap. Kesimpulan siap!", true)


# ---------------------------------------------------------------- tab bukti
func _build_evidence(parent: Control) -> void:
	_ev_label = UIKit.label("", 28, UIKit.PURPLE_DARK)
	_ev_label.size = Vector2(1000, 40)
	parent.add_child(_ev_label)
	var sc := ScrollContainer.new()
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	sc.position = Vector2(0, 46)
	sc.size = Vector2(1100, 550)
	parent.add_child(sc)
	var col := VBoxContainer.new()
	col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	col.add_theme_constant_override("separation", 10)
	sc.add_child(col)
	for e in cfg.get("evidence", []):
		col.add_child(_make_evidence_row(e))
	_refresh_ev()


func _make_evidence_row(e: Dictionary) -> Control:
	var id: String = String(e["id"])
	var row := Panel.new()
	row.custom_minimum_size = Vector2(1070, 118)
	row.add_theme_stylebox_override("panel", UIKit.box(Color.WHITE, 22, Color("#C9CFFF"), 3))
	var chip := Panel.new()
	chip.add_theme_stylebox_override("panel", UIKit.box(UIKit.PURPLE, 16, UIKit.PURPLE_DARK, 2))
	chip.position = Vector2(14, 14)
	chip.size = Vector2(120, 40)
	chip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(chip)
	var cl := UIKit.label(String(e["source"]), 22, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER)
	cl.size = Vector2(120, 40)
	cl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	chip.add_child(cl)
	var tx := UIKit.label(String(e["text"]), 25, UIKit.INK, HORIZONTAL_ALIGNMENT_LEFT, true)
	tx.position = Vector2(150, 8)
	tx.size = Vector2(690, 104)
	tx.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	row.add_child(tx)
	var b := UIKit.button("Kumpulkan", "primary", 26, Vector2(190, 60))
	b.position = Vector2(860, 29)
	b.size = Vector2(190, 60)
	b.pressed.connect(func(): _collect(id, b))
	row.add_child(b)
	return row


func _find(id: String) -> Dictionary:
	for e in cfg.get("evidence", []):
		if String(e["id"]) == id:
			return e
	return {}


func _collect(id: String, b: Button) -> void:
	if _collected.has(id):
		return
	var e: Dictionary = _find(id)
	if not bool(e.get("good", false)):
		_mistakes += 1
		show_feedback(String(e.get("why", "Bukti ini tidak berkaitan.")), false)
		b.text = "Bukan bukti"
		b.disabled = true
		return
	_collected[id] = true
	b.text = "Terkumpul"
	b.disabled = true
	GameManager.add_note(6, String(e.get("note", "")), "Digital Crime Scene")
	DigitalFootprintManager.record(6, "Mengumpulkan bukti", String(e.get("note", "")), 0)
	show_feedback(String(e.get("why", "Bukti terkumpul.")), true)
	_refresh_ev()
	if _collected.size() >= _need and not _ev_done:
		_ev_done = true
		_mark("bukti", "Bukti terkumpul")


func _refresh_ev() -> void:
	_ev_label.text = "Bukti terkumpul: %d / %d" % [mini(_collected.size(), _need), _need]


# ---------------------------------------------------------------- tab timeline
func _build_timeline(parent: Control) -> void:
	var tip := UIKit.label("Seret kartu ke posisi yang tepat, dari kejadian paling awal sampai terakhir (tombol Naik/Turun juga bisa).", 26, UIKit.PURPLE_DARK)
	tip.size = Vector2(1050, 40)
	parent.add_child(tip)
	_tl_box = VBoxContainer.new()
	_tl_box.position = Vector2(0, 50)
	_tl_box.size = Vector2(1100, 420)
	_tl_box.add_theme_constant_override("separation", 8)
	parent.add_child(_tl_box)
	var events: Array = cfg.get("timeline", [])
	for ev in events:
		_order.append(String(ev["id"]))
	var correct: Array = _order.duplicate()
	for attempt in 8:
		_order.shuffle()
		if _order != correct:
			break
	var check := UIKit.button("Periksa urutan", "green", 32, Vector2(360, 76))
	check.position = Vector2(0, 500)
	check.size = Vector2(360, 76)
	check.pressed.connect(_check_timeline)
	parent.add_child(check)
	_render_timeline()


func _ev_by_id(id: String) -> Dictionary:
	for ev in cfg.get("timeline", []):
		if String(ev["id"]) == id:
			return ev
	return {}


func _render_timeline() -> void:
	UIKit.clear_children(_tl_box)
	for i in _order.size():
		var ev: Dictionary = _ev_by_id(String(_order[i]))
		var row := DragRow.new()
		row.index = i
		row.enabled = not _tl_done
		row.preview_text = "%s  %s" % [String(ev["time"]), String(ev["text"])]
		row.on_drop = Callable(self, "_move_to")
		row.mouse_default_cursor_shape = Control.CURSOR_DRAG
		row.custom_minimum_size = Vector2(1090, 72)
		row.add_theme_stylebox_override("panel", UIKit.box(Color.WHITE, 20, Color("#C9CFFF"), 3))
		var tm := UIKit.label(String(ev["time"]), 28, UIKit.PURPLE_DARK)
		tm.position = Vector2(20, 0)
		tm.size = Vector2(110, 72)
		tm.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		row.add_child(tm)
		var tx := UIKit.label(String(ev["text"]), 25, UIKit.INK, HORIZONTAL_ALIGNMENT_LEFT, true)
		tx.position = Vector2(140, 0)
		tx.size = Vector2(700, 72)
		tx.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		row.add_child(tx)
		var up := UIKit.button("Naik", "soft", 24, Vector2(100, 52))
		up.position = Vector2(860, 10)
		up.size = Vector2(100, 52)
		up.disabled = i == 0 or _tl_done
		var idx: int = i
		up.pressed.connect(func(): _move(idx, -1))
		row.add_child(up)
		var dn := UIKit.button("Turun", "soft", 24, Vector2(100, 52))
		dn.position = Vector2(970, 10)
		dn.size = Vector2(100, 52)
		dn.disabled = i == _order.size() - 1 or _tl_done
		dn.pressed.connect(func(): _move(idx, 1))
		row.add_child(dn)
		_tl_box.add_child(row)


## Kartu diseret dari posisi `from_i` lalu dijatuhkan di posisi `to_i`.
func _move_to(from_i: int, to_i: int) -> void:
	if _tl_done or from_i == to_i or from_i < 0 or to_i < 0 or from_i >= _order.size() or to_i >= _order.size():
		return
	var id: Variant = _order[from_i]
	_order.remove_at(from_i)
	_order.insert(to_i, id)
	call_deferred("_render_timeline")


func _move(i: int, d: int) -> void:
	var j: int = i + d
	if j < 0 or j >= _order.size():
		return
	var tmp: Variant = _order[i]
	_order[i] = _order[j]
	_order[j] = tmp
	_render_timeline()


func _check_timeline() -> void:
	if _tl_done:
		return
	var correct: Array = []
	for ev in cfg.get("timeline", []):
		correct.append(String(ev["id"]))
	if _order == correct:
		_tl_done = true
		_render_timeline()
		show_feedback("Urutan benar! Screenshot menyebar dari satu orang ke banyak orang dalam waktu singkat.", true)
		_mark("timeline", "Timeline benar")
	else:
		_mistakes += 1
		show_feedback("Urutan belum tepat. Lihat jam setiap kejadian: mulai dari pesan pribadi Bima.", false)


# ---------------------------------------------------------------- tab analisis
func _build_analysis(parent: Control) -> void:
	_an_box = VBoxContainer.new()
	_an_box.size = Vector2(1100, 580)
	_an_box.add_theme_constant_override("separation", 14)
	parent.add_child(_an_box)
	_render_question()


func _render_question() -> void:
	UIKit.clear_children(_an_box)
	var qs: Array = cfg.get("questions", [])
	if _q_index >= qs.size():
		_an_box.add_child(UIKit.label("Analisis selesai. Lihat kesimpulan di sebelah kanan.", 32, UIKit.GREEN, HORIZONTAL_ALIGNMENT_LEFT, true))
		return
	var q: Dictionary = qs[_q_index]
	_an_box.add_child(UIKit.label("Pertanyaan %d dari %d" % [_q_index + 1, qs.size()], 26, UIKit.PURPLE_DARK))
	_an_box.add_child(UIKit.label(String(q["q"]), 34, UIKit.INK, HORIZONTAL_ALIGNMENT_LEFT, true))
	var opts: Array = q["options"]
	for i in opts.size():
		var b := UIKit.button(String(opts[i]), "white", 29, Vector2(0, 84))
		b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		var idx: int = i
		b.pressed.connect(func(): _answer(idx))
		_an_box.add_child(b)


func _answer(i: int) -> void:
	var qs: Array = cfg.get("questions", [])
	var q: Dictionary = qs[_q_index]
	if i == int(q["answer"]):
		show_feedback(String(q["why"]), true)
		_q_index += 1
		_render_question()
		if _q_index >= qs.size() and not _an_done:
			_an_done = true
			_mark("analisis", "Analisis selesai")
	else:
		_mistakes += 1
		show_feedback("Belum tepat. Baca lagi bukti dan timeline, lalu coba jawaban lain.", false)


func _finish() -> void:
	complete({"score": clampi(100 - 8 * _mistakes, 40, 100), "mistakes": _mistakes})
