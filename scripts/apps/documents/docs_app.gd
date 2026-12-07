class_name DocsApp
extends PhoneApp
## Dokumen: melihat dokumen kelompok dan (Level 5) mengelola workspace kelompok dengan drag and drop.

const ACCESS_NAMES := ["Tanpa akses", "Lihat", "Editor"]
const PROGRESS_NAMES := ["Belum dimulai", "Sedang dikerjakan", "Selesai"]
const PHASE_NAMES := ["1 Anggota", "2 Tugas", "3 Hasil"]
## Tinggi panel umpan balik + tombol lanjut (aktivitas kolaborasi Level 5) di bagian bawah layar Dokumen.
const BAR_H := 290
const TABS_H := 84

var _sc: ScrollContainer = null
var _last_fb: String = ""


func build() -> void:
	set_title("Dokumen", "app_docs")
	_render()


func refresh_activity() -> void:
	_render()


func _render() -> void:
	if phone.is_activity("workspace"):
		_render_activity()
	else:
		_render_view()


# ------------------------------------------------------------------ tampilan dokumen biasa
## Hasil kerja kelompok yang sudah tersimpan (GameManager.doc_state).
func _render_view() -> void:
	_sc = null
	UIKit.clear_children(content)
	var sb := scroll_box()
	var sc: ScrollContainer = sb[0]
	UIKit.full_rect(sc)
	content.add_child(sc)
	var v: VBoxContainer = sb[1]
	var st: Dictionary = GameManager.doc_state
	if st.is_empty():
		v.add_child(PhoneUI.hero("app_docs", "Dokumen", "Tugas dan kerja kelompok", Color("#3C7DD9")))
		v.add_child(PhoneUI.empty("app_docs", "Belum ada dokumen kelompok", "Dokumen muncul saat ada tugas kelompok."))
		return
	var tasks: Array = st.get("tasks", [])
	var members: Array = st.get("members", [])
	v.add_child(PhoneUI.hero("app_docs", String(st.get("project", "Proyek Kelompok")), "%d tugas  |  %d anggota" % [tasks.size(), members.size()], Color("#3C7DD9")))
	v.add_child(UIKit.label("Tugas kelompok", 30, UIKit.BLUE_DARK))
	var assign: Dictionary = st.get("assign", {})
	for t in tasks:
		var holder := String(assign.get(String(t["id"]), ""))
		var pc := PhoneUI.card(Color.WHITE, UIKit.BLUE_LIGHT)
		var h := HBoxContainer.new()
		h.add_theme_constant_override("separation", 16)
		pc.add_child(h)
		if holder != "":
			var av: Control = UIKit.avatar(holder, 68)
			av.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
			h.add_child(av)
		else:
			h.add_child(PhoneUI.badge("star_small", UIKit.GRAY, 68))
		var col := VBoxContainer.new()
		col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		col.add_theme_constant_override("separation", 8)
		h.add_child(col)
		col.add_child(UIKit.label(String(t["title"]), 26, UIKit.INK, HORIZONTAL_ALIGNMENT_LEFT, true))
		var chips := HBoxContainer.new()
		chips.add_theme_constant_override("separation", 8)
		col.add_child(chips)
		chips.add_child(PhoneUI.chip(DialogueManager.name_of(holder) if holder != "" else "Belum ada", UIKit.BLUE if holder != "" else UIKit.GRAY, 20))
		if t.has("progress"):
			var pr: int = clampi(int(t["progress"]), 0, 2)
			chips.add_child(PhoneUI.chip(String(PROGRESS_NAMES[pr]), UIKit.GRAY if pr == 0 else (UIKit.YELLOW_DARK if pr == 1 else UIKit.GREEN), 20))
		v.add_child(pc)
	v.add_child(UIKit.label("Izin anggota", 30, UIKit.BLUE_DARK))
	v.add_child(UIKit.label("Ketuk anggota untuk mengubah izinnya", 22, Color("#6B7785")))
	var access: Dictionary = st.get("access", {})
	for m in members:
		var id := String(m)
		var lvl := int(access.get(id, 2))
		var ac: Color = UIKit.GRAY if lvl <= 0 else (UIKit.BLUE if lvl == 1 else UIKit.GREEN)
		var row := PhoneUI.card(Color.WHITE if lvl > 0 else Color("#F1F3F8"), ac.lightened(0.3), 24)
		row.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		var rh := HBoxContainer.new()
		rh.add_theme_constant_override("separation", 14)
		rh.mouse_filter = Control.MOUSE_FILTER_IGNORE
		row.add_child(rh)
		var rav: Control = UIKit.avatar(id, 60)
		rav.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		rh.add_child(rav)
		var nl := UIKit.label(DialogueManager.name_of(id), 28, UIKit.INK)
		nl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		nl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		rh.add_child(nl)
		rh.add_child(PhoneUI.chip(String(ACCESS_NAMES[clampi(lvl, 0, 2)]), ac, 22))
		row.gui_input.connect(func(ev: InputEvent):
			if ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT:
				_cycle(id)
		)
		v.add_child(row)
	v.add_child(PhoneUI.fold("Tips akses", "bulb", UIKit.YELLOW_DARK, func(b: VBoxContainer):
		b.add_child(UIKit.label("Beri akses Editor kepada anggota yang mengerjakan tugas, dan jangan undang akun yang tidak dikenal.", 24, UIKit.INK, HORIZONTAL_ALIGNMENT_LEFT, true))
	))


