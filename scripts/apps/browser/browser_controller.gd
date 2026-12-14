class_name BrowserApp
extends PhoneApp
const ProfanityFilter = preload("res://scripts/managers/profanity_filter.gd")
## Browser simulasi (tanpa internet): beranda cari -> hasil -> halaman sumber.

var _mode: String = "home"
var _current_id: String = ""
var _url_label: Label
var _last_query: String = ""
var _search_edit: LineEdit
var _home_msg: Label
var _search_fail: int = 0
var _cmp_sel: Array = []
var _cmp_fb: Label
var _cmp_box: VBoxContainer
var _pick_added: bool = false

## Kriteria pemeriksaan sumber (kunci, nama). Dipakai bila data hasil punya "checks" (Level 1).
const CRITERIA := [
	["source", "Nama sumber"],
	["author", "Penulis atau penerbit"],
	["date", "Tanggal terbit"],
	["url", "Alamat situs"],
	["content", "Isi informasi"],
]
## Banyak kriteria yang harus dibuka agar sebuah sumber dianggap sudah diperiksa.
const EXAMINE_MIN := 3


func build() -> void:
	set_title("Browser", "app_browser")
	_show_home()


func on_back() -> bool:
	if _mode == "page" or _mode == "compare":
		_show_results()
		return true
	if _mode == "results":
		_show_home()
		return true
	return false


func _data() -> Dictionary:
	return phone.browser_data


func _reset(url: String) -> VBoxContainer:
	UIKit.clear_children(content)
	var bar := Panel.new()
	bar.add_theme_stylebox_override("panel", UIKit.box(Color("#F7F9FF"), 32, UIKit.BLUE_LIGHT, 3))
	bar.position = Vector2(20, 12)
	bar.size = Vector2(685, 64)
	content.add_child(bar)
	var lk: TextureRect = PhoneUI.icon_rect("lock", 30)
	lk.position = Vector2(22, 17)
	lk.size = Vector2(30, 30)
	bar.add_child(lk)
	_url_label = UIKit.label(url, 26, Color("#4D5E75"))
	_url_label.position = Vector2(66, 10)
	_url_label.size = Vector2(600, 44)
	_url_label.clip_text = true
	bar.add_child(_url_label)
	var sb := scroll_box()
	var sc: ScrollContainer = sb[0]
	sc.position = Vector2(0, 90)
	sc.size = Vector2(725, 1185)
	content.add_child(sc)
	return sb[1]


func _has_checks() -> bool:
	for r in _data().get("results", []):
		if r.has("checks"):
			return true
	return false


func _result_by_id(id: String) -> Dictionary:
	for x in _data().get("results", []):
		if String(x["id"]) == id:
			return x
	return {}


## Jumlah kriteria yang lolos (bernilai true) pada sebuah sumber.
func _passed(r: Dictionary) -> int:
	var n: int = 0
	var ch: Dictionary = r.get("checks", {})
	for k in ch:
		if bool(ch[k]):
			n += 1
	return n


func _short(r: Dictionary) -> String:
	return String(r.get("short", r.get("source", "")))


func _value_of(r: Dictionary, key: String) -> String:
	match key:
		"source":
			return String(r.get("source", ""))
		"author":
			return String(r.get("author", "Tidak tertulis"))
		"date":
			return String(r.get("date", ""))
		"url":
			return String(r.get("url", ""))
		"content":
			return String(r.get("content_note", ""))
	return ""


func _show_home() -> void:
	_mode = "home"
	var v := _reset("cariaja.web")
	var d := _data()
	var logo := HBoxContainer.new()
	logo.alignment = BoxContainer.ALIGNMENT_CENTER
	logo.add_theme_constant_override("separation", 14)
	logo.add_child(PhoneUI.icon_rect("search", 84))
	logo.add_child(UIKit.label("CariAja", 80, UIKit.BLUE_DARK, HORIZONTAL_ALIGNMENT_CENTER))
	v.add_child(logo)
	if bool(d.get("typed", false)):
		_build_typed_home(v, d)
		return
	var q := String(d.get("query", ""))
	if q == "":
		v.add_child(PhoneUI.empty("search", "Belum ada yang perlu dicari"))
		return
	var box := Panel.new()
	box.custom_minimum_size = Vector2(0, 84)
	box.add_theme_stylebox_override("panel", UIKit.box(Color.WHITE, 40, UIKit.BLUE, 4))
	var ql := UIKit.label(q, 30, UIKit.INK)
	ql.position = Vector2(30, 16)
	ql.size = Vector2(600, 50)
	ql.clip_text = true
	box.add_child(ql)
	v.add_child(box)
	var go := UIKit.button("Cari", "yellow", 36, Vector2(0, 84))
	go.pressed.connect(_show_results)
	v.add_child(go)
	v.add_child(_hint_card(String(d.get("hint", "Periksa beberapa sumber sebelum percaya."))))


