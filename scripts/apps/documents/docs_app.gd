class_name DocsApp
extends PhoneApp
## Dokumen: melihat dokumen kelompok, daftar tugas, pemegang tugas, dan mengatur izin anggota.

const ACCESS_NAMES := ["Tidak ada akses", "Hanya lihat", "Bisa edit"]
## Tinggi panel umpan balik + tombol kirim (aktivitas kolaborasi Level 5) di bagian bawah layar Dokumen.
const BAR_H := 270

var _sc: ScrollContainer = null
var _popup: Control = null


func build() -> void:
	set_title("Dokumen")
	_render()


func refresh_activity() -> void:
	_render()


func _render() -> void:
	if phone.is_activity("workspace"):
		_render_activity()
	else:
		_render_view()


## Tampilan dokumen biasa: hasil kerja kelompok yang sudah tersimpan (GameManager.doc_state).
func _render_view() -> void:
	_close_popup()
	_sc = null
	UIKit.clear_children(content)
	var sb := scroll_box()
	var sc: ScrollContainer = sb[0]
	UIKit.full_rect(sc)
	content.add_child(sc)
	var v: VBoxContainer = sb[1]
	var st: Dictionary = GameManager.doc_state
	if st.is_empty():
		v.add_child(UIKit.label("Belum ada dokumen kelompok.", 34, UIKit.BLUE_DARK, HORIZONTAL_ALIGNMENT_LEFT, true))
		v.add_child(UIKit.label("Dokumen akan muncul saat Raka dan teman-teman mendapat tugas kelompok.", 28, Color("#6B7785"), HORIZONTAL_ALIGNMENT_LEFT, true))
		return
	v.add_child(UIKit.label(String(st.get("project", "Proyek Kelompok")), 36, UIKit.PURPLE_DARK, HORIZONTAL_ALIGNMENT_LEFT, true))
	v.add_child(UIKit.label("Tugas kelompok", 30, UIKit.BLUE_DARK))
	var assign: Dictionary = st.get("assign", {})
	for t in st.get("tasks", []):
		var holder := String(assign.get(String(t["id"]), ""))
		var pc := PanelContainer.new()
		pc.add_theme_stylebox_override("panel", UIKit.box(Color.WHITE, 18, UIKit.YELLOW_DARK, 2))
		var iv := VBoxContainer.new()
		pc.add_child(iv)
		iv.add_child(UIKit.label(String(t["title"]), 26, UIKit.INK, HORIZONTAL_ALIGNMENT_LEFT, true))
		iv.add_child(UIKit.label("Penanggung jawab: " + (DialogueManager.name_of(holder) if holder != "" else "belum ada"), 24, UIKit.BLUE_DARK))
		v.add_child(pc)
	v.add_child(UIKit.label("Izin anggota (ketuk untuk mengubah)", 30, UIKit.BLUE_DARK))
	var access: Dictionary = st.get("access", {})
	for m in st.get("members", []):
		var id := String(m)
		var lvl := int(access.get(id, 2))
		var b := UIKit.button("%s: %s" % [DialogueManager.name_of(id), ACCESS_NAMES[clampi(lvl, 0, 2)]], "white" if lvl > 0 else "soft", 26, Vector2(0, 72))
		b.pressed.connect(func(): _cycle(id))
		v.add_child(b)
	v.add_child(UIKit.label("Tip: beri izin Bisa edit kepada anggota yang mengerjakan tugas, dan jangan undang akun yang tidak dikenal.", 24, Color("#6B7785"), HORIZONTAL_ALIGNMENT_LEFT, true))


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
## Atur dokumen kelompok langsung di aplikasi Dokumen: undang anggota, atur akses, bagi tugas, kirim info tugas.
## Status ada di Smartphone.pending_activity["state"], jadi tetap utuh walau aplikasi ditutup lalu dibuka lagi.
func _render_activity() -> void:
	var keep: int = _sc.scroll_vertical if _sc != null and is_instance_valid(_sc) else 0
	_close_popup()
	UIKit.clear_children(content)
	var cfg: Dictionary = phone.pending_activity["cfg"]
	var st: Dictionary = phone.pending_activity["state"]
	var sb := scroll_box()
	_sc = sb[0]
	UIKit.full_rect(_sc)
	_sc.offset_bottom = -float(BAR_H)
	content.add_child(_sc)
	var v: VBoxContainer = sb[1]
	v.add_child(UIKit.label(String(cfg.get("project", "Proyek Kelompok")), 34, UIKit.PURPLE_DARK, HORIZONTAL_ALIGNMENT_LEFT, true))
	v.add_child(UIKit.label("Anggota", 30, UIKit.BLUE_DARK))
	for id in st["members"]:
		v.add_child(_member_card(st, String(id)))
	var inv := UIKit.button("+ Undang anggota", "purple", 28, Vector2(0, 72))
	inv.disabled = bool(st["done"])
	inv.pressed.connect(func(): _open_invite(cfg, st))
	v.add_child(inv)
	v.add_child(UIKit.label("Tugas kelompok", 30, UIKit.BLUE_DARK))
	for t in cfg.get("tasks", []):
		v.add_child(_task_row(st, t))
	v.add_child(UIKit.label("Kelola akses dokumen", 30, UIKit.BLUE_DARK))
	for id in st["members"]:
		v.add_child(_access_row(st, String(id)))
	_build_bar(cfg, st)
	_restore_scroll(keep)


func _restore_scroll(pos: int) -> void:
	if pos <= 0 or _sc == null:
		return
	var sc: ScrollContainer = _sc
	await get_tree().process_frame
	if is_instance_valid(sc):
		sc.scroll_vertical = pos


