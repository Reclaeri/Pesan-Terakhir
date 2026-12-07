class_name DragRow
extends Panel
## Baris kartu yang bisa diseret ke posisi baris lain (urutan timeline di Digital Crime Scene).

var index: int = 0
var enabled: bool = true
var preview_text: String = ""
## Dipanggil dengan (dari_index, ke_index) saat kartu dijatuhkan di atas baris ini.
var on_drop: Callable


func _get_drag_data(_at_position: Vector2) -> Variant:
	if not enabled:
		return null
	var pv := Panel.new()
	pv.size = Vector2(560, 64)
	pv.add_theme_stylebox_override("panel", UIKit.box(Color("#FFF3C4"), 18, UIKit.YELLOW_DARK, 3))
	var lb := UIKit.label(preview_text, 24, UIKit.INK, HORIZONTAL_ALIGNMENT_LEFT, true)
	lb.position = Vector2(14, 6)
	lb.size = Vector2(532, 52)
	pv.add_child(lb)
	set_drag_preview(pv)
	return {"row": index}


func _can_drop_data(_at_position: Vector2, data: Variant) -> bool:
	return enabled and typeof(data) == TYPE_DICTIONARY and data.has("row")


func _drop_data(_at_position: Vector2, data: Variant) -> void:
	if on_drop.is_valid():
		on_drop.call(int(data["row"]), index)
