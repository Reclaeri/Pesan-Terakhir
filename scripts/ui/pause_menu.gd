class_name PauseMenu
extends Control
## Menu jeda: nama level, Lanjutkan (besar), Pengaturan | Ulangi Level (berdampingan), Menu utama (merah, dengan konfirmasi).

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
	_panel.size = Vector2(760, 660)
	_panel.position = (Vector2(1920, 1080) - _panel.size) / 2.0
	add_child(_panel)
	var head: Panel = UIKit.header_pill("Jeda", 640, 52, "ic_pause")
	head.position = Vector2(60, -34)
	_panel.add_child(head)
	# chip nama level
	var chip := Panel.new()
	chip.add_theme_stylebox_override("panel", UIKit.box(Color("#EEF3FF"), 24, Color("#C9D6FF"), 3))
	chip.position = Vector2(60, 84)
	chip.size = Vector2(640, 56)
	chip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_panel.add_child(chip)
	var cl := UIKit.label(_level_text(), 26, UIKit.BLUE_DARK, HORIZONTAL_ALIGNMENT_CENTER)
	cl.size = Vector2(640, 56)
	cl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	cl.clip_text = true
	chip.add_child(cl)
	var resume: Button = UIKit.icon_text_button("Lanjutkan", "ic_play", "yellow", 46, Vector2(640, 120))
	resume.position = Vector2(60, 160)
	resume.size = Vector2(640, 120)
	resume.pressed.connect(_resume)
	_panel.add_child(resume)
	var settings: Button = UIKit.icon_text_button("Pengaturan", "ic_gear", "soft", 30, Vector2(306, 100))
	settings.position = Vector2(60, 302)
	settings.size = Vector2(306, 100)
	settings.pressed.connect(_open_settings)
	_panel.add_child(settings)
	var redo: Button = UIKit.icon_text_button("Ulangi Level", "ic_refresh", "soft", 30, Vector2(306, 100))
	redo.position = Vector2(394, 302)
	redo.size = Vector2(306, 100)
	redo.pressed.connect(_redo)
	_panel.add_child(redo)
	var menu: Button = UIKit.icon_text_button("Kembali ke Menu Utama", "ic_home", "red", 34, Vector2(640, 104))
	menu.position = Vector2(60, 424)
	menu.size = Vector2(640, 104)
	menu.pressed.connect(_menu)
	_panel.add_child(menu)
	var hint := UIKit.label("Tekan Esc untuk melanjutkan", 24, Color("#6B7A99"), HORIZONTAL_ALIGNMENT_CENTER)
	hint.position = Vector2(60, 552)
	hint.size = Vector2(640, 40)
	_panel.add_child(hint)
	await get_tree().process_frame
	UIKit.pop_in(_panel)


func _level_text() -> String:
	if level_id <= 0:
		return "Prolog"
	var inf: Dictionary = LevelManager.info(level_id)
	return "Level %d: %s" % [level_id, String(inf.get("title", ""))]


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
