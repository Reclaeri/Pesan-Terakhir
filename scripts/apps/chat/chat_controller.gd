class_name ChatApp
extends PhoneApp
const ProfanityFilter = preload("res://scripts/managers/profanity_filter.gd")
## Aplikasi Chat: daftar percakapan, bubble, stiker, indikator mengetik, pilihan balasan.

var current_thread: String = ""
var _view_list: Control
var _list_box: VBoxContainer
var _view_conv: VBoxContainer
var _scroll: ScrollContainer
var _msgs: VBoxContainer
var _conv_name: Label
var _conv_sub: Label
var _conv_avatar_holder: Control
var _opt_panel: PanelContainer
var _opt_box: VBoxContainer
var _input_label: Label
var _typing_row: Control = null
var _draft_edit: LineEdit
var _send_btn: Button
var _typed_panel: PanelContainer
var _typed_prompt: Label
var _typed_feedback: Label
var _input_row: HBoxContainer
var _typed_extra: Label
var _typed_preview: Label
## Langkah menyusun pesan dari potongan kalimat (Level 2): panduan 3 langkah di atas kolom pesan.
var _compose_box: VBoxContainer
var _rescue_panel: PanelContainer
var _rescue_progress: Label
var _rescue_feedback: Label
var _rescue_next: Button
## Aktivitas Emotional Meter (Level 4): bar emosi dan tombol langkah menenangkan diri.
var _calm_bar: ProgressBar
var _calm_btn: Button
var _calm_busy: bool = false
## Apakah percakapan yang tergambar sekarang memakai tampilan aktivitas kejanggalan (pesan bisa diketuk).
var _clue_rendered: bool = false

## Stiker yang bisa dipakai sebagai reaksi pada pesan teman.
const REACTIONS := ["emoji_08_jempol", "emoji_09_cinta", "emoji_01_senang", "emoji_02_sedih", "emoji_04_kaget"]


