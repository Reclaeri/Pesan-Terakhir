class_name TutorialHint
extends Control
## Petunjuk visual untuk SEMUA level: outline bercahaya + panah/tangan + indikator langkah (1/3).
## - Tidak pernah menghalangi klik (mouse_filter = IGNORE); klik tetap sampai ke objek aslinya.
## - Berkedip halus; hilang otomatis setelah objek diklik (atau panggil clear()).
## - Ikut bergerak bila objek bergerak/di-scale (mis. smartphone yang diperkecil).
##
## Pemakaian:
##   var h := TutorialHint.show_on(self, tombol, {"step": 1, "total": 3, "style": "hand"})
##   await h.completed
##   # atau berurutan:
##   await TutorialHint.run_steps(self, [{"target": a}, {"target": b}, {"target": c}])

## Dipancarkan HANYA saat pemain benar-benar mengklik objek. clear() (dipanggil kode) bersifat diam,
## sehingga langkah berikutnya tidak berjalan sendiri saat petunjuk dibatalkan atau scene dibongkar.
signal completed

const GOLD := Color("#FFC93C")
const GOLD_SOFT := Color(1.0, 0.85, 0.3, 0.35)

var target: Control
var style: String = "hand"          # "hand" | "arrow" | "none"
var step: int = 0
var total: int = 0
var clear_on_click: bool = true
var pad: float = 10.0

var _outline: Panel
var _pointer: TextureRect
var _pill: Panel
var _pill_label: Label
var _blink: Tween
var _bob: Tween
var _done: bool = false


## Buat petunjuk di atas `host` (Node mana pun di scene). opts: step,total,style,pad,clear_on_click.
static func show_on(host: Node, tgt: Control, opts: Dictionary = {}) -> TutorialHint:
	var h := TutorialHint.new()
	h.target = tgt
	h.style = String(opts.get("style", "hand"))
	h.step = int(opts.get("step", 0))
	h.total = int(opts.get("total", 0))
	h.pad = float(opts.get("pad", 10.0))
	h.clear_on_click = bool(opts.get("clear_on_click", true))
	host.add_child(h)
	return h


## Jalankan beberapa langkah berurutan. steps: [{"target": Control, "style": "hand"|"arrow"}]
## Kembali setelah semua langkah diklik. Indikator 1/N, 2/N, ... otomatis.
static func run_steps(host: Node, steps: Array) -> void:
	var n: int = steps.size()
	for i in n:
		var s: Dictionary = steps[i]
		var tgt: Control = s.get("target", null)
		if tgt == null or not is_instance_valid(tgt):
			continue
		var opts: Dictionary = s.duplicate()
		opts["step"] = i + 1
		opts["total"] = n if n > 1 else 0
		if not is_instance_valid(host) or not host.is_inside_tree() or host.is_queued_for_deletion():
			return
		var h := show_on(host, tgt, opts)
		await h.completed


func _ready() -> void:
	top_level = true
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	z_index = 90
	position = Vector2.ZERO
	size = Vector2(1920, 1080)
	_outline = Panel.new()
	_outline.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(1.0, 0.9, 0.4, 0.12)
	sb.set_corner_radius_all(26)
	sb.set_border_width_all(7)
	sb.border_color = GOLD
	sb.shadow_color = GOLD_SOFT
	sb.shadow_size = 18
	_outline.add_theme_stylebox_override("panel", sb)
	add_child(_outline)
	if style != "none":
		var rel: String = "hints/hint_hand" if style == "hand" else "hints/hint_arrow"
		_pointer = AssetLib.rect(rel, Vector2(110, 110))
		add_child(_pointer)
	if total > 1:
		_pill = Panel.new()
		_pill.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_pill.add_theme_stylebox_override("panel", UIKit.box(UIKit.BLUE_DARK, 26, Color.WHITE, 4, true))
		_pill.size = Vector2(110, 52)
		_pill_label = UIKit.label("%d/%d" % [step, total], 30, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER)
		_pill_label.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		_pill_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		_pill.add_child(_pill_label)
		add_child(_pill)
	# kedip halus (alpha 1.0 <-> 0.45)
	_blink = create_tween().set_loops()
	_blink.tween_property(_outline, "modulate:a", 0.45, 0.6).set_trans(Tween.TRANS_SINE)
	_blink.tween_property(_outline, "modulate:a", 1.0, 0.6).set_trans(Tween.TRANS_SINE)
	if target != null and is_instance_valid(target):
		if clear_on_click:
			if target is BaseButton:
				(target as BaseButton).pressed.connect(_on_target_clicked, CONNECT_ONE_SHOT)
			else:
				target.gui_input.connect(_on_target_input)
		target.tree_exiting.connect(clear)
	_update_layout()
	modulate.a = 0.0
	create_tween().tween_property(self, "modulate:a", 1.0, 0.2)


