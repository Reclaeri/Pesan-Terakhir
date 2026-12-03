class_name FinalEvaluation
extends Control
## Evaluasi akhir offline: enam skenario baru, feedback edukatif, dan laporan.

const DATA_PATH := "res://data/endings/final_evaluation.json"

var _scenarios: Array = []
var _index: int = 0
var _total: int = 0
var _answers: Array = []
var _panel: Panel
var _progress: Label
var _material: Label
var _question: Label
var _options: VBoxContainer
var _feedback: Panel
var _feedback_label: Label
var _next: Button
var _answered: bool = false


func _ready() -> void:
	UIKit.full_rect(self)
	var bg := UIKit.background("res://assets/backgrounds/bg_sekolah.png")
	add_child(bg)
	var veil := ColorRect.new()
	veil.color = Color(1, 1, 1, 0.18)
	veil.mouse_filter = Control.MOUSE_FILTER_IGNORE
	UIKit.full_rect(veil)
	add_child(veil)
	_build_shell()
	_load_data()
	_show_question()


func _build_shell() -> void:
	_panel = Panel.new()
	_panel.add_theme_stylebox_override("panel", UIKit.box(Color("#F8F9FF"), 34, Color("#6E78E8"), 5, true))
	_panel.position = Vector2(150, 34)
	_panel.size = Vector2(1620, 1012)
	add_child(_panel)
	var header := UIKit.header_pill("Evaluasi Akhir", 1450, 42)
	header.position = Vector2(70, 24)
	_panel.add_child(header)
	_progress = UIKit.label("", 28, UIKit.BLUE_DARK, HORIZONTAL_ALIGNMENT_RIGHT)
	_progress.position = Vector2(1160, 39)
	_progress.size = Vector2(340, 50)
	_panel.add_child(_progress)
	_material = UIKit.label("", 30, UIKit.PURPLE_DARK, HORIZONTAL_ALIGNMENT_LEFT, true)
	_material.position = Vector2(90, 120)
	_material.size = Vector2(1440, 52)
	_panel.add_child(_material)
	_question = UIKit.label("", 36, UIKit.INK, HORIZONTAL_ALIGNMENT_LEFT, true)
	_question.position = Vector2(90, 180)
	_question.size = Vector2(1440, 125)
	_panel.add_child(_question)
	_options = VBoxContainer.new()
	_options.position = Vector2(90, 320)
	_options.size = Vector2(1440, 330)
	_options.add_theme_constant_override("separation", 12)
	_panel.add_child(_options)
	_feedback = Panel.new()
	_feedback.position = Vector2(90, 675)
	_feedback.size = Vector2(1440, 120)
	_feedback.add_theme_stylebox_override("panel", UIKit.box(Color("#EAF3FD"), 22, UIKit.BLUE_LIGHT, 3))
	_panel.add_child(_feedback)
	_feedback_label = UIKit.label("Pilih satu jawaban.", 28, UIKit.INK, HORIZONTAL_ALIGNMENT_LEFT, true)
	_feedback_label.position = Vector2(22, 10)
	_feedback_label.size = Vector2(1396, 100)
	_feedback.add_child(_feedback_label)
	_next = UIKit.button("Lanjut", "yellow", 34, Vector2(360, 88))
	_next.position = Vector2(630, 860)
	_next.size = Vector2(360, 88)
	_next.visible = false
	_next.pressed.connect(_next_question)
	_panel.add_child(_next)


func _load_data() -> void:
	var raw: Variant = UIKit.read_json(DATA_PATH)
	if typeof(raw) != TYPE_DICTIONARY:
		return
	var list: Variant = (raw as Dictionary).get("scenarios", [])
	if typeof(list) != TYPE_ARRAY:
		return
	for item in list:
		if typeof(item) == TYPE_DICTIONARY:
			_scenarios.append(item)


func _show_question() -> void:
	if _scenarios.is_empty():
		_feedback_label.text = "Data evaluasi belum tersedia."
		return
	_answered = false
	_next.visible = false
	UIKit.clear_children(_options)
	var scenario: Dictionary = _scenarios[_index]
	_progress.text = "Skenario %d dari %d" % [_index + 1, _scenarios.size()]
	_material.text = "Materi: " + String(scenario.get("material", ""))
	_question.text = String(scenario.get("question", ""))
	_feedback_label.text = "Pilih jawaban yang menurutmu paling aman dan peduli."
	_feedback.add_theme_stylebox_override("panel", UIKit.box(Color("#EAF3FD"), 22, UIKit.BLUE_LIGHT, 3))
	var opts: Variant = scenario.get("options", [])
	for item in opts:
		var option: Dictionary = item
		var btn := UIKit.button(String(option.get("text", "")), "white", 28, Vector2(0, 88))
		btn.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
		btn.pressed.connect(func(): _answer(option))
		_options.add_child(btn)


