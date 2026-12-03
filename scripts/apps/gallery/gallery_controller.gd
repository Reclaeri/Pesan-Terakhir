class_name GalleryApp
extends PhoneApp
## Gallery: grid foto -> detail foto + informasi (metadata) + izin pemilik.

var _mode: String = "grid"


func build() -> void:
	set_title("Gallery")
	_show_grid()


func on_back() -> bool:
	if _mode == "detail":
		_show_grid()
		return true
	return false


func _show_grid() -> void:
	_mode = "grid"
	UIKit.clear_children(content)
	var photos: Array = phone.gallery_data.get("photos", [])
	if photos.is_empty():
		var l := UIKit.label("Belum ada foto.", 32, Color("#8A96A3"), HORIZONTAL_ALIGNMENT_CENTER, true)
		l.position = Vector2(20, 40)
		l.size = Vector2(685, 60)
		content.add_child(l)
		return
	var sb := scroll_box()
	var sc: ScrollContainer = sb[0]
	UIKit.full_rect(sc)
	content.add_child(sc)
	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 16)
	grid.add_theme_constant_override("v_separation", 16)
	sb[1].add_child(grid)
	for p in photos:
		var cell := Panel.new()
		cell.custom_minimum_size = Vector2(320, 300)
		cell.add_theme_stylebox_override("panel", UIKit.box(Color.WHITE, 22, UIKit.BLUE_LIGHT, 3, true))
		cell.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		var tr := UIKit.tex_rect(UIKit.load_tex(String(p["image"])), TextureRect.STRETCH_KEEP_ASPECT_COVERED)
		tr.position = Vector2(8, 8)
		tr.size = Vector2(304, 230)
		tr.clip_contents = true
		cell.add_child(tr)
		var t := UIKit.label(String(p["title"]), 24, UIKit.INK, HORIZONTAL_ALIGNMENT_CENTER)
		t.position = Vector2(8, 246)
		t.size = Vector2(304, 40)
		t.clip_text = true
		cell.add_child(t)
		var pid := String(p["id"])
		cell.gui_input.connect(func(ev: InputEvent):
			if ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT:
				AudioManager.play_sfx("click")
				_show_detail(pid)
		)
		cell.mouse_entered.connect(func(): cell.modulate = Color(1.04, 1.04, 1.08))
		cell.mouse_exited.connect(func(): cell.modulate = Color.WHITE)
		grid.add_child(cell)


