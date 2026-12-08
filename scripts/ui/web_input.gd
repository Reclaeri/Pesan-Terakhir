class_name WebInput
extends RefCounted
## Perbaikan ketik di HP (web). Jalur keyboard bawaan Godot web menjatuhkan spasi dari keyboard HP,
## jadi kata menyatu. Di layar sentuh, ketukan pada LineEdit membuka kotak ketik HTML (window.ptInput di
## web/head_include.html) dan isinya disalin ke LineEdit. Di PC/laptop atau bila head_include
## belum terpasang, LineEdit bekerja seperti biasa.

var _le: LineEdit
var _cb_change: JavaScriptObject
var _cb_submit: JavaScriptObject
var _cb_dismiss: JavaScriptObject
var _bridge: JavaScriptObject
var _open: bool = false
var _synced: String = ""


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
	_cb_dismiss = JavaScriptBridge.create_callback(_on_dismiss)
	# Keyboard Godot dimatikan supaya tidak berebut dengan kotak ketik HTML.
	le.virtual_keyboard_enabled = false
	# Keyboard HANYA muncul saat kolom diketuk pemain, bukan saat game memanggil grab_focus().
	le.gui_input.connect(_on_gui_input)
	le.focus_exited.connect(_hide)
	le.tree_exiting.connect(_hide)
	# Samakan isi bila game mengubah teks (mis. dikosongkan setelah terkirim).
	var t := Timer.new()
	t.wait_time = 0.15
	t.autostart = true
	t.process_mode = Node.PROCESS_MODE_ALWAYS
	t.timeout.connect(_sync)
	le.add_child(t, false, Node.INTERNAL_MODE_BACK)


func _on_gui_input(ev: InputEvent) -> void:
	# Dibuka saat jari/klik DILEPAS, supaya fokus tidak direbut lagi oleh kanvas.
	if ev is InputEventMouseButton and not ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT and _le.editable:
		_show.call_deferred()


func _show() -> void:
	if not is_instance_valid(_le) or _bridge == null:
		return
	_open = true
	_synced = _le.text
	_bridge.open(_le.text, _le.max_length, _le.secret, _cb_change, _cb_submit, _cb_dismiss)


func _hide() -> void:
	if not _open or _bridge == null:
		return
	_open = false
	_bridge.close()


func _sync() -> void:
	if not _open or not is_instance_valid(_le):
		return
	if not _le.is_visible_in_tree() or not _le.editable:
		_hide()
	elif _le.text != _synced:
		_synced = _le.text
		_bridge.setValue(_synced)


func _on_change(args: Array) -> void:
	if not is_instance_valid(_le) or args.is_empty():
		return
	var v: String = String(args[0])
	if _le.max_length > 0 and v.length() > _le.max_length:
		v = v.substr(0, _le.max_length)
	_synced = v
	if v == _le.text:
		return
	_le.text = v
	_le.caret_column = v.length()
	_le.text_changed.emit(v)


func _on_submit(args: Array) -> void:
	if not is_instance_valid(_le):
		return
	_le.text_submitted.emit(_le.text if args.is_empty() else String(args[0]))


func _on_dismiss(_args: Array) -> void:
	_open = false
	if is_instance_valid(_le) and _le.is_inside_tree():
		_le.release_focus()