func _cycle(id: String) -> void:
	var access: Dictionary = GameManager.doc_state.get("access", {})
	var cur := int(access.get(id, 2))
	var nxt := 2 if cur < 1 else (1 if cur == 2 else 2)
	access[id] = nxt
	GameManager.doc_state["access"] = access
	AudioManager.play_sfx("click")
	phone.action_done.emit("doc_access")
	_render()


# ------------------------------------------------------------------ aktivitas kolaborasi (Level 5)
## Papan kerja digital: tab Anggota (seret kontak, atur akses), Tugas (seret tugas ke anggota), Hasil (status kerja).
## Status ada di Smartphone.pending_activity["state"], jadi tetap utuh walau aplikasi ditutup lalu dibuka lagi.
func _render_activity() -> void:
	var keep: int = _sc.scroll_vertical if _sc != null and is_instance_valid(_sc) else 0
	UIKit.clear_children(content)
	var cfg: Dictionary = phone.pending_activity["cfg"]
	var st: Dictionary = phone.pending_activity["state"]
	_build_tabs(st)
	var sb := scroll_box()
	_sc = sb[0]
	UIKit.full_rect(_sc)
	_sc.offset_top = float(TABS_H)
	_sc.offset_bottom = -float(BAR_H)
	content.add_child(_sc)
	var v: VBoxContainer = sb[1]
	match int(st["phase"]):
		0:
			_phase_members(v, cfg, st)
		1:
			_phase_tasks(v, cfg, st)
		_:
			_phase_result(v, cfg, st)
	_build_bar(cfg, st)
	_restore_scroll(keep)


func _restore_scroll(pos: int) -> void:
	if pos <= 0 or _sc == null:
		return
	var sc: ScrollContainer = _sc
	await get_tree().process_frame
	if is_instance_valid(sc):
		sc.scroll_vertical = pos


func _build_tabs(st: Dictionary) -> void:
	var row := HBoxContainer.new()
	row.position = Vector2(14, 10)
	row.size = Vector2(697, 64)
	row.add_theme_constant_override("separation", 8)
	content.add_child(row)
	for i in 3:
		var idx: int = i
		var b := UIKit.button(String(PHASE_NAMES[i]), "purple" if i == int(st["phase"]) else "white", 24, Vector2(0, 64))
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.disabled = i > int(st["max_phase"])
		b.pressed.connect(func():
			DocsWorkspace.go_phase(st, idx)
			_render()
		)
		row.add_child(b)


