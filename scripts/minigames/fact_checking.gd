class_name FactChecking
extends CardSort
## Minigame level: data di res://data/minigames/fact_checking.json
## v2: kartu yang berasal dari sumber yang SUDAH diperiksa di Browser (hasil misi sebelumnya,
## dibaca otomatis dari GameManager) diberi ikon kaca pembesar dan keterangan singkat.
## Jawaban benar dan penilaian tidak berubah.

const SOURCE_SHORT := {"r1": "Situs resmi", "r2": "Pesan viral", "r3": "Arsip lama", "r4": "Forum"}


func _instruction_voice() -> String:
	return "vo_34"


func _data_path() -> String:
	return "res://data/minigames/fact_checking.json"


func build() -> void:
	super.build()
	set_header(String(cfg.get("title", "")), String(cfg.get("instruction_short", cfg.get("instruction", ""))))
	var prev: Dictionary = GameManager.get_mission_result(1, "browser")
	var examined: Array = prev.get("examined", [])
	if examined.is_empty():
		return
	for id in _card_nodes:
		var n: Control = _card_nodes[id]
		var src: String = String(_cards[id].get("source", ""))
		if src == "" or not examined.has(src) or not is_instance_valid(n) or n.get_child_count() == 0:
			continue
		var label: Label = n.get_child(0) as Label
		if label == null:
			continue
		n.remove_child(label)
		# Ringkas: judul singkat dari JSON ("short"); teks lengkap tetap bisa dibaca lewat tooltip.
		n.tooltip_text = label.text
		label.text = String(_cards[id].get("short", label.text))
		label.add_theme_font_size_override("font_size", 31)
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 12)
		row.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var ic := AssetLib.rect("hints/hint_magnifier", Vector2(56, 56))
		ic.tooltip_text = "Sudah kamu periksa di Browser: %s" % String(SOURCE_SHORT.get(src, ""))
		row.add_child(ic)
		var col := VBoxContainer.new()
		col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		col.add_theme_constant_override("separation", 0)
		col.mouse_filter = Control.MOUSE_FILTER_IGNORE
		col.add_child(label)
		var tag := UIKit.label("Dari Browser: " + String(SOURCE_SHORT.get(src, "")), 28, UIKit.BLUE_DARK)
		col.add_child(tag)
		row.add_child(col)
		n.add_child(row)
		n.custom_minimum_size.y = 108.0
