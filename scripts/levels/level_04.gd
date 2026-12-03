class_name Level04
extends LevelBase
## Level 4 - Jangan Terburu-buru Membalas (Rewrite the Message)


func run() -> void:
	phone.reset_chat()
	phone.add_thread("grup", "KELAS 5 CERIA", "naya", true)
	var dm_id: String = phone.ensure_dm("dito")
	stage.show_char("raka", "left")
	stage.show_char("dito", "center")
	set_side("Jeda sebelum mengirim pesan yang hampir terkirim.")
	await say([["narator", "Sore di kamar Raka. Tugas kelompok harus dikumpulkan Jumat. Raka dan Dito sedang berbagi tugas lewat pesan pribadi."]])
	phone.post(dm_id, "raka", "Dito, bagian gambar kamu aja ya. Gambarmu kan bagus banget, kayak gambar anak TK wkwk")
	await wait(0.6)
	await phone.post_seq(dm_id, [
		["dito", "Maksudmu gambarku jelek?"],
		["dito", "Oh gitu. Ya sudah, kerjakan sendiri saja semuanya!"],
	], 0.9)
	await phone.post_seq("grup", [
		["caca", "Waduh, Dito kelihatan kesal nih..."],
	], 0.6)
	await await_chat(dm_id, "Buka Chat dan baca percakapan Raka dengan Dito. Cari tahu apa yang membuat Dito marah.")
	await say([
		["raka", "Aku cuma bercanda! Kok Dito marah? Rasanya kesal sekali. Jariku sudah mau mengetik balasan emosional..."],
		["narator", "Ingat: jari yang lebih cepat dari pikiran bisa membuat masalah makin besar."],
	])
	var q: Dictionary = await ask_choice("Mengapa terjadi salah paham?", "Baca lagi percakapan tadi. Apa penyebab Dito tersinggung?", [
		{"text": "Dito memang suka marah-marah tanpa alasan.", "good": false, "why": "Dito punya alasan: ia membaca candaanmu sebagai ejekan."},
		{"text": "Candaan Raka tidak disertai penjelasan, jadi terbaca sebagai sindiran.", "good": true, "why": "Tepat! Di chat tidak ada nada suara dan wajah, jadi candaan mudah dianggap ejekan."},
		{"text": "Dito tidak mau mengerjakan tugas.", "good": false, "why": "Dito justru menanyakan maksud pesanmu. Ia merasa tersinggung."},
	])
	GameManager.add_note(4, "Candaan tanpa penjelasan bisa dibaca sebagai sindiran.", "Chat")
	await perspective("Dito", "ia merasa gambarnya diejek, lalu membalas dengan kesal.")
	await say([["raka", "Draf balasanku masih penuh emosi. Sebelum dikirim, aku akan menulis ulang dengan lebih sopan."]])
	# Rewrite Message kini fitur Chat: draf emosional sudah ada di kolom pesan, pemain mengeditnya,
	# melihat pratinjau, lalu menekan Kirim. Pesan terkirim langsung ke percakapan dengan Dito.
	var rw_cfg: Dictionary = UIKit.read_json("res://data/minigames/rewrite_l4.json")
	await await_chat(dm_id, "Edit draf balasanmu di kolom pesan agar sopan dan jelas, lalu tekan Kirim.")
	var rw: Dictionary = await phone.request_typed(dm_id, String(rw_cfg.get("instruction", "")), rw_cfg.get("rule", {}), {
		"mode": "rewrite", "draft": String(rw_cfg.get("original", "")), "suggest": String(rw_cfg.get("suggest", ""))
	})
	set_task("")
	var sc: int = int(rw.get("score", 0))
	DigitalFootprintManager.record(4, "Pesan klarifikasi", String(rw.get("text", "")), 0)
	await wait(0.9)
	var resolved: bool = sc >= 60
	if resolved:
		await phone.post_seq(dm_id, [["dito", "Oh... aku salah paham. Maaf ya, Raka."], ["dito", "Ayo kita kerjakan bareng.", "emoji_08_jempol"]])
		await phone.post_seq("grup", [["naya", "Yeay, akur lagi!"]], 0.6)
		GameManager.set_flag("resolved_conflict", true)
		RelationshipManager.apply({"dito": 10, "naya": 4})
		log_choice("Menyelesaikan salah paham dengan pesan klarifikasi", true)
		GameManager.award_points(3)
	else:
		await phone.post_seq(dm_id, [["dito", "Hmm, iya deh. Tapi aku masih agak kesal."]])
		RelationshipManager.change("dito", -2)
		log_choice("Salah paham belum sepenuhnya selesai", false)
	var side_score: int = 0
	var side_id := "sq_hampir_terkirim"
	if not GameManager.side_done.has(side_id):
		var side_cfg := side_config(side_id)
		var side_ok: bool = await ConfirmPopup.ask(self, String(side_cfg.get("offer", "Draf pesan marah hampir terkirim. Mau berlatih menahan diri?")), "Ayo latihan", "Nanti saja")
		if side_ok:
			var hs: Dictionary = await run_minigame(String(side_cfg.get("scene", "res://scenes/minigames/hold_send.tscn")), {"draft": "Kalian semua nyebelin! Nggak ada yang ngerti aku!"})
			side_score = int(hs.get("score", 0))
			var re: Dictionary = await ask_choice("Setelah menahan diri", "Pesan itu masih berisi kata marah. Apa yang paling tepat kamu lakukan?", [
				{"text": "Kirim saja, biar semua tahu aku kesal.", "good": false, "why": "Pesan yang sudah terkirim sulit ditarik dan bisa menyakiti banyak orang."},
				{"text": "Baca ulang, hapus kata kasar, atau simpan sebagai draf dan kirim setelah tenang.", "good": true, "why": "Tepat! Berhenti sejenak, baca ulang, dan pikirkan dampaknya sebelum menekan kirim."},
			])
			if not bool(re["good"]):
				side_score = 40
			GameManager.complete_side(side_id, side_score, 4, String(side_cfg.get("note", "Menahan diri dan membaca ulang pesan sebelum mengirim.")))
	set_side("")
	var score: int = sc
	if bool(q["good"]) and int(q["tries"]) == 1:
		score = mini(100, score + 5)
	if side_score >= 60:
		score = mini(100, score + 5)
	await offer_side_quest("sq_otp")
	var lines := [
		"Candaan tanpa penjelasan bisa terbaca sebagai sindiran di chat.",
		"Tarik napas dulu, baca ulang, lalu tulis pesan yang sopan dan jelas.",
	]
	var message := "Salah paham mereda karena kamu memilih kata dengan bijak!"
	if resolved:
		lines.append("Menjelaskan maksud dan mengajak bicara baik-baik membantu Dito memahami.")
	else:
		lines.append("Jika suasana masih panas, beri waktu lalu lanjutkan bicara dengan tenang.")
		message = "Dito masih membutuhkan waktu. Kamu bisa memperbaiki cara berkomunikasi saat mengulang level."
	finish(score, lines, message)
