extends Node
## Perpindahan scene: transisi fade, layar loading, dan daftar scene utama.

const SCENE_SPLASH := "res://scenes/core/splash_screen.tscn"
const SCENE_LOADING := "res://scenes/core/loading_screen.tscn"
const SCENE_MENU := "res://scenes/menu/main_menu.tscn"
const SCENE_SELECT := "res://scenes/menu/level_select.tscn"
const SCENE_CREDITS := "res://scenes/menu/credits.tscn"
const SCENE_PROLOGUE := "res://scenes/levels/prologue/prologue.tscn"
const SCENE_RESULT := "res://scenes/levels/level_result.tscn"
const SCENE_EVALUATION := "res://scenes/endings/final_evaluation.tscn"
const ENDING_SCENES := {
	"good": "res://scenes/endings/good_ending.tscn",
	"neutral": "res://scenes/endings/neutral_ending.tscn",
	"bad": "res://scenes/endings/bad_ending.tscn",
}

## Scene tujuan yang sedang dimuat oleh layar loading.
var pending_scene: String = ""

var _busy: bool = false
var _layer: CanvasLayer
var _fade: ColorRect


## Seluruh UI dirancang di kanvas 1920x1080. Mode KEEP menampilkan kanvas utuh di layar apa pun
## (HP 18:9 sampai 21:9, tablet 4:3): tidak ada bagian terpotong, sisanya jadi bidang polos.
const DESIGN_SIZE := Vector2i(1920, 1080)
const LETTERBOX_COLOR := Color("#101820")


func _setup_display() -> void:
	var w := get_window()
	w.content_scale_size = DESIGN_SIZE
	w.content_scale_mode = Window.CONTENT_SCALE_MODE_CANVAS_ITEMS
	w.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_KEEP
	RenderingServer.set_default_clear_color(LETTERBOX_COLOR)


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_setup_display()
	_layer = CanvasLayer.new()
	_layer.layer = 100
	add_child(_layer)
	_fade = ColorRect.new()
	_fade.color = Color("#DCEBFA")
	_fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_fade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_fade.modulate.a = 0.0
	_layer.add_child(_fade)


func is_busy() -> bool:
	return _busy


func go_to(path: String) -> void:
	if _busy:
		return
	_busy = true
	get_tree().paused = false
	AudioManager.play_sfx("transition")
	_fade.mouse_filter = Control.MOUSE_FILTER_STOP
	var t := create_tween()
	t.tween_property(_fade, "modulate:a", 1.0, 0.25)
	await t.finished
	var err := get_tree().change_scene_to_file(path)
	if err != OK:
		push_error("Gagal membuka scene: %s" % path)
	await get_tree().process_frame
	await get_tree().process_frame
	var t2 := create_tween()
	t2.tween_property(_fade, "modulate:a", 0.0, 0.3)
	await t2.finished
	_fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_busy = false


## Buka scene lewat layar loading (dipakai untuk level yang berat).
func go_with_loading(path: String) -> void:
	pending_scene = path
	go_to(SCENE_LOADING)


func go_menu() -> void:
	go_to(SCENE_MENU)


func go_select() -> void:
	go_to(SCENE_SELECT)


func go_credits() -> void:
	go_to(SCENE_CREDITS)


func go_ending() -> void:
	var kind: String = GameManager.ending_kind()
	go_to(String(ENDING_SCENES.get(kind, ENDING_SCENES["neutral"])))
