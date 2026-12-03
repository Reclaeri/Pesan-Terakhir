class_name FootprintApp
extends PhoneApp
## Jejak Digital menampilkan tindakan nyata pemain yang dicatat GameManager.


func build() -> void:
	set_title("Jejak Digital")
	var sb := scroll_box()
	var sc: ScrollContainer = sb[0]
	UIKit.full_rect(sc)
	content.add_child(sc)
	var v: VBoxContainer = sb[1]
	v.add_theme_constant_override("separation", 12)
	v.add_child(UIKit.label("Jejak Digital", 36, UIKit.BLUE_DARK))
	v.add_child(UIKit.label("Poin tanggung jawab digital: %d" % GameManager.responsibility_points, 28, UIKit.PURPLE_DARK))
	v.add_child(UIKit.label("Pesan yang sudah diterima, foto yang pernah tersebar, dan pilihan di chat bisa meninggalkan jejak. Jejak ini memakai tindakanmu selama bermain.", 25, UIKit.INK, HORIZONTAL_ALIGNMENT_LEFT, true))
	if DigitalFootprintManager.entries.is_empty():
		v.add_child(UIKit.label("Belum ada jejak yang tercatat. Jejak akan muncul setelah kamu membuat keputusan atau mengirim tindakan penting.", 27, Color("#6B7785"), HORIZONTAL_ALIGNMENT_LEFT, true))
		return
	var risks := 0
	for item in DigitalFootprintManager.entries:
		risks += 1 if int(item.get("risk", 0)) > 0 else 0
	var summary := PanelContainer.new()
	summary.add_theme_stylebox_override("panel", UIKit.box(Color("#FFF3C4") if risks > 0 else Color("#E6F6EC"), 20, UIKit.YELLOW_DARK if risks > 0 else UIKit.GREEN, 3))
	summary.add_child(UIKit.label("%d tindakan tercatat • %d perlu diperhatikan" % [DigitalFootprintManager.entries.size(), risks], 26, UIKit.INK, HORIZONTAL_ALIGNMENT_LEFT, true))
	v.add_child(summary)
	for item in DigitalFootprintManager.entries:
		v.add_child(_entry(item))
	v.add_child(UIKit.label("Cara mengurangi risiko: berhenti sebelum meneruskan, minta izin, gunakan kata yang baik, dan minta bantuan orang dewasa tepercaya bila masalahnya besar.", 25, UIKit.BLUE_DARK, HORIZONTAL_ALIGNMENT_LEFT, true))


func _entry(item: Dictionary) -> Control:
	var risk: int = int(item.get("risk", 0))
	var color := Color("#E6F6EC") if risk == 0 else (Color("#FFF1D6") if risk == 1 else Color("#FDECEC"))
	var edge := UIKit.GREEN if risk == 0 else (UIKit.YELLOW_DARK if risk == 1 else UIKit.RED)
	var label := "Aman" if risk == 0 else ("Perlu perhatian" if risk == 1 else "Berisiko")
	var card := PanelContainer.new()
	card.add_theme_stylebox_override("panel", UIKit.box(color, 18, edge, 3))
	var col := VBoxContainer.new()
	card.add_child(col)
	col.add_child(UIKit.label("Level %d • %s • %s" % [int(item.get("level", 0)), String(item.get("kind", "Tindakan")), label], 24, edge, HORIZONTAL_ALIGNMENT_LEFT, true))
	col.add_child(UIKit.label(String(item.get("text", "")), 26, UIKit.INK, HORIZONTAL_ALIGNMENT_LEFT, true))
	return card
