extends Node
## Status smartphone yang sedang aktif: referensi ponsel, jam simulasi, baterai, dan riwayat aplikasi.

signal time_changed(text: String)
signal battery_changed(percent: int)
signal recents_changed

const START_MINUTE := 9 * 60 + 40
const MAX_RECENTS := 4

var phone: Smartphone = null
var minute: int = START_MINUTE
var battery: int = 87
var recent_apps: Array = []
var _ticks: int = 0


## Dipanggil Smartphone saat dibuat: reset jam, baterai, dan riwayat aplikasi.
func attach(p: Smartphone) -> void:
	phone = p
	minute = START_MINUTE
	battery = 87
	_ticks = 0
	recent_apps = []
	time_changed.emit(clock_text())
	battery_changed.emit(battery)
	recents_changed.emit()


func detach(p: Smartphone) -> void:
	if phone == p:
		phone = null


func clock_text() -> String:
	return "%02d:%02d" % [(minute / 60) % 24, minute % 60]


## Maju satu menit (dipanggil tiap pesan masuk); baterai turun pelan.
func tick() -> String:
	minute += 1
	_ticks += 1
	if _ticks % 12 == 0 and battery > 20:
		battery -= 1
		battery_changed.emit(battery)
	var text := clock_text()
	time_changed.emit(text)
	return text


func push_recent(id: String) -> void:
	recent_apps.erase(id)
	recent_apps.push_front(id)
	if recent_apps.size() > MAX_RECENTS:
		recent_apps = recent_apps.slice(0, MAX_RECENTS)
	recents_changed.emit()


## Buka aplikasi pada smartphone yang sedang aktif (mis. dari panel notifikasi).
func open(id: String, args: Dictionary = {}) -> void:
	if phone != null:
		phone.open_app(id, args)
