class_name MainMenu
extends Control
## Menu utama InvestaKidz: Pesan Terakhir (1920x1080).
## Kolom kiri: logo "InvestaKidz - Pesan Terakhir", lalu tombol Mulai, Lanjutkan, Pengaturan.
## Kolom kanan: lima tokoh. Pojok kanan atas: keterangan usia, suara, layar penuh, keluar.

const TIPS := [
	"Periksa sumber sebelum membagikan kabar.",
	"Candaan yang bikin teman sedih bukan candaan.",
	"Minta izin dulu sebelum membagikan foto temanmu.",
	"Jangan bagikan kode OTP kepada siapa pun.",
	"Tarik napas dulu sebelum membalas saat marah.",
	"Ajak teman yang sendirian untuk bergabung.",
]

## Gelembung tips di atas tokoh. Desain baru tidak memakainya; ubah ke true untuk menampilkannya lagi.
const SHOW_TIPS := false
## Jika logo.png belum memuat banner "Pesan Terakhir", ubah ke true agar slogan terpisah ditampilkan.
const USE_SLOGAN := false
## Gambar kelima tokoh (satu file). Letakkan di assets/characters/menu_group.png.
const GROUP_TEX := "res://assets/characters/menu_group.png"

var _logo: Control
var _sound_btn: TextureButton


func _ready() -> void:
	GameManager.boot_once()
	AudioManager.play_music("menu")
	UIKit.full_rect(self)
	var bg: TextureRect = UIKit.background("res://assets/backgrounds/bg_menu_utama.png")
	add_child(bg)
	_drift_background(bg)
	var veil := ColorRect.new()
	veil.color = Color(1, 1, 1, 0.06)
	veil.mouse_filter = Control.MOUSE_FILTER_IGNORE
	UIKit.full_rect(veil)
	add_child(veil)
	_build_atmosphere()
	_build_clouds()
	_build_sparkles()
	# logo kiri atas (banner "Pesan Terakhir" ada di dalam logo)
	_logo = UIKit.kit_rect("logo", Vector2(820, 442))
	_logo.position = Vector2(110, 30)
	add_child(_logo)
	var float_t := _logo.create_tween().set_loops()
	float_t.tween_property(_logo, "position:y", 22.0, 1.6).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	float_t.tween_property(_logo, "position:y", 42.0, 1.6).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	if USE_SLOGAN:
		var slogan: TextureRect = UIKit.kit_rect("slogan", Vector2(440, 89))
		slogan.position = Vector2(300, 380)
		add_child(slogan)
		UIKit.stagger_in([slogan], 0.4, 0.0, Vector2(0, 30), 0.5)
	# keterangan usia (kanan atas, di kiri ikon suara)
	var cap_pill := Panel.new()
	cap_pill.add_theme_stylebox_override("panel", UIKit.box(Color("#1E4FC4"), 31, Color("#8FB4FF"), 3, true))
	cap_pill.position = Vector2(1284, 44)
	cap_pill.size = Vector2(300, 62)
	cap_pill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(cap_pill)
	var cap := UIKit.label("Untuk usia 10–12 tahun", 24, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER)
	cap.size = Vector2(300, 62)
	cap.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	cap_pill.add_child(cap)
	UIKit.fade_in(cap_pill, 1.2)
	_build_sky_decor()
	_build_characters()
	_build_buttons()
	# ikon suara, layar penuh, keluar (kanan atas, rata kanan)
	_sound_btn = UIKit.icon_button("ic_sound", 84, "Suara")
	_sound_btn.position = Vector2(1608, 31)
	_sound_btn.pressed.connect(_toggle_sound)
	add_child(_sound_btn)
	var fs: TextureButton = UIKit.icon_button("ic_fullscreen", 84, "Layar penuh")
	fs.position = Vector2(1712, 31)
	fs.pressed.connect(_toggle_fullscreen)
	add_child(fs)
	var ex: TextureButton = UIKit.icon_button("cross", 84, "Keluar")
	ex.position = Vector2(1816, 31)
	ex.pressed.connect(_on_quit)
	add_child(ex)
	var vtag := UIKit.label("v1.0.0", 22, Color.WHITE, HORIZONTAL_ALIGNMENT_RIGHT)
	vtag.position = Vector2(1740, 1044)
	vtag.size = Vector2(160, 30)
	vtag.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.5))
	add_child(vtag)
	if SHOW_TIPS:
		_build_bubbles()
	_intro_fade()


