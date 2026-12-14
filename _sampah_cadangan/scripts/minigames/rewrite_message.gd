class_name RewriteMessage
extends MiniGameBase
const ProfanityFilter = preload("res://scripts/managers/profanity_filter.gd")
## REWRITE THE MESSAGE (Level 4): pemain mengedit draf pesan emosional menjadi kalimat yang
## sopan dan jelas, lalu menekan Kirim. Penilaian memakai TextCheck (kata kunci, bukan pilihan jadi).

var cfg: Dictionary = {}
var _edit: LineEdit
var _send: Button
var _feedback_tip: Label
var _tries: int = 0
var _sent: bool = false


func build() -> void:
	var extra: Dictionary = get_meta("extra", {})
	cfg = UIKit.read_json(String(extra.get("data", "res://data/minigames/rewrite_l4.json")))
	set_header(String(cfg.get("title", "Rewrite the Message")), String(cfg.get("instruction", "")))
	var l1 := UIKit.label(String(cfg.get("original_label", "Pesan Raka:")), 32, UIKit.PURPLE_DARK)
	l1.position = Vector2(0, 0)
	l1.size = Vector2(600, 44)
	content.add_child(l1)
	var orig := Panel.new()
	orig.add_theme_stylebox_override("panel", UIKit.box(Color("#FFE9E6"), 26, UIKit.RED, 4))
	orig.position = Vector2(0, 50)
	orig.size = Vector2(1660, 100)
	content.add_child(orig)
	var ol := UIKit.label(String(cfg.get("original", "")), 36, Color("#8E2A24"), HORIZONTAL_ALIGNMENT_LEFT, true)
	ol.position = Vector2(30, 0)
	ol.size = Vector2(1600, 100)
	ol.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	orig.add_child(ol)
	var l2 := UIKit.label(String(cfg.get("edit_label", "Edit Pesan:")), 32, UIKit.PURPLE_DARK)
	l2.position = Vector2(0, 180)
	l2.size = Vector2(600, 44)
	content.add_child(l2)
	_edit = LineEdit.new()
	UIKit.style_input(_edit)
	_edit.text = String(cfg.get("original", ""))
	_edit.max_length = 240
	_edit.position = Vector2(0, 230)
	_edit.size = Vector2(1660, 110)
	_edit.add_theme_font_size_override("font_size", 36)
	_edit.add_theme_color_override("font_color", UIKit.INK)
	_edit.add_theme_stylebox_override("normal", UIKit.box(Color.WHITE, 26, UIKit.BLUE, 5))
	_edit.add_theme_stylebox_override("focus", UIKit.box(Color.WHITE, 26, UIKit.YELLOW_DARK, 6))
	_edit.text_submitted.connect(func(_t: String): _on_send())
	content.add_child(_edit)
	var tip := Panel.new()
	tip.add_theme_stylebox_override("panel", UIKit.box(Color("#EEF0FF"), 24, Color("#B6BEFF"), 4))
	tip.position = Vector2(0, 380)
	tip.size = Vector2(1250, 150)
	content.add_child(tip)
	_feedback_tip = UIKit.label("Saran: " + String(cfg.get("suggest", "")), 28, UIKit.INK, HORIZONTAL_ALIGNMENT_LEFT, true)
	_feedback_tip.position = Vector2(24, 10)
	_feedback_tip.size = Vector2(1200, 130)
	_feedback_tip.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	tip.add_child(_feedback_tip)
	_send = UIKit.button("Kirim", "primary", 40, Vector2(360, 120))
	_send.position = Vector2(1300, 395)
	_send.size = Vector2(360, 120)
	_send.pressed.connect(_on_send)
	content.add_child(_send)
	var note := UIKit.label("Hapus kata yang menyakiti, jelaskan maksudmu, dan ajak berbicara baik-baik.", 26, Color("#55657A"), HORIZONTAL_ALIGNMENT_LEFT, true)
	note.position = Vector2(0, 560)
	note.size = Vector2(1650, 80)
	content.add_child(note)
	show_feedback("Ketik ulang pesanmu di kolom Edit Pesan. Kamu bisa mengubah semuanya.", true, false)
	call_deferred("_focus_edit")


func _focus_edit() -> void:
	if is_instance_valid(_edit):
		_edit.grab_focus()
		_edit.caret_column = _edit.text.length()


func _on_send() -> void:
	if _sent:
		return
	var text: String = _edit.text.strip_edges()
	if ProfanityFilter.contains(text):
		show_feedback(ProfanityFilter.PESAN, false)
		return
	var original: String = String(cfg.get("original", ""))
	if TextCheck.normalize(text) == TextCheck.normalize(original):
		show_feedback("Pesanmu masih sama dengan draf awal. Ubah kata-katanya dulu sebelum dikirim.", false)
		return
	var rule: Dictionary = cfg.get("rule", {})
	var res: Dictionary = TextCheck.evaluate(text, rule)
	if not bool(res["ok"]):
		_tries += 1
		var msg: String = TextCheck.feedback(res)
		if _tries >= TextCheck.example_after() and String(rule.get("example", "")) != "":
			_edit.text = String(rule["example"])
			_edit.caret_column = _edit.text.length()
			msg += " Contoh kalimat sudah dimasukkan ke kolom. Kamu boleh mengubahnya."
		show_feedback(msg, false)
		return
	_sent = true
	_send.disabled = true
	_edit.editable = false
	var score: int = clampi(100 - 15 * _tries, 40, 100)
	show_feedback("Pesanmu sekarang sopan dan mudah dipahami. Berpikir dulu sebelum mengirim itu hebat!", true)
	await wait_continue("Kirim ke Dito")
	complete({"score": score, "text": text, "tries": _tries})
