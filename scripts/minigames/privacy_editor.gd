class_name PrivacyEditor
extends MiniGameBase
## PRIVACY EDITOR (Level 3 + misi sampingan): tandai dan samarkan informasi pribadi di foto
## dengan alat Blur, Pixelate, Sensor, atau Hapus info. Data: res://data/minigames/privacy_editor_*.json

const PHOTO_W := 1100.0
const PHOTO_H := 619.0

var cfg: Dictionary = {}
var _tool: String = ""
var _regions: Dictionary = {}
var _nodes: Dictionary = {}
var _protected: Dictionary = {}
var _tool_btns: Dictionary = {}
var _total: int = 0
var _mistakes: int = 0
var _bg_img: Image = null
var _count_label: Label
var _done: bool = false


## Penutup efek di atas elemen foto.
class FxCover extends Control:
	var mode: String = ""
	var colors: Array = []
	var cols: int = 1
	var rows: int = 1
	var outline: bool = false

	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		clip_contents = true
		resized.connect(queue_redraw)

	func set_mode(m: String) -> void:
		mode = m
		queue_redraw()

	func _draw() -> void:
		var w: float = size.x
		var h: float = size.y
		if mode == "":
			if outline:
				var step: float = 16.0
				var x: float = 0.0
				while x < w:
					draw_line(Vector2(x, 2), Vector2(minf(x + step * 0.6, w), 2), Color("#FFC93C"), 4.0)
					draw_line(Vector2(x, h - 2), Vector2(minf(x + step * 0.6, w), h - 2), Color("#FFC93C"), 4.0)
					x += step
				var y: float = 0.0
				while y < h:
					draw_line(Vector2(2, y), Vector2(2, minf(y + step * 0.6, h)), Color("#FFC93C"), 4.0)
					draw_line(Vector2(w - 2, y), Vector2(w - 2, minf(y + step * 0.6, h)), Color("#FFC93C"), 4.0)
					y += step
			return
		var cw: float = w / float(cols)
		var ch: float = h / float(rows)
		match mode:
			"pixel":
				for r in rows:
					for c in cols:
						var col: Color = colors[r * cols + c]
						draw_rect(Rect2(c * cw, r * ch, cw + 1.0, ch + 1.0), col)
			"blur":
				draw_rect(Rect2(0, 0, w, h), Color(1, 1, 1, 0.55))
				for r in rows:
					for c in cols:
						var col2: Color = colors[r * cols + c]
						draw_circle(Vector2((c + 0.5) * cw, (r + 0.5) * ch), maxf(cw, ch) * 0.95, Color(col2.r, col2.g, col2.b, 0.5))
				draw_rect(Rect2(0, 0, w, h), Color(1, 1, 1, 0.2))
			"sensor":
				draw_rect(Rect2(0, 0, w, h), Color(0.08, 0.08, 0.14, 0.97))
				var i: float = -h
				while i < w:
					draw_line(Vector2(i, h), Vector2(i + h, 0), Color(1, 1, 1, 0.12), 4.0)
					i += 22.0
			"hapus":
				draw_rect(Rect2(0, 0, w, h), Color("#E7E4FF"))
				draw_string(ThemeDB.fallback_font, Vector2(12, h * 0.68), "Info dihapus", HORIZONTAL_ALIGNMENT_LEFT, w - 16.0, 24, Color("#5646C9"))


## Area foto yang bisa diketuk.
class Region extends Control:
	var rid: String = ""
	var editor: PrivacyEditor = null
	var cover: FxCover = null

	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_STOP
		mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND

	func _gui_input(ev: InputEvent) -> void:
		if ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT:
			if editor != null:
				editor.region_clicked(rid)

	func _notification(what: int) -> void:
		if what == NOTIFICATION_MOUSE_ENTER and cover != null and cover.mode == "":
			cover.outline = true
			cover.queue_redraw()
		elif what == NOTIFICATION_MOUSE_EXIT and cover != null:
			cover.outline = false
			cover.queue_redraw()


