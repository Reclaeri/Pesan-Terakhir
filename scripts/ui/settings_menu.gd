class_name SettingsMenu
extends Control
## Pengaturan: volume musik, SFX, reset progres, kembali.

signal closed

var in_game: bool = false
var _panel: Panel


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	z_index = 150
	mouse_filter = Control.MOUSE_FILTER_STOP
	UIKit.full_rect(self)
	var dim := ColorRect.new()
	dim.color = Color(0.08, 0.14, 0.4, 0.6)
	UIKit.full_rect(dim)
	add_child(dim)
	_panel = Panel.new()
	_panel.add_theme_stylebox_override("panel", UIKit.skin_box("card", Color.WHITE, true))
	_panel.size = Vector2(860, 800)
	_panel.position = (Vector2(1920, 1080) - _panel.size) / 2.0
	add_child(_panel)
	var head: Panel = UIKit.header_pill("Pengaturan", 640, 50, "ic_gear")
	head.position = Vector2(60, -34)
	_panel.add_child(head)
	var close: TextureButton = UIKit.icon_button("cross", 90, "Tutup")
	close.position = Vector2(740, -52)
	close.pressed.connect(_close)
	_panel.add_child(close)
	var v := VBoxContainer.new()
	v.position = Vector2(70, 96)
	v.size = Vector2(720, 680)
	v.add_theme_constant_override("separation", 22)
	_panel.add_child(v)
	v.add_child(_slider("Musik", "ic_music", AudioManager.music_volume, func(x: float):
		AudioManager.set_music_volume(x)
		SaveManager.save_settings_only()
	))
	v.add_child(_slider("Efek Suara (SFX)", "ic_sound", AudioManager.sfx_volume, func(x: float):
		AudioManager.set_sfx_volume(x)
		SaveManager.save_settings_only()
		AudioManager.play_sfx("correct")
	))
	var reset: Button = UIKit.icon_text_button("Reset Progres", "ic_refresh", "primary", 36, Vector2(0, 96))
	reset.pressed.connect(_on_reset)
	v.add_child(reset)
	var back: Button = UIKit.icon_text_button("Kembali", "arrow_left", "yellow", 40, Vector2(0, 104))
	back.pressed.connect(_close)
	v.add_child(back)
	await get_tree().process_frame
	UIKit.pop_in(_panel)


func _close() -> void:
	closed.emit()
	queue_free()


func _slider(title: String, icon: String, value: float, on_change: Callable) -> Control:
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 6)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 14)
	var ic: TextureRect = UIKit.kit_rect(icon, Vector2(64, 64))
	row.add_child(ic)
	var l := UIKit.label(title, 36, UIKit.INK)
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	row.add_child(l)
	var pct := UIKit.label("%d%%" % int(value * 100.0), 34, UIKit.BLUE_DARK, HORIZONTAL_ALIGNMENT_RIGHT)
	pct.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	row.add_child(pct)
	v.add_child(row)
	var s := HSlider.new()
	s.min_value = 0.0
	s.max_value = 1.0
	s.step = 0.05
	s.value = value
	s.custom_minimum_size = Vector2(0, 56)
	s.focus_mode = Control.FOCUS_NONE
	var track := StyleBoxFlat.new()
	track.bg_color = Color("#FFF1BF")
	track.set_corner_radius_all(14)
	track.set_border_width_all(4)
	track.border_color = Color("#D58A00")
	track.content_margin_top = 14
	track.content_margin_bottom = 14
	var fill := StyleBoxFlat.new()
	fill.bg_color = Color("#FFC21A")
	fill.set_corner_radius_all(14)
	fill.set_border_width_all(4)
	fill.border_color = Color("#D58A00")
	fill.content_margin_top = 14
	fill.content_margin_bottom = 14
	s.add_theme_stylebox_override("slider", track)
	s.add_theme_stylebox_override("grabber_area", fill)
	s.add_theme_stylebox_override("grabber_area_highlight", fill)
	var knob: Texture2D = UIKit.kit("slider_knob")
	if knob != null:
		s.add_theme_icon_override("grabber", knob)
		s.add_theme_icon_override("grabber_highlight", knob)
	s.value_changed.connect(func(x: float):
		pct.text = "%d%%" % int(x * 100.0)
		on_change.call(x)
	)
	v.add_child(s)
	return v


func _on_reset() -> void:
	var ok: bool = await ConfirmPopup.ask(self, "Semua progres (level, skor, badge) akan dihapus. Yakin ingin mereset?", "Ya, reset", "Batal")
	if ok:
		SaveManager.reset_progress()
		AudioManager.play_sfx("wrong")
		if in_game:
			SceneManager.go_menu()
		else:
			closed.emit()
			queue_free()
