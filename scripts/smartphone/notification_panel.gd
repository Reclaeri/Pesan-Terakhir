class_name NotificationPanel
extends Control
## Panel notifikasi (dibuka dengan mengetuk status bar): daftar notifikasi terbaru, ketuk untuk membuka aplikasinya.

signal closed


func _ready() -> void:
	UIKit.full_rect(self)
	mouse_filter = Control.MOUSE_FILTER_STOP
	var dim := ColorRect.new()
	dim.color = Color(0, 0, 0, 0.35)
	UIKit.full_rect(dim)
	dim.gui_input.connect(func(ev: InputEvent):
		if ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT:
			close()
	)
	add_child(dim)
	var panel := Panel.new()
	panel.add_theme_stylebox_override("panel", UIKit.box(Color(1, 1, 1, 0.98), 30, UIKit.BLUE, 4, true))
	panel.position = Vector2(20, 70)
	panel.size = Vector2(685, 820)
	add_child(panel)
	var title := UIKit.label("Notifikasi", 36, UIKit.BLUE_DARK, HORIZONTAL_ALIGNMENT_CENTER)
	title.position = Vector2(0, 14)
	title.size = Vector2(685, 56)
	panel.add_child(title)
	var sc := ScrollContainer.new()
	sc.position = Vector2(24, 84)
	sc.size = Vector2(637, 640)
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	panel.add_child(sc)
	var v := VBoxContainer.new()
	v.custom_minimum_size = Vector2(620, 0)
	v.add_theme_constant_override("separation", 12)
	sc.add_child(v)
	if NotificationManager.history.is_empty():
		var none := UIKit.label("Belum ada notifikasi.", 28, UIKit.INK, HORIZONTAL_ALIGNMENT_CENTER)
		none.custom_minimum_size = Vector2(620, 80)
		v.add_child(none)
	for n in NotificationManager.history:
		v.add_child(_card(n))
	var close_btn := UIKit.button("Tutup", "soft", 30, Vector2(300, 70))
	close_btn.position = Vector2(192, 738)
	close_btn.size = Vector2(300, 70)
	close_btn.pressed.connect(close)
	panel.add_child(close_btn)
	NotificationManager.mark_seen()


func _card(n: Dictionary) -> Control:
	var b := Button.new()
	b.custom_minimum_size = Vector2(620, 100)
	b.focus_mode = Control.FOCUS_NONE
	b.add_theme_stylebox_override("normal", UIKit.box(Color("#EEF2FF"), 20, UIKit.BLUE_LIGHT, 2))
	b.add_theme_stylebox_override("hover", UIKit.box(Color("#E0E7FF"), 20, UIKit.BLUE, 3))
	b.add_theme_stylebox_override("pressed", UIKit.box(Color("#D0DAFF"), 20, UIKit.BLUE, 3))
	b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	var tl := UIKit.label(String(n.get("title", "")), 28, UIKit.BLUE_DARK)
	tl.position = Vector2(20, 8)
	tl.size = Vector2(580, 40)
	tl.clip_text = true
	tl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(tl)
	var bl := UIKit.label(String(n.get("body", "")), 24, UIKit.INK)
	bl.position = Vector2(20, 52)
	bl.size = Vector2(580, 38)
	bl.clip_text = true
	bl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(bl)
	var app_id := String(n.get("app", "chat"))
	var thread := String(n.get("thread", ""))
	b.pressed.connect(func():
		close()
		var args := {}
		if thread != "":
			args["thread"] = thread
		SmartphoneManager.open(app_id, args)
	)
	return b


func close() -> void:
	closed.emit()
	queue_free()
