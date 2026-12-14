class_name DialogueBox
extends Control
## Kotak dialog ringkas di kiri-bawah layar. Klik / Spasi / Enter untuk lanjut.
##
## Perubahan v2 (kompatibel dengan pemanggil lama: play(lines), line_started, finished, split_text):
##  - Ukuran ADAPTIF mengikuti panjang teks, dan tidak pernah melewati SAFE_RIGHT
##    sehingga panel Hubungan (x >= 1046) tidak tertutup.
##  - Baris dapat membawa ekspresi Raka: [who, text, "senang"] atau {"who","text","emo","voice"}.
##    Bila tidak ditulis, ekspresi ditebak dari isi kalimat (hanya untuk Raka).
##  - Mode: "normal" (ringkas), "tutorial" (lebih kecil, naik ke atas bila menutupi sorotan),
##    "feedback" (pil kecil otomatis hilang).
##  - avoid(rects): daftar area yang tidak boleh tertutup; kotak pindah ke posisi lain bila bertabrakan.
##  - Voice-over: AudioManager.play_voice(id) dipanggil bila baris punya "voice" (diam bila file belum ada).

signal line_started(who: String)
signal finished
signal _advance

const MODE_NORMAL := "normal"
const MODE_TUTORIAL := "tutorial"
const MODE_FEEDBACK := "feedback"

## Batas aman: panel Hubungan di level mulai x=1046, jadi dialog berhenti sebelum itu.
const SAFE_LEFT := 40.0
const SAFE_RIGHT := 1030.0
const FONT_SIZE := 34
const MAX_LINE_CHARS := 70
const HINT_SIZE := 48.0
const NARR_ICON := 68.0

var mode: String = MODE_NORMAL
var _avoid: Array = []
var _panel: Panel
var _name_tag: Panel
var _name_label: Label
var _text: Label
var _hint: TextureRect
var _hint_tween: Tween
var _avatar_holder: Control
var _typing: bool = false
var _tween: Tween
var _open: bool = false
var _font: Font


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_font = ThemeDB.fallback_font
	_panel = Panel.new()
	_panel.add_theme_stylebox_override("panel", _box_for("sistem"))
	_panel.gui_input.connect(_on_panel_input)
	_panel.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	add_child(_panel)
	_avatar_holder = Control.new()
	_avatar_holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_panel.add_child(_avatar_holder)
	_name_tag = Panel.new()
	_name_tag.add_theme_stylebox_override("panel", UIKit.box(UIKit.YELLOW, 18, UIKit.YELLOW_DARK, 3))
	_name_tag.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_panel.add_child(_name_tag)
	_name_label = UIKit.label("", 30, UIKit.INK, HORIZONTAL_ALIGNMENT_CENTER)
	_name_label.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_name_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_name_tag.add_child(_name_label)
	_text = UIKit.label("", FONT_SIZE, UIKit.INK, HORIZONTAL_ALIGNMENT_LEFT, true)
	_panel.add_child(_text)
	# Petunjuk lanjut: panah kecil di dalam bubble (tanpa teks), berkedip pelan.
	_hint = UIKit.tex_rect(UIKit.kit("arrow_right"))
	_hint.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_hint.size = Vector2(HINT_SIZE, HINT_SIZE)
	_hint.modulate = Color.WHITE  # ikon panah sudah berwarna biru; jangan dikalikan lagi (jadi kusam)
	_panel.add_child(_hint)
	_hint_tween = create_tween().set_loops()
	_hint_tween.tween_property(_hint, "modulate:a", 0.35, 0.6)
	_hint_tween.tween_property(_hint, "modulate:a", 1.0, 0.6)
	_panel.visible = false


## Atur mode tampilan untuk dialog berikutnya.
func set_mode(m: String) -> void:
	mode = m if m in [MODE_NORMAL, MODE_TUTORIAL, MODE_FEEDBACK] else MODE_NORMAL


## Daftarkan area layar (Rect2, koordinat desain 1920x1080) yang tidak boleh tertutup dialog.
func avoid(rects: Array) -> void:
	_avoid = rects.duplicate()


func _on_panel_input(ev: InputEvent) -> void:
	if ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT:
		_click()


func _input(ev: InputEvent) -> void:
	if not _open or mode == MODE_FEEDBACK:
		return
	if ev is InputEventKey and ev.pressed and not ev.echo and (ev.keycode == KEY_SPACE or ev.keycode == KEY_ENTER or ev.keycode == KEY_KP_ENTER):
		get_viewport().set_input_as_handled()
		_click()


func _click() -> void:
	if _typing:
		if _tween:
			_tween.kill()
		_text.visible_ratio = 1.0
		_typing = false
		_hint.visible = mode != MODE_FEEDBACK
	else:
		_advance.emit()


