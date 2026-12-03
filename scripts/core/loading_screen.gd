class_name LoadingScreen
extends Control
## Layar loading: memuat scene tujuan di latar belakang sambil menampilkan tips literasi digital.

const TIPS := [
	"Periksa sumber dan tanggal sebelum percaya pada berita.",
	"Simpan bukti sebelum melapor atau memblokir.",
	"Minta izin sebelum membagikan foto atau chat orang lain.",
	"Tarik napas dulu sebelum membalas pesan yang membuatmu marah.",
	"Jangan bagikan kata sandi atau kode OTP kepada siapa pun.",
	"Minta bantuan guru atau orang tua saat masalah terasa terlalu besar.",
]
const BAR_W := 700.0

var _target: String = ""
var _elapsed: float = 0.0
var _done: bool = false
var _fill: Panel


func _ready() -> void:
	UIKit.full_rect(self)
	add_child(UIKit.background("res://assets/backgrounds/bg_menu_utama.png"))
	var veil := ColorRect.new()
	veil.color = Color(1, 1, 1, 0.55)
	UIKit.full_rect(veil)
	add_child(veil)
	var title := UIKit.label("Memuat...", 72, UIKit.BLUE_DARK, HORIZONTAL_ALIGNMENT_CENTER)
	title.position = Vector2(260, 330)
	title.size = Vector2(1400, 100)
	add_child(title)
	var bg := Panel.new()
	bg.add_theme_stylebox_override("panel", UIKit.box(Color.WHITE, 24, UIKit.BLUE_LIGHT, 4))
	bg.position = Vector2(610, 470)
	bg.size = Vector2(BAR_W, 48)
	add_child(bg)
	_fill = Panel.new()
	_fill.add_theme_stylebox_override("panel", UIKit.box(UIKit.YELLOW, 24))
	_fill.position = Vector2(610, 470)
	_fill.size = Vector2(0, 48)
	add_child(_fill)
	var tip := UIKit.label("Tips: " + String(TIPS[randi() % TIPS.size()]), 36, UIKit.INK, HORIZONTAL_ALIGNMENT_CENTER, true)
	tip.position = Vector2(410, 580)
	tip.size = Vector2(1100, 140)
	add_child(tip)
	_target = SceneManager.pending_scene
	if _target != "":
		ResourceLoader.load_threaded_request(_target)


func _process(delta: float) -> void:
	if _done:
		return
	_elapsed += delta
	if _target == "":
		if not SceneManager.is_busy():
			_done = true
			SceneManager.go_menu()
		return
	var progress: Array = []
	var status := ResourceLoader.load_threaded_get_status(_target, progress)
	var p: float = float(progress[0]) if progress.size() > 0 else 0.0
	_fill.size.x = BAR_W * clampf(maxf(p, minf(_elapsed / 1.2, 1.0)), 0.0, 1.0)
	if status == ResourceLoader.THREAD_LOAD_LOADED:
		if _elapsed >= 1.0 and not SceneManager.is_busy():
			_done = true
			SceneManager.go_to(_target)
	elif status == ResourceLoader.THREAD_LOAD_FAILED or status == ResourceLoader.THREAD_LOAD_INVALID_RESOURCE:
		_done = true
		push_error("Gagal memuat scene: %s" % _target)
		if not SceneManager.is_busy():
			SceneManager.go_menu()
