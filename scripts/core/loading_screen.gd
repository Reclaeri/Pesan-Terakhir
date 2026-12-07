class_name LoadingScreen
extends Control
## Layar loading: memuat scene tujuan di latar belakang sambil menampilkan tips literasi digital.
## Memakai gambar res://assets/backgrounds/loading_art.jpg (1672x941). Bar progres dan kartu tips
## digambar ulang di atas gambar supaya bisa bergerak. Jika gambar belum ada, tampil layar sederhana lama.

const ART_PATH := "res://assets/backgrounds/loading_art.jpg"
const TIPS := [
	"Ayo berpikir cerdas dan pecahkan misterinya!",
	"Periksa sumber dan tanggal sebelum percaya pada berita.",
	"Simpan bukti sebelum melapor atau memblokir.",
	"Minta izin sebelum membagikan foto atau chat orang lain.",
	"Tarik napas dulu sebelum membalas pesan yang membuatmu marah.",
	"Jangan bagikan kata sandi atau kode OTP kepada siapa pun.",
	"Minta bantuan guru atau orang tua saat masalah terasa terlalu besar.",
]
## Skala dari piksel gambar (1672x941) ke layar desain (1920x1080).
const S := 1920.0 / 1672.0

var _target: String = ""
var _elapsed: float = 0.0
var _done: bool = false
var _fill: Panel
var _pct: Label
var _track_w: float = 700.0
var _track_pos: Vector2 = Vector2(610, 470)
var _tip_label: Label
var _tip_timer: float = 0.0


## Bohlam kecil untuk kartu tips.
class BulbIcon extends Control:
	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _draw() -> void:
		var c: Vector2 = Vector2(size.x * 0.5, size.y * 0.42)
		var r: float = size.x * 0.34
		for i in 5:
			var a: float = -PI * 0.5 + (i - 2) * 0.62
			draw_line(c + Vector2(cos(a), sin(a)) * (r + 8.0), c + Vector2(cos(a), sin(a)) * (r + 20.0), Color("#FFB400"), 4.0, true)
		draw_circle(c, r, Color("#FFD54A"))
		draw_arc(c, r, 0.0, TAU, 32, Color("#F0A500"), 3.0, true)
		draw_circle(c + Vector2(-r * 0.3, -r * 0.3), r * 0.28, Color(1, 1, 1, 0.8))
		draw_rect(Rect2(c.x - r * 0.55, c.y + r * 0.95, r * 1.1, 12), Color("#6C7AD6"), true)
		draw_rect(Rect2(c.x - r * 0.42, c.y + r * 0.95 + 14, r * 0.84, 10), Color("#4B5BBF"), true)


func _ready() -> void:
	UIKit.full_rect(self)
	var art: Texture2D = null
	if ResourceLoader.exists(ART_PATH):
		art = load(ART_PATH) as Texture2D
	if art != null:
		_build_art(art)
	else:
		_build_plain()
	_target = SceneManager.pending_scene
	if _target != "":
		ResourceLoader.load_threaded_request(_target)


