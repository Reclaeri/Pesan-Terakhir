class_name UIKit
extends RefCounted
## Pembantu UI: warna, gaya, tombol, avatar, ikon gambar (bintang, gembok).

const BLUE := Color("#4B7BE5")
const BLUE_DARK := Color("#2D4FB8")
const BLUE_LIGHT := Color("#D9E0FF")
const BLUE_PALE := Color("#EEF1FF")
const YELLOW := Color("#FFC93C")
const YELLOW_DARK := Color("#E0A800")
const INK := Color("#1F2F5C")
const GREEN := Color("#3DBE7A")
const RED := Color("#E5534B")
const GRAY := Color("#B8C2CC")
const WHITE := Color("#FFFFFF")
const PURPLE := Color("#7A6BF0")
const PURPLE_DARK := Color("#5646C9")
const LAVENDER := Color("#E7E4FF")
const NAVY := Color("#24336F")

static var _circle: Shader = null


static func load_tex(path: String) -> Texture2D:
	if ResourceLoader.exists(path):
		var t = load(path)
		if t is Texture2D:
			return t
	push_warning("Tekstur tidak ditemukan: %s" % path)
	return null


static func read_json(path: String) -> Variant:
	if not FileAccess.file_exists(path):
		push_error("File data tidak ada: %s" % path)
		return {}
	var f := FileAccess.open(path, FileAccess.READ)
	var v = JSON.parse_string(f.get_as_text())
	f.close()
	if v == null:
		push_error("JSON tidak valid: %s" % path)
		return {}
	return v


static func box(color: Color, radius: int = 24, border: Color = Color(0, 0, 0, 0), border_w: int = 0, shadow: bool = false) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = color
	s.set_corner_radius_all(radius)
	s.border_color = border
	s.set_border_width_all(border_w)
	if shadow:
		s.shadow_color = Color(0.20, 0.18, 0.55, 0.28)
		s.shadow_size = 8
		s.shadow_offset = Vector2(0, 4)
	s.content_margin_left = 16
	s.content_margin_right = 16
	s.content_margin_top = 10
	s.content_margin_bottom = 10
	return s


## Latar gradasi biru -> lavender seperti contoh tampilan.
static func gradient_bg(top: Color = Color("#BFD3FF"), bottom: Color = Color("#E3DCFF")) -> TextureRect:
	var g := Gradient.new()
	g.set_color(0, top)
	g.set_color(1, bottom)
	var gt := GradientTexture2D.new()
	gt.gradient = g
	gt.fill_from = Vector2(0.5, 0.0)
	gt.fill_to = Vector2(0.5, 1.0)
	gt.width = 8
	gt.height = 256
	var t := TextureRect.new()
	t.texture = gt
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.stretch_mode = TextureRect.STRETCH_SCALE
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	full_rect(t)
	return t


## Panel bergaya kartu "ponsel": isi lembut, tepi ungu-biru tebal.
static func phone_card(fill: Color = Color("#F3F1FF"), edge: Color = Color("#6E78E8"), radius: int = 34) -> StyleBoxFlat:
	return box(fill, radius, edge, 6, true)


## Pil judul dengan ikon rumah bulat di kiri (seperti header di contoh).
static func header_pill(text: String, width: int = 1000, size: int = 36, icon: String = "ic_home") -> Panel:
	var p := Panel.new()
	p.add_theme_stylebox_override("panel", skin_box("blue"))
	p.size = Vector2(width, 84)
	p.custom_minimum_size = Vector2(width, 84)
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var ic: TextureRect = kit_rect(icon, Vector2(72, 72))
	ic.position = Vector2(8, 4)
	p.add_child(ic)
	var tl := label(text, size, Color.WHITE, HORIZONTAL_ALIGNMENT_LEFT)
	tl.position = Vector2(96, 0)
	tl.size = Vector2(width - 120, 78)
	tl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	tl.clip_text = true
	tl.add_theme_color_override("font_outline_color", Color("#12389A"))
	tl.add_theme_constant_override("outline_size", 6)
	p.add_child(tl)
	return p


## Tombol bulat bergambar (jeda, rumah, suara, layar penuh, tutup...) dari kit aset.
static func icon_button(icon: String, size: int = 84, tooltip: String = "") -> TextureButton:
	var b := TextureButton.new()
	b.texture_normal = kit(icon)
	b.ignore_texture_size = true
	b.stretch_mode = TextureButton.STRETCH_KEEP_ASPECT_CENTERED
	b.custom_minimum_size = Vector2(size, size)
	b.size = Vector2(size, size)
	b.focus_mode = Control.FOCUS_NONE
	b.tooltip_text = tooltip
	b.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	juice(b)
	return b


