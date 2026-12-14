class_name MiniGameBase
extends Control
## Dasar semua minigame / kartu tugas: bingkai layar penuh + pembantu pilihan.

signal finished(result: Dictionary)
signal _step(value)

var game_title: String = ""
var game_instruction: String = ""
var panel: Panel
var title_label: Label
var instr_label: Label
var content: Control
var feedback_panel: Panel
var feedback_label: Label
var feedback_icon: TextureRect
var continue_btn: Button
## Misi sampingan (dari offer_side_quest) memakai lencana kuning; tugas lain memakai lencana ungu.
var is_side: bool = false


## Hiasan latar: lingkaran lembut, titik-titik, dan kilau bintang. Digambar sekali, lalu melayang pelan.
class Decor extends Control:
	const CIRCLES := [
		[Vector2(110, 150), 210.0, 0.10], [Vector2(1810, 110), 170.0, 0.10],
		[Vector2(1760, 990), 250.0, 0.09], [Vector2(80, 970), 180.0, 0.12],
		[Vector2(960, 1150), 330.0, 0.07],
	]
	const SPARKLES := [
		[Vector2(44, 430), 22.0], [Vector2(1878, 560), 26.0], [Vector2(58, 790), 16.0],
		[Vector2(1872, 300), 18.0], [Vector2(310, 26), 14.0], [Vector2(1620, 1054), 18.0],
		[Vector2(1200, 24), 12.0],
	]

	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _draw() -> void:
		for c in CIRCLES:
			draw_circle(c[0], c[1], Color(1, 1, 1, c[2]))
		for ix in 25:
			for iy in 14:
				draw_circle(Vector2(30 + ix * 80, 20 + iy * 80), 2.5, Color(1, 1, 1, 0.12))
		for sp in SPARKLES:
			var ctr: Vector2 = sp[0]
			var r: float = sp[1]
			var pts := PackedVector2Array([
				ctr + Vector2(0, -r), ctr + Vector2(r * 0.25, -r * 0.25), ctr + Vector2(r, 0), ctr + Vector2(r * 0.25, r * 0.25),
				ctr + Vector2(0, r), ctr + Vector2(-r * 0.25, r * 0.25), ctr + Vector2(-r, 0), ctr + Vector2(-r * 0.25, -r * 0.25),
			])
			draw_colored_polygon(pts, Color(1.0, 0.89, 0.48, 0.9))


func _ready() -> void:
	UIKit.full_rect(self)
	mouse_filter = Control.MOUSE_FILTER_STOP
	var extra: Variant = get_meta("extra", {})
	is_side = typeof(extra) == TYPE_DICTIONARY and bool((extra as Dictionary).get("side", false))
	_build_backdrop()
	panel = Panel.new()
	panel.add_theme_stylebox_override("panel", UIKit.skin_box("card", Color.WHITE, true))
	panel.position = Vector2(80, 50)
	panel.size = Vector2(1760, 980)
	add_child(panel)
	_build_header_band()
	title_label = UIKit.label(game_title, 52, UIKit.PURPLE_DARK)
	title_label.position = Vector2(50, 22)
	title_label.size = Vector2(1660, 66)
	panel.add_child(title_label)
	instr_label = UIKit.label(game_instruction, 30, UIKit.INK, HORIZONTAL_ALIGNMENT_LEFT, true)
	instr_label.position = Vector2(50, 92)
	instr_label.size = Vector2(1660, 76)
	panel.add_child(instr_label)
	content = Control.new()
	content.position = Vector2(50, 175)
	content.size = Vector2(1660, 680)
	panel.add_child(content)
	feedback_panel = Panel.new()
	feedback_panel.position = Vector2(50, 868)
	feedback_panel.size = Vector2(1440, 92)
	feedback_panel.add_theme_stylebox_override("panel", UIKit.box(Color("#EAF3FD"), 22, UIKit.BLUE_LIGHT, 3))
	panel.add_child(feedback_panel)
	feedback_label = UIKit.label("", 28, UIKit.INK, HORIZONTAL_ALIGNMENT_LEFT, true)
	feedback_label.position = Vector2(20, 6)
	feedback_label.size = Vector2(1280, 82)
	feedback_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	feedback_panel.add_child(feedback_label)
	feedback_icon = UIKit.tex_rect(UIKit.feedback_texture(true), TextureRect.STRETCH_KEEP_ASPECT_CENTERED)
	feedback_icon.position = Vector2(1332, 8)
	feedback_icon.size = Vector2(76, 76)
	feedback_icon.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	feedback_panel.add_child(feedback_icon)
	continue_btn = UIKit.button("Lanjut", "yellow", 36, Vector2(210, 92))
	continue_btn.position = Vector2(1510, 868)
	continue_btn.size = Vector2(210, 92)
	continue_btn.visible = false
	panel.add_child(continue_btn)
	UIKit.pop_in(panel, 0.25)
	_build_badge()
	build()


