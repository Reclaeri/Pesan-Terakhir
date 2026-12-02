extends Node
## Status permainan, flag keputusan, perpindahan scene, dan penyelesaian level.

const FLAG_NAMES := ["checked_fake_news", "helped_bima", "protected_privacy", "resolved_conflict", "supported_friend", "asked_teacher_for_help"]
const LEVEL_FLAG := {1: "checked_fake_news", 2: "helped_bima", 3: "protected_privacy", 4: "resolved_conflict", 5: "supported_friend", 6: "asked_teacher_for_help"}
## Flag tambahan: aktif hanya jika pemain benar-benar memilih tindakan tersebut.
const EXTRA_FLAGS := ["shared_unverified", "belittled_bima", "laughed_at_bima", "insulted_dito", "reminded_dito", "left_photo_saved", "joked_about_photo", "sent_angry_sticker", "refused_bima", "half_hearted_invite"]
## Flag yang direset saat sebuah level dimulai (agar mengulang level tidak membawa sisa lama).
const LEVEL_EXTRA := {
	1: ["shared_unverified"],
	2: ["belittled_bima", "laughed_at_bima", "insulted_dito", "reminded_dito"],
	3: ["left_photo_saved", "joked_about_photo"],
	4: ["sent_angry_sticker"],
	5: ["refused_bima", "half_hearted_invite"],
}
const SCENE_MENU := "res://scenes/menu/main_menu.tscn"
const SCENE_SELECT := "res://scenes/menu/level_select.tscn"
const SCENE_PROLOGUE := "res://scenes/levels/prologue/prologue.tscn"
const SCENE_RESULT := "res://scenes/levels/level_result.tscn"
const SCENE_ENDING := "res://scenes/endings/ending_screen.tscn"
const SCENE_EVALUATION := "res://scenes/endings/final_evaluation.tscn"

var flags: Dictionary = {}
var history: Array = []
var prologue_done: bool = false
var game_completed: bool = false
var last_result: Dictionary = {}
var photo_privacy: String = "teman"
## Catatan investigasi (aplikasi Notes): {level, text, source}. Tidak duplikat.
var notes: Array = []
## Misi sampingan yang sudah selesai: id -> skor.
var side_done: Dictionary = {}
## Jejak Digital: tindakan nyata pemain yang masih bisa berdampak setelah pesan/foto dihapus.
var digital_footprint: Array = []
## Poin tanggung jawab digital: tambahan dari tindakan baik dan misi sampingan.
var responsibility_points: int = 0
var final_evaluation: Dictionary = {}
## Dokumen kelompok Level 5: {"members","access","assign","tasks"}. Dipakai aplikasi Dokumen.
var doc_state: Dictionary = {}
## Kontak yang diblokir pemain: id -> true.
var blocked: Dictionary = {}
var _booted: bool = false
var _busy: bool = false
var _layer: CanvasLayer
var _fade: ColorRect


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	reset_state()
	_layer = CanvasLayer.new()
	_layer.layer = 100
	add_child(_layer)
	_fade = ColorRect.new()
	_fade.color = Color("#DCEBFA")
	_fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_fade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_fade.modulate.a = 0.0
	_layer.add_child(_fade)


## Dipanggil sekali dari Main Menu: memuat pengaturan volume tersimpan.
func boot_once() -> void:
	if _booted:
		return
	_booted = true
	SaveManager.load_settings()


func reset_state() -> void:
	flags = {}
	for n in FLAG_NAMES:
		flags[n] = false
	for n in EXTRA_FLAGS:
		flags[n] = false
	history = []
	prologue_done = false
	game_completed = false
	last_result = {}
	photo_privacy = "teman"
	notes = []
	side_done = {}
	digital_footprint = []
	responsibility_points = 0
	doc_state = {}
	blocked = {}
	final_evaluation = {}


func award_points(n: int) -> void:
	responsibility_points += n


func _side_reward(id: String, score: int) -> int:
	var base := 10
	var divisor := 10
	var file := FileAccess.open("res://data/side_missions/side_missions.json", FileAccess.READ)
	if file:
		var parsed: Variant = JSON.parse_string(file.get_as_text())
		file.close()
		if typeof(parsed) == TYPE_DICTIONARY:
			var all: Dictionary = parsed
			var cfg: Variant = all.get(id, {})
			if typeof(cfg) == TYPE_DICTIONARY:
				base = int((cfg as Dictionary).get("reward_base", base))
				divisor = maxi(1, int((cfg as Dictionary).get("reward_score_divisor", divisor)))
	return base + int(score / divisor)


