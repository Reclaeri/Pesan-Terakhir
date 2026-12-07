class_name GalleryApp
extends PhoneApp
## Gallery: grid foto -> detail foto + informasi (metadata) + izin pemilik.

## Tinggi panel alat penyamar (aktivitas privasi Level 3) di bagian bawah layar Gallery.
const PRIV_BAR_H := 340
## Teks hasil per alat penyamar.
const TOOL_MASK := {"sensor": "**********  (disensor)", "blur": "~~~~~~~~~~  (diburamkan)", "pixel": "##########  (dipikselkan)", "hapus": "(info dihapus)"}
const TOOL_DONE := {"sensor": "tersensor, tidak terlihat", "blur": "diburamkan, tidak bisa dikenali", "pixel": "dipikselkan, tidak terbaca", "hapus": "dihapus, tidak terlihat"}

var _mode: String = "grid"
var _cur_id: String = ""
var _tool_btns: Dictionary = {}
var _count_label: Label = null
var _fb_label: Label = null
var _save_btn: Button = null


## Status awal aktivitas Privacy Editor di Gallery (disimpan di Smartphone.pending_activity["state"]).
static func make_privacy_state() -> Dictionary:
	return {"tool": "", "applied": {}, "mistakes": 0, "done": false, "feedback": {}}


const TOOL_NAMES := {"blur": "Blur", "pixel": "Pixelate", "sensor": "Sensor", "hapus": "Hapus info"}

var _canvas: PhotoCanvas = null


func build() -> void:
	set_title("Gallery", "app_gallery")
	_show_grid()
	# Aktivitas privasi sudah menunggu: langsung buka foto yang harus diperiksa.
	if _activity_photo() != "":
		_show_detail(_activity_photo())


func on_back() -> bool:
	if _mode == "detail":
		_show_grid()
		return true
	return false


func refresh_activity() -> void:
	if _mode == "detail" and _cur_id != "":
		_show_detail(_cur_id, false)
	elif _activity_photo() != "":
		_show_detail(_activity_photo())


## Aktivitas privasi (Level 3) berjalan untuk foto ini?
func _privacy_here(photo_id: String) -> bool:
	return _activity_photo() == photo_id and photo_id != ""


## Foto yang sedang menjadi sasaran aktivitas privasi/periksa ("privacy" Level 3, "inspect" Level 6), atau "".
func _activity_photo() -> String:
	if phone.is_activity("privacy") or phone.is_activity("inspect"):
		return String(phone.pending_activity["cfg"].get("photo", ""))
	return ""


func _show_grid() -> void:
	_mode = "grid"
	_cur_id = ""
	UIKit.clear_children(content)
	var photos: Array = phone.gallery_data.get("photos", [])
	if photos.is_empty():
		var ev := PhoneUI.empty("app_gallery", "Belum ada foto", "Foto akan muncul di sini.")
		ev.position = Vector2(20, 120)
		ev.size = Vector2(685, 500)
		content.add_child(ev)
		return
	var sb := scroll_box()
	var sc: ScrollContainer = sb[0]
	UIKit.full_rect(sc)
	content.add_child(sc)
	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 16)
	grid.add_theme_constant_override("v_separation", 16)
	sb[1].add_child(PhoneUI.hero("app_gallery", "Galeri Foto", "%d foto  |  ketuk untuk melihat" % photos.size(), Color("#D9487A")))
	sb[1].add_child(grid)
	for p in photos:
		var cell := Panel.new()
		cell.custom_minimum_size = Vector2(320, 332)
		cell.add_theme_stylebox_override("panel", UIKit.box(Color.WHITE, 22, UIKit.BLUE_LIGHT, 3, true))
		cell.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		# Latar pucat + foto utuh (tidak dipotong): foto berbentuk tinggi/lebar tetap terlihat seluruhnya.
		var thumb_bg := Panel.new()
		thumb_bg.add_theme_stylebox_override("panel", UIKit.box(UIKit.BLUE_PALE, 16))
		thumb_bg.position = Vector2(8, 8)
		thumb_bg.size = Vector2(304, 230)
		thumb_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
		cell.add_child(thumb_bg)
		var tr := UIKit.tex_rect(UIKit.load_tex(String(p["image"])), TextureRect.STRETCH_KEEP_ASPECT_CENTERED)
		tr.position = Vector2(12, 12)
		tr.size = Vector2(296, 222)
		cell.add_child(tr)
		# Judul boleh dua baris (tidak dipotong).
		var t := UIKit.label(String(p["title"]), 24, UIKit.INK, HORIZONTAL_ALIGNMENT_CENTER, true)
		t.position = Vector2(8, 244)
		t.size = Vector2(304, 80)
		t.max_lines_visible = 2
		t.mouse_filter = Control.MOUSE_FILTER_IGNORE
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


