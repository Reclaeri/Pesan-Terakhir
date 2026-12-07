class_name LevelSelection
extends Control
## Pilih level (1920x1080). Atas: judul kiri, tiga chip statistik kanan (progres, bintang, skor).
## Tengah: kartu 3x2 dengan panah antar kartu. Bawah: lencana, lalu tombol Menu Utama / Buku Digital / Lihat Ending.


func _ready() -> void:
	AudioManager.play_music("menu")
	UIKit.full_rect(self)
	var bg: TextureRect = UIKit.background("res://assets/backgrounds/bg_sekolah.png")
	add_child(bg)
	UIKit.drift(bg)
	var veil := ColorRect.new()
	veil.color = Color(1, 1, 1, 0.12)
	veil.mouse_filter = Control.MOUSE_FILTER_IGNORE
	UIKit.full_rect(veil)
	add_child(veil)
	add_child(UIKit.edge_shade(true, 0.22, 0.22))
	add_child(UIKit.edge_shade(false, 0.32, 0.28))
	_build_header()
	var next_open: int = _next_level()
	for i in 6:
		_card(i + 1, Vector2(70 + (i % 3) * 600, 146 + (i / 3) * 330), i + 1 == next_open)
	_build_arrows()
	_build_badges()
	var back: Button = UIKit.icon_text_button("Menu Utama", "ic_home", "primary", 36, Vector2(360, 92))
	back.position = Vector2(70, 952)
	back.size = Vector2(360, 92)
	back.pressed.connect(func(): SceneManager.go_menu())
	add_child(back)
	var bk: Button = UIKit.icon_text_button("Buku Digital", "book", "yellow", 38, Vector2(400, 92))
	bk.position = Vector2(760, 952)
	bk.size = Vector2(400, 92)
	bk.pressed.connect(func():
		AudioManager.play_sfx("click")
		add_child(DigitalBook.new())
	)
	add_child(bk)
	if LevelManager.is_completed(6):
		var end: Button = UIKit.icon_text_button("Lihat Ending", "trophy", "yellow", 36, Vector2(380, 92))
		end.position = Vector2(1450, 952)
		end.size = Vector2(380, 92)
		end.pressed.connect(func(): SceneManager.go_ending())
		add_child(end)


func _unhandled_input(ev: InputEvent) -> void:
	if not ev.is_action_pressed("ui_cancel"):
		return
	for c in get_children():
		if c is DigitalBook:
			return
	get_viewport().set_input_as_handled()
	SceneManager.go_menu()


func _next_level() -> int:
	for n in 6:
		if LevelManager.is_unlocked(n + 1) and not LevelManager.is_completed(n + 1):
			return n + 1
	return 0


func _build_header() -> void:
	var head := Panel.new()
	head.add_theme_stylebox_override("panel", UIKit.skin_box("blue"))
	head.position = Vector2(70, 24)
	head.size = Vector2(560, 96)
	head.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(head)
	var tl := UIKit.label("Pilih Level", 62, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER)
	tl.position = Vector2(110, 0)
	tl.size = Vector2(430, 88)
	tl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	tl.add_theme_color_override("font_outline_color", Color("#12389A"))
	tl.add_theme_constant_override("outline_size", 8)
	head.add_child(tl)
	var tro: TextureRect = UIKit.kit_rect("trophy", Vector2(120, 112))
	tro.position = Vector2(40, 6)
	add_child(tro)
	UIKit.bob(tro, 4.0, 1.3)
	var pct: int = LevelManager.progress_percent()
	# chip 1: progres + bar
	var c1 := _chip(Vector2(680, 28), Vector2(520, 88))
	var l1 := UIKit.label("Progres %d%%" % pct, 28, UIKit.INK, HORIZONTAL_ALIGNMENT_LEFT)
	l1.position = Vector2(28, 0)
	l1.size = Vector2(190, 78)
	l1.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	c1.add_child(l1)
	var bar := ProgressBar.new()
	bar.min_value = 0
	bar.max_value = 100
	bar.value = pct
	bar.show_percentage = false
	bar.position = Vector2(224, 17)
	bar.size = Vector2(270, 40)
	var tr := StyleBoxFlat.new()
	tr.bg_color = Color("#2A6BE0")
	tr.set_corner_radius_all(20)
	tr.set_border_width_all(5)
	tr.border_color = Color("#12389A")
	var fl := StyleBoxFlat.new()
	fl.bg_color = Color("#FFC21A")
	fl.set_corner_radius_all(20)
	fl.set_border_width_all(3)
	fl.border_color = Color("#D58A00")
	bar.add_theme_stylebox_override("background", tr)
	bar.add_theme_stylebox_override("fill", fl)
	c1.add_child(bar)
	UIKit.fill_bar(bar, float(pct), 1.0, 0.4)
	# chip 2: bintang
	var c2 := _chip(Vector2(1220, 28), Vector2(300, 88))
	var st: TextureRect = UIKit.kit_rect("star", Vector2(60, 56))
	st.position = Vector2(26, 10)
	c2.add_child(st)
	var l2 := UIKit.label("%d/18" % ScoreManager.total_stars(), 38, UIKit.INK, HORIZONTAL_ALIGNMENT_LEFT)
	l2.position = Vector2(104, 0)
	l2.size = Vector2(180, 78)
	l2.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	c2.add_child(l2)
	# chip 3: skor
	var c3 := _chip(Vector2(1540, 28), Vector2(290, 88))
	var md: TextureRect = UIKit.kit_rect("medal", Vector2(56, 62))
	md.position = Vector2(26, 7)
	c3.add_child(md)
	var l3 := UIKit.label("%d" % ScoreManager.total_score(), 38, UIKit.INK, HORIZONTAL_ALIGNMENT_LEFT)
	l3.position = Vector2(100, 0)
	l3.size = Vector2(180, 78)
	l3.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	c3.add_child(l3)
	UIKit.stagger_in([c1, c2, c3], 0.1, 0.1, Vector2(0, -24), 0.35)


