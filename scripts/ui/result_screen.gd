class_name ResultScreen
extends Control
## Hasil level: pita judul, bintang, skor, evaluasi, badge, tombol. Aset: res://assets/ui/result/.

const TEX := "res://assets/ui/result/"
## Badge permainan -> gambar perisai.
const BADGE_ICON := {
	"detektif_fakta": "badge_tanggung", "sahabat_digital": "badge_empati", "penjaga_privasi": "badge_keamanan",
	"komunikator_hebat": "badge_komunikasi", "teman_peduli": "badge_empati", "warga_digital_bijak": "badge_tanggung",
}
## Aset reward v2 (hasil potongan sprite sheet). Bila belum ada, dipakai gambar lama di BADGE_ICON.
const BADGE_V2 := {
	"detektif_fakta": "rewards/badge_green", "sahabat_digital": "rewards/heart", "penjaga_privasi": "rewards/shield_lock",
	"komunikator_hebat": "rewards/badge_blue", "teman_peduli": "rewards/badge_purple", "warga_digital_bijak": "rewards/trophy",
}
## Kemampuan yang dipelajari: nama singkat + ikon. Tiap level menampilkan ikon yang relevan.
const SKILLS := {
	"empati": {"name": "Empati", "icon": "rewards/heart"},
	"aman": {"name": "Keamanan digital", "icon": "rewards/shield_lock"},
	"kritis": {"name": "Berpikir kritis", "icon": "hints/hint_magnifier"},
	"peduli": {"name": "Kepedulian", "icon": "notif/ic_teman"},
}
const LEVEL_SKILLS := {1: ["kritis"], 2: ["empati", "peduli"], 3: ["aman", "peduli"], 4: ["empati", "kritis"], 5: ["peduli", "empati"], 6: ["kritis", "empati", "aman", "peduli"]}
const NAVY := Color("#1B2F6B")
const BLUE_EDGE := Color("#2F6FE0")
## Layout panel (koordinat relatif panel). Kolom kiri & kanan selesai di SECTION_BOTTOM.
const PANEL_W := 1500.0
const PANEL_H := 970.0
const SECTION_TOP := 480.0
const SECTION_BOTTOM := 846.0
const BTN_TOP := 864.0
const BTN_H := 80.0


func _tex(name: String, size: Vector2, pos: Vector2 = Vector2.ZERO) -> TextureRect:
	var t := UIKit.tex_rect(UIKit.load_tex(TEX + name + ".png"), TextureRect.STRETCH_KEEP_ASPECT_CENTERED)
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	t.position = pos
	t.size = size
	return t


func _pill(parent: Control, pos: Vector2, size: Vector2, fill: Color, edge: Color, radius: int = 30) -> Panel:
	var p := Panel.new()
	p.add_theme_stylebox_override("panel", UIKit.box(fill, radius, edge, 4))
	p.position = pos
	p.size = size
	parent.add_child(p)
	return p


