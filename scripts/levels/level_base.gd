class_name LevelBase
extends Control
## Kerangka semua level: latar, panggung karakter, dialog, smartphone, HUD, jeda.

var level_id: int = 0
var data: Dictionary = {}
var bg: TextureRect
var stage: Stage
var phone: Smartphone
var spot: Spotlight
var dlg: DialogueBox
var overlay: Control
var tracker: MissionTracker
var task_panel: Control
var _pause: Control = null
var _finished: bool = false
var _relationship_panel: Panel
var _relationship_rows: Dictionary = {}


func get_level_id() -> int:
	return LevelManager.current_level


func _ready() -> void:
	level_id = get_level_id()
	data = UIKit.read_json("res://data/levels/level_%02d.json" % level_id)
	_build_scene()
	AudioManager.play_music(String(data.get("music", "gameplay")))
	GameManager.reset_level_flags(level_id)
	RelationshipManager.begin_level(level_id)
	GameManager.clear_level_history(level_id)
	await get_tree().process_frame
	await show_intro()
	await show_phone()
	await run()


## Override: alur level.
func run() -> void:
	pass


func _build_scene() -> void:
	UIKit.full_rect(self)
	mouse_filter = Control.MOUSE_FILTER_PASS
	bg = UIKit.background(String(data.get("background", "res://assets/backgrounds/bg_ruang_kelas.png")))
	add_child(bg)
	var veil := ColorRect.new()
	veil.color = Color(1, 1, 1, 0.12)
	veil.mouse_filter = Control.MOUSE_FILTER_IGNORE
	UIKit.full_rect(veil)
	add_child(veil)
	stage = Stage.new()
	add_child(stage)
	spot = Spotlight.new()
	add_child(spot)
	phone = load("res://scenes/smartphone/smartphone.tscn").instantiate()
	phone.visible = false
	add_child(phone)
	spot.target = phone
	phone.scale = Vector2(0.63, 0.63)
	phone.position = Vector2(1930, 12)
	# HUD
	var title: Panel = UIKit.header_pill(String(data.get("title", "")), 1000, 36, "ic_home")
	title.position = Vector2(40, 24)
	add_child(title)
	tracker = MissionTracker.new()
	tracker.position = Vector2(40, 120)
	tracker.hint_requested.connect(_on_task_hint)
	add_child(tracker)
	task_panel = tracker
	_build_relationship_panel()
	RelationshipManager.changed.connect(_on_relationship_changed)
	# Tombol Jeda: sengaja dipasang SEBELUM dialog & overlay (dan tanpa z_index) supaya
	# otomatis tertimpa jendela apa pun yang terbuka (intro level, minigame, pilihan, dsb.).
	var pb: Button = UIKit.icon_text_button("Jeda", "ic_pause", "yellow", 32, Vector2(170, 80))
	pb.position = Vector2(1060, 24)
	pb.size = Vector2(160, 80)
	pb.pressed.connect(open_pause)
	add_child(pb)
	dlg = DialogueBox.new()
	dlg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(dlg)
	dlg.line_started.connect(func(who: String): stage.focus(who))
	overlay = Control.new()
	overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	UIKit.full_rect(overlay)
	add_child(overlay)


const REL_W := 182.0
const REL_ROW_H := 90.0
const REL_BAR_W := 158.0
const REL_ORANGE := Color("#F29A3C")


func _rel_color(v: int) -> Color:
	if v >= 75:
		return UIKit.GREEN
	if v >= 60:
		return UIKit.BLUE
	if v >= 40:
		return UIKit.YELLOW
	if v >= 25:
		return REL_ORANGE
	return UIKit.RED


