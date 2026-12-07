extends RefCounted
## Dipakai lewat: const ProfanityFilter = preload("res://scripts/managers/profanity_filter.gd")
## Penyaring kata kasar/makian untuk semua kolom ketik pemain.
## Cara kerja:
##  1. Teks dinormalkan: huruf kecil, angka/simbol pengecoh diubah (4=a, 3=e, 1=i, 0=o, 5=s, 7=t, $=s).
##  2. Huruf berulang dipadatkan ("anjiiing" -> "anjing").
##  3. KATA_UTUH hanya cocok sebagai kata utuh (agar "pantai" tidak terblokir karena "tai").
##  4. KATA_SEBAGIAN dicari di teks yang dirapatkan, jadi "a n j i n g" atau "an.jing" juga terdeteksi.
## Daftar bisa ditambah di dua konstanta di bawah. Gunakan huruf kecil.

const PESAN := "Kata kasar tidak boleh dipakai ya. Coba tulis dengan kata yang lebih sopan."
## Awalan pesan peringatan (dipakai pemanggil untuk mengenali pesan filter ini).
const MSG_PREFIX := "Kata kasar"

## Kata yang cukup khas sehingga aman dicari sebagai potongan teks.
const KATA_SEBAGIAN := [
	"anjing", "bangsat", "bajingan", "brengsek", "kontol", "memek", "ngentot", "ngewe", "jancok", "jancuk",
	"keparat", "kampret", "sialan", "goblok", "tolol", "idiot", "kunyuk", "pelacur", "sundal", "lonte",
	"jablay", "bispak", "pepek", "ngentod", "kimak", "bacot", "bangke",
	"fuck", "bitch", "asshole", "bastard", "motherfucker", "dickhead",
]

## Kata pendek atau berpotensi ada di kata biasa: hanya cocok sebagai kata utuh.
const KATA_UTUH := [
	"asu", "tai", "taik", "cuk", "jancik", "anjir", "anjay", "anjrit", "babi", "monyet", "bego", "dungu",
	"bodoh", "sinting", "peler", "titit", "bangsat", "setan", "iblis", "kampungan", "cupu",
	"shit", "dick", "pussy", "cunt", "wtf", "stfu", "fck", "fuk", "bgsd", "bgst", "anjg", "ajg", "kntl", "mmk",
]

const LEET := {"4": "a", "3": "e", "1": "i", "0": "o", "5": "s", "7": "t", "$": "s"}


static func _leet(t: String) -> String:
	var s: String = t.to_lower()
	for k in LEET:
		s = s.replace(String(k), String(LEET[k]))
	return s


## Padatkan huruf yang sama berurutan: "anjiiing" -> "anjing", "shhhit" -> "shit".
static func _collapse(s: String) -> String:
	var out := ""
	var prev := ""
	for i in s.length():
		var ch: String = s.substr(i, 1)
		if ch != prev:
			out += ch
		prev = ch
	return out


static func _letters_only(s: String) -> String:
	var out := ""
	for i in s.length():
		var ch: String = s.substr(i, 1)
		if ch.to_lower() != ch.to_upper():
			out += ch
	return out


## Mengembalikan true bila teks memuat kata kasar.
static func contains(text: String) -> bool:
	return find(text) != ""


## Teks peringatan untuk pemain. Kata kasarnya sengaja tidak ditampilkan ulang.
static func message(_bad: String = "") -> String:
	return PESAN


## Pasang pemeriksaan langsung pada kolom ketik. callback(bad: String) dipanggil setiap teks berubah:
## bad = "" bila teks bersih, tidak kosong bila ada kata kasar.
static func attach(edit: LineEdit, callback: Callable) -> void:
	if edit == null or not callback.is_valid():
		return
	edit.text_changed.connect(func(t: String): callback.call(find(t)))


## Mengembalikan kata terlarang yang terdeteksi ("" bila teks bersih).
static func find(text: String) -> String:
	if text.strip_edges() == "":
		return ""
	var leet: String = _leet(text)
	# 1) Kata utuh: pisahkan per kata (tanda baca dianggap pemisah).
	var tokens: PackedStringArray = PackedStringArray()
	var cur := ""
	for i in leet.length():
		var ch: String = leet.substr(i, 1)
		if ch.to_lower() != ch.to_upper():
			cur += ch
		else:
			if cur != "":
				tokens.append(cur)
			cur = ""
	if cur != "":
		tokens.append(cur)
	for tk in tokens:
		var c: String = _collapse(String(tk))
		for w in KATA_UTUH:
			if c == _collapse(String(w)):
				return String(w)
	# 2) Kata khas: cari di teks yang dirapatkan (menangkap "a n j i n g", "an-jing").
	var squashed: String = _collapse(_letters_only(leet))
	for w in KATA_SEBAGIAN:
		if squashed.contains(_collapse(String(w))):
			return String(w)
	# 3) Kata yang dipisah spasi satu huruf-satu huruf ("b o d o h") untuk kata utuh.
	for w in KATA_UTUH:
		var cw: String = _collapse(String(w))
		if cw.length() >= 4 and squashed.contains(cw) and _spaced_out(leet):
			return String(w)
	return ""


## Benar bila ada banyak huruf tunggal berurutan (pola "b o d o h").
static func _spaced_out(s: String) -> bool:
	var parts: PackedStringArray = s.split(" ", false)
	var run := 0
	for p in parts:
		if _letters_only(String(p)).length() == 1:
			run += 1
			if run >= 4:
				return true
		else:
			run = 0
	return false
