class_name BookApp
extends PhoneApp
## Buku Digital: rangkuman level yang sudah selesai, refleksi, dan istilah literasi digital.
## Setiap level dan istilah berupa kartu lipat supaya layar tidak penuh teks.

var _refl: Dictionary = {}
var _terms: Array = []


func build() -> void:
	set_title("Buku", "app_book")
	var r: Variant = UIKit.read_json("res://data/levels/reflections.json")
	if typeof(r) == TYPE_DICTIONARY:
		_refl = r as Dictionary
	var g: Variant = UIKit.read_json("res://data/levels/glossary.json")
	if typeof(g) == TYPE_DICTIONARY:
		_terms = (g as Dictionary).get("terms", [])
	var sb := scroll_box()
	var sc: ScrollContainer = sb[0]
	UIKit.full_rect(sc)
	content.add_child(sc)
	var v: VBoxContainer = sb[1]
	var done := 0
	for n in range(1, 7):
		if LevelManager.is_completed(n):
			done += 1
	v.add_child(PhoneUI.hero("app_book", "Buku Pembelajaran", "%d dari 6 level selesai" % done, Color("#2F8F6B")))
	v.add_child(PhoneUI.stat_row([
		PhoneUI.stat("check", "%d/6" % done, "Level selesai", UIKit.GREEN),
		PhoneUI.stat("medal", str(GameManager.side_done.size()), "Misi sampingan", UIKit.YELLOW_DARK),
		PhoneUI.stat("bulb", str(_terms.size()), "Istilah", UIKit.PURPLE),
	]))
	v.add_child(UIKit.label("Rangkuman level", 30, UIKit.BLUE_DARK))
	for n in range(1, 7):
		v.add_child(_level_card(n))
	if not _terms.is_empty():
		var fill_terms := func(b: VBoxContainer):
			for t in _terms:
				b.add_child(_term_card(t))
		v.add_child(PhoneUI.fold("Istilah penting", "bulb", UIKit.PURPLE, fill_terms, false, "%d istilah" % _terms.size()))


func _level_card(n: int) -> Control:
	var title: String = String(LevelManager.info(n).get("title", ""))
	var col: Color = PhoneUI.level_color(n)
	if not LevelManager.is_completed(n):
		var pc := PhoneUI.card(Color("#EEF2F6"), UIKit.GRAY)
		var h := HBoxContainer.new()
		h.add_theme_constant_override("separation", 14)
		pc.add_child(h)
		h.add_child(PhoneUI.badge("lock", UIKit.GRAY, 64))
		var tv := VBoxContainer.new()
		tv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		tv.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		tv.add_child(UIKit.label("Level %d: %s" % [n, title], 26, Color("#6B7785"), HORIZONTAL_ALIGNMENT_LEFT, true))
		tv.add_child(UIKit.label("Selesaikan level untuk membuka", 21, Color("#8A96A3"), HORIZONTAL_ALIGNMENT_LEFT, true))
		h.add_child(tv)
		return pc
	var rf: Dictionary = _refl.get(str(n), {})
	var lessons: Array = rf.get("lessons", [])
	var fill_level := func(b: VBoxContainer):
		for l in lessons:
			b.add_child(PhoneUI.bullet(String(l), "check", 25))
		var q: String = String(rf.get("question", ""))
		if q != "":
			var rc := PhoneUI.card(Color("#FFF8D6"), Color("#F2D45C"), 18)
			var rh := HBoxContainer.new()
			rh.add_theme_constant_override("separation", 12)
			rc.add_child(rh)
			var bi: TextureRect = PhoneUI.icon_rect("bulb", 40)
			bi.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
			rh.add_child(bi)
			rh.add_child(UIKit.label(q, 24, Color("#7A5A00"), HORIZONTAL_ALIGNMENT_LEFT, true))
			b.add_child(rc)
	return PhoneUI.fold("Level %d: %s" % [n, title], "level_%d" % n, col, fill_level, false, "%d pelajaran" % lessons.size())


func _term_card(t: Dictionary) -> Control:
	var definition: String = String(t.get("definition", ""))
	return PhoneUI.fold(String(t.get("term", "")), "", UIKit.PURPLE, func(b: VBoxContainer):
		b.add_child(UIKit.label(definition, 24, UIKit.INK, HORIZONTAL_ALIGNMENT_LEFT, true))
	)
