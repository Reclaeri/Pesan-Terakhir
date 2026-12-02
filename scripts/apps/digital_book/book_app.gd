class_name BookApp
extends PhoneApp
## Buku Digital: rangkuman level yang sudah selesai, refleksi, dan istilah literasi digital.

var _refl: Dictionary = {}
var _terms: Array = []


func build() -> void:
	set_title("Buku")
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
	v.add_child(UIKit.label("Buku Pembelajaran Digital", 34, UIKit.BLUE_DARK, HORIZONTAL_ALIGNMENT_LEFT, true))
	v.add_child(UIKit.label("Misi sampingan selesai: %d" % GameManager.side_done.size(), 26, UIKit.INK))
	for n in range(1, 7):
		v.add_child(_level_card(n))
	v.add_child(UIKit.label("Istilah penting", 32, UIKit.BLUE_DARK))
	for t in _terms:
		var pc := PanelContainer.new()
		pc.add_theme_stylebox_override("panel", UIKit.box(Color.WHITE, 18, UIKit.BLUE_LIGHT, 2))
		var iv := VBoxContainer.new()
		pc.add_child(iv)
		iv.add_child(UIKit.label(String(t.get("term", "")), 28, UIKit.PURPLE_DARK))
		iv.add_child(UIKit.label(String(t.get("definition", "")), 24, UIKit.INK, HORIZONTAL_ALIGNMENT_LEFT, true))
		v.add_child(pc)


func _level_card(n: int) -> Control:
	var done: bool = LevelManager.is_completed(n)
	var rf: Dictionary = _refl.get(str(n), {})
	var pc := PanelContainer.new()
	pc.add_theme_stylebox_override("panel", UIKit.box(Color.WHITE if done else Color("#EEF2F6"), 20, UIKit.GREEN if done else UIKit.GRAY, 3))
	var iv := VBoxContainer.new()
	pc.add_child(iv)
	iv.add_child(UIKit.label("Level %d - %s" % [n, String(LevelManager.info(n).get("title", ""))], 26, UIKit.BLUE_DARK, HORIZONTAL_ALIGNMENT_LEFT, true))
	if not done:
		iv.add_child(UIKit.label("Selesaikan level ini untuk membuka rangkumannya.", 24, Color("#6B7785"), HORIZONTAL_ALIGNMENT_LEFT, true))
		return pc
	var lt := ""
	for l in rf.get("lessons", []):
		lt += "- " + String(l) + "\n"
	iv.add_child(UIKit.label(lt.strip_edges(), 24, UIKit.INK, HORIZONTAL_ALIGNMENT_LEFT, true))
	iv.add_child(UIKit.label("Refleksi: " + String(rf.get("question", "")), 24, UIKit.YELLOW_DARK, HORIZONTAL_ALIGNMENT_LEFT, true))
	return pc
