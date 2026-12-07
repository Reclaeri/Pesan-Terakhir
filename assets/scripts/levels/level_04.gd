class_name Level04
extends LevelBase
## Level 4 - Jangan Terburu-buru Membalas (Message Reaction & Rewrite)
## Urutan (sesuai konsep, semuanya di dalam smartphone):
##   A. Chat Reaction: pemain mengetuk pesan di Chat untuk melihat dampaknya; ekspresi Dito berubah (senang -> bingung -> kesal)
##   B. Emotional Meter: indikator emosi Raka + 3 langkah singkat (tarik napas, tunggu, baca ulang) sebelum membalas
##   C. Rewrite the Message: draf marah ada di kolom pesan, pemain menulis ulang; pesan dinilai utuh (bukan hanya kata kunci);
##      pesan awal dan pesan baru ditampilkan berdampingan; Dito bereaksi sesuai kualitas pesan
##   D. Hold Send Challenge (misi tambahan): pilih draf yang ditahan, lalu pilih Kirim sekarang / Simpan sebagai draf / Edit kembali
## Data: data/minigames/recognize_l4.json, calm_l4.json, rewrite_l4.json, hold_send_l4.json


## Ekspresi karakter mengikuti pesan yang sedang diperiksa pemain atau langkah menenangkan diri.
func _on_phone_action(id: String) -> void:
	match id:
		"recognize_m1", "recognize_m2":
			stage.set_mood("dito", "bingung")
		"recognize_m3":
			stage.set_mood("dito", "kesal")
		"calm_1":
			stage.set_mood("raka", "kesal")
		"calm_3":
			stage.set_mood("raka", "tenang")


## Taruh draf di kolom pesan Chat (belum dikirim). Chat digambar ulang bila sedang terbuka di percakapan itu.
func _show_draft(thread: String, text: String) -> void:
	phone.drafts[thread] = text
	if phone.current_app_id == "chat" and (phone.current_app as ChatApp).current_thread == thread:
		(phone.current_app as ChatApp).open_thread(thread)


