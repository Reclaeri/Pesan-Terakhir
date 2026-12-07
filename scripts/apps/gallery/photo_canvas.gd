class_name PhotoCanvas
extends Control
## Foto interaktif di Gallery (Level 3): bagian foto bisa diperiksa (diketuk) dan disamarkan (alat diseret/dipilih).
## Data bagian foto = "regions" dari data/minigames/privacy_editor_l3.json (rect dinormalisasi 0..1).

signal region_tapped(rid: String)
signal region_dropped(rid: String, tool: String)

const W := 685.0
const H := 385.0

## "inspect": bagian foto bisa diketuk. "edit": bagian foto menerima alat yang diseret. "view": hanya tampil.
var mode: String = "inspect"
var _bg_img: Image = null
var _nodes: Dictionary = {}
var _regions: Dictionary = {}


## Penutup efek di atas satu bagian foto (Blur, Pixelate, Sensor, Hapus info) + bingkai penanda.
class PhotoFx extends Control:
	var fx_mode: String = ""
	var colors: Array = []
	var cols: int = 1
	var rows: int = 1
	## "": tanpa bingkai, "hover": kuning (bisa diketuk), "found": hijau (sudah ditemukan).
	var mark: String = ""

	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		clip_contents = true
		resized.connect(queue_redraw)

	func set_fx(m: String) -> void:
		fx_mode = m
		queue_redraw()

	func set_mark(m: String) -> void:
		mark = m
		queue_redraw()

	func _draw() -> void:
		var w: float = size.x
		var h: float = size.y
		if fx_mode == "":
			if mark == "":
				return
			var c: Color = Color("#3DBE7A") if mark == "found" else Color("#FFC93C")
			var step: float = 16.0
			var x: float = 0.0
			while x < w:
				draw_line(Vector2(x, 2), Vector2(minf(x + step * 0.6, w), 2), c, 4.0)
				draw_line(Vector2(x, h - 2), Vector2(minf(x + step * 0.6, w), h - 2), c, 4.0)
				x += step
			var y: float = 0.0
			while y < h:
				draw_line(Vector2(2, y), Vector2(2, minf(y + step * 0.6, h)), c, 4.0)
				draw_line(Vector2(w - 2, y), Vector2(w - 2, minf(y + step * 0.6, h)), c, 4.0)
				y += step
			return
		var cw: float = w / float(cols)
		var ch: float = h / float(rows)
		match fx_mode:
			"pixel":
				for r in rows:
					for c2 in cols:
						draw_rect(Rect2(c2 * cw, r * ch, cw + 1.0, ch + 1.0), colors[r * cols + c2])
			"blur":
				draw_rect(Rect2(0, 0, w, h), Color(1, 1, 1, 0.55))
				for r in rows:
					for c2 in cols:
						var col2: Color = colors[r * cols + c2]
						draw_circle(Vector2((c2 + 0.5) * cw, (r + 0.5) * ch), maxf(cw, ch) * 0.95, Color(col2.r, col2.g, col2.b, 0.5))
				draw_rect(Rect2(0, 0, w, h), Color(1, 1, 1, 0.2))
			"sensor":
				draw_rect(Rect2(0, 0, w, h), Color(0.08, 0.08, 0.14, 0.97))
				var i: float = -h
				while i < w:
					draw_line(Vector2(i, h), Vector2(i + h, 0), Color(1, 1, 1, 0.12), 4.0)
					i += 22.0
			"hapus":
				draw_rect(Rect2(0, 0, w, h), Color("#E7E4FF"))
				draw_string(ThemeDB.fallback_font, Vector2(8, h * 0.68), "Info dihapus", HORIZONTAL_ALIGNMENT_LEFT, w - 10.0, 18, Color("#5646C9"))


## Satu bagian foto: bisa diketuk, bisa menerima alat yang dijatuhkan.
class PhotoRegion extends Control:
	var rid: String = ""
	var canvas: Control = null
	var fx: PhotoFx = null

	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_STOP
		mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND

	func _gui_input(ev: InputEvent) -> void:
		if ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT:
			canvas.emit_signal("region_tapped", rid)

	func _can_drop_data(_at_position: Vector2, data: Variant) -> bool:
		return String(canvas.get("mode")) == "edit" and typeof(data) == TYPE_DICTIONARY and data.has("tool")

	func _drop_data(_at_position: Vector2, data: Variant) -> void:
		canvas.emit_signal("region_dropped", rid, String(data["tool"]))

	func _notification(what: int) -> void:
		if fx == null:
			return
		if what == NOTIFICATION_MOUSE_ENTER and fx.mark == "" and fx.fx_mode == "" and String(canvas.get("mode")) != "view":
			fx.set_mark("hover")
		elif what == NOTIFICATION_MOUSE_EXIT and fx.mark == "hover":
			fx.set_mark("")