func _build_art(art: Texture2D) -> void:
	var bg := TextureRect.new()
	bg.texture = art
	bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg.stretch_mode = TextureRect.STRETCH_SCALE
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	UIKit.full_rect(bg)
	add_child(bg)
	# Bar progres: menutup bar bawaan gambar.
	var bar := Panel.new()
	bar.add_theme_stylebox_override("panel", UIKit.box(Color("#E8EEFF"), 70, Color("#B8C6FF"), 6, true))
	bar.position = Vector2(340, 592) * S
	bar.size = Vector2(984, 107) * S
	add_child(bar)
	var track := Panel.new()
	track.add_theme_stylebox_override("panel", UIKit.box(Color("#D9E2FF"), 46))
	track.position = Vector2(24, 24)
	track.size = Vector2(bar.size.x * 0.66, bar.size.y - 48.0)
	bar.add_child(track)
	_track_w = track.size.x
	_fill = Panel.new()
	_fill.add_theme_stylebox_override("panel", UIKit.box(UIKit.YELLOW, 46, UIKit.YELLOW_DARK, 3))
	_fill.position = track.position
	_fill.size = Vector2(0, track.size.y)
	bar.add_child(_fill)
	_track_pos = track.position
	_pct = UIKit.label("Memuat... 0%", 40, Color("#14307E"), HORIZONTAL_ALIGNMENT_CENTER)
	_pct.position = Vector2(track.position.x + track.size.x + 10.0, 0)
	_pct.size = Vector2(bar.size.x - _pct.position.x - 18.0, bar.size.y)
	_pct.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	bar.add_child(_pct)
	# Kartu tips: menutup kartu bawaan gambar.
	var card := Panel.new()
	card.add_theme_stylebox_override("panel", UIKit.box(Color("#FFF6E6"), 80, Color("#C4D2F7"), 5, true))
	card.position = Vector2(418, 719) * S
	card.size = Vector2(846, 138) * S
	add_child(card)
	var bulb := BulbIcon.new()
	bulb.position = Vector2(34, 20)
	bulb.size = Vector2(96, card.size.y - 30.0)
	card.add_child(bulb)
	var sep := ColorRect.new()
	sep.color = Color("#E3C79F")
	sep.position = Vector2(150, 30)
	sep.size = Vector2(4, card.size.y - 60.0)
	card.add_child(sep)
	var badge := Panel.new()
	badge.add_theme_stylebox_override("panel", UIKit.box(Color("#FFC21F"), 20))
	badge.position = Vector2(176, 16)
	badge.size = Vector2(120, 42)
	card.add_child(badge)
	var bl := UIKit.label("Tips:", 28, Color("#5A3200"), HORIZONTAL_ALIGNMENT_CENTER)
	bl.size = badge.size
	bl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	badge.add_child(bl)
	_tip_label = UIKit.label(_random_tip(), 30, Color("#14307E"), HORIZONTAL_ALIGNMENT_LEFT, true)
	_tip_label.position = Vector2(176, 62)
	_tip_label.size = Vector2(card.size.x - 176.0 - 60.0, card.size.y - 70.0)
	_tip_label.clip_text = true
	card.add_child(_tip_label)


## Layar lama (tanpa gambar): dipakai bila file gambar belum ada di proyek.
func _build_plain() -> void:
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
	bg.size = Vector2(_track_w, 48)
	add_child(bg)
	_fill = Panel.new()
	_fill.add_theme_stylebox_override("panel", UIKit.box(UIKit.YELLOW, 24))
	_fill.position = Vector2(610, 470)
	_fill.size = Vector2(0, 48)
	add_child(_fill)
	_track_pos = Vector2.ZERO
	_tip_label = UIKit.label("Tips: " + _random_tip(), 36, UIKit.INK, HORIZONTAL_ALIGNMENT_CENTER, true)
	_tip_label.position = Vector2(410, 580)
	_tip_label.size = Vector2(1100, 140)
	add_child(_tip_label)


func _random_tip() -> String:
	return String(TIPS[randi() % TIPS.size()])


func _set_progress(f: float) -> void:
	f = clampf(f, 0.0, 1.0)
	_fill.size.x = maxf(_track_w * f, 0.0 if f <= 0.0 else minf(_track_w, 40.0))
	if _pct != null:
		_pct.text = "Memuat... %d%%" % int(round(f * 100.0))


func _process(delta: float) -> void:
	if _done:
		return
	_elapsed += delta
	# Ganti tips tiap beberapa detik.
	_tip_timer += delta
	if _tip_timer >= 4.5 and _pct != null:
		_tip_timer = 0.0
		_tip_label.text = _random_tip()
	if _target == "":
		if not SceneManager.is_busy():
			_done = true
			SceneManager.go_menu()
		return
	var progress: Array = []
	var status := ResourceLoader.load_threaded_get_status(_target, progress)
	var p: float = float(progress[0]) if progress.size() > 0 else 0.0
	_set_progress(maxf(p, minf(_elapsed / 1.2, 1.0)))
	if status == ResourceLoader.THREAD_LOAD_LOADED:
		if _elapsed >= 1.0 and not SceneManager.is_busy():
			_done = true
			SceneManager.go_to(_target)
	elif status == ResourceLoader.THREAD_LOAD_FAILED or status == ResourceLoader.THREAD_LOAD_INVALID_RESOURCE:
		_done = true
		push_error("Gagal memuat scene: %s" % _target)
		if not SceneManager.is_busy():
			SceneManager.go_menu()