func _chip(pos: Vector2, sz: Vector2) -> Panel:
	var p := Panel.new()
	p.add_theme_stylebox_override("panel", UIKit.skin_box("white"))
	p.position = pos
	p.size = sz
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(p)
	return p


## Panah kecil di celah antar kartu (1>2>3 dan 4>5>6) supaya urutan level terbaca.
func _build_arrows() -> void:
	for row in 2:
		for col in 2:
			var a: TextureRect = UIKit.kit_rect("arrow_right", Vector2(34, 26))
			a.position = Vector2(633 + col * 600, 146 + row * 330 + 137)
			a.modulate = Color(1, 1, 1, 0.95)
			add_child(a)
			UIKit.stagger_in([a], 0.7 + float(row * 2 + col) * 0.08, 0.0, Vector2.ZERO, 0.3)


func _build_badges() -> void:
	var cap := UIKit.label("LENCANA", 26, Color.WHITE, HORIZONTAL_ALIGNMENT_LEFT)
	cap.position = Vector2(76, 786)
	cap.size = Vector2(300, 38)
	cap.add_theme_color_override("font_outline_color", Color("#12389A"))
	cap.add_theme_constant_override("outline_size", 6)
	add_child(cap)
	var bx: int = 70
	for id in AchievementManager.ORDER:
		var info_b: Dictionary = AchievementManager.BADGES[id]
		var have: bool = AchievementManager.has_badge(id)
		var p := Panel.new()
		var c: Color = info_b["color"]
		p.add_theme_stylebox_override("panel", UIKit.box(c.lightened(0.6) if have else Color("#E3E8ED"), 24, c if have else UIKit.GRAY, 4))
		p.position = Vector2(bx, 830)
		p.size = Vector2(278, 76)
		p.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(p)
		UIKit.stagger_in([p], 0.9 + float((bx - 70) / 292) * 0.07, 0.0, Vector2(0, 24), 0.35)
		if have:
			var m: TextureRect = UIKit.kit_rect("medal", Vector2(54, 62))
			m.position = Vector2(8, 7)
			p.add_child(m)
		var l := UIKit.label(String(info_b["name"]) if have else "???", 23, UIKit.INK, HORIZONTAL_ALIGNMENT_CENTER, true)
		l.position = Vector2(60 if have else 0, 0)
		l.size = Vector2(212 if have else 278, 76)
		l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		p.add_child(l)
		bx += 292


