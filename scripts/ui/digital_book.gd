class_name DigitalBook
extends Control
## Buku Pembelajaran Digital: indikator, tab level, rangkuman pelajaran, hadiah, dan misi sampingan.
## Semua teks diletakkan di kotak berukuran tetap, ukuran huruf disesuaikan otomatis agar tidak meluber.

## Indikator digital. Skor indikator = rata-rata skor level yang sudah selesai dan termasuk indikator ini.
const PILLARS := [
	{"name": "Literasi Digital", "mark": "L", "color": Color("#4B7BE5"), "levels": [1]},
	{"name": "Empati Digital", "mark": "E", "color": Color("#E8638B"), "levels": [2, 5]},
	{"name": "Tanggung Jawab Digital", "mark": "T", "color": Color("#F5A623"), "levels": [3, 4, 6]},
]
const TABS := [
	{"key": "lessons", "label": "Pelajaran"},
	{"key": "problem", "label": "Masalah"},
	{"key": "perspective", "label": "Sudut Pandang"},
	{"key": "digital_trace", "label": "Jejak Digital"},
]
const PANEL_W := 1680.0
const MARGIN := 30.0
const INNER_W := 1620.0

var _refl: Dictionary = {}
var _glossary: Array = []
var _side: Dictionary = {}
var _panel: Panel
var _dyn: Control
var _level: int = 1
var _tab: String = "lessons"


func _ready() -> void:
	UIKit.full_rect(self)
	mouse_filter = Control.MOUSE_FILTER_STOP
	var all: Variant = UIKit.read_json("res://data/levels/reflections.json")
	if typeof(all) == TYPE_DICTIONARY:
		_refl = all as Dictionary
	var glossary_data: Variant = UIKit.read_json("res://data/levels/glossary.json")
	if typeof(glossary_data) == TYPE_DICTIONARY:
		_glossary = (glossary_data as Dictionary).get("terms", [])
	var side_data: Variant = UIKit.read_json("res://data/side_missions/side_missions.json")
	if typeof(side_data) == TYPE_DICTIONARY:
		_side = side_data as Dictionary

	# Buka di level terakhir yang sudah selesai.
	_level = 1
	for n in range(1, 7):
		if LevelManager.is_completed(n):
			_level = n

	var dim := ColorRect.new()
	dim.color = Color(0.1, 0.2, 0.4, 0.6)
	UIKit.full_rect(dim)
	add_child(dim)

	_panel = Panel.new()
	_panel.add_theme_stylebox_override("panel", UIKit.skin_box("card", Color.WHITE, true))
	_panel.position = Vector2(120, 35)
	_panel.size = Vector2(PANEL_W, 1010)
	add_child(_panel)

	_build_header()
	_build_pillars()

	_dyn = Control.new()
	_dyn.position = Vector2.ZERO
	_dyn.size = _panel.size
	_dyn.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_panel.add_child(_dyn)
	_render()

	var close := UIKit.button("TUTUP", "primary", 36, Vector2(340, 66))
	close.position = Vector2(670, 934)
	close.size = Vector2(340, 66)
	close.pressed.connect(func():
		AudioManager.play_sfx("click")
		queue_free()
	)
	_panel.add_child(close)
	var glossary := UIKit.button("GLOSARIUM", "yellow", 32, Vector2(340, 66))
	glossary.position = Vector2(1030, 934)
	glossary.size = Vector2(340, 66)
	glossary.pressed.connect(_show_glossary)
	_panel.add_child(glossary)
	UIKit.pop_in(_panel, 0.25)


# ---------------------------------------------------------------- bagian atas

func _build_header() -> void:
	var banner := Panel.new()
	banner.add_theme_stylebox_override("panel", UIKit.skin_box("blue"))
	banner.position = Vector2((PANEL_W - 860.0) / 2.0, 12)
	banner.size = Vector2(860, 84)
	banner.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_panel.add_child(banner)
	var tl := _text(banner, "Buku Pembelajaran Digital", Rect2(20, 0, 820, 78), 44, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER)
	tl.add_theme_color_override("font_outline_color", Color("#12389A"))
	tl.add_theme_constant_override("outline_size", 6)

	var total: int = _side.size()
	var pill := Panel.new()
	pill.add_theme_stylebox_override("panel", UIKit.box(Color.WHITE, 22, UIKit.BLUE_LIGHT, 3))
	pill.position = Vector2((PANEL_W - 440.0) / 2.0, 104)
	pill.size = Vector2(440, 44)
	pill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_panel.add_child(pill)
	_text(pill, "Misi sampingan selesai: %d/%d" % [GameManager.side_done.size(), total], Rect2(10, 0, 420, 44), 26, UIKit.BLUE_DARK, HORIZONTAL_ALIGNMENT_CENTER)


