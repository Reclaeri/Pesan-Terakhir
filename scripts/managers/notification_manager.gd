extends Node
## Pusat notifikasi: semua notifikasi lewat sini, ditampilkan sebagai toast dan disimpan di riwayat.

signal notification_requested(title: String, body: String, app_id: String, from_key: String, thread_id: String)
signal history_changed
signal unseen_changed(count: int)

const MAX_HISTORY := 20

var history: Array = []
var unseen: int = 0


func reset() -> void:
	history = []
	unseen = 0
	history_changed.emit()
	unseen_changed.emit(unseen)


func push(title: String, body: String, app_id: String = "chat", from_key: String = "", thread_id: String = "") -> void:
	history.push_front({"title": title, "body": body, "app": app_id, "from": from_key, "thread": thread_id})
	if history.size() > MAX_HISTORY:
		history = history.slice(0, MAX_HISTORY)
	unseen += 1
	history_changed.emit()
	unseen_changed.emit(unseen)
	notification_requested.emit(title, body, app_id, from_key, thread_id)


func mark_seen() -> void:
	unseen = 0
	unseen_changed.emit(unseen)
