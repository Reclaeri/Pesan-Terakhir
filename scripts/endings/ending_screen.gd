class_name EndingScreen
extends Control
## Ending (good/neutral/bad) lalu ringkasan hasil akhir.

const TIPS := {
	"checked_fake_news": "Periksa sumber sebelum percaya atau membagikan kabar.",
	"helped_bima": "Bantu teman yang terkena candaan menyakitkan.",
	"protected_privacy": "Minta izin dan lindungi data pribadi teman.",
	"resolved_conflict": "Tarik napas dan balas dengan kata-kata yang baik saat konflik.",
	"supported_friend": "Ajak teman yang sendirian untuk bergabung.",
	"asked_teacher_for_help": "Minta bantuan orang dewasa tepercaya saat masalah terlalu besar.",
}

var _dlg: DialogueBox


func _ready() -> void:
	AudioManager.play_music("ending")
	AudioManager.play_voice("vo_12")
	UIKit.full_rect(self)
	var kind: String = _kind()
	GameManager.game_completed = true
	SaveManager.save_game()
	var img := "res://assets/illustrations/ilustrasi_ending.png"
	if kind == "neutral":
		img = "res://assets/illustrations/ilustrasi_pengucilan.png"
	elif kind == "bad":
		img = "res://assets/illustrations/ilustrasi_konflik_chat.png"
	var bg := UIKit.background(img)
	if kind == "bad":
		bg.modulate = Color(0.7, 0.74, 0.86)
	add_child(bg)
	UIKit.fade_in(bg, 1.0)
	var titles := {"good": "SATU GRUP, SATU KELUARGA", "neutral": "PESAN YANG TERABAIKAN", "bad": "GRUP YANG TERPECAH"}
	var tp := Panel.new()
	tp.add_theme_stylebox_override("panel", UIKit.box(Color(1, 1, 1, 0.94), 30, UIKit.YELLOW_DARK, 5, true))
	tp.position = Vector2(360, 30)
	tp.size = Vector2(1200, 100)
	add_child(tp)
	var tl := UIKit.label(String(titles[kind]), 50, UIKit.BLUE_DARK, HORIZONTAL_ALIGNMENT_CENTER)
	tl.size = Vector2(1200, 100)
	tl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	tp.add_child(tl)
	_dlg = DialogueBox.new()
	_dlg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_dlg)
	await get_tree().create_timer(0.8).timeout
	await _dlg.play(_lines(kind) + _epilogue(kind))
	_show_result(kind)


## Jenis ending yang ditampilkan. Scene ending khusus menimpa fungsi ini.
func _kind() -> String:
	return GameManager.ending_kind()


func _lines(kind: String) -> Array:
	match kind:
		"good":
			return [
				["narator", "Pagi berikutnya, grup KELAS 5 CERIA kembali ramai, tetapi kali ini dengan tawa yang menyenangkan semua orang."],
				["bu_rani", "Ibu bangga pada kalian. Kalian memeriksa informasi, melindungi privasi, dan saling peduli."],
				["bima", "Terima kasih, Raka. Sekarang aku merasa punya banyak teman."],
				["raka", "Satu pesan bisa mengubah segalanya. Ayo kita pakai untuk kebaikan!"],
			]
		"neutral":
			return [
				["narator", "Hubungan teman-teman mulai membaik, tetapi masih ada hal yang belum selesai."],
				["naya", "Rasanya sudah lebih baik, ya. Tapi masih ada yang canggung."],
				["raka", "Mungkin masih ada langkah yang bisa kuperbaiki. Aku ingin mencoba lagi."],
				["bu_rani", "Tidak apa-apa. Belajar itu proses. Kamu sudah melangkah ke arah yang baik."],
			]
	return [
		["narator", "Suasana grup menjadi tidak nyaman. Beberapa teman diam, beberapa saling menjauh."],
		["bu_rani", "Ini bukan akhir, Raka. Semua orang bisa belajar dan memperbaiki keadaan."],
		["raka", "Aku mau mencoba lagi. Mungkin ada langkah yang bisa kulakukan dengan lebih baik."],
		["narator", "Kamu boleh mengulang level mana pun untuk memperbaiki keputusanmu."],
	]