func _ready() -> void:
	AudioManager.play_music("menu")
	var r: Dictionary = GameManager.last_result
	if r.is_empty():
		r = {"level": 1, "score": 0, "stars": 1, "badges": [], "lines": [], "message": ""}
	var n: int = int(r["level"])
	var sc: int = int(r["score"])
	var st: int = int(r["stars"])
	UIKit.full_rect(self)
	add_child(UIKit.background("res://assets/backgrounds/bg_sekolah.png"))
	var dim := ColorRect.new()
	dim.color = Color(0.75, 0.88, 1.0, 0.35)
	dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	UIKit.full_rect(dim)
	add_child(dim)
	_sparkles()
	# ---- panel utama (kolom isi: x 50..1450, margin kiri = kanan = 50)
	var p := Panel.new()
	p.add_theme_stylebox_override("panel", UIKit.box(Color("#F6F9FF"), 64, Color("#4A8BEA"), 12, true))
	p.position = Vector2(210, 70)
	p.size = Vector2(PANEL_W, PANEL_H)
	add_child(p)
	# ---- pita judul
	var tail := Panel.new()
	tail.add_theme_stylebox_override("panel", UIKit.box(Color("#1F55B8"), 34, Color("#143C8C"), 4))
	tail.position = Vector2(110, -8)
	tail.size = Vector2(1280, 110)
	p.add_child(tail)
	var rib := Panel.new()
	rib.add_theme_stylebox_override("panel", UIKit.box(BLUE_EDGE, 40, Color("#143C8C"), 5, true))
	rib.position = Vector2(200, -42)
	rib.size = Vector2(1100, 130)
	p.add_child(rib)
	var head := UIKit.label("Level %d selesai!" % n, 78, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER)
	head.add_theme_color_override("font_outline_color", Color("#143C8C"))
	head.add_theme_constant_override("outline_size", 14)
	head.position = Vector2(0, 0)
	head.size = Vector2(1100, 130)
	head.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	rib.add_child(head)
	# Bintang pita: cermin kiri/kanan, pivot di tengah, seluruhnya di dalam layar (y abs >= 14).
	var star_sz := Vector2(120, 120)
	var sl := _tex("star_full", star_sz, Vector2(-50, -14))
	sl.pivot_offset = star_sz / 2.0
	sl.rotation = deg_to_rad(-12)
	rib.add_child(sl)
	var sr := _tex("star_full", star_sz, Vector2(1100 + 50 - star_sz.x, -14))
	sr.pivot_offset = star_sz / 2.0
	sr.rotation = deg_to_rad(12)
	rib.add_child(sr)
	var tl := UIKit.label(String(LevelManager.info(n).get("title", "")), 46, NAVY, HORIZONTAL_ALIGNMENT_CENTER, true)
	tl.position = Vector2(100, 100)
	tl.size = Vector2(1300, 60)
	p.add_child(tl)
	# ---- pesan hasil (teks simetris: margin kiri = kanan = 86, ikon di margin kiri)
	var good_msg: bool = sc >= 60
	var mp := _pill(p, Vector2(150, 162), Vector2(1200, 96), Color("#E3F0FF") if good_msg else Color("#FFF1D6"), Color("#9CC4F5") if good_msg else UIKit.YELLOW_DARK, 38)
	mp.add_child(_tex("check", Vector2(58, 58), Vector2(18, 19)))
	var msg_text: String = String(r.get("message", ""))
	var msg_font: int = 34 if msg_text.length() <= 52 else 28
	var msg := UIKit.label(msg_text, msg_font, NAVY, HORIZONTAL_ALIGNMENT_CENTER, true)
	msg.position = Vector2(86, 0)
	msg.size = Vector2(1200 - 86 * 2, 96)
	msg.max_lines_visible = 2
	msg.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	mp.add_child(msg)
	# ---- bintang + skor (3 bintang di tengah pil: margin kiri = kanan)
	var sp := _pill(p, Vector2(540, 266), Vector2(420, 116), Color("#FFEFC0"), Color("#F2B84B"), 36)
	var star_w: float = 96.0
	var star_gap: float = 28.0
	var star_x0: float = (420.0 - (3.0 * star_w + 2.0 * star_gap)) / 2.0
	var star_y: float = (116.0 - star_w) / 2.0
	var stars: Array = []
	for i in 3:
		var sx: float = star_x0 + float(i) * (star_w + star_gap)
		sp.add_child(_tex("star_empty", Vector2(star_w, star_w), Vector2(sx, star_y)))
		var fill := _tex("star_full", Vector2(star_w, star_w), Vector2(sx, star_y))
		fill.visible = false
		sp.add_child(fill)
		stars.append(fill)
	var scp := _pill(p, Vector2(540, 390), Vector2(420, 76), Color("#FFF8E6"), Color("#9CC4F5"), 30)
	var score_label := UIKit.label("Skor: 0", 58, NAVY, HORIZONTAL_ALIGNMENT_CENTER)
	score_label.size = Vector2(420, 76)
	score_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	scp.add_child(score_label)
	# Raka bereaksi sesuai skor; piala menandai pencapaian (redup bila kurang dari 2 bintang).
	var face_key: String = "jempol" if sc >= 85 else ("senang" if sc >= 60 else ("khawatir" if sc >= 40 else "sedih"))
	var face := AssetLib.rect(String(AssetLib.RAKA[face_key]), Vector2(200, 200))
	face.position = Vector2(250, 262)
	p.add_child(face)
	RewardFX.pop_in(face, 0.2)
	var cup := AssetLib.rect("rewards/trophy", Vector2(190, 190))
	cup.position = Vector2(1060, 266)
	if st < 2:
		cup.modulate = Color(0.75, 0.75, 0.8, 0.8)
	p.add_child(cup)
	RewardFX.pop_in(cup, 0.35)
	if st >= 3:
		get_tree().create_timer(1.2).timeout.connect(func():
			if is_instance_valid(cup):
				RewardFX.pulse(cup, 0.05, 0.8)
		)
	var tw := create_tween()
	tw.tween_method(func(v: float): score_label.text = "Skor: %d" % int(v), 0.0, float(sc), 1.0)
	for i in st:
		var idx: int = i
		tw.tween_callback(func():
			var s: TextureRect = stars[idx]
			s.visible = true
			s.pivot_offset = s.size / 2.0
			UIKit.pop_in(s, 0.3)
			AudioManager.play_sfx("reward")
		)
		tw.tween_interval(0.35)
	# ---- evaluasi & pelajaran (kolom kiri: x 50..910, y 470..840)
	var box := _pill(p, Vector2(50, SECTION_TOP + 48), Vector2(860, SECTION_BOTTOM - SECTION_TOP - 48), Color.WHITE, Color("#BFD6F7"), 30)
	var review := ScrollContainer.new()
	review.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	review.position = Vector2(26, 28)
	review.size = Vector2(808, box.size.y - 28 - 14)
	box.add_child(review)
	var lv := VBoxContainer.new()
	lv.custom_minimum_size = Vector2(764, 0)
	lv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lv.add_theme_constant_override("separation", 8)
	review.add_child(lv)
	var decisions: Array = r.get("decisions", [])
	var changes: Array = r.get("relationships", [])
	if not decisions.is_empty():
		var n_good: int = 0
		for d0 in decisions:
			if bool(d0.get("good", false)):
				n_good += 1
		lv.add_child(_decision_chips(n_good, decisions.size() - n_good))
		lv.add_child(UIKit.label("Keputusanmu:", 30, NAVY))
		for decision in decisions:
			var good: bool = bool(decision.get("good", false))
			lv.add_child(_check_row(String(decision.get("text", "")), good))
		if not changes.is_empty():
			lv.add_child(HSeparator.new())
	if not changes.is_empty():
		lv.add_child(UIKit.label("Dampak hubungan:", 30, NAVY))
		for change in changes:
			lv.add_child(_relation_row(change))
	for ln in r.get("lines", []):
		# Ringkasan jumlah keputusan sudah tampil sebagai chip di atas, jadi baris itu dilewati.
		if not decisions.is_empty() and String(ln).begins_with("Keputusanmu:"):
			continue
		lv.add_child(UIKit.label("• " + String(ln), 28, UIKit.INK, HORIZONTAL_ALIGNMENT_LEFT, true))
	# Chip digambar setelah kotak supaya tidak terpotong tepi kotak.
	var chip := _pill(p, Vector2(50, SECTION_TOP), Vector2(430, 56), BLUE_EDGE, Color("#143C8C"), 28)
	chip.add_child(_tex("trophy", Vector2(44, 44), Vector2(14, 6)))
	var cl := UIKit.label("Evaluasi & Pelajaran:", 30, Color.WHITE)
	cl.position = Vector2(68, 0)
	cl.size = Vector2(350, 56)
	cl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	chip.add_child(cl)
	_fit_review(review, lv)
	# ---- badge (kolom kanan: x 950..1450, y 470..760)
	var badges: Array = r.get("badges", [])
	var earned: bool = not badges.is_empty()
	var bp := _pill(p, Vector2(950, SECTION_TOP), Vector2(500, 262), Color("#FFF3D2"), Color("#F2D18A"), 34)
	bp.clip_contents = true
	var bid: String = String(badges[0]) if earned else String(LevelManager.info(n).get("badge", ""))
	var icon_name: String = String(BADGE_ICON.get(bid, "badge_empati"))
	var shield: TextureRect = _badge_rect(bid, icon_name, Vector2(88, 88), Vector2(206, 4))
	if not earned:
		shield.modulate = Color(0.78, 0.78, 0.8, 0.85)
	bp.add_child(shield)
	if earned:
		var bi: Dictionary = AchievementManager.BADGES[bid]
		var tv := VBoxContainer.new()
		tv.position = Vector2(24, 94)
		tv.size = Vector2(452, 160)
		tv.add_theme_constant_override("separation", 2)
		bp.add_child(tv)
		var bt := UIKit.label("Badge baru: " + String(bi["name"]), 28, NAVY, HORIZONTAL_ALIGNMENT_CENTER, true)
		var bdesc := UIKit.label(String(bi["desc"]), 28, UIKit.INK, HORIZONTAL_ALIGNMENT_CENTER, true)
		# Teks panjang diperkecil sedikit agar tetap muat di dalam kartu (tidak terpotong).
		if String(bi["name"]).length() > 20:
			bt.add_theme_font_size_override("font_size", 26)
		if String(bi["desc"]).length() > 30:
			bdesc.add_theme_font_size_override("font_size", 25)
		tv.add_child(bt)
		tv.add_child(bdesc)
		# Kilau dicerminkan kiri/kanan di sekitar perisai (pusat x = 250).
		for k in 2:
			var gy: float = 10.0 + float(k) * 44.0
			bp.add_child(_tex("star_glow", Vector2(40, 40), Vector2(70.0 + float(k) * 10.0, gy)))
			bp.add_child(_tex("star_glow", Vector2(40, 40), Vector2(500.0 - 70.0 - float(k) * 10.0 - 40.0, gy)))
		UIKit.pop_in(bp, 0.5)
		RewardFX.pop_in(shield, 0.55, 1.3)
		get_tree().create_timer(0.7).timeout.connect(func():
			if is_instance_valid(bp):
				RewardFX.star_burst(self, bp.get_global_rect().get_center() - Vector2(0, 40))
		)
		AudioManager.play_sfx("reward")
	else:
		var nb := UIKit.label("Raih skor 60+ untuk badge level ini!", 28, NAVY, HORIZONTAL_ALIGNMENT_CENTER, true)
		nb.position = Vector2(30, 100)
		nb.size = Vector2(440, 90)
		bp.add_child(nb)
	# ---- kemampuan yang dipelajari: ikon + nama singkat (kolom sama lebar, teks dibungkus)
	var skill_ids: Array = LEVEL_SKILLS.get(n, ["empati"])
	var pp := _pill(p, Vector2(950, SECTION_TOP + 272), Vector2(500, SECTION_BOTTOM - SECTION_TOP - 272), Color("#EAF3FF"), Color("#9CC4F5"), 28)
	var grp := HBoxContainer.new()
	grp.alignment = BoxContainer.ALIGNMENT_CENTER
	grp.add_theme_constant_override("separation", 6)
	grp.position = Vector2(10, 4)
	grp.size = Vector2(480, pp.size.y - 16)
	grp.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pp.add_child(grp)
	var si: int = 0
	for sid in skill_ids:
		var sk_def: Dictionary = SKILLS[String(sid)]
		var col := VBoxContainer.new()
		col.add_theme_constant_override("separation", 2)
		col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		col.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var ic := AssetLib.rect(String(sk_def["icon"]), Vector2(40, 40))
		ic.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		col.add_child(ic)
		var nm := UIKit.label(String(sk_def["name"]), 28, BLUE_EDGE, HORIZONTAL_ALIGNMENT_CENTER, true)
		nm.custom_minimum_size = Vector2(110, 0)
		col.add_child(nm)
		grp.add_child(col)
		RewardFX.pop_in(ic, 0.9 + 0.12 * float(si))
		si += 1
	# ---- tombol: 4 lebar sama, mengisi x 50..1450
	var row := HBoxContainer.new()
	row.position = Vector2(50, BTN_TOP)
	row.size = Vector2(1400, BTN_H)
	row.add_theme_constant_override("separation", 24)
	p.add_child(row)
	var defs := [
		["ULANGI", "soft", "home", func(): GameManager.start_level(n)],
		["REFLEKSI", "primary", "refresh", func(): _show_reflection(n, r)],
		["MENU LEVEL", "primary", "menu", func(): SceneManager.go_select()],
		["LANJUTKAN", "yellow", "forward", func():
			if n >= 6:
				SceneManager.go_ending()
			else:
				GameManager.start_level(n + 1)],
	]
	for d in defs:
		var b := _icon_button(String(d[0]), String(d[1]), String(d[2]))
		b.pressed.connect(d[3])
		row.add_child(b)
	UIKit.pop_in(p, 0.35)
	AudioManager.play_sfx("level_complete")
	# Suara hasil: selesai, lalu badge (bila dapat) atau bintang (bila 3 bintang).
	var vq: Array = ["vo_11"]
	if earned:
		vq.append("vo_20")
	elif st >= 3:
		vq.append("vo_19")
	AudioManager.queue_voice(vq)
	if st >= 2:
		get_tree().create_timer(0.35).timeout.connect(func(): RewardFX.confetti(self))