## Latar layar penuh: gradasi ungu-biru + hiasan, supaya kartu tugas tidak tampil polos.
func _build_backdrop() -> void:
	var top := Color("#6A5CE8") if is_side else Color("#4F6FE0")
	var bottom := Color("#2E86E6") if is_side else Color("#3A52C4")
	var bg := UIKit.gradient_bg(top, bottom)
	bg.modulate.a = 0.97
	add_child(bg)
	var deco := Decor.new()
	UIKit.full_rect(deco)
	add_child(deco)
	var t := deco.create_tween().set_loops()
	t.tween_property(deco, "position:y", 12.0, 3.2).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	t.tween_property(deco, "position:y", -6.0, 3.2).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)


## Pita judul di dalam kartu: krem hangat untuk misi sampingan, lavender untuk tugas lain.
func _build_header_band() -> void:
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color("#FFF4D6") if is_side else Color("#EEEAFF")
	sb.border_color = Color("#FFC93C") if is_side else Color("#C9C2FF")
	sb.border_width_bottom = 5
	sb.corner_radius_top_left = 40
	sb.corner_radius_top_right = 40
	var band := Panel.new()
	band.add_theme_stylebox_override("panel", sb)
	band.position = Vector2(26, 26)
	band.size = Vector2(1708, 150)
	band.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_child(band)


## Lencana di tepi atas kartu: "MISI SAMPINGAN" (bintang kuning) atau "TANTANGAN" (target ungu).
func _build_badge() -> void:
	var badge := Panel.new()
	var fill := UIKit.YELLOW if is_side else UIKit.PURPLE
	var edge := Color("#C98A00") if is_side else UIKit.PURPLE_DARK
	badge.add_theme_stylebox_override("panel", UIKit.box(fill, 30, edge, 5, true))
	badge.size = Vector2(500, 60)
	badge.position = Vector2(960.0 - 250.0, 4.0)
	badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(badge)
	var icon: Control
	if is_side:
		icon = MissionTracker.SideStar.new()
	else:
		icon = MissionTracker.TargetIcon.new()
	icon.position = Vector2(26, 3)
	icon.size = Vector2(54, 54)
	badge.add_child(icon)
	var txt := UIKit.label("MISI SAMPINGAN" if is_side else "TANTANGAN", 32, Color("#5A3200") if is_side else Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER)
	txt.position = Vector2(86, 0)
	txt.size = Vector2(390, 60)
	txt.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	badge.add_child(txt)
	badge.position.y = -70.0
	var t := badge.create_tween()
	t.tween_property(badge, "position:y", 4.0, 0.45).set_delay(0.12).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


## Override.
func build() -> void:
	pass


func set_header(t: String, i: String) -> void:
	title_label.text = t
	instr_label.text = i


