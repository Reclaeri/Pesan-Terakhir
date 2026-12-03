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
	var p := Panel.new()
	p.add_theme_stylebox_override("panel", UIKit.skin_box("card", Color.WHITE, true))
	p.position = Vector2(260, 40)
	p.size = Vector2(1400, 1000)
	add_child(p)
	UIKit.pop_in(p, 0.4)
	var h := UIKit.label("Hasil Akhir", 58, UIKit.BLUE_DARK, HORIZONTAL_ALIGNMENT_CENTER)
	h.position = Vector2(0, 20)
	h.size = Vector2(1400, 74)
	p.add_child(h)
	var s := UIKit.label("Total skor: %d   |   Bintang: %d/18   |   Rata-rata: %d" % [ScoreManager.total_score(), ScoreManager.total_stars(), int(ScoreManager.average_score())], 34, UIKit.INK, HORIZONTAL_ALIGNMENT_CENTER)
	s.position = Vector2(0, 100)
	s.size = Vector2(1400, 50)
	p.add_child(s)
	var bh := UIKit.label("Badge:", 32, UIKit.BLUE_DARK)
	bh.position = Vector2(70, 170)
	bh.size = Vector2(300, 44)
	p.add_child(bh)
	var bx := 70
	var by := 220
	var i := 0
	for id in AchievementManager.ORDER:
		var bi: Dictionary = AchievementManager.BADGES[id]
		var have: bool = AchievementManager.has_badge(id)
		var c: Color = bi["color"]
		var bp := Panel.new()
		bp.add_theme_stylebox_override("panel", UIKit.box(c.lightened(0.6) if have else Color("#E3E8ED"), 22, c if have else UIKit.GRAY, 4))
		bp.position = Vector2(bx + (i % 3) * 420, by + (i / 3) * 90)
		bp.size = Vector2(400, 76)
		p.add_child(bp)
		var bl := UIKit.label(String(bi["name"]) if have else "Belum diraih", 28, UIKit.INK, HORIZONTAL_ALIGNMENT_CENTER)
		bl.size = Vector2(400, 76)
		bl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		bp.add_child(bl)
		i += 1
	var rh := UIKit.label("Refleksi:", 32, UIKit.BLUE_DARK)
	rh.position = Vector2(70, 430)
	rh.size = Vector2(300, 44)
	p.add_child(rh)
	var rv := VBoxContainer.new()
	rv.position = Vector2(70, 480)
	rv.size = Vector2(1260, 330)
	rv.add_theme_constant_override("separation", 8)
	p.add_child(rv)
	rv.add_child(UIKit.label("Hubungan: " + RelationshipManager.status_text(), 26, UIKit.BLUE_DARK, HORIZONTAL_ALIGNMENT_LEFT, true))
	var shown := 0
	for k in GameManager.FLAG_NAMES:
		if not GameManager.get_flag(k):
			rv.add_child(UIKit.label("Coba lagi: " + String(TIPS[k]), 28, UIKit.INK, HORIZONTAL_ALIGNMENT_LEFT, true))
			shown += 1
	if shown == 0:
		rv.add_child(UIKit.label("Kamu melakukan semua langkah baik. Kamu warga digital yang bijak!", 30, UIKit.GREEN, HORIZONTAL_ALIGNMENT_LEFT, true))
	var row := HBoxContainer.new()
	row.position = Vector2(60, 860)
	row.size = Vector2(1280, 96)
	row.add_theme_constant_override("separation", 30)
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	p.add_child(row)
	var b1 := UIKit.button("MENU LEVEL", "primary", 32, Vector2(280, 92))
	b1.pressed.connect(func(): SceneManager.go_select())
	row.add_child(b1)
	if kind != "good":
		var b2 := UIKit.button("PERBAIKI KEPUTUSAN", "yellow", 30, Vector2(320, 92))
		b2.pressed.connect(func(): SceneManager.go_select())
		row.add_child(b2)
	var b3 := UIKit.button("MENU UTAMA", "soft", 32, Vector2(280, 92))
	b3.pressed.connect(func(): SceneManager.go_menu())
	row.add_child(b3)
	var b4 := UIKit.button("EVALUASI AKHIR", "primary", 30, Vector2(320, 92))
	b4.pressed.connect(func(): SceneManager.go_to(SceneManager.SCENE_EVALUATION))
	row.add_child(b4)