func _box(fill: Color, border: Color, radius: int = 18) -> StyleBoxFlat:
	return UIKit.box(fill, radius, border, 3)


func _sfx_for(st: Dictionary) -> void:
	var f: Dictionary = st.get("feedback", {})
	if f.is_empty():
		return
	AudioManager.play_sfx("correct" if bool(f.get("good", true)) else "wrong")


# ------------------------------------------------------------------ fase 0: anggota
func _phase_members(v: VBoxContainer, cfg: Dictionary, st: Dictionary) -> void:
	v.add_child(UIKit.label(String(cfg.get("project", "Proyek Kelompok")), 34, UIKit.PURPLE_DARK, HORIZONTAL_ALIGNMENT_LEFT, true))
	v.add_child(UIKit.label("Anggota Kelompok", 30, UIKit.BLUE_DARK))
	var zone := DocDropZone.new()
	zone.accept_key = "contact"
	zone.enabled = not bool(st["done"])
	zone.set_styles(_box(Color("#F7F6FF"), Color("#8F9BF2"), 22), _box(Color("#E3E8FF"), UIKit.YELLOW_DARK, 22))
	zone.on_drop = func(d: Dictionary):
		DocsWorkspace.invite(st, cfg, String(d["contact"]))
		_sfx_for(st)
		_render()
	zone.on_tap = func():
		if String(st["selected_kind"]) == "contact" and String(st["selected"]) != "":
			var cid: String = String(st["selected"])
			st["selected"] = ""
			st["selected_kind"] = ""
			DocsWorkspace.invite(st, cfg, cid)
			_sfx_for(st)
			_render()
	var zv := VBoxContainer.new()
	zv.add_theme_constant_override("separation", 10)
	zone.add_child(zv)
	for id in st["members"]:
		zv.add_child(_member_row(st, String(id)))
	zv.add_child(UIKit.label("Lepaskan kontak di sini untuk mengundang.", 22, Color("#6B7785"), HORIZONTAL_ALIGNMENT_CENTER, true))
	v.add_child(zone)
	v.add_child(UIKit.label("Kontak (seret ke kotak di atas)", 30, UIKit.BLUE_DARK))
	var any: bool = false
	for c in cfg.get("invite", []):
		var cid2: String = String(c["id"])
		if st["members"].has(cid2):
			continue
		any = true
		v.add_child(_contact_card(st, c))
	if not any:
		v.add_child(UIKit.label("Semua kontak yang tepat sudah diundang.", 24, Color("#6B7785"), HORIZONTAL_ALIGNMENT_LEFT, true))


func _member_row(st: Dictionary, id: String) -> Control:
	var pc := PanelContainer.new()
	pc.add_theme_stylebox_override("panel", _box(Color.WHITE, Color("#C9CFFF")))
	pc.mouse_filter = Control.MOUSE_FILTER_PASS
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	pc.add_child(row)
	row.add_child(UIKit.avatar(id, 60))
	var col := VBoxContainer.new()
	col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	col.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(col)
	col.add_child(UIKit.label(DocsWorkspace.name_of(st, id), 26, UIKit.INK))
	col.add_child(UIKit.label(String(st["roles"].get(id, "")), 20, Color("#6B7785")))
	var acc: int = int(st["access"][id])
	if id == "raka":
		var adm := UIKit.button("Admin", "purple", 20, Vector2(120, 52))
		adm.disabled = true
		row.add_child(adm)
		return pc
	var sel := HBoxContainer.new()
	sel.add_theme_constant_override("separation", 4)
	sel.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(sel)
	for lvl in 3:
		var l: int = lvl
		var kind: String = "white"
		if acc == lvl:
			kind = "purple" if lvl == 2 else ("yellow" if lvl == 1 else "red")
		var b := UIKit.button(String(ACCESS_NAMES[lvl]), kind, 19, Vector2(104, 52))
		b.disabled = bool(st["done"])
		b.pressed.connect(func():
			DocsWorkspace.set_access(st, id, l)
			_sfx_for(st)
			_render()
		)
		sel.add_child(b)
	return pc


