extends Node
## Hubungan Raka dengan Naya, Dito, Bima, dan Caca.
## Bukan penilaian moral terhadap anak: hanya menunjukkan perkembangan interaksi.
## Nilai = BASE + jumlah perubahan per level (ledger), sehingga mengulang level
## tidak menumpuk efek lama.

signal changed(who: String, value: int, delta: int)

const CHARS := ["naya", "dito", "bima", "caca", "bu_rani"]
const NAMES := {"naya": "Naya", "dito": "Dito", "bima": "Bima", "caca": "Caca", "bu_rani": "Bu Rani"}
const BASE := 50

var _ledger: Dictionary = {}  # int level -> {who: int delta}
var _current_level: int = 0


func reset() -> void:
	_ledger = {}
	_current_level = 0


## Dipanggil saat level dimulai: efek lama level ini dihapus (aman untuk mengulang).
func begin_level(n: int) -> void:
	_current_level = n
	_ledger[n] = {}


func change(who: String, delta: int) -> void:
	if not CHARS.has(who) or delta == 0:
		return
	var lv: int = _current_level
	if not _ledger.has(lv):
		_ledger[lv] = {}
	var entry: Dictionary = _ledger[lv]
	entry[who] = int(entry.get(who, 0)) + delta
	changed.emit(who, value_of(who), delta)


func apply(effects: Dictionary) -> void:
	for who in effects:
		change(String(who), int(effects[who]))


func value_of(who: String) -> int:
	var v: int = BASE
	for lv in _ledger:
		v += int(_ledger[lv].get(who, 0))
	return clampi(v, 0, 100)


func average() -> float:
	var t := 0.0
	for c in CHARS:
		t += value_of(c)
	return t / float(CHARS.size())


func label_of(who: String) -> String:
	var v: int = value_of(who)
	if v >= 75:
		return "Sangat akrab"
	if v >= 60:
		return "Akrab"
	if v >= 40:
		return "Biasa"
	if v >= 25:
		return "Agak jauh"
	return "Perlu didekati"


func level_delta(n: int, who: String) -> int:
	if not _ledger.has(n):
		return 0
	return int(_ledger[n].get(who, 0))


func level_changes(n: int) -> Array:
	var out: Array = []
	for who in CHARS:
		var delta := level_delta(n, who)
		if delta != 0:
			out.append({"who": who, "name": NAMES[who], "delta": delta, "value": value_of(who), "status": label_of(who)})
	return out


## Satu kalimat pendek untuk layar hasil level, mis. "Hubungan: Bima naik, Dito naik."
func summary_line(n: int) -> String:
	var up: Array = []
	var down: Array = []
	for c in CHARS:
		var d: int = level_delta(n, c)
		if d > 0:
			up.append(String(NAMES[c]))
		elif d < 0:
			down.append(String(NAMES[c]))
	var parts: Array = []
	if not up.is_empty():
		parts.append(", ".join(up) + " makin dekat")
	if not down.is_empty():
		parts.append(", ".join(down) + " perlu perhatianmu")
	if parts.is_empty():
		return ""
	return "Hubungan: " + "; ".join(parts) + "."


func status_text() -> String:
	var parts: Array = []
	for c in CHARS:
		parts.append("%s: %s" % [NAMES[c], label_of(c)])
	return "   ".join(parts)


func to_dict() -> Dictionary:
	var out := {}
	for lv in _ledger:
		out[str(lv)] = _ledger[lv]
	return {"ledger": out}


func from_dict(d: Dictionary) -> void:
	reset()
	var l: Dictionary = d.get("ledger", {})
	for k in l:
		var e := {}
		var src: Dictionary = l[k]
		for who in src:
			e[String(who)] = int(src[who])
		_ledger[int(k)] = e
