class_name NotificationRush
extends CardSort
## NOTIFICATION RUSH (Prolog): seret notifikasi ke kategori Penting, Bisa nanti, atau Mencurigakan.
## Logika seret memakai CardSort. Data: res://data/minigames/notification_rush.json.


func _data_path() -> String:
	return "res://data/minigames/notification_rush.json"


func build() -> void:
	left_word = "Notifikasi"
	super.build()
	show_feedback("Notifikasi masuk! Seret tiap notifikasi ke kategori yang tepat, atau klik notifikasi lalu klik kategorinya.", true, false)
	# Notifikasi muncul satu per satu seperti masuk ke HP.
	var i: int = 0
	for id in _card_nodes:
		var n: Control = _card_nodes[id]
		n.modulate.a = 0.0
		var tw := n.create_tween()
		tw.tween_interval(0.35 * float(i))
		tw.tween_callback(func(): AudioManager.play_sfx("notif"))
		tw.tween_property(n, "modulate:a", 1.0, 0.25)
		i += 1