## Tombol dengan ikon bulat kecil di kiri teks (mis. Lanjutkan dengan ikon play).
static func icon_text_button(text: String, icon: String, kind: String = "primary", size: int = 38, min_size: Vector2 = Vector2(0, 88)) -> Button:
	var b: Button = button(text, kind, size, min_size)
	b.icon = kit(icon)
	b.expand_icon = true
	b.add_theme_constant_override("icon_max_width", int(min_size.y * 0.62))
	b.add_theme_constant_override("h_separation", 18)
	return b


static func full_rect(c: Control) -> void:
	c.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)


static func label(text: String, size: int = 32, color: Color = INK, align: int = HORIZONTAL_ALIGNMENT_LEFT, wrap: bool = false) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	l.horizontal_alignment = align
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if wrap:
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return l


const KIT := "res://assets/ui/kit/"

static var _skins: Dictionary = {}


## Gambar dari kit aset baru: res://assets/ui/kit/<nama>.png
static func kit(name: String) -> Texture2D:
	return load_tex(KIT + name + ".png")


## Gambar kit sebagai TextureRect (tidak menangkap klik).
static func kit_rect(name: String, size: Vector2 = Vector2.ZERO) -> TextureRect:
	var t: TextureRect = tex_rect(kit(name))
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	t.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	if size != Vector2.ZERO:
		t.custom_minimum_size = size
		t.size = size
	return t


## StyleBoxTexture 9-slice dari skin_<kind>.png (tombol glossy) atau panel besar.
static func skin_box(kind: String, tint: Color = Color.WHITE, panel: bool = false, h: float = 0.0) -> StyleBoxTexture:
	var key: String = "%s_%s_%s_%d" % [kind, tint.to_html(), str(panel), int(h)]
	if _skins.has(key):
		return _skins[key]
	var sb := StyleBoxTexture.new()
	sb.texture = kit("skin_" + kind)
	if panel:
		sb.texture_margin_left = 70.0
		sb.texture_margin_right = 70.0
		sb.texture_margin_top = 70.0
		sb.texture_margin_bottom = 70.0
		sb.content_margin_left = 24.0
		sb.content_margin_right = 24.0
		sb.content_margin_top = 18.0
		sb.content_margin_bottom = 18.0
	else:
		sb.texture_margin_left = 44.0
		sb.texture_margin_right = 44.0
		sb.texture_margin_top = 38.0
		sb.texture_margin_bottom = 44.0
		if h > 0.0 and h < 84.0:
			sb.texture_margin_top = maxf(18.0, h * 0.46)
			sb.texture_margin_bottom = maxf(20.0, h * 0.54)
		sb.content_margin_left = 22.0
		sb.content_margin_right = 22.0
		sb.content_margin_top = 8.0
		sb.content_margin_bottom = 14.0
	sb.modulate_color = tint
	sb.axis_stretch_horizontal = StyleBoxTexture.AXIS_STRETCH_MODE_STRETCH
	sb.axis_stretch_vertical = StyleBoxTexture.AXIS_STRETCH_MODE_STRETCH
	_skins[key] = sb
	return sb


static func style_button(b: Button, kind: String = "primary") -> void:
	var skin_name: String = "blue"
	var txt: Color = WHITE
	match kind:
		"yellow":
			skin_name = "yellow"
			txt = Color("#5A3A00")
		"purple":
			skin_name = "purple"
		"soft":
			skin_name = "soft"
			txt = Color("#1F4FB0")
		"green":
			skin_name = "green"
		"red":
			skin_name = "red"
		"white":
			skin_name = "white"
			txt = INK
	var bh: float = b.custom_minimum_size.y
	b.add_theme_stylebox_override("normal", skin_box(skin_name, Color.WHITE, false, bh))
	b.add_theme_stylebox_override("hover", skin_box(skin_name, Color(1.1, 1.1, 1.1), false, bh))
	b.add_theme_stylebox_override("pressed", skin_box(skin_name, Color(0.85, 0.85, 0.85), false, bh))
	b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	b.add_theme_stylebox_override("disabled", skin_box("gray", Color.WHITE, false, bh))
	for c in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
		b.add_theme_color_override(c, txt)
	b.add_theme_color_override("font_disabled_color", Color("#7B8794"))
	b.add_theme_constant_override("outline_size", 0)


static func button(text: String, kind: String = "primary", size: int = 34, min_size: Vector2 = Vector2(0, 76)) -> Button:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = min_size
	b.add_theme_font_size_override("font_size", size)
	b.focus_mode = Control.FOCUS_NONE
	b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	style_button(b, kind)
	juice(b)
	return b


