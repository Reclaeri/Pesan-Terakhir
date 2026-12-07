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

## Ukuran font minimum (px desain 1920x1080). Di HP landscape skala layar sekitar 0,36-0,45,
## jadi 28 px tampil sekitar 10-12 px. Di bawah itu sulit dibaca anak.
const MIN_FONT := 28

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
	l.add_theme_font_size_override("font_size", maxi(size, MIN_FONT))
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
	b.add_theme_font_size_override("font_size", maxi(size, MIN_FONT))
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
	# HP (web): spasi dari keyboard sentuh hilang di jalur bawaan Godot, pakai input HTML asli.
	WebInput.attach(le)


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


## Gambar gembok disimpan di dalam skrip (base64) supaya selalu tampil tanpa bergantung pada file/impor aset.
const LOCK_PNG_B64 := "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"
static var _lock_tex: Texture2D = null


static func lock_texture() -> Texture2D:
	if _lock_tex != null:
		return _lock_tex
	var img := Image.new()
	if img.load_png_from_buffer(Marshalls.base64_to_raw(LOCK_PNG_B64)) != OK:
		return null
	img.generate_mipmaps()
	_lock_tex = ImageTexture.create_from_image(img)
	return _lock_tex


class LockIcon extends Control:
	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
		# Ukuran kartu level terkunci juga baru tersedia setelah layout.
		resized.connect(queue_redraw)

	func _draw() -> void:
		var tex: Texture2D = UIKit.lock_texture()
		if tex != null:
			draw_texture_rect(tex, Rect2(Vector2.ZERO, size), false, Color.WHITE)
			return
		# Cadangan jika PNG gagal dibaca: gembok gambar manual.
		var w: float = size.x
		var h: float = size.y
		var navy := Color("#12389A")
		draw_arc(Vector2(w / 2.0, h * 0.42), w * 0.26, PI, TAU, 24, navy, 9.0)
		draw_line(Vector2(w * 0.24, h * 0.42), Vector2(w * 0.24, h * 0.52), navy, 9.0)
		draw_line(Vector2(w * 0.76, h * 0.42), Vector2(w * 0.76, h * 0.52), navy, 9.0)
		draw_rect(Rect2(w * 0.08, h * 0.46, w * 0.84, h * 0.5), navy)
		draw_rect(Rect2(w * 0.14, h * 0.52, w * 0.72, h * 0.38), Color("#FFC21A"))
		draw_circle(Vector2(w / 2.0, h * 0.68), w * 0.08, Color("#5C3400"))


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