func build() -> void:
	set_title("Chat", "app_chat")
	# --- daftar percakapan
	var sb := scroll_box()
	_view_list = sb[0]
	UIKit.full_rect(_view_list)
	_list_box = sb[1]
	content.add_child(_view_list)
	# --- tampilan percakapan
	_view_conv = VBoxContainer.new()
	UIKit.full_rect(_view_conv)
	_view_conv.clip_contents = true
	_view_conv.add_theme_constant_override("separation", 0)
	content.add_child(_view_conv)
	var head := Panel.new()
	head.add_theme_stylebox_override("panel", UIKit.box(Color.WHITE, 0, UIKit.BLUE_LIGHT, 0))
	head.custom_minimum_size = Vector2(725, 104)
	_view_conv.add_child(head)
	_conv_avatar_holder = Control.new()
	_conv_avatar_holder.position = Vector2(20, 10)
	head.add_child(_conv_avatar_holder)
	_conv_name = UIKit.label("", 36, UIKit.INK)
	_conv_name.position = Vector2(125, 8)
	_conv_name.size = Vector2(580, 50)
	head.add_child(_conv_name)
	_conv_sub = UIKit.label("", 24, UIKit.BLUE_DARK)
	_conv_sub.position = Vector2(125, 58)
	_conv_sub.size = Vector2(580, 36)
	head.add_child(_conv_sub)
	_scroll = ScrollContainer.new()
	# SHOW_NEVER (bukan DISABLED): pada DISABLED lebar minimum anak ikut memaksa seluruh tampilan chat
	# melebihi layar HP (725 px), sehingga sisi kanan (gelembung, tombol Kirim) terpotong.
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
	_scroll.clip_contents = true
	_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_view_conv.add_child(_scroll)
	var m := MarginContainer.new()
	m.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	for side in ["left", "right", "top", "bottom"]:
		m.add_theme_constant_override("margin_" + side, 16)
	_scroll.add_child(m)
	_msgs = VBoxContainer.new()
	_msgs.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_msgs.add_theme_constant_override("separation", 14)
	m.add_child(_msgs)
	_opt_panel = PanelContainer.new()
	_opt_panel.add_theme_stylebox_override("panel", UIKit.box(Color("#EAF3FD"), 0, UIKit.BLUE, 3))
	_opt_panel.visible = false
	_view_conv.add_child(_opt_panel)
	_opt_box = VBoxContainer.new()
	_opt_box.add_theme_constant_override("separation", 10)
	_opt_panel.add_child(_opt_box)
	_typed_panel = PanelContainer.new()
	_typed_panel.add_theme_stylebox_override("panel", UIKit.box(Color("#FFF3C4"), 0, UIKit.YELLOW_DARK, 3))
	_typed_panel.visible = false
	_view_conv.add_child(_typed_panel)
	var tv := VBoxContainer.new()
	tv.add_theme_constant_override("separation", 6)
	_typed_panel.add_child(tv)
	_typed_prompt = UIKit.label("", 26, UIKit.INK, HORIZONTAL_ALIGNMENT_LEFT, true)
	tv.add_child(_typed_prompt)
	_typed_feedback = UIKit.label("", 24, UIKit.RED, HORIZONTAL_ALIGNMENT_LEFT, true)
	_typed_feedback.visible = false
	tv.add_child(_typed_feedback)
	# Mode "tulis ulang draf" (Level 4): draf awal + saran, dan pratinjau pesan yang akan dikirim.
	_typed_extra = UIKit.label("", 24, Color("#8E2A24"), HORIZONTAL_ALIGNMENT_LEFT, true)
	_typed_extra.visible = false
	tv.add_child(_typed_extra)
	_typed_preview = UIKit.label("", 24, UIKit.BLUE_DARK, HORIZONTAL_ALIGNMENT_LEFT, true)
	_typed_preview.visible = false
	tv.add_child(_typed_preview)
	_compose_box = VBoxContainer.new()
	_compose_box.add_theme_constant_override("separation", 8)
	_compose_box.visible = false
	tv.add_child(_compose_box)
	# Panel aktivitas "selamatkan grup" (Level 2): progres, umpan balik, dan tombol lanjut.
	_rescue_panel = PanelContainer.new()
	_rescue_panel.add_theme_stylebox_override("panel", UIKit.box(Color("#FFF8DC"), 0, UIKit.YELLOW_DARK, 3))
	_rescue_panel.visible = false
	_view_conv.add_child(_rescue_panel)
	var rv := VBoxContainer.new()
	rv.add_theme_constant_override("separation", 6)
	_rescue_panel.add_child(rv)
	_rescue_progress = UIKit.label("", 24, UIKit.PURPLE_DARK, HORIZONTAL_ALIGNMENT_LEFT, true)
	rv.add_child(_rescue_progress)
	_rescue_feedback = UIKit.label("", 24, UIKit.INK, HORIZONTAL_ALIGNMENT_LEFT, true)
	rv.add_child(_rescue_feedback)
	_calm_bar = ProgressBar.new()
	_calm_bar.min_value = 0
	_calm_bar.max_value = 100
	_calm_bar.show_percentage = false
	_calm_bar.custom_minimum_size = Vector2(0, 30)
	_calm_bar.visible = false
	rv.add_child(_calm_bar)
	_calm_btn = UIKit.button("", "primary", 28, Vector2(0, 64))
	_calm_btn.visible = false
	_calm_btn.pressed.connect(_calm_press)
	rv.add_child(_calm_btn)
	_rescue_next = UIKit.button("Lanjut", "yellow", 28, Vector2(0, 64))
	_rescue_next.visible = false
	_rescue_next.pressed.connect(func():
		if _calm_here():
			phone.finish_activity(ChatCalm.result(phone.pending_activity.get("cfg", {}), phone.pending_activity.get("state", {})))
		elif _clue_here():
			phone.finish_activity(ChatClue.result(phone.pending_activity.get("state", ChatClue.make_state())))
		else:
			phone.finish_activity(ChatRescue.result(phone.pending_activity.get("state", ChatRescue.make_state())))
	)
	rv.add_child(_rescue_next)
	var inp := PanelContainer.new()
	inp.add_theme_stylebox_override("panel", UIKit.box(Color.WHITE, 0, UIKit.BLUE_LIGHT, 2))
	inp.custom_minimum_size = Vector2(725, 96)
	_view_conv.add_child(inp)
	_input_label = UIKit.label("Tidak ada pesan yang perlu dibalas", 28, Color("#8A96A3"), HORIZONTAL_ALIGNMENT_CENTER)
	_input_label.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	inp.add_child(_input_label)
	_input_row = HBoxContainer.new()
	_input_row.add_theme_constant_override("separation", 10)
	inp.add_child(_input_row)
	_draft_edit = LineEdit.new()
	UIKit.style_input(_draft_edit)
	_draft_edit.placeholder_text = "Ketik pesan..."
	_draft_edit.max_length = 240
	_draft_edit.add_theme_font_size_override("font_size", 28)
	_draft_edit.add_theme_color_override("font_color", UIKit.INK)
	_draft_edit.add_theme_stylebox_override("normal", UIKit.box(Color("#F3F1FF"), 26, Color("#C9CFFF"), 3))
	_draft_edit.add_theme_stylebox_override("focus", UIKit.box(Color.WHITE, 26, UIKit.PURPLE, 4))
	_draft_edit.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_draft_edit.custom_minimum_size = Vector2(0, 72)
	_draft_edit.text_changed.connect(func(t: String):
		if current_thread != "":
			phone.drafts[current_thread] = t
		_update_preview(t)
	)
	_draft_edit.text_submitted.connect(func(_t: String): _on_send_pressed())
	ProfanityFilter.attach(_draft_edit, _on_profanity_live)
	_input_row.add_child(_draft_edit)
	_send_btn = UIKit.button("Kirim", "yellow", 28, Vector2(150, 72))
	_send_btn.pressed.connect(_on_send_pressed)
	_input_row.add_child(_send_btn)
	# --- buka
	if open_args.has("thread") and phone.threads.has(String(open_args["thread"])):
		open_thread(String(open_args["thread"]))
	else:
		_show_list()


func on_back() -> bool:
	if current_thread != "":
		_show_list()
		return true
	return false


func _show_list() -> void:
	current_thread = ""
	set_title("Chat", "app_chat")
	_view_conv.visible = false
	_view_list.visible = true
	refresh_list()


func refresh_list() -> void:
	if _view_list == null or not _view_list.visible:
		return
	UIKit.clear_children(_list_box)
	if phone.thread_order.is_empty():
		_list_box.add_child(PhoneUI.empty("app_chat", "Belum ada percakapan", "Pesan baru akan muncul di sini."))
		return
	for id in phone.thread_order:
		var th: Dictionary = phone.threads[id]
		_list_box.add_child(_make_row(th))


