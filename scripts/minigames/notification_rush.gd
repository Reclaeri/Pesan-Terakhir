class_name NotificationRush
extends CardSort
## NOTIFICATION RUSH (Prolog): seret notifikasi ke kategori Penting, Bisa nanti, atau Mencurigakan.
## Logika seret + penilaian tetap memakai CardSort (jawaban benar & skor TIDAK diubah).
## v2: kartu tampil seperti notifikasi HP (ikon pengirim + judul singkat), masuk satu per satu,
## ada animasi saat dipilih, ikon kategori berwarna konsisten, indikator progres "n/N",
## feedback visual (centang, bintang, ekspresi Raka) dan petunjuk tangan untuk kartu pertama.

const CAT_ICON_SIZE := Vector2(72, 72)

var _progress_pill: Panel
var _progress_label: Label
var _raka_face: TextureRect
var _tut: TutorialHint = null
var _tut_card: String = ""


func _instruction_voice() -> String:
	return "vo_14"


func _data_path() -> String:
	return "res://data/minigames/notification_rush.json"


func build() -> void:
	left_word = "Notifikasi"
	super.build()
	set_header(String(cfg.get("title", "")), String(cfg.get("instruction_short", cfg.get("instruction", ""))))
	instr_label.size.x = 1400.0
	_left_label.visible = false
	_build_progress()
	_build_raka_face()
	_restyle_cards()
	_restyle_zones()
	show_feedback("Seret notifikasi ke kotak yang tepat. Boleh juga klik kartu, lalu klik kotaknya.", true, false)
	_set_face("bingung")
	_stagger_cards()
	_start_tutorial()


# ------------------------------------------------------------------ gaya kartu
func _card_style(selected: bool) -> StyleBoxFlat:
	var sb := UIKit.box(Color("#FFF8DC") if selected else Color.WHITE, 26, UIKit.YELLOW_DARK if selected else Color("#CBD6F5"), 5 if selected else 3, true)
	sb.content_margin_left = 14
	sb.content_margin_right = 14
	return sb


func _restyle_cards() -> void:
	for id in _card_nodes:
		var n: Control = _card_nodes[id]
		var c: Dictionary = _cards[id]
		# buang label panjang bawaan; isi diganti baris notifikasi ringkas
		for ch in n.get_children():
			ch.queue_free()
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 14)
		row.mouse_filter = Control.MOUSE_FILTER_IGNORE
		n.add_child(row)
		var ic := AssetLib.rect(String(AssetLib.NOTIF_ICON.get(String(c.get("icon", "pesan")), "notif/ic_pesan")), Vector2(76, 76))
		row.add_child(ic)
		var col := VBoxContainer.new()
		col.add_theme_constant_override("separation", 0)
		col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		col.mouse_filter = Control.MOUSE_FILTER_IGNORE
		row.add_child(col)
		var title := UIKit.label(String(c.get("short", String(c["text"]).left(30))), 31, UIKit.INK)
		title.clip_text = true
		col.add_child(title)
		var body := UIKit.label(String(c["text"]), 28, Color("#5B6B8C"))
		body.clip_text = true
		body.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		body.custom_minimum_size = Vector2(430, 0)
		col.add_child(body)
		var dot := Panel.new()
		dot.add_theme_stylebox_override("panel", UIKit.box(UIKit.RED, 12))
		dot.custom_minimum_size = Vector2(22, 22)
		dot.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		dot.mouse_filter = Control.MOUSE_FILTER_IGNORE
		row.add_child(dot)
		n.add_theme_stylebox_override("panel", _card_style(false))


