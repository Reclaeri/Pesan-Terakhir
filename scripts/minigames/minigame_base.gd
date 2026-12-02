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


func _ready() -> void:
	UIKit.full_rect(self)
	mouse_filter = Control.MOUSE_FILTER_STOP
	var dim := ColorRect.new()
	dim.color = Color(0.12, 0.13, 0.38, 0.6)
	UIKit.full_rect(dim)
	add_child(dim)
	panel = Panel.new()
	panel.add_theme_stylebox_override("panel", UIKit.skin_box("card", Color.WHITE, true))
	panel.position = Vector2(80, 50)
	panel.size = Vector2(1760, 980)
	add_child(panel)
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
	build()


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
