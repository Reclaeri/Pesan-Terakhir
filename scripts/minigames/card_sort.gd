class_name CardSort
extends MiniGameBase
## Minigame kartu: seret (atau klik) kartu ke kategori yang tepat. Data dari JSON.

var cfg: Dictionary = {}
var _cards: Dictionary = {}
var _card_nodes: Dictionary = {}
var _zones: Dictionary = {}
var _cats: Dictionary = {}
var _placed: Dictionary = {}
var _fails: Dictionary = {}
var _selected: String = ""
var _remaining: int = 0
var _total: int = 0
var _left_label: Label
var _done: bool = false
## Kata untuk penghitung sisa kartu (mis. "Notifikasi").
var left_word: String = "Kartu"


## Override: path JSON.
func _data_path() -> String:
	return ""


## Id voice-over instruksi minigame ini (subclass boleh mengganti).
func _instruction_voice() -> String:
	return "vo_24"


func build() -> void:
	cfg = UIKit.read_json(_data_path())
	get_tree().create_timer(0.6).timeout.connect(func(): AudioManager.play_voice(_instruction_voice()))
	set_header(String(cfg.get("title", "")), String(cfg.get("instruction", "")))
	var cards: Array = cfg.get("cards", [])
	cards = cards.duplicate()
	cards.shuffle()
	_total = cards.size()
	_remaining = _total
	var tray_box := VBoxContainer.new()
	tray_box.position = Vector2(0, 0)
	tray_box.size = Vector2(640, 680)
	tray_box.add_theme_constant_override("separation", 8)
	content.add_child(tray_box)
	_left_label = UIKit.label("%s tersisa: %d" % [left_word, _remaining], 30, UIKit.BLUE_DARK)
	tray_box.add_child(_left_label)
	var sc := ScrollContainer.new()
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	sc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	tray_box.add_child(sc)
	var tray := VBoxContainer.new()
	tray.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tray.add_theme_constant_override("separation", 12)
	sc.add_child(tray)
	for c in cards:
		_cards[String(c["id"])] = c
		var n := DragCard.new()
		n.card_id = String(c["id"])
		n.text = String(c["text"])
		n.sorter = self
		n.custom_minimum_size = Vector2(600, 100)
		n.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		n.mouse_default_cursor_shape = Control.CURSOR_DRAG
		n.add_theme_stylebox_override("panel", _card_style(false))
		var l := UIKit.label(n.text, 27, UIKit.INK, HORIZONTAL_ALIGNMENT_LEFT, true)
		n.add_child(l)
		tray.add_child(n)
		_card_nodes[n.card_id] = n
	var cats: Array = cfg.get("categories", [])
	var grid := GridContainer.new()
	grid.columns = 2 if cats.size() >= 4 else 1
	grid.position = Vector2(680, 0)
	grid.size = Vector2(980, 680)
	grid.add_theme_constant_override("h_separation", 20)
	grid.add_theme_constant_override("v_separation", 20)
	content.add_child(grid)
	for cat in cats:
		_cats[String(cat["id"])] = cat
		var z := DropZone.new()
		z.cat_id = String(cat["id"])
		z.sorter = self
		z.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		z.size_flags_vertical = Control.SIZE_EXPAND_FILL
		z.custom_minimum_size = Vector2(480, 200)
		var col := Color(String(cat.get("color", "#4A90D9")))
		z.add_theme_stylebox_override("panel", UIKit.box(col.lightened(0.82), 28, col, 5, true))
		var v := VBoxContainer.new()
		v.add_theme_constant_override("separation", 4)
		v.mouse_filter = Control.MOUSE_FILTER_IGNORE
		z.add_child(v)
		v.add_child(UIKit.label(String(cat["name"]), 31, col.darkened(0.35)))
		v.add_child(UIKit.label(String(cat.get("desc", "")), 22, Color("#55657A"), HORIZONTAL_ALIGNMENT_LEFT, true))
		var chips := VBoxContainer.new()
		chips.add_theme_constant_override("separation", 3)
		chips.mouse_filter = Control.MOUSE_FILTER_IGNORE
		v.add_child(chips)
		z.chips = chips
		grid.add_child(z)
		_zones[z.cat_id] = z
	show_feedback("Tarik kartu ke kategori yang tepat. Kamu juga boleh klik kartu, lalu klik kategorinya.", true, false)


