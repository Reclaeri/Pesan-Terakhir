class_name DocDropZone
extends PanelContainer
## Area tujuan seret di Dokumen: kotak Anggota Kelompok (kunci "contact") atau kartu anggota (kunci "task").
## on_drop dipanggil dengan seluruh data seret. on_tap dipanggil saat area diketuk (cara cadangan tanpa seret).

var accept_key: String = ""
var enabled: bool = true
var on_drop: Callable
var on_tap: Callable
var _hover: bool = false
var _base: StyleBox = null
var _hover_style: StyleBox = null


func set_styles(base: StyleBox, hover: StyleBox) -> void:
	_base = base
	_hover_style = hover
	add_theme_stylebox_override("panel", base)


func _can_drop_data(_at_position: Vector2, d: Variant) -> bool:
	var ok: bool = enabled and typeof(d) == TYPE_DICTIONARY and d.has(accept_key)
	if ok != _hover and _hover_style != null:
		_hover = ok
		add_theme_stylebox_override("panel", _hover_style if ok else _base)
	return ok


func _drop_data(_at_position: Vector2, d: Variant) -> void:
	_set_idle()
	if on_drop.is_valid():
		on_drop.call(d)


func _notification(what: int) -> void:
	if what == NOTIFICATION_DRAG_END or what == NOTIFICATION_MOUSE_EXIT:
		_set_idle()


func _set_idle() -> void:
	if _hover and _base != null:
		_hover = false
		add_theme_stylebox_override("panel", _base)


func _gui_input(ev: InputEvent) -> void:
	if not enabled:
		return
	if ev is InputEventMouseButton and not ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT:
		if on_tap.is_valid():
			on_tap.call()
