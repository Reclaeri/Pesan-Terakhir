class_name StatusBar
extends ColorRect
## Status bar: jam, baterai, dan penanda notifikasi baru. Ketuk untuk membuka panel notifikasi.

signal tapped

var _clock: Label
var _battery: Label
var _dot: Panel
var _dot_label: Label


func _ready() -> void:
	color = Color(UIKit.BLUE_DARK, 0.96)
	size = Vector2(725, 56)
	mouse_filter = Control.MOUSE_FILTER_STOP
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	_clock = UIKit.label(SmartphoneManager.clock_text(), 28, Color.WHITE)
	_clock.position = Vector2(70, 8)
	_clock.size = Vector2(200, 40)
	_clock.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_clock)
	_battery = UIKit.label("Baterai %d%%" % SmartphoneManager.battery, 24, Color.WHITE, HORIZONTAL_ALIGNMENT_RIGHT)
	_battery.position = Vector2(420, 10)
	_battery.size = Vector2(240, 40)
	_battery.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_battery)
	_dot = Panel.new()
	_dot.add_theme_stylebox_override("panel", UIKit.box(UIKit.YELLOW, 20, Color.WHITE, 3))
	_dot.position = Vector2(300, 8)
	_dot.size = Vector2(40, 40)
	_dot.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_dot.visible = false
	add_child(_dot)
	_dot_label = UIKit.label("1", 24, UIKit.INK, HORIZONTAL_ALIGNMENT_CENTER)
	_dot_label.size = Vector2(40, 36)
	_dot_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_dot_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_dot.add_child(_dot_label)
	SmartphoneManager.time_changed.connect(_on_time)
	SmartphoneManager.battery_changed.connect(_on_battery)
	NotificationManager.unseen_changed.connect(_on_unseen)
	_on_unseen(NotificationManager.unseen)


func _exit_tree() -> void:
	if SmartphoneManager.time_changed.is_connected(_on_time):
		SmartphoneManager.time_changed.disconnect(_on_time)
	if SmartphoneManager.battery_changed.is_connected(_on_battery):
		SmartphoneManager.battery_changed.disconnect(_on_battery)
	if NotificationManager.unseen_changed.is_connected(_on_unseen):
		NotificationManager.unseen_changed.disconnect(_on_unseen)


func _on_time(text: String) -> void:
	_clock.text = text


func _on_battery(percent: int) -> void:
	_battery.text = "Baterai %d%%" % percent


func _on_unseen(count: int) -> void:
	_dot.visible = count > 0
	_dot_label.text = str(mini(count, 9))


func _gui_input(ev: InputEvent) -> void:
	if ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT:
		tapped.emit()