## Kartu petunjuk singkat dengan ikon lampu.
func _hint_card(text: String) -> Control:
	var pc := PhoneUI.card(Color("#FFF8D6"), Color("#F2D45C"), 22)
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 14)
	pc.add_child(h)
	var bi: TextureRect = PhoneUI.icon_rect("bulb", 44)
	bi.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	h.add_child(bi)
	h.add_child(UIKit.label(text, 25, Color("#7A5A00"), HORIZONTAL_ALIGNMENT_LEFT, true))
	return pc


## Beranda untuk pencarian yang diketik sendiri oleh pemain.
func _build_typed_home(v: VBoxContainer, d: Dictionary) -> void:
	v.add_child(_hint_card(String(d.get("task", "Ketik kata kunci pencarianmu sendiri."))))
	_search_edit = LineEdit.new()
	UIKit.style_input(_search_edit)
	_search_edit.placeholder_text = "Ketik kata kunci..."
	_search_edit.max_length = 80
	_search_edit.custom_minimum_size = Vector2(0, 84)
	_search_edit.add_theme_font_size_override("font_size", 30)
	_search_edit.add_theme_color_override("font_color", UIKit.INK)
	_search_edit.add_theme_stylebox_override("normal", UIKit.box(Color.WHITE, 40, UIKit.BLUE, 4))
	_search_edit.add_theme_stylebox_override("focus", UIKit.box(Color.WHITE, 40, UIKit.YELLOW_DARK, 5))
	_search_edit.text = _last_query
	_search_edit.text_submitted.connect(func(_t: String): _do_search())
	v.add_child(_search_edit)
	var go := UIKit.button("Cari", "yellow", 36, Vector2(0, 84))
	go.pressed.connect(_do_search)
	v.add_child(go)
	_home_msg = UIKit.label(String(d.get("hint", "Periksa beberapa sumber sebelum percaya.")), 26, Color("#55657A"), HORIZONTAL_ALIGNMENT_LEFT, true)
	v.add_child(_home_msg)
	call_deferred("_focus_search")


func _focus_search() -> void:
	if is_instance_valid(_search_edit) and _search_edit.is_visible_in_tree():
		_search_edit.grab_focus()


func _do_search() -> void:
	var q: String = _search_edit.text.strip_edges()
	if q.length() < 3:
		_home_msg.text = "Ketik minimal beberapa huruf dulu ya."
		return
	if ProfanityFilter.contains(q):
		_home_msg.add_theme_color_override("font_color", UIKit.RED)
		_home_msg.text = ProfanityFilter.PESAN
		AudioManager.play_sfx("wrong")
		return
	var d := _data()
	var norm: String = TextCheck.normalize(q)
	var hits: int = 0
	for g in d.get("keywords", []):
		for w in g:
			if TextCheck.has_word(norm, String(w)):
				hits += 1
				break
	var ok: bool = hits >= int(d.get("need", 1))
	DigitalFootprintManager.record(LevelManager.current_level, "Pencarian", "Mencari: \"%s\"" % q, 0)
	phone.browser_searched.emit(q, ok)
	if not ok:
		_search_fail += 1
		AudioManager.play_sfx("wrong")
		_home_msg.add_theme_color_override("font_color", UIKit.RED)
		_home_msg.text = "Tidak ada hasil yang cocok untuk \"%s\". Coba kata kunci yang lebih spesifik." % q
		if _search_fail >= 2:
			_home_msg.text += "\nPetunjuk: " + String(d.get("search_hint", "gunakan kata inti dari kabar yang ingin kamu periksa."))
		return
	_last_query = q
	_show_results()


