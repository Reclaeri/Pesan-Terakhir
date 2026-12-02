class_name Smartphone
extends Control
## Smartphone virtual: layar home, 6 aplikasi, notifikasi, dan data chat.

signal app_opened(app_id: String)
signal app_closed(app_id: String)
signal message_added(thread_id: String, msg: Dictionary)
signal thread_opened(thread_id: String)
signal reply_chosen(option: Dictionary)
signal browser_viewed(source_id: String)
signal browser_picked(source_id: String)
## Dikirim tiap pemain menekan Cari di Browser: kata kunci yang diketik dan apakah cukup relevan.
signal browser_searched(query: String, ok: bool)
signal photo_opened(photo_id: String)
## Dikirim saat pemain menekan Sensor pada informasi foto. key = "foto_id|label".
signal photo_censored(key: String)
signal contact_opened(key: String)
signal setting_changed(name: String, value: Variant)
signal report_sent(action_id: String)
## Dikirim saat pemain berhasil mengirim pesan ketikan sendiri. Isi: hasil TextCheck + "text" + "tries".
signal typed_sent(result: Dictionary)
## Dikirim saat pemain melakukan tindakan di aplikasi (mis. blokir, simpan bukti): id tindakan.
signal action_done(action_id: String)

const APPS := ["chat", "gallery", "browser", "contacts", "settings", "report", "notes", "footprint", "docs", "book"]
const APP_INFO := {
	"chat": {"name": "Chat", "icon_path": "res://assets/smartphone/ikon/app_chat.png", "scene": "res://scenes/apps/chat/chat_app.tscn"},
	"gallery": {"name": "Gallery", "icon_path": "res://assets/smartphone/ikon/app_gallery.png", "scene": "res://scenes/apps/gallery/gallery_app.tscn"},
	"browser": {"name": "Browser", "icon_path": "res://assets/smartphone/ikon/app_browser.png", "scene": "res://scenes/apps/browser/browser_app.tscn"},
	"contacts": {"name": "Contacts", "icon_path": "res://assets/smartphone/ikon/app_contacts.png", "scene": "res://scenes/apps/contacts/contacts_app.tscn"},
	"settings": {"name": "Settings", "icon_path": "res://assets/smartphone/ikon/app_settings.png", "scene": "res://scenes/apps/settings/settings_app.tscn"},
	"report": {"name": "REPORT", "icon_path": "res://assets/smartphone/ikon/app_report.png", "scene": "res://scenes/apps/reports/report_app.tscn"},
	"notes": {"name": "Notes", "icon_path": "res://assets/ui/kit/app_notes.png", "scene": "res://scenes/apps/notes/notes_app.tscn"},
	"footprint": {"name": "Jejak", "icon_path": "res://assets/ui/kit/app_jejak.png", "scene": "res://scenes/apps/digital_footprint/footprint_app.tscn"},
	"docs": {"name": "Dokumen", "icon_path": "res://assets/smartphone/ikon/app_docs.png", "scene": "res://scenes/apps/documents/docs_app.tscn"},
	"book": {"name": "Buku", "icon_path": "res://assets/smartphone/ikon/app_book.png", "scene": "res://scenes/apps/digital_book/book_app.tscn"},
}
const ROLES := {
	"raka": "Kamu",
	"naya": "Teman sekelas yang ramah",
	"dito": "Si pelawak kelas",
	"bima": "Teman sekelas yang pendiam",
	"caca": "Si pembawa kabar",
	"bu_rani": "Wali kelas 5",
}

var screen: Control
var app_layer: Control
var home: Control
var current_app: PhoneApp = null
var current_app_id: String = ""

var threads: Dictionary = {}
var thread_order: Array = []
var pending_options: Array = []
var pending_thread: String = ""
var pending_prompt: String = ""
## Permintaan mengetik pesan sendiri: {"thread","prompt","rule","tries"}. Kosong jika tidak ada.
var pending_typed: Dictionary = {}
## Draft pesan per percakapan (belum dikirim): thread_id -> teks.
var drafts: Dictionary = {}