## Panel Hubungan: tiap tokoh satu kartu (nama, angka, bar berwarna, status).
## Warna bar: hijau = sangat akrab, biru = akrab, kuning = biasa, oranye = agak jauh, merah = perlu didekati.
func _build_relationship_panel() -> void:
	_relationship_panel = Panel.new()
	_relationship_panel.add_theme_stylebox_override("panel", UIKit.box(Color("#F5F3FF"), 26, Color("#8F9BF2"), 4, true))
	# Diletakkan di tepi kanan panggung (dekat smartphone) agar tidak menutupi karakter di sisi kiri.
	_relationship_panel.position = Vector2(1046, 300)
	_relationship_panel.size = Vector2(206, 560)
	_relationship_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_relationship_panel)
	var title := UIKit.label("Hubungan", 28, UIKit.BLUE_DARK, HORIZONTAL_ALIGNMENT_CENTER)
	title.position = Vector2(0, 8)
	title.size = Vector2(206, 40)
	_relationship_panel.add_child(title)
	var y := 54.0
	for who in RelationshipManager.CHARS:
		var row := Panel.new()
		row.add_theme_stylebox_override("panel", UIKit.box(Color.WHITE, 16, Color("#C9CFFF"), 2))
		row.position = Vector2(12, y)
		row.size = Vector2(REL_W, REL_ROW_H)
		row.pivot_offset = row.size / 2.0
		row.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_relationship_panel.add_child(row)
		var nm := UIKit.label(String(RelationshipManager.NAMES[who]), 28, UIKit.INK, HORIZONTAL_ALIGNMENT_LEFT)
		nm.position = Vector2(12, 4)
		nm.size = Vector2(112, 36)
		row.add_child(nm)
		var val := UIKit.label("", 28, UIKit.BLUE_DARK, HORIZONTAL_ALIGNMENT_RIGHT)
		val.position = Vector2(112, 4)
		val.size = Vector2(58, 36)
		row.add_child(val)
		var track := Panel.new()
		track.add_theme_stylebox_override("panel", UIKit.box(Color("#E6E9FB"), 7))
		track.position = Vector2(12, 42)
		track.size = Vector2(REL_BAR_W, 14)
		track.mouse_filter = Control.MOUSE_FILTER_IGNORE
		row.add_child(track)
		var fill := Panel.new()
		fill.position = Vector2(12, 42)
		fill.size = Vector2(14, 14)
		fill.mouse_filter = Control.MOUSE_FILTER_IGNORE
		row.add_child(fill)
		var st := Label.new()
		st.add_theme_font_size_override("font_size", 22)
		st.add_theme_color_override("font_color", UIKit.INK)
		st.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		st.position = Vector2(12, 58)
		st.size = Vector2(REL_BAR_W, 28)
		st.mouse_filter = Control.MOUSE_FILTER_IGNORE
		row.add_child(st)
		_relationship_rows[String(who)] = {"row": row, "value": val, "fill": fill, "status": st}
		y += REL_ROW_H + 8.0
	_refresh_relationships(false)


func _refresh_relationships(animate: bool = false) -> void:
	for who in _relationship_rows:
		var r: Dictionary = _relationship_rows[who]
		var v: int = RelationshipManager.value_of(String(who))
		var val_label: Label = r["value"]
		var status_label: Label = r["status"]
		var fill: Panel = r["fill"]
		val_label.text = str(v)
		status_label.text = RelationshipManager.label_of(String(who))
		fill.add_theme_stylebox_override("panel", UIKit.box(_rel_color(v), 7))
		var w: float = maxf(REL_BAR_W * float(v) / 100.0, 14.0)
		if animate:
			var t := fill.create_tween()
			t.tween_property(fill, "size:x", w, 0.4).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		else:
			fill.size.x = w


func _on_relationship_changed(who: String, _value: int, delta: int) -> void:
	_refresh_relationships(true)
	if not _relationship_rows.has(who) or delta == 0:
		return
	var r: Dictionary = _relationship_rows[who]
	var row: Panel = r["row"]
	var up: bool = delta > 0
	var flash: Color = UIKit.GREEN if up else UIKit.RED
	row.add_theme_stylebox_override("panel", UIKit.box(Color("#F0FFF6") if up else Color("#FFF1F0"), 16, flash, 3))
	var tween := row.create_tween()
	tween.tween_property(row, "scale", Vector2(1.06, 1.06), 0.14)
	tween.tween_property(row, "scale", Vector2.ONE, 0.18)
	tween.tween_interval(0.6)
	tween.tween_callback(func(): row.add_theme_stylebox_override("panel", UIKit.box(Color.WHITE, 16, Color("#C9CFFF"), 2)))
	var pop := UIKit.label("%+d" % delta, 30, flash, HORIZONTAL_ALIGNMENT_RIGHT)
	pop.position = Vector2(row.position.x + REL_W - 72, row.position.y + 50)
	pop.size = Vector2(72, 36)
	_relationship_panel.add_child(pop)
	var pt := pop.create_tween().set_parallel(true)
	pt.tween_property(pop, "position:y", pop.position.y - 28.0, 0.9)
	pt.tween_property(pop, "modulate:a", 0.0, 0.5).set_delay(0.5)
	pt.chain().tween_callback(pop.queue_free)


