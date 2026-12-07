class_name WebInput
extends RefCounted
## Perbaikan ketik di HP (web). Jalur keyboard bawaan Godot web menjatuhkan spasi dari keyboard HP,
## jadi kata menyatu. Di layar sentuh, LineEdit memakai <input> HTML asli (window.ptInput di
## web/head_include.html) dan isinya disalin ke LineEdit. Di PC/laptop atau bila head_include
## belum terpasang, LineEdit bekerja seperti biasa.

var _le: LineEdit
var _cb_change: JavaScriptObject
var _cb_submit: JavaScriptObject
var _cb_blur: JavaScriptObject
var _bridge: JavaScriptObject
var _open: bool = false


## Pasang ke sebuah LineEdit. Aman dipanggil di platform apa pun.
static func attach(le: LineEdit) -> void:
	if not OS.has_feature("web") or le.has_meta("_web_input"):
		return
	var ok: Variant = JavaScriptBridge.eval("!!(window.ptInput && window.ptInput.enabled && window.ptInput.enabled())", true)
	if not bool(ok):
		return
	var w := WebInput.new()
	w._setup(le)
	le.set_meta("_web_input", w)


func _setup(le: LineEdit) -> void:
	_le = le
	_bridge = JavaScriptBridge.get_interface("ptInput")
	_cb_change = JavaScriptBridge.create_callback(_on_change)
	_cb_submit = JavaScriptBridge.create_callback(_on_submit)
	_cb_blur = JavaScriptBridge.create_callback(_on_blur)
	# Keyboard Godot dimatikan supaya tidak berebut dengan <input> HTML.
	le.virtual_keyboard_enabled = false
	le.focus_entered.connect(_show)
	le.focus_exited.connect(_hide)
	le.tree_exiting.connect(_hide)
	le.gui_input.connect(_on_gui_input)


func _on_gui_input(ev: InputEvent) -> void:
	# Ketuk lagi kolom yang sudah fokus: munculkan keyboard bila tadi ditutup.
	if ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT and _le.has_focus():
		_show()


func _show() -> void:
	if not is_instance_valid(_le) or _bridge == null:
		return
	var vp := _le.get_viewport()
	if vp == null:
		return
	var vsize: Vector2 = vp.get_visible_rect().size
	# Transform memperhitungkan skala/posisi smartphone di layar.
	var r: Rect2 = _le.get_global_transform_with_canvas() * Rect2(Vector2.ZERO, _le.size)
	_open = true
	_bridge.open(vsize.x, vsize.y, r.position.x, r.position.y, r.size.x, r.size.y, _le.text, _le.max_length, _le.secret, _cb_change, _cb_submit, _cb_blur)


func _hide() -> void:
	if not _open or _bridge == null:
		return
	_open = false
	_bridge.close()


func _on_change(args: Array) -> void:
	if not is_instance_valid(_le) or args.is_empty():
		return
	var v: String = String(args[0])
	if _le.max_length > 0 and v.length() > _le.max_length:
		v = v.substr(0, _le.max_length)
	if v == _le.text:
		return
	_le.text = v
	_le.caret_column = v.length()
	_le.text_changed.emit(v)


func _on_submit(args: Array) -> void:
	if not is_instance_valid(_le):
		return
	var v: String = _le.text if args.is_empty() else String(args[0])
	_le.text_submitted.emit(v)


func _on_blur(_args: Array) -> void:
	pass