## Gambar badge: aset v2 bila ada, jika tidak jatuh ke aset lama (BADGE_ICON).
func _badge_rect(bid: String, old_icon: String, size: Vector2, pos: Vector2) -> TextureRect:
	var v2: String = String(BADGE_V2.get(bid, ""))
	if v2 != "" and AssetLib.tex(v2) != null:
		var t := AssetLib.rect(v2, size)
		t.position = pos
		return t
	return _tex(old_icon, size, pos)


## Dua chip ringkas: jumlah keputusan tepat dan yang masih bisa diperbaiki.
func _decision_chips(n_good: int, n_improve: int) -> Control:
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 14)
	var defs := [[n_good, "tepat", Color("#E3F6EA"), UIKit.GREEN, false], [n_improve, "perlu diperbaiki", Color("#FFF1D6"), UIKit.YELLOW_DARK, true]]
	for d in defs:
		var chip := PanelContainer.new()
		chip.add_theme_stylebox_override("panel", UIKit.box(d[2], 22, d[3], 3))
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 8)
		chip.add_child(row)
		var ic: TextureRect = AssetLib.rect("notif/ic_peringatan" if d[4] else "hud/btn_check", Vector2(36, 36))
		if ic.texture == null:
			ic = _tex("check", Vector2(36, 36))
		ic.custom_minimum_size = Vector2(36, 36)
		row.add_child(ic)
		row.add_child(UIKit.label("%d %s" % [d[0], d[1]], 28, UIKit.INK))
		h.add_child(chip)
	return h