## Kalimat panjang dipecah per kalimat menjadi beberapa kotak pendek (maks. sekitar MAX_LINE_CHARS huruf).
static func split_text(text: String) -> Array:
	if text.length() <= MAX_LINE_CHARS:
		return [text]
	var sentences: Array = []
	var cur := ""
	var n: int = text.length()
	for i in n:
		var ch: String = text.substr(i, 1)
		cur += ch
		if (ch == "." or ch == "!" or ch == "?") and i + 2 < n and text.substr(i + 1, 1) == " ":
			var nxt: String = text.substr(i + 2, 1)
			if nxt != nxt.to_lower():
				sentences.append(cur.strip_edges())
				cur = ""
	if cur.strip_edges() != "":
		sentences.append(cur.strip_edges())
	var out: Array = []
	var buf := ""
	for s in sentences:
		if buf == "":
			buf = String(s)
		elif (buf + " " + String(s)).length() <= MAX_LINE_CHARS:
			buf += " " + String(s)
		else:
			out.append(buf)
			buf = String(s)
	if buf != "":
		out.append(buf)
	return out if not out.is_empty() else [text]


## Tebak ekspresi Raka dari isi kalimat bila penulis dialog tidak menyebutkannya.
static func guess_emotion(who: String, text: String) -> String:
	if who != "raka" and who != "kamu":
		return ""
	var t := text.to_lower()
	for k in ["awas", "bahaya", "hati-hati", "curiga", "penipuan", "palsu"]:
		if t.contains(k):
			return "khawatir"
	for k in ["hebat", "berhasil", "yeay", "hore", "bagus", "benar", "selamat", "mantap"]:
		if t.contains(k):
			return "senang"
	for k in ["maaf", "sedih", "kasihan"]:
		if t.contains(k):
			return "sedih"
	for k in ["kesal", "marah", "tidak adil"]:
		if t.contains(k):
			return "marah"
	if t.contains("?"):
		return "bingung"
	return "senang"


func _box_for(who: String) -> StyleBox:
	var map := {"raka": "bubbles/bubble_raka", "kamu": "bubbles/bubble_raka", "naya": "bubbles/bubble_naya",
		"caca": "bubbles/bubble_naya", "sistem": "bubbles/bubble_robot"}
	if who == "narator":
		map["narator"] = "bubbles/panel_subtitle_bersih"
	var rel: String = String(map.get(who, ""))
	var tex: Texture2D = AssetLib.tex(rel) if rel != "" else null
	if tex == null:
		return UIKit.box(Color(1, 1, 1, 0.97), 30, UIKit.BLUE, 5, true)
	var sb := StyleBoxTexture.new()
	sb.texture = tex
	var m: float = minf(46.0, minf(tex.get_width(), tex.get_height()) * 0.4)
	sb.texture_margin_left = 90.0 if who == "narator" else m
	sb.texture_margin_right = m
	sb.texture_margin_top = m
	sb.texture_margin_bottom = m
	return sb


func _wrapped_lines(text: String, width: float, font_size: int) -> int:
	if _font == null:
		return 3
	var sz: Vector2 = _font.get_multiline_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, width, font_size)
	var lh: float = _font.get_height(font_size)
	return maxi(1, int(round(sz.y / maxf(lh, 1.0))))


func play(lines: Array) -> void:
	_open = true
	_panel.visible = true
	for item in lines:
		var who: String = "narator"
		var text: String = ""
		var emo: String = ""
		var voice: String = ""
		if item is Array:
			who = String(item[0])
			text = String(item[1])
			if item.size() > 2:
				emo = String(item[2])
			if item.size() > 3:
				voice = String(item[3])
		elif item is Dictionary:
			who = String(item.get("who", "narator"))
			text = String(item.get("text", ""))
			emo = String(item.get("emo", ""))
			voice = String(item.get("voice", ""))
		else:
			text = String(item)
		for chunk in split_text(text):
			_show_line(who, String(chunk), emo, voice)
			if mode == MODE_FEEDBACK:
				await get_tree().create_timer(clampf(0.9 + chunk.length() / 40.0, 1.4, 3.2)).timeout
			else:
				await _advance
	_open = false
	_panel.visible = false
	finished.emit()


