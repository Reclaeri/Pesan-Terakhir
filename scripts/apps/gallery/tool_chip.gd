class_name ToolChip
extends Button
## Alat penyamar (Blur, Pixelate, Sensor, Hapus info) yang bisa diseret ke bagian foto (Level 3).
## Mengembalikan {"tool": id} sebagai data seret; PhotoCanvas menerimanya lewat _can_drop_data/_drop_data.

var tool_id: String = ""


func _get_drag_data(_at_position: Vector2) -> Variant:
	var pv := Button.new()
	pv.text = text
	pv.custom_minimum_size = Vector2(150, 56)
	pv.add_theme_font_size_override("font_size", 24)
	UIKit.style_button(pv, "yellow")
	pv.modulate.a = 0.9
	set_drag_preview(pv)
	return {"tool": tool_id}