var browser_data: Dictionary = {}
var browser_viewed_ids: Array = []
var gallery_data: Dictionary = {}
## Informasi foto yang sudah disensor: key "foto_id|label" -> true.
var censored: Dictionary = {}
var report_actions: Array = []
var report_done: Array = []

var _icon_cells: Dictionary = {}
var _badge_nodes: Dictionary = {}
var _rings: Dictionary = {}
var _markers: Dictionary = {}
var _icon_buttons: Dictionary = {}
var _toast: Control = null
var _clock_label: Label
var _status_clock: Label
var _minute: int = 9 * 60 + 40


func _ready() -> void:
	set_anchors_preset(Control.PRESET_TOP_LEFT)
	size = Vector2(941, 1672)
	custom_minimum_size = size
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	screen = Control.new()
	screen.position = Vector2(108, 87)
	screen.size = Vector2(725, 1491)
	screen.clip_contents = true
	add_child(screen)
	var wp := UIKit.tex_rect(UIKit.load_tex("res://assets/smartphone/wallpaper_smartphone.png"), TextureRect.STRETCH_KEEP_ASPECT_COVERED)
	UIKit.full_rect(wp)
	screen.add_child(wp)
	_build_home()
	app_layer = Control.new()
	app_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	UIKit.full_rect(app_layer)
	screen.add_child(app_layer)
	_build_status_bar()
	_build_home_bar()
	var frame := UIKit.tex_rect(UIKit.load_tex("res://assets/smartphone/frame_smartphone.png"), TextureRect.STRETCH_SCALE)
	UIKit.full_rect(frame)
	add_child(frame)
	refresh_badges()


# ------------------------------------------------------------------ UI dasar
func _build_status_bar() -> void:
	var bar := ColorRect.new()
	bar.color = Color(UIKit.BLUE_DARK, 0.96)
	bar.size = Vector2(725, 56)
	bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	screen.add_child(bar)
	_status_clock = UIKit.label("09:40", 28, Color.WHITE)
	_status_clock.position = Vector2(70, 8)
	_status_clock.size = Vector2(200, 40)
	bar.add_child(_status_clock)
	var batt := UIKit.label("Baterai 87%", 24, Color.WHITE, HORIZONTAL_ALIGNMENT_RIGHT)
	batt.position = Vector2(420, 10)
	batt.size = Vector2(240, 40)
	bar.add_child(batt)


func _build_home_bar() -> void:
	var b := Button.new()
	b.flat = true
	b.focus_mode = Control.FOCUS_NONE
	b.position = Vector2(205, 1440)
	b.size = Vector2(315, 51)
	b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	b.pressed.connect(func(): go_home())
	screen.add_child(b)
	var pill := Panel.new()
	pill.add_theme_stylebox_override("panel", UIKit.box(Color(UIKit.INK, 0.55), 8))
	pill.position = Vector2(65, 20)
	pill.size = Vector2(185, 12)
	pill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(pill)


func _build_home() -> void:
	home = Control.new()
	home.mouse_filter = Control.MOUSE_FILTER_IGNORE
	UIKit.full_rect(home)
	screen.add_child(home)
	var card := Panel.new()
	card.add_theme_stylebox_override("panel", UIKit.box(Color(1, 1, 1, 0.82), 32, Color(1, 1, 1, 0.9), 3))
	card.position = Vector2(40, 100)
	card.size = Vector2(645, 150)
	card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	home.add_child(card)
	var hi := UIKit.label("Halo, Raka!", 46, UIKit.BLUE_DARK)
	hi.position = Vector2(30, 14)
	hi.size = Vector2(580, 60)
	card.add_child(hi)
	var sub := UIKit.label("Grup: KELAS 5 CERIA", 30, UIKit.INK)
	sub.position = Vector2(30, 82)
	sub.size = Vector2(580, 50)
	card.add_child(sub)
	var grid := GridContainer.new()
	grid.columns = 3
	grid.position = Vector2(35, 290)
	grid.add_theme_constant_override("h_separation", 10)
	grid.add_theme_constant_override("v_separation", 12)
	home.add_child(grid)
	for id in APPS:
		var cell := _make_icon(id)
		grid.add_child(cell)
		cell.visible = is_app_unlocked(id)
		_icon_cells[id] = cell
	var clock_card := Panel.new()
	clock_card.add_theme_stylebox_override("panel", UIKit.box(Color(1, 1, 1, 0.78), 36, Color(1, 1, 1, 0.9), 3))
	clock_card.position = Vector2(40, 1280)
	clock_card.size = Vector2(645, 150)
	clock_card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	home.add_child(clock_card)
	_clock_label = UIKit.label("09:40", 76, UIKit.BLUE_DARK, HORIZONTAL_ALIGNMENT_CENTER)
	_clock_label.position = Vector2(0, 8)
	_clock_label.size = Vector2(645, 90)
	clock_card.add_child(_clock_label)
	var d := UIKit.label("Hari ini, Senin", 34, UIKit.INK, HORIZONTAL_ALIGNMENT_CENTER)
	d.position = Vector2(0, 95)
	d.size = Vector2(645, 50)
	clock_card.add_child(d)