## Selesaikan misi sampingan sekali. Replay boleh memperbaiki skor, tetapi tidak
## boleh memberi poin tanggung jawab atau catatan yang sama berulang kali.
func complete_side(id: String, score: int, level: int, note: String) -> bool:
	var safe_score := clampi(score, 0, 100)
	if side_done.has(id):
		if safe_score > int(side_done[id]):
			side_done[id] = safe_score
		return false
	side_done[id] = safe_score
	award_points(_side_reward(id, safe_score))
	add_note(level, note, "Misi sampingan")
	return true


func add_note(level: int, text: String, source: String) -> void:
	for nt in notes:
		if String(nt.get("text", "")) == text:
			return
	notes.append({"level": level, "text": text, "source": source})


func set_flag(name: String, value: bool = true) -> void:
	flags[name] = value


func get_flag(name: String) -> bool:
	return bool(flags.get(name, false))


## Reset flag milik satu level (dipanggil saat level dimulai / diulang).
func reset_level_flags(level: int) -> void:
	var fl: String = String(LEVEL_FLAG.get(level, ""))
	if fl != "":
		flags[fl] = false
	for n in LEVEL_EXTRA.get(level, []):
		flags[String(n)] = false


## Terapkan efek pilihan pemain: opt["flag"] (String/Array) dan opt["rel"] ({tokoh: delta}).
func apply_effects(opt: Dictionary) -> void:
	var f = opt.get("flag", null)
	if typeof(f) == TYPE_STRING and String(f) != "":
		set_flag(String(f), true)
	elif typeof(f) == TYPE_ARRAY:
		for x in f:
			set_flag(String(x), true)
	var r = opt.get("rel", null)
	if typeof(r) == TYPE_DICTIONARY:
		RelationshipManager.apply(r)


func log_decision(level: int, text: String, good: bool) -> void:
	history.append({"level": level, "text": text, "good": good})
	if history.size() > 80:
		history = history.slice(history.size() - 80)
	record_footprint(level, "Keputusan", text, 0 if good else 2)


func record_footprint(level: int, kind: String, text: String, risk: int = 0) -> void:
	digital_footprint.append({"level": level, "kind": kind, "text": text, "risk": clampi(risk, 0, 2)})
	if digital_footprint.size() > 100:
		digital_footprint = digital_footprint.slice(digital_footprint.size() - 100)


func clear_level_history(level: int) -> void:
	var keep: Array = []
	for h in history:
		if int(h.get("level", -1)) != level:
			keep.append(h)
	history = keep
	var keep_footprint: Array = []
	for entry in digital_footprint:
		if int(entry.get("level", -1)) != level:
			keep_footprint.append(entry)
	digital_footprint = keep_footprint


# ---------------------------------------------------------------- scene
func go_to(path: String) -> void:
	if _busy:
		return
	_busy = true
	get_tree().paused = false
	AudioManager.play_sfx("transition")
	_fade.mouse_filter = Control.MOUSE_FILTER_STOP
	var t := create_tween()
	t.tween_property(_fade, "modulate:a", 1.0, 0.25)
	await t.finished
	var err := get_tree().change_scene_to_file(path)
	if err != OK:
		push_error("Gagal membuka scene: %s" % path)
	await get_tree().process_frame
	await get_tree().process_frame
	var t2 := create_tween()
	t2.tween_property(_fade, "modulate:a", 0.0, 0.3)
	await t2.finished
	_fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_busy = false


func go_menu() -> void:
	go_to(SCENE_MENU)


func go_select() -> void:
	go_to(SCENE_SELECT)


func start_new_game() -> void:
	SaveManager.reset_progress()
	go_to(SCENE_PROLOGUE)


func continue_game() -> void:
	if SaveManager.load_game():
		go_to(SCENE_SELECT)


func start_level(n: int) -> void:
	if not LevelManager.is_unlocked(n):
		return
	LevelManager.current_level = n
	LevelManager.last_level = n
	go_to(String(LevelManager.info(n)["scene"]))


func finish_prologue() -> void:
	prologue_done = true
	LevelManager.unlock(1)
	SaveManager.save_game()
	go_to(SCENE_SELECT)


