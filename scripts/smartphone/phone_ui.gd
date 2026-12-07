class_name PhoneUI
extends RefCounted
## Komponen tampilan bersama untuk aplikasi smartphone: banner, kartu, chip, statistik, keadaan kosong,
## dan kartu lipat. Tujuannya agar layar aplikasi tidak penuh teks: pakai ikon, angka besar, dan bagian
## yang bisa dibuka-tutup.

const LEVEL_COLORS := [Color("#4B63E0"), Color("#2FA37A"), Color("#E8638B"), Color("#F29A1F"), Color("#8A5CE0"), Color("#1E9BC9")]


static func level_color(n: int) -> Color:
	return LEVEL_COLORS[clampi(n - 1, 0, LEVEL_COLORS.size() - 1)]


## Cari ikon di kit UI lalu di folder ikon smartphone. Hasil null bila tidak ada.
static func icon(name: String) -> Texture2D:
	for d in ["res://assets/ui/kit/", "res://assets/smartphone/ikon/"]:
		var p: String = String(d) + name + ".png"
		if ResourceLoader.exists(p):
			return UIKit.load_tex(p)
	return null


static func icon_rect(name: String, size: float) -> TextureRect:
	var t: TextureRect = UIKit.tex_rect(icon(name))
	t.custom_minimum_size = Vector2(size, size)
	t.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	return t


static func card(fill: Color = Color.WHITE, edge: Color = UIKit.BLUE_LIGHT, radius: int = 22) -> PanelContainer:
	var pc := PanelContainer.new()
	var sb: StyleBoxFlat = UIKit.box(fill, radius, edge, 2)
	sb.content_margin_left = 20
	sb.content_margin_right = 20
	sb.content_margin_top = 16
	sb.content_margin_bottom = 16
	pc.add_theme_stylebox_override("panel", sb)
	return pc


## Lingkaran berwarna lembut berisi ikon.
static func badge(icon_name: String, color: Color, d: float = 76.0) -> Control:
	var p := Panel.new()
	p.custom_minimum_size = Vector2(d, d)
	p.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p.add_theme_stylebox_override("panel", UIKit.box(color.lightened(0.78), int(d / 2.0), color.lightened(0.35), 3))
	var cc := CenterContainer.new()
	UIKit.full_rect(cc)
	cc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cc.add_child(icon_rect(icon_name, d * 0.58))
	p.add_child(cc)
	return p


## Label kecil berbentuk pil.
static func chip(text: String, color: Color, size: int = 22) -> Control:
	var pc := PanelContainer.new()
	var sb: StyleBoxFlat = UIKit.box(color, 18, color.darkened(0.1), 2)
	sb.content_margin_left = 14
	sb.content_margin_right = 14
	sb.content_margin_top = 3
	sb.content_margin_bottom = 3
	pc.add_theme_stylebox_override("panel", sb)
	pc.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	pc.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	pc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pc.add_child(UIKit.label(text, size, Color.WHITE))
	return pc


## Kartu angka: ikon, nilai besar, keterangan pendek.
static func stat(icon_name: String, value: String, caption: String, color: Color) -> Control:
	var pc := card(color.lightened(0.85), color.lightened(0.3), 24)
	pc.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 2)
	pc.add_child(v)
	var c := CenterContainer.new()
	c.add_child(icon_rect(icon_name, 50))
	v.add_child(c)
	v.add_child(UIKit.label(value, 42, color.darkened(0.35), HORIZONTAL_ALIGNMENT_CENTER))
	v.add_child(UIKit.label(caption, 21, Color("#5B6785"), HORIZONTAL_ALIGNMENT_CENTER))
	return pc


static func stat_row(items: Array) -> HBoxContainer:
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 12)
	for it in items:
		h.add_child(it)
	return h


## Banner judul aplikasi: warna penuh, judul putih, ikon besar di kanan.
static func hero(icon_name: String, title: String, subtitle: String, color: Color) -> Control:
	var pc := PanelContainer.new()
	var sb: StyleBoxFlat = UIKit.box(color, 28, color.darkened(0.15), 3, true)
	sb.content_margin_left = 26
	sb.content_margin_right = 20
	sb.content_margin_top = 16
	sb.content_margin_bottom = 16
	pc.add_theme_stylebox_override("panel", sb)
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 16)
	pc.add_child(h)
	var tv := VBoxContainer.new()
	tv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tv.alignment = BoxContainer.ALIGNMENT_CENTER
	h.add_child(tv)
	tv.add_child(UIKit.label(title, 36, Color.WHITE, HORIZONTAL_ALIGNMENT_LEFT, true))
	if subtitle != "":
		tv.add_child(UIKit.label(subtitle, 24, Color(1, 1, 1, 0.92), HORIZONTAL_ALIGNMENT_LEFT, true))
	h.add_child(icon_rect(icon_name, 100))
	return pc


## Keadaan kosong: ikon besar pudar, judul singkat, petunjuk satu baris.
static func empty(icon_name: String, title: String, hint: String = "") -> Control:
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 10)
	var c := CenterContainer.new()
	var ic: TextureRect = icon_rect(icon_name, 150)
	ic.modulate = Color(1, 1, 1, 0.6)
	c.add_child(ic)
	v.add_child(c)
	v.add_child(UIKit.label(title, 30, UIKit.NAVY, HORIZONTAL_ALIGNMENT_CENTER, true))
	if hint != "":
		v.add_child(UIKit.label(hint, 24, Color("#6B7785"), HORIZONTAL_ALIGNMENT_CENTER, true))
	return v


## Satu poin singkat dengan ikon kecil.
static func bullet(text: String, icon_name: String = "check", size: int = 26) -> Control:
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 12)
	var ic: TextureRect = icon_rect(icon_name, 36)
	ic.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	h.add_child(ic)
	h.add_child(UIKit.label(text, size, UIKit.INK, HORIZONTAL_ALIGNMENT_LEFT, true))
	return h


## Kartu lipat: judul selalu terlihat, isi muncul saat diketuk. fill_body dipanggil dengan VBoxContainer isi.
static func fold(title: String, icon_name: String, color: Color, fill_body: Callable, start_open: bool = false, subtitle: String = "") -> Control:
	var pc := card(Color.WHITE, color.lightened(0.35), 24)
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 12)
	pc.add_child(col)
	var head := HBoxContainer.new()
	head.add_theme_constant_override("separation", 14)
	head.mouse_filter = Control.MOUSE_FILTER_STOP
	head.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	col.add_child(head)
	if icon_name != "":
		head.add_child(badge(icon_name, color, 64))
	var tv := VBoxContainer.new()
	tv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tv.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	tv.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tv.add_child(UIKit.label(title, 28, UIKit.INK, HORIZONTAL_ALIGNMENT_LEFT, true))
	if subtitle != "":
		tv.add_child(UIKit.label(subtitle, 21, Color("#6B7785"), HORIZONTAL_ALIGNMENT_LEFT, true))
	head.add_child(tv)
	var arrow: TextureRect = icon_rect("arrow_right", 34)
	arrow.pivot_offset = Vector2(17, 17)
	arrow.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	head.add_child(arrow)
	var body := VBoxContainer.new()
	body.add_theme_constant_override("separation", 10)
	body.visible = start_open
	col.add_child(body)
	fill_body.call(body)
	arrow.rotation_degrees = 90.0 if start_open else 0.0
	head.gui_input.connect(func(ev: InputEvent):
		if ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT:
			AudioManager.play_sfx("click")
			body.visible = not body.visible
			arrow.rotation_degrees = 90.0 if body.visible else 0.0
	)
	return pc
