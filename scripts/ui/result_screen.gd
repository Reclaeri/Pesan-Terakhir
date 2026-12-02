class_name ResultScreen
extends Control
## Hasil level: skor, bintang, badge, ringkasan belajar, tombol.


func _ready() -> void:
	AudioManager.play_music("menu")
	var r: Dictionary = GameManager.last_result
	if r.is_empty():
		r = {"level": 1, "score": 0, "stars": 1, "badges": [], "lines": [], "message": ""}
	var n: int = int(r["level"])
	UIKit.full_rect(self)
	add_child(UIKit.background("res://assets/backgrounds/bg_sekolah.png"))
	var dim := ColorRect.new()
	dim.color = Color(0.1, 0.2, 0.4, 0.45)
	dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	UIKit.full_rect(dim)
	add_child(dim)
	var p := Panel.new()
	p.add_theme_stylebox_override("panel", UIKit.skin_box("card", Color.WHITE, true))
	p.position = Vector2(260, 50)
	p.size = Vector2(1400, 980)
	add_child(p)
	var head := UIKit.label("Level %d selesai!" % n, 60, UIKit.BLUE_DARK, HORIZONTAL_ALIGNMENT_CENTER)
	head.position = Vector2(0, 24)
	head.size = Vector2(1400, 76)
	p.add_child(head)
	var tl := UIKit.label(String(LevelManager.info(n).get("title", "")), 38, UIKit.INK, HORIZONTAL_ALIGNMENT_CENTER, true)
	tl.position = Vector2(60, 104)
	tl.size = Vector2(1280, 52)
	p.add_child(tl)
	var msg_color := UIKit.GREEN if int(r.get("score", 0)) >= 60 else UIKit.YELLOW_DARK
	var msg := UIKit.label(String(r.get("message", "")), 32, msg_color, HORIZONTAL_ALIGNMENT_CENTER, true)
	msg.position = Vector2(60, 160)
	msg.size = Vector2(1280, 90)
	p.add_child(msg)
	var stars := UIKit.stars_row(0, 3, 110)
	stars.position = Vector2(465, 250)
	p.add_child(stars)
	var score_label := UIKit.label("Skor: 0", 56, UIKit.INK, HORIZONTAL_ALIGNMENT_CENTER)
	score_label.position = Vector2(0, 380)
	score_label.size = Vector2(1400, 72)
	p.add_child(score_label)
	var sc: int = int(r["score"])
	var st: int = int(r["stars"])
	var tw := create_tween()
	tw.tween_method(func(v: float): score_label.text = "Skor: %d" % int(v), 0.0, float(sc), 1.0)
	for i in st:
		var idx: int = i
		tw.tween_callback(func():
			var s: UIKit.StarIcon = stars.get_child(idx)
			s.filled = true
			s.queue_redraw()
			UIKit.pop_in(s, 0.25)
			AudioManager.play_sfx("reward")
		)
		tw.tween_interval(0.35)
	var lines: Array = r.get("lines", [])
	var ring := UIKit.label("Evaluasi & pelajaran:", 32, UIKit.BLUE_DARK)
	ring.position = Vector2(80, 470)
	ring.size = Vector2(600, 44)
	p.add_child(ring)
	var review_scroll := ScrollContainer.new()
	review_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	review_scroll.position = Vector2(80, 520)
	review_scroll.size = Vector2(760, 300)
	p.add_child(review_scroll)
	var lv := VBoxContainer.new()
	lv.custom_minimum_size = Vector2(720, 0)
	lv.add_theme_constant_override("separation", 10)
	review_scroll.add_child(lv)
	var decisions: Array = r.get("decisions", [])
	if not decisions.is_empty():
		lv.add_child(UIKit.label("Keputusanmu:", 27, UIKit.BLUE_DARK))
		for decision in decisions:
			var good: bool = bool(decision.get("good", false))
			lv.add_child(UIKit.label(("✓ " if good else "↻ ") + String(decision.get("text", "")), 25, UIKit.GREEN if good else UIKit.YELLOW_DARK, HORIZONTAL_ALIGNMENT_LEFT, true))
	var changes: Array = r.get("relationships", [])
	if not changes.is_empty():
		lv.add_child(UIKit.label("Dampak hubungan:", 27, UIKit.BLUE_DARK))
		for change in changes:
			var delta: int = int(change.get("delta", 0))
			lv.add_child(UIKit.label("%s %s%d • %s" % [String(change.get("name", "")), "+" if delta > 0 else "", delta, String(change.get("status", ""))], 24, UIKit.GREEN if delta > 0 else UIKit.RED, HORIZONTAL_ALIGNMENT_LEFT, true))
	for ln in lines:
		lv.add_child(UIKit.label("• " + String(ln), 26, UIKit.INK, HORIZONTAL_ALIGNMENT_LEFT, true))
	var badges: Array = r.get("badges", [])
	var bp := Panel.new()
	bp.position = Vector2(880, 480)
	bp.size = Vector2(440, 300)
	var bcol: Color = UIKit.GRAY
	if not badges.is_empty():
		bcol = AchievementManager.BADGES[String(badges[0])]["color"]
	bp.add_theme_stylebox_override("panel", UIKit.box(bcol.lightened(0.6) if not badges.is_empty() else Color("#E3E8ED"), 30, bcol, 5))
	p.add_child(bp)
	if badges.is_empty():
		var nb := UIKit.label("Raih skor 60+ untuk mendapatkan badge level ini!", 28, Color("#6B7785"), HORIZONTAL_ALIGNMENT_CENTER, true)
		nb.position = Vector2(20, 90)
		nb.size = Vector2(400, 120)
		bp.add_child(nb)
	else:
		var bi: Dictionary = AchievementManager.BADGES[String(badges[0])]
		var l1 := UIKit.label("Badge baru!", 30, UIKit.INK, HORIZONTAL_ALIGNMENT_CENTER)
		l1.position = Vector2(0, 30)
		l1.size = Vector2(440, 40)
		bp.add_child(l1)
		var l2 := UIKit.label(String(bi["name"]), 42, bcol.darkened(0.3), HORIZONTAL_ALIGNMENT_CENTER, true)
		l2.position = Vector2(20, 100)
		l2.size = Vector2(400, 100)
		bp.add_child(l2)
		var l3 := UIKit.label(String(bi["desc"]), 24, UIKit.INK, HORIZONTAL_ALIGNMENT_CENTER, true)
		l3.position = Vector2(20, 200)
		l3.size = Vector2(400, 80)
		bp.add_child(l3)
		UIKit.pop_in(bp, 0.5)
	var skills := Panel.new()
	skills.add_theme_stylebox_override("panel", UIKit.box(Color("#F2F8FF"), 22, UIKit.BLUE_LIGHT, 3))
	skills.position = Vector2(880, 795)
	skills.size = Vector2(440, 48)
	p.add_child(skills)
	var pillars := "Literasi" if n == 1 else ("Empati" if n == 2 or n == 5 else "Tanggung jawab")
	var skill_text := "Kemampuan utama: " + pillars
	if n == 6:
		skill_text = "Kemampuan utama: Literasi • Empati • Tanggung jawab"
	var skill_label := UIKit.label(skill_text, 22, UIKit.BLUE_DARK, HORIZONTAL_ALIGNMENT_CENTER, true)
	skill_label.size = skills.size
	skills.add_child(skill_label)
	var row := HBoxContainer.new()
	row.position = Vector2(60, 850)
	row.size = Vector2(1280, 96)
	row.add_theme_constant_override("separation", 30)
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	p.add_child(row)
	var b1 := UIKit.button("ULANGI", "soft", 36, Vector2(270, 92))
	b1.pressed.connect(func(): GameManager.start_level(n))
	row.add_child(b1)
	var b4 := UIKit.button("REFLEKSI", "primary", 36, Vector2(290, 92))
	b4.pressed.connect(func(): _show_reflection(n, r))
	row.add_child(b4)
	var b3 := UIKit.button("MENU LEVEL", "primary", 36, Vector2(290, 92))
	b3.pressed.connect(func(): GameManager.go_select())
	row.add_child(b3)
	var b2 := UIKit.button("LANJUTKAN", "yellow", 36, Vector2(300, 92))
	b2.pressed.connect(func():
		if n >= 6:
			GameManager.go_to(GameManager.SCENE_ENDING)
		else:
			GameManager.start_level(n + 1)
	)
	row.add_child(b2)