## Gerak lambat latar (zoom 1.0 -> 1.035) supaya halaman sekolah terasa hidup.
func _drift_background(bg: Control) -> void:
	bg.pivot_offset = Vector2(960, 540)
	var t := bg.create_tween().set_loops()
	t.tween_property(bg, "scale", Vector2(1.035, 1.035), 14.0).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	t.tween_property(bg, "scale", Vector2.ONE, 14.0).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)


## Kedalaman: bayangan biru di bagian bawah dan cahaya lembut di belakang logo.
func _build_atmosphere() -> void:
	var g := Gradient.new()
	g.set_color(0, Color(0.10, 0.20, 0.50, 0.0))
	g.set_color(1, Color(0.10, 0.20, 0.50, 0.38))
	var gt := GradientTexture2D.new()
	gt.gradient = g
	gt.fill_from = Vector2(0.5, 0.55)
	gt.fill_to = Vector2(0.5, 1.0)
	gt.width = 8
	gt.height = 256
	var shade := TextureRect.new()
	shade.texture = gt
	shade.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	shade.stretch_mode = TextureRect.STRETCH_SCALE
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	UIKit.full_rect(shade)
	add_child(shade)
	var g2 := Gradient.new()
	g2.set_color(0, Color(1, 1, 1, 0.55))
	g2.set_color(1, Color(1, 1, 1, 0.0))
	var rt := GradientTexture2D.new()
	rt.gradient = g2
	rt.fill = GradientTexture2D.FILL_RADIAL
	rt.fill_from = Vector2(0.5, 0.5)
	rt.fill_to = Vector2(1.0, 0.5)
	rt.width = 256
	rt.height = 256
	var glow := TextureRect.new()
	glow.texture = rt
	glow.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	glow.stretch_mode = TextureRect.STRETCH_SCALE
	glow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	glow.position = Vector2(-60, -20)
	glow.size = Vector2(1180, 820)
	add_child(glow)
	UIKit.fade_in(glow, 1.4)


## Bintang kecil melayang naik dari bawah layar (ringan, 14 partikel).
func _build_sparkles() -> void:
	var tex: Texture2D = UIKit.kit("star_small")
	if tex == null:
		return
	var p := CPUParticles2D.new()
	p.texture = tex
	p.amount = 14
	p.lifetime = 8.0
	p.preprocess = 8.0
	p.position = Vector2(960, 1080)
	p.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	p.emission_rect_extents = Vector2(960, 10)
	p.direction = Vector2(0, -1)
	p.spread = 14.0
	p.gravity = Vector2.ZERO
	p.initial_velocity_min = 40.0
	p.initial_velocity_max = 90.0
	p.angular_velocity_min = -40.0
	p.angular_velocity_max = 40.0
	p.scale_amount_min = 0.5
	p.scale_amount_max = 1.0
	var ramp := Gradient.new()
	ramp.set_color(0, Color(1, 1, 1, 0.0))
	ramp.add_point(0.25, Color(1, 1, 1, 0.9))
	ramp.set_color(ramp.get_point_count() - 1, Color(1, 1, 1, 0.0))
	p.color_ramp = ramp
	add_child(p)


## Layar membuka dari hitam, sebentar saja.
func _intro_fade() -> void:
	var cover := ColorRect.new()
	cover.color = Color(0.05, 0.1, 0.3, 1.0)
	cover.mouse_filter = Control.MOUSE_FILTER_IGNORE
	UIKit.full_rect(cover)
	add_child(cover)
	var t := cover.create_tween()
	t.tween_property(cover, "modulate:a", 0.0, 0.5)
	t.tween_callback(cover.queue_free)