func _make_row(th: Dictionary) -> Control:
	var row := Panel.new()
	row.custom_minimum_size = Vector2(685, 128)
	row.add_theme_stylebox_override("panel", UIKit.box(Color.WHITE, 26, UIKit.BLUE_LIGHT, 3, true))
	row.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	var av := UIKit.avatar(String(th["avatar"]), 92)
	av.position = Vector2(18, 18)
	row.add_child(av)
	var nm := UIKit.label(String(th["name"]), 34, UIKit.INK)
	nm.position = Vector2(130, 12)
	nm.size = Vector2(430, 46)
	nm.clip_text = true
	row.add_child(nm)
	var last := ""
	var msgs: Array = th["messages"]
	if not msgs.is_empty():
		var lm: Dictionary = msgs[msgs.size() - 1]
		last = String(lm["text"]) if String(lm["text"]) != "" else "[stiker]"
		if th["group"] and lm["from"] != "sistem":
			last = DialogueManager.name_of(String(lm["from"])) + ": " + last
	var draft_text := String(phone.drafts.get(String(th["id"]), ""))
	if draft_text != "":
		last = "Draft: " + draft_text
	var ls := UIKit.label(last, 26, Color("#6B7785") if draft_text == "" else UIKit.YELLOW_DARK)
	ls.position = Vector2(130, 66)
	ls.size = Vector2(450, 40)
	ls.clip_text = true
	row.add_child(ls)
	if int(th["unread"]) > 0:
		var b := Panel.new()
		b.add_theme_stylebox_override("panel", UIKit.box(UIKit.RED, 24, Color.WHITE, 3))
		b.position = Vector2(610, 38)
		b.size = Vector2(52, 52)
		b.mouse_filter = Control.MOUSE_FILTER_IGNORE
		row.add_child(b)
		var bl := UIKit.label(str(th["unread"]), 28, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER)
		bl.size = Vector2(52, 48)
		bl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		b.add_child(bl)
	var tid: String = String(th["id"])
	row.gui_input.connect(func(ev: InputEvent):
		if ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT:
			AudioManager.play_sfx("click")
			open_thread(tid)
	)
	row.mouse_entered.connect(func(): row.modulate = Color(1.04, 1.04, 1.1))
	row.mouse_exited.connect(func(): row.modulate = Color.WHITE)
	return row


func open_thread(id: String) -> void:
	if not phone.threads.has(id):
		return
	current_thread = id
	var th: Dictionary = phone.threads[id]
	var unread_n: int = int(th["unread"])
	th["unread"] = 0
	phone.refresh_badges()
	_view_list.visible = false
	_view_conv.visible = true
	_conv_name.text = String(th["name"])
	_conv_sub.text = "Grup kelas" if th["group"] else "Pesan pribadi"
	UIKit.clear_children(_conv_avatar_holder)
	_conv_avatar_holder.add_child(UIKit.avatar(String(th["avatar"]), 84))
	UIKit.clear_children(_msgs)
	_typing_row = null
	_clue_rendered = _clue_here()
	_draft_edit.text = String(phone.drafts.get(id, ""))
	var all_msgs: Array = th["messages"]
	for i in all_msgs.size():
		if unread_n > 0 and i == all_msgs.size() - unread_n and i > 0:
			_msgs.add_child(_make_bubble({"from": "sistem", "text": "Pesan baru", "sticker": "", "time": "", "out": false}, bool(th["group"])))
		_msgs.add_child(_make_bubble(all_msgs[i], bool(th["group"])))
	show_options()
	_scroll_bottom()
	phone.thread_opened.emit(id)


func append_message(msg: Dictionary, animate: bool) -> void:
	var th: Dictionary = phone.threads[current_thread]
	var row := _make_bubble(msg, bool(th["group"]))
	_msgs.add_child(row)
	if animate:
		row.modulate.a = 0.0
		var t := row.create_tween()
		t.tween_property(row, "modulate:a", 1.0, 0.25)
		_pop_bubble(row, bool(msg["out"]))
	_scroll_bottom()


## Efek masuk/kirim: bubble sedikit membesar dari sisi pengirimnya.
func _pop_bubble(row: Control, out: bool) -> void:
	await get_tree().process_frame
	if not is_instance_valid(row):
		return
	row.pivot_offset = Vector2(row.size.x if out else 0.0, row.size.y * 0.5)
	row.scale = Vector2(0.88, 0.88)
	var t := row.create_tween()
	t.tween_property(row, "scale", Vector2.ONE, 0.22).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func show_typing(who: String) -> void:
	if _conv_sub:
		_conv_sub.text = "%s sedang mengetik..." % who
	if _typing_row != null and is_instance_valid(_typing_row):
		return
	var row := HBoxContainer.new()
	var bubble := PanelContainer.new()
	bubble.add_theme_stylebox_override("panel", UIKit.box(Color.WHITE, 26, Color("#DDE6F0"), 2))
	row.add_child(bubble)
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 8)
	bubble.add_child(h)
	for i in 3:
		var d := Panel.new()
		d.custom_minimum_size = Vector2(16, 16)
		d.add_theme_stylebox_override("panel", UIKit.box(Color("#8A96A3"), 8))
		d.mouse_filter = Control.MOUSE_FILTER_IGNORE
		h.add_child(d)
		var t := d.create_tween().set_loops()
		t.tween_interval(0.15 * i)
		t.tween_property(d, "modulate:a", 0.3, 0.3)
		t.tween_property(d, "modulate:a", 1.0, 0.3)
	_msgs.add_child(row)
	_typing_row = row
	_scroll_bottom()


func hide_typing() -> void:
	if _typing_row != null and is_instance_valid(_typing_row):
		_typing_row.queue_free()
	_typing_row = null
	if _conv_sub and current_thread != "" and phone.threads.has(current_thread):
		_conv_sub.text = "Grup kelas" if phone.threads[current_thread]["group"] else "Pesan pribadi"


func _typed_here() -> bool:
	return current_thread != "" and not phone.pending_typed.is_empty() and String(phone.pending_typed.get("thread", "")) == current_thread


