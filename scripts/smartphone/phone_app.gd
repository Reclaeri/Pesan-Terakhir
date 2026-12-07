class_name PhoneApp
extends Control
## Dasar semua aplikasi smartphone. Ukuran layar: 725 x 1491 (piksel asli frame).

var phone: Smartphone
var open_args: Dictionary = {}
var content: Control
var title_label: Label
var back_button: Button
var _title_icon: TextureRect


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
	back_button = UIKit.button("", "soft", 28, Vector2(84, 68))
	back_button.position = Vector2(16, 14)
	back_button.size = Vector2(84, 68)
	back_button.pressed.connect(func(): phone.back())
	head.add_child(back_button)
	var arr: TextureRect = UIKit.kit_rect("arrow_left", Vector2(44, 34))
	arr.position = Vector2(20, 17)
	arr.size = Vector2(44, 34)
	back_button.add_child(arr)
	_title_icon = UIKit.tex_rect(null)
	_title_icon.position = Vector2(116, 20)
	_title_icon.size = Vector2(56, 56)
	_title_icon.visible = false
	head.add_child(_title_icon)
	title_label = UIKit.label("", 40, Color.WHITE, HORIZONTAL_ALIGNMENT_LEFT)
	title_label.position = Vector2(116, 0)
	title_label.size = Vector2(593, 96)
	title_label.clip_text = true
	title_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	head.add_child(title_label)
	content = Control.new()
	content.position = Vector2(0, 152)
	content.size = Vector2(725, 1275)
	content.clip_contents = true
	add_child(content)
	# bayangan tipis di bawah header
	var g := Gradient.new()
	g.set_color(0, Color(0.10, 0.15, 0.40, 0.16))
	g.set_color(1, Color(0.10, 0.15, 0.40, 0.0))
	var gt := GradientTexture2D.new()
	gt.gradient = g
	gt.fill_from = Vector2(0.5, 0.0)
	gt.fill_to = Vector2(0.5, 1.0)
	gt.width = 8
	gt.height = 32
	var sh := TextureRect.new()
	sh.texture = gt
	sh.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	sh.stretch_mode = TextureRect.STRETCH_SCALE
	sh.mouse_filter = Control.MOUSE_FILTER_IGNORE
	sh.position = Vector2(0, 152)
	sh.size = Vector2(725, 16)
	add_child(sh)
	build()


func set_title(t: String, icon_name: String = "") -> void:
	title_label.text = t
	if icon_name != "":
		var tex: Texture2D = PhoneUI.icon(icon_name)
		_title_icon.texture = tex
		_title_icon.visible = tex != null
	var x: float = 190.0 if _title_icon.visible else 116.0
	title_label.position.x = x
	title_label.size.x = 709.0 - x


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
	# SHOW_NEVER: pada mode DISABLED lebar minimum isi ikut melebarkan seluruh layar aplikasi.
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
	sc.clip_contents = true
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
