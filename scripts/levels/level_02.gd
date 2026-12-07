class_name Level02
extends LevelBase
## Level 2 - Candaan yang Menyakitkan (Cyberbullying Rescue)
## Urutan cerita (sesuai konsep): candaan -> pemain menandai pesan perundungan -> Bima keluar grup ->
## simpan bukti & laporkan -> pesan dukungan untuk Bima (disusun lalu boleh diedit) -> ingatkan Dito (pilih respons,
## boleh tambah penjelasan) -> Dito & Caca minta maaf -> Bima menerima maaf tetapi masih butuh waktu ->
## misi utama: ajak Bima kembali tanpa memaksa.

const SUPPORT_RULE := {
	"min_len": 20, "strict": true,
	"groups": [
		{"words": ["bima", "kamu"], "hint": "menyapa Bima"},
		{"words": ["sedih", "tidak nyaman", "keterlaluan", "tidak enak", "terluka", "malu", "kesal"], "hint": "mengakui perasaan Bima"},
		{"words": ["di pihakmu", "di pihak", "bantu", "temani", "teman", "dukung", "peduli", "mendengarkan", "tidak sendirian"], "hint": "menunjukkan dukungan atau menawarkan bantuan"}
	],
	"forbidden": ["baper", "lebay", "cengeng", "lemah", "cuma bercanda", "santai aja", "harus balas"],
	"example": "Bima, aku tahu kamu pasti sedih. Aku tidak setuju dengan candaan mereka. Kalau kamu butuh teman cerita, aku siap mendengarkan."
}

const EXPLAIN_RULE := {
	"min_len": 15, "strict": true,
	"groups": [
		{"words": ["bima", "dito", "candaan", "bercanda", "mengejek", "ejekan"], "hint": "menyebut Bima atau candaan tadi"},
		{"words": ["sedih", "tidak nyaman", "menyakiti", "menyakitkan", "keterlaluan", "malu", "terluka", "tersinggung"], "hint": "menjelaskan dampaknya bagi Bima"}
	],
	"forbidden": ["bodoh", "jahat", "goblok", "tolol", "bego", "dasar", "benci"],
	"example": "Bima jadi malu dan sedih karena candaan tadi, jadi sebaiknya kita berhenti ya."
}

const INVITE_RULE := {
	"min_len": 15, "strict": true,
	"groups": [
		{"words": ["kembali", "balik", "gabung", "masuk lagi", "ikut lagi", "di grup"], "hint": "mengajak kembali ke grup"},
		{"words": ["kalau kamu mau", "kalau mau", "kapan pun", "kapan saja", "terserah", "tidak apa", "tidak memaksa", "pelan pelan", "siap", "butuh waktu"], "hint": "tidak memaksa, memberi pilihan"}
	],
	"forbidden": ["harus", "wajib", "paksa", "pokoknya", "cengeng", "baper"],
	"example": "Bima, kalau kamu mau, kamu boleh kembali ke grup kapan pun. Tidak apa-apa kalau kamu butuh waktu dulu."
}


## Langkah menyusun pesan dukungan: 3 bagian, tiap bagian ada pilihan yang tepat dan yang kurang tepat.
func _support_compose() -> Dictionary:
	return {"step": 0, "picked": [], "mistakes": 0, "parts": [
		{"label": "Akui perasaan Bima", "options": [
			{"text": "Bima, aku tahu kamu pasti sedih.", "good": true},
			{"text": "Bima, kamu pasti tidak nyaman dengan candaan tadi.", "good": true},
			{"text": "Bima, jangan baper ya, itu cuma bercanda.", "good": false, "why": "Menyebut Bima baper meremehkan perasaannya. Akui dulu bahwa ia terluka."},
		]},
		{"label": "Tunjukkan dukungan", "options": [
			{"text": "Aku tidak setuju dengan candaan mereka dan aku di pihakmu.", "good": true},
			{"text": "Candaan itu keterlaluan, dan kamu tidak sendirian.", "good": true},
			{"text": "Santai saja, nanti juga mereka lupa.", "good": false, "why": "Menyuruh santai tidak membantu. Tunjukkan bahwa kamu ada di pihaknya."},
		]},
		{"label": "Tawarkan bantuan", "options": [
			{"text": "Kalau kamu butuh teman cerita, aku siap mendengarkan.", "good": true},
			{"text": "Kalau mau, aku bisa menemanimu bicara dengan Bu Rani.", "good": true},
			{"text": "Pokoknya kamu harus balas mereka.", "good": false, "why": "Menyuruh membalas hanya membuat masalah makin besar. Tawarkan teman bicara."},
		]},
	]}


## Perubahan ekspresi Bima saat pemain menandai pesan perundungan.
func _on_phone_action(id: String) -> void:
	if id == "recognize_m2":
		stage.set_mood("bima", "malu")
	elif id == "recognize_m3":
		stage.set_mood("bima", "sedih")


