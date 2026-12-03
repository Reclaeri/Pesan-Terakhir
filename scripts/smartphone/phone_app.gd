class_name PhoneApp
extends Control
## Dasar semua aplikasi smartphone. Ukuran layar: 725 x 1491 (piksel asli frame).

var phone: Smartphone
var open_args: Dictionary = {}
var content: Control
var title_label: Label
var back_button: Button


func _ready() -> void:
	UIKit.full_rect(self)
	mouse_filter = Control.MOUSE_FILTER_STOP
	var bg := ColorRect.new()
	bg.color = UIKit.BLUE_PALE
	UIKit.full_rect(bg)
	add_child(bg)
	var head := Panel.new()
	head.add_theme_stylebox_override("panel", UIKit.box(Color("#4B63E0"), 0))
	head.position = Vector2(0, 56)
	head.size = Vector2(725, 96)
	add_child(head)
	back_button = UIKit.button("< Kembali", "soft", 28, Vector2(190, 68))
	back_button.position = Vector2(16, 14)
	back_button.size = Vector2(190, 68)
	back_button.pressed.connect(func(): phone.back())
	head.add_child(back_button)
	title_label = UIKit.label("", 40, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER)
	title_label.position = Vector2(210, 0)
	title_label.size = Vector2(305, 96)
	title_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	head.add_child(title_label)
	content = Control.new()
	content.position = Vector2(0, 152)
	content.size = Vector2(725, 1275)
	content.clip_contents = true
	add_child(content)
	build()


func set_title(t: String) -> void:
	title_label.text = t


## Override: bangun isi aplikasi ke dalam `content`.
func build() -> void:
	pass


## Override: dipanggil saat aktivitas level di aplikasi ini dimulai atau selesai (lihat Smartphone.request_activity).
func refresh_activity() -> void:
	pass


## Override: kembalikan true jika tombol kembali sudah ditangani (mis. kembali ke daftar).
func on_back() -> bool:
	return false


func scroll_box() -> Array:
	var sc := ScrollContainer.new()
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	var v := VBoxContainer.new()
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	v.add_theme_constant_override("separation", 14)
	var m := MarginContainer.new()
	m.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	for side in ["left", "right", "top", "bottom"]:
		m.add_theme_constant_override("margin_" + side, 20)
	sc.add_child(m)
	m.add_child(v)
	return [sc, v]