## Animasi hover/klik + suara untuk Button / kontrol lain.
static func juice(c: Control) -> void:
	c.mouse_entered.connect(func():
		var bb0 := c as BaseButton
		if bb0 != null and bb0.disabled:
			return
		AudioManager.play_sfx("hover")
		c.pivot_offset = c.size / 2.0
		var t := c.create_tween()
		t.tween_property(c, "scale", Vector2(1.04, 1.04), 0.08)
	)
	c.mouse_exited.connect(func():
		c.pivot_offset = c.size / 2.0
		var t := c.create_tween()
		t.tween_property(c, "scale", Vector2.ONE, 0.08)
	)
	var bb := c as BaseButton
	if bb != null:
		bb.button_down.connect(func():
			c.pivot_offset = c.size / 2.0
			var t := c.create_tween()
			t.tween_property(c, "scale", Vector2(0.95, 0.95), 0.05)
		)
		bb.button_up.connect(func():
			var t := c.create_tween()
			t.tween_property(c, "scale", Vector2(1.04, 1.04), 0.08)
		)
		bb.pressed.connect(func(): AudioManager.play_sfx("click"))


static func pop_in(c: Control, dur: float = 0.28) -> void:
	c.pivot_offset = c.size / 2.0
	c.scale = Vector2(0.8, 0.8)
	c.modulate.a = 0.0
	var t := c.create_tween().set_parallel(true)
	t.tween_property(c, "scale", Vector2.ONE, dur).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	t.tween_property(c, "modulate:a", 1.0, dur * 0.7)


## --- Animasi ringan -----------------------------------------------------------

## Muncul berurutan: memudar masuk, geser sedikit (slide), dan/atau membesar (pop).
## Untuk anak Container pakai slide = Vector2.ZERO supaya tidak berebut posisi dengan layout.
static func stagger_in(nodes: Array, start: float = 0.0, step: float = 0.07, slide: Vector2 = Vector2(0, 28), dur: float = 0.35, pop: bool = false) -> void:
	for i in nodes.size():
		var c: Control = nodes[i] as Control
		if c == null:
			continue
		var target: Vector2 = c.position
		c.modulate.a = 0.0
		if slide != Vector2.ZERO:
			c.position = target + slide
		if pop:
			c.scale = Vector2(0.7, 0.7)
		_stagger_one(c, target, start + step * float(i), slide, dur, pop)


static func _stagger_one(c: Control, target: Vector2, delay: float, slide: Vector2, dur: float, pop: bool) -> void:
	if not c.is_inside_tree():
		await c.tree_entered
	if not is_instance_valid(c):
		return
	var t := c.create_tween().set_parallel(true)
	t.tween_callback(func():
		if is_instance_valid(c):
			c.pivot_offset = c.size / 2.0
	).set_delay(delay)
	t.tween_property(c, "modulate:a", 1.0, dur).set_delay(delay)
	if slide != Vector2.ZERO:
		t.tween_property(c, "position", target, dur).set_delay(delay).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	if pop:
		t.tween_property(c, "scale", Vector2.ONE, dur).set_delay(delay).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


## Angka naik dari 0 ke nilai akhir. fmt dipakai seperti "%d" atau "%d/18".
static func count_up(l: Label, to: int, dur: float = 0.9, fmt: String = "%d", delay: float = 0.0) -> void:
	l.text = fmt % 0
	if not l.is_inside_tree():
		await l.tree_entered
	if not is_instance_valid(l):
		return
	var setter := func(v: float) -> void:
		if is_instance_valid(l):
			l.text = fmt % int(round(v))
	var t := l.create_tween()
	t.tween_method(setter, 0.0, float(to), dur).set_delay(delay).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)


## Bar terisi perlahan dari 0.
static func fill_bar(b: ProgressBar, to: float, dur: float = 0.9, delay: float = 0.0) -> void:
	b.value = 0.0
	if not b.is_inside_tree():
		await b.tree_entered
	if not is_instance_valid(b):
		return
	b.create_tween().tween_property(b, "value", to, dur).set_delay(delay).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)


## Naik-turun pelan (untuk ikon atau piala). Hanya untuk node non-Container.
static func bob(c: Control, amp: float = 6.0, dur: float = 1.4) -> void:
	var y: float = c.position.y
	var t := c.create_tween().set_loops()
	t.tween_property(c, "position:y", y - amp, dur).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	t.tween_property(c, "position:y", y + amp, dur).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)


