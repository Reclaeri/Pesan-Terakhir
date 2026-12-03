class_name BrowserApp
extends PhoneApp
## Browser simulasi (tanpa internet): beranda cari -> hasil -> halaman sumber.

var _mode: String = "home"
var _current_id: String = ""
var _url_label: Label
var _last_query: String = ""
var _search_edit: LineEdit
var _home_msg: Label
var _search_fail: int = 0


func build() -> void:
	set_title("Browser")
	_show_home()


func on_back() -> bool:
	if _mode == "page":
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
	bar.add_theme_stylebox_override("panel", UIKit.box(Color.WHITE, 22, UIKit.BLUE_LIGHT, 3))
	bar.position = Vector2(20, 12)
	bar.size = Vector2(685, 64)
	content.add_child(bar)
	_url_label = UIKit.label(url, 26, Color("#4D5E75"))
	_url_label.position = Vector2(20, 10)
	_url_label.size = Vector2(645, 44)
	_url_label.clip_text = true
	bar.add_child(_url_label)
	var sb := scroll_box()
	var sc: ScrollContainer = sb[0]
	sc.position = Vector2(0, 90)
	sc.size = Vector2(725, 1185)
	content.add_child(sc)
	return sb[1]


func _show_home() -> void:
	_mode = "home"
	var v := _reset("cariaja.web")
	var d := _data()
	var logo := UIKit.label("CariAja", 84, UIKit.BLUE_DARK, HORIZONTAL_ALIGNMENT_CENTER)
	v.add_child(logo)
	if bool(d.get("typed", false)):
		_build_typed_home(v, d)
		return
	var q := String(d.get("query", ""))
	if q == "":
		v.add_child(UIKit.label("Belum ada yang perlu dicari saat ini.", 30, Color("#6B7785"), HORIZONTAL_ALIGNMENT_CENTER, true))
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
	v.add_child(UIKit.label(String(d.get("hint", "Periksa beberapa sumber sebelum percaya.")), 28, Color("#6B7785"), HORIZONTAL_ALIGNMENT_CENTER, true))


## Beranda untuk pencarian yang diketik sendiri oleh pemain.
func _build_typed_home(v: VBoxContainer, d: Dictionary) -> void:
	v.add_child(UIKit.label(String(d.get("task", "Ketik kata kunci pencarianmu sendiri.")), 28, UIKit.INK, HORIZONTAL_ALIGNMENT_LEFT, true))
	_search_edit = LineEdit.new()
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
	v.add_child(UIKit.label("Hasil untuk: " + shown_q, 30, UIKit.INK, HORIZONTAL_ALIGNMENT_LEFT, true))
	for r in d.get("results", []):
		var card := Panel.new()
		card.custom_minimum_size = Vector2(685, 230)
		card.add_theme_stylebox_override("panel", UIKit.box(Color.WHITE, 24, UIKit.BLUE_LIGHT, 3, true))
		card.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		var t := UIKit.label(String(r["title"]), 32, UIKit.BLUE_DARK, HORIZONTAL_ALIGNMENT_LEFT, true)
		t.position = Vector2(22, 12)
		t.size = Vector2(640, 90)
		card.add_child(t)
		var u := UIKit.label(String(r["url"]), 24, Color("#2E8B57"))
		u.position = Vector2(22, 100)
		u.size = Vector2(640, 34)
		u.clip_text = true
		card.add_child(u)
		var sn := UIKit.label(String(r["snippet"]), 26, Color("#55657A"), HORIZONTAL_ALIGNMENT_LEFT, true)
		sn.position = Vector2(22, 136)
		sn.size = Vector2(640, 80)
		card.add_child(sn)
		if phone.browser_viewed_ids.has(String(r["id"])):
			var vd := UIKit.label("Sudah dibuka", 22, UIKit.GREEN, HORIZONTAL_ALIGNMENT_RIGHT)
			vd.position = Vector2(480, 196)
			vd.size = Vector2(190, 30)
			card.add_child(vd)
		var rid := String(r["id"])
		card.gui_input.connect(func(ev: InputEvent):
			if ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT:
				AudioManager.play_sfx("click")
				_show_page(rid)
		)
		card.mouse_entered.connect(func(): card.modulate = Color(1.03, 1.03, 1.08))
		card.mouse_exited.connect(func(): card.modulate = Color.WHITE)
		v.add_child(card)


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
	var info := PanelContainer.new()
	info.add_theme_stylebox_override("panel", UIKit.box(Color("#EAF3FD"), 20, UIKit.BLUE_LIGHT, 2))
	var iv := VBoxContainer.new()
	info.add_child(iv)
	iv.add_child(UIKit.label("Sumber: " + String(r["source"]), 28, UIKit.INK, HORIZONTAL_ALIGNMENT_LEFT, true))
	iv.add_child(UIKit.label("Tanggal terbit: " + String(r["date"]), 28, UIKit.INK, HORIZONTAL_ALIGNMENT_LEFT, true))
	if r.has("domain_ok"):
		var dom_ok: bool = bool(r["domain_ok"])
		iv.add_child(UIKit.label("Cek alamat situs: %s (%s)" % [String(r["url"]), "alamat resmi" if dom_ok else "mencurigakan"], 26, UIKit.GREEN if dom_ok else UIKit.RED, HORIZONTAL_ALIGNMENT_LEFT, true))
	v.add_child(info)
	v.add_child(UIKit.label(String(r["body"]), 30, UIKit.INK, HORIZONTAL_ALIGNMENT_LEFT, true))
	if not phone.browser_viewed_ids.has(id):
		phone.browser_viewed_ids.append(id)
		phone.browser_viewed.emit(id)
	if bool(_data().get("allow_pick", false)):
		var pick := UIKit.button("Tandai sebagai sumber paling tepercaya", "green", 28, Vector2(0, 84))
		pick.pressed.connect(func():
			phone.browser_picked.emit(id)
			pick.text = "Sudah ditandai"
			pick.disabled = true
		)
		v.add_child(pick)
	var back := UIKit.button("Kembali ke hasil", "soft", 28, Vector2(0, 70))
	back.pressed.connect(_show_results)
	v.add_child(back)