func run() -> void:
	phone.reset_chat()
	phone.add_thread("grup", "KELAS 5 CERIA", "naya", true)
	phone.action_done.connect(_on_phone_action)
	stage.show_char("raka", "left")
	stage.show_char("dito", "center")
	stage.show_char("bima", "right")
	await say([["narator", "Istirahat di kelas. Dito sedang asyik dengan smartphone-nya."]])
	# Id pesan (rid) mengacu ke data/minigames/recognize_l2.json dan group_rescue.json.
	await phone.post_seq("grup", [
		["naya", "Selamat siang semuanya!", "", {"rid": "m1"}],
		["dito", "Bima kalau ngomong pelan banget kayak siput, wkwk", "emoji_06_tertawa_menunjuk", {"rid": "m2"}],
	], 0.8)
	stage.set_mood("dito", "tertawa")
	await phone.post_seq("grup", [
		["caca", "wkwkwk iya bener!", "", {"rid": "m3"}],
		["dito", "Jangan lupa tugas dikumpulkan hari Jumat ya", "", {"rid": "m4"}],
		["naya", "Eh, itu agak keterlaluan nggak sih?", "", {"rid": "m5"}],
	], 0.8)
	stage.set_mood("bima", "bingung")
	await phone.post_seq("grup", [
		["bima", "Oh... iya. Ya sudah.", "", {"rid": "m6"}],
		["bima", "Aku diam saja ya.", "", {"rid": "m6"}],
	], 0.8)
	# ---- A. Mengenali perundungan: ketuk pesan, baca dampaknya, lihat ekspresi Bima berubah
	var rec_cfg: Dictionary = UIKit.read_json("res://data/minigames/recognize_l2.json")
	await await_chat("grup", "Buka Chat dan baca percakapan grup. Perhatikan jawaban Bima.")
	await say([["raka", "Ada candaan yang terasa tidak enak. Aku perlu menandai pesan yang merundung Bima."]])
	set_task("Ketuk pesan yang merundung Bima, lalu pilih \"Ini perundungan\".", "chat")
	var rec: Dictionary = await phone.request_activity("rescue", "chat", "grup", rec_cfg, ChatRescue.make_state())
	set_task("")
	stage.set_mood("bima", "sedih")
	# ---- Bima keluar dari grup SEBELUM ada yang meminta maaf
	await perspective("Bima", "ia malu dan sedih. Ia merasa lebih baik tidak berada di grup itu.")
	await phone.post_seq("grup", [["sistem", "Bima keluar dari grup"]], 0.5)
	event_notify("Bima keluar dari grup", "Bima keluar dari KELAS 5 CERIA.", "chat")
	await say([["raka", "Bima keluar dari grup! Ia korban perundungan. Aku harus menyimpan bukti dan melaporkannya."]])
	# ---- B. Save the Evidence: simpan bukti dan laporkan (penghitung bukti di layar HP)
	var rescue_cfg: Dictionary = UIKit.read_json("res://data/minigames/group_rescue.json")
	phone.start_evidence(ChatRescue.need_save(rescue_cfg))
	await await_chat("grup", String(rescue_cfg.get("instruction", "Simpan bukti pesan yang merundung dan laporkan pesan yang tidak pantas.")))
	var mg: Dictionary = await phone.request_activity("rescue", "chat", "grup", rescue_cfg, ChatRescue.make_state())
	phone.clear_evidence()
	set_task("")
	GameManager.set_flag("helped_bima", false)
	# ---- C. Dukungan emosional: hubungi Bima lewat Contacts, susun pesan dari 3 bagian, boleh diedit
	event_notify("Naya: Bima keluar dari grup", "Raka, Bima keluar grup. Kamu bisa menghubunginya?", "contacts")
	await await_open("contacts", "Buka Contacts, pilih Bima, lalu ketuk Kirim Pesan.")
	await await_chat("dm_bima", "Ketuk \"Kirim Pesan\" pada profil Bima.", false)
	var dm: Dictionary = await type_loop("dm_bima", "Susun pesan dukungan untuk Bima: pilih kalimat di tiap langkah, lalu boleh kamu ubah sebelum dikirim.", SUPPORT_RULE, {
		"log": "Mengirim pesan dukungan kepada Bima",
		"flag": "helped_bima", "rel": {"bima": 12},
		"reaction": [["bima", "Makasih, Raka. Sebenarnya aku sedih banget tadi."]],
		"reaction_bad": [["bima", "Oh... iya. Ya sudah."]]
	}, {"compose": _support_compose()})
	# ---- D. Stop the Bullying: pilih respons di grup, boleh tambah penjelasan sendiri
	await say([["raka", "Aku juga harus mengingatkan Dito dengan sopan."]])
	await await_chat("grup", "Kembali ke grup KELAS 5 CERIA dan pilih cara mengingatkan Dito.")
	var stop: Dictionary = await reply_loop("grup", [
		{"text": "Kamu keterlaluan!", "quality": 30, "retry": true, "rel": {"dito": -4},
			"log": "Membalas Dito dengan marah",
			"reaction": [["dito", "Kok kamu marah-marah ke aku sih?"]]},
		{"text": "Dito, candaan tadi membuat Bima sedih. Yuk, kita minta maaf.", "quality": 100, "final": true,
			"log": "Mengingatkan Dito dengan sopan",
			"flag": "reminded_dito", "rel": {"dito": 8, "naya": 3, "bima": 3}},
		{"text": "Aku juga akan mengejek kamu.", "quality": 0, "retry": true, "rel": {"dito": -8, "naya": -3},
			"log": "Mengancam akan membalas ejekan",
			"reaction": [["naya", "Membalas ejekan dengan ejekan tidak menyelesaikan masalah, Raka."]]},
	], "Pilih cara mengingatkan Dito:")
	var stop_q: int = clampi(100 - 25 * (int(stop["tries"]) - 1), 40, 100)
	var explain_bonus: int = 0
	var want_more: bool = await ConfirmPopup.ask(self, "Mau menambahkan penjelasanmu sendiri di grup?", "Ya, tulis", "Lewati")
	if want_more:
		var ex: Dictionary = await type_loop("grup", "Tambahkan penjelasanmu: kenapa candaan tadi menyakiti Bima?", EXPLAIN_RULE, {
			"log": "Menjelaskan dampak candaan kepada Dito",
			"rel": {"dito": 3, "bima": 2}
		})
		if int(ex.get("score", 0)) >= 60:
			explain_bonus = 5
	# ---- Dito dan Caca meminta maaf; Bima menerima tetapi masih butuh waktu
	await phone.post_seq("grup", [
		["dito", "Eh... iya ya. Maaf ya, Bima. Aku nggak mikir."],
		["caca", "Aku juga minta maaf ya, Bima. Tadi aku ikut-ikutan."],
		["naya", "Bagus, Raka!"],
	], 0.9)
	stage.set_mood("dito", "malu")
	await phone.post_seq("dm_bima", [
		["bima", "Aku lihat Dito dan Caca sudah minta maaf. Makasih, Raka."],
		["bima", "Aku terima maafnya, tapi aku masih butuh waktu dulu."],
	], 0.9)
	event_notify("Bima membalas pesanmu", "Aku masih butuh waktu dulu.", "chat")
	await say([["raka", "Permintaan maaf itu baru awalnya. Bima masih butuh waktu, dan aku tidak boleh memaksanya."]])
	# ---- E. Misi utama: ajak Bima kembali tanpa memaksa
	set_side("")
	await await_chat("dm_bima", "Buka chat pribadi Bima dan ajak ia kembali ke grup tanpa memaksa.", false)
	var inv: Dictionary = await type_loop("dm_bima", "Ketik ajakan untuk Bima kembali ke grup. Jangan memaksanya, beri ia pilihan.", INVITE_RULE, {
		"log": "Mengajak Bima kembali tanpa memaksa",
		"rel": {"bima": 6},
		"reaction": [["bima", "Makasih ya, Raka. Nanti aku pikirkan dulu."]],
		"reaction_bad": [["bima", "Aku belum mau balik..."]]
	})
	var inv_q: int = int(inv.get("score", 0))
	if inv_q >= 60:
		stage.set_mood("bima", "normal")
		GameManager.add_note(2, "Mengajak Bima kembali ke grup tanpa memaksa.", "Misi utama")
	await offer_side_quest("sq_link")
	await offer_side_quest("sq_teman_asing")
	# Skor: mengenali 10, bukti 25, dukungan 20, menegur Dito 25, ajakan 20 (+5 bila memberi penjelasan sendiri).
	var dm_q: int = int(dm.get("score", 0))
	var score: int = int(round(float(rec.get("score", 0)) * 0.10)) + int(round(float(mg.get("score", 0)) * 0.25)) + int(round(float(dm_q) * 0.20)) + int(round(float(stop_q) * 0.25)) + int(round(float(inv_q) * 0.20))
	score = mini(100, score + explain_bonus)
	var message := "Bima merasa lebih tenang berkat kepedulianmu!"
	if dm_q >= 60 and stop_q >= 60 and inv_q >= 60:
		await say([["bima", "Raka, terima kasih sudah peduli padaku."]])
	else:
		await say([["naya", "Bima masih butuh dukungan. Kita bisa memperbaiki kata-kata kita lain kali."]])
		message = "Kamu sudah mengenali candaan yang menyakiti, tetapi cara membela Bima masih dapat diperbaiki."
	finish(score, [
		"Candaan yang membuat orang malu adalah candaan yang menyakiti.",
		"Permintaan maaf adalah awal penyelesaian, bukan berarti perasaan korban langsung pulih.",
		"Jadilah pembela dengan cara sopan, bukan ikut menertawakan atau membalas dengan hinaan.",
		"Beri teman waktu dan pilihan; mengajak kembali tidak sama dengan memaksa.",
	], message)
