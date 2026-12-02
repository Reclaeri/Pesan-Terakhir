class_name Stage
extends Control
## Panggung karakter di sisi kiri layar level.

const SLOT_X := {"left": 10.0, "center": 330.0, "right": 650.0}
const CHAR_SIZE := Vector2(560, 840)

var _chars: Dictionary = {}


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	UIKit.full_rect(self)


func show_char(key: String, slot: String = "left") -> void:
	if not DialogueManager.CHARS.has(key) or int(DialogueManager.CHARS[key]["cx"]) == 0:
		return
	if _chars.has(key):
		_chars[key].queue_free()
	var tr := UIKit.tex_rect(UIKit.load_tex(DialogueManager.tex_path(key)))
	tr.size = CHAR_SIZE
	tr.position = Vector2(float(SLOT_X.get(slot, 10.0)), 230.0)
	tr.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	add_child(tr)
	_chars[key] = tr
	tr.modulate.a = 0.0
	tr.position.y += 40.0
	var t := tr.create_tween().set_parallel(true)
	t.tween_property(tr, "modulate:a", 1.0, 0.3)
	t.tween_property(tr, "position:y", 230.0, 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func hide_char(key: String) -> void:
	if _chars.has(key):
		var n: Control = _chars[key]
		_chars.erase(key)
		var t := n.create_tween()
		t.tween_property(n, "modulate:a", 0.0, 0.2)
		t.tween_callback(n.queue_free)


func clear() -> void:
	for k in _chars.keys():
		hide_char(String(k))


func focus(key: String) -> void:
	for k in _chars:
		var n: Control = _chars[k]
		var on: bool = (k == key) or key == "narator" or key == "sistem"
		var target := Color.WHITE if on else Color(0.68, 0.7, 0.8)
		var t := n.create_tween()
		t.tween_property(n, "modulate", target, 0.15)
		if k == key:
			var t2 := n.create_tween()
			t2.tween_property(n, "position:y", 218.0, 0.1)
			t2.tween_property(n, "position:y", 230.0, 0.12)