## Baris penutup tambahan yang bergantung pada flag dan hubungan yang benar-benar terjadi.
func _epilogue(kind: String) -> Array:
	var out: Array = []
	if kind == "good":
		return out
	if not GameManager.get_flag("asked_teacher_for_help"):
		out.append(["bu_rani", "Kalau masalahnya sudah terlalu besar, kamu boleh bercerita kepada Ibu atau orang dewasa tepercaya lainnya."])
	elif RelationshipManager.value_of("bima") < 50:
		out.append(["bima", "Aku masih butuh waktu, tapi aku senang kamu mau mencoba lagi."])
	if GameManager.get_flag("laughed_at_bima") or GameManager.get_flag("joked_about_photo"):
		out.append(["naya", "Candaan yang membuat teman malu masih terasa sampai sekarang. Tapi kita bisa memperbaikinya."])
	elif not GameManager.get_flag("resolved_conflict"):
		out.append(["dito", "Aku dan Raka masih agak canggung. Mungkin kami perlu bicara lagi dengan tenang."])
	return out


func _show_result(kind: String) -> void:
	var pw := 1400.0
	var p := Panel.new()
	p.add_theme_stylebox_override("panel", UIKit.skin_box("card", Color.WHITE, true))
	p.position = Vector2(260, 40)
	p.size = Vector2(pw, 1000)
	add_child(p)
	UIKit.pop_in(p, 0.4)

	# Judul
	var banner := Panel.new()
	banner.add_theme_stylebox_override("panel", UIKit.skin_box("blue"))
	banner.position = Vector2((pw - 600.0) / 2.0, 14)
	banner.size = Vector2(600, 84)
	banner.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p.add_child(banner)
	var tl := _txt(banner, "Hasil Akhir", Rect2(20, 0, 560, 78), 48, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER)
	tl.add_theme_color_override("font_outline_color", Color("#12389A"))
	tl.add_theme_constant_override("outline_size", 6)

	# Kartu statistik
	var stats := [
		{"label": "Total skor", "to": ScoreManager.total_score(), "fmt": "%d", "color": UIKit.BLUE},
		{"label": "Bintang", "to": ScoreManager.total_stars(), "fmt": "%d/18", "color": UIKit.YELLOW_DARK},
		{"label": "Rata-rata", "to": int(ScoreManager.average_score()), "fmt": "%d", "color": UIKit.GREEN},
	]
	var sw: float = (pw - 100.0 - 2.0 * 24.0) / 3.0
	for k in stats.size():
		var st: Dictionary = stats[k]
		var c: Color = st["color"]
		var card := Panel.new()
		card.add_theme_stylebox_override("panel", UIKit.box(Color("#F4F8FF"), 24, c.lightened(0.45), 3))
		card.position = Vector2(50.0 + k * (sw + 24.0), 112)
		card.size = Vector2(sw, 100)
		card.mouse_filter = Control.MOUSE_FILTER_IGNORE
		p.add_child(card)
		var vl := _txt(card, "0", Rect2(10, 6, sw - 20.0, 58), 48, c.darkened(0.15), HORIZONTAL_ALIGNMENT_CENTER)
		UIKit.count_up(vl, int(st["to"]), 1.0, String(st["fmt"]), 0.5 + float(k) * 0.12)
		UIKit.stagger_in([card], 0.3 + float(k) * 0.12, 0.0, Vector2(0, 26), 0.35)
		_txt(card, String(st["label"]), Rect2(10, 62, sw - 20.0, 32), 24, Color("#55657A"), HORIZONTAL_ALIGNMENT_CENTER)

	# Badge
	var got := 0
	for id in AchievementManager.ORDER:
		if AchievementManager.has_badge(String(id)):
			got += 1
	_heading(p, "Badge  (%d/%d)" % [got, AchievementManager.ORDER.size()], 50, 228)
	var bw: float = (pw - 100.0 - 2.0 * 20.0) / 3.0
	var i := 0
	for id in AchievementManager.ORDER:
		var bi: Dictionary = AchievementManager.BADGES[id]
		var have: bool = AchievementManager.has_badge(String(id))
		var c: Color = bi["color"]
		var bp := Panel.new()
		bp.add_theme_stylebox_override("panel", UIKit.box(c.lightened(0.6) if have else Color("#E8ECF0"), 26, c if have else UIKit.GRAY, 4))
		bp.position = Vector2(50.0 + float(i % 3) * (bw + 20.0), 272.0 + float(i / 3) * 80.0)
		bp.size = Vector2(bw, 68)
		bp.mouse_filter = Control.MOUSE_FILTER_IGNORE
		p.add_child(bp)
		UIKit.stagger_in([bp], 0.75 + float(i) * 0.08, 0.0, Vector2.ZERO, 0.3, true)
		var dot := Panel.new()
		dot.add_theme_stylebox_override("panel", UIKit.box(c if have else UIKit.GRAY, 20, Color.WHITE, 3))
		dot.position = Vector2(16, 14)
		dot.size = Vector2(40, 40)
		dot.mouse_filter = Control.MOUSE_FILTER_IGNORE
		bp.add_child(dot)
		if have:
			var tk := Tick.new()
			tk.size = Vector2(40, 40)
			dot.add_child(tk)
		else:
			_txt(dot, "?", Rect2(0, 0, 40, 38), 24, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER)
		var bname: String = String(bi["name"]) if have else "Belum diraih"
		_txt(bp, bname, Rect2(68, 4, bw - 84.0, 60), _fit(bname, bw - 84.0, 60.0, 28, 20, 2), UIKit.INK if have else Color("#6B7785"))
		i += 1

	# Hubungan
	_heading(p, "Hubungan dengan teman", 50, 440)
	var cw: float = (pw - 100.0 - 4.0 * 16.0) / 5.0
	for k in RelationshipManager.CHARS.size():
		var who: String = String(RelationshipManager.CHARS[k])
		var v: int = RelationshipManager.value_of(who)
		var col: Color = DialogueManager.color_of(who)
		var rc := Panel.new()
		rc.add_theme_stylebox_override("panel", UIKit.box(Color.WHITE, 24, col.lightened(0.35), 3))
		rc.position = Vector2(50.0 + k * (cw + 16.0), 484)
		rc.size = Vector2(cw, 118)
		rc.mouse_filter = Control.MOUSE_FILTER_IGNORE
		p.add_child(rc)
		UIKit.stagger_in([rc], 1.2 + float(k) * 0.1, 0.0, Vector2(0, 24), 0.35)
		var av: Control = UIKit.avatar(who, 60)
		av.position = Vector2(14, 12)
		rc.add_child(av)
		_txt(rc, String(RelationshipManager.NAMES[who]), Rect2(84, 10, cw - 96.0, 32), 26, UIKit.BLUE_DARK)
		_txt(rc, RelationshipManager.label_of(who), Rect2(84, 40, cw - 96.0, 32), _fit(RelationshipManager.label_of(who), cw - 96.0, 32.0, 22, 16, 1), col.darkened(0.25))
		var bar := ProgressBar.new()
		bar.min_value = 0
		bar.max_value = 100
		bar.value = v
		bar.show_percentage = false
		bar.position = Vector2(16, 86)
		bar.size = Vector2(cw - 32.0, 16)
		bar.add_theme_stylebox_override("fill", UIKit.box(col, 8))
		bar.add_theme_stylebox_override("background", UIKit.box(Color("#E3E8ED"), 8))
		rc.add_child(bar)
		UIKit.fill_bar(bar, float(v), 0.8, 1.3 + float(k) * 0.1)

	# Refleksi
	_heading(p, "Refleksi", 50, 616)
	var tips: Array = []
	for f in GameManager.FLAG_NAMES:
		if not GameManager.get_flag(f):
			tips.append(String(TIPS[f]))
	if tips.is_empty():
		var ok := Panel.new()
		ok.add_theme_stylebox_override("panel", UIKit.box(Color("#E6F6EC"), 24, UIKit.GREEN, 3))
		ok.position = Vector2(50, 660)
		ok.size = Vector2(pw - 100.0, 120)
		ok.mouse_filter = Control.MOUSE_FILTER_IGNORE
		p.add_child(ok)
		UIKit.stagger_in([ok], 1.8, 0.0, Vector2(0, 24), 0.4)
		var ck := Panel.new()
		ck.add_theme_stylebox_override("panel", UIKit.box(UIKit.GREEN, 30, Color.WHITE, 3))
		ck.position = Vector2(26, 28)
		ck.size = Vector2(64, 64)
		ck.mouse_filter = Control.MOUSE_FILTER_IGNORE
		ok.add_child(ck)
		var tk2 := Tick.new()
		tk2.size = Vector2(64, 64)
		ck.add_child(tk2)
		_txt(ok, "Kamu melakukan semua langkah baik. Kamu warga digital yang bijak!", Rect2(114, 10, pw - 100.0 - 140.0, 100), 34, Color("#1E8E55"))
	else:
		var tw: float = (pw - 100.0 - 20.0) / 2.0
		var th := 62.0
		for k in tips.size():
			var tp := Panel.new()
			tp.add_theme_stylebox_override("panel", UIKit.box(Color("#FFF6DD"), 20, Color("#F2CF73"), 3))
			tp.position = Vector2(50.0 + float(k % 2) * (tw + 20.0), 660.0 + float(k / 2) * (th + 10.0))
			tp.size = Vector2(tw, th)
			tp.mouse_filter = Control.MOUSE_FILTER_IGNORE
			p.add_child(tp)
			UIKit.stagger_in([tp], 1.8 + float(k) * 0.08, 0.0, Vector2(0, 20), 0.35)
			var tag := Panel.new()
			tag.add_theme_stylebox_override("panel", UIKit.box(UIKit.YELLOW, 18, UIKit.YELLOW_DARK, 2))
			tag.position = Vector2(14, 13)
			tag.size = Vector2(36, 36)
			tag.mouse_filter = Control.MOUSE_FILTER_IGNORE
			tp.add_child(tag)
			_txt(tag, "!", Rect2(0, 0, 36, 34), 22, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER)
			var t: String = String(tips[k])
			_txt(tp, "Coba lagi: " + t, Rect2(62, 3, tw - 78.0, th - 6.0), _fit("Coba lagi: " + t, tw - 78.0, th - 6.0, 22, 16, 2), UIKit.INK)

	# Tombol
	var row := HBoxContainer.new()
	row.position = Vector2(40, 900)
	row.size = Vector2(pw - 80.0, 80)
	row.add_theme_constant_override("separation", 24)
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	p.add_child(row)
	var b1 := UIKit.button("MENU LEVEL", "primary", 30, Vector2(280, 76))
	b1.pressed.connect(func(): SceneManager.go_select())
	row.add_child(b1)
	if kind != "good":
		var b2 := UIKit.button("PERBAIKI KEPUTUSAN", "yellow", 28, Vector2(360, 76))
		b2.pressed.connect(func(): SceneManager.go_select())
		row.add_child(b2)
	var b3 := UIKit.button("MENU UTAMA", "soft", 30, Vector2(280, 76))
	b3.pressed.connect(func(): SceneManager.go_menu())
	row.add_child(b3)
	var b4 := UIKit.button("EVALUASI AKHIR", "primary", 28, Vector2(320, 76))
	b4.pressed.connect(func(): SceneManager.go_to(SceneManager.SCENE_EVALUATION))
	row.add_child(b4)
	UIKit.stagger_in(row.get_children(), 2.1, 0.08, Vector2.ZERO, 0.35, true)