func show_options() -> void:
	UIKit.clear_children(_opt_box)
	var choice_here: bool = current_thread != "" and phone.pending_thread == current_thread and not phone.pending_options.is_empty()
	var typed_here: bool = _typed_here()
	_typed_panel.visible = typed_here
	_typed_feedback.visible = false
	if typed_here:
		_typed_prompt.text = String(phone.pending_typed.get("prompt", "Ketik balasanmu."))
	_refresh_rewrite_extras(typed_here)
	_refresh_compose(typed_here)
	_refresh_rescue()
	if not choice_here:
		_opt_panel.visible = false
		_input_label.visible = current_thread == ""
		_input_label.text = "Tidak ada pesan yang perlu dibalas"
		_input_row.visible = current_thread != ""
		_draft_edit.editable = not _compose_pending()
		_draft_edit.placeholder_text = "Ketik balasanmu di sini..." if typed_here else "Tulis draft (belum dikirim)..."
		_send_btn.disabled = not typed_here or _compose_pending()
		if typed_here:
			call_deferred("_focus_edit")
		return
	_opt_panel.visible = true
	_input_label.visible = true
	_input_row.visible = false
	_input_label.text = "Pilih balasanmu di atas"
	_opt_box.add_child(UIKit.label(phone.pending_prompt, 26, UIKit.BLUE_DARK, HORIZONTAL_ALIGNMENT_LEFT, true))
	for opt in phone.pending_options:
		var b := Button.new()
		b.text = String(opt.get("text", ""))
		if String(opt.get("text", "")) == "" and String(opt.get("sticker", "")) != "":
			b.text = String(opt.get("label", "Kirim stiker"))
		b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		b.custom_minimum_size = Vector2(0, 74)
		b.add_theme_font_size_override("font_size", 27)
		b.focus_mode = Control.FOCUS_NONE
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		UIKit.style_button(b, "white")
		UIKit.juice(b)
		var o: Dictionary = opt
		b.pressed.connect(func():
			_opt_panel.visible = false
			phone.choose_reply(o)
		)
		_opt_box.add_child(b)


## Mode tulis ulang draf (Level 4): tampilkan draf awal, saran, dan pratinjau pesan.
## Data langkah menyusun pesan pada permintaan ketik saat ini ({} bila tidak ada).
func _compose_state() -> Dictionary:
	if not _typed_here():
		return {}
	var c: Variant = phone.pending_typed.get("compose", null)
	return c if typeof(c) == TYPE_DICTIONARY else {}


func _compose_pending() -> bool:
	var c: Dictionary = _compose_state()
	return not c.is_empty() and int(c.get("step", 0)) < (c["parts"] as Array).size()


func _refresh_compose(typed_here: bool) -> void:
	UIKit.clear_children(_compose_box)
	_compose_box.visible = typed_here and _compose_pending()
	if not _compose_box.visible:
		return
	var c: Dictionary = _compose_state()
	var parts: Array = c["parts"]
	var step: int = int(c["step"])
	var part: Dictionary = parts[step]
	_compose_box.add_child(UIKit.label("Susun pesanmu, langkah %d dari %d: %s" % [step + 1, parts.size(), String(part["label"])], 25, UIKit.PURPLE_DARK, HORIZONTAL_ALIGNMENT_LEFT, true))
	var picked: Array = c["picked"]
	if not picked.is_empty():
		_compose_box.add_child(UIKit.label("Sejauh ini: " + " ".join(PackedStringArray(picked)), 22, UIKit.BLUE_DARK, HORIZONTAL_ALIGNMENT_LEFT, true))
	for opt in part["options"]:
		var o: Dictionary = opt
		var b := UIKit.button(String(o["text"]), "white", 24, Vector2(0, 66))
		b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		b.pressed.connect(func(): _compose_pick(o))
		_compose_box.add_child(b)


func _compose_pick(o: Dictionary) -> void:
	var c: Dictionary = _compose_state()
	if c.is_empty():
		return
	if not bool(o.get("good", false)):
		c["mistakes"] = int(c["mistakes"]) + 1
		AudioManager.play_sfx("wrong")
		show_typed_feedback(String(o.get("why", "Kalimat ini kurang peduli. Pilih yang lebih tepat.")), false)
		return
	AudioManager.play_sfx("correct")
	c["picked"].append(String(o["text"]))
	c["step"] = int(c["step"]) + 1
	if int(c["step"]) >= (c["parts"] as Array).size():
		var full: String = " ".join(PackedStringArray(c["picked"]))
		phone.drafts[current_thread] = full
		show_options()
		_draft_edit.text = full
		_draft_edit.caret_column = full.length()
		show_typed_feedback("Pesanmu sudah tersusun! Kamu boleh mengubah kata-katanya sebelum menekan Kirim.", true)
	else:
		_refresh_compose(true)
		show_typed_feedback("Bagus! Lanjut ke langkah berikutnya.", true)


func _refresh_rewrite_extras(typed_here: bool) -> void:
	var rewrite: bool = typed_here and String(phone.pending_typed.get("mode", "")) == "rewrite"
	_typed_extra.visible = rewrite
	_typed_preview.visible = rewrite
	if rewrite:
		# Draf awal dari Smartphone.drafts dimasukkan ke kolom pesan (kolom sudah terbuka sebelum aktivitas dimulai).
		var d: String = String(phone.drafts.get(current_thread, ""))
		if _draft_edit.text != d:
			_draft_edit.text = d
			_draft_edit.caret_column = d.length()
		_typed_extra.text = "Draf awal: %s\nSaran: %s" % [String(phone.pending_typed.get("draft", "")), String(phone.pending_typed.get("suggest", ""))]
		if String(phone.pending_typed.get("meter", "")) != "":
			_typed_extra.text += "\nEmosi Raka: %s" % String(phone.pending_typed["meter"])
		_update_preview(_draft_edit.text)


