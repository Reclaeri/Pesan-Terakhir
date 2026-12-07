class_name ReportApp
extends PhoneApp
## REPORT: ringkasan tindakan, riwayat keputusan, bantuan & pelaporan.

var _tab: String = "ringkasan"
var _body: VBoxContainer
var _tab_btns: Dictionary = {}


func build() -> void:
	set_title("REPORT", "app_report")
	var bar := HBoxContainer.new()
	bar.position = Vector2(14, 10)
	bar.size = Vector2(697, 70)
	bar.add_theme_constant_override("separation", 8)
	content.add_child(bar)
	for t in [["ringkasan", "Ringkasan", "star"], ["riwayat", "Riwayat", "book"], ["bantuan", "Bantuan", "ic_help"]]:
		var b: Button = UIKit.icon_text_button(String(t[1]), String(t[2]), "soft", 25, Vector2(0, 66))
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var key: String = t[0]
		b.pressed.connect(func(): _select(key))
		bar.add_child(b)
		_tab_btns[key] = b
	var sb := scroll_box()
	var sc: ScrollContainer = sb[0]
	sc.position = Vector2(0, 90)
	sc.size = Vector2(725, 1185)
	content.add_child(sc)
	_body = sb[1]
	_select("bantuan" if phone.is_activity("report") else "ringkasan")


## Aktivitas laporan dimulai/selesai: tampilkan Pusat Laporan atau kembali ke tab terakhir.
func refresh_activity() -> void:
	_select("bantuan" if phone.is_activity("report") else _tab)


static func make_report_state() -> Dictionary:
	return {"step": 0, "multi": {}, "picks": [], "mistakes": 0, "sent": false, "feedback": {}}


func _select(key: String) -> void:
	_tab = key
	for k in _tab_btns:
		UIKit.style_button(_tab_btns[k], "primary" if k == key else "soft")
	UIKit.clear_children(_body)
	match key:
		"ringkasan":
			_summary()
		"riwayat":
			_history()
		"bantuan":
			_help()


func _card(text: String, good: int = -1) -> Control:
	var col := Color.WHITE
	var edge: Color = UIKit.BLUE_LIGHT
	if good == 1:
		col = Color("#E6F6EC")
		edge = UIKit.GREEN
	elif good == 0:
		col = Color("#FFF1D6")
		edge = UIKit.YELLOW_DARK
	var pc := PhoneUI.card(col, edge)
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 14)
	pc.add_child(h)
	if good >= 0:
		h.add_child(PhoneUI.badge("check" if good == 1 else "ic_exclaim", UIKit.GREEN if good == 1 else UIKit.YELLOW_DARK, 56))
	var l := UIKit.label(text, 26, UIKit.INK, HORIZONTAL_ALIGNMENT_LEFT, true)
	l.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	h.add_child(l)
	return pc


func _summary() -> void:
	var names := {
		"checked_fake_news": "Memeriksa berita sebelum membagikan",
		"helped_bima": "Membantu Bima",
		"protected_privacy": "Melindungi privasi teman",
		"resolved_conflict": "Menyelesaikan konflik dengan baik",
		"supported_friend": "Mengajak teman bergabung",
		"asked_teacher_for_help": "Meminta bantuan Bu Rani",
	}
	var n_on := 0
	for k in GameManager.FLAG_NAMES:
		if GameManager.get_flag(k):
			n_on += 1
	_body.add_child(PhoneUI.stat_row([
		PhoneUI.stat("check", "%d/%d" % [n_on, GameManager.FLAG_NAMES.size()], "Langkah baik", UIKit.GREEN),
		PhoneUI.stat("star", "%d/6" % LevelManager.completed.size(), "Level selesai", UIKit.BLUE),
		PhoneUI.stat("trophy", str(ScoreManager.total_score()), "Total skor", UIKit.YELLOW_DARK),
	]))
	_body.add_child(UIKit.label("Langkah baik", 30, UIKit.BLUE_DARK))
	for k in GameManager.FLAG_NAMES:
		var on: bool = GameManager.get_flag(k)
		var pc := PhoneUI.card(Color("#E6F6EC") if on else Color("#F1F3F8"), UIKit.GREEN if on else UIKit.GRAY)
		var h := HBoxContainer.new()
		h.add_theme_constant_override("separation", 14)
		pc.add_child(h)
		h.add_child(PhoneUI.badge("check" if on else "star_small", UIKit.GREEN if on else UIKit.GRAY, 56))
		var l := UIKit.label(String(names[k]), 27, UIKit.INK if on else Color("#6B7785"), HORIZONTAL_ALIGNMENT_LEFT, true)
		l.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		h.add_child(l)
		_body.add_child(pc)