func run() -> void:
	phone.reset_chat()
	phone.add_thread("grup", "KELAS 7 CERIA", "naya", true)
	var dm_id: String = phone.ensure_dm("dito")
	phone.action_done.connect(_on_phone_action)
	stage.show_char("raka", "left")
	stage.show_char("dito", "center")
	stage.set_mood("dito", "senang")
	set_side("Misi tambahan: berlatih menahan pesan sebelum dikirim (opsional).")
	await say([["narator", "Sore di kamar Raka. Tugas kelompok harus dikumpulkan Jumat. Raka dan Dito sedang berbagi tugas lewat pesan pribadi."]])
	# Id pesan (rid) mengacu ke data/minigames/recognize_l4.json.
	phone.post(dm_id, "raka", "Dito, tugas kelompok kita dikumpulkan hari Jumat ya.", "", {"rid": "m0"})
	await phone.post_seq(dm_id, [["dito", "Siap! Aku mulai nanti sore."]], 0.7)
	phone.post(dm_id, "raka", "Dito, bagian gambar kamu aja ya. Gambarmu kan bagus banget, kayak gambar anak TK wkwk", "", {"rid": "m1"})
	await wait(0.6)
	stage.set_mood("dito", "bingung")
	await phone.post_seq(dm_id, [["dito", "Maksudmu gambarku jelek?", "", {"rid": "m2"}]], 0.9)
	stage.set_mood("dito", "kesal")
	await phone.post_seq(dm_id, [["dito", "Oh gitu. Ya sudah, kerjakan sendiri saja semuanya!", "", {"rid": "m3"}]], 0.9)
	await phone.post_seq("grup", [["caca", "Waduh, Dito kelihatan kesal nih..."]], 0.6)

	# ---- A. Chat Reaction: ketuk pesan, lihat dampaknya pada perasaan Dito
	await await_chat(dm_id, "Buka Chat dan baca percakapan Raka dengan Dito. Perhatikan perasaan Dito.")
	await say([["raka", "Aku cuma bercanda! Kok Dito marah? Aku harus memeriksa pesan-pesan tadi."]])
	var rec_cfg: Dictionary = UIKit.read_json("res://data/minigames/recognize_l4.json")
	set_task("Ketuk pesan, pilih \"Lihat dampak pesan ini\". Periksa 3 pesan yang memengaruhi Dito.", "chat")
	var rec: Dictionary = await phone.request_activity("rescue", "chat", dm_id, rec_cfg, ChatRescue.make_state())
	set_task("")
	GameManager.add_note(4, "Candaan tanpa penjelasan bisa dibaca sebagai sindiran.", "Chat")
	log_choice("Memeriksa dampak pesan terhadap perasaan Dito", int(rec.get("score", 0)) >= 60)
	await perspective("Dito", "ia merasa gambarnya diejek, lalu membalas dengan kesal.")

	# ---- B. Emotional Meter: tenangkan diri dulu (singkat), draf marah masih di kolom pesan
	var rw_cfg: Dictionary = UIKit.read_json("res://data/minigames/rewrite_l4.json")
	stage.set_mood("raka", "marah")
	await say([
		["raka", "Rasanya kesal sekali! Jariku sudah mau mengetik balasan emosional..."],
		["narator", "Ingat: jari yang lebih cepat dari pikiran bisa membuat masalah makin besar."],
	])
	_show_draft(dm_id, String(rw_cfg.get("original", "")))
	await await_chat(dm_id, "Kembali ke chat Dito. Draf marahmu belum terkirim. Tenangkan dirimu dulu.", false)
	var calm_cfg: Dictionary = UIKit.read_json("res://data/minigames/calm_l4.json")
	set_task("Tenangkan Raka: tekan langkah di layar Chat sampai emosi Raka tenang.", "chat")
	var calm: Dictionary = await phone.request_activity("calm", "chat", dm_id, calm_cfg, ChatCalm.make_state(calm_cfg))
	set_task("")
	stage.set_mood("raka", "tenang")
	GameManager.add_note(4, "Tarik napas, tunggu sebentar, dan baca ulang pesan sebelum membalas.", "Emotional Meter")
	log_choice("Menenangkan diri sebelum membalas", bool(calm.get("calm", false)))
	GameManager.award_points(2)
	await say([["raka", "Sekarang kepalaku lebih dingin. Aku akan menulis ulang pesanku dengan sopan."]])

	# ---- C. Rewrite the Message: tulis ulang di Chat, dinilai dari seluruh isi pesan
	await await_chat(dm_id, "Edit draf balasanmu di kolom pesan agar sopan dan jelas, lalu tekan Kirim.", false)
	var rw: Dictionary = await phone.request_typed(dm_id, String(rw_cfg.get("instruction", "")), rw_cfg.get("rule", {}), {
		"mode": "rewrite", "draft": String(rw_cfg.get("original", "")), "suggest": String(rw_cfg.get("suggest", "")),
		"meter": ChatCalm.label_of(int(calm.get("meter", 15)))
	})
	set_task("")
	var sc: int = int(rw.get("score", 0))
	DigitalFootprintManager.record(4, "Pesan klarifikasi", String(rw.get("text", "")), 0)
	await _show_before_after(String(rw_cfg.get("original", "")), String(rw.get("text", "")), rw_cfg)
	await wait(0.4)
	# Reaksi Dito mengikuti kualitas pesan (bukan hanya skor).
	var resolved: bool = sc >= 60
	if sc >= 85:
		stage.set_mood("dito", "senang")
		await phone.post_seq(dm_id, [["dito", "Oh... aku salah paham. Maaf ya, Raka."], ["dito", "Ayo kita kerjakan bareng.", "emoji_08_jempol"]])
		await phone.post_seq("grup", [["naya", "Yeay, akur lagi!"]], 0.6)
	elif resolved:
		stage.set_mood("dito", "normal")
		await phone.post_seq(dm_id, [["dito", "Hmm, oke, aku mengerti maksudmu sekarang."], ["dito", "Lain kali jelaskan dulu ya, supaya tidak salah paham."]])
		await phone.post_seq("grup", [["naya", "Syukurlah, sudah baikan."]], 0.6)
	else:
		stage.set_mood("dito", "kesal")
		await phone.post_seq(dm_id, [["dito", "Hmm, iya deh. Tapi aku masih agak kesal."]])
	if resolved:
		GameManager.set_flag("resolved_conflict", true)
		RelationshipManager.apply({"dito": 10 if sc >= 85 else 6, "naya": 4})
		log_choice("Menyelesaikan salah paham dengan pesan klarifikasi", true)
		GameManager.award_points(3)
	else:
		RelationshipManager.change("dito", -2)
		log_choice("Salah paham belum sepenuhnya selesai", false)

	# ---- D. Hold Send Challenge (misi tambahan)
	var side_score: int = 0
	var side_id := "sq_hampir_terkirim"
	if not GameManager.side_done.has(side_id):
		var side_cfg: Dictionary = side_config(side_id)
		set_side(String(side_cfg.get("title", "Jeda Sebelum Mengirim")))
		event_notify(String(side_cfg.get("title", "Jeda Sebelum Mengirim")), "Ada misi tambahan baru. Kamu boleh memilih untuk ikut.", "chat")
		var side_ok: bool = await ConfirmPopup.ask(self, String(side_cfg.get("offer", "Mau berlatih menahan pesan sebelum dikirim?")), "Ayo latihan", "Nanti saja")
		if side_ok:
			side_score = await _hold_send_challenge()
			GameManager.complete_side(side_id, side_score, 4, String(side_cfg.get("note", "Menahan diri dan membaca ulang pesan sebelum mengirim.")))
			await say([["narator", "Misi tambahan selesai: %s. Kamu mendapat poin tanggung jawab digital!" % String(side_cfg.get("title", ""))]])
	set_side("")
	await offer_side_quest("sq_otp")
	# Skor: Chat Reaction 20, Emotional Meter 10, Rewrite Message 70 (+5 bila Hold Send baik).
	var score: int = int(round(float(rec.get("score", 0)) * 0.20)) + (10 if bool(calm.get("calm", false)) else 0) + int(round(float(sc) * 0.70))
	if side_score >= 60:
		score = mini(100, score + 5)
	var lines := [
		"Candaan tanpa penjelasan bisa terbaca sebagai sindiran di chat.",
		"Tarik napas, tunggu sebentar, lalu baca ulang sebelum membalas.",
	]
	var message := "Salah paham mereda karena kamu memilih kata dengan bijak!"
	if resolved:
		lines.append("Meminta maaf, menjelaskan maksud, dan mengajak bicara baik-baik membantu Dito memahami.")
	else:
		lines.append("Jika suasana masih panas, beri waktu lalu lanjutkan bicara dengan tenang.")
		message = "Dito masih membutuhkan waktu. Kamu bisa memperbaiki cara berkomunikasi saat mengulang level."
	finish(score, lines, message)


