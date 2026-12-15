extends Node
## Keputusan pemain: riwayat pilihan, efek ke flag dan hubungan karakter, dan pencatatan ke jejak digital.

signal decision_recorded(level: int, text: String, good: bool)

const MAX_HISTORY := 80

var history: Array = []


func reset() -> void:
	history = []


## Catat keputusan pemain dan jejak digitalnya (pilihan kurang tepat berisiko 2).
func record(level: int, text: String, good: bool) -> void:
	history.append({"level": level, "text": text, "good": good})
	if history.size() > MAX_HISTORY:
		history = history.slice(history.size() - MAX_HISTORY)
	DigitalFootprintManager.record(level, "Keputusan", text, 0 if good else 2)
	decision_recorded.emit(level, text, good)


## Terapkan efek pilihan: opt["flag"] (String/Array) dan opt["rel"] ({tokoh: delta}).
func apply_effects(opt: Dictionary) -> void:
	var f = opt.get("flag", null)
	if typeof(f) == TYPE_STRING and String(f) != "":
		GameManager.set_flag(String(f), true)
	elif typeof(f) == TYPE_ARRAY:
		for x in f:
			GameManager.set_flag(String(x), true)
	var r = opt.get("rel", null)
	if typeof(r) == TYPE_DICTIONARY:
		RelationshipManager.apply(r)


func clear_level(level: int) -> void:
	var keep: Array = []
	for h in history:
		if int(h.get("level", -1)) != level:
			keep.append(h)
	history = keep


func count_for_level(level: int, good: bool) -> int:
	var c := 0
	for h in history:
		if int(h.get("level", -1)) == level and bool(h.get("good", false)) == good:
			c += 1
	return c