func _build_pillars() -> void:
	var w: float = (INNER_W - 2.0 * 30.0) / 3.0
	var cards: Array = []
	for i in PILLARS.size():
		var card := _pillar_card(PILLARS[i], w)
		card.position = Vector2(MARGIN + i * (w + 30.0), 158)
		_panel.add_child(card)
		cards.append(card)
	UIKit.stagger_in(cards, 0.15, 0.1, Vector2(0, 24), 0.35)


func _pillar_card(pl: Dictionary, w: float) -> Control:
	var score: float = _pillar_score(pl["levels"])
	var col: Color = pl["color"]
	var card := Panel.new()
	card.size = Vector2(w, 112)
	card.add_theme_stylebox_override("panel", UIKit.box(Color.WHITE, 26, UIKit.BLUE_LIGHT, 3))
	card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var ic := Panel.new()
	ic.add_theme_stylebox_override("panel", UIKit.box(col, 30, col.darkened(0.2), 3))
	ic.position = Vector2(20, 24)
	ic.size = Vector2(64, 64)
	ic.mouse_filter = Control.MOUSE_FILTER_IGNORE
	card.add_child(ic)
	_text(ic, String(pl["mark"]), Rect2(0, 0, 64, 62), 36, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER)
	_text(card, String(pl["name"]), Rect2(104, 10, w - 124.0, 44), 30, UIKit.BLUE_DARK)
	var bar := ProgressBar.new()
	bar.min_value = 0
	bar.max_value = 100
	bar.show_percentage = false
	bar.position = Vector2(104, 66)
	bar.size = Vector2(w - 104.0 - 110.0, 26)
	UIKit.fill_bar(bar, maxf(score, 0.0), 0.9, 0.5)
	var fill := UIKit.box(UIKit.GREEN, 13)
	var back := UIKit.box(Color("#E3E8ED"), 13)
	bar.add_theme_stylebox_override("fill", fill)
	bar.add_theme_stylebox_override("background", back)
	card.add_child(bar)
	_text(card, "-" if score < 0.0 else str(int(round(score))), Rect2(w - 104.0, 50, 88, 56), 40, UIKit.INK, HORIZONTAL_ALIGNMENT_RIGHT)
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


# ---------------------------------------------------------------- bagian dinamis

func _render() -> void:
	UIKit.clear_children(_dyn)
	_build_level_tabs()
	_build_level_card()
	_build_side_quests()


func _build_level_tabs() -> void:
	var gap := 14.0
	var w: float = (INNER_W - 5.0 * gap) / 6.0
	for n in range(1, 7):
		var done: bool = LevelManager.is_completed(n)
		var b := _chip("Level %d" % n, n == _level, 28, done)
		b.position = Vector2(MARGIN + (n - 1) * (w + gap), 286)
		b.size = Vector2(w, 56)
		b.pressed.connect(_on_level.bind(n))
		_dyn.add_child(b)
		if done:
			var ck := CheckIcon.new()
			ck.color = UIKit.GREEN
			ck.position = Vector2(26, 13)
			ck.size = Vector2(30, 30)
			b.add_child(ck)


func _on_level(n: int) -> void:
	if n == _level:
		return
	_level = n
	_tab = "lessons"
	_render()


func _on_tab(key: String) -> void:
	if key == _tab:
		return
	_tab = key
	_render()