func _update_preview(t: String) -> void:
	if _typed_preview == null or not _typed_preview.visible:
		return
	var clean: String = t.strip_edges()
	_typed_preview.text = "Pratinjau pesan yang akan dikirim: \"%s\"" % clean if clean != "" else "Pratinjau: pesanmu masih kosong."


## Aktivitas "selamatkan grup" (Level 2) di thread ini?
func _rescue_here() -> bool:
	return current_thread != "" and phone.is_activity("rescue") and String(phone.pending_activity.get("thread", "")) == current_thread


## Aktivitas "Cari Kejanggalan" (Level 1) di thread ini?
func _clue_here() -> bool:
	return current_thread != "" and phone.is_activity("clue") and String(phone.pending_activity.get("thread", "")) == current_thread


## Pesan yang sedang menjadi sasaran aktivitas kejanggalan?
func _is_clue_msg(msg: Dictionary) -> bool:
	if not _clue_here():
		return false
	return String(msg.get("rid", "")) == String(phone.pending_activity["cfg"].get("rid", "__"))


## Isi gelembung pesan yang bagian-bagiannya bisa diketuk langsung.
func _make_clue_widget() -> Control:
	var cfg: Dictionary = phone.pending_activity["cfg"]
	var st: Dictionary = phone.pending_activity["state"]
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 8)
	var rt := RichTextLabel.new()
	rt.bbcode_enabled = true
	rt.fit_content = true
	rt.scroll_active = false
	rt.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	rt.custom_minimum_size = Vector2(470, 0)
	rt.add_theme_font_size_override("normal_font_size", 30)
	rt.add_theme_color_override("default_color", UIKit.INK)
	rt.text = ChatClue.bbcode(cfg, st)
	rt.meta_clicked.connect(func(meta: Variant): _clue_tap(String(meta)))
	box.add_child(rt)
	for ex in cfg.get("extras", []):
		var sid: String = String(ex["id"])
		var marked: bool = ChatClue.is_marked(cfg, st, sid)
		var b := UIKit.button(String(ex["text"]), "green" if marked else "white", 22, Vector2(470, 60))
		b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		b.pressed.connect(func(): _clue_tap(sid))
		box.add_child(b)
	return box


func _clue_tap(sid: String) -> void:
	if not _clue_here():
		return
	var cfg: Dictionary = phone.pending_activity["cfg"]
	var st: Dictionary = phone.pending_activity["state"]
	if bool(st.get("done", false)):
		return
	var found: bool = ChatClue.tap(cfg, st, sid, phone)
	var fb: Dictionary = st.get("feedback", {})
	if not found:
		AudioManager.play_sfx("correct" if bool(fb.get("good", true)) else "wrong")
	if found:
		open_thread(current_thread)
	else:
		_refresh_rescue()


## Aktivitas "Emotional Meter" (Level 4) di thread ini?
func _calm_here() -> bool:
	return current_thread != "" and phone.is_activity("calm") and String(phone.pending_activity.get("thread", "")) == current_thread


func _refresh_calm() -> void:
	_rescue_panel.visible = true
	var cfg: Dictionary = phone.pending_activity["cfg"]
	var st: Dictionary = phone.pending_activity["state"]
	_rescue_progress.text = ChatCalm.progress_text(cfg, st)
	var fb: Dictionary = st.get("feedback", {})
	_rescue_feedback.text = String(fb.get("text", cfg.get("instruction", "")))
	_rescue_feedback.add_theme_color_override("font_color", UIKit.INK if fb.is_empty() else Color("#1F7A4D"))
	var meter: int = int(st.get("meter", 0))
	if not _calm_busy:
		_calm_bar.value = float(meter)
	_calm_bar.add_theme_stylebox_override("fill", UIKit.box(ChatCalm.color_of(meter), 12))
	_calm_bar.add_theme_stylebox_override("background", UIKit.box(Color("#E8EDF5"), 12))
	var done: bool = bool(st.get("done", false))
	var cur: Dictionary = ChatCalm.current(cfg, st)
	_calm_btn.visible = not done
	_calm_btn.disabled = _calm_busy
	if not _calm_busy:
		_calm_btn.text = String(cur.get("label", ""))
	_rescue_next.text = String((cfg.get("final", {}) as Dictionary).get("label", "Mulai menulis balasan"))
	_rescue_next.visible = done


## Pemain menekan langkah menenangkan diri: bar emosi turun perlahan selama beberapa detik.
## Memakai Tween milik bar (bukan await) supaya aman bila Chat ditutup di tengah langkah; langkah yang belum selesai bisa diulang.
func _calm_press() -> void:
	if _calm_busy or not _calm_here():
		return
	var cfg: Dictionary = phone.pending_activity["cfg"]
	var st: Dictionary = phone.pending_activity["state"]
	var cur: Dictionary = ChatCalm.current(cfg, st)
	if cur.is_empty():
		return
	_calm_busy = true
	AudioManager.play_sfx("click")
	_refresh_calm()
	var secs: float = maxf(0.2, float(cur.get("seconds", 2)))
	var tw := _calm_bar.create_tween()
	tw.set_parallel(true)
	tw.tween_property(_calm_bar, "value", float(cur.get("meter", st["meter"])), secs)
	tw.tween_method(_calm_tick.bind(String(cur.get("busy", "")), secs), 0.0, 1.0, secs)
	tw.chain().tween_callback(_calm_step_done)


func _calm_tick(v: float, busy: String, secs: float) -> void:
	if is_instance_valid(_calm_btn):
		_calm_btn.text = "%s %d" % [busy, int(ceil(secs * (1.0 - v)))]


