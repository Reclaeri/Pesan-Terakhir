class_name ScamCheck
extends MiniGameBase
## PERIKSA PENIPUAN (misi sampingan Level 1): periksa profil pengirim dan tautan, lalu blokir dan laporkan.

const FLAGS := [
	{"id": "f1", "text": "Akun baru: bergabung 1 hari lalu", "why": "Akun penipu biasanya baru dibuat."},
	{"id": "f2", "text": "Teman bersama: 0 orang", "why": "Orang yang tidak punya teman bersama denganmu adalah orang asing."},
	{"id": "f3", "text": "Tautan pendek mencurigakan: bit.ly/hadiah-gratis-9x", "why": "Tautan pendek menyembunyikan alamat aslinya."},
	{"id": "f4", "text": "Desakan: \"Klik SEKARANG sebelum hangus!\"", "why": "Mendesak adalah cara penipu membuatmu panik."}
]

var _found: Dictionary = {}
var _blocked: bool = false
var _reported: bool = false
var _mistakes: int = 0
var _flag_btns: Dictionary = {}
var _block_btn: Button
var _report_btn: Button
var _finish_btn: Button


func build() -> void:
	set_header("Hadiah Gratis dari Orang Asing", "Seseorang yang tidak kamu kenal mengirim pesan hadiah. Periksa profil dan tautannya, lalu ambil tindakan yang aman.")
	var bubble := Panel.new()
	bubble.add_theme_stylebox_override("panel", UIKit.box(Color("#DDF0FF"), 28, UIKit.BLUE, 4))
	bubble.size = Vector2(1000, 150)
	content.add_child(bubble)
	var bl := UIKit.label("Admin_Hadiah_88: SELAMAT! Kamu menang HADIAH GRATIS! Klik bit.ly/hadiah-gratis-9x SEKARANG sebelum hangus!", 30, UIKit.INK, HORIZONTAL_ALIGNMENT_LEFT, true)
	bl.position = Vector2(26, 8)
	bl.size = Vector2(950, 134)
	bl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	bubble.add_child(bl)
	var t := UIKit.label("Ketuk tanda bahaya yang kamu temukan (minimal 3):", 28, UIKit.PURPLE_DARK)
	t.position = Vector2(0, 170)
	t.size = Vector2(1000, 40)
	content.add_child(t)
	var y: float = 218.0
	for f in FLAGS:
		var fid: String = String(f["id"])
		var b := UIKit.button(String(f["text"]), "white", 27, Vector2(1000, 84))
		b.position = Vector2(0, y)
		b.size = Vector2(1000, 84)
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.pressed.connect(func(): _flag(fid))
		content.add_child(b)
		_flag_btns[fid] = b
		y += 98.0
	var side := Panel.new()
	side.add_theme_stylebox_override("panel", UIKit.box(Color("#F3F1FF"), 28, Color("#8F9BF2"), 5, true))
	side.position = Vector2(1060, 0)
	side.size = Vector2(600, 640)
	content.add_child(side)
	var st := UIKit.label("Tindakan", 34, UIKit.PURPLE_DARK)
	st.position = Vector2(26, 16)
	st.size = Vector2(500, 44)
	side.add_child(st)
	var open := UIKit.button("Buka tautan", "red", 30, Vector2(548, 80))
	open.position = Vector2(26, 80)
	open.size = Vector2(548, 80)
	open.pressed.connect(_open_link)
	side.add_child(open)
	_block_btn = UIKit.button("Blokir akun", "primary", 30, Vector2(548, 80))
	_block_btn.position = Vector2(26, 180)
	_block_btn.size = Vector2(548, 80)
	_block_btn.pressed.connect(_block)
	side.add_child(_block_btn)
	_report_btn = UIKit.button("Laporkan akun", "purple", 30, Vector2(548, 80))
	_report_btn.position = Vector2(26, 280)
	_report_btn.size = Vector2(548, 80)
	_report_btn.pressed.connect(_report)
	side.add_child(_report_btn)
	_finish_btn = UIKit.button("Selesai", "yellow", 34, Vector2(548, 90))
	_finish_btn.position = Vector2(26, 520)
	_finish_btn.size = Vector2(548, 90)
	_finish_btn.disabled = true
	_finish_btn.pressed.connect(_finish)
	side.add_child(_finish_btn)
	show_feedback("Periksa dulu sebelum bertindak. Jangan buka tautan dari orang asing.", true, false)


func _flag(id: String) -> void:
	if _found.has(id):
		return
	_found[id] = true
	var b: Button = _flag_btns[id]
	UIKit.style_button(b, "green")
	for f in FLAGS:
		if String(f["id"]) == id:
			show_feedback(String(f["why"]), true)
	DigitalFootprintManager.record(1, "Memeriksa akun", "Menemukan tanda bahaya pada akun penawar hadiah.", 0)
	_update_finish()


func _open_link() -> void:
	_mistakes += 2
	DigitalFootprintManager.record(1, "Tautan dibuka", "Hampir membuka tautan hadiah dari orang asing.", 2)
	show_feedback("Jangan! Tautan dari orang asing bisa mencuri kata sandi. Untung ini hanya latihan.", false)


func _block() -> void:
	_blocked = true
	_block_btn.text = "Akun diblokir"
	_block_btn.disabled = true
	DigitalFootprintManager.record(1, "Memblokir akun", "Memblokir akun penawar hadiah.", 0)
	show_feedback("Akun diblokir. Ia tidak bisa mengirim pesan lagi kepadamu.", true)
	_update_finish()


func _report() -> void:
	_reported = true
	_report_btn.text = "Akun dilaporkan"
	_report_btn.disabled = true
	DigitalFootprintManager.record(1, "Melaporkan akun", "Melaporkan akun penipuan.", 0)
	show_feedback("Laporan terkirim. Kamu ikut melindungi teman-teman lain.", true)
	_update_finish()


func _update_finish() -> void:
	_finish_btn.disabled = not (_blocked and _reported and _found.size() >= 3)


func _finish() -> void:
	complete({"score": clampi(100 - 12 * _mistakes - 5 * (4 - _found.size()), 40, 100)})