func _unhandled_input(ev: InputEvent) -> void:
	if ev is InputEventKey and ev.pressed and not ev.echo and ev.keycode == KEY_ESCAPE and _pause == null:
		get_viewport().set_input_as_handled()
		open_pause()


func open_pause() -> void:
	if _pause != null or _finished:
		return
	AudioManager.play_sfx("click")
	var p: PauseMenu = load("res://scenes/ui/popups/pause_menu.tscn").instantiate()
	p.level_id = level_id
	_pause = p
	p.tree_exited.connect(func(): _pause = null)
	add_child(p)
	get_tree().paused = true


# ------------------------------------------------------------ alur
func say(lines: Array) -> void:
	await dlg.play(lines)


## Perbarui misi aktif. app_id: aplikasi yang dibutuhkan (untuk petunjuk), hint: teks petunjuk opsional.
func set_task(text: String, app_id: String = "", hint: String = "") -> void:
	tracker.set_step(text, app_id, hint)


## Tampilkan misi sampingan opsional di kartu misi ("Side Mission:"). Kosong = sembunyikan.
func set_side(text: String) -> void:
	tracker.set_side(text)


func _on_task_hint(app_id: String) -> void:
	if app_id != "" and phone.current_app_id != app_id:
		phone.highlight_app(app_id)


func show_phone() -> void:
	phone.visible = true
	var t := phone.create_tween()
	t.tween_property(phone, "position:x", 1272.0, 0.45).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	await t.finished


## Sudut pandang karakter lain: narasi singkat tentang apa yang dirasakan tokoh itu.
func perspective(who: String, text: String) -> void:
	await say([["narator", "Sudut pandang %s: %s" % [who, text]]])


## Notifikasi kejadian dinamis dari smartphone. Ketuk notifikasi untuk membuka aplikasi terkait.
func event_notify(title: String, body: String, app_id: String = "chat") -> void:
	if phone:
		phone.notify(title, body, app_id)


## Misi sampingan opsional: tawarkan lewat popup. Jika diterima, jalankan minigame dari data/side_quests.json.
func offer_side_quest(id: String) -> void:
	if GameManager.side_done.has(id):
		return
	var all: Variant = UIKit.read_json("res://data/side_missions/side_missions.json")
	if typeof(all) != TYPE_DICTIONARY or not (all as Dictionary).has(id):
		return
	var cfg: Dictionary = (all as Dictionary)[id]
	if int(cfg.get("level", level_id)) != level_id or String(cfg.get("mode", "run")) == "reference_only":
		return
	set_side(String(cfg.get("title", "Misi sampingan")))
	event_notify(String(cfg.get("title", "Misi sampingan")), "Ada misi sampingan baru. Kamu boleh memilih untuk ikut.", "chat")
	var ok: bool = await ConfirmPopup.ask(self, String(cfg.get("offer", "")), "Ayo bantu!", "Nanti saja")
	if not ok:
		set_side("")
		return
	var extra: Dictionary = {"side": true}
	if String(cfg.get("data", "")) != "":
		extra["data"] = String(cfg.get("data", ""))
	var res: Dictionary = await run_minigame(String(cfg.get("scene", "")), extra)
	GameManager.complete_side(id, int(res.get("score", 0)), int(cfg.get("level", level_id)), String(cfg.get("note", "")))
	set_side("")
	await say([["narator", "Misi sampingan selesai: %s. Kamu mendapat poin tanggung jawab digital!" % String(cfg.get("title", ""))]])


