class_name ContactsApp
extends PhoneApp
## Contacts: daftar 6 kontak dengan kolom pencarian, profil singkat, dan tombol kirim pesan.

var _showing_profile: bool = false
var _list_box: VBoxContainer = null


func build() -> void:
	set_title("Contacts")
	_show_list()


func on_back() -> bool:
	if _showing_profile:
		_show_list()
		return true
	return false


func _show_list() -> void:
	_showing_profile = false
	UIKit.clear_children(content)
	var search := LineEdit.new()
	UIKit.style_input(search)
	search.placeholder_text = "Cari kontak..."
	search.clear_button_enabled = true
	search.position = Vector2(20, 12)
	search.size = Vector2(685, 72)
	search.add_theme_font_size_override("font_size", 30)
	search.add_theme_stylebox_override("normal", UIKit.box(Color.WHITE, 26, UIKit.BLUE_LIGHT, 3))
	search.add_theme_stylebox_override("focus", UIKit.box(Color.WHITE, 26, UIKit.BLUE, 4))
	content.add_child(search)
	var sb := scroll_box()
	var sc: ScrollContainer = sb[0]
	UIKit.full_rect(sc)
	sc.offset_top = 96.0
	content.add_child(sc)
	_list_box = sb[1]
	_fill_list("")
	search.text_changed.connect(func(t: String):
		_fill_list(t)
		phone.action_done.emit("contact_search")
	)


## Isi daftar kontak yang namanya cocok dengan kata pencarian (kosong = semua).
func _fill_list(query: String) -> void:
	UIKit.clear_children(_list_box)
	var q: String = query.strip_edges().to_lower()
	var shown: int = 0
	for key in DialogueManager.PLAYER_KEYS:
		if q != "" and not DialogueManager.name_of(key).to_lower().contains(q):
			continue
		shown += 1
		_list_box.add_child(_contact_row(key))
	if shown == 0:
		_list_box.add_child(UIKit.label("Tidak ada kontak bernama \"%s\". Periksa lagi ejaannya." % query.strip_edges(), 28, Color("#6B7785"), HORIZONTAL_ALIGNMENT_CENTER, true))


func _contact_row(key: String) -> Control:
	var row := Panel.new()
	row.custom_minimum_size = Vector2(685, 128)
	row.add_theme_stylebox_override("panel", UIKit.box(Color.WHITE, 26, UIKit.BLUE_LIGHT, 3, true))
	row.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	var av := UIKit.avatar(key, 92)
	av.position = Vector2(18, 18)
	row.add_child(av)
	var nm := UIKit.label(DialogueManager.name_of(key) + (" (Kamu)" if key == "raka" else ""), 34, UIKit.INK)
	nm.position = Vector2(130, 14)
	nm.size = Vector2(520, 46)
	row.add_child(nm)
	var rl := UIKit.label(String(DialogueManager.role_of(key)), 26, Color("#6B7785"))
	rl.position = Vector2(130, 68)
	rl.size = Vector2(520, 40)
	row.add_child(rl)
	row.gui_input.connect(func(ev: InputEvent):
		if ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT:
			AudioManager.play_sfx("click")
			_show_profile(key)
	)
	row.mouse_entered.connect(func(): row.modulate = Color(1.04, 1.04, 1.1))
	row.mouse_exited.connect(func(): row.modulate = Color.WHITE)
	return row


func _show_profile(key: String) -> void:
	_showing_profile = true
	UIKit.clear_children(content)
	var v := VBoxContainer.new()
	v.position = Vector2(30, 30)
	v.size = Vector2(665, 900)
	v.add_theme_constant_override("separation", 20)
	content.add_child(v)
	var c := CenterContainer.new()
	c.add_child(UIKit.avatar(key, 260))
	v.add_child(c)
	v.add_child(UIKit.label(DialogueManager.name_of(key), 52, UIKit.INK, HORIZONTAL_ALIGNMENT_CENTER))
	v.add_child(UIKit.label(String(DialogueManager.role_of(key)), 30, Color("#6B7785"), HORIZONTAL_ALIGNMENT_CENTER, true))
	if key == "raka":
		v.add_child(UIKit.label("Ini nomor kamu sendiri.", 28, UIKit.BLUE_DARK, HORIZONTAL_ALIGNMENT_CENTER, true))
	else:
		var b := UIKit.button("Kirim Pesan", "yellow", 36, Vector2(0, 92))
		b.pressed.connect(func():
			var tid: String = phone.ensure_dm(key)
			phone.open_app("chat", {"thread": tid})
		)
		v.add_child(b)
		if key != "bu_rani":
			var info := UIKit.label("", 26, UIKit.BLUE_DARK, HORIZONTAL_ALIGNMENT_CENTER, true)
			var blk := UIKit.button("", "white", 30, Vector2(0, 84))
			var rep := UIKit.button("Laporkan", "soft", 30, Vector2(0, 84))
			_update_block_ui(key, blk, info)
			blk.pressed.connect(func():
				GameManager.blocked[key] = not bool(GameManager.blocked.get(key, false))
				AudioManager.play_sfx("click")
				if bool(GameManager.blocked.get(key, false)):
					DigitalFootprintManager.record(LevelManager.current_level, "Blokir", "Memblokir kontak %s." % DialogueManager.name_of(key), 0)
					phone.action_done.emit("block_" + key)
				_update_block_ui(key, blk, info)
			)
			rep.pressed.connect(func(): phone.open_app("report"))
			v.add_child(blk)
			v.add_child(rep)
			v.add_child(info)
	phone.contact_opened.emit(key)


func _update_block_ui(key: String, blk: Button, info: Label) -> void:
	var on := bool(GameManager.blocked.get(key, false))
	blk.text = "Buka Blokir" if on else "Blokir"
	info.text = ("%s diblokir: pesannya tidak akan sampai. Tapi blokir saja belum cukup. Simpan bukti dan laporkan kepada orang dewasa." % DialogueManager.name_of(key)) if on else "Blokir menghentikan pesan dari kontak ini. Laporan memberi tahu orang dewasa agar masalahnya dibantu."