func _history() -> void:
	if ChoiceManager.history.is_empty():
		_body.add_child(PhoneUI.empty("book", "Belum ada keputusan", "Pilihanmu di setiap level akan tercatat di sini."))
		return
	var i := ChoiceManager.history.size() - 1
	while i >= 0:
		var h: Dictionary = ChoiceManager.history[i]
		var good: bool = bool(h["good"])
		var pc := PhoneUI.card(Color("#E6F6EC") if good else Color("#FFF1D6"), UIKit.GREEN if good else UIKit.YELLOW_DARK)
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 14)
		pc.add_child(row)
		row.add_child(PhoneUI.badge("check" if good else "ic_exclaim", UIKit.GREEN if good else UIKit.YELLOW_DARK, 56))
		var col := VBoxContainer.new()
		col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		col.add_theme_constant_override("separation", 6)
		row.add_child(col)
		col.add_child(PhoneUI.chip("Level %d" % int(h["level"]), PhoneUI.level_color(maxi(int(h["level"]), 1)), 20))
		col.add_child(UIKit.label(String(h["text"]), 25, UIKit.INK, HORIZONTAL_ALIGNMENT_LEFT, true))
		_body.add_child(pc)
		i -= 1


func _help() -> void:
	if phone.is_activity("report"):
		_report_wizard()
		return
	var tip := PhoneUI.card(Color("#EEF1FF"), UIKit.BLUE_LIGHT, 24)
	var tv := VBoxContainer.new()
	tv.add_theme_constant_override("separation", 12)
	tip.add_child(tv)
	tv.add_child(UIKit.label("Ada pesan atau foto yang menyakitkan?", 28, UIKit.BLUE_DARK, HORIZONTAL_ALIGNMENT_LEFT, true))
	tv.add_child(PhoneUI.bullet("Jangan disebarkan", "cross"))
	tv.add_child(PhoneUI.bullet("Simpan buktinya", "book"))
	tv.add_child(PhoneUI.bullet("Ceritakan ke orang dewasa tepercaya: Bu Rani, orang tua, atau kakak", "app_contacts"))
	_body.add_child(tip)
	_body.add_child(UIKit.label("Laporkan masalah", 30, UIKit.BLUE_DARK))
	if phone.report_actions.is_empty():
		_body.add_child(PhoneUI.empty("check", "Belum ada yang perlu dilaporkan"))
		return
	for a in phone.report_actions:
		var id := String(a["id"])
		var done: bool = phone.report_done.has(id)
		var b: Button = UIKit.icon_text_button(String(a["label"]) + (" (terkirim)" if done else ""), "check" if done else "megaphone", "green" if done else "yellow", 28, Vector2(0, 90))
		b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		b.disabled = done
		b.pressed.connect(func():
			phone.report_done.append(id)
			phone.report_sent.emit(id)
			AudioManager.play_sfx("sent")
			_select("bantuan")
		)
		_body.add_child(b)