func _show_results() -> void:
	_mode = "results"
	var d := _data()
	var shown_q: String = _last_query if _last_query != "" else String(d.get("query", ""))
	var v := _reset("cariaja.web/cari?q=" + shown_q.uri_encode())
	var qh := HBoxContainer.new()
	qh.add_theme_constant_override("separation", 12)
	qh.add_child(PhoneUI.icon_rect("search", 40))
	qh.add_child(UIKit.label(shown_q, 30, UIKit.INK, HORIZONTAL_ALIGNMENT_LEFT, true))
	v.add_child(qh)
	if _has_checks():
		var total: int = (d.get("results", []) as Array).size()
		var done: int = phone.browser_examined_ids.size()
		var pg := PhoneUI.card(Color("#EEEBFF"), Color("#C9C2FF"), 22)
		var pgh := HBoxContainer.new()
		pgh.add_theme_constant_override("separation", 14)
		pg.add_child(pgh)
		pgh.add_child(PhoneUI.badge("search", UIKit.PURPLE, 60))
		var pgv := VBoxContainer.new()
		pgv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		pgv.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		pgh.add_child(pgv)
		pgv.add_child(UIKit.label("Sumber diperiksa: %d dari %d" % [done, total], 28, UIKit.PURPLE_DARK, HORIZONTAL_ALIGNMENT_LEFT, true))
		pgv.add_child(UIKit.label("Periksa minimal %d hal di tiap sumber" % EXAMINE_MIN, 22, Color("#6B6395"), HORIZONTAL_ALIGNMENT_LEFT, true))
		v.add_child(pg)
		if done >= total:
			var cb := UIKit.button("Bandingkan sumber", "yellow", 32, Vector2(0, 80))
			cb.pressed.connect(_show_compare)
			v.add_child(cb)
	var first_open: Control = null
	for r in d.get("results", []):
		var card := Panel.new()
		card.custom_minimum_size = Vector2(685, 230)
		card.add_theme_stylebox_override("panel", UIKit.box(Color.WHITE, 24, UIKit.BLUE_LIGHT, 3, true))
		card.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		var t := UIKit.label(String(r["title"]), 32, UIKit.BLUE_DARK, HORIZONTAL_ALIGNMENT_LEFT, true)
		t.position = Vector2(22, 12)
		t.size = Vector2(640, 90)
		card.add_child(t)
		# Ikon situs (netral, tidak membocorkan mana yang tepercaya) di depan alamat.
		var fav := AssetLib.rect("hud/btn_search", Vector2(34, 34))
		fav.position = Vector2(22, 100)
		card.add_child(fav)
		var u := UIKit.label(String(r["url"]), 24, Color("#2E8B57"))
		u.position = Vector2(64, 100)
		u.size = Vector2(598, 34)
		u.clip_text = true
		card.add_child(u)
		var sn := UIKit.label(String(r["snippet"]), 26, Color("#55657A"), HORIZONTAL_ALIGNMENT_LEFT, true)
		sn.position = Vector2(22, 136)
		sn.size = Vector2(640, 80)
		card.add_child(sn)
		if phone.browser_viewed_ids.has(String(r["id"])):
			var checked: bool = phone.browser_examined_ids.has(String(r["id"]))
			var vd: Control = PhoneUI.chip("Diperiksa" if checked else "Dibuka", UIKit.GREEN if checked else UIKit.BLUE, 20)
			vd.position = Vector2(530, 184)
			card.add_child(vd)
		var rid := String(r["id"])
		card.gui_input.connect(func(ev: InputEvent):
			if ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT:
				AudioManager.play_sfx("click")
				_show_page(rid)
		)
		if first_open == null and _has_checks() and not phone.browser_examined_ids.has(rid):
			first_open = card
		card.mouse_entered.connect(func(): card.modulate = Color(1.03, 1.03, 1.08))
		card.mouse_exited.connect(func(): card.modulate = Color.WHITE)
		v.add_child(card)
	# Petunjuk visual: tangan menunjuk kartu pertama yang belum diperiksa (hilang saat diklik).
	if first_open != null and is_inside_tree():
		TutorialHint.show_on(self, first_open, {"style": "hand"})


