class_name MainMenu
extends Control
## Menu utama InvestaKidz: Pesan Terakhir. Mulai, Lanjutkan, Pengaturan, Keluar + ikon suara/layar penuh.

var _logo: Control
var _sound_btn: TextureButton


func _ready() -> void:
	GameManager.boot_once()
	AudioManager.play_music("menu")
	UIKit.full_rect(self)
	add_child(UIKit.background("res://assets/backgrounds/bg_menu_utama.png"))
	var veil := ColorRect.new()
	veil.color = Color(1, 1, 1, 0.06)
	veil.mouse_filter = Control.MOUSE_FILTER_IGNORE
	UIKit.full_rect(veil)
	add_child(veil)
	# logo baru
	_logo = UIKit.kit_rect("logo", Vector2(900, 485))
	_logo.position = Vector2(80, 70)
	add_child(_logo)
	var float_t := _logo.create_tween().set_loops()
	float_t.tween_property(_logo, "position:y", 52.0, 1.6).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	float_t.tween_property(_logo, "position:y", 84.0, 1.6).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	# slogan (aset)
	var slogan: TextureRect = UIKit.kit_rect("slogan", Vector2(640, 130))
	slogan.position = Vector2(130, 790)
	add_child(slogan)
	UIKit.fade_in(slogan, 1.2)
	# panel buku catatan di kanan
	var book := Panel.new()
	book.add_theme_stylebox_override("panel", UIKit.skin_box("card", Color.WHITE, true))
	book.position = Vector2(1040, 190)
	book.size = Vector2(760, 690)
	add_child(book)
	var col := VBoxContainer.new()
	col.position = Vector2(60, 56)
	col.size = Vector2(640, 580)
	col.add_theme_constant_override("separation", 24)
	book.add_child(col)
	var b_start: Button = UIKit.icon_text_button("MULAI", "ic_play", "yellow", 52, Vector2(0, 128))
	b_start.pressed.connect(_on_start)
	col.add_child(b_start)
	var b_cont: Button = UIKit.icon_text_button("LANJUTKAN", "app_notes", "soft", 44, Vector2(0, 108))
	b_cont.disabled = not SaveManager.has_save()
	b_cont.pressed.connect(func(): GameManager.continue_game())
	col.add_child(b_cont)
	var b_set: Button = UIKit.icon_text_button("PENGATURAN", "ic_gear", "soft", 44, Vector2(0, 108))
	b_set.pressed.connect(func():
		var s: SettingsMenu = load("res://scenes/menu/settings_menu.tscn").instantiate()
		add_child(s)
		await s.closed
		b_cont.disabled = not SaveManager.has_save()
	)
	col.add_child(b_set)
	var b_quit: Button = UIKit.icon_text_button("KELUAR", "arrow_left", "red", 44, Vector2(0, 108))
	b_quit.pressed.connect(func(): get_tree().quit())
	col.add_child(b_quit)
	var b_credit: Button = UIKit.button("KREDIT", "soft", 36, Vector2(380, 80))
	b_credit.position = Vector2(1230, 900)
	b_credit.pressed.connect(func(): SceneManager.go_credits())
	add_child(b_credit)
	UIKit.fade_in(book, 0.6)
	# ikon suara dan layar penuh
	_sound_btn = UIKit.icon_button("ic_sound", 84, "Suara")
	_sound_btn.position = Vector2(1700, 28)
	_sound_btn.pressed.connect(_toggle_sound)
	add_child(_sound_btn)
	var fs: TextureButton = UIKit.icon_button("ic_fullscreen", 84, "Layar penuh")
	fs.position = Vector2(1804, 28)
	fs.pressed.connect(_toggle_fullscreen)
	add_child(fs)
	# keterangan bawah
	var foot := Panel.new()
	foot.add_theme_stylebox_override("panel", UIKit.skin_box("blue"))
	foot.position = Vector2(430, 966)
	foot.size = Vector2(1060, 88)
	foot.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(foot)
	var ver := UIKit.label("Game edukasi etika komunikasi digital - untuk usia 10-12 tahun", 26, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER)
	ver.size = Vector2(1060, 78)
	ver.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	foot.add_child(ver)
	var vtag := UIKit.label("v1.0.0", 24, Color.WHITE)
	vtag.position = Vector2(30, 1030)
	vtag.size = Vector2(200, 36)
	vtag.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.5))
	add_child(vtag)


func _toggle_sound() -> void:
	var muted: bool = AudioServer.is_bus_mute(0)
	AudioServer.set_bus_mute(0, not muted)
	_sound_btn.modulate = Color(1, 1, 1, 1) if muted else Color(0.6, 0.6, 0.6, 0.9)


func _toggle_fullscreen() -> void:
	var mode: int = DisplayServer.window_get_mode()
	if mode == DisplayServer.WINDOW_MODE_FULLSCREEN:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
	else:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)


func _on_start() -> void:
	if SaveManager.has_save():
		var ok: bool = await ConfirmPopup.ask(self, "Memulai permainan baru akan menghapus progres yang tersimpan. Lanjutkan?", "Mulai baru", "Batal")
		if not ok:
			return
	GameManager.start_new_game()