func _heading(parent: Control, txt: String, x: float, y: float) -> void:
	var bar := Panel.new()
	bar.add_theme_stylebox_override("panel", UIKit.box(UIKit.BLUE, 4))
	bar.position = Vector2(x, y + 6)
	bar.size = Vector2(8, 28)
	bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(bar)
	_txt(parent, txt, Rect2(x + 22.0, y, 700, 40), 30, UIKit.BLUE_DARK)


## Label dengan kotak tetap: teks dibungkus, rata tengah vertikal, tidak keluar dari kotak.
func _txt(parent: Control, text: String, r: Rect2, fsize: int, color: Color, h_align: int = HORIZONTAL_ALIGNMENT_LEFT) -> Label:
	var l := UIKit.label(text, fsize, color, h_align, true)
	l.size_flags_horizontal = Control.SIZE_FILL
	l.position = r.position
	l.size = r.size
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.clip_text = true
	parent.add_child(l)
	return l


## Ukuran huruf terbesar (max_size ... min_size) yang muat di kotak lebar x tinggi.
func _fit(text: String, w: float, h: float, max_size: int, min_size: int, max_lines: int = 99) -> int:
	var s: int = max_size
	while s > min_size:
		var per_line: float = maxf(1.0, w / (float(s) * 0.56))
		var lines: int = maxi(int(ceil(float(text.length()) * 1.06 / per_line)), 1)
		if lines <= max_lines and float(lines) * float(s) * 1.3 <= h:
			return s
		s -= 1
	return min_size


## Tanda centang putih yang digambar langsung (tidak bergantung pada font).
class Tick extends Control:
	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		resized.connect(queue_redraw)

	func _draw() -> void:
		var w: float = size.x
		var h: float = size.y
		var pts := PackedVector2Array([Vector2(w * 0.26, h * 0.52), Vector2(w * 0.43, h * 0.69), Vector2(w * 0.74, h * 0.33)])
		draw_polyline(pts, Color.WHITE, maxf(3.0, w * 0.1), true)
