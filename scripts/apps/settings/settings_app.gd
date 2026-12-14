class_name SettingsApp
extends PhoneApp
## Pengaturan HP: volume musik, volume efek suara, privasi foto.


## Langkah keamanan akun (Level 6). good: langkah yang benar harus dinyalakan; yang salah dijelaskan lalu kembali mati.
const SEC_ITEMS := [
	{"id": "privat", "text": "Aktifkan akun privat", "good": true, "why": "Akun privat membatasi siapa yang bisa melihat profil Bima."},
	{"id": "sandi", "text": "Ganti kata sandi dengan yang baru dan kuat", "good": true, "why": "Kata sandi baru melindungi akun dari orang yang sudah terlanjur tahu."},
	{"id": "nomor", "text": "Sembunyikan nomor HP dari profil publik", "good": true, "why": "Nomor HP tidak boleh terlihat semua orang."},
	{"id": "bagi_sandi", "text": "Bagikan kata sandi ke teman dekat supaya dibantu", "good": false, "why": "Kata sandi tidak boleh dibagikan, bahkan ke teman dekat."},
	{"id": "terima_asing", "text": "Terima semua permintaan pertemanan dari akun asing", "good": false, "why": "Akun asing bisa menyalahgunakan datamu. Jangan diterima."},
]

var _sec_meter: Label = null
var _sec_fill: ColorRect = null
var _sec_fb: Label = null
var _sec_done: Button = null


static func make_security_state() -> Dictionary:
	return {"on": {}, "mistakes": 0, "done": false}


func refresh_activity() -> void:
	UIKit.clear_children(content)
	build()


func build() -> void:
	set_title("Settings", "app_settings")
	if phone.is_activity("security"):
		_build_security()
		return
	var sb := scroll_box()
	var sc: ScrollContainer = sb[0]
	UIKit.full_rect(sc)
	content.add_child(sc)
	var v: VBoxContainer = sb[1]
	v.add_child(_slider_card("Volume musik", AudioManager.music_volume, func(x: float):
		AudioManager.set_music_volume(x)
		SaveManager.save_settings_only()
	))
	v.add_child(_slider_card("Volume efek suara", AudioManager.sfx_volume, func(x: float):
		AudioManager.set_sfx_volume(x)
		SaveManager.save_settings_only()
	))
	var card := PanelContainer.new()
	card.add_theme_stylebox_override("panel", UIKit.box(Color.WHITE, 24, UIKit.BLUE_LIGHT, 3, true))
	var cv := VBoxContainer.new()
	cv.add_theme_constant_override("separation", 12)
	card.add_child(cv)
	var security_head := HBoxContainer.new()
	security_head.add_theme_constant_override("separation", 14)
	var lock := UIKit.tex_rect(UIKit.load_tex("res://assets/ui/padlock_security.png"), TextureRect.STRETCH_KEEP_ASPECT_CENTERED)
	lock.custom_minimum_size = Vector2(68, 68)
	security_head.add_child(lock)
	security_head.add_child(UIKit.label("Privasi foto dan keamanan", 30, UIKit.INK, HORIZONTAL_ALIGNMENT_LEFT, true))
	cv.add_child(security_head)
	cv.add_child(UIKit.label("Siapa yang boleh melihat fotoku?", 28, UIKit.BLUE_DARK, HORIZONTAL_ALIGNMENT_LEFT, true))
	# Tiga pilihan: Publik, Teman dekat, Hanya saya. Banner di bawahnya berubah warna mengikuti pilihan.
	var banner := PanelContainer.new()
	var bl := UIKit.label("", 24, UIKit.INK, HORIZONTAL_ALIGNMENT_LEFT, true)
	banner.add_child(bl)
	var opts := HBoxContainer.new()
	opts.add_theme_constant_override("separation", 10)
	cv.add_child(opts)
	cv.add_child(banner)
	var tiles: Dictionary = {}
	var refresh := func():
		var cur: String = GameManager.photo_privacy
		for k in tiles:
			var on: bool = String(k) == cur
			var tint: Color = UIKit.RED if k == "semua" else (UIKit.BLUE if k == "teman" else UIKit.GREEN)
			(tiles[k] as PanelContainer).add_theme_stylebox_override("panel", UIKit.box(tint.lightened(0.8) if on else Color("#F3F6FF"), 22, tint if on else UIKit.BLUE_LIGHT, 4 if on else 2))
		match cur:
			"saya":
				bl.text = "Aman! Hanya kamu yang bisa melihat foto."
				bl.add_theme_color_override("font_color", Color("#1F7A4D"))
				banner.add_theme_stylebox_override("panel", UIKit.box(Color("#E6F6EC"), 18, UIKit.GREEN, 3))
			"teman":
				bl.text = "Hanya teman pilihanmu yang bisa melihat foto."
				bl.add_theme_color_override("font_color", Color("#1F4FB0"))
				banner.add_theme_stylebox_override("panel", UIKit.box(Color("#EAF3FD"), 18, UIKit.BLUE_LIGHT, 3))
			_:
				bl.text = "Berisiko! Semua orang bisa melihat fotomu."
				bl.add_theme_color_override("font_color", Color("#A8402A"))
				banner.add_theme_stylebox_override("panel", UIKit.box(Color("#FFF1D6"), 18, UIKit.YELLOW_DARK, 3))
	var choose := func(key: String):
		if GameManager.photo_privacy == key:
			return
		GameManager.photo_privacy = key
		AudioManager.play_sfx("correct" if key == "saya" else ("click" if key == "teman" else "wrong"))
		refresh.call()
		UIKit.pop_in(banner, 0.2)
		var picked: Control = tiles[key]
		picked.pivot_offset = picked.size / 2.0
		var ptw := picked.create_tween()
		ptw.tween_property(picked, "scale", Vector2(1.08, 1.08), 0.1)
		ptw.tween_property(picked, "scale", Vector2.ONE, 0.16)
		if key == "saya":
			# Pengaturan yang benar: bintang memancar + gembok membesar sebentar.
			RewardFX.star_burst(self, picked.get_global_rect().get_center(), 6, 90.0)
		phone.setting_changed.emit("photo_privacy", key)
	for m in [["semua", "Publik", "globe"], ["teman", "Teman", "users"], ["saya", "Hanya saya", "lock"]]:
		var key: String = String(m[0])
		var tile := PanelContainer.new()
		tile.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		tile.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		var tv := VBoxContainer.new()
		tv.mouse_filter = Control.MOUSE_FILTER_IGNORE
		tv.add_theme_constant_override("separation", 4)
		tile.add_child(tv)
		var cc := CenterContainer.new()
		cc.mouse_filter = Control.MOUSE_FILTER_IGNORE
		cc.add_child(_privacy_icon(String(m[2])))
		tv.add_child(cc)
		tv.add_child(UIKit.label(String(m[1]), 22, UIKit.INK, HORIZONTAL_ALIGNMENT_CENTER))
		tile.gui_input.connect(func(ev: InputEvent):
			if ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT:
				choose.call(key)
		)
		opts.add_child(tile)
		tiles[key] = tile
	refresh.call()
	v.add_child(card)


