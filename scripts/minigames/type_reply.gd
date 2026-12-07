class_name TypeReply
extends MiniGameBase
const ProfanityFilter = preload("res://scripts/managers/profanity_filter.gd")
## Ketik Balasanmu: pemain menulis balasan dengan kata-katanya sendiri.
## Sistem memeriksa kata kunci (bukan memilih jawaban yang sudah disediakan).
## Data: res://data/minigames/<nama>.json (lihat type_reply_l1.json).

const MAX_TRIES := 3

var cfg: Dictionary = {}
var _input: LineEdit
var _send: Button
var _tries := 0


func build() -> void:
	var extra: Dictionary = get_meta("extra", {})
	cfg = UIKit.read_json(String(extra.get("data", "res://data/minigames/type_reply_l1.json")))
	set_header(String(cfg.get("title", "Ketik Balasanmu")), String(cfg.get("instruction", "")))

	var bubble := Panel.new()
	bubble.add_theme_stylebox_override("panel", UIKit.box(Color("#DDF0FF"), 30, UIKit.BLUE, 4))
	bubble.size = Vector2(1660, 230)
	content.add_child(bubble)
	var av = UIKit.avatar(String(cfg.get("who", "caca")), 110)
	av.position = Vector2(24, 60)
	bubble.add_child(av)
	var msg := UIKit.label("%s: %s" % [DialogueManager.name_of(String(cfg.get("who", "caca"))), String(cfg.get("message", ""))], 34, UIKit.INK, HORIZONTAL_ALIGNMENT_LEFT, true)
	msg.position = Vector2(160, 24)
	msg.size = Vector2(1460, 190)
	bubble.add_child(msg)

	_input = LineEdit.new()
	UIKit.style_input(_input)
	_input.placeholder_text = "Ketik balasanmu di sini..."
	_input.max_length = 240
	_input.position = Vector2(0, 260)
	_input.size = Vector2(1660, 130)
	_input.add_theme_font_size_override("font_size", 34)
	_input.add_theme_color_override("font_color", UIKit.INK)
	_input.add_theme_stylebox_override("normal", UIKit.box(Color.WHITE, 22, UIKit.BLUE, 4))
	_input.add_theme_stylebox_override("focus", UIKit.box(Color.WHITE, 22, UIKit.YELLOW_DARK, 5))
	content.add_child(_input)
	_input.text_submitted.connect(func(_t: String): _on_send())

	var hint := UIKit.label(String(cfg.get("hint", "")), 26, Color("#55657A"), HORIZONTAL_ALIGNMENT_LEFT, true)
	hint.position = Vector2(0, 420)
	hint.size = Vector2(1250, 150)
	content.add_child(hint)

	_send = UIKit.button("Kirim balasan", "green", 36, Vector2(360, 96))
	_send.position = Vector2(1300, 420)
	_send.size = Vector2(360, 96)
	_send.pressed.connect(_on_send)
	content.add_child(_send)
	show_feedback(String(cfg.get("start_msg", "Tulis balasanmu dengan kata-katamu sendiri.")), true, false)
	call_deferred("_focus")


func _focus() -> void:
	_input.grab_focus()


## Huruf kecil, tanda baca diganti spasi, dibungkus spasi agar pencocokan kata utuh.
func _normalize(t: String) -> String:
	var s := t.to_lower()
	for ch in [".", ",", "!", "?", "\"", "'", "(", ")", "-", ";", ":"]:
		s = s.replace(ch, " ")
	return " " + s + " "


func _on_send() -> void:
	if _send.disabled:
		return
	var reply := _input.text.strip_edges()
	if reply.length() < 8:
		show_feedback("Balasanmu masih terlalu singkat. Tulis dengan kalimatmu sendiri ya.", false)
		return
	if ProfanityFilter.contains(reply):
		show_feedback(ProfanityFilter.PESAN, false)
		return
	_tries += 1
	var norm := _normalize(reply)

	var bad: Array = []
	for w in cfg.get("forbidden", []):
		if norm.contains(" %s " % String(w)):
			bad.append(String(w))
	if not bad.is_empty():
		show_feedback("Hindari kata yang kasar, misalnya \"%s\". Coba gunakan kalimat yang lebih sopan." % bad[0], false)
		_after_fail()
		return

	var missing: Array = []
	for g in cfg.get("groups", []):
		var ok := false
		for w in g["words"]:
			if norm.contains(" %s " % String(w)):
				ok = true
				break
		if not ok:
			missing.append(String(g["hint"]))
	if not missing.is_empty():
		show_feedback("Hampir! Balasanmu belum mencakup: " + "; ".join(missing) + ".", false)
		_after_fail()
		return

	_send.disabled = true
	_input.editable = false
	show_feedback(String(cfg.get("praise", "Balasanmu jelas dan sopan!")), true)
	await wait_continue("Selesai")
	complete({"score": clampi(100 - 20 * (_tries - 1), 50, 100), "reply": reply})


func _after_fail() -> void:
	if _tries < MAX_TRIES:
		return
	_send.disabled = true
	_input.editable = false
	show_feedback("Tidak apa-apa. Contoh balasan yang baik: " + String(cfg.get("example", "")), false)
	await wait_continue("Lanjut")
	complete({"score": 40, "reply": _input.text})
