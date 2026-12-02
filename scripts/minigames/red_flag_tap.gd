class_name RedFlagTap
extends MiniGameBase
## Tanda Bahaya: pesan muncul satu per satu. Tekan TANDAI BAHAYA sebelum waktunya habis
## jika pesan itu mengandung tanda bahaya. Pesan yang aman jangan ditandai.
## Berbeda dari pilih-kelompok: ini latihan reaksi sekaligus penilaian cepat.
## Data: res://data/minigames/<nama>.json (lihat red_flag_l1.json).

const TIME_PER_ITEM := 4.0

var cfg: Dictionary = {}
var _items: Array = []
var _bubble_label: Label
var _avatar_slot: Control
var _bar: ProgressBar
var _tap: Button
var _status: Label
var _tapped := false


func build() -> void:
	var extra: Dictionary = get_meta("extra", {})
	cfg = UIKit.read_json(String(extra.get("data", "res://data/minigames/red_flag_l1.json")))
	_items = cfg.get("items", [])
	set_header(String(cfg.get("title", "Tanda Bahaya")), String(cfg.get("instruction", "")))

	var bubble := Panel.new()
	bubble.add_theme_stylebox_override("panel", UIKit.box(Color("#DDF0FF"), 30, UIKit.BLUE, 4))
	bubble.size = Vector2(1660, 300)
	content.add_child(bubble)
	_avatar_slot = Control.new()
	_avatar_slot.position = Vector2(24, 60)
	_avatar_slot.size = Vector2(110, 110)
	_avatar_slot.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bubble.add_child(_avatar_slot)
	_bubble_label = UIKit.label("", 36, UIKit.INK, HORIZONTAL_ALIGNMENT_LEFT, true)
	_bubble_label.position = Vector2(160, 30)
	_bubble_label.size = Vector2(1460, 240)
	bubble.add_child(_bubble_label)

	_bar = ProgressBar.new()
	_bar.min_value = 0
	_bar.max_value = TIME_PER_ITEM
	_bar.value = TIME_PER_ITEM
	_bar.show_percentage = false
	_bar.position = Vector2(0, 330)
	_bar.size = Vector2(1660, 36)
	content.add_child(_bar)

	_tap = UIKit.button("TANDAI BAHAYA", "red", 42, Vector2(640, 130))
	_tap.position = Vector2(510, 400)
	_tap.size = Vector2(640, 130)
	_tap.disabled = true
	_tap.pressed.connect(func(): _tapped = true)
	content.add_child(_tap)

	_status = UIKit.label("", 28, UIKit.BLUE_DARK, HORIZONTAL_ALIGNMENT_CENTER)
	_status.position = Vector2(0, 580)
	_status.size = Vector2(1660, 50)
	content.add_child(_status)

	show_feedback(String(cfg.get("start_msg", "Tekan TANDAI BAHAYA hanya pada pesan yang berbahaya.")), true, false)
	_run()


func _show_item(it: Dictionary, idx: int) -> void:
	for c in _avatar_slot.get_children():
		c.queue_free()
	var who := String(it.get("who", "dito"))
	var av = UIKit.avatar(who, 110)
	_avatar_slot.add_child(av)
	_bubble_label.text = "%s: %s" % [DialogueManager.name_of(who), String(it.get("text", ""))]
	_status.text = "Pesan %d dari %d" % [idx + 1, _items.size()]


func _wait_tap() -> bool:
	_tapped = false
	_tap.disabled = false
	var elapsed := 0.0
	while elapsed < TIME_PER_ITEM and not _tapped:
		await get_tree().process_frame
		elapsed += get_process_delta_time()
		_bar.value = TIME_PER_ITEM - elapsed
	_tap.disabled = true
	return _tapped


func _run() -> void:
	await get_tree().create_timer(0.5).timeout
	var correct := 0
	var flags := 0
	for i in _items.size():
		var it: Dictionary = _items[i]
		var flag := bool(it.get("flag", false))
		if flag:
			flags += 1
		_show_item(it, i)
		var tapped: bool = await _wait_tap()
		var ok: bool = flag == tapped
		if ok:
			correct += 1
		var why := String(it.get("why", ""))
		if flag and tapped:
			show_feedback("Tepat! " + why, true)
		elif flag and not tapped:
			show_feedback("Terlewat. " + why, false)
		elif not flag and tapped:
			show_feedback("Pesan ini aman. " + why, false)
		else:
			show_feedback("Benar, pesan ini aman. " + why, true)
		await get_tree().create_timer(2.0).timeout
	var score := int(round(100.0 * float(correct) / float(maxi(_items.size(), 1))))
	_bubble_label.text = "Latihan selesai! Kamu menjawab %d dari %d pesan dengan tepat." % [correct, _items.size()]
	_avatar_slot.get_children().map(func(c): c.queue_free())
	_status.text = ""
	show_feedback(String(cfg.get("end_msg", "Ingat: jangan bagikan data pribadi, dan ceritakan ke orang dewasa yang kamu percaya.")), score >= 60)
	await wait_continue("Selesai")
	complete({"score": score, "correct": correct, "flags": flags})