func _restyle_zones() -> void:
	for cid in _zones:
		var z: DropZone = _zones[cid]
		var cat: Dictionary = _cats[cid]
		var col := Color(String(cat.get("color", "#4A90D9")))
		var v: VBoxContainer = z.get_child(0) as VBoxContainer
		if v == null or v.get_child_count() < 2:
			continue
		var name_label: Label = v.get_child(0) as Label
		var desc_label: Label = v.get_child(1) as Label
		# ikon kategori di samping nama
		var head := HBoxContainer.new()
		head.add_theme_constant_override("separation", 14)
		head.mouse_filter = Control.MOUSE_FILTER_IGNORE
		v.remove_child(name_label)
		head.add_child(AssetLib.rect(String(AssetLib.NOTIF_ICON.get(String(cat.get("icon", "pesan")), "notif/ic_pesan")), CAT_ICON_SIZE))
		name_label.add_theme_font_size_override("font_size", 36)
		head.add_child(name_label)
		v.add_child(head)
		v.move_child(head, 0)
		# keterangan ringkas (teks panjang asli tetap dipakai pada feedback salah)
		if String(cat.get("short", "")) != "":
			desc_label.text = String(cat["short"])
			desc_label.add_theme_font_size_override("font_size", 30)
			desc_label.add_theme_color_override("font_color", col.darkened(0.45))


# ------------------------------------------------------------------ progres & ekspresi
func _build_progress() -> void:
	_progress_pill = Panel.new()
	_progress_pill.add_theme_stylebox_override("panel", UIKit.box(UIKit.BLUE_DARK, 30, Color.WHITE, 4, true))
	_progress_pill.position = Vector2(1480, 98)
	_progress_pill.size = Vector2(220, 60)
	_progress_pill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_child(_progress_pill)
	var chk := AssetLib.rect("notif/ic_pesan", Vector2(44, 44))
	chk.position = Vector2(14, 8)
	_progress_pill.add_child(chk)
	_progress_label = UIKit.label("", 34, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER)
	_progress_label.position = Vector2(56, 0)
	_progress_label.size = Vector2(150, 60)
	_progress_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_progress_pill.add_child(_progress_label)
	_update_progress()


func _update_progress() -> void:
	_progress_label.text = "%d/%d" % [_total - _remaining, _total]


func _build_raka_face() -> void:
	_raka_face = AssetLib.rect("raka/raka_senang", Vector2(104, 104))
	_raka_face.position = Vector2(8, -10)
	feedback_panel.add_child(_raka_face)
	feedback_label.position.x = 124.0
	feedback_label.size.x = 1190.0


func _set_face(expression: String) -> void:
	if _raka_face == null:
		return
	var t: Texture2D = AssetLib.raka(expression)
	if t != null:
		_raka_face.texture = t
		_raka_face.pivot_offset = _raka_face.size / 2.0
		var tw := _raka_face.create_tween()
		tw.tween_property(_raka_face, "scale", Vector2(1.18, 1.18), 0.1)
		tw.tween_property(_raka_face, "scale", Vector2.ONE, 0.14)