func build() -> void:
	var extra: Dictionary = get_meta("extra", {})
	cfg = UIKit.read_json(String(extra.get("data", "res://data/minigames/privacy_editor_l3.json")))
	set_header(String(cfg.get("title", "Privacy Editor")), String(cfg.get("instruction", "")))
	var photo_tex: Texture2D = UIKit.load_tex(String(cfg.get("photo", "")))
	if photo_tex != null:
		_bg_img = photo_tex.get_image()
		if _bg_img != null and _bg_img.is_compressed():
			_bg_img.decompress()
	var frame := Panel.new()
	frame.add_theme_stylebox_override("panel", UIKit.box(Color.WHITE, 22, Color("#6E78E8"), 6, true))
	frame.position = Vector2(0, 0)
	frame.size = Vector2(PHOTO_W + 12.0, PHOTO_H + 12.0)
	content.add_child(frame)
	var box := Control.new()
	box.position = Vector2(6, 6)
	box.size = Vector2(PHOTO_W, PHOTO_H)
	box.clip_contents = true
	frame.add_child(box)
	var bg := UIKit.tex_rect(photo_tex, TextureRect.STRETCH_KEEP_ASPECT_COVERED)
	bg.size = Vector2(PHOTO_W, PHOTO_H)
	box.add_child(bg)
	_total = 0
	for r in cfg.get("regions", []):
		var rid: String = String(r["id"])
		_regions[rid] = r
		if bool(r.get("sensitive", false)):
			_total += 1
		box.add_child(_make_region(r))
	# panel alat di kanan
	var side := Panel.new()
	side.add_theme_stylebox_override("panel", UIKit.box(Color("#F3F1FF"), 28, Color("#8F9BF2"), 5, true))
	side.position = Vector2(1150, 0)
	side.size = Vector2(510, 680)
	content.add_child(side)
	var tt := UIKit.label("Alat penyamar", 32, UIKit.PURPLE_DARK)
	tt.position = Vector2(26, 16)
	tt.size = Vector2(450, 44)
	side.add_child(tt)
	var grid := GridContainer.new()
	grid.columns = 2
	grid.position = Vector2(26, 74)
	grid.size = Vector2(458, 200)
	grid.add_theme_constant_override("h_separation", 14)
	grid.add_theme_constant_override("v_separation", 14)
	side.add_child(grid)
	for t in cfg.get("tools", []):
		var tid: String = String(t["id"])
		var b := UIKit.button(String(t["name"]), "soft", 28, Vector2(220, 84))
		b.pressed.connect(func(): _select_tool(tid))
		grid.add_child(b)
		_tool_btns[tid] = b
	_count_label = UIKit.label("", 28, UIKit.INK, HORIZONTAL_ALIGNMENT_LEFT, true)
	_count_label.position = Vector2(26, 300)
	_count_label.size = Vector2(458, 80)
	side.add_child(_count_label)
	var tip := UIKit.label("Cari semua informasi yang bisa menunjukkan siapa, di mana, atau tempat tinggal teman kita.", 24, Color("#55657A"), HORIZONTAL_ALIGNMENT_LEFT, true)
	tip.position = Vector2(26, 390)
	tip.size = Vector2(458, 120)
	side.add_child(tip)
	var reset := UIKit.button("Reset", "white", 28, Vector2(200, 84))
	reset.position = Vector2(26, 560)
	reset.size = Vector2(200, 84)
	reset.pressed.connect(_reset)
	side.add_child(reset)
	var save := UIKit.button("Simpan", "yellow", 32, Vector2(240, 84))
	save.position = Vector2(246, 560)
	save.size = Vector2(240, 84)
	save.pressed.connect(_save)
	side.add_child(save)
	_refresh_count()
	show_feedback("Pilih alat di kanan, lalu ketuk bagian foto yang perlu disamarkan.", true, false)


