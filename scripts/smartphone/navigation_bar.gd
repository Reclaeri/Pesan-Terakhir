class_name NavigationBar
extends Control
## Bilah navigasi bawah: tombol riwayat aplikasi dan tombol Home.

signal home_pressed
signal app_selected(id: String)

var _popup: Panel


func _ready() -> void:
	position = Vector2(0, 1440)
	size = Vector2(725, 51)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	var home := Button.new()
	home.flat = true
	home.focus_mode = Control.FOCUS_NONE
	home.position = Vector2(205, 0)
	home.size = Vector2(315, 51)
	home.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	home.pressed.connect(func():
		_close_popup()
		home_pressed.emit()
	)
	add_child(home)
	var pill := Panel.new()
	pill.add_theme_stylebox_override("panel", UIKit.box(Color(UIKit.INK, 0.55), 8))
	pill.position = Vector2(65, 20)
	pill.size = Vector2(185, 12)
	pill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	home.add_child(pill)
	var rec := Button.new()
	rec.flat = true
	rec.focus_mode = Control.FOCUS_NONE
	rec.position = Vector2(40, 0)
	rec.size = Vector2(130, 51)
	rec.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	rec.pressed.connect(_toggle_popup)
	add_child(rec)
	for i in 2:
		var sq := Panel.new()
		sq.add_theme_stylebox_override("panel", UIKit.box(Color(0, 0, 0, 0), 4, Color(UIKit.INK, 0.65), 4))
		sq.position = Vector2(45 + i * 10, 12 - i * 6 + 6)
		sq.size = Vector2(26, 26)
		sq.mouse_filter = Control.MOUSE_FILTER_IGNORE
		rec.add_child(sq)


func _toggle_popup() -> void:
	if _popup != null:
		_close_popup()
		return
	AudioManager.play_sfx("click")
	_popup = Panel.new()
	_popup.add_theme_stylebox_override("panel", UIKit.box(Color(1, 1, 1, 0.97), 28, UIKit.BLUE, 4, true))
	_popup.position = Vector2(25, -20 - 110 - 100 * maxi(1, SmartphoneManager.recent_apps.size()))
	_popup.size = Vector2(675, 90 + 100 * maxi(1, SmartphoneManager.recent_apps.size()))
	add_child(_popup)
	var title := UIKit.label("Aplikasi terakhir", 30, UIKit.BLUE_DARK, HORIZONTAL_ALIGNMENT_CENTER)
	title.position = Vector2(0, 14)
	title.size = Vector2(675, 50)
	title.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_popup.add_child(title)
	if SmartphoneManager.recent_apps.is_empty():
		var none := UIKit.label("Belum ada aplikasi yang dibuka.", 26, UIKit.INK, HORIZONTAL_ALIGNMENT_CENTER)
		none.position = Vector2(0, 80)
		none.size = Vector2(675, 40)
		_popup.add_child(none)
		return
	var y := 74
	for id in SmartphoneManager.recent_apps:
		var app_id := String(id)
		var b := UIKit.button(AppManager.app_name(app_id), "white", 30, Vector2(615, 84))
		b.position = Vector2(30, y)
		b.size = Vector2(615, 84)
		b.pressed.connect(func():
			_close_popup()
			app_selected.emit(app_id)
		)
		_popup.add_child(b)
		y += 100


func _close_popup() -> void:
	if _popup != null:
		_popup.queue_free()
		_popup = null