func side_config(id: String) -> Dictionary:
	var all: Variant = UIKit.read_json("res://data/side_missions/side_missions.json")
	if typeof(all) != TYPE_DICTIONARY:
		return {}
	var cfg: Variant = (all as Dictionary).get(id, {})
	return cfg as Dictionary if typeof(cfg) == TYPE_DICTIONARY else {}


## Minta pemain MENGETIK pesan sendiri di Chat dan menilainya. meta: log, flag, rel, reaction (jika bagus), reaction_bad.
func type_loop(thread: String, prompt: String, rule: Dictionary, meta: Dictionary = {}, extra: Dictionary = {}) -> Dictionary:
	set_task(prompt, "chat")
	var r: Dictionary = await phone.request_typed(thread, prompt, rule, extra)
	var good: bool = int(r.get("score", 0)) >= 60
	log_choice(String(meta.get("log", "Mengetik pesan sendiri")), good)
	if good:
		ChoiceManager.apply_effects(meta)
		GameManager.award_points(2)
		if meta.has("reaction"):
			await phone.post_seq(thread, meta["reaction"])
	elif meta.has("reaction_bad"):
		await phone.post_seq(thread, meta["reaction_bad"])
	return r


func wait(sec: float) -> void:
	await get_tree().create_timer(sec, false).timeout


func show_intro() -> void:
	var ov := Control.new()
	UIKit.full_rect(ov)
	overlay.add_child(ov)
	var dim := ColorRect.new()
	dim.color = Color(0.1, 0.2, 0.4, 0.55)
	UIKit.full_rect(dim)
	ov.add_child(dim)
	var p := Panel.new()
	p.add_theme_stylebox_override("panel", UIKit.skin_box("card", Color.WHITE, true))
	p.position = Vector2(140, 80)
	p.size = Vector2(1640, 920)
	ov.add_child(p)
	var img := UIKit.tex_rect(UIKit.load_tex(String(data.get("illustration", ""))), TextureRect.STRETCH_KEEP_ASPECT_COVERED)
	img.position = Vector2(50, 50)
	img.size = Vector2(780, 439)
	img.clip_contents = true
	p.add_child(img)
	var frame := Panel.new()
	frame.add_theme_stylebox_override("panel", UIKit.box(Color(0, 0, 0, 0), 4, UIKit.BLUE, 6))
	frame.position = img.position
	frame.size = img.size
	frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p.add_child(frame)
	var goal := Panel.new()
	goal.add_theme_stylebox_override("panel", UIKit.box(Color("#FFF3C4"), 24, UIKit.YELLOW_DARK, 4))
	goal.position = Vector2(50, 520)
	goal.size = Vector2(780, 250)
	p.add_child(goal)
	var gh := UIKit.label("Tujuan belajar", 32, UIKit.YELLOW_DARK)
	gh.position = Vector2(24, 12)
	gh.size = Vector2(720, 44)
	goal.add_child(gh)
	var gt := UIKit.label(String(data.get("goal", "")), 32, UIKit.INK, HORIZONTAL_ALIGNMENT_LEFT, true)
	gt.position = Vector2(24, 62)
	gt.size = Vector2(730, 170)
	goal.add_child(gt)
	var chip := UIKit.label("LEVEL %d" % level_id if level_id > 0 else "PROLOG", 34, UIKit.YELLOW_DARK)
	chip.position = Vector2(880, 50)
	chip.size = Vector2(700, 46)
	p.add_child(chip)
	var tt := UIKit.label(String(data.get("title", "")), 54, UIKit.BLUE_DARK, HORIZONTAL_ALIGNMENT_LEFT, true)
	tt.position = Vector2(880, 100)
	tt.size = Vector2(700, 150)
	p.add_child(tt)
	var st := UIKit.label(String(data.get("intro", "")), 34, UIKit.INK, HORIZONTAL_ALIGNMENT_LEFT, true)
	st.position = Vector2(880, 270)
	st.size = Vector2(700, 480)
	p.add_child(st)
	var go := UIKit.button("MULAI", "yellow", 46, Vector2(340, 100))
	go.position = Vector2(1240, 790)
	go.size = Vector2(340, 100)
	p.add_child(go)
	UIKit.pop_in(p, 0.3)
	# Voice-over pembukaan: Prolog = vo_02, Level 1-6 = vo_03..vo_08.
	AudioManager.play_voice("vo_%02d" % (level_id + 2) if level_id > 0 else "vo_02")
	await go.pressed
	AudioManager.stop_voice()
	ov.queue_free()