func _build_level_card() -> void:
	var done: bool = LevelManager.is_completed(_level)
	var info: Dictionary = LevelManager.info(_level)
	var rf: Dictionary = _refl.get(str(_level), {})
	var card := Panel.new()
	card.add_theme_stylebox_override("panel", UIKit.box(Color("#F4F8FF"), 26, UIKit.BLUE_LIGHT, 3))
	card.position = Vector2(MARGIN, 354)
	card.size = Vector2(INNER_W, 470)
	card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_dyn.add_child(card)
	UIKit.stagger_in([card], 0.0, 0.0, Vector2(0, 14), 0.22)

	# Baris judul
	var pill := Panel.new()
	pill.add_theme_stylebox_override("panel", UIKit.box(UIKit.BLUE_DARK, 22))
	pill.position = Vector2(24, 12)
	pill.size = Vector2(150, 48)
	pill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	card.add_child(pill)
	_text(pill, "Level %d" % _level, Rect2(0, 0, 150, 46), 28, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER)

	var tab_w := 190.0
	var tab_gap := 8.0
	var tabs_w: float = TABS.size() * tab_w + (TABS.size() - 1) * tab_gap
	var tabs_x: float = INNER_W - 24.0 - tabs_w
	var title_str: String = String(info.get("title", ""))
	var title_w: float = tabs_x - 190.0 - 12.0
	_text(card, title_str, Rect2(190, 6, title_w, 60), _fit_size(title_str, title_w, 60.0, 34, 24, 1), UIKit.BLUE_DARK)
	for i in TABS.size():
		var t: Dictionary = TABS[i]
		var b := _chip(String(t["label"]), String(t["key"]) == _tab, 24, false)
		b.position = Vector2(tabs_x + i * (tab_w + tab_gap), 14)
		b.size = Vector2(tab_w, 46)
		b.pressed.connect(_on_tab.bind(String(t["key"])))
		card.add_child(b)

	# Isi
	var body_y := 76.0
	var body_h := 380.0
	var img_w := 420.0
	var reward_w := 294.0
	var mid_x: float = 24.0 + img_w + 22.0
	var mid_w: float = INNER_W - 24.0 - reward_w - 22.0 - mid_x
	_build_illustration(card, Rect2(24, body_y, img_w, body_h), _level)
	if done:
		_build_text_column(card, Rect2(mid_x, body_y, mid_w, body_h), rf)
	else:
		_build_locked_column(card, Rect2(mid_x, body_y, mid_w, body_h), String(info.get("goal", "")))
	_build_reward(card, Rect2(INNER_W - 24.0 - reward_w, body_y, reward_w, body_h), _level, done)


func _build_illustration(parent: Control, r: Rect2, n: int) -> void:
	var frame := Panel.new()
	frame.add_theme_stylebox_override("panel", UIKit.box(Color("#EEF1FF"), 24, UIKit.BLUE_LIGHT, 3))
	frame.position = r.position
	frame.size = r.size
	frame.clip_children = CanvasItem.CLIP_CHILDREN_AND_DRAW
	frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(frame)
	var tex: Texture2D = null
	for path in [
		"res://assets/illustrations/ilustrasi_level_%d.png" % n,
		"res://assets/illustrations/level_%d.png" % n,
		"res://assets/ui/book/level_%d.png" % n,
		"res://assets/illustrations/ilustrasi_konflik_chat.png",
	]:
		if ResourceLoader.exists(path):
			tex = load(path)
			break
	if tex != null:
		var tr := UIKit.tex_rect(tex, TextureRect.STRETCH_KEEP_ASPECT_COVERED)
		tr.position = Vector2.ZERO
		tr.size = r.size
		frame.add_child(tr)
	else:
		_text(frame, str(n), Rect2(0, 0, r.size.x, r.size.y), 160, UIKit.BLUE_LIGHT, HORIZONTAL_ALIGNMENT_CENTER)


