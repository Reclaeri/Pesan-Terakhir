class_name GroupMission
extends MiniGameBase
## MISI KELOMPOK: bagi tugas dengan drag and drop secara adil.

var cfg: Dictionary = {}
var _assign: Dictionary = {}
var _slots: Dictionary = {}
var _chips: Dictionary = {}
var _load_labels: Dictionary = {}
var _selected: String = ""
var _bad_checks: int = 0


func build() -> void:
	cfg = UIKit.read_json("res://data/minigames/group_mission.json")
	set_header(String(cfg.get("title", "")), String(cfg.get("instruction", "")))
	var tv := VBoxContainer.new()
	tv.position = Vector2(0, 0)
	tv.size = Vector2(1070, 680)
	tv.add_theme_constant_override("separation", 10)
	content.add_child(tv)
	for t in cfg["tasks"]:
		var s := TaskSlot.new()
		s.task_id = String(t["id"])
		s.sorter = self
		s.custom_minimum_size = Vector2(1070, 100)
		s.add_theme_stylebox_override("panel", UIKit.box(Color.WHITE, 22, UIKit.BLUE_LIGHT, 3, true))
		s.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		tv.add_child(s)
		_slots[s.task_id] = s
	var mv := VBoxContainer.new()
	mv.position = Vector2(1110, 0)
	mv.size = Vector2(550, 680)
	mv.add_theme_constant_override("separation", 8)
	content.add_child(mv)
	mv.add_child(UIKit.label("Anggota kelompok (seret ke tugas):", 28, UIKit.BLUE_DARK))
	for m in cfg["members"]:
		var chip := MemberChip.new()
		chip.key = String(m["id"])
		chip.sorter = self
		chip.custom_minimum_size = Vector2(550, 108)
		chip.mouse_default_cursor_shape = Control.CURSOR_DRAG
		chip.add_theme_stylebox_override("panel", _chip_style(false))
		var h := HBoxContainer.new()
		h.mouse_filter = Control.MOUSE_FILTER_IGNORE
		h.add_theme_constant_override("separation", 12)
		chip.add_child(h)
		h.add_child(UIKit.avatar(chip.key, 80))
		var v := VBoxContainer.new()
		v.mouse_filter = Control.MOUSE_FILTER_IGNORE
		v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		h.add_child(v)
		v.add_child(UIKit.label(DialogueManager.name_of(chip.key), 30, UIKit.INK))
		v.add_child(UIKit.label(String(m["skill"]), 22, Color("#55657A")))
		var ll := UIKit.label("Tugas: 0", 24, UIKit.BLUE_DARK)
		h.add_child(ll)
		_load_labels[chip.key] = ll
		mv.add_child(chip)
		_chips[chip.key] = chip
	for tid in _slots:
		_refresh_slot(String(tid))
	show_feedback(String(cfg.get("start_msg", "Bagi semua tugas supaya semua anggota kebagian peran.")), true, false)
	_run()


func _chip_style(sel: bool) -> StyleBoxFlat:
	return UIKit.box(Color("#FFF3C4") if sel else Color.WHITE, 22, UIKit.YELLOW_DARK if sel else UIKit.BLUE_LIGHT, 4 if sel else 3, true)


func select_member(key: String) -> void:
	_selected = key
	for k in _chips:
		_chips[k].add_theme_stylebox_override("panel", _chip_style(k == key))


func slot_clicked(task_id: String) -> void:
	if _selected != "":
		assign(task_id, _selected)
	elif _assign.has(task_id):
		_assign.erase(task_id)
		_refresh_slot(task_id)
		_update_loads()


func assign(task_id: String, member: String) -> void:
	_assign[task_id] = member
	_selected = ""
	select_member("")
	AudioManager.play_sfx("click")
	_refresh_slot(task_id)
	_update_loads()
	if _chips.has(member):
		UIKit.pop_in(_chips[member], 0.2)


func _task(task_id: String) -> Dictionary:
	for t in cfg["tasks"]:
		if String(t["id"]) == task_id:
			return t
	return {}


func _refresh_slot(task_id: String) -> void:
	var s: TaskSlot = _slots[task_id]
	UIKit.clear_children(s)
	var t: Dictionary = _task(task_id)
	var h := HBoxContainer.new()
	h.mouse_filter = Control.MOUSE_FILTER_IGNORE
	h.add_theme_constant_override("separation", 14)
	s.add_child(h)
	var v := VBoxContainer.new()
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h.add_child(v)
	v.add_child(UIKit.label(String(t["name"]), 30, UIKit.INK))
	v.add_child(UIKit.label(String(t.get("hint", "")), 22, Color("#55657A")))
	if _assign.has(task_id):
		var key: String = String(_assign[task_id])
		h.add_child(UIKit.avatar(key, 72))
		h.add_child(UIKit.label(DialogueManager.name_of(key), 30, UIKit.BLUE_DARK))
	else:
		h.add_child(UIKit.label("(taruh anggota di sini)", 24, Color("#8A96A3")))


