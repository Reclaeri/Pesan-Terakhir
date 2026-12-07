class_name TextCheck
extends RefCounted
const ProfanityFilter = preload("res://scripts/managers/profanity_filter.gd")
## Pemeriksa kalimat ketikan pemain (tanpa pilihan jawaban jadi).
## Aturan (rule) berbentuk Dictionary:
##   min_len: panjang minimal (default 8)
##   groups: [{"words": [...], "hint": "..."}]  -> tiap grup harus muncul (atau minimal `need` grup)
##   need: jumlah grup yang wajib terpenuhi (default semua)
##   forbidden: kata yang tidak boleh muncul
##   example: contoh kalimat yang baik (ditampilkan setelah 3 kali gagal)
##   strict: true = pemeriksaan lebih ketat: minimal `min_words` kata (default 4), tidak boleh mengulang kata yang sama,
##           tidak boleh huruf besar semua, dan kata kunci yang disangkal ("tidak minta maaf") tidak dihitung.
## Kata boleh diberi tanda * di awal/akhir untuk pencocokan sebagian, mis. "*periksa*".


## Kata penyangkal: dalam mode strict, kata kunci yang langsung didahului kata ini (maks. 2 kata sebelumnya) tidak dihitung.
const NEGATORS := ["tidak", "jangan", "bukan", "belum", "tanpa"]


## Contoh kalimat baru muncul setelah beberapa kali gagal. Semakin tinggi levelnya, semakin lama bantuan itu muncul
## (level awal lebih banyak dibantu, level akhir pemain diharapkan bisa sendiri).
## Indeks = nomor level (0 = prolog).
const EXAMPLE_AFTER := [2, 2, 3, 3, 4, 5, 6]


static func example_after() -> int:
	return int(EXAMPLE_AFTER[clampi(LevelManager.current_level, 0, EXAMPLE_AFTER.size() - 1)])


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


static func _starts_negated(word: String) -> bool:
	return NEGATORS.has(word.split(" ")[0])


static func _is_shouting(t: String) -> bool:
	var letters: int = 0
	var upper: int = 0
	for i in t.length():
		var ch: String = t.substr(i, 1)
		if ch.to_lower() != ch.to_upper():
			letters += 1
			if ch == ch.to_upper():
				upper += 1
	return letters >= 12 and float(upper) / float(letters) > 0.7


## Kata kunci grup ada di teks? Kata kunci ikut dinormalkan (nggak = tidak, dst). Mode strict: abaikan yang disangkal.
static func _group_has(norm: String, w: String, strict: bool) -> bool:
	if w.begins_with("*") or w.ends_with("*"):
		return has_word(norm, w)
	var word: String = _normalize_with_aliases(w).strip_edges()
	var needle: String = " " + word + " "
	if not norm.contains(needle):
		return false
	if not strict or _starts_negated(word):
		return true
	var from: int = 0
	while from < norm.length():
		var idx: int = norm.find(needle, from)
		if idx < 0:
			return false
		var before: PackedStringArray = norm.substr(0, idx).strip_edges().split(" ", false)
		var negated: bool = false
		for k in range(maxi(0, before.size() - 2), before.size()):
			if NEGATORS.has(before[k]):
				negated = true
		if not negated:
			return true
		from = idx + 1
	return false


## Hasil: {ok, bad: Array, missing: Array, hits, total, score, short}
static func evaluate(text: String, rule: Dictionary) -> Dictionary:
	var out := {"ok": false, "bad": [], "missing": [], "hits": 0, "total": 0, "score": 0, "short": false}
	# Kata kasar/makian selalu ditolak, apa pun aturan levelnya.
	if ProfanityFilter.contains(text):
		out["profane"] = true
		return out
	var clean: String = text.strip_edges()
	if clean.length() < int(rule.get("min_len", 8)):
		out["short"] = true
		return out
	var norm: String = _normalize_with_aliases(clean)
	var strict: bool = bool(rule.get("strict", false))
	if strict:
		var toks: PackedStringArray = norm.strip_edges().split(" ", false)
		if toks.size() < int(rule.get("min_words", 4)):
			out["short"] = true
			return out
		var uniq: Dictionary = {}
		for tk in toks:
			uniq[tk] = true
		if toks.size() >= 6 and float(uniq.size()) / float(toks.size()) < 0.5:
			out["spam"] = true
			return out
		if _is_shouting(clean):
			out["shout"] = true
			return out
		var max_ex: int = int(rule.get("max_exclaim", -1))
		if max_ex >= 0 and clean.count("!") > max_ex:
			out["exclaim"] = true
			return out
	var bad: Array = []
	for w in rule.get("forbidden", []):
		# Mode strict: kata terlarang yang disangkal ("tidak harus kembali") tidak dianggap pelanggaran.
		var hit: bool = _group_has(norm, String(w), true) if strict else has_word(norm, String(w))
		if hit:
			bad.append(String(w))
	out["bad"] = bad
	var groups: Array = rule.get("groups", [])
	var hits: int = 0
	var missing: Array = []
	for g in groups:
		var found: bool = false
		for w in g.get("words", []):
			if _group_has(norm, String(w), strict):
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


## Kemiripan dua teks (0-1) berdasarkan kata yang sama. Dipakai untuk mendeteksi pesan yang hanya menempel kata maaf pada draf lama.
static func similarity(a: String, b: String) -> float:
	var ta: PackedStringArray = normalize(a).strip_edges().split(" ", false)
	var tb: PackedStringArray = normalize(b).strip_edges().split(" ", false)
	if ta.is_empty() or tb.is_empty():
		return 0.0
	var sa: Dictionary = {}
	var sb: Dictionary = {}
	for t in ta:
		sa[t] = true
	for t in tb:
		sb[t] = true
	var inter: int = 0
	for k in sa:
		if sb.has(k):
			inter += 1
	return float(inter) / float(sa.size() + sb.size() - inter)


## Kalimat umpan balik ramah anak dari hasil evaluate().
static func feedback(res: Dictionary) -> String:
	if bool(res.get("profane", false)):
		return ProfanityFilter.PESAN
	if bool(res.get("short", false)):
		return "Pesanmu masih terlalu singkat. Tulis dengan kalimatmu sendiri ya."
	if bool(res.get("spam", false)):
		return "Tulis kalimat yang lengkap, jangan mengulang kata yang sama ya."
	if bool(res.get("shout", false)):
		return "Jangan menulis dengan huruf besar semua. Tulis dengan tenang ya."
	if bool(res.get("exclaim", false)):
		return "Terlalu banyak tanda seru. Pesan yang tenang lebih mudah dipahami."
	var bad: Array = res.get("bad", [])
	if not bad.is_empty():
		return "Hindari kata yang menyakiti, misalnya \"%s\". Coba kata yang lebih sopan." % String(bad[0])
	var missing: Array = res.get("missing", [])
	if not missing.is_empty():
		return "Hampir! Pesanmu belum mencakup: " + "; ".join(PackedStringArray(missing)) + "."
	return "Pesanmu jelas dan sopan!"
