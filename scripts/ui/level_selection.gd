class_name LevelSelection
extends Control
## Pilih level: kartu terkunci/terbuka/selesai, bintang, progres, badge. Tampilan mengikuti referensi InvestaKidz.


func _ready() -> void:
	AudioManager.play_music("menu")
	UIKit.full_rect(self)
	add_child(UIKit.background("res://assets/backgrounds/bg_sekolah.png"))
	var veil := ColorRect.new()
	veil.color = Color(1, 1, 1, 0.12)
	veil.mouse_filter = Control.MOUSE_FILTER_IGNORE
	UIKit.full_rect(veil)
	add_child(veil)
	_build_header()
	var next_open: int = _next_level()
	for i in 6:
		_card(i + 1, Vector2(70 + (i % 3) * 600, 206 + (i / 3) * 330), i + 1 == next_open)
	_build_badges()
	var back: Button = UIKit.icon_text_button("Menu Utama", "ic_home", "primary", 36, Vector2(360, 92))
	back.position = Vector2(70, 960)
	back.size = Vector2(360, 92)
	back.pressed.connect(func(): GameManager.go_menu())
	add_child(back)
	var bk: Button = UIKit.icon_text_button("Buku Digital", "book", "yellow", 38, Vector2(400, 92))
	bk.position = Vector2(760, 960)
	bk.size = Vector2(400, 92)
	bk.pressed.connect(func():
		AudioManager.play_sfx("click")
		add_child(DigitalBook.new())
	)
	add_child(bk)
	if LevelManager.is_completed(6):
		var end: Button = UIKit.icon_text_button("Lihat Ending", "trophy", "yellow", 36, Vector2(380, 92))
		end.position = Vector2(1470, 960)
		end.size = Vector2(380, 92)
		end.pressed.connect(func(): GameManager.go_to(GameManager.SCENE_ENDING))
		add_child(end)


func _next_level() -> int:
	for n in 6:
		if LevelManager.is_unlocked(n + 1) and not LevelManager.is_completed(n + 1):
			return n + 1
	return 0


func _build_header() -> void:
	var head := Panel.new()
	head.add_theme_stylebox_override("panel", UIKit.skin_box("blue"))
	head.position = Vector2(90, 20)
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
	tro.position = Vector2(-20, -18)
	add_child(tro)
	tro.position = Vector2(60, 6)
	var stat := Panel.new()
	stat.add_theme_stylebox_override("panel", UIKit.skin_box("white"))
	stat.position = Vector2(110, 112)
	stat.size = Vector2(1000, 84)
	stat.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(stat)
	var pct: int = LevelManager.progress_percent()
	var info := UIKit.label("Progres %d%%     |     Bintang %d/18     |     Total Skor %d" % [pct, ScoreManager.total_stars(), ScoreManager.total_score()], 28, UIKit.INK, HORIZONTAL_ALIGNMENT_CENTER)
	info.size = Vector2(1000, 70)
	info.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	stat.add_child(info)
	var bar := ProgressBar.new()
	bar.min_value = 0
	bar.max_value = 100
	bar.value = pct
	bar.show_percentage = false
	bar.position = Vector2(1260, 56)
	bar.size = Vector2(560, 44)
	var tr := StyleBoxFlat.new()
	tr.bg_color = Color("#2A6BE0")
	tr.set_corner_radius_all(22)
	tr.set_border_width_all(5)
	tr.border_color = Color("#12389A")
	var fl := StyleBoxFlat.new()
	fl.bg_color = Color("#FFC21A")
	fl.set_corner_radius_all(22)
	fl.set_border_width_all(3)
	fl.border_color = Color("#D58A00")
	bar.add_theme_stylebox_override("background", tr)
	bar.add_theme_stylebox_override("fill", fl)
	add_child(bar)
	var st: TextureRect = UIKit.kit_rect("star", Vector2(100, 94))
	st.position = Vector2(1210, 32)
	add_child(st)


func _build_badges() -> void:
	var bx: int = 70
	for id in AchievementManager.ORDER:
		var info_b: Dictionary = AchievementManager.BADGES[id]
		var have: bool = AchievementManager.has_badge(id)
		var p := Panel.new()
		var c: Color = info_b["color"]
		p.add_theme_stylebox_override("panel", UIKit.box(c.lightened(0.6) if have else Color("#E3E8ED"), 24, c if have else UIKit.GRAY, 4))
		p.position = Vector2(bx, 868)
		p.size = Vector2(278, 76)
		p.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(p)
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
	card.size = Vector2(570, 316)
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
	t.size = Vector2(430, 90)
	t.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	card.add_child(t)
	# ilustrasi level dari kit aset
	var lv: TextureRect = UIKit.kit_rect("level_%d" % n, Vector2(150, 100))
	lv.position = Vector2(30, 120)
	lv.modulate = Color.WHITE if open else Color(0.6, 0.65, 0.72, 0.8)
	card.add_child(lv)
	var g := UIKit.label(String(info["goal"]), 23, Color("#3D4F6B") if open else Color("#8A96A3"), HORIZONTAL_ALIGNMENT_LEFT, true)
	g.position = Vector2(196, 120)
	g.size = Vector2(350, 100)
	card.add_child(g)
	if open:
		var sr := UIKit.stars_row(ScoreManager.stars_of(n), 3, 50)
		sr.position = Vector2(30, 236)
		card.add_child(sr)
		var st := UIKit.label("Ayo main!" if not done else "Skor terbaik: %d" % ScoreManager.score_of(n), 30, UIKit.BLUE_DARK, HORIZONTAL_ALIGNMENT_RIGHT)
		st.position = Vector2(200, 246)
		st.size = Vector2(340, 44)
		if is_next and not done:
			var play := Panel.new()
			play.add_theme_stylebox_override("panel", UIKit.skin_box("yellow"))
			play.position = Vector2(300, 224)
			play.size = Vector2(240, 84)
			play.mouse_filter = Control.MOUSE_FILTER_IGNORE
			card.add_child(play)
			var pl := UIKit.label("Ayo main!", 30, Color("#5A3A00"), HORIZONTAL_ALIGNMENT_CENTER)
			pl.size = Vector2(240, 72)
			pl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
			play.add_child(pl)
			st.queue_free()
		else:
			card.add_child(st)
	else:
		var pill := Panel.new()
		pill.add_theme_stylebox_override("panel", UIKit.skin_box("soft"))
		pill.position = Vector2(230, 224)
		pill.size = Vector2(310, 84)
		pill.mouse_filter = Control.MOUSE_FILTER_IGNORE
		card.add_child(pill)
		var lk := UIKit.LockIcon.new()
		lk.position = Vector2(14, 14)
		lk.size = Vector2(46, 52)
		pill.add_child(lk)
		var tx := UIKit.label("Selesaikan level sebelumnya", 20, Color("#1F4FB0"), HORIZONTAL_ALIGNMENT_LEFT, true)
		tx.position = Vector2(66, 0)
		tx.size = Vector2(236, 70)
		tx.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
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
			card.pivot_offset = card.size / 2.0
			card.create_tween().tween_property(card, "scale", Vector2(1.03, 1.03), 0.1)
		)
		card.mouse_exited.connect(func(): card.create_tween().tween_property(card, "scale", Vector2.ONE, 0.1))