## Tombol lebar seragam; ikon + teks satu grup, selalu di tengah.
func _icon_button(text: String, kind: String, icon_kind: String) -> Button:
	var b := UIKit.button("", kind, 36, Vector2(0, BTN_H))
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.size_flags_stretch_ratio = 1.0
	var col: Color = Color.WHITE
	match kind:
		"soft":
			col = Color("#1F4FB0")
		"yellow":
			col = Color("#5A3A00")
	var g := HBoxContainer.new()
	g.alignment = BoxContainer.ALIGNMENT_CENTER
	g.add_theme_constant_override("separation", 14)
	g.mouse_filter = Control.MOUSE_FILTER_IGNORE
	UIKit.full_rect(g)
	b.add_child(g)
	var ic := ResultIcon.new()
	ic.kind = icon_kind
	ic.tint = col
	ic.custom_minimum_size = Vector2(40, 40)
	ic.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	g.add_child(ic)
	var l := UIKit.label(text, 34, col)
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	g.add_child(l)
	return b


## Kalau isi evaluasi lebih tinggi dari kotak, kecilkan huruf bertahap (min 18) sebelum jatuh ke scroll.
func _fit_review(review: ScrollContainer, lv: VBoxContainer) -> void:
	await get_tree().process_frame
	await get_tree().process_frame
	var tries: int = 0
	while lv.get_combined_minimum_size().y > review.size.y and tries < 5:
		tries += 1
		for c in lv.find_children("*", "Label", true, false):
			var l := c as Label
			l.add_theme_font_size_override("font_size", maxi(UIKit.MIN_FONT, l.get_theme_font_size("font_size") - 2))
		await get_tree().process_frame
		await get_tree().process_frame