func _calm_step_done() -> void:
	_calm_busy = false
	if not _calm_here():
		return
	var cfg: Dictionary = phone.pending_activity["cfg"]
	var st: Dictionary = phone.pending_activity["state"]
	ChatCalm.complete_step(cfg, st)
	AudioManager.play_sfx("correct")
	phone.action_done.emit("calm_%d" % int(st["step"]))
	_refresh_calm()


func _refresh_rescue() -> void:
	var is_calm: bool = _calm_here()
	_calm_bar.visible = is_calm
	_calm_btn.visible = false
	if is_calm:
		_refresh_calm()
		return
	var is_clue: bool = _clue_here()
	var here: bool = _rescue_here() or is_clue
	_rescue_panel.visible = here
	if not here:
		return
	var cfg: Dictionary = phone.pending_activity["cfg"]
	var st: Dictionary = phone.pending_activity["state"]
	if is_clue:
		_rescue_progress.text = ChatClue.progress_text(cfg, st)
		var cfb: Dictionary = st.get("feedback", {})
		if cfb.is_empty():
			_rescue_feedback.text = String(cfg.get("instruction", "Ketuk bagian pesan yang mencurigakan."))
			_rescue_feedback.add_theme_color_override("font_color", UIKit.INK)
		else:
			_rescue_feedback.text = String(cfb.get("text", ""))
			_rescue_feedback.add_theme_color_override("font_color", Color("#1F7A4D") if bool(cfb.get("good", true)) else Color("#A8402A"))
		_rescue_next.text = "Lanjut ke Papan Bukti"
		_rescue_next.visible = bool(st.get("done", false))
		return
	var is_rec: bool = ChatRescue.is_recognize(cfg)
	_rescue_progress.text = ChatRescue.recognize_progress(cfg, st) if is_rec else ChatRescue.progress_text(cfg, st)
	_rescue_next.text = "Lanjut"
	var fb: Dictionary = st.get("feedback", {})
	if fb.is_empty():
		_rescue_feedback.text = String(cfg.get("instruction", "")) if is_rec else "Ketuk pesan yang menurutmu merundung, lalu pilih Simpan bukti atau Laporkan."
		_rescue_feedback.add_theme_color_override("font_color", UIKit.INK)
	else:
		_rescue_feedback.text = String(fb.get("text", ""))
		_rescue_feedback.add_theme_color_override("font_color", Color("#1F7A4D") if bool(fb.get("good", true)) else Color("#A8402A"))
	_rescue_next.visible = bool(st.get("done", false))


func _rescue_act(msg: Dictionary, action: String) -> void:
	if not _rescue_here():
		return
	var cfg: Dictionary = phone.pending_activity["cfg"]
	var st: Dictionary = phone.pending_activity["state"]
	var rid: String = String(msg.get("rid", ""))
	var changed: bool = false
	match action:
		"save":
			changed = ChatRescue.save_evidence(cfg, st, rid, msg)
		"recognize":
			changed = ChatRescue.recognize(cfg, st, rid, msg)
		_:
			changed = ChatRescue.report_message(cfg, st, rid, msg)
	var fb: Dictionary = st.get("feedback", {})
	AudioManager.play_sfx("correct" if bool(fb.get("good", true)) else "wrong")
	if changed:
		var tag_key: String = "reported"
		if action == "save":
			tag_key = "evidence"
		elif action == "recognize":
			tag_key = "flagged"
		# Tandai semua gelembung dengan id yang sama, lalu gambar ulang percakapan.
		for m in phone.threads[current_thread]["messages"]:
			if String(m.get("rid", "")) == rid:
				m[tag_key] = true
				if action == "recognize":
					m["flag_label"] = String(cfg.get("tag_label", "Ditandai perundungan"))
		if action == "save":
			phone.add_evidence("bukti_" + rid, "Pesan %s disimpan" % DialogueManager.name_of(String(msg.get("from", ""))))
		elif action == "recognize":
			phone.action_done.emit("recognize_" + rid)
		open_thread(current_thread)
	else:
		_refresh_rescue()


func refresh_activity() -> void:
	if current_thread == "":
		return
	# Aktivitas kejanggalan mengubah tampilan gelembung pesan, jadi percakapan digambar ulang saat mulai/selesai.
	if _clue_here() != _clue_rendered:
		open_thread(current_thread)
	else:
		show_options()


func _focus_edit() -> void:
	if is_instance_valid(_draft_edit) and _draft_edit.is_visible_in_tree():
		_draft_edit.grab_focus()


## Peringatan langsung saat pemain mengetik kata terlarang; hilang sendiri setelah kata itu dihapus.
func _on_profanity_live(bad: String) -> void:
	if _typed_feedback == null:
		return
	if bad != "":
		_typed_feedback.text = ProfanityFilter.message(bad)
		_typed_feedback.add_theme_color_override("font_color", UIKit.RED)
		_typed_feedback.visible = true
	elif _typed_feedback.text.begins_with(ProfanityFilter.MSG_PREFIX):
		_typed_feedback.visible = false


func _on_send_pressed() -> void:
	if not _typed_here():
		return
	phone.submit_typed(_draft_edit.text)
	if phone.pending_typed.is_empty():
		_draft_edit.text = ""


## Umpan balik pemeriksaan pesan ketikan. example: bila tidak kosong, diisikan ke kolom ketik.
func show_typed_feedback(text: String, good: bool, example: String = "") -> void:
	if _typed_feedback == null:
		return
	_typed_feedback.text = text
	_typed_feedback.add_theme_color_override("font_color", UIKit.GREEN if good else UIKit.RED)
	_typed_feedback.visible = true
	if example != "":
		_draft_edit.text = example
		_draft_edit.caret_column = example.length()
		if current_thread != "":
			phone.drafts[current_thread] = example
		_update_preview(example)


