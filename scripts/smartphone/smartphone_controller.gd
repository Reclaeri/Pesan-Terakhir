class_name Smartphone
extends Control
const ProfanityFilter = preload("res://scripts/managers/profanity_filter.gd")
## Smartphone virtual: layar home, 6 aplikasi, notifikasi, dan data chat.

signal app_opened(app_id: String)
signal app_closed(app_id: String)
signal message_added(thread_id: String, msg: Dictionary)
signal thread_opened(thread_id: String)
signal reply_chosen(option: Dictionary)
signal browser_viewed(source_id: String)
signal browser_picked(source_id: String)
## Dikirim saat sebuah sumber di Browser sudah cukup diperiksa (minimal beberapa kriteria dibuka).
signal browser_examined(source_id: String)
## Dikirim tiap pemain membandingkan dua sumber dan memilih yang lebih tepercaya. correct: pilihannya benar.
signal browser_compared(a: String, b: String, correct: bool)
## Dikirim saat jumlah bukti penyelidikan berubah (lihat add_evidence).
signal evidence_changed(count: int, total: int)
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
## Dikirim saat aktivitas level di dalam aplikasi (mis. Group Rescue di Chat) selesai. Isi: hasil aktivitas.
signal activity_done(result: Dictionary)


var screen: Control
var app_layer: Control
var home: HomeScreen
var status_bar: StatusBar
var nav_bar: NavigationBar
var _notif_panel: NotificationPanel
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
## Aktivitas level yang sedang berjalan di dalam aplikasi: {"kind","app","thread","cfg","state"}. Kosong jika tidak ada.
## Status aktivitas disimpan di sini (bukan di UI) agar tetap utuh saat aplikasi ditutup dan dibuka lagi.
var pending_activity: Dictionary = {}

var browser_data: Dictionary = {}
var browser_viewed_ids: Array = []
## Kriteria yang sudah diperiksa per sumber: id sumber -> [kunci kriteria].
var browser_revealed: Dictionary = {}
## Sumber yang sudah cukup diperiksa (id sumber).
var browser_examined_ids: Array = []
## Pasangan sumber yang sudah dibandingkan dengan benar: "idA|idB" (urut abjad).
var browser_compare_ok: Array = []
var browser_compare_wrong: int = 0
## Bukti penyelidikan (Level 1 dan 6): id -> label. evidence_total 0 = penghitung bukti disembunyikan.
var evidence_total: int = 0
var evidence_found: Dictionary = {}
var _evidence_badge: Panel = null
var _evidence_label: Label = null
var gallery_data: Dictionary = {}
## Informasi foto yang sudah disensor: key "foto_id|label" -> true.
var censored: Dictionary = {}
var report_actions: Array = []
var report_done: Array = []

var _toast: Control = null


func _ready() -> void:
	SmartphoneManager.attach(self)
	NotificationManager.reset()
	NotificationManager.notification_requested.connect(_show_toast)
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
	home = (load("res://scenes/smartphone/home_screen.tscn") as PackedScene).instantiate()
	home.app_pressed.connect(func(id: String): open_app(id))
	screen.add_child(home)
	app_layer = Control.new()
	app_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	UIKit.full_rect(app_layer)
	screen.add_child(app_layer)
	status_bar = (load("res://scenes/smartphone/status_bar.tscn") as PackedScene).instantiate()
	status_bar.tapped.connect(_toggle_notification_panel)
	screen.add_child(status_bar)
	nav_bar = (load("res://scenes/smartphone/navigation_bar.tscn") as PackedScene).instantiate()
	nav_bar.home_pressed.connect(go_home)
	nav_bar.app_selected.connect(func(id: String): open_app(id))
	screen.add_child(nav_bar)
	var frame := UIKit.tex_rect(UIKit.load_tex("res://assets/smartphone/frame_smartphone.png"), TextureRect.STRETCH_SCALE)
	UIKit.full_rect(frame)
	add_child(frame)
	refresh_badges()


# ------------------------------------------------------------------ UI dasar
func _exit_tree() -> void:
	SmartphoneManager.detach(self)
	if NotificationManager.notification_requested.is_connected(_show_toast):
		NotificationManager.notification_requested.disconnect(_show_toast)


func is_app_unlocked(id: String) -> bool:
	return AppManager.is_unlocked(id)


