class_name DocsApp
extends PhoneApp
## Dokumen: melihat dokumen kelompok, daftar tugas, pemegang tugas, dan mengatur izin anggota.

const ACCESS_NAMES := ["Tidak ada akses", "Hanya lihat", "Bisa edit"]


func build() -> void:
	set_title("Dokumen")
	_render()


func _render() -> void:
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