## Foto utuh untuk layar detail: tinggi mengikuti rasio asli foto (dibatasi), tidak ada bagian yang terpotong.
func _photo_view(path: String, width: float = 685.0) -> Control:
	var tex: Texture2D = UIKit.load_tex(path)
	var h: float = 400.0
	if tex != null and tex.get_width() > 0:
		h = clampf(width * float(tex.get_height()) / float(tex.get_width()), 240.0, 820.0)
	var frame := Panel.new()
	frame.add_theme_stylebox_override("panel", UIKit.box(UIKit.BLUE_PALE, 20, UIKit.BLUE_LIGHT, 3))
	frame.custom_minimum_size = Vector2(width, h)
	var img := UIKit.tex_rect(tex, TextureRect.STRETCH_KEEP_ASPECT_CENTERED)
	img.position = Vector2(4, 4)
	img.size = Vector2(width - 8.0, h - 8.0)
	frame.add_child(img)
	return frame


func _show_detail(id: String, announce: bool = true) -> void:
	var p: Dictionary = {}
	for x in phone.gallery_data.get("photos", []):
		if String(x["id"]) == id:
			p = x
	if p.is_empty():
		return
	_mode = "detail"
	_cur_id = id
	_tool_btns = {}
	_count_label = null
	_fb_label = null
	_save_btn = null
	UIKit.clear_children(content)
	# Foto dengan bagian interaktif (Level 3): periksa -> samarkan -> bandingkan, tanpa daftar teks info.
	if p.has("regions"):
		_show_region_detail(p, announce)
		return
	var editing: bool = _privacy_here(id)
	var sb := scroll_box()
	var sc: ScrollContainer = sb[0]
	UIKit.full_rect(sc)
	if editing:
		sc.offset_bottom = -float(PRIV_BAR_H)
	content.add_child(sc)
	var v: VBoxContainer = sb[1]
	v.add_child(_photo_view(String(p["image"])))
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
			var key := "%s|%s" % [id, String(it["label"])]
			if editing and (bool(it.get("sensitive", false)) or it.has("not_needed")):
				# Aktivitas Level 3: pakai alat yang dipilih di panel bawah, lalu ketuk Samarkan.
				var abtn := UIKit.button("Samarkan", "soft", 26, Vector2(170, 60))
				abtn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
				row.add_child(abtn)
				if phone.censored.has(key):
					_mask_tool(txt, abtn, String(phone.censored[key]))
				else:
					abtn.pressed.connect(func(): _apply_tool(it, key, txt, abtn))
			elif bool(it.get("sensitive", false)):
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
			if cmp_box.visible:
				# Isi ulang setiap dibuka agar sesuai dengan sensor terbaru.
				UIKit.clear_children(cmp_box)
				_fill_compare(cmp_box, p, id)
		)
		v.add_child(cmp_btn)
		v.add_child(cmp_box)
	if editing:
		_build_privacy_bar(p)
	if announce:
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
		var after := "Belum disensor, masih terlihat."
		if censored:
			after = "**********  (%s)" % String(TOOL_DONE.get(String(phone.censored[key]), "tersensor, tidak terlihat"))
		elif _privacy_here(id) and phone.pending_activity["state"]["applied"].has(key):
			after = "Efek %s belum cukup, informasinya masih terlihat." % String(phone.pending_activity["state"]["applied"][key])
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
	phone.censored[key] = "sensor"
	AudioManager.play_sfx("click")
	DigitalFootprintManager.record(LevelManager.current_level, "Privasi foto", "Menyensor informasi sensitif sebelum foto dibahas atau dibagikan.", 0)
	_mask(txt, btn)
	phone.photo_censored.emit(key)