func _make_region(r: Dictionary) -> Control:
	var rect: Array = r["rect"]
	var reg := Region.new()
	reg.rid = String(r["id"])
	reg.editor = self
	reg.position = Vector2(float(rect[0]) * PHOTO_W, float(rect[1]) * PHOTO_H)
	reg.size = Vector2(float(rect[2]) * PHOTO_W, float(rect[3]) * PHOTO_H)
	var kind: String = String(r.get("kind", "none"))
	if kind == "face":
		var av := UIKit.avatar(String(r.get("who", "bima")), int(minf(reg.size.x, reg.size.y)))
		av.position = Vector2.ZERO
		reg.add_child(av)
	elif kind == "sign" or kind == "tag":
		var pl := Panel.new()
		var fill: Color = Color("#FFF3C4") if kind == "sign" else Color(0.1, 0.1, 0.2, 0.7)
		pl.add_theme_stylebox_override("panel", UIKit.box(fill, 8, Color("#8A5A00") if kind == "sign" else Color(1, 1, 1, 0.5), 3))
		pl.size = reg.size
		pl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		reg.add_child(pl)
		var lb := UIKit.label(String(r.get("text", "")), int(reg.size.y * 0.55), Color("#3A2600") if kind == "sign" else Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER)
		lb.size = reg.size
		lb.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		lb.clip_text = true
		pl.add_child(lb)
	var cover := FxCover.new()
	cover.size = reg.size
	reg.add_child(cover)
	reg.cover = cover
	_nodes[reg.rid] = reg
	return reg


func _select_tool(id: String) -> void:
	_tool = id
	for k in _tool_btns:
		UIKit.style_button(_tool_btns[k], "yellow" if k == id else "soft")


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


func region_clicked(rid: String) -> void:
	if _done:
		return
	if _tool == "":
		show_feedback("Pilih alat dulu: Blur, Pixelate, Sensor, atau Hapus info.", false)
		return
	var r: Dictionary = _regions[rid]
	if not bool(r.get("sensitive", false)):
		_mistakes += 1
		show_feedback(String(r.get("not_needed", "Bagian ini tidak perlu disamarkan.")), false)
		return
	var reg: Region = _nodes[rid]
	var rect: Array = r["rect"]
	var cols: int = maxi(3, int(reg.size.x / 18.0)) if _tool == "pixel" else 5
	var rows: int = maxi(2, int(reg.size.y / 18.0)) if _tool == "pixel" else 3
	reg.cover.cols = cols
	reg.cover.rows = rows
	reg.cover.colors = _sample(rect, cols, rows)
	reg.cover.outline = false
	reg.cover.set_mode(_tool)
	var ok_tools: Array = r.get("ok", [])
	if ok_tools.has(_tool):
		_protected[rid] = true
		show_feedback(String(r.get("good", "Informasi pribadi tersamarkan.")), true)
		DigitalFootprintManager.record(LevelManager.current_level, "Menyamarkan foto", "Menyamarkan %s sebelum foto dibagikan." % String(r.get("label", "bagian foto")), 0)
	else:
		_protected.erase(rid)
		_mistakes += 1
		show_feedback(String(r.get("weak", "Cara ini belum cukup aman.")), false)
	_refresh_count()


func _refresh_count() -> void:
	_count_label.text = "Informasi pribadi terlindungi: %d dari %d" % [_protected.size(), _total]


func _reset() -> void:
	_protected = {}
	for k in _nodes:
		(_nodes[k] as Region).cover.set_mode("")
	_refresh_count()
	show_feedback("Semua efek dihapus. Coba lagi dengan alat yang lebih tepat.", true, false)


func _save() -> void:
	if _done:
		return
	if _protected.size() < _total:
		_mistakes += 1
		show_feedback("Masih ada informasi pribadi yang terlihat. Cari lagi: siapa, di mana, dan alamat.", false)
		return
	_done = true
	show_feedback("Foto sudah aman untuk dibagikan. Selalu minta izin sebelum mengunggah foto orang lain!", true)
	await wait_continue("Selesai")
	complete({"score": clampi(100 - 10 * _mistakes, 40, 100), "mistakes": _mistakes, "protected": _protected.size()})