## Awan kit melintas pelan di langit (di belakang logo).
func _build_clouds() -> void:
	var specs := [["cloud1", 150.0, 2.6, 95.0], ["cloud3", 300.0, 2.2, 130.0], ["cloud2", 40.0, 3.0, 80.0]]
	for i in specs.size():
		var sp: Array = specs[i]
		var tex: Texture2D = UIKit.kit(String(sp[0]))
		if tex == null:
			continue
		var w: float = tex.get_width() * float(sp[2])
		var h: float = tex.get_height() * float(sp[2])
		var c := UIKit.kit_rect(String(sp[0]), Vector2(w, h))
		c.modulate = Color(1, 1, 1, 0.85)
		c.position = Vector2(-w + float(i) * 700.0, float(sp[1]))
		add_child(c)
		var t := c.create_tween().set_loops()
		var dist: float = 1920.0 + w
		var dur: float = float(sp[3])
		t.tween_property(c, "position:x", 1920.0, dur * (1920.0 - c.position.x) / dist)
		t.tween_callback(func(): c.position.x = -w)
		t.tween_property(c, "position:x", 1920.0, dur)


func _build_sky_decor() -> void:
	var plane := UIKit.kit_rect("plane", Vector2(96, 82))
	plane.position = Vector2(1150, 190)
	add_child(plane)
	UIKit.bob(plane, 10.0, 1.5)
	var rot := plane.create_tween().set_loops()
	plane.pivot_offset = plane.size / 2.0
	rot.tween_property(plane, "rotation", deg_to_rad(8.0), 1.5).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	rot.tween_property(plane, "rotation", deg_to_rad(-6.0), 1.5).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)


## Lima tokoh berdiri di halaman sekolah: dua baris, napas pelan.
func _build_characters() -> void:
	# Desain baru: kelima tokoh satu gambar (dipotong dari desain), kaki sejajar tepi bawah layar.
	if ResourceLoader.exists(GROUP_TEX):
		var gtex: Texture2D = load(GROUP_TEX)
		var grp := UIKit.tex_rect(gtex, TextureRect.STRETCH_SCALE)
		grp.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
		grp.size = gtex.get_size()
		grp.position = Vector2(1920.0 - grp.size.x, 1080.0 - grp.size.y)
		grp.pivot_offset = Vector2(grp.size.x / 2.0, grp.size.y)
		add_child(grp)
		UIKit.stagger_in([grp], 0.5, 0.0, Vector2(0, 90), 0.6)
		var gb := grp.create_tween().set_loops()
		gb.tween_property(grp, "scale", Vector2(1.0, 1.01), 1.4).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		gb.tween_property(grp, "scale", Vector2.ONE, 1.4).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		return
	# Cadangan: lima gambar tokoh terpisah (dipakai jika menu_group.png belum ada).
	# [kunci, pusat x, kaki y, tinggi, jeda masuk]
	var cast := [
		["bima", 1390.0, 985.0, 640.0, 0.5],
		["dito", 1590.0, 985.0, 640.0, 0.6],
		["naya", 1200.0, 1050.0, 760.0, 0.7],
		["caca", 1800.0, 1050.0, 740.0, 0.8],
		["raka", 1630.0, 1060.0, 780.0, 0.9],
	]
	for i in cast.size():
		var c: Array = cast[i]
		var h: float = float(c[3])
		var w: float = h * 1024.0 / 1536.0
		var cx: float = float(c[1])
		var foot: float = float(c[2])
		var shadow := Panel.new()
		shadow.add_theme_stylebox_override("panel", UIKit.box(Color(0.1, 0.15, 0.3, 0.2), 20))
		shadow.size = Vector2(w * 0.55, 34)
		shadow.position = Vector2(cx - shadow.size.x / 2.0, foot - 22.0)
		shadow.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(shadow)
		var tex: Texture2D = UIKit.load_tex("res://assets/characters/%s.png" % String(c[0]))
		if tex == null:
			continue
		var tr := UIKit.tex_rect(tex, TextureRect.STRETCH_SCALE)
		tr.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
		tr.size = Vector2(w, h)
		tr.position = Vector2(cx - w / 2.0, foot - h)
		tr.pivot_offset = Vector2(w / 2.0, h)
		add_child(tr)
		UIKit.stagger_in([tr], float(c[4]), 0.0, Vector2(0, 90), 0.55)
		var br := tr.create_tween().set_loops()
		br.tween_property(tr, "scale", Vector2(1.0, 1.012), 1.2 + float(i) * 0.15).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		br.tween_property(tr, "scale", Vector2.ONE, 1.2 + float(i) * 0.15).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)


## Tiga tombol bertumpuk di bawah logo, memakai gambar tombol dari desain (teks dan ikon sudah ada di gambar).
## Mulai besar, Lanjutkan, Pengaturan. Keluar ada di ikon kanan atas.
const BTN_DIR := "res://assets/ui/buttons/"