# ------------------------------------------------------------------ animasi masuk & pilih
func _stagger_cards() -> void:
	# Notifikasi muncul satu per satu seperti masuk ke HP (fade + pop + bunyi).
	var i: int = 0
	for id in _card_nodes:
		var n: Control = _card_nodes[id]
		n.modulate.a = 0.0
		var tw := n.create_tween()
		tw.tween_interval(0.45 * float(i))
		tw.tween_callback(func():
			if is_instance_valid(n):
				AudioManager.play_sfx("notif")
				n.pivot_offset = n.size / 2.0
				n.scale = Vector2(0.92, 0.92)
		)
		tw.tween_property(n, "modulate:a", 1.0, 0.25)
		tw.parallel().tween_property(n, "scale", Vector2.ONE, 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		i += 1


func select_card(id: String) -> void:
	super.select_card(id)
	if _card_nodes.has(id) and is_instance_valid(_card_nodes[id]) and not _placed.has(id):
		var n: Control = _card_nodes[id]
		n.pivot_offset = n.size / 2.0
		var tw := n.create_tween()
		tw.tween_property(n, "scale", Vector2(1.04, 1.04), 0.08)
		tw.tween_property(n, "scale", Vector2.ONE, 0.12)


# ------------------------------------------------------------------ penilaian (logika tetap di CardSort)
func zone_clicked(cat_id: String) -> void:
	_clear_tutorial()
	super.zone_clicked(cat_id)


func try_place(card_id: String, cat_id: String) -> void:
	_clear_tutorial()
	var was_placed: bool = _placed.has(card_id)
	var before_fail: int = int(_fails.get(card_id, 0))
	super.try_place(card_id, cat_id)
	if was_placed:
		return
	if _placed.has(card_id) and not was_placed:
		_on_correct(cat_id)
	elif int(_fails.get(card_id, 0)) > before_fail:
		_on_wrong(cat_id)


func _on_correct(cat_id: String) -> void:
	_update_progress()
	_set_face("senang")
	_pop_progress()
	if _zones.has(cat_id):
		var z: Control = _zones[cat_id]
		_fly_icon("hud/btn_check", z, Vector2(96, 96), -150.0)
		_fly_icon("rewards/star", z, Vector2(84, 84), -190.0, 0.12)


func _on_wrong(cat_id: String) -> void:
	_set_face("khawatir")
	if _zones.has(cat_id):
		var z: Control = _zones[cat_id]
		z.pivot_offset = z.size / 2.0
		var tw := z.create_tween()
		tw.tween_property(z, "modulate", Color(1.0, 0.82, 0.82), 0.12)
		tw.tween_property(z, "modulate", Color.WHITE, 0.35)


func _pop_progress() -> void:
	_progress_pill.pivot_offset = _progress_pill.size / 2.0
	var tw := _progress_pill.create_tween()
	tw.tween_property(_progress_pill, "scale", Vector2(1.15, 1.15), 0.1)
	tw.tween_property(_progress_pill, "scale", Vector2.ONE, 0.16)


## Ikon (centang/bintang) muncul di kotak kategori lalu melayang naik dan memudar.
func _fly_icon(rel: String, over: Control, sz: Vector2, rise: float, delay: float = 0.0) -> void:
	var r := AssetLib.rect(rel, sz)
	r.top_level = true
	r.z_index = 80
	var c: Vector2 = over.get_global_rect().get_center()
	r.position = c - sz / 2.0
	add_child(r)
	r.pivot_offset = sz / 2.0
	r.scale = Vector2(0.3, 0.3)
	r.modulate.a = 0.0
	var tw := r.create_tween()
	tw.tween_interval(delay)
	tw.tween_property(r, "modulate:a", 1.0, 0.08)
	tw.parallel().tween_property(r, "scale", Vector2.ONE, 0.28).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_property(r, "position:y", r.position.y + rise * 0.4, 0.45)
	tw.parallel().tween_property(r, "modulate:a", 0.0, 0.45)
	tw.tween_callback(r.queue_free)


# ------------------------------------------------------------------ petunjuk tangan (kartu pertama saja)
func _start_tutorial() -> void:
	if _card_nodes.is_empty():
		return
	# Kartu pertama di daftar (setelah diacak) dijadikan contoh: 1/2 pilih kartu, 2/2 klik kotaknya.
	var first_id: String = String(_card_nodes.keys()[0])
	_tut_card = first_id
	await get_tree().create_timer(0.45 * float(_card_nodes.size()) + 0.3).timeout
	if _done or _placed.has(first_id) or not _card_nodes.has(first_id) or not is_instance_valid(_card_nodes[first_id]):
		return
	_tut = TutorialHint.show_on(self, _card_nodes[first_id], {"step": 1, "total": 2, "style": "hand"})
	await _tut.completed
	if not is_inside_tree() or is_queued_for_deletion() or _done or _placed.has(first_id):
		return
	# Langkah 2 menyorot SEMUA kotak kategori (bukan satu jawaban), supaya pemain tetap berpikir sendiri.
	var grid: Control = _zones.values()[0].get_parent() as Control
	if grid != null:
		_tut = TutorialHint.show_on(self, grid, {"step": 2, "total": 2, "style": "none", "clear_on_click": false})


func _clear_tutorial() -> void:
	if _tut != null and is_instance_valid(_tut):
		_tut.clear()
	_tut = null
