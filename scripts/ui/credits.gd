class_name Credits
extends Control
## Layar Kredit.

const LINES := [
	["Pesan Terakhir", 64, true],
	["Game edukasi literasi digital untuk kelas 4-6 SD", 34, false],
	["", 20, false],
	["Konsep dan cerita", 36, true],
	["Raka dan teman-teman KELAS 5 CERIA belajar bijak di dunia digital", 30, false],
	["", 20, false],
	["Materi yang dipelajari", 36, true],
	["Berita palsu, cyberbullying, privasi, emosi saat chatting,", 30, false],
	["kerja sama online, keamanan akun, dan jejak digital", 30, false],
	["", 20, false],
	["Dibuat dengan", 36, true],
	["Godot Engine 4.7", 30, false],
]


func _ready() -> void:
	AudioManager.play_music("menu")
	UIKit.full_rect(self)
	add_child(UIKit.background("res://assets/backgrounds/bg_menu_utama.png"))
	var card := Panel.new()
	card.add_theme_stylebox_override("panel", UIKit.box(Color(1, 1, 1, 0.94), 40, UIKit.YELLOW_DARK, 6, true))
	card.position = Vector2(360, 70)
	card.size = Vector2(1200, 860)
	add_child(card)
	var v := VBoxContainer.new()
	v.position = Vector2(40, 40)
	v.size = Vector2(1120, 780)
	v.add_theme_constant_override("separation", 10)
	card.add_child(v)
	for l in LINES:
		var lb := UIKit.label(String(l[0]), int(l[1]), UIKit.BLUE_DARK if bool(l[2]) else UIKit.INK, HORIZONTAL_ALIGNMENT_CENTER, true)
		lb.custom_minimum_size = Vector2(1120, 0)
		v.add_child(lb)
	var back := UIKit.button("Kembali", "yellow", 40, Vector2(360, 100))
	back.position = Vector2(780, 945)
	back.size = Vector2(360, 100)
	back.pressed.connect(func(): SceneManager.go_menu())
	add_child(back)
	UIKit.fade_in(card, 0.5)