func _contact_card(st: Dictionary, c: Dictionary) -> Control:
	var cid: String = String(c["id"])
	var selected: bool = String(st["selected_kind"]) == "contact" and String(st["selected"]) == cid
	var card := DocDragCard.new()
	card.data = {"contact": cid}
	card.preview_text = String(c["name"])
	card.add_theme_stylebox_override("panel", _box(Color("#FFF3C4") if selected else Color.WHITE, UIKit.YELLOW_DARK if selected else Color("#C9CFFF")))
	card.on_tap = func():
		st["selected"] = cid
		st["selected_kind"] = "contact"
		_render()
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 14)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	card.add_child(row)
	var av := UIKit.avatar(cid, 64)
	row.add_child(av)
	if DialogueManager.avatar_texture(cid) == null:
		var q := UIKit.label("?", 40, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER)
		q.size = Vector2(64, 64)
		q.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		q.mouse_filter = Control.MOUSE_FILTER_IGNORE
		av.add_child(q)
	var nm := UIKit.label(String(c["name"]), 26, UIKit.INK, HORIZONTAL_ALIGNMENT_LEFT, true)
	nm.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	nm.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(nm)
	row.add_child(UIKit.label("Tahan dan seret", 20, Color("#6B7785")))
	return card


# ------------------------------------------------------------------ fase 1: tugas
func _phase_tasks(v: VBoxContainer, cfg: Dictionary, st: Dictionary) -> void:
	var tasks: Array = cfg.get("tasks", [])
	var left: Array = []
	for t in tasks:
		if not st["assign"].has(String(t["id"])):
			left.append(t)
	v.add_child(UIKit.label("Tugas belum dibagi (%d)" % left.size(), 30, UIKit.BLUE_DARK))
	if left.is_empty():
		v.add_child(UIKit.label("Semua tugas sudah punya pemegang. Cek lagi, lalu kirim info tugas.", 24, Color("#6B7785"), HORIZONTAL_ALIGNMENT_LEFT, true))
	for t in left:
		v.add_child(_task_card(st, String(t["id"]), String(t["title"]), ""))
	v.add_child(UIKit.label("Anggota (seret tugas ke sini)", 30, UIKit.BLUE_DARK))
	for id in st["members"]:
		v.add_child(_member_drop(cfg, st, String(id)))


func _task_card(st: Dictionary, tid: String, title: String, from_id: String) -> Control:
	var selected: bool = String(st["selected_kind"]) == "task" and String(st["selected"]) == tid
	var wrong: bool = bool(st["wrong"].get(tid, false))
	var fill: Color = Color("#FFF3C4")
	var border: Color = UIKit.YELLOW_DARK if selected else Color("#E8C84A")
	if from_id != "":
		fill = Color("#FFE6DA") if wrong else Color("#E6F6EC")
		border = Color("#E07A4F") if wrong else UIKit.GREEN
	var card := DocDragCard.new()
	card.data = {"task": tid, "from": from_id}
	card.preview_text = title
	card.enabled = not bool(st["done"])
	card.add_theme_stylebox_override("panel", _box(fill, border, 16))
	card.on_tap = func():
		if from_id == "":
			st["selected"] = tid
			st["selected_kind"] = "task"
			_render()
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	card.add_child(row)
	var lb := UIKit.label(title, 24, UIKit.INK, HORIZONTAL_ALIGNMENT_LEFT, true)
	lb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lb.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(lb)
	if from_id != "":
		if wrong:
			row.add_child(UIKit.label("Belum cocok", 20, Color("#A8402A")))
		var rel := UIKit.button("Lepas", "soft", 20, Vector2(96, 46))
		rel.disabled = bool(st["done"])
		rel.pressed.connect(func():
			DocsWorkspace.unassign(st, tid)
			_render()
		)
		row.add_child(rel)
	return card