func _mask(txt: Label, btn: Button) -> void:
	txt.text = "**********  (disensor)"
	txt.add_theme_color_override("font_color", UIKit.YELLOW_DARK)
	btn.text = "Tersensor"
	btn.disabled = true


# ------------------------------------------------------------------ aktivitas Privacy Editor (Level 3)
func _pstate() -> Dictionary:
	return phone.pending_activity["state"]


func _photo(id: String) -> Dictionary:
	for x in phone.gallery_data.get("photos", []):
		if String(x["id"]) == id:
			return x
	return {}


func _sensitive_total(p: Dictionary) -> int:
	var n: int = 0
	for it in p.get("info", []):
		if bool(it.get("sensitive", false)):
			n += 1
	return n


func _protected_count(p: Dictionary) -> int:
	var n: int = 0
	for it in p.get("info", []):
		if bool(it.get("sensitive", false)) and phone.censored.has("%s|%s" % [String(p["id"]), String(it["label"])]):
			n += 1
	return n


func _build_privacy_bar(p: Dictionary) -> void:
	var cfg: Dictionary = phone.pending_activity["cfg"]
	var st: Dictionary = _pstate()
	var bar := PanelContainer.new()
	bar.add_theme_stylebox_override("panel", UIKit.box(Color("#F3F1FF"), 0, Color("#8F9BF2"), 4))
	bar.position = Vector2(0, 1275 - PRIV_BAR_H)
	bar.size = Vector2(725, PRIV_BAR_H)
	content.add_child(bar)
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 8)
	bar.add_child(col)
	var tools := HBoxContainer.new()
	tools.add_theme_constant_override("separation", 8)
	col.add_child(tools)
	for t in cfg.get("tools", []):
		var tid: String = String(t["id"])
		var b := UIKit.button(String(t["name"]), "yellow" if String(st.get("tool", "")) == tid else "soft", 24, Vector2(0, 62))
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.pressed.connect(func(): _select_tool(tid))
		tools.add_child(b)
		_tool_btns[tid] = b
	_count_label = UIKit.label("", 26, UIKit.INK, HORIZONTAL_ALIGNMENT_LEFT, true)
	col.add_child(_count_label)
	_fb_label = UIKit.label("", 24, UIKit.INK, HORIZONTAL_ALIGNMENT_LEFT, true)
	_fb_label.custom_minimum_size = Vector2(0, 80)
	col.add_child(_fb_label)
	var btns := HBoxContainer.new()
	btns.add_theme_constant_override("separation", 10)
	col.add_child(btns)
	var reset := UIKit.button("Reset", "white", 26, Vector2(0, 66))
	reset.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	reset.pressed.connect(func(): _reset_privacy(p))
	btns.add_child(reset)
	_save_btn = UIKit.button("Selesai" if bool(st.get("done", false)) else "Simpan foto aman", "yellow", 26, Vector2(0, 66))
	_save_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_save_btn.pressed.connect(func(): _save_privacy(p))
	btns.add_child(_save_btn)
	if (st.get("feedback", {}) as Dictionary).is_empty():
		_fb_label.text = String(cfg.get("instruction", "Pilih alat, lalu ketuk Samarkan pada informasi pribadi di foto."))
	else:
		_show_fb(String(st["feedback"]["text"]), bool(st["feedback"]["good"]), false)
	_refresh_count(p)


func _show_fb(text: String, good: bool, remember: bool = true) -> void:
	if remember:
		_pstate()["feedback"] = {"text": text, "good": good}
		AudioManager.play_sfx("correct" if good else "wrong")
	if _fb_label != null and is_instance_valid(_fb_label):
		_fb_label.text = text
		_fb_label.add_theme_color_override("font_color", Color("#1F7A4D") if good else Color("#A8402A"))