func _show_page(id: String) -> void:
	var r: Dictionary = {}
	for x in _data().get("results", []):
		if String(x["id"]) == id:
			r = x
	if r.is_empty():
		return
	_mode = "page"
	_current_id = id
	var v := _reset(String(r["url"]))
	v.add_child(UIKit.label(String(r["title"]), 38, UIKit.INK, HORIZONTAL_ALIGNMENT_LEFT, true))
	if r.has("checks"):
		v.add_child(UIKit.label("Ketuk tiap baris untuk memeriksanya. Periksa minimal %d hal." % EXAMINE_MIN, 24, Color("#55657A"), HORIZONTAL_ALIGNMENT_LEFT, true))
		var prog := UIKit.label("", 26, UIKit.PURPLE_DARK, HORIZONTAL_ALIGNMENT_LEFT, true)
		v.add_child(prog)
		_update_progress(r, prog)
		for c in CRITERIA:
			var row := PanelContainer.new()
			v.add_child(row)
			_fill_row(row, r, String(c[0]), String(c[1]), prog)
		v.add_child(UIKit.label(String(r["body"]), 30, UIKit.INK, HORIZONTAL_ALIGNMENT_LEFT, true))
	else:
		var info := PanelContainer.new()
		info.add_theme_stylebox_override("panel", UIKit.box(Color("#EAF3FD"), 20, UIKit.BLUE_LIGHT, 2))
		var iv := VBoxContainer.new()
		info.add_child(iv)
		iv.add_theme_constant_override("separation", 10)
		iv.add_child(PhoneUI.bullet("Sumber: " + String(r["source"]), "app_browser", 27))
		iv.add_child(PhoneUI.bullet("Terbit: " + String(r["date"]), "book", 27))
		if r.has("domain_ok"):
			var dom_ok: bool = bool(r["domain_ok"])
			iv.add_child(PhoneUI.bullet("%s (%s)" % [String(r["url"]), "alamat resmi" if dom_ok else "mencurigakan"], "check" if dom_ok else "cross", 25))
		v.add_child(info)
		v.add_child(UIKit.label(String(r["body"]), 30, UIKit.INK, HORIZONTAL_ALIGNMENT_LEFT, true))
	if not phone.browser_viewed_ids.has(id):
		phone.browser_viewed_ids.append(id)
		phone.browser_viewed.emit(id)
	if bool(_data().get("allow_pick", false)) and not _compare_pending():
		var pick: Button = UIKit.icon_text_button("Tandai sumber paling tepercaya", "medal", "green", 28, Vector2(0, 84))
		pick.pressed.connect(func():
			phone.browser_picked.emit(id)
			pick.text = "Sudah ditandai"
			pick.disabled = true
		)
		v.add_child(pick)
	var back: Button = UIKit.icon_text_button("Kembali ke hasil", "arrow_left", "soft", 28, Vector2(0, 70))
	back.pressed.connect(_show_results)
	v.add_child(back)


## True bila level mewajibkan perbandingan sumber dan belum cukup perbandingan yang benar.
func _compare_pending() -> bool:
	var need: int = int(_data().get("compare_need", 0))
	return need > 0 and phone.browser_compare_ok.size() < need


func _update_progress(r: Dictionary, prog: Label) -> void:
	var id: String = String(r["id"])
	var n: int = (phone.browser_revealed.get(id, []) as Array).size()
	if phone.browser_examined_ids.has(id):
		prog.text = "Sumber ini sudah diperiksa (%d/%d hal). Buka sumber lain atau kembali." % [n, CRITERIA.size()]
	else:
		prog.text = "Diperiksa: %d / %d hal (butuh %d)" % [n, CRITERIA.size(), EXAMINE_MIN]