## Aplikasi Dokumen dan Buku terbuka mengikuti perkembangan cerita.
func is_app_unlocked(id: String) -> bool:
	if id == "docs":
		return LevelManager.current_level >= 5 or LevelManager.is_completed(5)
	if id == "book":
		return LevelManager.current_level >= 2 or LevelManager.is_completed(1)
	return true


func _make_icon(id: String) -> Control:
	var info: Dictionary = APP_INFO[id]
	var cell := Control.new()
	cell.custom_minimum_size = Vector2(205, 235)
	var ring := Panel.new()
	ring.add_theme_stylebox_override("panel", UIKit.box(Color(0, 0, 0, 0), 44, UIKit.YELLOW, 10))
	ring.position = Vector2(8, -10)
	ring.size = Vector2(190, 190)
	ring.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ring.visible = false
	cell.add_child(ring)
	_rings[id] = ring
	var btn := TextureButton.new()
	var icon_path := String(info.get("icon_path", "res://assets/smartphone/ikon/%s.png" % String(info.get("icon", ""))))
	btn.texture_normal = UIKit.load_tex(icon_path)
	btn.ignore_texture_size = true
	btn.stretch_mode = TextureButton.STRETCH_KEEP_ASPECT_CENTERED
	btn.focus_mode = Control.FOCUS_NONE
	btn.position = Vector2(17, 0)
	btn.size = Vector2(170, 170)
	btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	btn.pressed.connect(func(): open_app(id))
	UIKit.juice(btn)
	cell.add_child(btn)
	# Ikon cadangan jika file ikon belum ada (mis. ikon_notes): kotak berwarna dengan huruf pertama.
	if btn.texture_normal == null:
		var fb := Panel.new()
		fb.add_theme_stylebox_override("panel", UIKit.box(UIKit.YELLOW, 40, Color.WHITE, 6))
		fb.position = Vector2(17, 0)
		fb.size = Vector2(170, 170)
		fb.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		fb.gui_input.connect(func(ev: InputEvent):
			if ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT:
				open_app(id)
		)
		var fl := UIKit.label(String(info["name"]).substr(0, 1), 90, UIKit.INK, HORIZONTAL_ALIGNMENT_CENTER)
		fl.size = Vector2(170, 170)
		fl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		fl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		fb.add_child(fl)
		cell.add_child(fb)
	_icon_buttons[id] = btn
	var l := UIKit.label(String(info["name"]), 30, UIKit.INK, HORIZONTAL_ALIGNMENT_CENTER)
	l.position = Vector2(0, 178)
	l.size = Vector2(205, 44)
	cell.add_child(l)
	var badge := Panel.new()
	badge.add_theme_stylebox_override("panel", UIKit.box(UIKit.RED, 25, Color.WHITE, 4))
	badge.position = Vector2(135, -14)
	badge.size = Vector2(56, 56)
	badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	badge.visible = false
	var bl := UIKit.label("1", 30, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER)
	bl.size = Vector2(56, 50)
	bl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	badge.add_child(bl)
	cell.add_child(badge)
	_badge_nodes[id] = {"panel": badge, "label": bl}
	# Penanda misi: titik kuning "!" di sudut kiri atas ikon aplikasi yang dibutuhkan.
	var mk := Panel.new()
	mk.add_theme_stylebox_override("panel", UIKit.box(UIKit.YELLOW, 24, Color.WHITE, 4))
	mk.position = Vector2(-4, -14)
	mk.size = Vector2(52, 52)
	mk.mouse_filter = Control.MOUSE_FILTER_IGNORE
	mk.visible = false
	var ml := UIKit.label("!", 30, UIKit.INK, HORIZONTAL_ALIGNMENT_CENTER)
	ml.size = Vector2(52, 48)
	ml.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	mk.add_child(ml)
	cell.add_child(mk)
	_markers[id] = mk
	return cell