func _refresh_count(p: Dictionary) -> void:
	if _count_label != null and is_instance_valid(_count_label):
		_count_label.text = "Informasi pribadi terlindungi: %d dari %d" % [_protected_count(p), _sensitive_total(p)]


func _select_tool(tid: String) -> void:
	_pstate()["tool"] = tid
	for k in _tool_btns:
		UIKit.style_button(_tool_btns[k], "yellow" if k == tid else "soft")


## Terapkan alat terpilih pada satu informasi foto. Aturannya sama dengan Privacy Editor lama:
## hanya alat yang tercantum di "ok" yang melindungi; bagian aman tidak perlu disamarkan.
func _apply_tool(it: Dictionary, key: String, txt: Label, btn: Button) -> void:
	if not _privacy_here(_cur_id) or bool(_pstate().get("done", false)):
		return
	var st: Dictionary = _pstate()
	var p: Dictionary = _photo(_cur_id)
	var tool: String = String(st.get("tool", ""))
	if tool == "":
		_show_fb("Pilih alat dulu: Blur, Pixelate, Sensor, atau Hapus info.", false)
		return
	if not bool(it.get("sensitive", false)):
		st["mistakes"] = int(st["mistakes"]) + 1
		_show_fb(String(it.get("not_needed", "Bagian ini tidak perlu disamarkan.")), false)
		return
	st["applied"][key] = tool
	var ok_tools: Array = it.get("ok", ["sensor"])
	if ok_tools.has(tool):
		phone.censored[key] = tool
		DigitalFootprintManager.record(LevelManager.current_level, "Privasi foto", "Menyamarkan %s sebelum foto dibagikan." % String(it.get("label", "bagian foto")), 0)
		_mask_tool(txt, btn, tool)
		phone.photo_censored.emit(key)
		_show_fb(String(it.get("good", "Informasi pribadi tersamarkan.")), true)
	else:
		phone.censored.erase(key)
		st["mistakes"] = int(st["mistakes"]) + 1
		txt.text = "%s\n(Efek %s belum cukup aman.)" % [String(it["text"]), tool]
		txt.add_theme_color_override("font_color", UIKit.YELLOW_DARK)
		_show_fb(String(it.get("weak", "Cara ini belum cukup aman.")), false)
	_refresh_count(p)


func _mask_tool(txt: Label, btn: Button, tool: String) -> void:
	txt.text = String(TOOL_MASK.get(tool, TOOL_MASK["sensor"]))
	txt.add_theme_color_override("font_color", UIKit.YELLOW_DARK)
	btn.text = "Tersamarkan"
	btn.disabled = true


func _reset_privacy(p: Dictionary) -> void:
	if not _privacy_here(_cur_id) or bool(_pstate().get("done", false)):
		return
	for it in p.get("info", []):
		phone.censored.erase("%s|%s" % [String(p["id"]), String(it["label"])])
	_pstate()["applied"] = {}
	_pstate()["feedback"] = {"text": "Semua efek dihapus. Coba lagi dengan alat yang lebih tepat.", "good": true}
	_show_detail(_cur_id, false)


## Simpan foto: harus semua informasi pribadi terlindungi. Tekan lagi (Selesai) untuk meneruskan hasil ke level.
func _save_privacy(p: Dictionary) -> void:
	if not _privacy_here(_cur_id):
		return
	var st: Dictionary = _pstate()
	if bool(st.get("done", false)):
		phone.finish_activity({"score": clampi(100 - 10 * int(st["mistakes"]), 40, 100), "mistakes": int(st["mistakes"]), "protected": _protected_count(p)})
		return
	if _protected_count(p) < _sensitive_total(p):
		st["mistakes"] = int(st["mistakes"]) + 1
		_show_fb("Masih ada informasi pribadi yang terlihat. Cari lagi: siapa, di mana, dan alamat.", false)
		return
	st["done"] = true
	_show_fb("Foto sudah aman untuk dibagikan. Selalu minta izin sebelum mengunggah foto orang lain!", true)
	if _save_btn != null and is_instance_valid(_save_btn):
		_save_btn.text = "Selesai"


