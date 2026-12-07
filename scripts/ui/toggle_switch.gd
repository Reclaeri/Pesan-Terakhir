class_name ToggleSwitch
extends Control
## Sakelar geser (toggle) dengan animasi: ketuk untuk menggeser, warna berubah hijau saat aktif.
## Sinyal toggled dikirim saat pemain mengubahnya. set_on() mengubah tanpa mengirim sinyal.

signal toggled(on: bool)

var on: bool = false
var _t: float = 0.0


func _init() -> void:
	custom_minimum_size = Vector2(120, 64)
	mouse_filter = Control.MOUSE_FILTER_STOP
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND


func _gui_input(ev: InputEvent) -> void:
	if ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT:
		set_on(not on, true)
		toggled.emit(on)


func set_on(v: bool, animate: bool = false) -> void:
	on = v
	var target: float = 1.0 if v else 0.0
	if animate and is_inside_tree():
		create_tween().tween_method(_set_t, _t, target, 0.18)
	else:
		_set_t(target)


func _set_t(v: float) -> void:
	_t = v
	queue_redraw()


func _draw() -> void:
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color("#B8C2CC").lerp(Color("#3DBE7A"), _t)
	sb.set_corner_radius_all(int(size.y / 2.0))
	draw_style_box(sb, Rect2(Vector2.ZERO, size))
	var r: float = size.y / 2.0 - 6.0
	var x: float = lerpf(size.y / 2.0, size.x - size.y / 2.0, _t)
	draw_circle(Vector2(x, size.y / 2.0), r, Color.WHITE)