func _build_text_column(parent: Control, r: Rect2, rf: Dictionary) -> void:
	var x: float = r.position.x
	var y: float = r.position.y
	var w: float = r.size.x
	var q_h := 112.0
	var gap := 10.0
	var list_h: float = r.size.y - q_h - gap
	if _tab == "lessons":
		var lessons: Array = rf.get("lessons", [])
		var count: int = maxi(lessons.size(), 1)
		var row_gap := 8.0
		var row_h: float = (list_h - row_gap * float(count - 1)) / float(count)
		for i in lessons.size():
			var row := _row_box(parent, Rect2(x, y + i * (row_h + row_gap), w, row_h), true)
			_text_in_row(row, String(lessons[i]), w, row_h, 28, 20)
	else:
		var key: String = _tab
		var row := _row_box(parent, Rect2(x, y, w, list_h), false)
		var txt: String = String(rf.get(key, ""))
		var heading: String = ""
		for t in TABS:
			if String(t["key"]) == key:
				heading = String(t["label"])
		var hl := _text(row, heading, Rect2(28, 14, w - 56.0, 40), 28, UIKit.PURPLE_DARK)
		hl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		var bw: float = w - 56.0
		var bh: float = list_h - 70.0
		_text(row, txt, Rect2(28, 58, bw, bh), _fit_size(txt, bw, bh, 34, 22, 8), UIKit.INK, HORIZONTAL_ALIGNMENT_LEFT, VERTICAL_ALIGNMENT_TOP)
	# Kotak pertanyaan
	var q := Panel.new()
	q.add_theme_stylebox_override("panel", UIKit.box(Color("#FFF1C9"), 22, Color("#F2CF73"), 3))
	q.position = Vector2(x, y + list_h + gap)
	q.size = Vector2(w, q_h)
	q.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(q)
	var bulb := Panel.new()
	bulb.add_theme_stylebox_override("panel", UIKit.box(UIKit.YELLOW, 24, UIKit.YELLOW_DARK, 3))
	bulb.position = Vector2(20, (q_h - 48.0) / 2.0)
	bulb.size = Vector2(48, 48)
	bulb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	q.add_child(bulb)
	_text(bulb, "?", Rect2(0, 0, 48, 46), 30, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER)
	var qt: String = String(rf.get("question", ""))
	var qw: float = w - 88.0 - 20.0
	_text(q, qt, Rect2(88, 8, qw, q_h - 16.0), _fit_size(qt, qw, q_h - 16.0, 28, 20, 8), UIKit.INK)


func _build_locked_column(parent: Control, r: Rect2, goal: String) -> void:
	var row := _row_box(parent, r, false)
	_text(row, "Level ini belum selesai", Rect2(30, 30, r.size.x - 60.0, 56), 36, Color("#6B7785"), HORIZONTAL_ALIGNMENT_CENTER)
	var msg := "Selesaikan level ini untuk membuka rangkumannya."
	if goal != "":
		msg += "\n\nTujuan: " + goal
	_text(row, msg, Rect2(40, 100, r.size.x - 80.0, r.size.y - 130.0), _fit_size(msg, r.size.x - 80.0, r.size.y - 130.0, 30, 22, 8), Color("#6B7785"), HORIZONTAL_ALIGNMENT_CENTER, VERTICAL_ALIGNMENT_TOP)


func _row_box(parent: Control, r: Rect2, with_check: bool) -> Panel:
	var row := Panel.new()
	row.add_theme_stylebox_override("panel", UIKit.box(Color.WHITE, 22, UIKit.BLUE_LIGHT, 3))
	row.position = r.position
	row.size = r.size
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(row)
	if with_check:
		var ck := CheckIcon.new()
		ck.color = UIKit.GREEN
		ck.position = Vector2(18, (r.size.y - 44.0) / 2.0)
		ck.size = Vector2(44, 44)
		row.add_child(ck)
	return row


func _text_in_row(row: Panel, txt: String, w: float, h: float, max_size: int, min_size: int) -> void:
	var tw: float = w - 84.0 - 20.0
	var th: float = h - 14.0
	_text(row, txt, Rect2(84, 7, tw, th), _fit_size(txt, tw, th, max_size, min_size, 3), UIKit.INK)


