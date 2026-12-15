extends Node
## Mengelola badge.

signal badge_earned(id: String)

const BADGES := {
	"detektif_fakta": {"name": "Detektif Fakta", "desc": "Memeriksa sumber sebelum percaya.", "color": Color("#4A90D9")},
	"sahabat_digital": {"name": "Sahabat Digital", "desc": "Membantu teman yang tersakiti.", "color": Color("#F5A623")},
	"penjaga_privasi": {"name": "Penjaga Privasi", "desc": "Melindungi data pribadi teman.", "color": Color("#7B61C9")},
	"komunikator_hebat": {"name": "Pengendali Emosi", "desc": "Menenangkan diri dan berbicara baik saat konflik.", "color": Color("#2FB67C")},
	"teman_peduli": {"name": "Teman Inklusif", "desc": "Mengajak teman bergabung.", "color": Color("#E8638B")},
	"warga_digital_bijak": {"name": "Pahlawan Digital", "desc": "Menyelesaikan semua level dengan baik.", "color": Color("#E0A800")},
}
const ORDER := ["detektif_fakta", "sahabat_digital", "penjaga_privasi", "komunikator_hebat", "teman_peduli", "warga_digital_bijak"]

var earned: Dictionary = {}


func reset() -> void:
	earned = {}


func has_badge(id: String) -> bool:
	return earned.has(id)


## Mengembalikan true jika badge baru diperoleh.
func award(id: String) -> bool:
	if earned.has(id) or not BADGES.has(id):
		return false
	earned[id] = true
	badge_earned.emit(id)
	return true


func badge_name(id: String) -> String:
	return String(BADGES[id]["name"]) if BADGES.has(id) else id


## Badge akhir: semua level selesai dengan minimal 2 bintang.
func check_final() -> bool:
	for n in range(1, 7):
		if ScoreManager.stars_of(n) < 2:
			return false
	return award("warga_digital_bijak")


func to_dict() -> Dictionary:
	return {"earned": earned.keys()}


func from_dict(d: Dictionary) -> void:
	earned = {}
	for id in d.get("earned", []):
		earned[String(id)] = true
