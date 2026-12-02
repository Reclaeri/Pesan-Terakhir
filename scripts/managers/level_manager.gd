extends Node
## Mengelola daftar level, unlock, dan level aktif.

const LEVELS := [
	{"id": 1, "title": "Waspada Berita dan Penipuan Digital", "scene": "res://scenes/levels/level_01/level_01.tscn", "badge": "detektif_fakta", "goal": "Memeriksa sumber informasi sebelum membagikannya."},
	{"id": 2, "title": "Hentikan Perundungan Digital", "scene": "res://scenes/levels/level_02/level_02.tscn", "badge": "sahabat_digital", "goal": "Candaan di dunia digital tetap bisa menyakiti perasaan orang lain."},
	{"id": 3, "title": "Privasi Bukan untuk Semua Orang", "scene": "res://scenes/levels/level_03/level_03.tscn", "badge": "penjaga_privasi", "goal": "Minta izin sebelum menyebarkan foto atau informasi pribadi."},
	{"id": 4, "title": "Jangan Terburu-buru Membalas", "scene": "res://scenes/levels/level_04/level_04.tscn", "badge": "komunikator_hebat", "goal": "Tenangkan diri dan gunakan kata-kata yang baik saat konflik."},
	{"id": 5, "title": "Semua Teman Punya Peran", "scene": "res://scenes/levels/level_05/level_05.tscn", "badge": "teman_peduli", "goal": "Peduli dan tidak mengucilkan teman."},
	{"id": 6, "title": "Pesan yang Menyebar", "scene": "res://scenes/levels/level_06/level_06.tscn", "badge": "warga_digital_bijak", "goal": "Menerapkan semua prinsip kewargaan digital."},
]

var unlocked: Array = []
var completed: Array = []
var last_level: int = 0
var current_level: int = 0


func _ready() -> void:
	reset()


func reset() -> void:
	unlocked = []
	completed = []
	last_level = 0
	current_level = 0


func info(n: int) -> Dictionary:
	if n >= 1 and n <= LEVELS.size():
		return LEVELS[n - 1]
	return {}


func is_unlocked(n: int) -> bool:
	return unlocked.has(n)


func is_completed(n: int) -> bool:
	return completed.has(n)


func unlock(n: int) -> void:
	if n >= 1 and n <= LEVELS.size() and not unlocked.has(n):
		unlocked.append(n)


func complete(n: int) -> void:
	if not completed.has(n):
		completed.append(n)
	unlock(n + 1)


func progress_percent() -> int:
	return int(round(100.0 * completed.size() / float(LEVELS.size())))


func to_dict() -> Dictionary:
	return {"unlocked": unlocked, "completed": completed, "last_level": last_level}


func from_dict(d: Dictionary) -> void:
	unlocked = []
	completed = []
	for v in d.get("unlocked", []):
		unlocked.append(int(v))
	for v in d.get("completed", []):
		completed.append(int(v))
	last_level = int(d.get("last_level", 0))