func await_open(app_id: String, task: String) -> void:
	set_task(task, app_id)
	phone.highlight_app(app_id)
	await phone.wait_for_app(app_id)
	phone.clear_highlight()


func await_home(task: String) -> void:
	set_task(task, "", "Tekan garis kecil di bawah layar smartphone, atau tombol Kembali, untuk ke layar utama.")
	while phone.current_app_id != "":
		await phone.app_closed


func run_minigame(scene_path: String, extra: Dictionary = {}) -> Dictionary:
	var mg: MiniGameBase = load(scene_path).instantiate()
	mg.set_meta("extra", extra)
	overlay.add_child(mg)
	var res: Dictionary = await mg.finished
	mg.queue_free()
	return res


func _make_mg() -> MiniGameBase:
	var mg := MiniGameBase.new()
	overlay.add_child(mg)
	return mg


## Kartu pilihan tunggal. options: [{"text","good","why"}]. Mengembalikan {"option","tries","good"}.
func ask_choice(title: String, prompt: String, options: Array, retry: bool = true) -> Dictionary:
	var mg := _make_mg()
	mg.set_header(title, "")
	var r: Dictionary = await mg.single_choice(prompt, options, retry)
	await mg.wait_continue()
	mg.queue_free()
	return r


func ask_multi(title: String, instruction: String, prompt: String, items: Array) -> Dictionary:
	var mg := _make_mg()
	mg.set_header(title, instruction)
	var r: Dictionary = await mg.multi_select(prompt, items)
	await mg.wait_continue()
	mg.queue_free()
	return r


## Pastikan pemain membuka Chat pada percakapan tertentu.
func await_chat(thread: String, task: String, highlight: bool = true) -> void:
	set_task(task, "chat")
	if highlight:
		phone.highlight_app("chat")
	while not (phone.current_app_id == "chat" and (phone.current_app as ChatApp).current_thread == thread):
		await phone.thread_opened
		await get_tree().process_frame
	phone.clear_highlight()


## Pilihan naratif selesai pada pilihan pertama secara default. Gunakan retry=true hanya
## untuk latihan yang memang perlu diulang; opsi tetap boleh membawa konsekuensi berbeda.
func reply_loop(thread: String, options: Array, prompt: String = "Pilih balasanmu:") -> Dictionary:
	var tries := 0
	while true:
		var o: Dictionary = await phone.request_reply(thread, options, prompt)
		tries += 1
		var good: bool = int(o.get("quality", 100 if bool(o.get("final", false)) else 0)) >= 60
		log_choice(String(o.get("log", String(o.get("text", "")).left(70))), good)
		ChoiceManager.apply_effects(o)
		if o.has("reaction"):
			await phone.post_seq(thread, o["reaction"])
		if not bool(o.get("retry", false)):
			return {"option": o, "tries": tries}
		await wait(0.4)
	return {}


func log_choice(text: String, good: bool) -> void:
	ChoiceManager.record(level_id, text, good)


func finish(score: int, lines: Array, message: String) -> void:
	if _finished:
		return
	_finished = true
	var final_score := clampi(score, 0, 100)
	var hints_used := tracker.hints_used if tracker else 0
	if hints_used == 1:
		final_score = int(round(final_score * 0.90))
	elif hints_used == 2:
		final_score = int(round(final_score * 0.85))
	elif hints_used >= 3:
		final_score = int(round(final_score * 0.80))
	if hints_used > 0:
		lines = lines.duplicate()
		lines.append("Petunjuk digunakan: %d. Kamu tetap mendapat kesempatan untuk belajar." % hints_used)
	set_task("")
	GameManager.finish_level(level_id, final_score, {"lines": lines, "message": message})