func refresh_badges() -> void:
	var unread := 0
	for id in threads:
		unread += int(threads[id]["unread"])
	for id in APPS:
		var n := _badge_nodes[id] as Dictionary
		var vis := false
		var txt := ""
		if id == "chat":
			if unread > 0:
				vis = true
				txt = str(unread)
			elif pending_thread != "":
				vis = true
				txt = "!"
		n["panel"].visible = vis
		n["label"].text = txt


func highlight_app(id: String) -> void:
	clear_highlight()
	if _rings.has(id):
		var ring: Panel = _rings[id]
		ring.visible = true
		var t := ring.create_tween().set_loops()
		t.tween_property(ring, "modulate:a", 0.25, 0.5)
		t.tween_property(ring, "modulate:a", 1.0, 0.5)
		ring.set_meta("tw", t)
	if _markers.has(id):
		(_markers[id] as Control).visible = true
	if _icon_buttons.has(id):
		var b: TextureButton = _icon_buttons[id]
		var bt := b.create_tween().set_loops()
		bt.tween_property(b, "position:y", -14.0, 0.32).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
		bt.tween_property(b, "position:y", 0.0, 0.32).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
		bt.tween_interval(0.5)
		b.set_meta("bounce", bt)


func clear_highlight() -> void:
	for id in _rings:
		var ring: Panel = _rings[id]
		if ring.has_meta("tw"):
			var t: Tween = ring.get_meta("tw")
			if t:
				t.kill()
			ring.remove_meta("tw")
		ring.visible = false
		ring.modulate.a = 1.0
	for id in _markers:
		(_markers[id] as Control).visible = false
	for id in _icon_buttons:
		var b: TextureButton = _icon_buttons[id]
		if b.has_meta("bounce"):
			var bt: Tween = b.get_meta("bounce")
			if bt:
				bt.kill()
			b.remove_meta("bounce")
		b.position.y = 0.0


# ------------------------------------------------------------------ aplikasi
func open_app(id: String, args: Dictionary = {}) -> void:
	if not APP_INFO.has(id) or not is_app_unlocked(id):
		return
	if current_app_id == id and current_app != null:
		if args.has("thread") and id == "chat":
			(current_app as ChatApp).open_thread(String(args["thread"]))
		return
	_close_current(false)
	var scene: PackedScene = load(String(APP_INFO[id]["scene"]))
	var app: PhoneApp = scene.instantiate()
	app.phone = self
	app.open_args = args
	current_app = app
	current_app_id = id
	app_layer.add_child(app)
	AudioManager.play_sfx("app_open")
	home.visible = false
	app.position.x = 120.0
	app.modulate.a = 0.0
	var t := app.create_tween().set_parallel(true)
	t.tween_property(app, "position:x", 0.0, 0.18)
	t.tween_property(app, "modulate:a", 1.0, 0.18)
	refresh_badges()
	app_opened.emit(id)


func _close_current(show_home: bool) -> void:
	if current_app == null:
		return
	var id := current_app_id
	app_layer.remove_child(current_app)
	current_app.queue_free()
	current_app = null
	current_app_id = ""
	home.visible = true if show_home else home.visible
	if show_home:
		UIKit.fade_in(home, 0.18)
	refresh_badges()
	app_closed.emit(id)


func go_home() -> void:
	if current_app == null:
		return
	_close_current(true)


func back() -> void:
	if current_app != null and current_app.on_back():
		return
	go_home()


func wait_for_app(id: String) -> void:
	while current_app_id != id:
		await app_opened


func wait(sec: float) -> void:
	await get_tree().create_timer(sec, false).timeout


