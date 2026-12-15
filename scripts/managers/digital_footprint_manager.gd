extends Node
## Jejak digital: catatan tindakan nyata pemain yang masih berdampak walau pesan atau foto sudah dihapus.

signal entry_added(entry: Dictionary)

const MAX_ENTRIES := 100

var entries: Array = []


func reset() -> void:
	entries = []


func record(level: int, kind: String, text: String, risk: int = 0) -> void:
	var e := {"level": level, "kind": kind, "text": text, "risk": clampi(risk, 0, 2)}
	entries.append(e)
	if entries.size() > MAX_ENTRIES:
		entries = entries.slice(entries.size() - MAX_ENTRIES)
	entry_added.emit(e)


func clear_level(level: int) -> void:
	var keep: Array = []
	for e in entries:
		if int(e.get("level", -1)) != level:
			keep.append(e)
	entries = keep


func risky_count() -> int:
	var c := 0
	for e in entries:
		if int(e.get("risk", 0)) >= 1:
			c += 1
	return c
