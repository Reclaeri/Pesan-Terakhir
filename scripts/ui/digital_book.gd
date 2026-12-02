class_name DigitalBook
extends Control
## Buku Pembelajaran Digital: tiga indikator, lencana, dan rangkuman tiap level yang sudah selesai.

## Indikator digital. Skor indikator = rata-rata skor level yang sudah selesai dan termasuk indikator ini.
const PILLARS := [
	{"name": "Literasi Digital", "levels": [1], "desc": "Memeriksa informasi sebelum percaya"},
	{"name": "Empati Digital", "levels": [2, 5], "desc": "Memahami perasaan orang lain"},
	{"name": "Tanggung Jawab Digital", "levels": [3, 4, 6], "desc": "Menjaga privasi dan berbicara baik"},
]

var _refl: Dictionary = {}
var _glossary: Array = []


func _ready() -> void:
	UIKit.full_rect(self)
	mouse_filter = Control.MOUSE_FILTER_STOP
	var all: Variant = UIKit.read_json("res://data/levels/reflections.json")
	if typeof(all) == TYPE_DICTIONARY:
		_refl = all as Dictionary
	var glossary_data: Variant = UIKit.read_json("res://data/levels/glossary.json")
	if typeof(glossary_data) == TYPE_DICTIONARY:
		_glossary = (glossary_data as Dictionary).get("terms", [])

	var dim := ColorRect.new()
	dim.color = Color(0.1, 0.2, 0.4, 0.6)
	UIKit.full_rect(dim)
	add_child(dim)

	var p := Panel.new()
	p.add_theme_stylebox_override("panel", UIKit.skin_box("card", Color.WHITE, true))
	p.position = Vector2(120, 35)
	p.size = Vector2(1680, 1010)
	add_child(p)

	var head := UIKit.label("Buku Pembelajaran Digital   |   Misi sampingan selesai: %d" % GameManager.side_done.size(), 44, UIKit.BLUE_DARK, HORIZONTAL_ALIGNMENT_CENTER)
	head.position = Vector2(0, 16)
	head.size = Vector2(1680, 70)
	p.add_child(head)

	var ind := HBoxContainer.new()
	ind.position = Vector2(60, 96)
	ind.size = Vector2(1560, 150)
	ind.add_theme_constant_override("separation", 30)
	p.add_child(ind)
	for pl in PILLARS:
		ind.add_child(_pillar_card(pl))

	var sc := ScrollContainer.new()
	sc.position = Vector2(60, 262)
	sc.size = Vector2(1560, 558)
	p.add_child(sc)
	var v := VBoxContainer.new()
	v.custom_minimum_size = Vector2(1520, 0)
	v.add_theme_constant_override("separation", 16)
	sc.add_child(v)
	for n in range(1, 7):
		v.add_child(_level_entry(n))

	var br := HBoxContainer.new()
	br.position = Vector2(60, 836)
	br.size = Vector2(1560, 66)
	br.add_theme_constant_override("separation", 16)
	p.add_child(br)
	for id in AchievementManager.ORDER:
		br.add_child(_badge_chip(String(id)))

	var close := UIKit.button("TUTUP", "primary", 38, Vector2(340, 80))
	close.position = Vector2(670, 916)
	close.size = Vector2(340, 80)
	close.pressed.connect(func():
		AudioManager.play_sfx("click")
		queue_free()
	)
	p.add_child(close)
	var glossary := UIKit.button("GLOSARIUM", "yellow", 34, Vector2(340, 80))
	glossary.position = Vector2(1050, 916)
	glossary.size = Vector2(340, 80)
	glossary.pressed.connect(_show_glossary)
	p.add_child(glossary)
	UIKit.pop_in(p, 0.25)


func _show_glossary() -> void:
	var ov := Control.new()
	UIKit.full_rect(ov)
	ov.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(ov)
	var dim := ColorRect.new()
	dim.color = Color(0.08, 0.14, 0.4, 0.65)
	UIKit.full_rect(dim)
	ov.add_child(dim)
	var p := Panel.new()
	p.add_theme_stylebox_override("panel", UIKit.skin_box("card", Color.WHITE, true))
	p.position = Vector2(280, 70)
	p.size = Vector2(1360, 940)
	ov.add_child(p)
	var title := UIKit.label("Glosarium Digital", 48, UIKit.BLUE_DARK, HORIZONTAL_ALIGNMENT_CENTER)
	title.position = Vector2(0, 20)
	title.size = Vector2(1360, 70)
	p.add_child(title)
	var scroll := ScrollContainer.new()
	scroll.position = Vector2(50, 110)
	scroll.size = Vector2(1260, 700)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	p.add_child(scroll)
	var list := VBoxContainer.new()
	list.custom_minimum_size = Vector2(1220, 0)
	list.add_theme_constant_override("separation", 14)
	scroll.add_child(list)
	for item in _glossary:
		var card := PanelContainer.new()
		card.add_theme_stylebox_override("panel", UIKit.box(Color("#F2F8FF"), 20, UIKit.BLUE_LIGHT, 2))
		var body := VBoxContainer.new()
		body.add_theme_constant_override("separation", 4)
		card.add_child(body)
		body.add_child(UIKit.label(String(item.get("term", "")), 30, UIKit.PURPLE_DARK))
		body.add_child(UIKit.label(String(item.get("definition", "")), 24, UIKit.INK, HORIZONTAL_ALIGNMENT_LEFT, true))
		list.add_child(card)
	var close := UIKit.button("TUTUP", "primary", 34, Vector2(300, 78))
	close.position = Vector2(530, 838)
	close.pressed.connect(func(): ov.queue_free())
	p.add_child(close)