# ------------------------------------------------------------------ chat data
func reset_chat() -> void:
	threads = {}
	drafts = {}
	thread_order = []
	pending_options = []
	pending_thread = ""
	pending_typed = {}
	if current_app_id == "chat":
		go_home()
	refresh_badges()


func add_thread(id: String, display_name: String, avatar_key: String, group: bool = false) -> void:
	if threads.has(id):
		return
	threads[id] = {"id": id, "name": display_name, "avatar": avatar_key, "group": group, "messages": [], "unread": 0}
	thread_order.append(id)


func ensure_dm(key: String) -> String:
	var id := "dm_" + key
	add_thread(id, DialogueManager.name_of(key), key, false)
	return id


func _stamp() -> String:
	_minute += 1
	var s := "%02d:%02d" % [(_minute / 60) % 24, _minute % 60]
	if _status_clock:
		_status_clock.text = s
		_clock_label.text = s
	return s


func _chat_showing(thread_id: String) -> bool:
	return current_app_id == "chat" and (current_app as ChatApp).current_thread == thread_id


## Tambahkan pesan. from_key: "raka" = pesan keluar. "sistem" = pemisah tengah.
func post(thread_id: String, from_key: String, text: String = "", sticker: String = "") -> void:
	if not threads.has(thread_id):
		return
	var msg := {"from": from_key, "text": text, "sticker": sticker, "time": _stamp(), "out": from_key == "raka"}
	var th: Dictionary = threads[thread_id]
	th["messages"].append(msg)
	# Status baca: pesan keluar ditandai "Sudah dibaca" begitu ada balasan dari teman.
	if not msg["out"] and from_key != "sistem":
		for old in th["messages"]:
			if bool(old.get("out", false)):
				old["read"] = true
	var showing := _chat_showing(thread_id)
	if showing:
		(current_app as ChatApp).append_message(msg, true)
		AudioManager.play_sfx("sent" if msg["out"] else "notif")
	elif not msg["out"] and from_key != "sistem":
		th["unread"] = int(th["unread"]) + 1
		var body := text if text != "" else "mengirim stiker"
		notify(String(th["name"]) if th["group"] else DialogueManager.name_of(from_key), (DialogueManager.name_of(from_key) + ": " if th["group"] else "") + body, "chat", from_key, thread_id)
	if current_app_id == "chat" and not showing:
		(current_app as ChatApp).refresh_list()
	refresh_badges()
	message_added.emit(thread_id, msg)


## items: [[from, text], [from, text, sticker], ...] dengan indikator mengetik.
func post_seq(thread_id: String, items: Array, typing_time: float = 0.9) -> void:
	for it in items:
		var from_key := String(it[0])
		var text := String(it[1]) if it.size() > 1 else ""
		var sticker := String(it[2]) if it.size() > 2 else ""
		if from_key != "sistem" and from_key != "raka":
			if _chat_showing(thread_id):
				(current_app as ChatApp).show_typing(DialogueManager.name_of(from_key))
			await wait(typing_time + minf(1.2, text.length() / 90.0))
			if not is_inside_tree():
				return
			if _chat_showing(thread_id):
				(current_app as ChatApp).hide_typing()
		else:
			await wait(0.35)
			if not is_inside_tree():
				return
		post(thread_id, from_key, text, sticker)


## Minta pemain memilih balasan di Chat. options: [{"id","text","sticker"?, ...}]
func request_reply(thread_id: String, options: Array, prompt: String = "Pilih balasanmu:") -> Dictionary:
	pending_thread = thread_id
	pending_options = options
	pending_prompt = prompt
	refresh_badges()
	if _chat_showing(thread_id):
		(current_app as ChatApp).show_options()
	var opt: Dictionary = await reply_chosen
	return opt


## Minta pemain MENGETIK pesan sendiri di Chat. rule: lihat TextCheck. Mengembalikan hasil penilaian.
func request_typed(thread_id: String, prompt: String, rule: Dictionary) -> Dictionary:
	pending_typed = {"thread": thread_id, "prompt": prompt, "rule": rule, "tries": 0}
	pending_thread = thread_id
	pending_options = []
	refresh_badges()
	if _chat_showing(thread_id):
		(current_app as ChatApp).show_options()
	var res: Dictionary = await typed_sent
	return res