# ------------------------------------------------------------------ foto interaktif (Level 3)
func _show_region_detail(p: Dictionary, announce: bool) -> void:
	var id: String = String(p["id"])
	var active: bool = _privacy_here(id)
	var st: Dictionary = _pstate() if active else {}
	var phase: String = String(st.get("phase", "view")) if active else "view"
	var sb := scroll_box()
	var sc: ScrollContainer = sb[0]
	UIKit.full_rect(sc)
	content.add_child(sc)
	var v: VBoxContainer = sb[1]
	v.add_child(UIKit.label(String(p["title"]), 30, UIKit.INK, HORIZONTAL_ALIGNMENT_LEFT, true))
	_canvas = PhotoCanvas.new()
	_canvas.mode = "edit" if phase == "edit" else ("inspect" if phase == "inspect" else "view")
	if p.has("canvas_bg"):
		_canvas.setup(null, p["regions"], Color(String(p["canvas_bg"])))
	else:
		_canvas.setup(UIKit.load_tex(String(p["image"])), p["regions"])
	_canvas.region_tapped.connect(func(rid: String): _on_region_tapped(p, rid))
	_canvas.region_dropped.connect(func(rid: String, tool: String): _on_region_dropped(p, rid, tool))
	v.add_child(_canvas)
	# Efek dan penanda yang sudah ada (foto "berubah" setelah diedit).
	for r in p["regions"]:
		var rid: String = String(r["id"])
		if active and (st["applied"] as Dictionary).has(rid):
			_canvas.apply_effect(rid, String(st["applied"][rid]))
		elif not active and phone.censored.has("%s|%s" % [id, rid]):
			_canvas.apply_effect(rid, String(phone.censored["%s|%s" % [id, rid]]))
		elif phase == "inspect" and (st["found"] as Dictionary).has(rid):
			_canvas.set_mark(rid, "found")
	if phase == "compare":
		_canvas.show_effects(bool(st.get("after", true)))
	v.add_child(_build_indicator(p, active, st, phase))
	_fb_label = UIKit.label("", 26, UIKit.INK, HORIZONTAL_ALIGNMENT_LEFT, true)
	v.add_child(_fb_label)
	if active and not (st["feedback"] as Dictionary).is_empty():
		_show_fb(String(st["feedback"]["text"]), bool(st["feedback"]["good"]), false)
	else:
		_fb_label.text = String(phone.pending_activity["cfg"].get("hint", _phase_hint(phase, active))) if (active and phase == "inspect") else _phase_hint(phase, active)
	if active:
		match phase:
			"inspect":
				_build_inspect_controls(p, st, v)
			"edit":
				_build_edit_controls(p, st, v)
			"compare":
				_build_compare_controls(p, st, v)
	if announce:
		phone.photo_opened.emit(id)


func _phase_hint(phase: String, active: bool) -> String:
	if not active:
		return "Foto ini sudah ada di galeri."
	match phase:
		"inspect":
			return "Ketuk bagian foto yang menunjukkan informasi pribadi. Ada 4 yang harus ditemukan!"
		"edit":
			return "Seret alat ke bagian foto, atau pilih alat lalu ketuk bagian foto. Jangan samarkan yang aman."
	return "Bandingkan foto sebelum dan sesudah diedit."


