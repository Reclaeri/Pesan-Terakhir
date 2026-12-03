class_name Level02
extends LevelBase
## Level 2 - Candaan yang Menyakitkan


func run() -> void:
	phone.reset_chat()
	phone.add_thread("grup", "KELAS 5 CERIA", "naya", true)
	stage.show_char("raka", "left")
	stage.show_char("dito", "center")
	stage.show_char("bima", "right")
	await say([["narator", "Istirahat di kelas. Dito sedang asyik dengan smartphone-nya."]])
	# Id pesan (rid) mengacu ke data/minigames/group_rescue.json: pesan biasa (m1, m4) ikut ada
	# sebagai pengecoh, sama seperti pada Group Rescue yang lama.
	await phone.post_seq("grup", [
		["naya", "Selamat siang semuanya!", "", {"rid": "m1"}],
		["dito", "Bima kalau ngomong pelan banget kayak siput, wkwk", "emoji_06_tertawa_menunjuk", {"rid": "m2"}],
		["caca", "wkwkwk iya bener!", "", {"rid": "m3"}],
		["dito", "Jangan lupa tugas dikumpulkan hari Jumat ya", "", {"rid": "m4"}],
		["naya", "Eh, itu agak keterlaluan nggak sih?", "", {"rid": "m5"}],
		["bima", "Oh... iya. Ya sudah.", "", {"rid": "m6"}],
		["bima", "Aku diam saja ya.", "", {"rid": "m6"}],
	], 0.8)
	await await_chat("grup", "Buka Chat dan baca percakapan grup. Perhatikan jawaban Bima.")
	var q: Dictionary = await ask_choice("Perhatikan perasaan Bima", "Bima membalas dengan pesan pendek. Apa kemungkinan perasaannya?", [
		{"text": "Bima senang karena jadi bahan tertawaan.", "good": false, "why": "Orang yang diam dan menjawab pendek biasanya sedang tidak nyaman, bukan senang."},
		{"text": "Bima sedih dan malu, tetapi tidak berani bilang.", "good": true, "why": "Tepat! Walau tidak marah, jawaban pendek dan sikap diam bisa menandakan ia terluka."},
		{"text": "Bima tidak merasakan apa-apa.", "good": false, "why": "Setiap orang punya perasaan. Jangan menyimpulkan bahwa candaan itu tidak apa-apa."},
	])
	await say([[ "raka", "Ada beberapa pesan yang jelas menyakiti Bima. Aku harus menyimpan buktinya dan melaporkannya." ]])
	# Group Rescue kini dikerjakan langsung di Chat: ketuk pesan, lalu Simpan bukti atau Laporkan.
	var rescue_cfg: Dictionary = UIKit.read_json("res://data/minigames/group_rescue.json")
	await await_chat("grup", String(rescue_cfg.get("instruction", "Simpan bukti pesan yang merundung dan laporkan pesan yang tidak pantas.")))
	var mg: Dictionary = await phone.request_activity("rescue", "chat", "grup", rescue_cfg, ChatRescue.make_state())
	set_task("")
	GameManager.set_flag("helped_bima", false)
	await perspective("Bima", "ia merasa malu dan berharap ada yang membelanya, tetapi takut mengatakannya.")
	event_notify("Naya: Bima kelihatan diam terus", "Raka, Bima dari tadi diam. Kamu bisa bantu?", "contacts")
	await await_open("contacts", "Buka Contacts, pilih Bima, lalu ketuk Kirim Pesan.")
	await await_chat("dm_bima", "Ketuk \"Kirim Pesan\" pada profil Bima.", false)
	var dm: Dictionary = await type_loop("dm_bima", "Ketik pesan dukungan untuk Bima dengan kata-katamu sendiri. Tunjukkan kamu peduli dan ada di pihaknya.", {
		"min_len": 15,
		"groups": [
			{"words": ["bima", "kamu"], "hint": "menyapa Bima"},
			{"words": ["nggak apa", "tidak apa", "baik-baik", "baik baik", "sedih", "nyaman", "keterlaluan", "tidak enak", "nggak enak", "maaf"], "hint": "menanyakan atau memahami perasaannya"},
			{"words": ["aku di pihakmu", "di sini", "di pihak", "bantu", "temani", "teman", "dukung", "peduli", "ada untuk"], "hint": "menunjukkan dukungan"}
		],
		"forbidden": ["baper", "lebay", "cengeng", "lemah", "cuma bercanda", "santai aja"],
		"example": "Bima, candaan tadi nggak enak ya. Kamu baik-baik saja? Aku di pihakmu dan siap menemanimu."
	}, {
		"log": "Mengirim pesan dukungan kepada Bima",
		"flag": "helped_bima", "rel": {"bima": 12},
		"reaction": [["bima", "Makasih, Raka. Sebenarnya aku sedih banget tadi."]],
		"reaction_bad": [["bima", "Oh... iya. Ya sudah."]]
	})
	await await_chat("grup", "Kembali ke grup KELAS 5 CERIA dan ingatkan Dito dengan sopan.")
	var gr: Dictionary = await type_loop("grup", "Ketik pesan di grup untuk mengingatkan Dito dengan sopan, tanpa menghina.", {
		"min_len": 15,
		"groups": [
			{"words": ["dito", "teman-teman", "teman teman", "semua"], "hint": "menyebut Dito atau teman-teman"},
			{"words": ["tidak nyaman", "nggak nyaman", "menyakiti", "menyakitkan", "keterlaluan", "nggak lucu", "tidak lucu", "sedih", "tersinggung", "tidak baik", "kurang baik"], "hint": "menjelaskan candaan itu menyakiti"},
			{"words": ["maaf", "minta maaf", "hapus", "berhenti", "jangan diulang", "stop", "yuk", "ayo"], "hint": "mengajak meminta maaf atau berhenti"}
		],
		"forbidden": ["bodoh", "jahat", "goblok", "tolol", "bego", "dasar", "tukang ejek", "benci"],
		"example": "Dito, candaan tadi bikin Bima nggak nyaman. Yuk minta maaf ke Bima ya."
	}, {
		"log": "Mengingatkan Dito dengan sopan",
		"flag": "reminded_dito", "rel": {"dito": 8, "naya": 3, "bima": 3},
		"reaction": [["dito", "Eh... iya ya. Maaf ya, Bima. Aku nggak mikir."], ["bima", "Terima kasih, Dito. Terima kasih, Raka."], ["naya", "Bagus, Raka!"]],
		"reaction_bad": [["naya", "Coba pakai kata yang lebih tenang ya, Raka."]]
	})
	var side_score: int = 0
	var side_id := "sq_bima_keluar"
	if not GameManager.side_done.has(side_id):
		var side_cfg := side_config(side_id)
		set_side(String(side_cfg.get("title", "Bima keluar dari grup. Ajak dia kembali tanpa memaksa.")))
		await phone.post_seq("grup", [["sistem", "Bima keluar dari grup"]], 0.5)
		event_notify("Bima keluar dari grup", String(side_cfg.get("offer", "Bima keluar dari grup. Mau menghubunginya?")), "contacts")
		var side_ok: bool = await ConfirmPopup.ask(self, String(side_cfg.get("offer", "Bima keluar dari grup karena masih sedih. Mau mengajaknya kembali tanpa memaksa?")), "Ayo hubungi", "Nanti saja")
		if side_ok:
			await await_chat("dm_bima", "Buka chat pribadi Bima dari Contacts atau notifikasi.", false)
			var inv: Dictionary = await type_loop("dm_bima", "Ketik ajakan untuk Bima kembali ke grup. Jangan memaksanya, beri ia pilihan.", {
				"min_len": 15,
				"groups": [
					{"words": ["kembali", "balik", "gabung", "masuk lagi", "ikut lagi", "di grup"], "hint": "mengajak kembali ke grup"},
					{"words": ["kalau kamu mau", "kalau mau", "kapan pun", "kapan saja", "terserah", "tidak apa", "nggak apa", "tidak memaksa", "nggak maksa", "pelan-pelan", "siap"], "hint": "tidak memaksa, memberi pilihan"}
				],
				"forbidden": ["harus", "wajib", "paksa", "pokoknya", "cengeng", "baper"],
				"example": "Bima, kalau kamu mau, kamu boleh kembali ke grup kapan pun. Nggak apa-apa kalau butuh waktu dulu."
			}, {
				"log": "Mengajak Bima kembali tanpa memaksa",
				"rel": {"bima": 6},
				"reaction": [["bima", "Makasih ya, Raka. Nanti aku pikirkan dulu."]],
				"reaction_bad": [["bima", "Aku belum mau balik..."]]
			})
			side_score = int(inv.get("score", 0))
			GameManager.complete_side(side_id, side_score, 2, String(side_cfg.get("note", "Mengajak Bima kembali ke grup tanpa memaksa.")))
		set_side("")
	await offer_side_quest("sq_link")
	await offer_side_quest("sq_teman_asing")
	var dm_q: int = int(dm.get("score", 0))
	var gr_q: int = int(gr.get("score", 0))
	var score: int = int(round(float(mg.get("score", 0)) * 0.5)) + int(round(float(dm_q) * 0.25)) + int(round(float(gr_q) * 0.25))
	if side_score >= 60:
		score = mini(100, score + 5)
	if bool(q["good"]) and int(q["tries"]) == 1:
		score = mini(100, score + 5)
	var message := "Bima merasa lebih tenang berkat kepedulianmu!"
	if dm_q >= 60 and gr_q >= 60:
		await say([["bima", "Raka, terima kasih sudah peduli padaku."]])
	else:
		await say([["naya", "Bima masih butuh dukungan. Kita bisa memperbaiki kata-kata kita saat lain kali."]])
		message = "Kamu sudah mengenali candaan yang menyakiti, tetapi cara membela Bima masih dapat diperbaiki."
	finish(score, [
		"Candaan yang membuat orang malu adalah candaan yang menyakiti.",
		"Perhatikan respons teman: diam dan jawaban pendek bisa tanda tidak nyaman.",
		"Jadilah pembela dengan cara sopan, bukan ikut menertawakan atau membalas dengan hinaan.",
	], message)