func _check_row(text: String, good: bool) -> Control:
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 12)
	var ic := _tex("check", Vector2(40, 40))
	ic.custom_minimum_size = Vector2(40, 40)
	if not good:
		ic.modulate = Color(1.0, 0.75, 0.3)
	h.add_child(ic)
	var l := UIKit.label(text, 26, UIKit.INK if good else Color("#8A5A00"), HORIZONTAL_ALIGNMENT_LEFT, true)
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	l.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	h.add_child(l)
	return h


func _relation_row(change: Dictionary) -> Control:
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 12)
	var key: String = String(change.get("who", String(change.get("name", "")).to_lower()))
	h.add_child(UIKit.avatar(key, 40))
	var nm := UIKit.label(String(change.get("name", "")), 26, UIKit.INK)
	nm.custom_minimum_size = Vector2(110, 0)
	nm.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	h.add_child(nm)
	var delta: int = int(change.get("delta", 0))
	var dl := UIKit.label("%s%d" % ["+" if delta > 0 else "", delta], 28, UIKit.GREEN if delta >= 0 else UIKit.RED)
	dl.custom_minimum_size = Vector2(70, 0)
	dl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	h.add_child(dl)
	var stl := UIKit.label("• " + String(change.get("status", "")), 24, Color("#55657A"), HORIZONTAL_ALIGNMENT_LEFT, true)
	stl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	stl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	h.add_child(stl)
	return h