## Indikator 4 informasi pribadi: belum ketemu, ditemukan, atau terlindungi.
func _build_indicator(p: Dictionary, active: bool, st: Dictionary, phase: String) -> Control:
	var id: String = String(p["id"])
	# Grid 2 kolom: 4 kotak dalam satu baris lebarnya melebihi layar HP (teks minimal 28 px) dan terpotong.
	var row := GridContainer.new()
	row.columns = 2
	row.add_theme_constant_override("h_separation", 10)
	row.add_theme_constant_override("v_separation", 10)
	row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	for r in p["regions"]:
		if not bool(r.get("sensitive", false)):
			continue
		var rid: String = String(r["id"])
		var is_prot: bool = (active and (st["protected"] as Dictionary).has(rid)) or (not active and phone.censored.has("%s|%s" % [id, rid]))
		var is_found: bool = active and (st["found"] as Dictionary).has(rid)
		var fill: Color = Color("#F1F3F6")
		var edge: Color = UIKit.GRAY
		var status: String = "Belum ketemu"
		if is_prot:
			fill = Color("#E6F8EE")
			edge = UIKit.GREEN
			status = "Terlindungi"
		elif is_found:
			fill = Color("#FFF3C4")
			edge = UIKit.YELLOW_DARK
			status = "Ditemukan"
		var chip := PanelContainer.new()
		chip.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		chip.custom_minimum_size = Vector2(0, 84)
		chip.add_theme_stylebox_override("panel", UIKit.box(fill, 14, edge, 3))
		var cv := VBoxContainer.new()
		cv.add_theme_constant_override("separation", 0)
		chip.add_child(cv)
		var shown: String = String(r.get("label", "")) if (is_found or is_prot or phase != "inspect" or not active) else "???"
		cv.add_child(UIKit.label(shown, 20, UIKit.INK, HORIZONTAL_ALIGNMENT_CENTER, true))
		cv.add_child(UIKit.label(status, 18, Color("#55657A"), HORIZONTAL_ALIGNMENT_CENTER))
		row.add_child(chip)
	return row


func _build_inspect_controls(p: Dictionary, st: Dictionary, v: VBoxContainer) -> void:
	if PrivacyLogic.all_found(p, st):
		if bool(phone.pending_activity["cfg"].get("inspect_only", false)):
			var fin := UIKit.button("Lanjut", "yellow", 32, Vector2(0, 80))
			fin.pressed.connect(func(): phone.finish_activity(PrivacyLogic.result(p, st)))
			v.add_child(fin)
			return
		var go := UIKit.button("Lanjut: samarkan di editor", "yellow", 30, Vector2(0, 80))
		go.pressed.connect(func():
			st["phase"] = "edit"
			st["feedback"] = {}
			_show_detail(_cur_id, false)
		)
		v.add_child(go)


func _build_edit_controls(p: Dictionary, st: Dictionary, v: VBoxContainer) -> void:
	var cfg: Dictionary = phone.pending_activity["cfg"]
	v.add_child(UIKit.label("Alat penyamar (seret ke foto):", 26, UIKit.PURPLE_DARK))
	var tools := HBoxContainer.new()
	tools.add_theme_constant_override("separation", 8)
	v.add_child(tools)
	_tool_btns = {}
	for t in cfg.get("tools", []):
		var tid: String = String(t["id"])
		var chip := ToolChip.new()
		chip.tool_id = tid
		chip.text = String(t["name"])
		chip.custom_minimum_size = Vector2(0, 74)
		chip.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		chip.add_theme_font_size_override("font_size", 24)
		chip.focus_mode = Control.FOCUS_NONE
		chip.mouse_default_cursor_shape = Control.CURSOR_DRAG
		UIKit.style_button(chip, "yellow" if String(st.get("tool", "")) == tid else "soft")
		chip.pressed.connect(func(): _select_tool(tid))
		tools.add_child(chip)
		_tool_btns[tid] = chip
	var btns := HBoxContainer.new()
	btns.add_theme_constant_override("separation", 10)
	v.add_child(btns)
	var reset := UIKit.button("Reset", "white", 26, Vector2(0, 70))
	reset.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	reset.pressed.connect(func():
		PrivacyLogic.reset(st)
		for r in p["regions"]:
			phone.censored.erase("%s|%s" % [String(p["id"]), String(r["id"])])
		_show_detail(_cur_id, false)
	)
	btns.add_child(reset)
	var save := UIKit.button("Simpan foto aman", "yellow", 26, Vector2(0, 70))
	save.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	save.pressed.connect(func(): _save_region_edit(p, st))
	btns.add_child(save)