func show_feedback(text: String, good: bool = true, sound: bool = true) -> void:
	feedback_label.text = text
	feedback_icon.texture = UIKit.feedback_texture(good)
	feedback_label.add_theme_color_override("font_color", Color("#1F7A4D") if good else Color("#A8402A"))
	feedback_panel.add_theme_stylebox_override("panel", UIKit.box(Color("#E6F6EC") if good else Color("#FFF1D6"), 22, UIKit.GREEN if good else UIKit.YELLOW_DARK, 3))
	if sound:
		AudioManager.play_sfx("correct" if good else "wrong")
		AudioManager.play_feedback_voice(good)
	UIKit.pop_in(feedback_panel, 0.18)


func wait_continue(text: String = "Lanjut") -> void:
	continue_btn.text = text
	continue_btn.visible = true
	await continue_btn.pressed
	continue_btn.visible = false


## Pilihan tunggal. options: [{"text","good"(bool),"why"(String),...}]. retry: ulangi sampai benar.
func single_choice(prompt: String, options: Array, retry: bool = true) -> Dictionary:
	UIKit.clear_children(content)
	var v := VBoxContainer.new()
	v.size = Vector2(1660, 660)
	v.add_theme_constant_override("separation", 16)
	content.add_child(v)
	v.add_child(UIKit.label(prompt, 36, UIKit.INK, HORIZONTAL_ALIGNMENT_LEFT, true))
	var btns: Array = []
	for o in options:
		var b := UIKit.button(String(o["text"]), "white", 32, Vector2(0, 96))
		b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		var opt: Dictionary = o
		b.pressed.connect(func(): _step.emit(opt))
		v.add_child(b)
		btns.append(b)
	var tries := 0
	while true:
		var chosen: Dictionary = await _step
		tries += 1
		var good: bool = bool(chosen.get("good", true))
		show_feedback(String(chosen.get("why", "")), good)
		if good or not retry:
			for b in btns:
				b.disabled = true
			return {"option": chosen, "tries": tries, "good": good}
	return {}


## Pilih beberapa. items: [{"id","text","good","why"}]. Selesai jika semua pilihan tepat atau setelah 3 percobaan.
func multi_select(prompt: String, items: Array, check_text: String = "Periksa") -> Dictionary:
	UIKit.clear_children(content)
	var v := VBoxContainer.new()
	v.size = Vector2(1660, 660)
	v.add_theme_constant_override("separation", 12)
	content.add_child(v)
	v.add_child(UIKit.label(prompt, 34, UIKit.INK, HORIZONTAL_ALIGNMENT_LEFT, true))
	var btns: Array = []
	for it in items:
		var b := UIKit.button(String(it["text"]), "white", 29, Vector2(0, 80))
		b.toggle_mode = true
		b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.toggled.connect(func(on: bool): UIKit.style_button(b, "yellow" if on else "white"))
		v.add_child(b)
		btns.append(b)
	var check := UIKit.button(check_text, "green", 34, Vector2(380, 84))
	check.pressed.connect(func(): _step.emit(true))
	v.add_child(check)
	var mistakes := 0
	while true:
		await _step
		var ok := true
		var msgs: Array = []
		for i in items.size():
			var on: bool = btns[i].button_pressed
			var good: bool = bool(items[i]["good"])
			if on != good:
				ok = false
				if on and not good:
					msgs.append(String(items[i].get("why", "")))
		if ok:
			show_feedback("Tepat sekali! " + String(items[0].get("all_good", "")), true)
			break
		mistakes += 1
		if mistakes >= 3:
			for i in items.size():
				btns[i].button_pressed = bool(items[i]["good"])
			show_feedback("Ini jawaban yang tepat. Perhatikan pilihan yang menyala kuning.", false)
			break
		var m := "Belum tepat. "
		if msgs.size() > 0:
			m += String(msgs[0])
		else:
			m += "Masih ada pilihan tepat yang belum kamu pilih."
		show_feedback(m, false)
	for b in btns:
		b.disabled = true
	check.disabled = true
	return {"mistakes": mistakes, "score": clampi(100 - 30 * mistakes, 10, 100)}


func complete(result: Dictionary) -> void:
	AudioManager.play_sfx("reward")
	finished.emit(result)
