class_name MissionTracker
extends PanelContainer
## Kartu misi di HUD level, bergaya contoh tampilan: "Tugas Utama" + "Side Mission".
## Level memanggil set_task() untuk tugas utama dan set_side() untuk misi sampingan.

signal hint_requested(app_id: String)

var steps: Array = []  # [{text, done, app, hint}]
var hints_used: int = 0
var side_text: String = ""
var _title: Label
var _done_label: Label
var _cur_label: Label
var _hint_label: Label
var _hint_btn: Button
var _side_row: HBoxContainer
var _side_label: Label
var _hint_shown: bool = false


class TargetIcon extends Control:
	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		custom_minimum_size = Vector2(54, 54)

	func _draw() -> void:
		var c: Vector2 = size / 2.0
		draw_circle(c, 25.0, Color("#E5534B"))
		draw_circle(c, 17.0, Color.WHITE)
		draw_circle(c, 10.0, Color("#E5534B"))
		draw_circle(c, 4.0, Color.WHITE)


class SideStar extends Control:
	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		custom_minimum_size = Vector2(46, 46)

	func _draw() -> void:
		var c: Vector2 = size / 2.0
		var r: float = 22.0
		var pts := PackedVector2Array()
		for i in 10:
			var rad: float = r if i % 2 == 0 else r * 0.46
			var ang: float = -PI / 2.0 + i * PI / 5.0
			pts.append(c + Vector2(cos(ang), sin(ang)) * rad)
		draw_colored_polygon(pts, Color("#FFC93C"))
		pts.append(pts[0])
		draw_polyline(pts, Color("#C98A00"), 3.0)


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_theme_stylebox_override("panel", UIKit.box(Color("#F5F3FF"), 30, Color("#8F9BF2"), 5, true))
	custom_minimum_size = Vector2(980, 0)
	visible = false
	var vb := VBoxContainer.new()
	vb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vb.add_theme_constant_override("separation", 6)
	add_child(vb)
	var head := HBoxContainer.new()
	head.mouse_filter = Control.MOUSE_FILTER_IGNORE
	head.add_theme_constant_override("separation", 14)
	vb.add_child(head)
	head.add_child(TargetIcon.new())
	_title = UIKit.label("Tugas Utama:", 30, UIKit.PURPLE_DARK)
	_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	head.add_child(_title)
	_hint_btn = UIKit.button("Petunjuk", "yellow", 24, Vector2(170, 48))
	_hint_btn.visible = false
	_hint_btn.pressed.connect(_on_hint)
	head.add_child(_hint_btn)
	_done_label = UIKit.label("", 22, Color("#6B7785"))
	# Kalimat "Selesai: ..." panjang: dibungkus maksimal 2 baris (bukan dipotong).
	_done_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_done_label.custom_minimum_size = Vector2(900, 0)
	_done_label.max_lines_visible = 2
	_done_label.visible = false
	vb.add_child(_done_label)
	_cur_label = UIKit.label("", 32, UIKit.INK, HORIZONTAL_ALIGNMENT_LEFT, true)
	_cur_label.custom_minimum_size = Vector2(900, 0)
	vb.add_child(_cur_label)
	_hint_label = UIKit.label("", 26, UIKit.BLUE_DARK, HORIZONTAL_ALIGNMENT_LEFT, true)
	_hint_label.custom_minimum_size = Vector2(900, 0)
	_hint_label.visible = false
	vb.add_child(_hint_label)
	_side_row = HBoxContainer.new()
	_side_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_side_row.add_theme_constant_override("separation", 14)
	_side_row.visible = false
	vb.add_child(_side_row)
	_side_row.add_child(SideStar.new())
	var sl := UIKit.label("Side Mission:", 26, UIKit.YELLOW_DARK)
	sl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_side_row.add_child(sl)
	_side_label = UIKit.label("", 26, UIKit.INK, HORIZONTAL_ALIGNMENT_LEFT, true)
	_side_label.custom_minimum_size = Vector2(560, 0)
	_side_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_side_row.add_child(_side_label)


## Misi sampingan opsional yang sedang tersedia. text kosong = sembunyikan.
func set_side(text: String) -> void:
	side_text = text
	if _side_row == null:
		return
	_side_label.text = text
	_side_row.visible = text != ""
	call_deferred("reset_size")


## Langkah baru. text kosong = semua langkah selesai (panel disembunyikan).
func set_step(text: String, app_id: String = "", hint: String = "") -> void:
	if text == "":
		if not steps.is_empty():
			steps[steps.size() - 1]["done"] = true
		visible = false
		return
	if not steps.is_empty():
		var last: Dictionary = steps[steps.size() - 1]
		if String(last["text"]) == text and not bool(last["done"]):
			last["app"] = app_id
			last["hint"] = hint
			_render(false)
			return
		last["done"] = true
	steps.append({"text": text, "done": false, "app": app_id, "hint": hint})
	_hint_shown = false
	_render(true)


func current_app() -> String:
	if steps.is_empty():
		return ""
	return String(steps[steps.size() - 1].get("app", ""))


func _hint_text(step: Dictionary) -> String:
	var h: String = String(step.get("hint", ""))
	if h != "":
		var levels := h.split("|")
		var idx := clampi(hints_used - 1, 0, levels.size() - 1)
		if levels.size() > 1:
			return String(levels[idx])
		if hints_used <= 1:
			return "Petunjuk umum: " + h
		if hints_used == 2:
			return "Petunjuk lebih spesifik: " + h
		return "Contoh tindakan: buka aplikasi yang ditandai, baca informasinya, lalu ikuti tombol tugas."
	var a: String = String(step.get("app", ""))
	if a != "" and AppManager.APP_INFO.has(a):
		var app_name := String(AppManager.APP_INFO[a]["name"])
		if hints_used <= 1:
			return "Cari ikon aplikasi yang berkedip di layar utama smartphone."
		if hints_used == 2:
			return "Petunjuk lebih spesifik: buka aplikasi %s." % app_name
		return "Contoh tindakan: buka %s, baca isinya, lalu ikuti tombol yang diminta." % app_name
	return ""


func _render(pop: bool) -> void:
	var cur: Dictionary = steps[steps.size() - 1]
	_title.text = "Tugas Utama:"
	if steps.size() > 1:
		_done_label.text = "Selesai: " + String(steps[steps.size() - 2]["text"])
		_done_label.visible = true
	else:
		_done_label.visible = false
	_cur_label.text = String(cur["text"])
	var h: String = _hint_text(cur)
	_hint_btn.visible = h != ""
	_hint_label.text = "Petunjuk: " + h
	_hint_label.visible = _hint_shown and h != ""
	visible = true
	call_deferred("reset_size")
	if pop:
		UIKit.pop_in(self, 0.22)


func _on_hint() -> void:
	if steps.is_empty():
		return
	if not _hint_shown:
		hints_used += 1
	_hint_shown = true
	_hint_label.text = "Petunjuk: " + _hint_text(steps[steps.size() - 1])
	_hint_label.visible = true
	call_deferred("reset_size")
	hint_requested.emit(current_app())