## Dipanggil ChatApp saat pemain menekan Kirim. Pesan baru benar-benar dikirim bila lolos pemeriksaan.
func submit_typed(text: String) -> void:
	if pending_typed.is_empty():
		return
	var th: String = String(pending_typed["thread"])
	var rule: Dictionary = pending_typed["rule"]
	var res: Dictionary = TextCheck.evaluate(text, rule)
	if not bool(res["ok"]):
		pending_typed["tries"] = int(pending_typed["tries"]) + 1
		var msg: String = TextCheck.feedback(res)
		var example: String = String(rule.get("example", ""))
		var give_example: bool = int(pending_typed["tries"]) >= 3 and example != ""
		if give_example:
			msg += " Contoh kalimat sudah dimasukkan ke kolom ketik. Kamu boleh mengubahnya."
		AudioManager.play_sfx("wrong")
		if _chat_showing(th):
			(current_app as ChatApp).show_typed_feedback(msg, false, example if give_example else "")
		return
	var tries: int = int(pending_typed["tries"]) + 1
	res["text"] = text.strip_edges()
	res["tries"] = tries
	var used_example := tries > 3
	res["used_example"] = used_example
	if used_example:
		res["score"] = 80
	else:
		res["score"] = clampi(int(res["score"]) - 20 * (tries - 1), 40, 100)
	pending_typed = {}
	pending_thread = ""
	drafts[th] = ""
	refresh_badges()
	post(th, "raka", String(res["text"]))
	GameManager.record_footprint(LevelManager.current_level, "Pesan yang dikirim", String(res["text"]), 0)
	if _chat_showing(th):
		(current_app as ChatApp).show_options()
	typed_sent.emit(res)


func choose_reply(opt: Dictionary) -> void:
	var th := pending_thread
	pending_options = []
	pending_thread = ""
	refresh_badges()
	post(th, "raka", String(opt.get("text", "")), String(opt.get("sticker", "")))
	reply_chosen.emit(opt)


# ------------------------------------------------------------------ notifikasi
func notify(title: String, body: String, app_id: String = "chat", from_key: String = "", thread_id: String = "") -> void:
	AudioManager.play_sfx("notif")
	if _toast:
		_toast.queue_free()
	var p := Panel.new()
	p.add_theme_stylebox_override("panel", UIKit.box(Color.WHITE, 30, UIKit.BLUE, 4, true))
	p.size = Vector2(665, 118)
	p.position = Vector2(30, -150)
	p.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	screen.add_child(p)
	_toast = p
	var x := 20
	if from_key != "" and DialogueManager.avatar_texture(from_key) != null:
		var av := UIKit.avatar(from_key, 78)
		av.position = Vector2(16, 20)
		p.add_child(av)
		x = 110
	var tl := UIKit.label(title, 30, UIKit.BLUE_DARK)
	tl.position = Vector2(x, 12)
	tl.size = Vector2(640 - x, 42)
	tl.clip_text = true
	p.add_child(tl)
	var bl := UIKit.label(body, 26, UIKit.INK)
	bl.position = Vector2(x, 58)
	bl.size = Vector2(640 - x, 40)
	bl.clip_text = true
	p.add_child(bl)
	p.gui_input.connect(func(ev: InputEvent):
		if ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT:
			if is_instance_valid(p):
				p.queue_free()
			var args := {}
			if thread_id != "":
				args["thread"] = thread_id
			open_app(app_id, args)
	)
	var t := p.create_tween()
	t.tween_property(p, "position:y", 70.0, 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	t.tween_interval(3.2)
	t.tween_property(p, "position:y", -150.0, 0.25)
	t.tween_callback(func():
		if is_instance_valid(p):
			p.queue_free()
	)


# ------------------------------------------------------------------ konfigurasi konten
func configure_browser(data: Dictionary) -> void:
	browser_data = data
	browser_viewed_ids = []


func configure_gallery(data: Dictionary) -> void:
	gallery_data = data
	censored = {}


func set_report_actions(actions: Array) -> void:
	report_actions = actions
	report_done = []
