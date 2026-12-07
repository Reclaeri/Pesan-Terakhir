class_name NotesApp
extends PhoneApp
## Notes: catatan investigasi yang terisi otomatis dari temuan penting pemain. Tampil sebagai kartu sticky note.


func build() -> void:
	set_title("Notes", "app_notes")
	var sb := scroll_box()
	var sc: ScrollContainer = sb[0]
	UIKit.full_rect(sc)
	content.add_child(sc)
	var v: VBoxContainer = sb[1]
	v.add_child(PhoneUI.hero("app_notes", "Catatan Investigasi", "%d catatan tersimpan" % GameManager.notes.size(), Color("#E8901A")))
	if GameManager.notes.is_empty():
		v.add_child(PhoneUI.empty("app_notes", "Belum ada catatan", "Temuan penting akan tersimpan di sini."))
		return
	for nt in GameManager.notes:
		v.add_child(_note_card(nt))


func _note_card(nt: Dictionary) -> Control:
	var lv: int = int(nt.get("level", 0))
	var pc := PhoneUI.card(Color("#FFF8D6"), Color("#F2D45C"))
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 8)
	pc.add_child(v)
	var top := HBoxContainer.new()
	top.add_theme_constant_override("separation", 10)
	v.add_child(top)
	top.add_child(PhoneUI.chip("Level %d" % lv if lv > 0 else "Prolog", PhoneUI.level_color(maxi(lv, 1)), 22))
	var src: String = String(nt.get("source", ""))
	if src != "":
		var sl := UIKit.label(src, 22, Color("#7A6A2A"), HORIZONTAL_ALIGNMENT_LEFT, true)
		sl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		top.add_child(sl)
	v.add_child(UIKit.label(String(nt.get("text", "")), 28, UIKit.INK, HORIZONTAL_ALIGNMENT_LEFT, true))
	return pc
