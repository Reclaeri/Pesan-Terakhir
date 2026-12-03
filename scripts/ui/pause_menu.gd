class_name PauseMenu
extends Control
## Menu jeda: Lanjutkan, Pengaturan, Ulangi level, Menu utama (dengan konfirmasi).

var level_id: int = 0
var _panel: Panel
var _busy: bool = false


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	z_index = 100
	mouse_filter = Control.MOUSE_FILTER_STOP
	UIKit.full_rect(self)
	var dim := ColorRect.new()
	dim.color = Color(0.08, 0.14, 0.4, 0.6)
	UIKit.full_rect(dim)
	add_child(dim)
	_panel = Panel.new()
	_panel.add_theme_stylebox_override("panel", UIKit.skin_box("card", Color.WHITE, true))
	_panel.size = Vector2(760, 770)
	_panel.position = (Vector2(1920, 1080) - _panel.size) / 2.0
	add_child(_panel)
	var head: Panel = UIKit.header_pill("Jeda", 640, 52, "ic_pause")
	head.position = Vector2(60, -34)
	_panel.add_child(head)
	var v := VBoxContainer.new()
	v.position = Vector2(60, 90)
	v.size = Vector2(640, 640)
	v.add_theme_constant_override("separation", 22)
	_panel.add_child(v)
	var resume: Button = UIKit.icon_text_button("Lanjutkan", "ic_play", "yellow", 42, Vector2(0, 112))
	resume.pressed.connect(_resume)
	v.add_child(resume)
	var settings: Button = UIKit.icon_text_button("Pengaturan", "ic_gear", "soft", 40, Vector2(0, 102))
	settings.pressed.connect(_open_settings)
	v.add_child(settings)
	var redo: Button = UIKit.icon_text_button("Ulangi Level", "ic_refresh", "soft", 40, Vector2(0, 102))
	redo.pressed.connect(_redo)
	v.add_child(redo)
	var menu: Button = UIKit.icon_text_button("Kembali ke Menu Utama", "ic_home", "red", 34, Vector2(0, 112))
	menu.pressed.connect(_menu)
	v.add_child(menu)
	var star: TextureRect = UIKit.kit_rect("star", Vector2(60, 60))
	star.position = Vector2(690, 710)
	_panel.add_child(star)
	await get_tree().process_frame
	UIKit.pop_in(_panel)


func _unhandled_input(ev: InputEvent) -> void:
	if ev is InputEventKey and ev.pressed and not ev.echo and ev.keycode == KEY_ESCAPE and not _busy:
		get_viewport().set_input_as_handled()
		_resume()


func _resume() -> void:
	get_tree().paused = false
	queue_free()


func _open_settings() -> void:
	_busy = true
	var s: SettingsMenu = load("res://scenes/menu/settings_menu.tscn").instantiate()
	s.in_game = true
	add_child(s)
	await s.closed
	_busy = false


func _redo() -> void:
	_busy = true
	var ok: bool = await ConfirmPopup.ask(self, "Ulangi level dari awal? Kemajuan di level ini akan hilang.", "Ulangi", "Batal")
	_busy = false
	if ok:
		get_tree().paused = false
		if level_id == 0:
			SceneManager.go_to(SceneManager.SCENE_PROLOGUE)
		else:
			GameManager.start_level(level_id)


func _menu() -> void:
	_busy = true
	var ok: bool = await ConfirmPopup.ask(self, "Keluar ke menu utama? Kemajuan di level ini tidak disimpan.", "Keluar", "Batal")
	_busy = false
	if ok:
		SceneManager.go_menu()