func _build_reward(parent: Control, r: Rect2, n: int, done: bool) -> void:
	var box := Panel.new()
	box.add_theme_stylebox_override("panel", UIKit.box(Color("#FFF3D6"), 24, Color("#F2CF73"), 3))
	box.position = r.position
	box.size = r.size
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(box)
	var pill := Panel.new()
	pill.add_theme_stylebox_override("panel", UIKit.box(UIKit.BLUE_DARK, 20))
	pill.position = Vector2((r.size.x - 190.0) / 2.0, 14)
	pill.size = Vector2(190, 44)
	pill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_child(pill)
	_text(pill, "Hadiah", Rect2(0, 0, 190, 42), 26, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER)
	var badge_id: String = String(LevelManager.info(n).get("badge", ""))
	var have: bool = badge_id != "" and AchievementManager.has_badge(badge_id)
	var bcol: Color = Color("#B8C2CC")
	var bname := "???"
	if AchievementManager.BADGES.has(badge_id):
		var bi: Dictionary = AchievementManager.BADGES[badge_id]
		if have:
			bcol = bi["color"]
			bname = String(bi["name"])
	var shield := ShieldIcon.new()
	shield.color = bcol
	shield.checked = have
	shield.size = Vector2(140, 160)
	shield.position = Vector2((r.size.x - 140.0) / 2.0, 70)
	box.add_child(shield)
	_text(box, bname, Rect2(16, 238, r.size.x - 32.0, 52), _fit_size(bname, r.size.x - 32.0, 52.0, 30, 20, 1), UIKit.BLUE_DARK, HORIZONTAL_ALIGNMENT_CENTER)
	var stars: HBoxContainer = UIKit.stars_row(ScoreManager.stars_of(n) if done else 0, 3, 56)
	stars.position = Vector2((r.size.x - (3.0 * 56.0 + 2.0 * 6.0)) / 2.0, 306)
	stars.size = Vector2(3.0 * 56.0 + 2.0 * 6.0, 56)
	box.add_child(stars)
	UIKit.stagger_in(stars.get_children(), 0.3, 0.12, Vector2.ZERO, 0.3, true)


func _build_side_quests() -> void:
	var list: Array = []
	for id in _side:
		var sm: Dictionary = _side[id]
		if int(sm.get("level", 0)) == _level:
			list.append({"id": String(id), "title": String(sm.get("title", ""))})
	var box := Panel.new()
	box.add_theme_stylebox_override("panel", UIKit.box(Color("#F4F8FF"), 24, UIKit.BLUE_LIGHT, 3))
	box.position = Vector2(MARGIN, 852)
	box.size = Vector2(INNER_W, 68)
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_dyn.add_child(box)
	UIKit.stagger_in([box], 0.08, 0.0, Vector2(0, 14), 0.22)
	var pill := Panel.new()
	pill.add_theme_stylebox_override("panel", UIKit.box(UIKit.BLUE_DARK, 18))
	pill.position = Vector2(MARGIN + 24.0, 834)
	pill.size = Vector2(190, 38)
	pill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_dyn.add_child(pill)
	_text(pill, "Side Quest", Rect2(0, 0, 190, 36), 24, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER)
	if list.is_empty():
		_text(box, "Tidak ada misi sampingan di level ini.", Rect2(24, 14, INNER_W - 48.0, 50), 26, Color("#6B7785"), HORIZONTAL_ALIGNMENT_CENTER)
		return
	var gap := 16.0
	var pad := 18.0
	var slot_w: float = (INNER_W - pad * 2.0 - gap * 2.0) / 3.0
	for i in list.size():
		var sm: Dictionary = list[i]
		var done: bool = GameManager.side_done.has(sm["id"])
		var slot := Panel.new()
		slot.add_theme_stylebox_override("panel", UIKit.box(Color.WHITE, 22, UIKit.GREEN if done else UIKit.GRAY, 3))
		slot.position = Vector2(pad + i * (slot_w + gap), 14)
		slot.size = Vector2(slot_w, 46)
		slot.mouse_filter = Control.MOUSE_FILTER_IGNORE
		box.add_child(slot)
		var tl := _text(slot, String(sm["title"]), Rect2(20, 0, slot_w - 76.0, 44), 24, UIKit.INK if done else Color("#6B7785"))
		tl.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		tl.autowrap_mode = TextServer.AUTOWRAP_OFF
		tl.clip_text = true
		var ck := CheckIcon.new()
		ck.color = UIKit.GREEN if done else UIKit.GRAY
		ck.checked = done
		ck.position = Vector2(slot_w - 52.0, 7)
		ck.size = Vector2(32, 32)
		slot.add_child(ck)


# ---------------------------------------------------------------- pembantu

## Label dengan kotak tetap: teks dibungkus, rata tengah vertikal, tidak keluar dari kotak.
func _text(parent: Control, txt: String, r: Rect2, fsize: int, color: Color, h_align: int = HORIZONTAL_ALIGNMENT_LEFT, v_align: int = VERTICAL_ALIGNMENT_CENTER) -> Label:
	var l := UIKit.label(txt, fsize, color, h_align, true)
	l.size_flags_horizontal = Control.SIZE_FILL
	l.position = r.position
	l.size = r.size
	l.vertical_alignment = v_align
	l.clip_text = true
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	parent.add_child(l)
	return l