## Dipanggil level saat selesai. summary: {"lines": Array[String], "message": String}
func finish_level(n: int, score: int, summary: Dictionary) -> void:
	score = clampi(score, 0, 100)
	var st: int = ScoreManager.stars_for(score)
	ScoreManager.record(n, score)
	LevelManager.complete(n)
	var new_badges: Array = []
	if n < 6:
		if score >= 60 and AchievementManager.award(String(LevelManager.info(n)["badge"])):
			new_badges.append(String(LevelManager.info(n)["badge"]))
	else:
		game_completed = true
		if AchievementManager.check_final():
			new_badges.append("warga_digital_bijak")
	var all_lines: Array = (summary.get("lines", []) as Array).duplicate()
	var good_choices := 0
	var improve_choices := 0
	for item in history:
		if int(item.get("level", -1)) != n:
			continue
		if bool(item.get("good", false)):
			good_choices += 1
		else:
			improve_choices += 1
	if good_choices + improve_choices > 0:
		all_lines.append("Keputusanmu: %d tepat, %d masih bisa diperbaiki." % [good_choices, improve_choices])
	if improve_choices > 0:
		all_lines.append("Saran: ulangi level untuk mencoba kata-kata atau tindakan yang lebih aman.")
	if responsibility_points > 0:
		all_lines.append("Poin tanggung jawab digital: %d (dari misi sampingan dan tindakan baik)." % responsibility_points)
	var rl: String = RelationshipManager.summary_line(n)
	if rl != "":
		all_lines.append(rl)
	last_result = {
		"level": n, "score": score, "stars": st,
		"best_score": ScoreManager.score_of(n),
		"badges": new_badges,
		"lines": all_lines,
		"message": summary.get("message", "Hebat! Kamu menyelesaikan level ini."),
		"decisions": history.filter(func(item): return int(item.get("level", -1)) == n),
		"relationships": RelationshipManager.level_changes(n),
	}
	SaveManager.save_game()
	go_to(SCENE_RESULT)


func key_flag_count() -> int:
	var c := 0
	for n in FLAG_NAMES:
		if get_flag(n):
			c += 1
	return c


## Ending ditentukan oleh skor, flag tindakan nyata, dan hubungan karakter.
func ending_kind() -> String:
	var avg: float = ScoreManager.average_score()
	var rel: float = RelationshipManager.average()
	var kf: int = key_flag_count()
	if avg >= 75.0 and rel >= 60.0 and kf >= 5 and get_flag("resolved_conflict") and get_flag("asked_teacher_for_help"):
		return "good"
	if avg < 45.0 or rel < 35.0 or kf <= 2:
		return "bad"
	return "neutral"


func to_dict() -> Dictionary:
	return {"flags": flags, "history": history, "prologue_done": prologue_done, "game_completed": game_completed, "photo_privacy": photo_privacy, "notes": notes, "side_done": side_done, "digital_footprint": digital_footprint, "points": responsibility_points, "final_evaluation": final_evaluation, "doc_state": doc_state, "blocked": blocked}


func from_dict(d: Dictionary) -> void:
	reset_state()
	var f: Dictionary = d.get("flags", {}) if typeof(d.get("flags", {})) == TYPE_DICTIONARY else {}
	for k in f:
		flags[String(k)] = bool(f[k])
	history = d.get("history", []) if typeof(d.get("history", [])) == TYPE_ARRAY else []
	prologue_done = bool(d.get("prologue_done", false))
	game_completed = bool(d.get("game_completed", false))
	photo_privacy = String(d.get("photo_privacy", "teman"))
	notes = d.get("notes", []) if typeof(d.get("notes", [])) == TYPE_ARRAY else []
	side_done = d.get("side_done", {}) if typeof(d.get("side_done", {})) == TYPE_DICTIONARY else {}
	digital_footprint = d.get("digital_footprint", []) if typeof(d.get("digital_footprint", [])) == TYPE_ARRAY else []
	responsibility_points = int(d.get("points", 0))
	final_evaluation = d.get("final_evaluation", {}) if typeof(d.get("final_evaluation", {})) == TYPE_DICTIONARY else {}
	doc_state = d.get("doc_state", {}) if typeof(d.get("doc_state", {})) == TYPE_DICTIONARY else {}
	blocked = d.get("blocked", {}) if typeof(d.get("blocked", {})) == TYPE_DICTIONARY else {}


func set_final_evaluation(result: Dictionary) -> void:
	final_evaluation = result.duplicate(true)
	SaveManager.save_game()