## Refleksi edukasi 5 bagian: masalah, tindakan pemain, dampak, pelajaran, pertanyaan.
func _show_reflection(n: int, r: Dictionary) -> void:
	var all: Variant = UIKit.read_json("res://data/levels/reflections.json")
	var refl: Dictionary = {}
	if typeof(all) == TYPE_DICTIONARY:
		refl = (all as Dictionary).get(str(n), {})

	var ov := Control.new()
	UIKit.full_rect(ov)
	ov.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(ov)
	var dim := ColorRect.new()
	dim.color = Color(0.1, 0.2, 0.4, 0.6)
	UIKit.full_rect(dim)
	ov.add_child(dim)

	var p := Panel.new()
	p.add_theme_stylebox_override("panel", UIKit.skin_box("card", Color.WHITE, true))
	p.position = Vector2(300, 70)
	p.size = Vector2(1320, 940)
	ov.add_child(p)
	var head := UIKit.label("Refleksi Level %d" % n, 50, UIKit.BLUE_DARK, HORIZONTAL_ALIGNMENT_CENTER)
	head.position = Vector2(0, 22)
	head.size = Vector2(1320, 70)
	p.add_child(head)

	var sc := ScrollContainer.new()
	sc.position = Vector2(60, 104)
	sc.size = Vector2(1200, 720)
	p.add_child(sc)
	var v := VBoxContainer.new()
	v.custom_minimum_size = Vector2(1160, 0)
	v.add_theme_constant_override("separation", 12)
	sc.add_child(v)

	# 1. Ringkasan masalah
	_refl_section(v, "1. Masalahnya", String(refl.get("problem", "")))

	# 2. Tindakan pemain (dari riwayat keputusan level ini)
	var acts: Array = []
	for h in GameManager.history:
		if int(h.get("level", -1)) == n and acts.size() < 4:
			var tag := "Tindakan baik: " if bool(h.get("good", false)) else "Pilihan yang bisa diperbaiki: "
			acts.append(tag + String(h.get("text", "")))
	var act_text := "Kamu menyelesaikan misi dengan caramu sendiri."
	if not acts.is_empty():
		act_text = "\n".join(PackedStringArray(acts))
	_refl_section(v, "2. Yang kamu lakukan", act_text)

	# 3. Dampak tindakan
	var dampak := RelationshipManager.summary_line(n)
	if dampak == "":
		dampak = "Hubunganmu dengan teman-teman tetap seperti sebelumnya."
	_refl_section(v, "3. Dampaknya", "Skormu %d. %s" % [int(r.get("score", 0)), dampak])

	# 4. Pelajaran
	var lessons: Array = refl.get("lessons", [])
	var lesson_text := ""
	for i in lessons.size():
		lesson_text += "- " + String(lessons[i])
		if i < lessons.size() - 1:
			lesson_text += "\n"
	_refl_section(v, "4. Pelajaran", lesson_text)

	# 5. Pertanyaan refleksi
	_refl_section(v, "5. Pertanyaan untukmu", String(refl.get("question", "")))

	var close := UIKit.button("TUTUP", "primary", 38, Vector2(340, 92))
	close.position = Vector2(490, 812)
	close.size = Vector2(340, 92)
	close.pressed.connect(func(): ov.queue_free())
	p.add_child(close)
	AudioManager.play_sfx("click")
	UIKit.pop_in(p, 0.25)


func _refl_section(parent: VBoxContainer, heading: String, body: String) -> void:
	parent.add_child(UIKit.label(heading, 30, UIKit.BLUE_DARK))
	parent.add_child(UIKit.label(body, 26, UIKit.INK, HORIZONTAL_ALIGNMENT_LEFT, true))