func _member_drop(cfg: Dictionary, st: Dictionary, id: String) -> Control:
	var zone := DocDropZone.new()
	zone.accept_key = "task"
	zone.enabled = not bool(st["done"])
	zone.set_styles(_box(Color.WHITE, Color("#C9CFFF"), 20), _box(Color("#E3E8FF"), UIKit.YELLOW_DARK, 20))
	zone.on_drop = func(d: Dictionary):
		DocsWorkspace.assign(st, cfg, String(d["task"]), id, String(d.get("from", "")))
		_sfx_for(st)
		_render()
	zone.on_tap = func():
		if String(st["selected_kind"]) == "task" and String(st["selected"]) != "":
			var tid: String = String(st["selected"])
			st["selected"] = ""
			st["selected_kind"] = ""
			DocsWorkspace.assign(st, cfg, tid, id, "")
			_sfx_for(st)
			_render()
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 8)
	zone.add_child(col)
	var head := HBoxContainer.new()
	head.add_theme_constant_override("separation", 12)
	head.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_child(head)
	head.add_child(UIKit.avatar(id, 60))
	var info := VBoxContainer.new()
	info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	info.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	info.mouse_filter = Control.MOUSE_FILTER_IGNORE
	head.add_child(info)
	info.add_child(UIKit.label(DocsWorkspace.name_of(st, id), 26, UIKit.INK))
	info.add_child(UIKit.label(String(st["skills"].get(id, "")), 21, Color("#6B7785"), HORIZONTAL_ALIGNMENT_LEFT, true))
	var held: Array = DocsWorkspace.task_of(st, id)
	if held.is_empty():
		col.add_child(UIKit.label("Belum ada tugas", 21, Color("#9AA3AE")))
	for tid2 in held:
		var title: String = ""
		for t in cfg.get("tasks", []):
			if String(t["id"]) == String(tid2):
				title = String(t["title"])
		col.add_child(_task_card(st, String(tid2), title, id))
	return zone


# ------------------------------------------------------------------ fase 2: hasil kerja
func _phase_result(v: VBoxContainer, cfg: Dictionary, st: Dictionary) -> void:
	v.add_child(UIKit.label("Hasil kerja kelompok", 34, UIKit.PURPLE_DARK, HORIZONTAL_ALIGNMENT_LEFT, true))
	var tasks: Array = cfg.get("tasks", [])
	var finished: int = 0
	var i: int = 0
	for t in tasks:
		var prog: int = clampi(int(t.get("progress", 0)), 0, 2)
		if prog == 2:
			finished += 1
		var holder: String = String(st["assign"].get(String(t["id"]), ""))
		var pc := PanelContainer.new()
		pc.add_theme_stylebox_override("panel", _box(Color.WHITE, Color("#C9CFFF")))
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 12)
		pc.add_child(row)
		if holder != "":
			row.add_child(UIKit.avatar(holder, 60))
		var col := VBoxContainer.new()
		col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		col.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		row.add_child(col)
		col.add_child(UIKit.label(String(t["title"]), 24, UIKit.INK, HORIZONTAL_ALIGNMENT_LEFT, true))
		var bar := ProgressBar.new()
		bar.custom_minimum_size = Vector2(0, 16)
		bar.show_percentage = false
		bar.max_value = 100.0
		bar.value = 0.0
		col.add_child(bar)
		var chip_col: Color = Color("#9AA3AE") if prog == 0 else (UIKit.YELLOW_DARK if prog == 1 else UIKit.GREEN)
		var chip := UIKit.label(String(PROGRESS_NAMES[prog]), 21, chip_col, HORIZONTAL_ALIGNMENT_RIGHT)
		chip.custom_minimum_size = Vector2(190, 0)
		chip.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		row.add_child(chip)
		v.add_child(pc)
		var target: float = 100.0 if prog == 2 else (50.0 if prog == 1 else 4.0)
		var tw := bar.create_tween()
		tw.tween_interval(0.25 * float(i))
		tw.tween_property(bar, "value", target, 0.6)
		i += 1
	v.add_child(UIKit.label("Selesai %d dari %d tugas." % [finished, tasks.size()], 24, UIKit.BLUE_DARK, HORIZONTAL_ALIGNMENT_LEFT, true))
	if bool(st["done"]) and String(st.get("bima_task", "")) != "":
		v.add_child(UIKit.label("Bima bergabung dan mulai mengerjakan: %s." % String(st["bima_task"]), 24, Color("#1F7A4D"), HORIZONTAL_ALIGNMENT_LEFT, true))


