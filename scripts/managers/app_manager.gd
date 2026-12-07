extends Node
## Daftar aplikasi smartphone, info ikon/scene, dan aturan unlock berdasarkan perkembangan cerita.

const APPS := ["chat", "gallery", "browser", "contacts", "settings", "report", "notes", "footprint", "docs", "book"]
const APP_INFO := {
	"chat": {"name": "Chat", "icon_path": "res://assets/smartphone/ikon/app_chat.png", "scene": "res://scenes/apps/chat/chat_app.tscn"},
	"gallery": {"name": "Gallery", "icon_path": "res://assets/smartphone/ikon/app_gallery.png", "scene": "res://scenes/apps/gallery/gallery_app.tscn"},
	"browser": {"name": "Browser", "icon_path": "res://assets/smartphone/ikon/app_browser.png", "scene": "res://scenes/apps/browser/browser_app.tscn"},
	"contacts": {"name": "Contacts", "icon_path": "res://assets/smartphone/ikon/app_contacts.png", "scene": "res://scenes/apps/contacts/contacts_app.tscn"},
	"settings": {"name": "Settings", "icon_path": "res://assets/smartphone/ikon/app_settings.png", "scene": "res://scenes/apps/settings/settings_app.tscn"},
	"report": {"name": "REPORT", "icon_path": "res://assets/smartphone/ikon/app_report.png", "scene": "res://scenes/apps/reports/report_app.tscn"},
	"notes": {"name": "Notes", "icon_path": "res://assets/ui/kit/app_notes.png", "scene": "res://scenes/apps/notes/notes_app.tscn"},
	"footprint": {"name": "Jejak", "icon_path": "res://assets/ui/kit/app_jejak.png", "scene": "res://scenes/apps/digital_footprint/footprint_app.tscn"},
	"docs": {"name": "Dokumen", "icon_path": "res://assets/smartphone/ikon/app_docs.png", "scene": "res://scenes/apps/documents/docs_app.tscn"},
	"book": {"name": "Buku", "icon_path": "res://assets/smartphone/ikon/app_book.png", "scene": "res://scenes/apps/digital_book/book_app.tscn"},
}


func has_app(id: String) -> bool:
	return APP_INFO.has(id)


func app_name(id: String) -> String:
	return String(APP_INFO[id]["name"]) if APP_INFO.has(id) else id


## Aplikasi dibuka bertahap mengikuti cerita agar anak tidak kewalahan:
## Chat, Contacts, Settings, Notes, Report: sejak awal (dipakai di prolog dan aktivitas chat).
## Browser: Level 1. Buku: Level 2. Galeri dan Jejak: Level 3. Dokumen: Level 5.
## Setelah sebuah level selesai, aplikasinya tetap terbuka walau pemain mengulang level awal.
func is_unlocked(id: String) -> bool:
	var cur: int = LevelManager.current_level
	match id:
		"browser":
			return cur >= 1 or LevelManager.is_completed(1)
		"book":
			return cur >= 2 or LevelManager.is_completed(1)
		"gallery", "footprint":
			return cur >= 3 or LevelManager.is_completed(3)
		"docs":
			return cur >= 5 or LevelManager.is_completed(5)
	return true