func _update_loads() -> void:
	var counts := {}
	for m in cfg["members"]:
		counts[String(m["id"])] = 0
	for t in _assign:
		counts[String(_assign[t])] = int(counts[String(_assign[t])]) + 1
	for k in _load_labels:
		var c: int = int(counts[k])
		_load_labels[k].text = "Belum ada tugas" if c == 0 else "Tugas: %d" % c
		if _chips.has(k):
			# Anggota tanpa tugas tampak merah, anggota yang sudah punya tugas tampak hijau.
			var on_c: bool = c > 0
			_chips[k].add_theme_stylebox_override("panel", UIKit.box(Color("#E6F6EC") if on_c else Color("#FDECEC"), 22, UIKit.GREEN if on_c else UIKit.RED, 3, true))


func _names(keys: Array) -> String:
	var n: Array = []
	for k in keys:
		n.append(DialogueManager.name_of(String(k)))
	return ", ".join(n)


func _run() -> void:
	while true:
		continue_btn.add_theme_font_size_override("font_size", 27)
		continue_btn.text = "Cek pembagian"
		continue_btn.visible = true
		await continue_btn.pressed
		continue_btn.visible = false
		var counts := {}
		for m in cfg["members"]:
			counts[String(m["id"])] = 0
		var missing: Array = []
		for t in cfg["tasks"]:
			if _assign.has(String(t["id"])):
				counts[String(_assign[String(t["id"])])] = int(counts[String(_assign[String(t["id"])])]) + 1
			else:
				missing.append(String(t["name"]))
		var idle: Array = []
		var over: Array = []
		for k in counts:
			if int(counts[k]) == 0:
				idle.append(k)
			if int(counts[k]) > int(cfg.get("max_load", 2)):
				over.append(k)
		if not missing.is_empty():
			_bad_checks += 1
			show_feedback("Masih ada tugas tanpa penanggung jawab: %s." % String(missing[0]), false)
			continue
		if not idle.is_empty():
			_bad_checks += 1
			show_feedback("%s belum kebagian tugas. Jangan ada teman yang ditinggalkan, semua harus punya peran!" % _names(idle), false)
			continue
		if not over.is_empty():
			_bad_checks += 1
			show_feedback("%s kebagian terlalu banyak tugas. Bagi lebih adil ya." % _names(over), false)
			continue
		var fits := 0
		for t in cfg["tasks"]:
			if t["fit"].has(String(_assign[String(t["id"])])):
				fits += 1
		var score: int = clampi(55 + int(round(45.0 * fits / float(cfg["tasks"].size()))) - 5 * _bad_checks, 20, 100)
		var msg := "Pembagian adil! Semua anggota dapat peran, termasuk Bima."
		if fits < cfg["tasks"].size():
			msg += " Kamu bisa mencocokkan tugas dengan keahlian teman agar hasilnya lebih baik."
		for sl in _slots.values():
			UIKit.pop_in(sl, 0.25)
		show_feedback(msg, true)
		await wait_continue("Selesai")
		var bima_task := ""
		for task in cfg["tasks"]:
			if String(_assign[String(task["id"])]) == "bima":
				bima_task = String(task["name"])
		complete({"score": score, "fits": fits, "bima_included": counts.get("bima", 0) > 0, "bima_task": bima_task})
		return


class TaskSlot extends PanelContainer:
	var task_id: String = ""
	var sorter: GroupMission

	func _can_drop_data(_at: Vector2, d: Variant) -> bool:
		return typeof(d) == TYPE_DICTIONARY and d.has("member")

	func _drop_data(_at: Vector2, d: Variant) -> void:
		sorter.assign(task_id, String(d["member"]))

	func _gui_input(ev: InputEvent) -> void:
		if ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT:
			sorter.slot_clicked(task_id)


class MemberChip extends PanelContainer:
	var key: String = ""
	var sorter: GroupMission

	func _get_drag_data(_at: Vector2) -> Variant:
		sorter.select_member(key)
		var p := PanelContainer.new()
		p.add_theme_stylebox_override("panel", UIKit.box(UIKit.YELLOW, 18, UIKit.YELLOW_DARK, 3))
		p.add_child(UIKit.label(DialogueManager.name_of(key), 32, UIKit.INK))
		set_drag_preview(p)
		return {"member": key}

	func _gui_input(ev: InputEvent) -> void:
		if ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT:
			sorter.select_member(key)
