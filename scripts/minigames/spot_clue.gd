class_name SpotClue
extends MiniGameBase
## Cari Kejanggalan: ketuk bagian pesan/berita yang mencurigakan. Data JSON dari extra["data"].

var cfg: Dictionary = {}
var _btns: Dictionary = {}
var _done: Dictionary = {}
var _found := 0
var _wrong := 0
var _required := 0
var _status: Label


func build() -> void:
	var extra: Dictionary = get_meta("extra", {})
	cfg = UIKit.read_json(String(extra.get("data", "")))
	set_header(String(cfg.get("title", "Cari Kejanggalan")), String(cfg.get("instruction", "")))
	var items: Array = cfg.get("items", [])
	_required = int(cfg.get("required", 1))

	var sc := ScrollContainer.new()
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	sc.position = Vector2(0, 0)
	sc.size = Vector2(1660, 600)
	content.add_child(sc)
	var v := VBoxContainer.new()
	v.custom_minimum_size = Vector2(1640, 0)
	v.add_theme_constant_override("separation", 14)
	sc.add_child(v)
	for it in items:
		var b := UIKit.button(String(it["text"]), "white", 30, Vector2(0, 92))
		b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var item: Dictionary = it
		b.pressed.connect(func(): _on_pick(item, b))
		v.add_child(b)
		_btns[String(it["id"])] = b

	_status = UIKit.label("", 30, UIKit.BLUE_DARK)
	_status.position = Vector2(0, 620)
	_status.size = Vector2(1660, 50)
	content.add_child(_status)
	_update_status()


func _update_status() -> void:
	_status.text = "Kejanggalan ditemukan: %d dari %d" % [_found, _required]


func _on_pick(item: Dictionary, b: Button) -> void:
	var id := String(item["id"])
	if _done.has(id):
		return
	_done[id] = true
	b.disabled = true
	if bool(item.get("good", false)):
		_found += 1
		UIKit.style_button(b, "green")
		show_feedback(String(item.get("why", "")), true)
	else:
		_wrong += 1
		UIKit.style_button(b, "soft")
		show_feedback("Ini bukan kejanggalan. " + String(item.get("why", "")), false)
	_update_status()
	if _found >= _required:
		_finish()


func _finish() -> void:
	for k in _btns:
		_btns[k].disabled = true
	show_feedback("Hebat! Kamu menemukan semua kejanggalan. Periksa dulu sebelum percaya.", true)
	await wait_continue("Selesai")
	complete({"score": clampi(100 - 10 * _wrong, 40, 100), "found": _found, "wrong": _wrong})
