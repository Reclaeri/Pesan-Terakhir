class_name LinkEvidence
extends MiniGameBase
## Hubungkan Bukti: pilih bukti di kiri, lalu pilih informasi yang berhubungan di kanan. Data JSON dari extra["data"].

var cfg: Dictionary = {}
var _left_btns: Dictionary = {}
var _right_btns: Dictionary = {}
var _pair_of: Dictionary = {}
var _why_of: Dictionary = {}
var _hint_of: Dictionary = {}
var _done_left: Dictionary = {}
var _done_right: Dictionary = {}
var _sel := ""
var _matched := 0
var _wrong := 0
var _status: Label


func build() -> void:
	var extra: Dictionary = get_meta("extra", {})
	cfg = UIKit.read_json(String(extra.get("data", "")))
	set_header(String(cfg.get("title", "Hubungkan Bukti")), String(cfg.get("instruction", "")))
	for pr in cfg.get("pairs", []):
		_pair_of[String(pr["a"])] = String(pr["b"])
		_why_of[String(pr["a"])] = String(pr.get("why", ""))

	var row := HBoxContainer.new()
	row.position = Vector2(0, 0)
	row.size = Vector2(1660, 600)
	row.add_theme_constant_override("separation", 40)
	content.add_child(row)

	var lv := VBoxContainer.new()
	lv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lv.add_theme_constant_override("separation", 14)
	row.add_child(lv)
	lv.add_child(UIKit.label("Bukti", 30, UIKit.BLUE_DARK))
	for it in cfg.get("left", []):
		var b := UIKit.button(String(it["text"]), "white", 28, Vector2(0, 110))
		b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		var lid := String(it["id"])
		var hint := String(it.get("hint", ""))
		b.pressed.connect(func(): _pick_left(lid, b, hint))
		lv.add_child(b)
		_left_btns[lid] = b

	var rv := VBoxContainer.new()
	rv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	rv.add_theme_constant_override("separation", 14)
	row.add_child(rv)
	rv.add_child(UIKit.label("Informasi", 30, UIKit.BLUE_DARK))
	var rights: Array = (cfg.get("right", []) as Array).duplicate()
	rights.shuffle()
	for it in rights:
		var b2 := UIKit.button(String(it["text"]), "white", 28, Vector2(0, 110))
		b2.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		b2.alignment = HORIZONTAL_ALIGNMENT_LEFT
		var rid := String(it["id"])
		b2.pressed.connect(func(): _pick_right(rid, b2))
		rv.add_child(b2)
		_right_btns[rid] = b2

	_status = UIKit.label("", 30, UIKit.BLUE_DARK)
	_status.position = Vector2(0, 620)
	_status.size = Vector2(1660, 50)
	content.add_child(_status)
	_update_status()


func _update_status() -> void:
	_status.text = "Bukti terhubung: %d dari %d" % [_matched, _pair_of.size()]


func _pick_left(lid: String, b: Button, hint: String) -> void:
	if _done_left.has(lid):
		return
	if _sel != "" and _left_btns.has(_sel):
		UIKit.style_button(_left_btns[_sel], "white")
	_sel = lid
	_hint_of[lid] = hint
	UIKit.style_button(b, "yellow")
	show_feedback("Sekarang pilih informasi yang berhubungan dengan bukti ini.", true, false)


func _pick_right(rid: String, b: Button) -> void:
	if _done_right.has(rid):
		return
	if _sel == "":
		show_feedback("Pilih bukti di kolom kiri dulu.", false, false)
		return
	var lid := _sel
	if String(_pair_of[lid]) == rid:
		_done_left[lid] = true
		_done_right[rid] = true
		_left_btns[lid].disabled = true
		UIKit.style_button(_left_btns[lid], "green")
		b.disabled = true
		UIKit.style_button(b, "green")
		_sel = ""
		_matched += 1
		_update_status()
		show_feedback(String(_why_of[lid]), true)
		if _matched >= _pair_of.size():
			_finish()
	else:
		_wrong += 1
		UIKit.style_button(_left_btns[lid], "white")
		_sel = ""
		show_feedback("Belum tepat. " + String(_hint_of.get(lid, "")), false)


func _finish() -> void:
	for k in _right_btns:
		_right_btns[k].disabled = true
	for k in _left_btns:
		_left_btns[k].disabled = true
	show_feedback("Semua bukti terhubung. Dengan menghubungkan bukti, kamu bisa melihat gambaran utuhnya.", true)
	await wait_continue("Selesai")
	complete({"score": clampi(100 - 8 * _wrong, 50, 100), "matched": _matched, "wrong": _wrong})