## Tombol dari satu gambar. Mengembalikan null jika gambarnya belum ada (dipakai tombol lama sebagai cadangan).
func _image_button(file: String, pos: Vector2, width: float) -> TextureButton:
	var path: String = BTN_DIR + file
	if not ResourceLoader.exists(path):
		return null
	var tex: Texture2D = load(path)
	var b := TextureButton.new()
	b.texture_normal = tex
	b.ignore_texture_size = true
	b.stretch_mode = TextureButton.STRETCH_KEEP_ASPECT_CENTERED
	b.size = Vector2(width, width * float(tex.get_height()) / float(tex.get_width()))
	b.position = pos
	b.focus_mode = Control.FOCUS_NONE
	b.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	UIKit.juice(b)
	return b


## Lanjutkan tampak redup dan tidak bisa ditekan jika belum ada data simpanan.
func _refresh_continue(b: Control) -> void:
	var has_save: bool = SaveManager.has_save()
	if b is BaseButton:
		(b as BaseButton).disabled = not has_save
	b.modulate = Color.WHITE if has_save else Color(0.62, 0.62, 0.66, 0.9)


func _build_buttons() -> void:
	var b_start: Control = _image_button("btn_mulai.png", Vector2(226, 484), 700.0)
	var b_cont: Control = _image_button("btn_lanjutkan.png", Vector2(284, 704), 540.0)
	var b_set: Control = _image_button("btn_pengaturan.png", Vector2(284, 858), 540.0)
	if b_start == null or b_cont == null or b_set == null:
		_build_buttons_fallback()
		return
	(b_start as BaseButton).pressed.connect(_on_start)
	(b_cont as BaseButton).pressed.connect(func(): GameManager.continue_game())
	(b_set as BaseButton).pressed.connect(func():
		var s: SettingsMenu = load("res://scenes/menu/settings_menu.tscn").instantiate()
		add_child(s)
		await s.closed
		_refresh_continue(b_cont)
	)
	add_child(b_start)
	add_child(b_cont)
	add_child(b_set)
	_refresh_continue(b_cont)
	UIKit.stagger_in([b_start], 0.3, 0.0, Vector2(-70, 0), 0.45)
	UIKit.stagger_in([b_cont], 0.45, 0.0, Vector2(-70, 0), 0.45)
	UIKit.stagger_in([b_set], 0.55, 0.0, Vector2(-70, 0), 0.45)
	UIKit.shimmer(b_start, 1.4)


## Cadangan: tombol bergambar kit lama (dipakai jika gambar tombol baru belum dipasang).
func _build_buttons_fallback() -> void:
	var b_start: Button = UIKit.icon_text_button("Mulai", "ic_play", "yellow", 76, Vector2(660, 160))
	b_start.position = Vector2(226, 500)
	b_start.size = Vector2(660, 160)
	b_start.pressed.connect(_on_start)
	add_child(b_start)
	var b_cont: Button = UIKit.icon_text_button("Lanjutkan", "app_notes", "soft", 44, Vector2(570, 110))
	b_cont.position = Vector2(286, 696)
	b_cont.size = Vector2(570, 110)
	b_cont.disabled = not SaveManager.has_save()
	b_cont.pressed.connect(func(): GameManager.continue_game())
	add_child(b_cont)
	var b_set: Button = UIKit.icon_text_button("Pengaturan", "ic_gear", "purple", 44, Vector2(570, 110))
	b_set.position = Vector2(286, 824)
	b_set.size = Vector2(570, 110)
	b_set.pressed.connect(func():
		var s: SettingsMenu = load("res://scenes/menu/settings_menu.tscn").instantiate()
		add_child(s)
		await s.closed
		b_cont.disabled = not SaveManager.has_save()
	)
	add_child(b_set)
	UIKit.stagger_in([b_start], 0.3, 0.0, Vector2(-70, 0), 0.45)
	UIKit.stagger_in([b_cont], 0.45, 0.0, Vector2(-70, 0), 0.45)
	UIKit.stagger_in([b_set], 0.55, 0.0, Vector2(-70, 0), 0.45)
	UIKit.shimmer(b_start, 1.4)