## Ikon pilihan privasi: Publik = globe, Teman = users, Hanya saya = lock (gembok perisai).
func _privacy_icon(kind: String) -> Control:
	match kind:
		"globe":
			var g := GlobeIcon.new()
			g.custom_minimum_size = Vector2(84, 84)
			return g
		"users":
			return AssetLib.rect("notif/ic_teman", Vector2(84, 84))
		_:
			return AssetLib.rect("rewards/shield_lock", Vector2(84, 84))


func _slider_card(title: String, value: float, on_change: Callable) -> Control:
	var card := PhoneUI.card(Color.WHITE, UIKit.BLUE_LIGHT, 24)
	var cv := VBoxContainer.new()
	cv.add_theme_constant_override("separation", 10)
	card.add_child(cv)
	var top := HBoxContainer.new()
	top.add_theme_constant_override("separation", 14)
	cv.add_child(top)
	top.add_child(PhoneUI.badge("ic_music" if title.to_lower().contains("musik") else "ic_sound", UIKit.BLUE, 60))
	var tl := UIKit.label(title, 30, UIKit.INK, HORIZONTAL_ALIGNMENT_LEFT, true)
	tl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	top.add_child(tl)
	var pct := UIKit.label("%d%%" % int(round(value * 100.0)), 30, UIKit.BLUE_DARK, HORIZONTAL_ALIGNMENT_RIGHT)
	pct.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	top.add_child(pct)
	var s := HSlider.new()
	s.min_value = 0.0
	s.max_value = 1.0
	s.step = 0.05
	s.value = value
	s.custom_minimum_size = Vector2(0, 50)
	s.value_changed.connect(func(x: float):
		pct.text = "%d%%" % int(round(x * 100.0))
		on_change.call(x)
	)
	cv.add_child(s)
	return card


# ------------------------------------------------------------------ keamanan akun (Level 6)
func _sec_good_total() -> int:
	var n: int = 0
	for it in SEC_ITEMS:
		if bool(it["good"]):
			n += 1
	return n


