class_name NotesApp
extends PhoneApp
## Notes: catatan investigasi yang terisi otomatis dari temuan penting pemain.


func build() -> void:
	set_title("Notes")
	var sb := scroll_box()
	var sc: ScrollContainer = sb[0]
	UIKit.full_rect(sc)
	content.add_child(sc)
	var v: VBoxContainer = sb[1]
	v.add_child(UIKit.label("Catatan investigasimu", 34, UIKit.BLUE_DARK))
	if GameManager.notes.is_empty():
		v.add_child(UIKit.label("Belum ada catatan. Catatan akan terisi saat kamu menemukan informasi penting.", 28, Color("#6B7785"), HORIZONTAL_ALIGNMENT_LEFT, true))
		return
	for nt in GameManager.notes:
		var pc := PanelContainer.new()
		pc.add_theme_stylebox_override("panel", UIKit.box(Color.WHITE, 18, UIKit.YELLOW_DARK, 2))
		var iv := VBoxContainer.new()
		pc.add_child(iv)
		iv.add_child(UIKit.label("Level %d - %s" % [int(nt.get("level", 0)), String(nt.get("source", ""))], 24, UIKit.BLUE_DARK, HORIZONTAL_ALIGNMENT_LEFT, true))
		iv.add_child(UIKit.label(String(nt.get("text", "")), 26, UIKit.INK, HORIZONTAL_ALIGNMENT_LEFT, true))
		v.add_child(pc)