## Isi satu baris kriteria: tombol "ketuk untuk memeriksa" atau hasil pemeriksaannya.
func _fill_row(row: PanelContainer, r: Dictionary, key: String, label: String, prog: Label) -> void:
	UIKit.clear_children(row)
	var id: String = String(r["id"])
	var opened: bool = (phone.browser_revealed.get(id, []) as Array).has(key)
	var ok: bool = bool((r.get("checks", {}) as Dictionary).get(key, false))
	if not opened:
		row.add_theme_stylebox_override("panel", StyleBoxEmpty.new())
		var b := UIKit.button("%s: ketuk untuk memeriksa" % label, "white", 26, Vector2(0, 76))
		b.pressed.connect(func(): _reveal(r, key, label, row, prog))
		row.add_child(b)
		return
	row.add_theme_stylebox_override("panel", UIKit.box(Color("#E6F8EE") if ok else Color("#FDECEA"), 20, UIKit.GREEN if ok else UIKit.RED, 3))
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 4)
	row.add_child(box)
	box.add_child(UIKit.label("%s: %s" % [label, _value_of(r, key)], 26, UIKit.INK, HORIZONTAL_ALIGNMENT_LEFT, true))
	var why: String = String((r.get("why", {}) as Dictionary).get(key, ""))
	box.add_child(UIKit.label(("Jelas. " if ok else "Meragukan. ") + why, 24, Color("#1F7A4D") if ok else Color("#A8402A"), HORIZONTAL_ALIGNMENT_LEFT, true))


func _reveal(r: Dictionary, key: String, label: String, row: PanelContainer, prog: Label) -> void:
	var id: String = String(r["id"])
	if not phone.browser_revealed.has(id):
		phone.browser_revealed[id] = []
	var rev: Array = phone.browser_revealed[id]
	if not rev.has(key):
		rev.append(key)
	AudioManager.play_sfx("click")
	_fill_row(row, r, key, label, prog)
	if rev.size() >= EXAMINE_MIN and not phone.browser_examined_ids.has(id):
		phone.browser_examined_ids.append(id)
		phone.add_evidence("src_" + id, String(r.get("evidence", r.get("source", ""))))
		phone.browser_examined.emit(id)
	_update_progress(r, prog)


# ------------------------------------------------------------------ bandingkan sumber
func _show_compare() -> void:
	_mode = "compare"
	_pick_added = false
	var d := _data()
	var v := _reset("cariaja.web/bandingkan")
	_cmp_box = v
	var need: int = int(d.get("compare_need", 0))
	v.add_child(UIKit.label("Bandingkan Sumber", 38, UIKit.INK))
	v.add_child(UIKit.label("Pilih dua sumber, lihat perbedaannya, lalu tentukan mana yang lebih tepercaya. Perbandingan benar: %d / %d" % [mini(phone.browser_compare_ok.size(), need), need], 25, UIKit.PURPLE_DARK, HORIZONTAL_ALIGNMENT_LEFT, true))
	var chips := GridContainer.new()
	chips.columns = 2
	chips.add_theme_constant_override("h_separation", 12)
	chips.add_theme_constant_override("v_separation", 12)
	v.add_child(chips)
	for r in d.get("results", []):
		var rid: String = String(r["id"])
		var sel: bool = _cmp_sel.has(rid)
		var b := UIKit.button(_short(r), "yellow" if sel else "white", 24, Vector2(330, 74))
		b.pressed.connect(func():
			if _cmp_sel.has(rid):
				_cmp_sel.erase(rid)
			else:
				if _cmp_sel.size() >= 2:
					_cmp_sel.pop_front()
				_cmp_sel.append(rid)
			_show_compare()
		)
		chips.add_child(b)
	if _cmp_sel.size() < 2:
		v.add_child(UIKit.label("Ketuk dua sumber di atas.", 26, Color("#55657A"), HORIZONTAL_ALIGNMENT_LEFT, true))
		if not _compare_pending():
			_add_pick_section(v)
		return
	var ra: Dictionary = _result_by_id(String(_cmp_sel[0]))
	var rb: Dictionary = _result_by_id(String(_cmp_sel[1]))
	var grid := GridContainer.new()
	grid.columns = 3
	grid.add_theme_constant_override("h_separation", 8)
	grid.add_theme_constant_override("v_separation", 8)
	v.add_child(grid)
	grid.add_child(_cell("", 150, Color(0, 0, 0, 0), Color(0, 0, 0, 0), UIKit.INK))
	grid.add_child(_cell(_short(ra), 245, Color("#FFF3C4"), UIKit.YELLOW_DARK, UIKit.INK))
	grid.add_child(_cell(_short(rb), 245, Color("#FFF3C4"), UIKit.YELLOW_DARK, UIKit.INK))
	for c in CRITERIA:
		var k: String = String(c[0])
		grid.add_child(_cell(String(c[1]), 150, Color.WHITE, UIKit.BLUE_LIGHT, UIKit.BLUE_DARK))
		grid.add_child(_verdict_cell(ra, k))
		grid.add_child(_verdict_cell(rb, k))
	v.add_child(UIKit.label("Mana yang lebih tepercaya?", 30, UIKit.BLUE_DARK, HORIZONTAL_ALIGNMENT_LEFT, true))
	for rr in [ra, rb]:
		var res: Dictionary = rr
		var bt := UIKit.button(_short(res), "green", 28, Vector2(0, 78))
		bt.pressed.connect(func(): _decide(ra, rb, String(res["id"])))
		v.add_child(bt)
	_cmp_fb = UIKit.label("", 25, UIKit.INK, HORIZONTAL_ALIGNMENT_LEFT, true)
	v.add_child(_cmp_fb)
	if not _compare_pending():
		_add_pick_section(v)