func refresh_badges() -> void:
	if home == null:
		return
	var unread := 0
	for id in threads:
		unread += int(threads[id]["unread"])
	home.refresh_badges(unread, pending_thread != "")


func highlight_app(id: String) -> void:
	home.highlight_app(id)


func clear_highlight() -> void:
	home.clear_highlight()


func _toggle_notification_panel() -> void:
	if _notif_panel != null and is_instance_valid(_notif_panel):
		_notif_panel.close()
		return
	AudioManager.play_sfx("click")
	_notif_panel = (load("res://scenes/smartphone/notification_panel.tscn") as PackedScene).instantiate()
	_notif_panel.closed.connect(func(): _notif_panel = null)
	screen.add_child(_notif_panel)
	screen.move_child(status_bar, screen.get_child_count() - 1)


# ------------------------------------------------------------------ aplikasi
func open_app(id: String, args: Dictionary = {}) -> void:
	if not AppManager.has_app(id) or not AppManager.is_unlocked(id):
		return
	if current_app_id == id and current_app != null:
		if args.has("thread") and id == "chat":
			(current_app as ChatApp).open_thread(String(args["thread"]))
		return
	_close_current(false)
	var scene: PackedScene = load(String(AppManager.APP_INFO[id]["scene"]))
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
	SmartphoneManager.push_recent(id)
	refresh_badges()
	app_opened.emit(id)


func _close_current(show_home: bool) -> void:
	if current_app == null:
		return
	var id := current_app_id
	var app := current_app
	current_app = null
	current_app_id = ""
	if show_home:
		app.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var t := app.create_tween().set_parallel(true)
		t.tween_property(app, "position:x", 90.0, 0.14)
		t.tween_property(app, "modulate:a", 0.0, 0.14)
		t.chain().tween_callback(app.queue_free)
		home.visible = true
		UIKit.fade_in(home, 0.18)
	else:
		app_layer.remove_child(app)
		app.queue_free()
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
	pending_activity = {}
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
	return SmartphoneManager.tick()


func _chat_showing(thread_id: String) -> bool:
	return current_app_id == "chat" and (current_app as ChatApp).current_thread == thread_id


## Tambahkan pesan. from_key: "raka" = pesan keluar. "sistem" = pemisah tengah.
## meta (opsional): data tambahan pada pesan, mis. {"rid": "m2"} untuk pesan yang dinilai aktivitas Chat.
func post(thread_id: String, from_key: String, text: String = "", sticker: String = "", meta: Dictionary = {}) -> void:
	if not threads.has(thread_id):
		return
	var msg := {"from": from_key, "text": text, "sticker": sticker, "time": _stamp(), "out": from_key == "raka"}
	for k in meta:
		msg[k] = meta[k]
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