func _build_compare_controls(p: Dictionary, st: Dictionary, v: VBoxContainer) -> void:
	var after: bool = bool(st.get("after", true))
	var tg := HBoxContainer.new()
	tg.add_theme_constant_override("separation", 10)
	v.add_child(tg)
	var b_before := UIKit.button("Sebelum", "yellow" if not after else "soft", 28, Vector2(0, 70))
	b_before.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b_before.pressed.connect(func():
		st["after"] = false
		_show_detail(_cur_id, false)
	)
	tg.add_child(b_before)
	var b_after := UIKit.button("Sesudah", "yellow" if after else "soft", 28, Vector2(0, 70))
	b_after.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b_after.pressed.connect(func():
		st["after"] = true
		_show_detail(_cur_id, false)
	)
	tg.add_child(b_after)
	for r in p["regions"]:
		if not bool(r.get("sensitive", false)):
			continue
		var rid: String = String(r["id"])
		var tool: String = String((st["protected"] as Dictionary).get(rid, ""))
		var line := "%s: %s" % [String(r.get("label", "")), ("disamarkan dengan %s" % String(TOOL_NAMES.get(tool, tool))) if tool != "" else "masih terlihat"]
		v.add_child(UIKit.label(line, 24, UIKit.INK, HORIZONTAL_ALIGNMENT_LEFT, true))
	var go := UIKit.button("Lanjut", "yellow", 32, Vector2(0, 80))
	go.pressed.connect(func(): phone.finish_activity(PrivacyLogic.result(p, st)))
	v.add_child(go)


func _on_region_tapped(p: Dictionary, rid: String) -> void:
	if not _privacy_here(String(p["id"])):
		return
	var st: Dictionary = _pstate()
	match String(st["phase"]):
		"inspect":
			var cfg: Dictionary = phone.pending_activity["cfg"]
			var fresh: bool = PrivacyLogic.inspect_tap(p, st, rid, String(cfg.get("done_text", "Semua informasi pribadi sudah ketemu!")))
			if fresh:
				# Setiap petunjuk yang ditemukan masuk ke penghitung bukti (bila level memakainya).
				phone.add_evidence("shot_" + rid, String(PrivacyLogic.region(p, rid).get("label", "Petunjuk")))
			else:
				AudioManager.play_sfx("correct" if bool((st["feedback"] as Dictionary).get("good", true)) else "wrong")
			call_deferred("_show_detail", _cur_id, false)
		"edit":
			_apply_region(p, rid, String(st.get("tool", "")))


func _on_region_dropped(p: Dictionary, rid: String, tool: String) -> void:
	if not _privacy_here(String(p["id"])) or String(_pstate()["phase"]) != "edit":
		return
	_select_tool(tool)
	_apply_region(p, rid, tool)


func _apply_region(p: Dictionary, rid: String, tool: String) -> void:
	var st: Dictionary = _pstate()
	var ok: bool = PrivacyLogic.apply_tool(p, st, rid, tool)
	AudioManager.play_sfx("correct" if bool((st["feedback"] as Dictionary).get("good", true)) else "wrong")
	if ok:
		var key: String = "%s|%s" % [String(p["id"]), rid]
		phone.censored[key] = tool
		phone.photo_censored.emit(key)
	else:
		phone.censored.erase("%s|%s" % [String(p["id"]), rid])
	call_deferred("_show_detail", _cur_id, false)


func _save_region_edit(p: Dictionary, st: Dictionary) -> void:
	if not PrivacyLogic.all_protected(p, st):
		st["mistakes"] = int(st["mistakes"]) + 1
		st["feedback"] = {"text": "Masih ada informasi pribadi yang terlihat. Cek indikator di atas foto.", "good": false}
		AudioManager.play_sfx("wrong")
	else:
		st["phase"] = "compare"
		st["after"] = true
		st["feedback"] = {"text": "Foto sudah aman untuk dibagikan. Selalu minta izin sebelum mengunggah foto orang lain!", "good": true}
		AudioManager.play_sfx("correct")
	_show_detail(_cur_id, false)
