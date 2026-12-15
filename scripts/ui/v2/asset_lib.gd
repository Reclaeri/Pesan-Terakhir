class_name AssetLib
extends RefCounted
## Pintu tunggal ke aset UI v2 (hasil potongan sprite sheet). Semua fungsi aman:
## bila file belum ada / belum diimpor, hasilnya null dan pemanggil memakai cadangan.

const ROOT := "res://assets/ui/v2/"

## Ekspresi Raka -> file. Kunci Indonesia sengaja dibuat longgar supaya data dialog mudah.
const RAKA := {
	"senang": "raka/raka_senang", "terkejut": "raka/raka_terkejut", "bingung": "raka/raka_bingung",
	"jempol": "raka/raka_jempol", "sedih": "raka/raka_sedih", "marah": "raka/raka_marah",
	"kaget": "raka/raka_kaget", "khawatir": "raka/raka_khawatir", "takut": "raka/raka_khawatir",
}
const NOTIF_ICON := {
	"pesan": "notif/ic_pesan", "kalender": "notif/ic_kalender", "teman": "notif/ic_teman",
	"pengumuman": "notif/ic_pengumuman", "peringatan": "notif/ic_peringatan",
	"chat": "notif/ic_chat", "suka": "notif/ic_suka", "hati": "notif/ic_hati", "bintang": "notif/ic_bintang",
}
static var _cache: Dictionary = {}


static func tex(rel: String) -> Texture2D:
	if _cache.has(rel):
		return _cache[rel]
	var path: String = ROOT + rel + ".png"
	var t: Texture2D = null
	if ResourceLoader.exists(path):
		var r = load(path)
		if r is Texture2D:
			t = r
	elif FileAccess.file_exists(path):
		# Belum diimpor (mis. dijalankan sebelum editor sempat mengimpor): muat langsung dari PNG.
		var img := Image.load_from_file(path)
		if img != null and not img.is_empty():
			t = ImageTexture.create_from_image(img)
	if t == null:
		push_warning("Aset UI v2 tidak ditemukan: %s" % path)
	_cache[rel] = t
	return t


static func raka(expression: String) -> Texture2D:
	return tex(String(RAKA.get(expression, RAKA["senang"])))


static func has_raka(expression: String) -> bool:
	return RAKA.has(expression)


static func notif_icon(kind: String) -> Texture2D:
	return tex(String(NOTIF_ICON.get(kind, "notif/ic_pesan")))


## TextureRect siap pakai (tidak menangkap klik). Mengembalikan node kosong bila aset tidak ada.
static func rect(rel: String, size: Vector2 = Vector2.ZERO) -> TextureRect:
	var r := TextureRect.new()
	r.texture = tex(rel)
	r.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	r.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	r.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	if size != Vector2.ZERO:
		r.custom_minimum_size = size
		r.size = size
	return r