# ------------------------------------------------------------------ panel bawah
func _build_bar(cfg: Dictionary, st: Dictionary) -> void:
	var bar := PanelContainer.new()
	bar.add_theme_stylebox_override("panel", UIKit.box(Color("#F3F1FF"), 0, Color("#8F9BF2"), 4))
	bar.position = Vector2(0, 1275 - BAR_H)
	bar.size = Vector2(725, BAR_H)
	content.add_child(bar)
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 6)
	bar.add_child(col)
	var f: Dictionary = st.get("feedback", {})
	var status_text: String = String(st.get("status", ""))
	if status_text != "":
		col.add_child(UIKit.label(status_text, 21, UIKit.BLUE_DARK, HORIZONTAL_ALIGNMENT_LEFT, true))
	var fb_box := HBoxContainer.new()
	fb_box.add_theme_constant_override("separation", 12)
	fb_box.custom_minimum_size = Vector2(0, 112)
	col.add_child(fb_box)
	var speaker: String = String(f.get("speaker", ""))
	if speaker != "":
		fb_box.add_child(UIKit.avatar(speaker, 70))
	var fcol := VBoxContainer.new()
	fcol.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	fb_box.add_child(fcol)
	if f.is_empty():
		fcol.add_child(UIKit.label(_start_text(cfg, st), 23, UIKit.INK, HORIZONTAL_ALIGNMENT_LEFT, true))
	else:
		var quote: String = String(f.get("quote", ""))
		if quote != "":
			fcol.add_child(UIKit.label("\"%s\"" % quote, 23, UIKit.PURPLE_DARK, HORIZONTAL_ALIGNMENT_LEFT, true))
		var tcol: Color = Color("#1F7A4D") if bool(f.get("good", true)) else Color("#A8402A")
		fcol.add_child(UIKit.label(String(f.get("text", "")), 22, tcol, HORIZONTAL_ALIGNMENT_LEFT, true))
		var key: String = String(f.get("text", "")) + quote
		if key != _last_fb:
			_last_fb = key
			UIKit.pop_in(fb_box, 0.25)
	var label: String = "Selesai"
	if not bool(st["done"]):
		label = "Lanjut ke tugas" if int(st["phase"]) == 0 else "Kirim info tugas"
	var send := UIKit.button(label, "yellow", 28, Vector2(0, 66))
	send.pressed.connect(func(): _on_bar(cfg, st))
	col.add_child(send)


func _start_text(cfg: Dictionary, st: Dictionary) -> String:
	if int(st["phase"]) == 1:
		return "Seret kartu tugas ke anggota yang paling cocok. Kartu bisa dipindah atau dilepas."
	return String(cfg.get("start_msg", ""))


func _on_bar(cfg: Dictionary, st: Dictionary) -> void:
	if not phone.is_activity("workspace"):
		return
	if bool(st["done"]):
		phone.finish_activity(DocsWorkspace.result(st))
		return
	var ok: bool
	if int(st["phase"]) == 0:
		ok = DocsWorkspace.finish_members(st)
	else:
		ok = DocsWorkspace.send_info(st, cfg)
	AudioManager.play_sfx("correct" if ok else "wrong")
	_render()
