class_name DialogueBox
extends Control
## Kotak dialog di kiri-bawah layar. Klik / Spasi / Enter untuk lanjut.

signal line_started(who: String)
signal finished
signal _advance

var _panel: Panel
var _name_label: Label
var _text: Label
var _hint: Label
var _avatar_holder: Control
var _typing: bool = false
var _tween: Tween
var _open: bool = false


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_panel = Panel.new()
	_panel.add_theme_stylebox_override("panel", UIKit.box(Color(1, 1, 1, 0.96), 30, UIKit.BLUE, 5, true))
	_panel.position = Vector2(40, 790)
	_panel.size = Vector2(1180, 250)
	_panel.gui_input.connect(_on_panel_input)
	_panel.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	add_child(_panel)
	_avatar_holder = Control.new()
	_avatar_holder.position = Vector2(28, 28)
	_avatar_holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_panel.add_child(_avatar_holder)
	var tag := Panel.new()
	tag.add_theme_stylebox_override("panel", UIKit.box(UIKit.YELLOW, 18, UIKit.YELLOW_DARK, 3))
	tag.position = Vector2(150, -26)
	tag.size = Vector2(260, 56)
	tag.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_panel.add_child(tag)
	_name_label = UIKit.label("", 32, UIKit.INK, HORIZONTAL_ALIGNMENT_CENTER)
	_name_label.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_name_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	tag.add_child(_name_label)
	_text = UIKit.label("", 36, UIKit.INK, HORIZONTAL_ALIGNMENT_LEFT, true)
	_text.position = Vector2(150, 44)
	_text.size = Vector2(1000, 160)
	_panel.add_child(_text)
	_hint = UIKit.label("Klik untuk lanjut", 24, UIKit.BLUE_DARK, HORIZONTAL_ALIGNMENT_RIGHT)
	_hint.position = Vector2(880, 205)
	_hint.size = Vector2(270, 34)
	_panel.add_child(_hint)
	_panel.visible = false


func _on_panel_input(ev: InputEvent) -> void:
	if ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT:
		_click()


func _input(ev: InputEvent) -> void:
	if not _open:
		return
	if ev is InputEventKey and ev.pressed and not ev.echo and (ev.keycode == KEY_SPACE or ev.keycode == KEY_ENTER or ev.keycode == KEY_KP_ENTER):
		get_viewport().set_input_as_handled()
		_click()


func _click() -> void:
	if _typing:
		if _tween:
			_tween.kill()
		_text.visible_ratio = 1.0
		_typing = false
		_hint.visible = true
	else:
		_advance.emit()


## Kalimat dialog yang panjang dipecah per kalimat menjadi beberapa kotak pendek (maks. sekitar MAX_LINE_CHARS huruf),
## supaya anak tidak harus membaca satu blok teks yang panjang.
const MAX_LINE_CHARS := 110


static func split_text(text: String) -> Array:
	if text.length() <= MAX_LINE_CHARS:
		return [text]
	var sentences: Array = []
	var cur := ""
	var n: int = text.length()
	for i in n:
		var ch: String = text.substr(i, 1)
		cur += ch
		if (ch == "." or ch == "!" or ch == "?") and i + 2 < n and text.substr(i + 1, 1) == " ":
			var nxt: String = text.substr(i + 2, 1)
			if nxt != nxt.to_lower():
				sentences.append(cur.strip_edges())
				cur = ""
	if cur.strip_edges() != "":
		sentences.append(cur.strip_edges())
	var out: Array = []
	var buf := ""
	for s in sentences:
		if buf == "":
			buf = String(s)
		elif (buf + " " + String(s)).length() <= MAX_LINE_CHARS:
			buf += " " + String(s)
		else:
			out.append(buf)
			buf = String(s)
	if buf != "":
		out.append(buf)
	return out if not out.is_empty() else [text]


func play(lines: Array) -> void:
	_open = true
	_panel.visible = true
	UIKit.pop_in(_panel, 0.22)
	for item in lines:
		var who: String = "narator"
		var text: String = ""
		if item is Array:
			who = String(item[0])
			text = String(item[1])
		elif item is Dictionary:
			who = String(item.get("who", "narator"))
			text = String(item.get("text", ""))
		else:
			text = String(item)
		for chunk in split_text(text):
			_show_line(who, String(chunk))
			await _advance
	_open = false
	_panel.visible = false
	finished.emit()


func _show_line(who: String, text: String) -> void:
	line_started.emit(who)
	UIKit.clear_children(_avatar_holder)
	var nm: String = DialogueManager.name_of(who)
	_name_label.get_parent().visible = nm != ""
	_name_label.text = nm
	_name_label.add_theme_color_override("font_color", DialogueManager.color_of(who))
	var has_av: bool = DialogueManager.avatar_texture(who) != null
	if has_av:
		_avatar_holder.add_child(UIKit.avatar(who, 110))
	_text.position.x = 160 if has_av else 40
	_text.size.x = 990 if has_av else 1110
	_text.text = text
	_text.visible_ratio = 0.0
	_hint.visible = false
	_typing = true
	if _tween:
		_tween.kill()
	_tween = create_tween()
	_tween.tween_property(_text, "visible_ratio", 1.0, maxf(0.2, text.length() / 70.0))
	_tween.finished.connect(func():
		_typing = false
		_hint.visible = true
	)