## Perkiraan ukuran huruf terbesar (max_size ... min_size) yang muat di kotak lebar x tinggi.
func _fit_size(txt: String, w: float, h: float, max_size: int, min_size: int, max_lines: int = 99) -> int:
	var s: int = max_size
	while s > min_size:
		var chars_per_line: float = maxf(1.0, w / (float(s) * 0.56))
		var lines: int = int(ceil(float(txt.length()) * 1.06 / chars_per_line))
		lines = maxi(lines, 1)
		if lines <= max_lines and float(lines) * float(s) * 1.3 <= h:
			return s
		s -= 1
	return min_size


func _chip(txt: String, selected: bool, fsize: int, with_check_space: bool) -> Button:
	var b := Button.new()
	b.text = txt
	b.focus_mode = Control.FOCUS_NONE
	b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	b.clip_text = true
	b.add_theme_font_size_override("font_size", fsize)
	var fill: Color = UIKit.BLUE_DARK if selected else Color.WHITE
	var edge: Color = UIKit.BLUE_DARK if selected else UIKit.BLUE_LIGHT
	var fc: Color = Color.WHITE if selected else UIKit.BLUE
	for st in ["normal", "hover", "pressed"]:
		var f: Color = fill
		if st == "hover" and not selected:
			f = Color("#EEF3FF")
		if st == "pressed":
			f = f.darkened(0.08)
		var sb := UIKit.box(f, 24, edge, 3)
		sb.content_margin_left = 56 if with_check_space else 12
		sb.content_margin_right = 12
		sb.content_margin_top = 4
		sb.content_margin_bottom = 4
		b.add_theme_stylebox_override(st, sb)
	b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	for c in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
		b.add_theme_color_override(c, fc)
	b.pressed.connect(func(): AudioManager.play_sfx("click"))
	return b


class CheckIcon extends Control:
	var color: Color = Color("#3DBE7A")
	var checked: bool = true

	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		resized.connect(queue_redraw)

	func _draw() -> void:
		var c: Vector2 = size / 2.0
		var r: float = minf(size.x, size.y) / 2.0
		if checked:
			draw_circle(c, r, color)
			var pts := PackedVector2Array([c + Vector2(-r * 0.42, 0.0), c + Vector2(-r * 0.1, r * 0.34), c + Vector2(r * 0.46, -r * 0.34)])
			draw_polyline(pts, Color.WHITE, maxf(3.0, r * 0.2), true)
		else:
			draw_circle(c, r - 2.0, Color.WHITE)
			draw_arc(c, r - 2.0, 0.0, TAU, 32, color, 3.0, true)


class ShieldIcon extends Control:
	var color: Color = Color("#F5A623")
	var checked: bool = true

	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		resized.connect(queue_redraw)

	func _draw() -> void:
		var w: float = size.x
		var h: float = size.y
		var outer := PackedVector2Array([
			Vector2(w * 0.5, 0), Vector2(w * 0.95, h * 0.14), Vector2(w * 0.95, h * 0.5),
			Vector2(w * 0.5, h), Vector2(w * 0.05, h * 0.5), Vector2(w * 0.05, h * 0.14),
		])
		draw_colored_polygon(outer, color.darkened(0.15))
		var inner := PackedVector2Array([
			Vector2(w * 0.5, h * 0.08), Vector2(w * 0.85, h * 0.2), Vector2(w * 0.85, h * 0.49),
			Vector2(w * 0.5, h * 0.88), Vector2(w * 0.15, h * 0.49), Vector2(w * 0.15, h * 0.2),
		])
		draw_colored_polygon(inner, color)
		if checked:
			var pts := PackedVector2Array([Vector2(w * 0.3, h * 0.42), Vector2(w * 0.46, h * 0.58), Vector2(w * 0.72, h * 0.3)])
			draw_polyline(pts, Color.WHITE, 10.0, true)
		else:
			draw_circle(Vector2(w * 0.5, h * 0.44), w * 0.08, Color.WHITE)