## Hold Send Challenge: (1) pilih draf yang sebaiknya ditahan/diperbaiki, (2) pilih tindakan untuk tiap draf.
## Mengembalikan skor 0-100.
func _hold_send_challenge() -> int:
	var cfg: Dictionary = UIKit.read_json("res://data/minigames/hold_send_l4.json")
	var drafts: Array = cfg.get("drafts", [])
	var items: Array = []
	for d in drafts:
		items.append({"id": String(d["id"]), "text": "%s: \"%s\"" % [String(d["label"]), String(d["text"])], "good": bool(d["hold"]), "why": String(d["why"])})
	items[0]["all_good"] = "Pesan marah dan sindiran perlu ditahan atau diperbaiki. Pesan sopan boleh dikirim."
	var r1: Dictionary = await ask_multi(String(cfg.get("title", "Tahan Sebelum Kirim")), "Pesanmu belum terkirim. Berhenti sejenak dan baca ulang.", String(cfg.get("select_prompt", "")), items)
	var acts: Dictionary = cfg.get("actions", {})
	var fb: Dictionary = cfg.get("feedback", {})
	var total2: int = 0
	var n: int = 0
	for d in drafts:
		n += 1
		var did: String = String(d["id"])
		var hold: bool = bool(d["hold"])
		var f: Dictionary = fb.get(did, {})
		var options: Array = [
			{"text": String(acts.get("kirim", "Kirim sekarang")), "good": not hold, "why": String(f.get("kirim", ""))},
			{"text": String(acts.get("draf", "Simpan sebagai draf")), "good": hold, "why": String(f.get("draf", ""))},
			{"text": String(acts.get("edit", "Edit kembali")), "good": hold, "why": String(f.get("edit", ""))},
		]
		var prompt: String = "Draf %d dari %d (%s):\n\"%s\"\n\n%s" % [n, drafts.size(), String(d["label"]), String(d["text"]), String(cfg.get("action_prompt", "Apa yang kamu lakukan?"))]
		var r: Dictionary = await ask_choice(String(cfg.get("title", "Tahan Sebelum Kirim")), prompt, options, true)
		total2 += clampi(100 - 30 * (int(r.get("tries", 1)) - 1), 10, 100)
	var avg2: int = int(round(float(total2) / float(maxi(1, n))))
	return clampi(int(round(float(r1.get("score", 0)) * 0.4 + float(avg2) * 0.6)), 0, 100)