## Bintang kecil berkelip di latar belakang. Posisi kiri dicerminkan ke kanan.
func _sparkles() -> void:
	var left_spots := [Vector2(90, 140), Vector2(60, 560), Vector2(130, 920)]
	var spots: Array = []
	for s in left_spots:
		spots.append(s)
		spots.append(Vector2(1920.0 - s.x - 54.0, s.y))
	var i: int = 0
	for s in spots:
		var t := _tex("star_full", Vector2(54, 54), s)
		t.modulate.a = 0.0
		add_child(t)
		var tw := t.create_tween().set_loops()
		tw.tween_interval(0.4 * float(i))
		tw.tween_property(t, "modulate:a", 0.9, 0.8)
		tw.tween_property(t, "modulate:a", 0.15, 0.8)
		i += 1


## Ikon tombol digambar dengan kode: home memakai gambar, sisanya garis sederhana.
class ResultIcon extends Control:
	var kind: String = ""
	var tint: Color = Color.WHITE

	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _draw() -> void:
		var c: Vector2 = size / 2.0
		var r: float = size.x / 2.0
		match kind:
			"home":
				var pts := PackedVector2Array([Vector2(c.x, 2), Vector2(size.x - 2, c.y), Vector2(size.x - 8, c.y), Vector2(size.x - 8, size.y - 4), Vector2(8, size.y - 4), Vector2(8, c.y), Vector2(2, c.y)])
				draw_colored_polygon(pts, tint)
			"refresh":
				draw_arc(c, r - 6, deg_to_rad(-40), deg_to_rad(200), 24, tint, 6.0, true)
				draw_arc(c, r - 6, deg_to_rad(140), deg_to_rad(380), 24, tint, 6.0, true)
				draw_colored_polygon(PackedVector2Array([Vector2(size.x - 2, 2), Vector2(size.x - 2, 20), Vector2(size.x - 20, 14)]), tint)
				draw_colored_polygon(PackedVector2Array([Vector2(2, size.y - 2), Vector2(2, size.y - 20), Vector2(20, size.y - 14)]), tint)
			"menu":
				for k in 3:
					draw_rect(Rect2(4, 8 + k * 13, size.x - 8, 6), tint)
			"forward":
				draw_colored_polygon(PackedVector2Array([Vector2(2, 6), Vector2(c.x, c.y), Vector2(2, size.y - 6)]), tint)
				draw_colored_polygon(PackedVector2Array([Vector2(c.x, 6), Vector2(size.x - 2, c.y), Vector2(c.x, size.y - 6)]), tint)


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
	for h in ChoiceManager.history:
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