func _scroll_bottom() -> void:
	await get_tree().process_frame
	await get_tree().process_frame
	if not is_inside_tree() or _scroll == null:
		return
	_scroll.scroll_vertical = int(_scroll.get_v_scroll_bar().max_value)


func _make_bubble(msg: Dictionary, group: bool) -> Control:
	var from_key := String(msg["from"])
	if from_key == "sistem":
		var c := CenterContainer.new()
		var pl := PanelContainer.new()
		pl.add_theme_stylebox_override("panel", UIKit.box(Color("#DDE6F0"), 18))
		var sl := UIKit.label(String(msg["text"]), 24, Color("#55657A"), HORIZONTAL_ALIGNMENT_CENTER)
		var sw: float = ThemeDB.fallback_font.get_string_size(String(msg["text"]), HORIZONTAL_ALIGNMENT_LEFT, -1, 24).x
		sl.custom_minimum_size.x = clampf(sw + 6.0, 40.0, 600.0)
		sl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		pl.add_child(sl)
		c.add_child(pl)
		return c
	var out: bool = bool(msg["out"])
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	row.alignment = BoxContainer.ALIGNMENT_END if out else BoxContainer.ALIGNMENT_BEGIN
	if not out and group:
		var av := UIKit.avatar(from_key, 66)
		av.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
		row.add_child(av)
	var bubble := PanelContainer.new()
	var col: Color = Color("#CFE5FF") if out else Color.WHITE
	var st := UIKit.box(col, 26, Color("#A9CBF0") if out else Color("#DDE6F0"), 2)
	st.content_margin_left = 20
	st.content_margin_right = 20
	bubble.add_theme_stylebox_override("panel", st)
	row.add_child(bubble)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 4)
	bubble.add_child(v)
	if not out and group:
		v.add_child(UIKit.label(DialogueManager.name_of(from_key), 24, DialogueManager.color_of(from_key)))
	var text := String(msg["text"])
	var is_deleted: bool = bool(msg.get("deleted", false))
	if is_deleted:
		v.add_child(UIKit.label("Pesan ini dihapus", 26, Color("#8A96A3"), HORIZONTAL_ALIGNMENT_LEFT, true))
	elif text != "" and _is_clue_msg(msg):
		v.add_child(_make_clue_widget())
	elif text != "":
		var l := UIKit.label(text, 30, UIKit.INK)
		var f: Font = ThemeDB.fallback_font
		var w: float = f.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, 30).x
		l.custom_minimum_size.x = clampf(w + 6.0, 40.0, 470.0)
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		v.add_child(l)
	var sticker := String(msg["sticker"])
	if sticker != "" and not is_deleted:
		var tr := UIKit.tex_rect(UIKit.load_tex("res://assets/emoji/%s.png" % sticker))
		tr.custom_minimum_size = Vector2(190, 190)
		v.add_child(tr)
	var stamp: String = String(msg["time"])
	if out:
		stamp = "Terkirim" + (" • Sudah dibaca" if bool(msg.get("read", false)) else "") + "  " + stamp
	if bool(msg.get("edited", false)):
		stamp += "  (diedit)"
	v.add_child(UIKit.label(stamp, 20, Color("#8A96A3"), HORIZONTAL_ALIGNMENT_RIGHT))
	if bool(msg.get("evidence", false)) or bool(msg.get("reported", false)) or bool(msg.get("flagged", false)):
		var tags := PackedStringArray()
		if bool(msg.get("flagged", false)):
			tags.append(String(msg.get("flag_label", "Ditandai perundungan")))
		if bool(msg.get("evidence", false)):
			tags.append("Bukti tersimpan")
		if bool(msg.get("reported", false)):
			tags.append("Sudah dilaporkan")
		var tag_lbl := UIKit.label(" • ".join(tags), 22, Color("#1F7A4D"), HORIZONTAL_ALIGNMENT_LEFT, true)
		tag_lbl.custom_minimum_size.x = 300.0
		v.add_child(tag_lbl)
	if String(msg.get("reaction", "")) != "":
		var rt := UIKit.tex_rect(UIKit.load_tex("res://assets/emoji/%s.png" % String(msg["reaction"])))
		rt.custom_minimum_size = Vector2(56, 56)
		v.add_child(rt)
	bubble.mouse_filter = Control.MOUSE_FILTER_STOP
	bubble.gui_input.connect(func(ev: InputEvent):
		if ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT:
			_open_actions(msg, out)
	)
	return row