func _card_style(selected: bool) -> StyleBoxFlat:
	return UIKit.box(Color("#FFF3C4") if selected else Color.WHITE, 20, UIKit.YELLOW_DARK if selected else UIKit.BLUE_LIGHT, 4 if selected else 3, true)


func select_card(id: String) -> void:
	if _placed.has(id) or _done:
		return
	_selected = id
	for k in _card_nodes:
		if is_instance_valid(_card_nodes[k]):
			_card_nodes[k].add_theme_stylebox_override("panel", _card_style(k == id))


func zone_clicked(cat_id: String) -> void:
	if _selected != "":
		try_place(_selected, cat_id)


func try_place(card_id: String, cat_id: String) -> void:
	if _placed.has(card_id) or _done or not _cards.has(card_id):
		return
	var c: Dictionary = _cards[card_id]
	var node: Control = _card_nodes[card_id]
	if String(c["cat"]) == cat_id:
		_placed[card_id] = cat_id
		_selected = ""
		node.queue_free()
		var z: DropZone = _zones[cat_id]
		var chip := UIKit.label(String(c.get("short", String(c["text"]).left(44))), 22, UIKit.INK)
		chip.clip_text = true
		chip.custom_minimum_size = Vector2(420, 28)
		z.chips.add_child(chip)
		UIKit.pop_in(chip, 0.2)
		_remaining -= 1
		_left_label.text = "%s tersisa: %d" % [left_word, _remaining]
		show_feedback("Benar! " + String(c.get("why", "")), true)
		if _remaining == 0:
			_finish()
	else:
		_fails[card_id] = int(_fails.get(card_id, 0)) + 1
		UIKit.shake(node)
		var chosen: Dictionary = _cats.get(cat_id, {})
		var msg := "Belum tepat. " + String(chosen.get("name", "")) + " berarti: " + String(chosen.get("desc", "")) + " Coba pikirkan lagi kartunya."
		# Kartu boleh punya penjelasan sendiri mengapa kategori itu salah ("wrong").
		if String(c.get("wrong", "")) != "":
			msg = "Belum tepat. " + String(c["wrong"])
		if int(_fails[card_id]) >= 3:
			msg += " Petunjuk: kartu ini masuk ke \"" + String(_cats[String(c["cat"])]["name"]) + "\"."
		show_feedback(msg, false)


func _finish() -> void:
	_done = true
	var pts := 0.0
	var mistakes := 0
	for id in _cards:
		var f: int = int(_fails.get(id, 0))
		mistakes += f
		pts += 1.0 if f == 0 else (0.6 if f == 1 else 0.3)
	var score: int = int(round(100.0 * pts / float(maxi(_total, 1))))
	show_feedback("Hebat! Semua kartu sudah tepat. Skor minigame: %d" % score, true)
	await wait_continue("Selesai")
	complete({"score": score, "mistakes": mistakes})


class DragCard extends PanelContainer:
	var card_id: String = ""
	var text: String = ""
	var sorter: CardSort

	func _get_drag_data(_at: Vector2) -> Variant:
		sorter.select_card(card_id)
		var p := PanelContainer.new()
		p.add_theme_stylebox_override("panel", UIKit.box(UIKit.YELLOW, 18, UIKit.YELLOW_DARK, 3, true))
		var l := UIKit.label(text.left(70), 26, UIKit.INK, HORIZONTAL_ALIGNMENT_LEFT, true)
		l.custom_minimum_size = Vector2(420, 0)
		p.add_child(l)
		set_drag_preview(p)
		return {"card_id": card_id}

	func _gui_input(ev: InputEvent) -> void:
		if ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT:
			sorter.select_card(card_id)


class DropZone extends PanelContainer:
	var cat_id: String = ""
	var sorter: CardSort
	var chips: VBoxContainer

	func _can_drop_data(_at: Vector2, d: Variant) -> bool:
		return typeof(d) == TYPE_DICTIONARY and d.has("card_id")

	func _drop_data(_at: Vector2, d: Variant) -> void:
		sorter.try_place(String(d["card_id"]), cat_id)

	func _gui_input(ev: InputEvent) -> void:
		if ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT:
			AudioManager.play_sfx("click")
			sorter.zone_clicked(cat_id)
