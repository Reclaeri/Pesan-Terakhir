class_name SettingsApp
extends PhoneApp
## Pengaturan HP: volume musik, volume efek suara, privasi foto.


func build() -> void:
	set_title("Settings")
	var sb := scroll_box()
	var sc: ScrollContainer = sb[0]
	UIKit.full_rect(sc)
	content.add_child(sc)
	var v: VBoxContainer = sb[1]
	v.add_child(_slider_card("Volume musik", AudioManager.music_volume, func(x: float):
		AudioManager.set_music_volume(x)
		SaveManager.save_settings_only()
	))
	v.add_child(_slider_card("Volume efek suara", AudioManager.sfx_volume, func(x: float):
		AudioManager.set_sfx_volume(x)
		SaveManager.save_settings_only()
	))
	var card := PanelContainer.new()
	card.add_theme_stylebox_override("panel", UIKit.box(Color.WHITE, 24, UIKit.BLUE_LIGHT, 3, true))
	var cv := VBoxContainer.new()
	cv.add_theme_constant_override("separation", 12)
	card.add_child(cv)
	var security_head := HBoxContainer.new()
	security_head.add_theme_constant_override("separation", 14)
	var lock := UIKit.tex_rect(UIKit.load_tex("res://assets/ui/padlock_security.png"), TextureRect.STRETCH_KEEP_ASPECT_CENTERED)
	lock.custom_minimum_size = Vector2(68, 68)
	security_head.add_child(lock)
	security_head.add_child(UIKit.label("Privasi foto dan keamanan", 30, UIKit.INK, HORIZONTAL_ALIGNMENT_LEFT, true))
	cv.add_child(security_head)
	cv.add_child(UIKit.label("Siapa yang boleh melihat fotoku?", 28, UIKit.BLUE_DARK, HORIZONTAL_ALIGNMENT_LEFT, true))
	var opts := [["saya", "Hanya saya"], ["teman", "Teman dekat"], ["semua", "Semua orang"]]
	var btns := {}
	for o in opts:
		var b := UIKit.button(String(o[1]), "soft", 28, Vector2(0, 68))
		btns[o[0]] = b
		cv.add_child(b)
	var refresh := func():
		for k in btns:
			UIKit.style_button(btns[k], "green" if GameManager.photo_privacy == k else "soft")
	refresh.call()
	for o in opts:
		var key: String = o[0]
		btns[key].pressed.connect(func():
			GameManager.photo_privacy = key
			refresh.call()
			phone.setting_changed.emit("photo_privacy", key)
		)
	v.add_child(card)
	v.add_child(UIKit.label("Tips: atur privasi supaya fotomu tidak dilihat sembarang orang.", 26, Color("#6B7785"), HORIZONTAL_ALIGNMENT_LEFT, true))


func _slider_card(title: String, value: float, on_change: Callable) -> Control:
	var card := PanelContainer.new()
	card.add_theme_stylebox_override("panel", UIKit.box(Color.WHITE, 24, UIKit.BLUE_LIGHT, 3, true))
	var cv := VBoxContainer.new()
	cv.add_theme_constant_override("separation", 10)
	card.add_child(cv)
	cv.add_child(UIKit.label(title, 30, UIKit.INK))
	var s := HSlider.new()
	s.min_value = 0.0
	s.max_value = 1.0
	s.step = 0.05
	s.value = value
	s.custom_minimum_size = Vector2(0, 50)
	s.value_changed.connect(func(x: float): on_change.call(x))
	cv.add_child(s)
	return card