func _show_detail(id: String) -> void:
	var p: Dictionary = {}
	for x in phone.gallery_data.get("photos", []):
		if String(x["id"]) == id:
			p = x
	if p.is_empty():
		return
	_mode = "detail"
	UIKit.clear_children(content)
	var sb := scroll_box()
	var sc: ScrollContainer = sb[0]
	UIKit.full_rect(sc)
	content.add_child(sc)
	var v: VBoxContainer = sb[1]
	var img := UIKit.tex_rect(UIKit.load_tex(String(p["image"])), TextureRect.STRETCH_KEEP_ASPECT_COVERED)
	img.custom_minimum_size = Vector2(685, 400)
	img.clip_contents = true
	v.add_child(img)
	v.add_child(UIKit.label(String(p["title"]), 36, UIKit.INK, HORIZONTAL_ALIGNMENT_LEFT, true))
	v.add_child(UIKit.label(String(p.get("date", "")), 26, Color("#6B7785")))
	var perm := PanelContainer.new()
	var granted: bool = bool(p.get("permission", false))
	perm.add_theme_stylebox_override("panel", UIKit.box(Color("#E6F6EC") if granted else Color("#FFF1D6"), 20, UIKit.GREEN if granted else UIKit.YELLOW_DARK, 3))
	perm.add_child(UIKit.label(String(p.get("permission_text", "Izin pemilik foto: belum ada")), 28, UIKit.INK, HORIZONTAL_ALIGNMENT_LEFT, true))
	v.add_child(perm)
	if p.has("info"):
		v.add_child(UIKit.label("Informasi dalam foto:", 30, UIKit.BLUE_DARK))
		for it in p["info"]:
			var pc := PanelContainer.new()
			pc.add_theme_stylebox_override("panel", UIKit.box(Color.WHITE, 18, UIKit.BLUE_LIGHT, 2))
			var row := HBoxContainer.new()
			row.add_theme_constant_override("separation", 16)
			pc.add_child(row)
			var iv := VBoxContainer.new()
			iv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			row.add_child(iv)
			iv.add_child(UIKit.label(String(it["label"]), 26, UIKit.BLUE_DARK))
			var txt := UIKit.label(String(it["text"]), 26, UIKit.INK, HORIZONTAL_ALIGNMENT_LEFT, true)
			iv.add_child(txt)
			if bool(it.get("sensitive", false)):
				var key := "%s|%s" % [id, String(it["label"])]
				var sbtn := UIKit.button("Sensor", "soft", 26, Vector2(150, 60))
				sbtn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
				row.add_child(sbtn)
				if phone.censored.has(key):
					_mask(txt, sbtn)
				else:
					sbtn.pressed.connect(func(): _censor(key, txt, sbtn))
			v.add_child(pc)
	if _has_sensitive(p):
		var cmp_box := VBoxContainer.new()
		cmp_box.visible = false
		cmp_box.add_theme_constant_override("separation", 12)
		var cmp_btn := UIKit.button("Bandingkan sebelum & sesudah sensor", "yellow", 26, Vector2(0, 64))
		cmp_btn.pressed.connect(func():
			cmp_box.visible = not cmp_box.visible
			if cmp_box.visible and cmp_box.get_child_count() == 0:
				_fill_compare(cmp_box, p, id)
		)
		v.add_child(cmp_btn)
		v.add_child(cmp_box)
	phone.photo_opened.emit(id)


func _has_sensitive(p: Dictionary) -> bool:
	for it in p.get("info", []):
		if bool(it.get("sensitive", false)):
			return true
	return false


## Isi kotak perbandingan: teks asli di satu sisi, keadaan setelah sensor di sisi lain.
func _fill_compare(box: VBoxContainer, p: Dictionary, id: String) -> void:
	for it in p.get("info", []):
		if not bool(it.get("sensitive", false)):
			continue
		var key := "%s|%s" % [id, String(it["label"])]
		var censored: bool = phone.censored.has(key)
		var after := "**********  (tersensor, tidak terlihat)" if censored else "Belum disensor, masih terlihat."
		var pc := PanelContainer.new()
		pc.add_theme_stylebox_override("panel", UIKit.box(Color.WHITE, 18, UIKit.BLUE_LIGHT, 2))
		var iv := VBoxContainer.new()
		pc.add_child(iv)
		iv.add_child(UIKit.label(String(it["label"]), 24, UIKit.BLUE_DARK))
		iv.add_child(UIKit.label("Sebelum: " + String(it["text"]), 24, UIKit.INK, HORIZONTAL_ALIGNMENT_LEFT, true))
		iv.add_child(UIKit.label("Sesudah: " + after, 24, UIKit.GREEN if censored else UIKit.YELLOW_DARK, HORIZONTAL_ALIGNMENT_LEFT, true))
		box.add_child(pc)


## Menyamarkan informasi sensitif (fitur sensor / blur sederhana).
func _censor(key: String, txt: Label, btn: Button) -> void:
	if phone.censored.has(key):
		return
	phone.censored[key] = true
	AudioManager.play_sfx("click")
	DigitalFootprintManager.record(LevelManager.current_level, "Privasi foto", "Menyensor informasi sensitif sebelum foto dibahas atau dibagikan.", 0)
	_mask(txt, btn)
	phone.photo_censored.emit(key)


func _mask(txt: Label, btn: Button) -> void:
	txt.text = "**********  (disensor)"
	txt.add_theme_color_override("font_color", UIKit.YELLOW_DARK)
	btn.text = "Tersensor"
	btn.disabled = true