func setup(photo_tex: Texture2D, region_list: Array, bg_color: Color = Color(0, 0, 0, 0)) -> void:
	custom_minimum_size = Vector2(W, H)
	size = Vector2(W, H)
	clip_contents = true
	if photo_tex != null:
		_bg_img = photo_tex.get_image()
		if _bg_img != null and _bg_img.is_compressed():
			_bg_img.decompress()
	if bg_color.a > 0.0:
		var cr := ColorRect.new()
		cr.color = bg_color
		cr.size = Vector2(W, H)
		cr.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(cr)
	else:
		var bg := UIKit.tex_rect(photo_tex, TextureRect.STRETCH_KEEP_ASPECT_COVERED)
		bg.size = Vector2(W, H)
		add_child(bg)
	for r in region_list:
		_regions[String(r["id"])] = r
		add_child(_make_region(r))


func _make_region(r: Dictionary) -> Control:
	var rect: Array = r["rect"]
	var reg := PhotoRegion.new()
	reg.rid = String(r["id"])
	reg.canvas = self
	reg.position = Vector2(float(rect[0]) * W, float(rect[1]) * H)
	reg.size = Vector2(float(rect[2]) * W, float(rect[3]) * H)
	var kind: String = String(r.get("kind", "none"))
	if kind == "face":
		var av := UIKit.avatar(String(r.get("who", "bima")), int(minf(reg.size.x, reg.size.y)))
		av.position = Vector2.ZERO
		reg.add_child(av)
	elif kind == "bubble":
		var bp := Panel.new()
		bp.add_theme_stylebox_override("panel", UIKit.box(Color(String(r.get("fill", "#FFFFFF"))), 16, Color("#B8C2CC"), 2))
		bp.size = reg.size
		bp.mouse_filter = Control.MOUSE_FILTER_IGNORE
		reg.add_child(bp)
		var bl := UIKit.label(String(r.get("text", "")), int(r.get("font", 21)), Color("#1F2F5C"), HORIZONTAL_ALIGNMENT_LEFT, true)
		bl.position = Vector2(12, 4)
		bl.size = Vector2(reg.size.x - 24.0, reg.size.y - 8.0)
		bl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		bp.add_child(bl)
	elif kind == "sign" or kind == "tag":
		var pl := Panel.new()
		var fill: Color = Color("#FFF3C4") if kind == "sign" else Color(0.1, 0.1, 0.2, 0.7)
		pl.add_theme_stylebox_override("panel", UIKit.box(fill, 6, Color("#8A5A00") if kind == "sign" else Color(1, 1, 1, 0.5), 2))
		pl.size = reg.size
		pl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		reg.add_child(pl)
		var lb := UIKit.label(String(r.get("text", "")), maxi(18, int(reg.size.y * 0.5)), Color("#3A2600") if kind == "sign" else Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER)
		lb.size = reg.size
		lb.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		lb.clip_text = true
		pl.add_child(lb)
	var fx := PhotoFx.new()
	fx.size = reg.size
	reg.add_child(fx)
	reg.fx = fx
	_nodes[reg.rid] = reg
	return reg


func _sample(rect: Array, cols: int, rows: int) -> Array:
	var out: Array = []
	for j in rows:
		for i in cols:
			var col := Color("#8FA0C8")
			if _bg_img != null:
				var u: float = float(rect[0]) + float(rect[2]) * (float(i) + 0.5) / float(cols)
				var v: float = float(rect[1]) + float(rect[3]) * (float(j) + 0.5) / float(rows)
				var px: int = clampi(int(u * _bg_img.get_width()), 0, _bg_img.get_width() - 1)
				var py: int = clampi(int(v * _bg_img.get_height()), 0, _bg_img.get_height() - 1)
				col = _bg_img.get_pixel(px, py)
			out.append(col)
	return out


## Pasang efek penyamar pada satu bagian foto.
func apply_effect(rid: String, tool: String) -> void:
	if not _nodes.has(rid):
		return
	var reg: PhotoRegion = _nodes[rid]
	var rect: Array = _regions[rid]["rect"]
	var is_pixel: bool = tool == "pixel"
	reg.fx.cols = maxi(3, int(reg.size.x / 14.0)) if is_pixel else 5
	reg.fx.rows = maxi(2, int(reg.size.y / 14.0)) if is_pixel else 3
	reg.fx.colors = _sample(rect, reg.fx.cols, reg.fx.rows)
	reg.fx.set_mark("")
	reg.fx.set_fx(tool)


func clear_effect(rid: String) -> void:
	if _nodes.has(rid):
		(_nodes[rid] as PhotoRegion).fx.set_fx("")


## Bingkai penanda: "" (tidak ada), "found" (hijau).
func set_mark(rid: String, m: String) -> void:
	if _nodes.has(rid):
		(_nodes[rid] as PhotoRegion).fx.set_mark(m)


## Tampilkan foto SEBELUM (tanpa efek, false) atau SESUDAH (dengan efek, true).
func show_effects(on: bool) -> void:
	for k in _nodes:
		(_nodes[k] as PhotoRegion).fx.visible = on