## items: [[from, text], [from, text, sticker], [from, text, sticker, meta], ...] dengan indikator mengetik.
func post_seq(thread_id: String, items: Array, typing_time: float = 0.9) -> void:
	for it in items:
		var from_key := String(it[0])
		var text := String(it[1]) if it.size() > 1 else ""
		var sticker := String(it[2]) if it.size() > 2 else ""
		var meta: Dictionary = it[3] if it.size() > 3 and typeof(it[3]) == TYPE_DICTIONARY else {}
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
		post(thread_id, from_key, text, sticker, meta)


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
## extra (opsional): {"mode": "rewrite", "draft": teks awal, "suggest": saran} untuk menulis ulang draf pesan.
func request_typed(thread_id: String, prompt: String, rule: Dictionary, extra: Dictionary = {}) -> Dictionary:
	pending_typed = {"thread": thread_id, "prompt": prompt, "rule": rule, "tries": 0}
	for k in extra:
		pending_typed[k] = extra[k]
	if String(extra.get("mode", "")) == "rewrite" and String(extra.get("draft", "")) != "" and String(drafts.get(thread_id, "")) == "":
		drafts[thread_id] = String(extra["draft"])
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
	var mode: String = String(pending_typed.get("mode", ""))
	# Kata kasar ditolak tanpa mengurangi skor/percobaan.
	if ProfanityFilter.contains(text):
		AudioManager.play_sfx("wrong")
		if _chat_showing(th):
			(current_app as ChatApp).show_typed_feedback(ProfanityFilter.PESAN, false)
		return
	if mode == "rewrite" and TextCheck.normalize(text) == TextCheck.normalize(String(pending_typed.get("draft", ""))):
		AudioManager.play_sfx("wrong")
		if _chat_showing(th):
			(current_app as ChatApp).show_typed_feedback("Pesanmu masih sama dengan draf awal. Ubah kata-katanya dulu sebelum dikirim.", false)
		return
	if mode == "rewrite" and float(rule.get("max_similarity", 1.0)) < 1.0 and TextCheck.similarity(text, String(pending_typed.get("draft", ""))) > float(rule["max_similarity"]):
		AudioManager.play_sfx("wrong")
		if _chat_showing(th):
			(current_app as ChatApp).show_typed_feedback("Pesanmu masih sangat mirip draf awal. Tulis ulang dengan kalimat baru, jangan hanya menambah satu kata.", false)
		return
	var res: Dictionary = TextCheck.evaluate(text, rule)
	if not bool(res["ok"]):
		pending_typed["tries"] = int(pending_typed["tries"]) + 1
		var msg: String = TextCheck.feedback(res)
		var example: String = String(rule.get("example", ""))
		var give_example: bool = int(pending_typed["tries"]) >= TextCheck.example_after() and example != ""
		if give_example:
			msg += " Contoh kalimat sudah dimasukkan ke kolom ketik. Kamu boleh mengubahnya."
		AudioManager.play_sfx("wrong")
		if _chat_showing(th):
			(current_app as ChatApp).show_typed_feedback(msg, false, example if give_example else "")
		return
	var tries: int = int(pending_typed["tries"]) + 1
	res["text"] = text.strip_edges()
	res["tries"] = tries
	var used_example := tries > TextCheck.example_after()
	res["used_example"] = used_example
	if mode == "rewrite":
		# Penilaian sama dengan Rewrite Message lama: 100 dikurangi 15 per percobaan yang belum lolos.
		res["tries"] = tries - 1
		res["used_example"] = false
		res["score"] = clampi(100 - 15 * (tries - 1), 40, 100)
	elif used_example:
		res["score"] = 80
	else:
		res["score"] = clampi(int(res["score"]) - 20 * (tries - 1), 40, 100)
	var comp: Variant = pending_typed.get("compose", null)
	if typeof(comp) == TYPE_DICTIONARY:
		res["score"] = clampi(int(res["score"]) - 10 * int(comp.get("mistakes", 0)), 40, 100)
	pending_typed = {}
	pending_thread = ""
	drafts[th] = ""
	refresh_badges()
	post(th, "raka", String(res["text"]))
	# Mode rewrite dicatat oleh level sebagai "Pesan klarifikasi" agar jejak digital tidak ganda.
	if mode != "rewrite":
		DigitalFootprintManager.record(LevelManager.current_level, "Pesan yang dikirim", String(res["text"]), 0)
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


# ------------------------------------------------------------------ aktivitas level di dalam aplikasi
## Mulai aktivitas level di aplikasi (kind: "rescue" di Chat, "privacy" di Gallery, "workspace" di Dokumen).
## Aplikasi menggambar UI-nya dari pending_activity, jadi aktivitas tetap utuh walau aplikasi ditutup lalu dibuka lagi.
## Mengembalikan hasil aktivitas saat aplikasi memanggil finish_activity().
func request_activity(kind: String, app_id: String, thread_id: String, cfg: Dictionary, state: Dictionary = {}) -> Dictionary:
	pending_activity = {"kind": kind, "app": app_id, "thread": thread_id, "cfg": cfg, "state": state}
	_refresh_activity_ui()
	var res: Dictionary = await activity_done
	return res


## Dipanggil aplikasi saat aktivitas selesai. Aman dipanggil dua kali (yang kedua diabaikan).
func finish_activity(result: Dictionary) -> void:
	if pending_activity.is_empty():
		return
	pending_activity = {}
	_refresh_activity_ui()
	activity_done.emit(result)


func is_activity(kind: String) -> bool:
	return not pending_activity.is_empty() and String(pending_activity.get("kind", "")) == kind


func _refresh_activity_ui() -> void:
	if current_app != null and is_instance_valid(current_app):
		current_app.refresh_activity()