## Kriteria pesan yang baik: hasil per kriteria untuk satu teks (dinilai dari aturan, bukan satu kata kunci).
func _criteria_results(text: String, rule: Dictionary, criteria: Array) -> Array:
	var out: Array = []
	var groups: Array = rule.get("groups", [])
	# Kata kasar membatalkan kriteria lain: pesan yang masih kasar tidak dianggap menjelaskan maksud atau mengajak bicara.
	var chk: Dictionary = TextCheck.evaluate(text, {"min_len": 0, "strict": true, "min_words": 1, "forbidden": rule.get("forbidden", []), "groups": []})
	var polite: bool = (chk["bad"] as Array).is_empty() and not bool(chk.get("shout", false))
	for c in criteria:
		var ok: bool = false
		if String(c.get("kind", "")) == "forbidden":
			ok = polite
		elif c.has("group") and int(c["group"]) < groups.size():
			var chk2: Dictionary = TextCheck.evaluate(text, {"min_len": 0, "strict": true, "min_words": 1, "groups": [groups[int(c["group"])]], "need": 1})
			ok = polite and bool(chk2["ok"])
		out.append({"label": String(c.get("label", "")), "ok": ok})
	return out


## Pesan awal dan pesan baru berdampingan, lengkap dengan kriteria mana yang sudah terpenuhi.
func _show_before_after(before: String, after: String, cfg: Dictionary) -> void:
	var rule: Dictionary = cfg.get("rule", {})
	var criteria: Array = cfg.get("criteria", [])
	var ov := Control.new()
	UIKit.full_rect(ov)
	overlay.add_child(ov)
	var dim := ColorRect.new()
	dim.color = Color(0.1, 0.2, 0.4, 0.55)
	UIKit.full_rect(dim)
	ov.add_child(dim)
	var p := Panel.new()
	p.add_theme_stylebox_override("panel", UIKit.skin_box("card", Color.WHITE, true))
	p.position = Vector2(140, 80)
	p.size = Vector2(1640, 920)
	ov.add_child(p)
	var head := UIKit.label("Sebelum dan Sesudah", 52, UIKit.BLUE_DARK, HORIZONTAL_ALIGNMENT_CENTER)
	head.position = Vector2(0, 36)
	head.size = Vector2(1640, 70)
	p.add_child(head)
	var cols := [
		{"x": 60.0, "title": "Pesan awal (saat marah)", "text": before, "fill": Color("#FFE9E6"), "edge": UIKit.RED},
		{"x": 850.0, "title": "Pesan barumu", "text": after, "fill": Color("#E6F6EC"), "edge": UIKit.GREEN},
	]
	for c in cols:
		var card := Panel.new()
		card.add_theme_stylebox_override("panel", UIKit.box(c["fill"], 28, c["edge"], 5))
		card.position = Vector2(float(c["x"]), 130.0)
		card.size = Vector2(730, 640)
		p.add_child(card)
		var t := UIKit.label(String(c["title"]), 36, UIKit.INK)
		t.position = Vector2(26, 18)
		t.size = Vector2(680, 50)
		card.add_child(t)
		var body := UIKit.label("\"%s\"" % String(c["text"]), 32, UIKit.INK, HORIZONTAL_ALIGNMENT_LEFT, true)
		body.position = Vector2(26, 80)
		body.size = Vector2(680, 250)
		card.add_child(body)
		var results: Array = _criteria_results(String(c["text"]), rule, criteria)
		var y: float = 340.0
		for r in results:
			var good: bool = bool(r["ok"])
			var line := UIKit.label("%s  %s" % ["SUDAH" if good else "BELUM", String(r["label"])], 28, Color("#1F7A4D") if good else Color("#A8402A"), HORIZONTAL_ALIGNMENT_LEFT, true)
			line.position = Vector2(26, y)
			line.size = Vector2(680, 66)
			card.add_child(line)
			y += 70.0
	var go := UIKit.button("LANJUT", "yellow", 46, Vector2(340, 100))
	go.position = Vector2(1240, 790)
	go.size = Vector2(340, 100)
	p.add_child(go)
	UIKit.pop_in(p, 0.3)
	AudioManager.play_sfx("reward")
	await go.pressed
	ov.queue_free()
