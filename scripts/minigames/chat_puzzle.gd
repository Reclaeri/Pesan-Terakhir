class_name ChatPuzzle
extends MiniGameBase
## SUSUN PESAN BIJAK: susun potongan kata menjadi pesan yang sopan dan jelas.

var cfg: Dictionary = {}
var _idx: int = 0
var _chunks: Array = []
var _answer: Array = []
var _tray: HFlowContainer
var _ans_flow: HFlowContainer
var _tray_btns: Dictionary = {}
var _meter: ProgressBar
var _meter_label: Label
var _breath_btn: Button
var _ctx_label: Label
var _ctx_holder: Control
var _counter: Label
var _breathed: bool = false
var _tries: int = 0
var _scores: Array = []
var _sent: Array = []
var _mistakes: int = 0
var _busy: bool = false


func build() -> void:
	cfg = UIKit.read_json("res://data/minigames/chat_puzzle.json")
	set_header(String(cfg.get("title", "")), String(cfg.get("instruction", "")))
	var ctx := Panel.new()
	ctx.add_theme_stylebox_override("panel", UIKit.box(Color.WHITE, 26, UIKit.BLUE_LIGHT, 3, true))
	ctx.position = Vector2(0, 0)
	ctx.size = Vector2(1100, 170)
	content.add_child(ctx)
	_ctx_holder = Control.new()
	_ctx_holder.position = Vector2(20, 24)
	ctx.add_child(_ctx_holder)
	_ctx_label = UIKit.label("", 31, UIKit.INK, HORIZONTAL_ALIGNMENT_LEFT, true)
	_ctx_label.position = Vector2(150, 14)
	_ctx_label.size = Vector2(920, 145)
	ctx.add_child(_ctx_label)
	var mc := Panel.new()
	mc.add_theme_stylebox_override("panel", UIKit.box(Color("#EAF3FD"), 26, UIKit.BLUE, 3))
	mc.position = Vector2(1130, 0)
	mc.size = Vector2(530, 170)
	content.add_child(mc)
	_meter_label = UIKit.label("Meter emosi Raka: kesal", 26, UIKit.INK)
	_meter_label.position = Vector2(20, 8)
	_meter_label.size = Vector2(490, 36)
	mc.add_child(_meter_label)
	_meter = ProgressBar.new()
	_meter.min_value = 0
	_meter.max_value = 100
	_meter.value = 85
	_meter.show_percentage = false
	_meter.position = Vector2(20, 50)
	_meter.size = Vector2(490, 34)
	mc.add_child(_meter)
	_breath_btn = UIKit.button("Tarik napas dulu", "green", 28, Vector2(490, 62))
	_breath_btn.position = Vector2(20, 96)
	_breath_btn.size = Vector2(490, 62)
	_breath_btn.pressed.connect(_breathe)
	mc.add_child(_breath_btn)
	_counter = UIKit.label("", 28, UIKit.BLUE_DARK)
	_counter.position = Vector2(0, 182)
	_counter.size = Vector2(700, 40)
	content.add_child(_counter)
	var az := AnswerZone.new()
	az.sorter = self
	az.add_theme_stylebox_override("panel", UIKit.box(Color("#F2F8FF"), 26, UIKit.BLUE, 4))
	az.position = Vector2(0, 224)
	az.size = Vector2(1660, 150)
	content.add_child(az)
	_ans_flow = HFlowContainer.new()
	_ans_flow.add_theme_constant_override("h_separation", 10)
	_ans_flow.add_theme_constant_override("v_separation", 10)
	_ans_flow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	az.add_child(_ans_flow)
	var tl := UIKit.label("Potongan kata (seret ke kotak di atas, atau klik):", 28, UIKit.BLUE_DARK)
	tl.position = Vector2(0, 392)
	tl.size = Vector2(1200, 40)
	content.add_child(tl)
	_tray = HFlowContainer.new()
	_tray.position = Vector2(0, 440)
	_tray.size = Vector2(1660, 170)
	_tray.add_theme_constant_override("h_separation", 12)
	_tray.add_theme_constant_override("v_separation", 12)
	content.add_child(_tray)
	var clear := UIKit.button("Hapus semua", "soft", 30, Vector2(280, 70))
	clear.position = Vector2(0, 610)
	clear.size = Vector2(280, 70)
	clear.pressed.connect(_clear_answer)
	content.add_child(clear)
	var send := UIKit.button("Kirim pesan", "yellow", 34, Vector2(340, 70))
	send.position = Vector2(1320, 610)
	send.size = Vector2(340, 70)
	send.pressed.connect(_send)
	content.add_child(send)
	_load_puzzle()


func _puzzle() -> Dictionary:
	return cfg["puzzles"][_idx]


