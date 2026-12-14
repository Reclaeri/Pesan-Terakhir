class_name HomeScreen
extends Control
## Layar utama smartphone: kartu sapaan, grid ikon aplikasi, badge, penanda misi, dan jam.

signal app_pressed(id: String)

var _icon_cells: Dictionary = {}
var _badge_nodes: Dictionary = {}
var _rings: Dictionary = {}
var _markers: Dictionary = {}
var _icon_buttons: Dictionary = {}
var _clock_label: Label


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	UIKit.full_rect(self)
	_build()
	SmartphoneManager.time_changed.connect(_on_time_changed)


func _exit_tree() -> void:
	if SmartphoneManager.time_changed.is_connected(_on_time_changed):
		SmartphoneManager.time_changed.disconnect(_on_time_changed)


func _on_time_changed(text: String) -> void:
	if _clock_label:
		_clock_label.text = text


func _build() -> void:
	var card := Panel.new()
	card.add_theme_stylebox_override("panel", UIKit.box(Color(1, 1, 1, 0.82), 32, Color(1, 1, 1, 0.9), 3))
	card.position = Vector2(40, 100)
	card.size = Vector2(645, 150)
	card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(card)
	var av := UIKit.avatar("raka", 104)
	av.position = Vector2(24, 23)
	card.add_child(av)
	var hi := UIKit.label("Halo, Raka!", 46, UIKit.BLUE_DARK)
	hi.position = Vector2(148, 14)
	hi.size = Vector2(480, 60)
	card.add_child(hi)
	var sub := UIKit.label("Grup: KELAS 5 CERIA", 28, UIKit.INK)
	sub.position = Vector2(148, 82)
	sub.size = Vector2(480, 50)
	sub.clip_text = true
	card.add_child(sub)
	var grid := GridContainer.new()
	grid.columns = 3
	grid.position = Vector2(35, 290)
	grid.add_theme_constant_override("h_separation", 10)
	grid.add_theme_constant_override("v_separation", 12)
	add_child(grid)
	for id in AppManager.APPS:
		var cell := _make_icon(id)
		grid.add_child(cell)
		cell.visible = AppManager.is_unlocked(id)
		_icon_cells[id] = cell
	var clock_card := Panel.new()
	clock_card.add_theme_stylebox_override("panel", UIKit.box(Color(1, 1, 1, 0.78), 36, Color(1, 1, 1, 0.9), 3))
	clock_card.position = Vector2(40, 1280)
	clock_card.size = Vector2(645, 150)
	clock_card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(clock_card)
	_clock_label = UIKit.label(SmartphoneManager.clock_text(), 76, UIKit.BLUE_DARK, HORIZONTAL_ALIGNMENT_CENTER)
	_clock_label.position = Vector2(0, 8)
	_clock_label.size = Vector2(645, 90)
	clock_card.add_child(_clock_label)
	var d := UIKit.label("Hari ini, Senin", 34, UIKit.INK, HORIZONTAL_ALIGNMENT_CENTER)
	d.position = Vector2(0, 95)
	d.size = Vector2(645, 50)
	clock_card.add_child(d)


## Aplikasi Dokumen dan Buku terbuka mengikuti perkembangan cerita.