## Menu aksi pada pesan: pesan sendiri bisa diedit atau dihapus; pesan teman bisa diberi reaksi.
func _open_actions(msg: Dictionary, out: bool) -> void:
	if bool(msg.get("deleted", false)) or current_thread == "":
		return
	AudioManager.play_sfx("click")
	var pop := PanelContainer.new()
	pop.add_theme_stylebox_override("panel", UIKit.box(Color.WHITE, 30, UIKit.BLUE, 4, true))
	pop.position = Vector2(70, 360)
	pop.size = Vector2(585, 500)
	add_child(pop)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 12)
	pop.add_child(v)
	if out:
		# Aktivitas Level 4: pesan Raka sendiri juga boleh diperiksa (mis. candaan yang menyinggung Dito).
		var out_rec: bool = _rescue_here() and String(msg.get("rid", "")) != "" and ChatRescue.is_recognize(phone.pending_activity["cfg"]) and not bool(phone.pending_activity["state"].get("done", false))
		var out_locked: bool = _rescue_here() and String(msg.get("rid", "")) != ""
		v.add_child(UIKit.label("Pesan kirimanmu", 32, UIKit.BLUE_DARK))
		if out_rec:
			var bro := UIKit.button(String(phone.pending_activity["cfg"].get("action_label", "Ini perundungan")), String(phone.pending_activity["cfg"].get("action_kind", "red")), 28, Vector2(0, 66))
			bro.pressed.connect(func():
				pop.queue_free()
				_rescue_act(msg, "recognize")
			)
			v.add_child(bro)
		if out_locked:
			var bc := UIKit.button("Batal", "soft", 28, Vector2(0, 66))
			bc.pressed.connect(func(): pop.queue_free())
			v.add_child(bc)
			return
		if String(msg["text"]) != "":
			var be := UIKit.button("Edit pesan", "primary", 28, Vector2(0, 70))
			be.pressed.connect(func():
				pop.queue_free()
				_edit_dialog(msg)
			)
			v.add_child(be)
		var bd := UIKit.button("Hapus pesan", "soft", 28, Vector2(0, 70))
		bd.pressed.connect(func():
			pop.queue_free()
			_delete_message(msg)
		)
		v.add_child(bd)
	else:
		v.add_child(UIKit.label("Beri reaksi", 32, UIKit.BLUE_DARK))
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 8)
		v.add_child(row)
		for st in REACTIONS:
			var rb := Button.new()
			rb.icon = UIKit.load_tex("res://assets/emoji/%s.png" % String(st))
			rb.expand_icon = true
			rb.custom_minimum_size = Vector2(100, 100)
			rb.focus_mode = Control.FOCUS_NONE
			var sv: String = String(st)
			rb.pressed.connect(func():
				msg["reaction"] = sv
				pop.queue_free()
				open_thread(current_thread)
			)
			row.add_child(rb)
		# Aktivitas Level 2: pesan teman bisa disimpan sebagai bukti atau dilaporkan.
		if _rescue_here() and String(msg.get("rid", "")) != "" and not bool(phone.pending_activity["state"].get("done", false)):
			if ChatRescue.is_recognize(phone.pending_activity["cfg"]):
				var brc := UIKit.button(String(phone.pending_activity["cfg"].get("action_label", "Ini perundungan")), String(phone.pending_activity["cfg"].get("action_kind", "red")), 28, Vector2(0, 66))
				brc.pressed.connect(func():
					pop.queue_free()
					_rescue_act(msg, "recognize")
				)
				v.add_child(brc)
			else:
				var bs := UIKit.button("Simpan bukti", "primary", 28, Vector2(0, 66))
				bs.pressed.connect(func():
					pop.queue_free()
					_rescue_act(msg, "save")
				)
				v.add_child(bs)
				var brp := UIKit.button("Laporkan", "red", 28, Vector2(0, 66))
				brp.pressed.connect(func():
					pop.queue_free()
					_rescue_act(msg, "report")
				)
				v.add_child(brp)
	var bb := UIKit.button("Batal", "soft", 28, Vector2(0, 66))
	bb.pressed.connect(func(): pop.queue_free())
	v.add_child(bb)


func _edit_dialog(msg: Dictionary) -> void:
	var pop := PanelContainer.new()
	pop.add_theme_stylebox_override("panel", UIKit.box(Color.WHITE, 30, UIKit.BLUE, 4, true))
	pop.position = Vector2(70, 380)
	pop.size = Vector2(585, 420)
	add_child(pop)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 12)
	pop.add_child(v)
	v.add_child(UIKit.label("Edit pesanmu", 32, UIKit.BLUE_DARK))
	var le := LineEdit.new()
	UIKit.style_input(le)
	le.text = String(msg["text"])
	le.add_theme_font_size_override("font_size", 28)
	le.custom_minimum_size = Vector2(0, 80)
	v.add_child(le)
	var warn := UIKit.label("", 22, UIKit.RED, HORIZONTAL_ALIGNMENT_LEFT, true)
	warn.visible = false
	v.add_child(warn)
	ProfanityFilter.attach(le, func(bad: String):
		warn.visible = bad != ""
		warn.text = ProfanityFilter.message(bad) if bad != "" else ""
	)
	var save := UIKit.button("Simpan", "yellow", 30, Vector2(0, 70))
	save.pressed.connect(func():
		var t := le.text.strip_edges()
		if ProfanityFilter.contains(t):
			AudioManager.play_sfx("wrong")
			return
		if t != "":
			msg["text"] = t
			msg["edited"] = true
		pop.queue_free()
		open_thread(current_thread)
	)
	v.add_child(save)
	var cancel := UIKit.button("Batal", "soft", 28, Vector2(0, 66))
	cancel.pressed.connect(func(): pop.queue_free())
	v.add_child(cancel)


## Menghapus pesan sendiri punya konsekuensi: tercatat di percakapan dan teman bereaksi.
func _delete_message(msg: Dictionary) -> void:
	var tid := current_thread
	if not phone.threads.has(tid):
		return
	msg["deleted"] = true
	msg["text"] = ""
	msg["sticker"] = ""
	DigitalFootprintManager.record(LevelManager.current_level, "Pesan dihapus", "Pesan yang dihapus mungkin sudah dibaca, disalin, atau discreenshot oleh penerima.", 1)
	var th: Dictionary = phone.threads[tid]
	phone.post(tid, "sistem", "Raka menghapus sebuah pesan.")
	var who := "naya" if bool(th["group"]) else "bima"
	phone.post_seq(tid, [[who, "Eh, kok dihapus? Ada apa, Raka?"]], 0.6)
	open_thread(tid)
