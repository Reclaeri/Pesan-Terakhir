class_name NotificationRush
extends MiniGameBase
## NOTIFICATION RUSH (Prolog): pilah notifikasi yang masuk: baca dulu, nanti, atau abaikan.

var cfg: Dictionary = {}
var _cards: Dictionary = {}
var _items: Dictionary = {}
var _btns: Dictionary = {}
var _mistakes: int = 0
var _left: int = 0
var _left_label: Label


func build() -> void:
	cfg = UIKit.read_json("res://data/minigames/notification_rush.json")
	set_header(String(cfg.get("title", "Notification Rush")), String(cfg.get("instruction", "")))
	var items: Array = cfg.get("items", [])
	_left = items.size()
	_left_label = UIKit.label("Notifikasi tersisa: %d" % _left, 32, UIKit.PURPLE_DARK)
	_left_label.size = Vector2(1000, 44)
	content.add_child(_left_label)
	var grid := GridContainer.new()
	grid.columns = 2
	grid.position = Vector2(0, 58)
	grid.size = Vector2(1660, 620)
	grid.add_theme_constant_override("h_separation", 20)
	grid.add_theme_constant_override("v_separation", 14)
	content.add_child(grid)
	var i: int = 0
	for it in items:
		var id: String = String(it["id"])
		_items[id] = it
		var card := _make_card(it)
		grid.add_child(card)
		_cards[id] = card
		card.modulate.a = 0.0
		var tw := card.create_tween()
		tw.tween_interval(0.3 * i)
		tw.tween_property(card, "modulate:a", 1.0, 0.25)
		i += 1
	show_feedback(String(cfg.get("start_msg", "")), true, false)


func _make_card(it: Dictionary) -> Control:
	var id: String = String(it["id"])
	var card := Panel.new()
	card.custom_minimum_size = Vector2(820, 190)
	card.add_theme_stylebox_override("panel", UIKit.box(Color.WHITE, 26, Color("#B6BEFF"), 4, true))
	var av := UIKit.avatar(String(it.get("from", "")), 84)
	av.position = Vector2(16, 18)
	card.add_child(av)
	var tl := UIKit.label(String(it["title"]), 28, UIKit.PURPLE_DARK)
	tl.position = Vector2(114, 10)
	tl.size = Vector2(690, 38)
	tl.clip_text = true
	card.add_child(tl)
	var bl := UIKit.label(String(it["body"]), 24, UIKit.INK, HORIZONTAL_ALIGNMENT_LEFT, true)
	bl.position = Vector2(114, 48)
	bl.size = Vector2(690, 70)
	card.add_child(bl)
	var row := HBoxContainer.new()
	row.position = Vector2(114, 126)
	row.size = Vector2(690, 54)
	row.add_theme_constant_override("separation", 10)
	card.add_child(row)
	var list: Array = []
	for o in [["now", "Baca dulu", "green"], ["later", "Nanti saja", "soft"], ["ignore", "Abaikan", "red"]]:
		var b := UIKit.button(String(o[1]), String(o[2]), 24, Vector2(0, 54))
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var choice: String = String(o[0])
		b.pressed.connect(func(): _decide(id, choice))
		row.add_child(b)
		list.append(b)
	_btns[id] = list
	return card


func _decide(id: String, choice: String) -> void:
	var it: Dictionary = _items[id]
	var card: Panel = _cards[id]
	if choice == String(it["answer"]):
		card.add_theme_stylebox_override("panel", UIKit.box(Color("#E6F6EC"), 26, UIKit.GREEN, 5, true))
		for b in _btns[id]:
			(b as Button).disabled = true
		_left -= 1
		_left_label.text = "Notifikasi tersisa: %d" % _left
		show_feedback(String(it["why"]), true)
		DigitalFootprintManager.record(0, "Notifikasi", "Memilah notifikasi: %s" % String(it["title"]), 0)
		if _left <= 0:
			_finish()
	else:
		_mistakes += 1
		show_feedback(String(it["wrong"]), false)
		UIKit.shake(card)


func _finish() -> void:
	await get_tree().create_timer(0.6).timeout
	show_feedback("Semua notifikasi sudah kamu pilah. Mengelola notifikasi dengan tenang itu penting!", true, false)
	await wait_continue("Selesai")
	complete({"score": clampi(100 - 12 * _mistakes, 40, 100), "mistakes": _mistakes})