func _make_icon(id: String) -> Control:
	var info: Dictionary = AppManager.APP_INFO[id]
	var cell := Control.new()
	cell.custom_minimum_size = Vector2(205, 235)
	var ring := Panel.new()
	ring.add_theme_stylebox_override("panel", UIKit.box(Color(0, 0, 0, 0), 44, UIKit.YELLOW, 10))
	ring.position = Vector2(8, -10)
	ring.size = Vector2(190, 190)
	ring.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ring.visible = false
	cell.add_child(ring)
	_rings[id] = ring
	var btn := TextureButton.new()
	var icon_path := String(info.get("icon_path", "res://assets/smartphone/ikon/%s.png" % String(info.get("icon", ""))))
	btn.texture_normal = UIKit.load_tex(icon_path)
	btn.ignore_texture_size = true
	btn.stretch_mode = TextureButton.STRETCH_KEEP_ASPECT_CENTERED
	btn.focus_mode = Control.FOCUS_NONE
	btn.position = Vector2(17, 0)
	btn.size = Vector2(170, 170)
	btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	btn.pressed.connect(func(): app_pressed.emit(id))
	UIKit.juice(btn)
	cell.add_child(btn)
	# Ikon cadangan jika file ikon belum ada (mis. ikon_notes): kotak berwarna dengan huruf pertama.
	if btn.texture_normal == null:
		var fb := Panel.new()
		fb.add_theme_stylebox_override("panel", UIKit.box(UIKit.YELLOW, 40, Color.WHITE, 6))
		fb.position = Vector2(17, 0)
		fb.size = Vector2(170, 170)
		fb.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		fb.gui_input.connect(func(ev: InputEvent):
			if ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT:
				app_pressed.emit(id)
		)
		var fl := UIKit.label(String(info["name"]).substr(0, 1), 90, UIKit.INK, HORIZONTAL_ALIGNMENT_CENTER)
		fl.size = Vector2(170, 170)
		fl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		fl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		fb.add_child(fl)
		cell.add_child(fb)
	_icon_buttons[id] = btn
	var l := UIKit.label(String(info["name"]), 30, UIKit.INK, HORIZONTAL_ALIGNMENT_CENTER)
	l.position = Vector2(0, 178)
	l.size = Vector2(205, 44)
	cell.add_child(l)
	var badge := Panel.new()
	badge.add_theme_stylebox_override("panel", UIKit.box(UIKit.RED, 25, Color.WHITE, 4))
	badge.position = Vector2(135, -14)
	badge.size = Vector2(56, 56)
	badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	badge.visible = false
	var bl := UIKit.label("1", 30, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER)
	bl.size = Vector2(56, 50)
	bl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	badge.add_child(bl)
	cell.add_child(badge)
	_badge_nodes[id] = {"panel": badge, "label": bl}
	# Penanda misi: titik kuning "!" di sudut kiri atas ikon aplikasi yang dibutuhkan.
	var mk := Panel.new()
	mk.add_theme_stylebox_override("panel", UIKit.box(UIKit.YELLOW, 24, Color.WHITE, 4))
	mk.position = Vector2(-4, -14)
	mk.size = Vector2(52, 52)
	mk.mouse_filter = Control.MOUSE_FILTER_IGNORE
	mk.visible = false
	var ml := UIKit.label("!", 30, UIKit.INK, HORIZONTAL_ALIGNMENT_CENTER)
	ml.size = Vector2(52, 48)
	ml.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	mk.add_child(ml)
	cell.add_child(mk)
	_markers[id] = mk
	return cell


func refresh_badges(unread: int, pending: bool) -> void:
	for id in AppManager.APPS:
		var n := _badge_nodes[id] as Dictionary
		var vis := false
		var txt := ""
		if id == "chat":
			if unread > 0:
				vis = true
				txt = str(unread)
			elif pending:
				vis = true
				txt = "!"
		n["panel"].visible = vis
		n["label"].text = txt


var _hint: TutorialHint = null


func highlight_app(id: String) -> void:
	clear_highlight()
	# Petunjuk visual v2: outline bercahaya + tangan menunjuk ikon aplikasi (tidak menghalangi klik).
	if _icon_buttons.has(id) and is_inside_tree():
		_hint = TutorialHint.show_on(self, _icon_buttons[id], {"style": "hand", "pad": 8.0})
		var vid: String = String({"chat": "vo_21", "browser": "vo_13", "docs": "vo_22", "gallery": "vo_23", "settings": "vo_15"}.get(id, ""))
		if vid != "":
			AudioManager.play_voice(vid)
	if _rings.has(id):
		var ring: Panel = _rings[id]
		ring.visible = true
		var t := ring.create_tween().set_loops()
		t.tween_property(ring, "modulate:a", 0.25, 0.5)
		t.tween_property(ring, "modulate:a", 1.0, 0.5)
		ring.set_meta("tw", t)
	if _markers.has(id):
		(_markers[id] as Control).visible = true
	if _icon_buttons.has(id):
		var b: TextureButton = _icon_buttons[id]
		var bt := b.create_tween().set_loops()
		bt.tween_property(b, "position:y", -14.0, 0.32).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
		bt.tween_property(b, "position:y", 0.0, 0.32).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
		bt.tween_interval(0.5)
		b.set_meta("bounce", bt)


func clear_highlight() -> void:
	if _hint != null and is_instance_valid(_hint):
		_hint.clear()
	_hint = null
	for id in _rings:
		var ring: Panel = _rings[id]
		if ring.has_meta("tw"):
			var t: Tween = ring.get_meta("tw")
			if t:
				t.kill()
			ring.remove_meta("tw")
		ring.visible = false
		ring.modulate.a = 1.0
	for id in _markers:
		(_markers[id] as Control).visible = false
	for id in _icon_buttons:
		var b: TextureButton = _icon_buttons[id]
		if b.has_meta("bounce"):
			var bt: Tween = b.get_meta("bounce")
			if bt:
				bt.kill()
			b.remove_meta("bounce")
		b.position.y = 0.0