## Membesar-mengecil halus. Jangan dipakai pada Button yang sudah punya efek hover.
static func pulse(c: Control, amount: float = 0.05, dur: float = 0.8) -> void:
	c.pivot_offset = c.size / 2.0
	var t := c.create_tween().set_loops()
	t.tween_property(c, "scale", Vector2.ONE * (1.0 + amount), dur).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	t.tween_property(c, "scale", Vector2.ONE, dur).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)


## Kilau lembut: warna berkedip sedikit lebih terang. delay agar tidak bentrok dengan animasi masuk.
static func shimmer(c: CanvasItem, delay: float = 0.0, dur: float = 0.9) -> void:
	var t := c.create_tween().set_loops()
	t.tween_interval(delay)
	t.tween_property(c, "modulate", Color(1.14, 1.1, 0.96), dur).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	t.tween_property(c, "modulate", Color.WHITE, dur).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)



## Kursor ketik hitam yang berkedip, supaya jelas pemain sedang mengetik di kolom mana.
## Warna kursor bawaan Godot hampir putih, tak terlihat di kotak putih.
static func style_input(le: LineEdit) -> void:
	le.caret_blink = true
	le.caret_blink_interval = 0.5
	le.add_theme_color_override("caret_color", Color("#111827"))
	le.add_theme_color_override("font_placeholder_color", Color("#6B7A99"))
	le.add_theme_color_override("selection_color", Color(0.29, 0.48, 0.9, 0.35))
	le.add_theme_constant_override("caret_width", 3)


## Latar bergerak pelan (zoom masuk-keluar). Pivot di tengah layar 1920x1080.
static func drift(c: Control, zoom: float = 1.035, dur: float = 14.0) -> void:
	c.pivot_offset = Vector2(960, 540)
	var t := c.create_tween().set_loops()
	t.tween_property(c, "scale", Vector2(zoom, zoom), dur).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	t.tween_property(c, "scale", Vector2.ONE, dur).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)


## Gradasi biru tua transparan di tepi atas atau bawah layar, agar kartu dan tombol lebih terbaca.
static func edge_shade(from_top: bool = false, strength: float = 0.3, reach: float = 0.35) -> TextureRect:
	var g := Gradient.new()
	g.set_color(0, Color(0.10, 0.20, 0.50, strength))
	g.set_color(1, Color(0.10, 0.20, 0.50, 0.0))
	var gt := GradientTexture2D.new()
	gt.gradient = g
	gt.width = 8
	gt.height = 256
	if from_top:
		gt.fill_from = Vector2(0.5, 0.0)
		gt.fill_to = Vector2(0.5, reach)
	else:
		gt.fill_from = Vector2(0.5, 1.0)
		gt.fill_to = Vector2(0.5, 1.0 - reach)
	var t := TextureRect.new()
	t.texture = gt
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.stretch_mode = TextureRect.STRETCH_SCALE
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	full_rect(t)
	return t


static func fade_in(c: CanvasItem, dur: float = 0.3) -> void:
	c.modulate.a = 0.0
	var t := c.create_tween()
	t.tween_property(c, "modulate:a", 1.0, dur)


static func shake(c: Control) -> void:
	var x: float = c.position.x
	var t := c.create_tween()
	t.tween_property(c, "position:x", x - 10, 0.05)
	t.tween_property(c, "position:x", x + 10, 0.05)
	t.tween_property(c, "position:x", x - 6, 0.05)
	t.tween_property(c, "position:x", x, 0.05)


static func clear_children(n: Node) -> void:
	for c in n.get_children():
		n.remove_child(c)
		c.queue_free()


static func tex_rect(tex: Texture2D, stretch: int = TextureRect.STRETCH_KEEP_ASPECT_CENTERED) -> TextureRect:
	var t := TextureRect.new()
	t.texture = tex
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.stretch_mode = stretch
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return t


static func background(path: String) -> TextureRect:
	var t := tex_rect(load_tex(path), TextureRect.STRETCH_KEEP_ASPECT_COVERED)
	full_rect(t)
	return t


static func avatar(key: String, size: int = 96) -> Control:
	var holder := Control.new()
	holder.custom_minimum_size = Vector2(size, size)
	holder.size = Vector2(size, size)
	holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var ring := Panel.new()
	ring.add_theme_stylebox_override("panel", box(DialogueManager.color_of(key).lightened(0.55), size / 2, DialogueManager.color_of(key), 4))
	ring.size = Vector2(size, size)
	ring.mouse_filter = Control.MOUSE_FILTER_IGNORE
	holder.add_child(ring)
	var tex: Texture2D = DialogueManager.avatar_texture(key)
	if tex:
		var tr := tex_rect(tex, TextureRect.STRETCH_SCALE)
		tr.position = Vector2(4, 4)
		tr.size = Vector2(size - 8, size - 8)
		tr.material = _circle_material()
		holder.add_child(tr)
	return holder