func _cell(text: String, w: int, fill: Color, edge: Color, col: Color) -> PanelContainer:
	var p := PanelContainer.new()
	p.custom_minimum_size = Vector2(w, 64)
	p.add_theme_stylebox_override("panel", UIKit.box(fill, 14, edge, 2))
	var l := UIKit.label(text, 21, col, HORIZONTAL_ALIGNMENT_LEFT, true)
	l.custom_minimum_size = Vector2(w - 20, 0)
	p.add_child(l)
	return p


func _verdict_cell(r: Dictionary, key: String) -> PanelContainer:
	var ok: bool = bool((r.get("checks", {}) as Dictionary).get(key, false))
	var txt: String = "%s\n%s" % ["Jelas" if ok else "Meragukan", _value_of(r, key)]
	return _cell(txt, 245, Color("#E6F8EE") if ok else Color("#FDECEA"), UIKit.GREEN if ok else UIKit.RED, Color("#1F5E3E") if ok else Color("#8E2A24"))


func _decide(ra: Dictionary, rb: Dictionary, chosen: String) -> void:
	var pa: int = _passed(ra)
	var pb: int = _passed(rb)
	var hi: Dictionary = ra if pa >= pb else rb
	var lo: Dictionary = rb if pa >= pb else ra
	var correct: bool = chosen == String(hi["id"])
	var ids: Array = [String(ra["id"]), String(rb["id"])]
	ids.sort()
	var key: String = "%s|%s" % [String(ids[0]), String(ids[1])]
	if correct:
		AudioManager.play_sfx("correct")
		_cmp_fb.text = "Tepat! %s lolos %d dari 5 pemeriksaan, sedangkan %s hanya %d." % [_short(hi), maxi(pa, pb), _short(lo), mini(pa, pb)]
		_cmp_fb.add_theme_color_override("font_color", Color("#1F7A4D"))
		if not phone.browser_compare_ok.has(key):
			phone.browser_compare_ok.append(key)
	else:
		AudioManager.play_sfx("wrong")
		phone.browser_compare_wrong += 1
		_cmp_fb.text = "Belum tepat. Hitung baris yang bertanda Jelas di tabel: sumber yang lebih banyak lolos pemeriksaan lebih bisa dipercaya."
		_cmp_fb.add_theme_color_override("font_color", Color("#A8402A"))
	phone.browser_compared.emit(String(ra["id"]), String(rb["id"]), correct)
	if correct and not _compare_pending() and _cmp_box != null and is_instance_valid(_cmp_box):
		_add_pick_section(_cmp_box)


## Setelah cukup perbandingan benar: pemain menandai sumber paling tepercaya langsung dari layar ini.
func _add_pick_section(v: VBoxContainer) -> void:
	if _pick_added or not bool(_data().get("allow_pick", false)):
		return
	_pick_added = true
	v.add_child(UIKit.label("Perbandingan cukup! Sekarang tandai sumber yang PALING tepercaya:", 28, UIKit.BLUE_DARK, HORIZONTAL_ALIGNMENT_LEFT, true))
	for r in _data().get("results", []):
		var rid: String = String(r["id"])
		var pb := UIKit.button(_short(r), "yellow", 26, Vector2(0, 74))
		pb.pressed.connect(func():
			phone.browser_picked.emit(rid)
		)
		v.add_child(pb)