func _member_card(st: Dictionary, id: String) -> Control:
	var pc := PanelContainer.new()
	pc.add_theme_stylebox_override("panel", UIKit.box(Color.WHITE, 20, Color("#C9CFFF"), 3))
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 14)
	pc.add_child(row)
	row.add_child(UIKit.avatar(id, 64))
	var col := VBoxContainer.new()
	col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(col)
	col.add_child(UIKit.label("%s  (%s)" % [DialogueManager.name_of(id), String(st["roles"].get(id, ""))], 26, UIKit.INK))
	col.add_child(UIKit.label(String(st["skills"].get(id, "")), 22, Color("#6B7785"), HORIZONTAL_ALIGNMENT_LEFT, true))
	return pc


func _task_row(st: Dictionary, t: Dictionary) -> Control:
	var tid: String = String(t["id"])
	var who: String = String(st["assign"].get(tid, ""))
	var held: bool = who != ""
	var pc := PanelContainer.new()
	pc.add_theme_stylebox_override("panel", UIKit.box(Color("#E6F6EC") if held else Color.WHITE, 18, UIKit.GREEN if held else Color("#C9CFFF"), 3))
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 6)
	pc.add_child(col)
	col.add_child(UIKit.label(String(t["title"]), 26, UIKit.INK, HORIZONTAL_ALIGNMENT_LEFT, true))
	var b := UIKit.button(DialogueManager.name_of(who) if held else "Pilih pemegang", "green" if held else "soft", 24, Vector2(0, 58))
	b.disabled = bool(st["done"])
	b.pressed.connect(func():
		DocsWorkspace.cycle_task(st, tid)
		AudioManager.play_sfx("click")
		_render()
	)
	col.add_child(b)
	return pc


func _access_row(st: Dictionary, id: String) -> Control:
	var pc := PanelContainer.new()
	pc.add_theme_stylebox_override("panel", UIKit.box(Color.WHITE, 18, Color("#C9CFFF"), 3))
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	pc.add_child(row)
	var nm := UIKit.label(DialogueManager.name_of(id), 26, UIKit.INK)
	nm.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	nm.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(nm)
	var acc: int = int(st["access"][id])
	var b := UIKit.button("Admin" if id == "raka" else String(ACCESS_NAMES[acc]), "purple" if acc == 2 else ("yellow" if acc == 1 else "red"), 24, Vector2(300, 58))
	if id == "raka" or bool(st["done"]):
		b.disabled = true
	else:
		b.pressed.connect(func():
			DocsWorkspace.cycle_access(st, id)
			AudioManager.play_sfx("click")
			_render()
		)
	row.add_child(b)
	return pc


func _build_bar(cfg: Dictionary, st: Dictionary) -> void:
	var bar := PanelContainer.new()
	bar.add_theme_stylebox_override("panel", UIKit.box(Color("#F3F1FF"), 0, Color("#8F9BF2"), 4))
	bar.position = Vector2(0, 1275 - BAR_H)
	bar.size = Vector2(725, BAR_H)
	content.add_child(bar)
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 8)
	bar.add_child(col)
	var status := UIKit.label(String(st.get("status", "")), 24, UIKit.BLUE_DARK, HORIZONTAL_ALIGNMENT_LEFT, true)
	col.add_child(status)
	var fb := UIKit.label("", 24, UIKit.INK, HORIZONTAL_ALIGNMENT_LEFT, true)
	fb.custom_minimum_size = Vector2(0, 100)
	col.add_child(fb)
	var f: Dictionary = st.get("feedback", {})
	if f.is_empty():
		fb.text = String(cfg.get("start_msg", ""))
	else:
		fb.text = String(f.get("text", ""))
		fb.add_theme_color_override("font_color", Color("#1F7A4D") if bool(f.get("good", true)) else Color("#A8402A"))
	var send := UIKit.button("Selesai" if bool(st["done"]) else "Kirim info tugas", "yellow", 28, Vector2(0, 70))
	send.pressed.connect(func(): _on_send(cfg, st))
	col.add_child(send)


func _on_send(cfg: Dictionary, st: Dictionary) -> void:
	if not phone.is_activity("workspace"):
		return
	if bool(st["done"]):
		phone.finish_activity(DocsWorkspace.result(st))
		return
	var ok: bool = DocsWorkspace.send_info(st, cfg)
	AudioManager.play_sfx("correct" if ok else "wrong")
	_render()


func _open_invite(cfg: Dictionary, st: Dictionary) -> void:
	if _popup != null and is_instance_valid(_popup):
		return
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", UIKit.box(Color.WHITE, 30, UIKit.PURPLE, 6, true))
	p.position = Vector2(50, 380)
	p.size = Vector2(625, 420)
	add_child(p)
	_popup = p
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 12)
	p.add_child(col)
	col.add_child(UIKit.label("Undang ke dokumen", 34, UIKit.PURPLE_DARK))
	for c in cfg.get("invite", []):
		var cid: String = String(c["id"])
		var b := UIKit.button(String(c["name"]), "green" if bool(c.get("ok", false)) else "soft", 28, Vector2(0, 72))
		b.pressed.connect(func():
			_close_popup()
			DocsWorkspace.invite(st, cfg, cid)
			AudioManager.play_sfx("click")
			_render()
		)
		col.add_child(b)
	var cancel := UIKit.button("Batal", "white", 28, Vector2(0, 64))
	cancel.pressed.connect(func(): _close_popup())
	col.add_child(cancel)


func _close_popup() -> void:
	if _popup != null and is_instance_valid(_popup):
		_popup.queue_free()
	_popup = null