## Dua gelembung ucapan bergantian di atas Naya dan Caca, menampilkan tips etika digital.
func _build_bubbles() -> void:
	var speakers := [
		{"x": 1050.0, "w": 380.0, "tail": 170.0, "color": Color("#E8638B")},
		{"x": 1520.0, "w": 380.0, "tail": 320.0, "color": Color("#2FA37A")},
	]
	var y := 118.0
	var h := 108.0
	var bubbles: Array = []
	var labels: Array = []
	for sp in speakers:
		var b := Panel.new()
		var col: Color = sp["color"]
		b.add_theme_stylebox_override("panel", UIKit.box(Color.WHITE, 28, col, 5, true))
		b.position = Vector2(float(sp["x"]), y)
		b.size = Vector2(float(sp["w"]), h)
		b.pivot_offset = Vector2(float(sp["tail"]), h + 20.0)
		b.mouse_filter = Control.MOUSE_FILTER_IGNORE
		b.modulate.a = 0.0
		add_child(b)
		var tail := BubbleTail.new()
		tail.color = col
		tail.position = Vector2(float(sp["tail"]) - 20.0, h - 4.0)
		tail.size = Vector2(40, 28)
		b.add_child(tail)
		var l := UIKit.label("", 25, UIKit.INK, HORIZONTAL_ALIGNMENT_CENTER, true)
		l.position = Vector2(20, 8)
		l.size = Vector2(float(sp["w"]) - 40.0, h - 16.0)
		l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		l.clip_text = true
		b.add_child(l)
		bubbles.append(b)
		labels.append(l)
	var t := create_tween().set_loops()
	t.tween_interval(2.4)
	for i in TIPS.size():
		var b: Panel = bubbles[i % 2]
		var l: Label = labels[i % 2]
		t.tween_callback(_say.bind(l, String(TIPS[i])))
		t.tween_property(b, "modulate:a", 1.0, 0.25)
		t.parallel().tween_property(b, "scale", Vector2.ONE, 0.3).from(Vector2(0.7, 0.7)).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		t.tween_interval(3.0)
		t.tween_property(b, "modulate:a", 0.0, 0.25)
		t.tween_interval(0.35)


func _say(l: Label, txt: String) -> void:
	l.text = txt


## Ekor gelembung ucapan (segitiga putih dengan garis tepi).
class BubbleTail extends Control:
	var color: Color = Color("#4B7BE5")

	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		resized.connect(queue_redraw)

	func _draw() -> void:
		var pts := PackedVector2Array([Vector2(0, 0), Vector2(size.x, 0), Vector2(size.x * 0.5, size.y)])
		draw_colored_polygon(pts, Color.WHITE)
		draw_line(Vector2(0, 0), Vector2(size.x * 0.5, size.y), color, 5.0, true)
		draw_line(Vector2(size.x, 0), Vector2(size.x * 0.5, size.y), color, 5.0, true)
		draw_line(Vector2(3, 0), Vector2(size.x - 3.0, 0), Color.WHITE, 8.0)


func _toggle_sound() -> void:
	var muted: bool = AudioServer.is_bus_mute(0)
	AudioServer.set_bus_mute(0, not muted)
	_sound_btn.modulate = Color(1, 1, 1, 1) if muted else Color(0.6, 0.6, 0.6, 0.9)


func _toggle_fullscreen() -> void:
	var mode: int = DisplayServer.window_get_mode()
	if mode == DisplayServer.WINDOW_MODE_FULLSCREEN:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
	else:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)


func _on_quit() -> void:
	var ok: bool = await ConfirmPopup.ask(self, "Keluar dari permainan?", "Keluar", "Batal")
	if ok:
		_exit_game()


## Desktop/Android: tutup aplikasi. Web: kembali ke halaman sebelumnya (seperti tombol Back browser).
func _exit_game() -> void:
	if OS.has_feature("web"):
		JavaScriptBridge.eval("""
			(function () {
				if (window.history.length > 1) {
					window.history.back();
				} else if (document.referrer) {
					window.location.href = document.referrer;
				} else {
					window.close();
				}
			})();
		""")
	else:
		get_tree().quit()


func _on_start() -> void:
	if SaveManager.has_save():
		var ok: bool = await ConfirmPopup.ask(self, "Memulai permainan baru akan menghapus progres yang tersimpan. Lanjutkan?", "Mulai baru", "Batal")
		if not ok:
			return
	GameManager.start_new_game()
