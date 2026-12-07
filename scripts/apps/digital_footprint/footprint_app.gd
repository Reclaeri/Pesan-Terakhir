class_name FootprintApp
extends PhoneApp
## Jejak Digital menampilkan tindakan nyata pemain yang dicatat GameManager.
## Ringkasan berupa tiga kartu angka; penjelasan panjang disembunyikan dalam kartu lipat.


func build() -> void:
	set_title("Jejak Digital", "app_jejak")
	var sb := scroll_box()
	var sc: ScrollContainer = sb[0]
	UIKit.full_rect(sc)
	content.add_child(sc)
	var v: VBoxContainer = sb[1]
	v.add_theme_constant_override("separation", 14)
	var entries: Array = DigitalFootprintManager.entries
	var safe := 0
	var warn := 0
	var risky := 0
	for item in entries:
		var r: int = int(item.get("risk", 0))
		if r <= 0:
			safe += 1
		elif r == 1:
			warn += 1
		else:
			risky += 1
	v.add_child(PhoneUI.hero("app_jejak", "Jejak Digital", "Poin tanggung jawab: %d" % GameManager.responsibility_points, Color("#6B5CE0")))
	v.add_child(PhoneUI.stat_row([
		PhoneUI.stat("check", str(safe), "Aman", UIKit.GREEN),
		PhoneUI.stat("ic_exclaim", str(warn), "Perhatian", UIKit.YELLOW_DARK),
		PhoneUI.stat("cross", str(risky), "Berisiko", UIKit.RED),
	]))
	if entries.is_empty():
		v.add_child(PhoneUI.empty("app_jejak", "Belum ada jejak", "Jejak muncul setelah kamu mengambil keputusan."))
	else:
		v.add_child(UIKit.label("Riwayat tindakanmu", 30, UIKit.BLUE_DARK))
		for item in entries:
			v.add_child(_entry(item))
	v.add_child(PhoneUI.fold("Apa itu jejak digital?", "ic_info", UIKit.BLUE, func(b: VBoxContainer):
		b.add_child(UIKit.label("Pesan, foto, dan pilihanmu di chat meninggalkan jejak. Jejak di sini dicatat dari tindakanmu selama bermain.", 25, UIKit.INK, HORIZONTAL_ALIGNMENT_LEFT, true))
	))
	v.add_child(PhoneUI.fold("Cara mengurangi risiko", "bulb", UIKit.GREEN, func(b: VBoxContainer):
		b.add_child(PhoneUI.bullet("Berhenti sebelum meneruskan pesan"))
		b.add_child(PhoneUI.bullet("Minta izin sebelum membagikan"))
		b.add_child(PhoneUI.bullet("Gunakan kata yang baik"))
		b.add_child(PhoneUI.bullet("Minta bantuan orang dewasa tepercaya"))
	))


func _entry(item: Dictionary) -> Control:
	var risk: int = int(item.get("risk", 0))
	var color: Color = UIKit.GREEN if risk <= 0 else (UIKit.YELLOW_DARK if risk == 1 else UIKit.RED)
	var fill: Color = Color("#E6F6EC") if risk <= 0 else (Color("#FFF1D6") if risk == 1 else Color("#FDECEC"))
	var label: String = "Aman" if risk <= 0 else ("Perhatian" if risk == 1 else "Berisiko")
	var icon_name: String = "check" if risk <= 0 else ("ic_exclaim" if risk == 1 else "cross")
	var card := PhoneUI.card(fill, color)
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 16)
	card.add_child(h)
	h.add_child(PhoneUI.badge(icon_name, color, 64))
	var col := VBoxContainer.new()
	col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	col.add_theme_constant_override("separation", 6)
	h.add_child(col)
	var top := HBoxContainer.new()
	top.add_theme_constant_override("separation", 8)
	col.add_child(top)
	top.add_child(PhoneUI.chip(label, color, 20))
	top.add_child(PhoneUI.chip("Level %d" % int(item.get("level", 0)), PhoneUI.level_color(maxi(int(item.get("level", 1)), 1)), 20))
	var kind: String = String(item.get("kind", ""))
	if kind != "":
		var kl := UIKit.label(kind, 22, Color("#5B6785"), HORIZONTAL_ALIGNMENT_LEFT, true)
		kl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		top.add_child(kl)
	col.add_child(UIKit.label(String(item.get("text", "")), 25, UIKit.INK, HORIZONTAL_ALIGNMENT_LEFT, true))
	return card