func _show_glossary() -> void:
	var ov := Control.new()
	UIKit.full_rect(ov)
	ov.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(ov)
	var dim := ColorRect.new()
	dim.color = Color(0.08, 0.14, 0.4, 0.78)
	UIKit.full_rect(dim)
	ov.add_child(dim)

	var pw := 1440.0
	var ph := 1000.0
	var p := Panel.new()
	p.add_theme_stylebox_override("panel", UIKit.skin_box("card", Color.WHITE, true))
	p.position = Vector2((1920.0 - pw) / 2.0, 40)
	p.size = Vector2(pw, ph)
	ov.add_child(p)

	# Judul
	var banner := Panel.new()
	banner.add_theme_stylebox_override("panel", UIKit.skin_box("blue"))
	banner.position = Vector2((pw - 640.0) / 2.0, 14)
	banner.size = Vector2(640, 84)
	banner.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p.add_child(banner)
	var tl := _text(banner, "Glosarium Digital", Rect2(20, 0, 600, 78), 46, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER)
	tl.add_theme_color_override("font_outline_color", Color("#12389A"))
	tl.add_theme_constant_override("outline_size", 6)
	_text(p, "%d istilah penting yang perlu kamu ingat" % _glossary.size(), Rect2(50, 104, pw - 100.0, 36), 24, Color("#55657A"), HORIZONTAL_ALIGNMENT_CENTER)

	# Kartu istilah: dua kolom, tanpa scroll.
	var accents := [Color("#4B7BE5"), Color("#E8638B"), Color("#7A6BF0"), Color("#F5A623"), Color("#2FB67C"), Color("#4A90D9"), Color("#E0A800")]
	var side := 50.0
	var gap := 22.0
	var cw: float = (pw - side * 2.0 - gap) / 2.0
	var ch := 172.0
	var row_gap := 16.0
	var top := 152.0
	var total: int = _glossary.size()
	for i in total:
		var item: Dictionary = _glossary[i]
		var row: int = i / 2
		var col: int = i % 2
		var cx: float = side + float(col) * (cw + gap)
		if i == total - 1 and total % 2 == 1:
			cx = (pw - cw) / 2.0
		var accent: Color = accents[i % accents.size()]
		var card := Panel.new()
		card.add_theme_stylebox_override("panel", UIKit.box(Color("#F6F9FF"), 24, UIKit.BLUE_LIGHT, 3))
		card.position = Vector2(cx, top + float(row) * (ch + row_gap))
		card.size = Vector2(cw, ch)
		card.mouse_filter = Control.MOUSE_FILTER_IGNORE
		p.add_child(card)
		UIKit.stagger_in([card], 0.12 + float(i) * 0.06, 0.0, Vector2(0, 26), 0.3)
		var badge := Panel.new()
		badge.add_theme_stylebox_override("panel", UIKit.box(accent, 26, accent.darkened(0.2), 3))
		badge.position = Vector2(20, 16)
		badge.size = Vector2(52, 52)
		badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
		card.add_child(badge)
		_text(badge, str(i + 1), Rect2(0, 0, 52, 50), 28, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER)
		var term: String = String(item.get("term", ""))
		_text(card, term, Rect2(88, 14, cw - 108.0, 56), _fit_size(term, cw - 108.0, 56.0, 34, 22, 1), UIKit.PURPLE_DARK)
		var line := ColorRect.new()
		line.color = UIKit.BLUE_LIGHT
		line.position = Vector2(24, 76)
		line.size = Vector2(cw - 48.0, 2)
		line.mouse_filter = Control.MOUSE_FILTER_IGNORE
		card.add_child(line)
		var df: String = String(item.get("definition", ""))
		var dw: float = cw - 48.0
		var dh: float = ch - 90.0
		_text(card, df, Rect2(24, 84, dw, dh), _fit_size(df, dw, dh, 26, 20, 3), UIKit.INK, HORIZONTAL_ALIGNMENT_LEFT, VERTICAL_ALIGNMENT_TOP)

	var close := UIKit.button("TUTUP", "primary", 36, Vector2(320, 68))
	close.position = Vector2((pw - 320.0) / 2.0, ph - 100.0)
	close.size = Vector2(320, 68)
	close.pressed.connect(func(): ov.queue_free())
	p.add_child(close)
	UIKit.pop_in(p, 0.22)