static func _circle_material() -> ShaderMaterial:
	if _circle == null:
		_circle = Shader.new()
		_circle.code = "shader_type canvas_item;\nvoid fragment() {\n\tvec4 c = texture(TEXTURE, UV);\n\tfloat d = length(UV - vec2(0.5));\n\tc.a *= 1.0 - smoothstep(0.47, 0.5, d);\n\tCOLOR = c;\n}\n"
	var m := ShaderMaterial.new()
	m.shader = _circle
	return m


static func stars_row(count: int, total: int = 3, size: int = 56) -> HBoxContainer:
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 6)
	h.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for i in total:
		var s := StarIcon.new()
		s.filled = i < count
		s.custom_minimum_size = Vector2(size, size)
		h.add_child(s)
	return h


static func feedback_texture(good: bool) -> Texture2D:
	var atlas := AtlasTexture.new()
	atlas.atlas = load_tex("res://assets/ui/feedback_badges.png")
	# Asset berisi badge centang di kiri dan silang di kanan.
	atlas.region = Rect2(0 if good else 887, 0, 887, 887)
	return atlas


class StarIcon extends Control:
	var filled: bool = true

	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		# HBoxContainer menetapkan ukuran setelah node dibuat; gambar ulang sesudah layout.
		resized.connect(queue_redraw)

	func _draw() -> void:
		var tex := UIKit.kit("star")
		if tex == null:
			tex = UIKit.load_tex("res://assets/ui/golden_star.png")
		if tex != null:
			draw_texture_rect(tex, Rect2(Vector2.ZERO, size), false, Color.WHITE if filled else Color(0.55, 0.6, 0.65, 0.4))
			return
		var c: Vector2 = size / 2.0
		var r: float = minf(size.x, size.y) / 2.0
		var pts := PackedVector2Array()
		for i in 10:
			var rad: float = r if i % 2 == 0 else r * 0.45
			var ang: float = -PI / 2.0 + i * PI / 5.0
			pts.append(c + Vector2(cos(ang), sin(ang)) * rad)
		draw_colored_polygon(pts, UIKit.YELLOW if filled else Color("#D5DBE1"))
		pts.append(pts[0])
		draw_polyline(pts, UIKit.YELLOW_DARK if filled else Color("#B8C2CC"), 3.0)


class LockIcon extends Control:
	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
		# Ukuran kartu level terkunci juga baru tersedia setelah layout.
		resized.connect(queue_redraw)

	func _draw() -> void:
		# Gambar gembok baru lebih dulu; kit lama hanya cadangan.
		var tex: Texture2D = null
		if ResourceLoader.exists("res://assets/ui/gembok_level.png"):
			tex = load("res://assets/ui/gembok_level.png")
		if tex == null:
			tex = UIKit.kit("lock")
		if tex == null:
			tex = UIKit.load_tex("res://assets/ui/padlock_security.png")
		if tex != null:
			draw_texture_rect(tex, Rect2(Vector2.ZERO, size), false, Color.WHITE)
			return
		var w: float = size.x
		var h: float = size.y
		draw_arc(Vector2(w / 2.0, h * 0.4), w * 0.25, PI, TAU, 24, Color("#6B7785"), 8.0)
		draw_line(Vector2(w * 0.25, h * 0.4), Vector2(w * 0.25, h * 0.5), Color("#6B7785"), 8.0)
		draw_line(Vector2(w * 0.75, h * 0.4), Vector2(w * 0.75, h * 0.5), Color("#6B7785"), 8.0)
		draw_rect(Rect2(w * 0.12, h * 0.48, w * 0.76, h * 0.46), Color("#6B7785"))
		draw_circle(Vector2(w / 2.0, h * 0.7), w * 0.07, Color("#E9EDF1"))


class HomeIcon extends Control:
	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		resized.connect(queue_redraw)

	func _draw() -> void:
		var w: float = size.x
		var h: float = size.y
		var col := Color("#3F5BD8")
		draw_colored_polygon(PackedVector2Array([Vector2(w * 0.5, 0.0), Vector2(w, h * 0.48), Vector2(w * 0.86, h * 0.48), Vector2(w * 0.86, h), Vector2(w * 0.14, h), Vector2(w * 0.14, h * 0.48), Vector2(0.0, h * 0.48)]), col)
		draw_rect(Rect2(w * 0.4, h * 0.6, w * 0.2, h * 0.4), Color("#EAF0FF"))