func _pillar_card(pl: Dictionary) -> Control:
	var score: float = _pillar_score(pl["levels"])
	var card := Panel.new()
	card.custom_minimum_size = Vector2(500, 150)
	card.add_theme_stylebox_override("panel", UIKit.box(Color.WHITE, 26, UIKit.BLUE_LIGHT, 3))
	var nm := UIKit.label(String(pl["name"]), 32, UIKit.BLUE_DARK)
	nm.position = Vector2(24, 14)
	nm.size = Vector2(452, 44)
	card.add_child(nm)
	var ds := UIKit.label(String(pl["desc"]), 22, Color("#55657A"), HORIZONTAL_ALIGNMENT_LEFT, true)
	ds.position = Vector2(24, 58)
	ds.size = Vector2(452, 34)
	card.add_child(ds)
	var bar := ProgressBar.new()
	bar.min_value = 0
	bar.max_value = 100
	bar.show_percentage = false
	bar.position = Vector2(24, 104)
	bar.size = Vector2(330, 26)
	bar.value = maxf(score, 0.0)
	card.add_child(bar)
	var val := UIKit.label("-" if score < 0.0 else str(int(round(score))), 32, UIKit.INK, HORIZONTAL_ALIGNMENT_RIGHT)
	val.position = Vector2(370, 94)
	val.size = Vector2(110, 44)
	card.add_child(val)
	return card


## -1 jika belum ada level indikator ini yang selesai.
func _pillar_score(levels: Array) -> float:
	var total := 0.0
	var count := 0
	for n in levels:
		if LevelManager.is_completed(int(n)):
			total += float(ScoreManager.score_of(int(n)))
			count += 1
	if count == 0:
		return -1.0
	return total / float(count)


func _level_entry(n: int) -> Control:
	var info: Dictionary = LevelManager.info(n)
	var done: bool = LevelManager.is_completed(n)
	var rf: Dictionary = _refl.get(str(n), {})
	var card := PanelContainer.new()
	card.add_theme_stylebox_override("panel", UIKit.box(Color.WHITE if done else Color("#EEF2F6"), 24, UIKit.GREEN if done else UIKit.GRAY, 3))
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 6)
	card.add_child(v)
	var title := "Level %d - %s" % [n, String(info.get("title", ""))]
	v.add_child(UIKit.label(title, 30, UIKit.BLUE_DARK, HORIZONTAL_ALIGNMENT_LEFT, true))
	if not done:
		v.add_child(UIKit.label("Belum selesai. Selesaikan level ini untuk membuka rangkumannya.", 24, Color("#6B7785"), HORIZONTAL_ALIGNMENT_LEFT, true))
		return card
	v.add_child(UIKit.label("Masalah: " + String(rf.get("problem", "")), 24, UIKit.INK, HORIZONTAL_ALIGNMENT_LEFT, true))
	var lessons: Array = rf.get("lessons", [])
	var lt := ""
	for i in lessons.size():
		lt += "- " + String(lessons[i])
		if i < lessons.size() - 1:
			lt += "\n"
	v.add_child(UIKit.label("Pelajaran:\n" + lt, 24, UIKit.INK, HORIZONTAL_ALIGNMENT_LEFT, true))
	v.add_child(UIKit.label("Sudut pandang teman: " + String(rf.get("perspective", "")), 24, UIKit.BLUE_DARK, HORIZONTAL_ALIGNMENT_LEFT, true))
	v.add_child(UIKit.label("Jejak digital: " + String(rf.get("digital_trace", "")), 24, UIKit.YELLOW_DARK, HORIZONTAL_ALIGNMENT_LEFT, true))
	v.add_child(UIKit.label("Pertanyaan: " + String(rf.get("question", "")), 24, UIKit.INK, HORIZONTAL_ALIGNMENT_LEFT, true))
	return card


func _badge_chip(id: String) -> Control:
	var have: bool = AchievementManager.has_badge(id)
	var bi: Dictionary = AchievementManager.BADGES[id]
	var c: Color = bi["color"]
	var bp := PanelContainer.new()
	bp.custom_minimum_size = Vector2(240, 66)
	bp.add_theme_stylebox_override("panel", UIKit.box(c.lightened(0.6) if have else Color("#E3E8ED"), 20, c if have else UIKit.GRAY, 3))
	bp.add_child(UIKit.label(String(bi["name"]) if have else "???", 22, UIKit.INK, HORIZONTAL_ALIGNMENT_CENTER, true))
	return bp
