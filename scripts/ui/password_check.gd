class_name PasswordCheck
extends MiniGameBase
## Kata Sandi Rahasia: pemain mengetik kata sandi simulasi dan melihat indikator kekuatannya.

const RULES := [
	{"id": "len", "text": "Minimal 8 huruf atau angka"},
	{"id": "upper", "text": "Ada huruf besar (A-Z)"},
	{"id": "lower", "text": "Ada huruf kecil (a-z)"},
	{"id": "digit", "text": "Ada angka (0-9)"},
	{"id": "sym", "text": "Ada tanda khusus (! ? # @ $ %)"},
]
const WEAK_WORDS := ["123456", "password", "qwerty", "raka", "sandi", "111111", "abc123", "12345678", "admin"]
const METER_W := 640

var _edit: LineEdit
var _rule_labels: Dictionary = {}
var _fill: Panel
var _meter_label: Label
var _save_btn: Button
var _attempts := 0
var _finished := false


func build() -> void:
	set_header("Kata Sandi Rahasia", "Buat kata sandi baru untuk akun Raka. Jangan pakai nama, tanggal lahir, atau angka urut!")
	_edit = LineEdit.new()
	UIKit.style_input(_edit)
	_edit.placeholder_text = "Ketik kata sandi barumu"
	_edit.secret = false
	_edit.add_theme_font_size_override("font_size", 40)
	_edit.position = Vector2(0, 10)
	_edit.size = Vector2(900, 90)
	_edit.max_length = 24
	_edit.text_changed.connect(_on_text_changed)
	content.add_child(_edit)

	var eye := UIKit.button("Sembunyikan", "white", 28, Vector2(240, 90))
	eye.position = Vector2(920, 10)
	eye.size = Vector2(240, 90)
	eye.pressed.connect(func():
		_edit.secret = not _edit.secret
		eye.text = "Lihat" if _edit.secret else "Sembunyikan")
	content.add_child(eye)

	var y := 140
	for r in RULES:
		var lb := UIKit.label("[   ]  " + String(r["text"]), 34, UIKit.INK)
		lb.position = Vector2(0, y)
		lb.size = Vector2(900, 50)
		content.add_child(lb)
		_rule_labels[String(r["id"])] = lb
		y += 62

	var bg := Panel.new()
	bg.position = Vector2(960, 160)
	bg.size = Vector2(METER_W, 44)
	bg.add_theme_stylebox_override("panel", UIKit.box(Color("#E3E8F2"), 20, UIKit.BLUE_LIGHT, 3))
	content.add_child(bg)
	_fill = Panel.new()
	_fill.position = Vector2(960, 160)
	_fill.size = Vector2(0, 44)
	content.add_child(_fill)
	_meter_label = UIKit.label("Kekuatan: belum ada", 36, UIKit.BLUE_DARK)
	_meter_label.position = Vector2(960, 215)
	_meter_label.size = Vector2(METER_W, 50)
	content.add_child(_meter_label)

	var tip := UIKit.label("Ingat: jangan beri kata sandi kepada siapa pun, bahkan teman dekat. Hanya orang tuamu yang boleh membantu.", 28, Color("#6B7785"), HORIZONTAL_ALIGNMENT_LEFT, true)
	tip.position = Vector2(960, 290)
	tip.size = Vector2(METER_W, 150)
	content.add_child(tip)

	_save_btn = UIKit.button("Simpan Kata Sandi", "green", 36, Vector2(460, 92))
	_save_btn.position = Vector2(0, 480)
	_save_btn.size = Vector2(460, 92)
	_save_btn.pressed.connect(_on_save)
	content.add_child(_save_btn)
	_on_text_changed("")


func _evaluate(pw: String) -> Dictionary:
	var has_upper := false
	var has_lower := false
	var has_digit := false
	var has_sym := false
	for i in pw.length():
		var c := pw.substr(i, 1)
		if "0123456789".contains(c):
			has_digit = true
		elif c != c.to_lower():
			has_upper = true
		elif c != c.to_upper():
			has_lower = true
		elif c != " ":
			has_sym = true
	var lower := pw.to_lower()
	var weak := false
	for w in WEAK_WORDS:
		if lower.contains(String(w)):
			weak = true
	var checks := {"len": pw.length() >= 8, "upper": has_upper, "lower": has_lower, "digit": has_digit, "sym": has_sym}
	var count := 0
	for k in checks:
		if bool(checks[k]):
			count += 1
	return {"checks": checks, "count": count, "weak": weak}


func _on_text_changed(_t: String) -> void:
	var ev := _evaluate(_edit.text)
	var checks: Dictionary = ev["checks"]
	for r in RULES:
		var id := String(r["id"])
		var ok := bool(checks[id])
		var lb: Label = _rule_labels[id]
		lb.text = ("[OK]  " if ok else "[   ]  ") + String(r["text"])
		lb.add_theme_color_override("font_color", Color("#1F7A4D") if ok else UIKit.INK)
	var count := int(ev["count"])
	var weak := bool(ev["weak"])
	var level := maxi(0, count - (2 if weak else 0))
	var col := UIKit.RED
	var name_text := "Lemah"
	if level >= 5:
		col = UIKit.GREEN
		name_text = "Sangat kuat"
	elif level >= 4:
		col = UIKit.GREEN
		name_text = "Kuat"
	elif level >= 2:
		col = UIKit.YELLOW_DARK
		name_text = "Sedang"
	if _edit.text == "":
		name_text = "belum ada"
	_meter_label.text = "Kekuatan: " + name_text + ("  (terlalu mudah ditebak!)" if weak and _edit.text != "" else "")
	_fill.add_theme_stylebox_override("panel", UIKit.box(col, 20))
	_fill.size = Vector2(METER_W * float(level) / 5.0, 44)


func _on_save() -> void:
	if _finished:
		return
	var ev := _evaluate(_edit.text)
	var count := int(ev["count"])
	if bool(ev["weak"]):
		_attempts += 1
		show_feedback("Kata sandi ini terlalu mudah ditebak (nama atau angka urut). Pakai campuran huruf, angka, dan tanda khusus.", false)
		return
	if count < 4:
		_attempts += 1
		show_feedback("Belum cukup kuat. Tambahkan huruf besar, angka, atau tanda khusus.", false)
		return
	_finished = true
	_edit.editable = false
	_save_btn.disabled = true
	show_feedback("Kata sandi kuat! Simpan dengan aman dan jangan bagikan ke siapa pun.", true)
	await wait_continue("Selesai")
	complete({"score": clampi(100 - 15 * _attempts, 40, 100), "attempts": _attempts})
