class_name DocDragCard
extends PanelContainer
## Kartu yang bisa diseret di Dokumen (kontak untuk diundang, atau kartu tugas) dan diketuk sebagai cadangan.
## data = isi seret, mis. {"contact": "bima"} atau {"task": "t1", "from": ""}.

var data: Dictionary = {}
var preview_text: String = ""
var enabled: bool = true
## Dipanggil saat kartu diketuk dan dilepas tanpa diseret (dipicu saat lepas klik agar tidak membatalkan seretan).
var on_tap: Callable


func _get_drag_data(_at_position: Vector2) -> Variant:
	if not enabled:
		return null
	var pv := PanelContainer.new()
	pv.add_theme_stylebox_override("panel", UIKit.box(Color("#FFF3C4"), 18, UIKit.YELLOW_DARK, 3))
	var lb := UIKit.label(preview_text, 26, UIKit.INK)
	pv.add_child(lb)
	pv.modulate.a = 0.92
	set_drag_preview(pv)
	modulate.a = 0.5
	return data


func _notification(what: int) -> void:
	if what == NOTIFICATION_DRAG_END:
		modulate.a = 1.0


func _gui_input(ev: InputEvent) -> void:
	if not enabled:
		return
	if ev is InputEventMouseButton and not ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT:
		if on_tap.is_valid():
			on_tap.call()