func _load_puzzle() -> void:
	var p: Dictionary = _puzzle()
	_tries = 0
	_answer = []
	_chunks = p["chunks"].duplicate()
	_counter.text = "Soal %d dari %d" % [_idx + 1, cfg["puzzles"].size()]
	UIKit.clear_children(_ctx_holder)
	_ctx_holder.add_child(UIKit.avatar(String(p.get("who", "dito")), 110))
	_ctx_label.text = String(p["context"])
	UIKit.clear_children(_tray)
	_tray_btns = {}
	var order: Array = range(_chunks.size())
	order.shuffle()
	for i in order:
		var b := ChunkButton.new()
		b.idx = i
		b.sorter = self
		b.text = String(_chunks[i])
		b.add_theme_font_size_override("font_size", 34)
		b.custom_minimum_size = Vector2(0, 70)
		b.focus_mode = Control.FOCUS_NONE
		b.mouse_default_cursor_shape = Control.CURSOR_DRAG
		UIKit.style_button(b, "white")
		UIKit.juice(b)
		var ii: int = i
		b.pressed.connect(func(): add_chunk(ii))
		_tray.add_child(b)
		_tray_btns[i] = b
	_refresh_answer()
	show_feedback(String(p.get("goal", "")), true, false)


func add_chunk(i: int) -> void:
	if _busy or _answer.has(i):
		return
	_answer.append(i)
	_refresh_answer()


func _refresh_answer() -> void:
	UIKit.clear_children(_ans_flow)
	for i in _tray_btns:
		_tray_btns[i].visible = not _answer.has(i)
	for i in _answer:
		var b := UIKit.button(String(_chunks[i]), "primary", 34, Vector2(0, 70))
		var ii: int = i
		b.pressed.connect(func():
			if _busy:
				return
			_answer.erase(ii)
			_refresh_answer()
		)
		_ans_flow.add_child(b)
	if _answer.is_empty():
		_ans_flow.add_child(UIKit.label("(kotak masih kosong)", 30, Color("#8A96A3")))


func _clear_answer() -> void:
	if _busy:
		return
	_answer = []
	_refresh_answer()


func _breathe() -> void:
	if _breathed:
		return
	_breathed = true
	_breath_btn.disabled = true
	_meter_label.text = "Tarik napas... hembuskan pelan-pelan..."
	var t := create_tween()
	t.tween_property(_meter, "value", 30.0, 2.4)
	t.tween_callback(func(): _meter_label.text = "Meter emosi Raka: tenang")
	show_feedback("Bagus! Menarik napas dulu membuat kepala lebih tenang sebelum membalas pesan.", true)


func _words() -> Array:
	var w: Array = []
	for i in _answer:
		w.append(String(_chunks[i]))
	return w


func _is_accepted(words: Array) -> bool:
	var s: String = " ".join(words).to_lower()
	for acc in _puzzle()["accepted"]:
		if " ".join(acc).to_lower() == s:
			return true
	return false


func _send() -> void:
	if _busy:
		return
	var words: Array = _words()
	if words.is_empty():
		show_feedback("Susun dulu pesannya dengan potongan kata di bawah ya.", false, false)
		return
	var p: Dictionary = _puzzle()
	_tries += 1
	if _is_accepted(words):
		_busy = true
		var sc := 100 if _tries == 1 else (70 if _tries == 2 else 40)
		_scores.append(sc)
		var text: String = " ".join(words)
		text = text.left(1).to_upper() + text.substr(1) + String(p.get("ender", "."))
		_sent.append(text)
		show_feedback("Pesan terkirim: \"%s\" -- %s" % [text, String(p.get("good_msg", "Pesan yang tenang dan jelas!"))], true)
		AudioManager.play_sfx("sent")
		if _idx + 1 >= cfg["puzzles"].size():
			await wait_continue("Selesai")
			_finish()
		else:
			await wait_continue("Soal berikutnya")
			_idx += 1
			_busy = false
			_load_puzzle()
		return
	_mistakes += 1
	var rude := false
	for w in words:
		if p.get("rude", []).has(String(w)):
			rude = true
	if rude:
		_meter.value = minf(100.0, _meter.value + 15.0)
		_meter_label.text = "Meter emosi Raka: makin kesal"
		show_feedback(String(p.get("rude_msg", "Kata-kata itu bisa menyakiti. Coba pilih kata yang lebih sopan.")), false)
	else:
		var m := String(p.get("bad_msg", "Pesanmu belum jelas atau belum lengkap. Coba susun ulang."))
		if _tries >= 3:
			m += " Contoh yang bisa dipakai: \"" + " ".join(p["accepted"][0]) + "\""
		show_feedback(m, false)


func _finish() -> void:
	var sum := 0
	for s in _scores:
		sum += int(s)
	var avg: float = float(sum) / float(maxi(_scores.size(), 1))
	var score: int = clampi(int(avg * 0.9) + (10 if _breathed else 0), 0, 100)
	complete({"score": score, "breathed": _breathed, "messages": _sent, "mistakes": _mistakes})


class ChunkButton extends Button:
	var idx: int = 0
	var sorter: ChatPuzzle

	func _get_drag_data(_at: Vector2) -> Variant:
		var p := PanelContainer.new()
		p.add_theme_stylebox_override("panel", UIKit.box(UIKit.YELLOW, 18, UIKit.YELLOW_DARK, 3))
		p.add_child(UIKit.label(text, 34, UIKit.INK))
		set_drag_preview(p)
		return {"chunk": idx}


class AnswerZone extends PanelContainer:
	var sorter: ChatPuzzle

	func _can_drop_data(_at: Vector2, d: Variant) -> bool:
		return typeof(d) == TYPE_DICTIONARY and d.has("chunk")

	func _drop_data(_at: Vector2, d: Variant) -> void:
		sorter.add_chunk(int(d["chunk"]))
