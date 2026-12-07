class_name ChatCalm
extends RefCounted
## Aktivitas "Emotional Meter" (Level 4) di dalam aplikasi Chat.
## Sebelum membalas, pemain melihat indikator emosi Raka (Sangat marah / Mulai kesal / Tenang), lalu menjalankan
## 3 langkah singkat: tarik napas, tunggu beberapa detik, baca ulang pesan. Setelah tenang, tombol
## "Mulai menulis balasan" muncul. Aktivitas sengaja singkat (total sekitar 8 detik) supaya tidak mengganggu cerita.
## Data: res://data/minigames/calm_l4.json (steps: label, busy, seconds, meter, after).
## Status disimpan di Smartphone.pending_activity["state"] supaya utuh saat Chat ditutup lalu dibuka lagi.


static func make_state(cfg: Dictionary) -> Dictionary:
	return {"step": 0, "meter": int(cfg.get("start_meter", 90)), "done": false, "feedback": {}}


static func steps(cfg: Dictionary) -> Array:
	return cfg.get("steps", [])


## Langkah yang sedang menunggu pemain ({} bila semua langkah sudah selesai).
static func current(cfg: Dictionary, state: Dictionary) -> Dictionary:
	var arr: Array = steps(cfg)
	var i: int = int(state.get("step", 0))
	if i < 0 or i >= arr.size():
		return {}
	return arr[i]


## Nama tingkat emosi dari nilai meter 0-100.
static func label_of(meter: int) -> String:
	if meter >= 67:
		return "Sangat marah"
	if meter >= 34:
		return "Mulai kesal"
	return "Tenang"


static func color_of(meter: int) -> Color:
	if meter >= 67:
		return Color("#E5534B")
	if meter >= 34:
		return Color("#F5A623")
	return Color("#3DBE7A")


static func progress_text(cfg: Dictionary, state: Dictionary) -> String:
	var total: int = steps(cfg).size()
	var shown: int = mini(int(state.get("step", 0)) + 1, total)
	var head: String = "Emosi Raka: %s" % label_of(int(state.get("meter", 0)))
	if bool(state.get("done", false)):
		return head + "  (siap membalas)"
	return "%s  (langkah %d dari %d)" % [head, shown, total]


## Selesaikan langkah yang sedang berjalan: meter turun dan umpan balik singkat muncul.
static func complete_step(cfg: Dictionary, state: Dictionary) -> void:
	var cur: Dictionary = current(cfg, state)
	if cur.is_empty() or bool(state.get("done", false)):
		return
	state["meter"] = int(cur.get("meter", state["meter"]))
	state["feedback"] = {"text": String(cur.get("after", "")), "good": true}
	state["step"] = int(state["step"]) + 1
	DigitalFootprintManager.record(int(cfg.get("level", 4)), "Menenangkan diri", String(cur.get("label", "")), 0)
	if int(state["step"]) >= steps(cfg).size():
		state["done"] = true
		state["feedback"] = {"text": String(cfg.get("done_text", "Kamu sudah tenang. Sekarang waktunya menulis balasan.")), "good": true}


static func result(_cfg: Dictionary, state: Dictionary) -> Dictionary:
	return {"score": 100, "meter": int(state.get("meter", 0)), "calm": label_of(int(state.get("meter", 100))) == "Tenang", "steps": int(state.get("step", 0))}