# ------------------------------------------------------------------ Pusat Laporan bertahap (Level 6)
func _report_wizard() -> void:
	var cfg: Dictionary = phone.pending_activity["cfg"]
	var st: Dictionary = phone.pending_activity["state"]
	var steps: Array = cfg.get("steps", [])
	var step: int = int(st["step"])
	_body.add_child(UIKit.label("Pusat Laporan", 36, UIKit.INK))
	var dots := HBoxContainer.new()
	dots.add_theme_constant_override("separation", 8)
	for i in steps.size() + 1:
		var d := Panel.new()
		d.custom_minimum_size = Vector2(0, 14)
		d.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var c: Color = UIKit.GREEN if i < step else (UIKit.YELLOW if i == step else UIKit.GRAY)
		d.add_theme_stylebox_override("panel", UIKit.box(c, 7, c, 0))
		dots.add_child(d)
	_body.add_child(dots)
	if step < steps.size():
		_wizard_step(steps[step], st, step, steps.size())
	else:
		_wizard_send(cfg, st)


func _wizard_fb(st: Dictionary) -> void:
	var fb: Dictionary = st.get("feedback", {})
	if fb.is_empty():
		return
	var good: bool = bool(fb.get("good", true))
	var pc := PanelContainer.new()
	pc.add_theme_stylebox_override("panel", UIKit.box(Color("#E6F8EE") if good else Color("#FDECEA"), 18, UIKit.GREEN if good else UIKit.RED, 3))
	pc.add_child(UIKit.label(String(fb.get("text", "")), 25, Color("#1F5E3E") if good else Color("#8E2A24"), HORIZONTAL_ALIGNMENT_LEFT, true))
	_body.add_child(pc)


func _wizard_step(step_cfg: Dictionary, st: Dictionary, idx: int, total: int) -> void:
	_body.add_child(UIKit.label("Langkah %d dari %d: %s" % [idx + 1, total + 1, String(step_cfg["title"])], 30, UIKit.BLUE_DARK, HORIZONTAL_ALIGNMENT_LEFT, true))
	_body.add_child(UIKit.label(String(step_cfg.get("prompt", "")), 26, UIKit.INK, HORIZONTAL_ALIGNMENT_LEFT, true))
	var multi: bool = bool(step_cfg.get("multi", false))
	var chosen: Array = (st["multi"] as Dictionary).get(idx, [])
	for o in step_cfg["options"]:
		var opt: Dictionary = o
		var txt: String = String(opt["text"])
		var is_on: bool = chosen.has(txt)
		var b := UIKit.button(("[x] " if is_on else ("[ ] " if multi else "")) + txt, "yellow" if is_on else "white", 26, Vector2(0, 84))
		b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.pressed.connect(func(): _wizard_pick(step_cfg, st, idx, opt, multi))
		_body.add_child(b)
	_wizard_fb(st)
	if multi:
		var go := UIKit.button("Lanjut", "green", 30, Vector2(0, 80))
		go.pressed.connect(func(): _wizard_check_multi(step_cfg, st, idx))
		_body.add_child(go)


func _wizard_pick(step_cfg: Dictionary, st: Dictionary, idx: int, opt: Dictionary, multi: bool) -> void:
	if multi:
		var cur: Array = (st["multi"] as Dictionary).get(idx, [])
		var txt: String = String(opt["text"])
		if cur.has(txt):
			cur.erase(txt)
		else:
			cur.append(txt)
		(st["multi"] as Dictionary)[idx] = cur
		AudioManager.play_sfx("click")
		_select("bantuan")
		return
	if bool(opt.get("good", false)):
		(st["picks"] as Array).append(String(opt["text"]))
		st["step"] = idx + 1
		st["feedback"] = {"text": String(opt.get("why", "Tepat!")), "good": true}
		AudioManager.play_sfx("correct")
	else:
		st["mistakes"] = int(st["mistakes"]) + 1
		st["feedback"] = {"text": String(opt.get("why", "Belum tepat. Coba pilih yang lain.")), "good": false}
		AudioManager.play_sfx("wrong")
	_select("bantuan")


