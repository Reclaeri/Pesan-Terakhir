class_name ContactsApp
extends PhoneApp
## Contacts: daftar 6 kontak dengan kolom pencarian, profil singkat, dan tombol kirim pesan.

var _showing_profile: bool = false
var _list_box: VBoxContainer = null


func build() -> void:
	set_title("Contacts", "app_contacts")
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
	var sn: StyleBoxFlat = UIKit.box(Color.WHITE, 26, UIKit.BLUE_LIGHT, 3)
	sn.content_margin_left = 72
	var sf: StyleBoxFlat = UIKit.box(Color.WHITE, 26, UIKit.BLUE, 4)
	sf.content_margin_left = 72
	search.add_theme_stylebox_override("normal", sn)
	search.add_theme_stylebox_override("focus", sf)
	content.add_child(search)
	var sic: TextureRect = PhoneUI.icon_rect("search", 36)
	sic.position = Vector2(40, 30)
	sic.size = Vector2(36, 36)
	content.add_child(sic)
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
		_list_box.add_child(PhoneUI.empty("search", "Kontak tidak ditemukan", "Periksa ejaan namanya."))


func _contact_row(key: String) -> Control:
	var row := Panel.new()
	row.custom_minimum_size = Vector2(685, 120)
	row.add_theme_stylebox_override("panel", UIKit.box(Color.WHITE, 28, UIKit.BLUE_LIGHT, 3, true))
	row.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	var av := UIKit.avatar(key, 88)
	av.position = Vector2(20, 16)
	row.add_child(av)
	var nm := UIKit.label(DialogueManager.name_of(key), 32, UIKit.INK)
	nm.position = Vector2(126, 14)
	nm.size = Vector2(380, 44)
	nm.clip_text = true
	row.add_child(nm)
	var rl := UIKit.label(String(DialogueManager.role_of(key)), 24, Color("#6B7785"))
	rl.position = Vector2(126, 64)
	rl.size = Vector2(400, 38)
	rl.clip_text = true
	row.add_child(rl)
	if key == "raka":
		var me: Control = PhoneUI.chip("Kamu", UIKit.BLUE, 22)
		me.position = Vector2(500, 38)
		row.add_child(me)
	var ar: TextureRect = PhoneUI.icon_rect("arrow_right", 34)
	ar.position = Vector2(626, 43)
	ar.size = Vector2(34, 34)
	ar.modulate = Color(1, 1, 1, 0.7)
	row.add_child(ar)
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
	v.position = Vector2(30, 24)
	v.size = Vector2(665, 1100)
	v.add_theme_constant_override("separation", 18)
	content.add_child(v)
	# kartu profil: avatar besar, nama, peran
	var hero := PhoneUI.card(Color("#EEF1FF"), UIKit.BLUE_LIGHT, 32)
	var hv := VBoxContainer.new()
	hv.add_theme_constant_override("separation", 8)
	hero.add_child(hv)
	var c := CenterContainer.new()
	c.add_child(UIKit.avatar(key, 220))
	hv.add_child(c)
	hv.add_child(UIKit.label(DialogueManager.name_of(key), 46, UIKit.INK, HORIZONTAL_ALIGNMENT_CENTER))
	var rc := CenterContainer.new()
	rc.add_child(PhoneUI.chip(String(DialogueManager.role_of(key)) + (" (Kamu)" if key == "raka" else ""), UIKit.BLUE, 24))
	hv.add_child(rc)
	v.add_child(hero)
	if key == "raka":
		v.add_child(PhoneUI.bullet("Ini nomor kamu sendiri.", "ic_info"))
	else:
		var b: Button = UIKit.icon_text_button("Kirim Pesan", "app_chat", "yellow", 36, Vector2(0, 96))
		b.pressed.connect(func():
			var tid: String = phone.ensure_dm(key)
			phone.open_app("chat", {"thread": tid})
		)
		v.add_child(b)
		if key != "bu_rani":
			var info := UIKit.label("", 23, UIKit.BLUE_DARK, HORIZONTAL_ALIGNMENT_CENTER, true)
			var blk: Button = UIKit.icon_text_button("Blokir", "lock", "white", 28, Vector2(0, 88))
			var rep: Button = UIKit.icon_text_button("Laporkan", "megaphone", "soft", 28, Vector2(0, 88))
			blk.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			rep.size_flags_horizontal = Control.SIZE_EXPAND_FILL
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
			var row := HBoxContainer.new()
			row.add_theme_constant_override("separation", 14)
			row.add_child(blk)
			row.add_child(rep)
			v.add_child(row)
			v.add_child(info)
	phone.contact_opened.emit(key)


func _update_block_ui(key: String, blk: Button, info: Label) -> void:
	var on := bool(GameManager.blocked.get(key, false))
	blk.text = "Buka Blokir" if on else "Blokir"
	info.text = ("%s diblokir. Simpan bukti dan laporkan ke orang dewasa." % DialogueManager.name_of(key)) if on else "Blokir menghentikan pesan. Laporan memberi tahu orang dewasa."
