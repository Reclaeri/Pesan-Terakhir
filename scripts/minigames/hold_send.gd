class_name HoldSend
extends MiniGameBase
## Tahan Sebelum Kirim: tahan tombol beberapa detik agar pemain berhenti sejenak sebelum mengirim.
## Melepas tombol membuat bar turun perlahan, jadi tidak ada hukuman, hanya kesempatan menenangkan diri.

const HOLD_SECONDS := 3.0

var _draft := ""
var _holding := false
var _t := 0.0
var _finished := false
var _bar: ProgressBar
var _hold_btn: Button


func build() -> void:
	var extra: Dictionary = get_meta("extra", {})
	_draft = String(extra.get("draft", ""))
	set_header("Tahan Sebelum Kirim", "Pesanmu belum dikirim. Tahan tombol di bawah selama 3 detik untuk berhenti sejenak dan membaca ulang.")

	var bubble := Panel.new()
	bubble.add_theme_stylebox_override("panel", UIKit.box(Color("#DDF0FF"), 30, UIKit.BLUE, 4))
	bubble.position = Vector2(0, 0)
	bubble.size = Vector2(1660, 260)
	content.add_child(bubble)
	var dl := UIKit.label("Pesan yang akan kamu kirim:\n\"" + _draft + "\"", 34, UIKit.INK, HORIZONTAL_ALIGNMENT_LEFT, true)
	dl.position = Vector2(30, 24)
	dl.size = Vector2(1600, 210)
	bubble.add_child(dl)

	_bar = ProgressBar.new()
	_bar.min_value = 0
	_bar.max_value = HOLD_SECONDS
	_bar.value = 0
	_bar.show_percentage = false
	_bar.position = Vector2(0, 320)
	_bar.size = Vector2(1660, 50)
	content.add_child(_bar)

	_hold_btn = UIKit.button("TAHAN UNTUK TENANG", "primary", 40, Vector2(700, 150))
	_hold_btn.position = Vector2(480, 420)
	_hold_btn.size = Vector2(700, 150)
	_hold_btn.button_down.connect(func(): _holding = true)
	_hold_btn.button_up.connect(func(): _holding = false)
	content.add_child(_hold_btn)


func _process(delta: float) -> void:
	if _finished or _bar == null:
		return
	if _holding:
		_t += delta
	else:
		_t = maxf(0.0, _t - delta * 2.0)
	_bar.value = _t
	if _t >= HOLD_SECONDS:
		_finish()


func _finish() -> void:
	_finished = true
	_holding = false
	_hold_btn.disabled = true
	show_feedback("Bagus! Kamu berhenti sejenak. Sekarang kamu bisa membalas dengan lebih tenang.", true)
	await wait_continue("Lanjut")
	complete({"score": 100, "held": true})