func _build_security() -> void:
	var st: Dictionary = phone.pending_activity["state"]
	var sb := scroll_box()
	var sc: ScrollContainer = sb[0]
	UIKit.full_rect(sc)
	content.add_child(sc)
	var v: VBoxContainer = sb[1]
	v.add_child(UIKit.label("Keamanan akun Bima", 36, UIKit.INK))
	v.add_child(UIKit.label("Geser sakelar untuk langkah yang tepat. Hati-hati, ada langkah yang justru berbahaya.", 25, Color("#55657A"), HORIZONTAL_ALIGNMENT_LEFT, true))
	var meter := PanelContainer.new()
	meter.add_theme_stylebox_override("panel", UIKit.box(Color.WHITE, 22, UIKit.BLUE_LIGHT, 3, true))
	var mv := VBoxContainer.new()
	mv.add_theme_constant_override("separation", 8)
	meter.add_child(mv)
	_sec_meter = UIKit.label("", 28, UIKit.INK, HORIZONTAL_ALIGNMENT_LEFT, true)
	mv.add_child(_sec_meter)
	var track := Panel.new()
	track.custom_minimum_size = Vector2(0, 28)
	track.add_theme_stylebox_override("panel", UIKit.box(Color("#E3E8EF"), 14, Color("#E3E8EF"), 0))
	mv.add_child(track)
	_sec_fill = ColorRect.new()
	_sec_fill.position = Vector2.ZERO
	_sec_fill.size = Vector2(0, 28)
	track.add_child(_sec_fill)
	v.add_child(meter)
	for it in SEC_ITEMS:
		var item: Dictionary = it
		var row := PanelContainer.new()
		row.add_theme_stylebox_override("panel", UIKit.box(Color.WHITE, 20, UIKit.BLUE_LIGHT, 2))
		var h := HBoxContainer.new()
		h.add_theme_constant_override("separation", 14)
		row.add_child(h)
		var lb := UIKit.label(String(item["text"]), 26, UIKit.INK, HORIZONTAL_ALIGNMENT_LEFT, true)
		lb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		h.add_child(lb)
		var sw := ToggleSwitch.new()
		sw.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		h.add_child(sw)
		sw.set_on((st["on"] as Dictionary).has(String(item["id"])))
		sw.toggled.connect(func(on: bool): _sec_toggle(item, sw, on))
		v.add_child(row)
	_sec_fb = UIKit.label("", 26, UIKit.INK, HORIZONTAL_ALIGNMENT_LEFT, true)
	v.add_child(_sec_fb)
	_sec_done = UIKit.button("Selesai", "yellow", 32, Vector2(0, 80))
	_sec_done.visible = bool(st["done"])
	_sec_done.pressed.connect(func(): phone.finish_activity({"score": clampi(100 - 15 * int(st["mistakes"]), 40, 100), "mistakes": int(st["mistakes"])}))
	v.add_child(_sec_done)
	_sec_update()


func _sec_toggle(item: Dictionary, sw: ToggleSwitch, on: bool) -> void:
	var st: Dictionary = phone.pending_activity["state"]
	var id: String = String(item["id"])
	if bool(st["done"]):
		sw.set_on(not on, true)
		return
	if not bool(item["good"]):
		if on:
			st["mistakes"] = int(st["mistakes"]) + 1
			_sec_say(String(item["why"]), false)
			AudioManager.play_sfx("wrong")
			get_tree().create_timer(0.6).timeout.connect(func():
				if is_instance_valid(sw):
					sw.set_on(false, true)
			)
		return
	if on:
		(st["on"] as Dictionary)[id] = true
		_sec_say(String(item["why"]), true)
		AudioManager.play_sfx("correct")
	else:
		(st["on"] as Dictionary).erase(id)
		_sec_say("Langkah ini dimatikan lagi. Nyalakan supaya akun lebih aman.", false)
	if (st["on"] as Dictionary).size() >= _sec_good_total():
		st["done"] = true
		_sec_say("Akun Bima kini jauh lebih aman: sebelumnya Rendah, sekarang Tinggi.", true)
		if _sec_done != null:
			_sec_done.visible = true
	_sec_update()


func _sec_say(text: String, good: bool) -> void:
	if _sec_fb != null and is_instance_valid(_sec_fb):
		_sec_fb.text = text
		_sec_fb.add_theme_color_override("font_color", Color("#1F7A4D") if good else Color("#A8402A"))


func _sec_update() -> void:
	var st: Dictionary = phone.pending_activity["state"]
	var n: int = (st["on"] as Dictionary).size()
	var total: int = _sec_good_total()
	var level: String = "Rendah"
	var col: Color = UIKit.RED
	if n >= total:
		level = "Tinggi"
		col = UIKit.GREEN
	elif n >= 1:
		level = "Sedang"
		col = UIKit.YELLOW_DARK
	if _sec_meter != null and is_instance_valid(_sec_meter):
		_sec_meter.text = "Tingkat keamanan: %s (%d/%d)   |   Sebelum: Rendah (0/%d)" % [level, n, total, total]
	if _sec_fill != null and is_instance_valid(_sec_fill):
		_sec_fill.color = col
		var w: float = (_sec_fill.get_parent() as Control).size.x
		if w <= 1.0:
			w = 600.0
		_sec_fill.size.x = w * float(n) / float(total)
