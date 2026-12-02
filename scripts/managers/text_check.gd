class_name TextCheck
extends RefCounted
## Pemeriksa kalimat ketikan pemain (tanpa pilihan jawaban jadi).
## Aturan (rule) berbentuk Dictionary:
##   min_len: panjang minimal (default 8)
##   groups: [{"words": [...], "hint": "..."}]  -> tiap grup harus muncul (atau minimal `need` grup)
##   need: jumlah grup yang wajib terpenuhi (default semua)
##   forbidden: kata yang tidak boleh muncul
##   example: contoh kalimat yang baik (ditampilkan setelah 3 kali gagal)
## Kata boleh diberi tanda * di awal/akhir untuk pencocokan sebagian, mis. "*periksa*".


static func normalize(t: String) -> String:
	var s: String = t.to_lower()
	for ch in [".", ",", "!", "?", "\"", "'", "(", ")", "-", ";", ":", "\n", "\t", "…"]:
		s = s.replace(ch, " ")
	while s.contains("  "):
		s = s.replace("  ", " ")
	return " " + s.strip_edges() + " "


static func _normalize_with_aliases(t: String) -> String:
	var s := normalize(t)
	var aliases := {
		"nggak": "tidak", "gak": "tidak", "ga": "tidak", "enggak": "tidak",
		"ngga": "tidak", "udah": "sudah", "cek": "periksa", "dicek": "periksa",
		"ngecek": "periksa", "sebar": "bagikan", "nyebar": "menyebarkan",
		"disebar": "dibagikan", "makasih": "terima kasih", "trims": "terima kasih",
		"teman2": "teman teman", "jgn": "jangan", "bgt": "banget"
	}
	var keys: Array = aliases.keys()
	keys.sort_custom(func(a, b): return String(a).length() > String(b).length())
	for alias in keys:
		var from := " " + String(alias) + " "
		if s.contains(from):
			s = s.replace(from, " " + String(aliases[alias]) + " ")
	return s


static func has_word(norm: String, w: String) -> bool:
	var word: String = normalize(w).strip_edges()
	if w.begins_with("*") or w.ends_with("*"):
		word = normalize(w.replace("*", "")).strip_edges()
		return norm.contains(word)
	return norm.contains(" " + word + " ")


## Hasil: {ok, bad: Array, missing: Array, hits, total, score, short}
static func evaluate(text: String, rule: Dictionary) -> Dictionary:
	var out := {"ok": false, "bad": [], "missing": [], "hits": 0, "total": 0, "score": 0, "short": false}
	var clean: String = text.strip_edges()
	if clean.length() < int(rule.get("min_len", 8)):
		out["short"] = true
		return out
	var norm: String = _normalize_with_aliases(clean)
	var bad: Array = []
	for w in rule.get("forbidden", []):
		if has_word(norm, String(w)):
			bad.append(String(w))
	out["bad"] = bad
	var groups: Array = rule.get("groups", [])
	var hits: int = 0
	var missing: Array = []
	for g in groups:
		var found: bool = false
		for w in g.get("words", []):
			if has_word(norm, String(w)):
				found = true
				break
		if found:
			hits += 1
		else:
			missing.append(String(g.get("hint", "")))
	out["hits"] = hits
	out["total"] = groups.size()
	out["missing"] = missing
	var need: int = int(rule.get("need", groups.size()))
	var pct: int = 100 if groups.is_empty() else int(round(100.0 * float(hits) / float(groups.size())))
	out["score"] = 0 if not bad.is_empty() else pct
	out["ok"] = bad.is_empty() and hits >= need
	return out


## Kalimat umpan balik ramah anak dari hasil evaluate().
static func feedback(res: Dictionary) -> String:
	if bool(res.get("short", false)):
		return "Pesanmu masih terlalu singkat. Tulis dengan kalimatmu sendiri ya."
	var bad: Array = res.get("bad", [])
	if not bad.is_empty():
		return "Hindari kata yang menyakiti, misalnya \"%s\". Coba kata yang lebih sopan." % String(bad[0])
	var missing: Array = res.get("missing", [])
	if not missing.is_empty():
		return "Hampir! Pesanmu belum mencakup: " + "; ".join(PackedStringArray(missing)) + "."
	return "Pesanmu jelas dan sopan!"