func _wizard_check_multi(step_cfg: Dictionary, st: Dictionary, idx: int) -> void:
	var cur: Array = (st["multi"] as Dictionary).get(idx, [])
	var missing: String = ""
	var wrong: String = ""
	for o in step_cfg["options"]:
		var txt: String = String(o["text"])
		var good: bool = bool(o.get("good", false))
		if good and not cur.has(txt) and missing == "":
			missing = "Masih ada bukti penting yang belum kamu pilih. " + String(o.get("why", ""))
		if not good and cur.has(txt) and wrong == "":
			wrong = String(o.get("why", "Ada bukti yang tidak berhubungan."))
	if wrong != "" or missing != "":
		st["mistakes"] = int(st["mistakes"]) + 1
		st["feedback"] = {"text": wrong if wrong != "" else missing, "good": false}
		AudioManager.play_sfx("wrong")
	else:
		(st["picks"] as Array).append(", ".join(PackedStringArray(cur)))
		st["step"] = idx + 1
		st["feedback"] = {"text": "Bukti pendukung sudah lengkap dan sesuai.", "good": true}
		AudioManager.play_sfx("correct")
	_select("bantuan")


func _wizard_send(cfg: Dictionary, st: Dictionary) -> void:
	_body.add_child(UIKit.label("Langkah terakhir: tinjau dan kirim", 30, UIKit.BLUE_DARK, HORIZONTAL_ALIGNMENT_LEFT, true))
	var steps: Array = cfg.get("steps", [])
	var sum := PanelContainer.new()
	sum.add_theme_stylebox_override("panel", UIKit.box(Color.WHITE, 20, UIKit.BLUE_LIGHT, 3, true))
	var sv := VBoxContainer.new()
	sv.add_theme_constant_override("separation", 6)
	sum.add_child(sv)
	for i in steps.size():
		sv.add_child(UIKit.label(String(steps[i]["title"]) + ":", 24, UIKit.BLUE_DARK, HORIZONTAL_ALIGNMENT_LEFT, true))
		sv.add_child(UIKit.label(String((st["picks"] as Array)[i]) if i < (st["picks"] as Array).size() else "-", 24, UIKit.INK, HORIZONTAL_ALIGNMENT_LEFT, true))
	_body.add_child(sum)
	if not bool(st["sent"]):
		var send := UIKit.button("Kirim laporan", "green", 32, Vector2(0, 88))
		send.pressed.connect(func(): _wizard_do_send(st))
		_body.add_child(send)
		return
	# Status laporan berubah bertahap: Terkirim -> Ditinjau -> Diproses.
	var stage_i: int = int(st.get("stage", 0))
	var names: Array = ["Terkirim", "Sedang ditinjau", "Diproses oleh Bu Rani"]
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	for i in names.size():
		var chip := PanelContainer.new()
		chip.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var done: bool = i <= stage_i
		chip.add_theme_stylebox_override("panel", UIKit.box(Color("#E6F8EE") if done else Color("#F1F3F6"), 14, UIKit.GREEN if done else UIKit.GRAY, 3))
		chip.add_child(UIKit.label(String(names[i]), 22, UIKit.INK, HORIZONTAL_ALIGNMENT_CENTER, true))
		row.add_child(chip)
	_body.add_child(row)
	if stage_i >= names.size() - 1:
		var fin := UIKit.button("Selesai", "yellow", 32, Vector2(0, 80))
		fin.pressed.connect(func():
			var aid: String = String(cfg.get("action_id", "lapor"))
			if not phone.report_done.has(aid):
				phone.report_done.append(aid)
			phone.report_sent.emit(aid)
			phone.finish_activity({"score": clampi(100 - 12 * int(st["mistakes"]), 40, 100), "mistakes": int(st["mistakes"])})
		)
		_body.add_child(fin)


func _wizard_do_send(st: Dictionary) -> void:
	st["sent"] = true
	st["stage"] = 0
	AudioManager.play_sfx("sent")
	_select("bantuan")
	get_tree().create_timer(0.9).timeout.connect(func():
		if phone.is_activity("report"):
			st["stage"] = 1
			_select("bantuan")
	)
	get_tree().create_timer(1.9).timeout.connect(func():
		if phone.is_activity("report"):
			st["stage"] = 2
			AudioManager.play_sfx("correct")
			_select("bantuan")
	)