func _card(n: int, pos: Vector2, is_next: bool) -> void:
	var info: Dictionary = LevelManager.info(n)
	var open: bool = LevelManager.is_unlocked(n)
	var done: bool = LevelManager.is_completed(n)
	var card := Panel.new()
	card.position = pos
	card.size = Vector2(560, 300)
	var skin_name: String = "card_lock"
	if open:
		skin_name = "card_gold" if is_next else "card"
	card.add_theme_stylebox_override("panel", UIKit.skin_box(skin_name, Color.WHITE, true))
	add_child(card)
	# lencana nomor
	var num := Panel.new()
	num.add_theme_stylebox_override("panel", UIKit.box(Color("#2F6BE0") if open else UIKit.GRAY, 38, Color.WHITE, 5, true))
	num.position = Vector2(26, 24)
	num.size = Vector2(76, 76)
	num.mouse_filter = Control.MOUSE_FILTER_IGNORE
	card.add_child(num)
	var nl := UIKit.label(str(n), 46, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER)
	nl.size = Vector2(76, 70)
	nl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	num.add_child(nl)
	var t := UIKit.label(String(info["title"]), 32, UIKit.NAVY if open else Color("#7C8794"), HORIZONTAL_ALIGNMENT_LEFT, true)
	t.position = Vector2(120, 22)
	t.size = Vector2(360 if done else 420, 90)
	t.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	card.add_child(t)
	if done:
		var ck: TextureRect = UIKit.kit_rect("check", Vector2(62, 62))
		ck.position = Vector2(488, 26)
		card.add_child(ck)
	# ilustrasi level dari kit aset
	var lv: TextureRect = UIKit.kit_rect("level_%d" % n, Vector2(150, 100))
	lv.position = Vector2(30, 108)
	lv.modulate = Color.WHITE if open else Color(0.6, 0.65, 0.72, 0.8)
	card.add_child(lv)
	# teks tujuan: maksimal 3 baris, tidak pernah menyentuh baris bawah (bintang / tombol)
	var g := UIKit.label(String(info["goal"]), 21, Color("#3D4F6B") if open else Color("#8A96A3"), HORIZONTAL_ALIGNMENT_LEFT, true)
	g.position = Vector2(196, 106)
	g.size = Vector2(340, 104)
	g.add_theme_constant_override("line_spacing", -3)
	g.max_lines_visible = 3
	g.clip_text = true
	card.add_child(g)
	if not open:
		# gembok besar di atas ilustrasi level yang masih terkunci
		var big := UIKit.LockIcon.new()
		big.size = Vector2(64, 72)
		big.position = lv.position + (lv.size - big.size) / 2.0
		card.add_child(big)
	if open:
		var sr := UIKit.stars_row(ScoreManager.stars_of(n), 3, 48)
		sr.position = Vector2(30, 222)
		card.add_child(sr)
		var st := UIKit.label("Ayo main!" if not done else "Skor terbaik: %d" % ScoreManager.score_of(n), 30, UIKit.BLUE_DARK, HORIZONTAL_ALIGNMENT_RIGHT)
		st.position = Vector2(190, 218)
		st.size = Vector2(340, 56)
		st.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		if is_next and not done:
			var play := Panel.new()
			play.add_theme_stylebox_override("panel", UIKit.skin_box("yellow", Color.WHITE, false, 68))
			play.position = Vector2(290, 212)
			play.size = Vector2(240, 68)
			play.mouse_filter = Control.MOUSE_FILTER_IGNORE
			card.add_child(play)
			UIKit.pulse(play, 0.05, 0.7)
			var pl := UIKit.label("Ayo main!", 30, Color("#5A3A00"), HORIZONTAL_ALIGNMENT_CENTER)
			pl.size = Vector2(240, 58)
			pl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
			play.add_child(pl)
			st.queue_free()
		else:
			card.add_child(st)
	else:
		var pill := Panel.new()
		pill.add_theme_stylebox_override("panel", UIKit.skin_box("soft", Color.WHITE, false, 68))
		pill.position = Vector2(236, 212)
		pill.size = Vector2(300, 68)
		pill.mouse_filter = Control.MOUSE_FILTER_IGNORE
		card.add_child(pill)
		var lk := UIKit.LockIcon.new()
		lk.position = Vector2(20, 8)
		lk.size = Vector2(40, 45)
		pill.add_child(lk)
		# satu baris saja agar tidak meluber keluar pil
		var tx := UIKit.label("Selesaikan Level %d" % maxi(n - 1, 1), 22, Color("#1F4FB0"), HORIZONTAL_ALIGNMENT_LEFT)
		tx.position = Vector2(72, 0)
		tx.size = Vector2(220, 56)
		tx.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		tx.clip_text = true
		pill.add_child(tx)
	card.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND if open else Control.CURSOR_FORBIDDEN
	card.gui_input.connect(func(ev: InputEvent):
		if ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT:
			if open:
				AudioManager.play_sfx("click")
				GameManager.start_level(n)
			else:
				AudioManager.play_sfx("wrong")
				UIKit.shake(card)
	)
	if open:
		card.mouse_entered.connect(func():
			AudioManager.play_sfx("hover")
			card.z_index = 1
			card.pivot_offset = card.size / 2.0
			card.create_tween().tween_property(card, "scale", Vector2(1.03, 1.03), 0.1)
		)
		card.mouse_exited.connect(func():
			card.z_index = 0
			card.create_tween().tween_property(card, "scale", Vector2.ONE, 0.1)
		)
	UIKit.stagger_in([card], 0.15 + float(n - 1) * 0.09, 0.0, Vector2(0, 40), 0.4)
	if is_next and not done:
		UIKit.shimmer(card, 1.4, 1.0)
