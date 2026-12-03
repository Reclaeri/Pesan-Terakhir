class_name ReportApp
extends PhoneApp
## REPORT: ringkasan tindakan, riwayat keputusan, bantuan & pelaporan.

var _tab: String = "ringkasan"
var _body: VBoxContainer
var _tab_btns: Dictionary = {}


func build() -> void:
	set_title("REPORT")
	var bar := HBoxContainer.new()
	bar.position = Vector2(14, 10)
	bar.size = Vector2(697, 70)
	bar.add_theme_constant_override("separation", 8)
	content.add_child(bar)
	for t in [["ringkasan", "Ringkasan"], ["riwayat", "Riwayat"], ["bantuan", "Bantuan"]]:
		var b := UIKit.button(String(t[1]), "soft", 26, Vector2(0, 66))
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
	_select("ringkasan")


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
	var pc := PanelContainer.new()
	var col := Color.WHITE
	if good == 1:
		col = Color("#E6F6EC")
	elif good == 0:
		col = Color("#FFF1D6")
	pc.add_theme_stylebox_override("panel", UIKit.box(col, 20, UIKit.BLUE_LIGHT, 2))
	pc.add_child(UIKit.label(text, 28, UIKit.INK, HORIZONTAL_ALIGNMENT_LEFT, true))
	return pc


func _summary() -> void:
	_body.add_child(UIKit.label("Langkah baik yang sudah kamu lakukan:", 30, UIKit.BLUE_DARK, HORIZONTAL_ALIGNMENT_LEFT, true))
	var names := {
		"checked_fake_news": "Memeriksa berita sebelum membagikan",
		"helped_bima": "Membantu Bima",
		"protected_privacy": "Melindungi privasi teman",
		"resolved_conflict": "Menyelesaikan konflik dengan baik",
		"supported_friend": "Mengajak teman bergabung",
		"asked_teacher_for_help": "Meminta bantuan Bu Rani",
	}
	for k in GameManager.FLAG_NAMES:
		var on: bool = GameManager.get_flag(k)
		_body.add_child(_card(("Sudah: " if on else "Belum: ") + String(names[k]), 1 if on else 0))
	_body.add_child(_card("Level selesai: %d dari 6  |  Total skor: %d" % [LevelManager.completed.size(), ScoreManager.total_score()]))


func _history() -> void:
	if ChoiceManager.history.is_empty():
		_body.add_child(_card("Belum ada keputusan yang tercatat."))
		return
	var i := ChoiceManager.history.size() - 1
	while i >= 0:
		var h: Dictionary = ChoiceManager.history[i]
		_body.add_child(_card("Level %d: %s" % [int(h["level"]), String(h["text"])], 1 if h["good"] else 0))
		i -= 1


func _help() -> void:
	_body.add_child(_card("Kalau ada pesan atau foto yang menyakitkan, jangan sebarkan. Simpan bukti, lalu ceritakan pada orang dewasa yang kamu percaya, seperti Bu Rani, orang tua, atau kakak."))
	_body.add_child(UIKit.label("Laporkan masalah:", 30, UIKit.BLUE_DARK))
	if phone.report_actions.is_empty():
		_body.add_child(_card("Belum ada hal yang perlu dilaporkan saat ini."))
		return
	for a in phone.report_actions:
		var id := String(a["id"])
		var done: bool = phone.report_done.has(id)
		var b := UIKit.button(String(a["label"]) + (" (terkirim)" if done else ""), "green" if done else "yellow", 28, Vector2(0, 90))
		b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		b.disabled = done
		b.pressed.connect(func():
			phone.report_done.append(id)
			phone.report_sent.emit(id)
			AudioManager.play_sfx("sent")
			_select("bantuan")
		)
		_body.add_child(b)