func _answer(option: Dictionary) -> void:
	if _answered:
		return
	_answered = true
	for child in _options.get_children():
		(child as Button).disabled = true
	var score := clampi(int(option.get("score", 0)), 0, 100)
	_total += score
	_answers.append({"id": String((_scenarios[_index] as Dictionary).get("id", "")), "score": score})
	var good := score >= 60
	_feedback_label.text = String(option.get("feedback", ""))
	_feedback.add_theme_stylebox_override("panel", UIKit.box(Color("#E6F6EC") if good else Color("#FFF1D6"), 22, UIKit.GREEN if good else UIKit.YELLOW_DARK, 3))
	_next.text = "Lihat hasil" if _index >= _scenarios.size() - 1 else "Skenario berikutnya"
	_next.visible = true
	AudioManager.play_sfx("correct" if good else "wrong")


func _next_question() -> void:
	if not _answered:
		return
	if _index >= _scenarios.size() - 1:
		_show_report()
		return
	_index += 1
	_show_question()


func _show_report() -> void:
	var mastered: Array = []
	var needs_review: Array = []
	var recommendations: Array = []
	for i in _scenarios.size():
		var scenario: Dictionary = _scenarios[i]
		var score := int(_answers[i].get("score", 0))
		if score >= 60:
			mastered.append(String(scenario.get("material", "")))
		else:
			needs_review.append(String(scenario.get("material", "")))
		recommendations.append(String(scenario.get("recommendation", "")))
	var percentage := int(round(100.0 * float(_total) / float(maxi(_scenarios.size() * 100, 1))))
	GameManager.set_final_evaluation({
		"score": _total,
		"percentage": percentage,
		"mastered": mastered,
		"needs_review": needs_review,
		"recommendations": recommendations,
		"answers": _answers,
	})
	_progress.text = "Selesai"
	_material.text = "Ringkasan pemahamanmu"
	_question.text = "Kamu mendapat %d dari %d poin (%d%%)." % [_total, _scenarios.size() * 100, percentage]
	UIKit.clear_children(_options)
	var summary := VBoxContainer.new()
	summary.add_theme_constant_override("separation", 8)
	_options.add_child(summary)
	_summary_section(summary, "Materi yang sudah dikuasai", mastered, "Belum ada materi yang melewati batas penguasaan.")
	_summary_section(summary, "Materi yang masih perlu dipelajari", needs_review, "Semua materi sudah melewati batas penguasaan.")
	_summary_section(summary, "Rekomendasi", recommendations, "Terus gunakan kebiasaan digital yang aman dan peduli.")
	_feedback_label.text = "Evaluasi ini hanya membantu melihat materi yang perlu dilatih lagi. Kamu selalu boleh mencoba kembali."
	_feedback.add_theme_stylebox_override("panel", UIKit.box(Color("#E6F6EC"), 22, UIKit.GREEN, 3))
	_next.visible = false
	var repeat := UIKit.button("ULANGI EVALUASI", "yellow", 30, Vector2(320, 82))
	repeat.position = Vector2(450, 865)
	repeat.pressed.connect(_restart)
	_panel.add_child(repeat)
	var menu := UIKit.button("MENU UTAMA", "soft", 30, Vector2(320, 82))
	menu.position = Vector2(850, 865)
	menu.pressed.connect(func(): SceneManager.go_menu())
	_panel.add_child(menu)


func _summary_section(parent: VBoxContainer, title: String, values: Array, empty_text: String) -> void:
	parent.add_child(UIKit.label(title + ":", 25, UIKit.BLUE_DARK))
	parent.add_child(UIKit.label("• " + ("\n• ".join(PackedStringArray(values)) if not values.is_empty() else empty_text), 23, UIKit.INK, HORIZONTAL_ALIGNMENT_LEFT, true))


func _restart() -> void:
	_index = 0
	_total = 0
	_answers = []
	for child in _panel.get_children():
		if child is Button and child != _next:
			child.queue_free()
	_show_question()