# ------------------------------------------------------------------ notifikasi
func notify(title: String, body: String, app_id: String = "chat", from_key: String = "", thread_id: String = "") -> void:
	NotificationManager.push(title, body, app_id, from_key, thread_id)


func _show_toast(title: String, body: String, app_id: String, from_key: String, thread_id: String) -> void:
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


# ------------------------------------------------------------------ penghitung bukti penyelidikan
## Tampilkan penghitung "Bukti n/total" di bagian atas layar HP dan mulai dari nol.
func start_evidence(total: int) -> void:
	evidence_total = total
	evidence_found = {}
	_build_evidence_badge()
	_update_evidence_badge()
	evidence_changed.emit(0, total)


## Sembunyikan penghitung bukti dan hapus daftar bukti.
func clear_evidence() -> void:
	evidence_total = 0
	evidence_found = {}
	if _evidence_badge != null and is_instance_valid(_evidence_badge):
		_evidence_badge.queue_free()
	_evidence_badge = null
	_evidence_label = null


## Tambahkan satu bukti (sekali per id). Memunculkan animasi "+1 Bukti". Mengembalikan true bila bukti baru.
func add_evidence(id: String, label: String) -> bool:
	if evidence_total <= 0 or evidence_found.has(id):
		return false
	evidence_found[id] = label
	AudioManager.play_sfx("correct")
	_update_evidence_badge()
	_pop_evidence(label)
	evidence_changed.emit(evidence_found.size(), evidence_total)
	return true


func _build_evidence_badge() -> void:
	if _evidence_badge != null and is_instance_valid(_evidence_badge):
		return
	var p := Panel.new()
	p.add_theme_stylebox_override("panel", UIKit.box(Color("#FFF3C4"), 30, UIKit.YELLOW_DARK, 4, true))
	p.size = Vector2(190, 62)
	p.position = Vector2(525, 70)
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p.pivot_offset = p.size / 2.0
	screen.add_child(p)
	_evidence_label = UIKit.label("", 27, UIKit.INK, HORIZONTAL_ALIGNMENT_CENTER)
	_evidence_label.position = Vector2(0, 8)
	_evidence_label.size = Vector2(190, 46)
	p.add_child(_evidence_label)
	_evidence_badge = p
	screen.move_child(status_bar, screen.get_child_count() - 1)


func _update_evidence_badge() -> void:
	if _evidence_label == null or not is_instance_valid(_evidence_label):
		return
	_evidence_label.text = "Bukti %d/%d" % [evidence_found.size(), evidence_total]


func _pop_evidence(label: String) -> void:
	if _evidence_badge != null and is_instance_valid(_evidence_badge):
		var tb := _evidence_badge.create_tween()
		tb.tween_property(_evidence_badge, "scale", Vector2(1.25, 1.25), 0.12)
		tb.tween_property(_evidence_badge, "scale", Vector2.ONE, 0.18)
	var pl := Panel.new()
	pl.add_theme_stylebox_override("panel", UIKit.box(Color("#E6F8EE"), 24, UIKit.GREEN, 4, true))
	pl.size = Vector2(665, 84)
	pl.position = Vector2(30, 190)
	pl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	screen.add_child(pl)
	var tl := UIKit.label("+1 Bukti: " + label, 26, Color("#1F7A4D"), HORIZONTAL_ALIGNMENT_LEFT, true)
	tl.position = Vector2(20, 8)
	tl.size = Vector2(625, 70)
	pl.add_child(tl)
	screen.move_child(status_bar, screen.get_child_count() - 1)
	var t := pl.create_tween()
	t.tween_property(pl, "position:y", 170.0, 0.22).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	t.tween_interval(1.8)
	t.tween_property(pl, "modulate:a", 0.0, 0.3)
	t.tween_callback(func():
		if is_instance_valid(pl):
			pl.queue_free()
	)


# ------------------------------------------------------------------ konfigurasi konten
func configure_browser(data: Dictionary) -> void:
	browser_data = data
	browser_viewed_ids = []
	browser_revealed = {}
	browser_examined_ids = []
	browser_compare_ok = []
	browser_compare_wrong = 0


func configure_gallery(data: Dictionary) -> void:
	gallery_data = data
	censored = {}


func set_report_actions(actions: Array) -> void:
	report_actions = actions
	report_done = []
