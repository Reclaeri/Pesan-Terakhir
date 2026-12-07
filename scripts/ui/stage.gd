class_name Stage
extends Control
## Panggung karakter di sisi kiri layar level.

const SLOT_X := {"left": 10.0, "center": 330.0, "right": 650.0}
const CHAR_SIZE := Vector2(560, 840)

var _chars: Dictionary = {}
## Warna suasana hati per karakter (dikalikan saat fokus berubah) dan gelembung emosi di atas kepala.
var _tint: Dictionary = {}
var _bubbles: Dictionary = {}

## Efek ekspresi tanpa gambar baru: warna, gelembung emosi, dan getaran/turun sedikit.
const MOODS := {
	"sedih": {"text": "Sedih", "tint": Color(0.76, 0.82, 1.0), "col": Color("#4B7BE5"), "shake": false, "sag": 14.0},
	"malu": {"text": "Malu", "tint": Color(1.0, 0.84, 0.9), "col": Color("#E0619A"), "shake": false, "sag": 8.0},
	"kesal": {"text": "Kesal", "tint": Color(1.0, 0.8, 0.78), "col": Color("#E5534B"), "shake": true, "sag": 0.0},
	"bingung": {"text": "Bingung", "tint": Color(1.0, 1.0, 0.82), "col": Color("#E0A800"), "shake": false, "sag": 0.0},
	"senang": {"text": "Senang", "tint": Color.WHITE, "col": Color("#3DBE7A"), "shake": false, "sag": 0.0},
	"tertawa": {"text": "Tertawa", "tint": Color.WHITE, "col": Color("#F5A623"), "shake": true, "sag": 0.0},
	"marah": {"text": "Marah", "tint": Color(1.0, 0.7, 0.66), "col": Color("#D63A32"), "shake": true, "sag": 0.0},
	"tenang": {"text": "Tenang", "tint": Color(0.92, 1.0, 0.95), "col": Color("#3DBE7A"), "shake": false, "sag": 0.0},
}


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


## Ubah suasana hati karakter: "sedih", "malu", "kesal", "bingung", "senang", "tertawa", "marah", "tenang", atau "normal" (hapus).
func set_mood(key: String, mood: String) -> void:
	if not _chars.has(key):
		return
	var n: Control = _chars[key]
	_clear_bubble(key)
	if not MOODS.has(mood):
		_tint[key] = Color.WHITE
		var t0 := n.create_tween()
		t0.tween_property(n, "modulate", Color.WHITE, 0.25)
		t0.parallel().tween_property(n, "position:y", 230.0, 0.25)
		return
	var m: Dictionary = MOODS[mood]
	_tint[key] = m["tint"]
	var t := n.create_tween()
	t.tween_property(n, "modulate", m["tint"], 0.25)
	t.parallel().tween_property(n, "position:y", 230.0 + float(m["sag"]), 0.25)
	if bool(m["shake"]):
		UIKit.shake(n)
	var col: Color = m["col"]
	var b := Panel.new()
	b.add_theme_stylebox_override("panel", UIKit.box(Color.WHITE, 26, col, 4, true))
	b.size = Vector2(190, 58)
	b.position = Vector2(n.position.x + 190.0, 205.0)
	b.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.pivot_offset = b.size / 2.0
	add_child(b)
	var l := UIKit.label(String(m["text"]), 30, col.darkened(0.3), HORIZONTAL_ALIGNMENT_CENTER)
	l.size = Vector2(190, 58)
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	b.add_child(l)
	_bubbles[key] = b
	b.scale = Vector2(0.2, 0.2)
	b.create_tween().tween_property(b, "scale", Vector2.ONE, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func _clear_bubble(key: String) -> void:
	if _bubbles.has(key):
		if is_instance_valid(_bubbles[key]):
			_bubbles[key].queue_free()
		_bubbles.erase(key)


func hide_char(key: String) -> void:
	_clear_bubble(key)
	_tint.erase(key)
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
		var target: Color = (Color.WHITE if on else Color(0.68, 0.7, 0.8)) * Color(_tint.get(k, Color.WHITE))
		var t := n.create_tween()
		t.tween_property(n, "modulate", target, 0.15)
		if k == key:
			var t2 := n.create_tween()
			t2.tween_property(n, "position:y", 218.0, 0.1)
			t2.tween_property(n, "position:y", 230.0, 0.12)