func _show_line(who: String, text: String, emo: String = "", voice: String = "") -> void:
	line_started.emit(who)
	UIKit.clear_children(_avatar_holder)
	var nm: String = DialogueManager.name_of(who)
	_name_tag.visible = nm != "" and mode != MODE_FEEDBACK
	_name_label.text = nm
	_name_label.add_theme_color_override("font_color", DialogueManager.color_of(who))
	_panel.add_theme_stylebox_override("panel", _box_for(who))
	# --- ekspresi / avatar ---
	var expression: String = emo if emo != "" else guess_emotion(who, text)
	var av_size: int = 0
	if mode != MODE_FEEDBACK:
		if (who == "raka" or who == "kamu") and AssetLib.has_raka(expression) and AssetLib.raka(expression) != null:
			av_size = 150 if mode == MODE_NORMAL else 112
			var face := AssetLib.rect(AssetLib.RAKA[expression], Vector2(av_size, av_size))
			_avatar_holder.add_child(face)
		elif DialogueManager.avatar_texture(who) != null:
			av_size = 112 if mode == MODE_NORMAL else 92
			_avatar_holder.add_child(UIKit.avatar(who, av_size))
	# Ikon megafon narator digambar terpisah (tidak ikut melar bersama tekstur panel).
	if who == "narator" and mode != MODE_FEEDBACK:
		var mega: TextureRect = UIKit.tex_rect(UIKit.kit("megaphone"))
		mega.custom_minimum_size = Vector2(NARR_ICON, NARR_ICON)
		mega.size = Vector2(NARR_ICON, NARR_ICON)
		mega.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
		_avatar_holder.add_child(mega)
	# --- ukuran adaptif ---
	var fs: int = FONT_SIZE if mode == MODE_NORMAL else 30
	var pad_l: float = 36.0 + (float(av_size) + 14.0 if av_size > 0 else 0.0)
	if who == "narator":
		pad_l = 104.0  # ruang untuk ikon megafon pada panel subtitle
	var pad_r: float = 36.0 if mode == MODE_FEEDBACK else 112.0  # ruang panah lanjut di dalam bubble
	var max_w: float = SAFE_RIGHT - SAFE_LEFT
	var text_max: float = max_w - pad_l - pad_r
	var one_line: float = _font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x if _font != null else 600.0
	var text_w: float = clampf(one_line + 8.0, 300.0, text_max)
	var n_lines: int = _wrapped_lines(text, text_w, fs)
	var line_h: float = _font.get_height(fs) if _font != null else 44.0
	var text_h: float = float(n_lines) * line_h
	var hint_h: float = 0.0
	var w: float = pad_l + text_w + pad_r
	var h: float = maxf(text_h + 62.0 + hint_h, float(av_size) + 40.0)
	_panel.size = Vector2(w, h)
	_place(w, h)
	if av_size > 0:
		_avatar_holder.position = Vector2(26, h - float(av_size) - 22.0)
	elif who == "narator":
		_avatar_holder.position = Vector2(28, (h - NARR_ICON) * 0.5)
	else:
		_avatar_holder.position = Vector2.ZERO
	_name_tag.size = Vector2(maxf(160.0, _name_label_width(nm)), 52)
	_name_tag.position = Vector2(pad_l - 6.0, -30)
	_text.add_theme_font_size_override("font_size", fs)
	_text.position = Vector2(pad_l, 26)
	_text.size = Vector2(text_w, text_h)
	_hint.visible = false
	_hint.size = Vector2(HINT_SIZE, HINT_SIZE)
	_hint.position = Vector2(w - 54.0 - HINT_SIZE, (h - HINT_SIZE) * 0.5)
	_text.text = text
	_text.visible_ratio = 0.0
	UIKit.pop_in(_panel, 0.18)
	if voice != "":
		AudioManager.play_voice(voice)
	_typing = true
	if _tween:
		_tween.kill()
	_tween = create_tween()
	_tween.tween_property(_text, "visible_ratio", 1.0, maxf(0.2, text.length() / 80.0))
	_tween.finished.connect(func():
		_typing = false
		_hint.visible = mode != MODE_FEEDBACK
	)


func _name_label_width(nm: String) -> float:
	if _font == null or nm == "":
		return 160.0
	return _font.get_string_size(nm, HORIZONTAL_ALIGNMENT_LEFT, -1, 30).x + 48.0


## Posisi: kiri-bawah. Bila menimpa area `avoid`, coba kiri-atas lalu atas-tengah.
func _place(w: float, h: float) -> void:
	var bottom_y: float = 1040.0 - h
	var cands: Array = [Vector2(SAFE_LEFT, bottom_y), Vector2(SAFE_LEFT, 150.0), Vector2(SAFE_LEFT, 560.0)]
	if mode == MODE_FEEDBACK:
		cands = [Vector2(SAFE_LEFT, 150.0), Vector2(SAFE_LEFT, bottom_y)]
	elif mode == MODE_TUTORIAL:
		cands = [Vector2(SAFE_LEFT, bottom_y), Vector2(SAFE_LEFT, 150.0)]
	var chosen: Vector2 = cands[0]
	for c in cands:
		var r := Rect2(c, Vector2(w, h)).grow(10.0)
		var clash := false
		for a in _avoid:
			if a is Rect2 and r.intersects(a):
				clash = true
				break
		if not clash:
			chosen = c
			break
	_panel.position = chosen