func _process(_delta: float) -> void:
	if _done:
		return
	if target == null or not is_instance_valid(target) or not target.is_visible_in_tree():
		visible = false
		if target == null or not is_instance_valid(target):
			clear()
		return
	visible = true
	_update_layout()


## Kotak target dalam koordinat kanvas (memperhitungkan scale induk, mis. smartphone 0.63).
func _target_rect() -> Rect2:
	var xf: Transform2D = target.get_global_transform_with_canvas()
	return xf * Rect2(Vector2.ZERO, target.size)


func _update_layout() -> void:
	if target == null or not is_instance_valid(target):
		return
	var r: Rect2 = _target_rect()
	_outline.position = r.position - Vector2(pad, pad)
	_outline.size = r.size + Vector2(pad, pad) * 2.0
	if _pointer != null:
		var below_ok: bool = r.end.y + 130.0 < 1060.0
		if style == "hand":
			# Tangan menunjuk ke atas dari bawah objek (atau ke bawah dari atas bila tak ada ruang).
			_pointer.flip_v = not below_ok
			# Target lebar (kartu/baris): tangan di sisi kanan supaya teks di tengah tetap terbaca.
			var hx: float = r.end.x - 95.0 if r.size.x > 420.0 else r.get_center().x - 20.0
			_pointer.position = Vector2(hx, r.end.y - 10.0) if below_ok else Vector2(hx, r.position.y - 118.0)
		else:
			# Panah (asli menunjuk ke kanan): taruh di kiri objek bila ada ruang, selain itu di atasnya menunjuk ke bawah.
			if r.position.x > 150.0:
				_pointer.rotation = 0.0
				_pointer.position = Vector2(r.position.x - 126.0, r.get_center().y - 55.0)
			else:
				_pointer.pivot_offset = Vector2(55, 55)
				_pointer.rotation = PI / 2.0
				_pointer.position = Vector2(r.get_center().x - 55.0, r.position.y - 126.0)
		_start_bob()
	if _pill != null:
		# Di pojok kanan-atas outline: jarang menutupi teks (teks umumnya rata kiri).
		_pill.position = Vector2(r.end.x - _pill.size.x + pad, r.position.y - pad - 30.0)


func _start_bob() -> void:
	if _bob != null and _bob.is_valid():
		return
	_bob = create_tween().set_loops()
	_bob.tween_property(_pointer, "modulate:a", 0.75, 0.45).set_trans(Tween.TRANS_SINE)
	_bob.tween_property(_pointer, "modulate:a", 1.0, 0.45).set_trans(Tween.TRANS_SINE)


func _on_target_input(ev: InputEvent) -> void:
	if ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT:
		_on_target_clicked()


func _on_target_clicked() -> void:
	if _done:
		return
	_burst()
	_finish(true)


## Efek klik singkat di tengah target, lalu petunjuk hilang.
func _burst() -> void:
	if target == null or not is_instance_valid(target):
		return
	var fx := AssetLib.rect("hints/hint_click", Vector2(120, 120))
	fx.top_level = true
	fx.z_index = 90
	var c: Vector2 = _target_rect().get_center()
	fx.position = c - Vector2(60, 60)
	var host: Node = get_parent()
	if host != null:
		host.add_child(fx)
		fx.pivot_offset = Vector2(60, 60)
		var t := fx.create_tween().set_parallel(true)
		t.tween_property(fx, "scale", Vector2(1.5, 1.5), 0.3).from(Vector2(0.6, 0.6))
		t.tween_property(fx, "modulate:a", 0.0, 0.3)
		t.chain().tween_callback(fx.queue_free)


## Hapus petunjuk tanpa memicu `completed` (pembatalan oleh kode).
func clear() -> void:
	_finish(false)


func _finish(user_clicked: bool) -> void:
	if _done:
		return
	_done = true
	if _blink != null:
		_blink.kill()
	if _bob != null:
		_bob.kill()
	if user_clicked:
		completed.emit()
	if is_inside_tree() and not is_queued_for_deletion():
		var t := create_tween()
		t.tween_property(self, "modulate:a", 0.0, 0.15)
		t.tween_callback(queue_free)
	else:
		queue_free()
