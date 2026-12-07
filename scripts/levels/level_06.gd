class_name Level06
extends LevelBase
## Level 6 - Pesan yang Menyebar (misi akhir, Digital Crime Investigation)
## Alur sesuai konsep: Gallery (periksa screenshot) -> Browser (pilih info relevan) -> Notes -> Evidence Board + Timeline (drag) ->
## hubungkan jalur penyebaran -> hubungi Caca dan Dito -> Pusat Laporan bertahap -> keamanan akun (toggle) ->
## dukungan untuk Bima -> keputusan akhir (minta bantuan Bu Rani).

## Bagian screenshot yang bisa diketuk (rect dinormalisasi). "sensitive" = petunjuk yang harus ditemukan.
const SHOT_REGIONS := [
	{"id": "pengirim", "label": "Pengirim awal", "kind": "tag", "text": "Diteruskan dari: (tidak diketahui)", "rect": [0.02, 0.03, 0.96, 0.11], "sensitive": true,
		"explain": "Pengirim pertama tidak diketahui. Tanpa tahu siapa yang pertama menyebarkan, kebenarannya sulit diperiksa."},
	{"id": "terpotong", "label": "Percakapan terpotong", "kind": "bubble", "text": "...aku capek banget sama Naya, dia kok begitu sih...", "fill": "#FFFFFF", "font": 21, "rect": [0.03, 0.17, 0.82, 0.19], "sensitive": true,
		"explain": "Awal dan akhir percakapan hilang. Potongan bisa membuat artinya terbaca salah."},
	{"id": "balasan", "label": "Balasan", "kind": "bubble", "text": "Iya, nanti kita bicarakan ya", "fill": "#DDE8FF", "font": 21, "rect": [0.17, 0.39, 0.80, 0.13], "sensitive": false,
		"not_needed": "Ini hanya balasan biasa dalam percakapan. Cari bagian yang membuat screenshot ini mencurigakan."},
	{"id": "waktu", "label": "Waktu", "kind": "tag", "text": "--:--   (tanpa tanggal)", "rect": [0.03, 0.56, 0.45, 0.10], "sensitive": true,
		"explain": "Tidak ada tanggal dan jam. Screenshot bisa saja lama atau sudah diedit."},
	{"id": "data", "label": "Data pribadi", "kind": "bubble", "text": "HP: 0812-3456-7890  |  Alamat: Jl. Melati No. 12", "fill": "#FFF3C4", "font": 20, "rect": [0.03, 0.72, 0.94, 0.20], "sensitive": true,
		"explain": "Nomor HP dan alamat Bima ikut terlihat. Data pribadi tidak boleh tersebar."},
]

const GALLERY := {"photos": [
	{"id": "ss", "title": "Screenshot yang beredar", "image": "res://assets/illustrations/ilustrasi_konflik_chat.png", "canvas_bg": "#EEF1FF",
		"date": "Tanpa tanggal", "regions": SHOT_REGIONS},
]}

const BROWSER := {
	"typed": true,
	"task": "Ketik sendiri kata kunci untuk mencari cara memeriksa tangkapan layar yang mencurigakan.",
	"hint": "Pikirkan kata inti: apa yang ingin kamu periksa dan apa yang ingin kamu ketahui.",
	"search_hint": "gunakan kata screenshot atau tangkapan layar dan cara memeriksa.",
	"keywords": [["screenshot", "tangkapan", "layar", "percakapan"], ["periksa", "memeriksa", "cek", "cara", "palsu", "privasi"]],
	"need": 2,
	"allow_pick": false,
	"results": [
		{"id": "b1", "title": "Tips: Ciri Screenshot yang Mencurigakan", "url": "literasi-digital.example/tips", "domain_ok": true, "source": "Pusat Literasi Digital Anak", "date": "Bulan ini", "snippet": "Terpotong, tanpa tanggal, dan pengirim tidak jelas.", "body": "Screenshot mudah dipotong atau diedit. Curigai jika percakapan terpotong, tidak ada tanggal dan jam, atau pengirim pertamanya tidak jelas. Jangan teruskan sebelum dicek."},
		{"id": "b2", "title": "Apa yang Harus Dilakukan Jika Privasi Temanmu Bocor?", "url": "literasi-digital.example/privasi", "domain_ok": true, "source": "Pusat Literasi Digital Anak", "date": "Bulan ini", "snippet": "Hentikan penyebaran dan ceritakan pada orang dewasa tepercaya.", "body": "Jangan menyebarkan lagi. Minta orang lain menghapusnya. Dukung temanmu dan ceritakan pada orang dewasa yang kamu percaya, seperti guru atau orang tua."},
	],
}

## Informasi untuk dipilih setelah membaca tips di Browser: pilih yang relevan dengan kasus.
const BROWSER_INFO := [
	{"text": "Screenshot bisa dipotong atau diedit", "good": true, "why": "Potongan bisa mengubah arti percakapan."},
	{"text": "Screenshot tanpa tanggal dan jam perlu diperiksa", "good": true, "why": "Tanpa waktu, kita tidak tahu kapan percakapan itu terjadi."},
	{"text": "Pengirim pertama perlu diketahui", "good": true, "why": "Mengetahui pengirim pertama membantu menemukan asal penyebaran."},
	{"text": "Screenshot pribadi tidak boleh langsung diteruskan", "good": true, "why": "Percakapan pribadi harus dihormati."},
	{"text": "Screenshot pasti benar kalau banyak yang membagikan", "good": false, "why": "Banyaknya yang membagikan tidak membuktikan kebenaran."},
	{"text": "Boleh diteruskan ke grup lain asal isinya menarik", "good": false, "why": "Menarik atau tidak, percakapan pribadi tidak boleh disebarkan."},
]

const REPORT_CFG := {"action_id": "lapor_ss", "steps": [
	{"title": "Pilih konten yang dilanggar", "prompt": "Konten mana yang melanggar privasi?", "options": [
		{"text": "Screenshot percakapan pribadi Bima", "good": true, "why": "Tepat! Percakapan pribadi ini disebarkan tanpa izin."},
		{"text": "Foto taman sekolah", "good": false, "why": "Foto taman tidak melanggar privasi siapa pun."},
		{"text": "Pengumuman PR dari Naya", "good": false, "why": "Pengumuman PR adalah informasi biasa, bukan pelanggaran."}]},
	{"title": "Pilih alasan laporan", "prompt": "Kenapa konten ini perlu dilaporkan?", "options": [
		{"text": "Menyebarkan percakapan pribadi dan data pribadi tanpa izin", "good": true, "why": "Alasan yang tepat dan jelas."},
		{"text": "Aku hanya tidak suka isinya", "good": false, "why": "Alasan harus tentang pelanggarannya, bukan selera. Pilih yang menjelaskan masalahnya."},
		{"text": "Gambarnya jelek", "good": false, "why": "Itu bukan alasan untuk melapor."}]},
	{"title": "Pilih bukti pendukung", "prompt": "Pilih semua bukti yang membantu laporanmu, lalu tekan Lanjut.", "multi": true, "options": [
		{"text": "Screenshot yang beredar", "good": true, "why": "Screenshot yang beredar adalah bukti utama."},
		{"text": "Waktu Caca menyimpan screenshot (14.20)", "good": true, "why": "Waktu simpan menunjukkan asal penyebaran."},
		{"text": "Pesan Dito meneruskan ke grup (14.40)", "good": true, "why": "Pesan ini menunjukkan penyebaran ke grup."},
		{"text": "Foto taman sekolah", "good": false, "why": "Foto taman tidak berhubungan dengan kasus ini."}]},
]}


## Aturan pesan ke penyebar (Caca/Dito): minta hapus, berhenti menyebarkan, dan alasan.
func _spread_rule(example: String) -> Dictionary:
	return {"min_len": 20, "strict": true, "groups": [
		{"words": ["hapus", "dihapus", "menghapus"], "hint": "meminta screenshot dihapus"},
		{"words": ["berhenti", "jangan sebar", "jangan disebarkan", "jangan dibagikan", "jangan diteruskan", "jangan teruskan", "stop"], "hint": "meminta berhenti menyebarkan"},
		{"words": ["izin", "pribadi", "privasi", "bima", "sedih", "malu", "menyakiti"], "hint": "alasan: pribadi atau menyakiti Bima"}
	], "forbidden": ["bodoh", "goblok", "tolol", "bego", "dasar", "jahat", "benci"], "example": example}


func _spread_compose() -> Dictionary:
	return {"step": 0, "picked": [], "mistakes": 0, "parts": [
		{"label": "Minta screenshot dihapus", "options": [
			{"text": "Tolong hapus screenshot itu ya.", "good": true},
			{"text": "Mohon screenshot chat Bima dihapus dari HP kamu.", "good": true},
			{"text": "Simpan saja dulu, siapa tahu berguna.", "good": false, "why": "Menyimpan membuat screenshot tetap bisa tersebar. Minta dihapus."},
		]},
		{"label": "Minta berhenti menyebarkan", "options": [
			{"text": "Jangan disebarkan atau diteruskan lagi ke siapa pun.", "good": true},
			{"text": "Tolong berhenti menyebarkannya ke grup lain.", "good": true},
			{"text": "Teruskan saja ke grup lain biar semua tahu.", "good": false, "why": "Meneruskan membuat masalah makin besar."},
		]},
		{"label": "Jelaskan alasannya", "options": [
			{"text": "Itu percakapan pribadi Bima dan ia jadi sedih.", "good": true},
			{"text": "Itu data pribadi dan tanpa izin, jadi bisa menyakiti Bima.", "good": true},
			{"text": "Soalnya isinya memalukan banget, wkwk.", "good": false, "why": "Menertawakan isinya hanya menambah luka Bima. Jelaskan dampaknya."},
		]},
	]}


func _support_rule() -> Dictionary:
	return {"min_len": 20, "strict": true, "groups": [
		{"words": ["bukan salahmu", "bukan salah kamu", "tidak salah", "maaf"], "hint": "menegaskan itu bukan salah Bima"},
		{"words": ["sudah", "kami", "bantu", "hapus", "lapor", "laporkan", "amankan"], "hint": "menyebut tindakan yang sudah dilakukan"},
		{"words": ["di sini", "teman", "ada untuk", "temani", "dukung", "peduli", "di pihakmu"], "hint": "menunjukkan dukungan"}
	], "forbidden": ["bodoh", "goblok", "tolol", "bego", "dasar", "jahat", "benci", "salah sendiri"],
	"example": "Bima, itu bukan salahmu. Aku sudah minta screenshotnya dihapus dan melapor. Aku di sini sebagai temanmu."}


func _support_compose() -> Dictionary:
	return {"step": 0, "picked": [], "mistakes": 0, "parts": [
		{"label": "Tegaskan itu bukan salah Bima", "options": [
			{"text": "Bima, itu bukan salahmu sama sekali.", "good": true},
			{"text": "Bima, kamu tidak salah, jangan menyalahkan dirimu.", "good": true},
			{"text": "Makanya lain kali jangan curhat sembarangan.", "good": false, "why": "Menyalahkan Bima membuatnya makin sedih. Tegaskan bahwa ini bukan salahnya."},
		]},
		{"label": "Ceritakan yang sudah kamu lakukan", "options": [
			{"text": "Aku sudah minta Caca dan Dito menghapus screenshotnya.", "good": true},
			{"text": "Aku sudah melaporkan screenshot itu dan membantu mengamankan akunmu.", "good": true},
			{"text": "Biarkan saja, nanti juga hilang sendiri.", "good": false, "why": "Informasi yang tersebar tidak hilang sendiri. Ceritakan tindakan nyata yang kamu lakukan."},
		]},
		{"label": "Tunjukkan kamu siap membantu", "options": [
			{"text": "Aku di sini sebagai temanmu kalau kamu mau cerita.", "good": true},
			{"text": "Aku temani kamu bicara dengan Bu Rani kalau kamu mau.", "good": true},
			{"text": "Jangan dipikirkan, anggap saja tidak ada apa-apa.", "good": false, "why": "Menyuruh tidak memikirkan meremehkan perasaannya. Tawarkan dukungan."},
		]},
	]}

func run() -> void:
	phone.reset_chat()
	phone.add_thread("grup", "KELAS 5 CERIA", "naya", true)
	phone.configure_gallery(GALLERY)
	phone.configure_browser(BROWSER)
	phone.set_report_actions([
		{"id": "lapor_ss", "label": "Laporkan konten screenshot yang melanggar privasi"},
		{"id": "lapor_akun", "label": "Laporkan akun yang menyebarkan di grup lain"},
	])
	stage.show_char("raka", "left")
	stage.show_char("naya", "center")
	stage.show_char("bima", "right")
	set_side("Laporkan akun penyebar di grup lain.")
	await say([["narator", "Pagi yang tegang. Tangkapan layar percakapan pribadi Bima tersebar di grup KELAS 5 CERIA."]])
	await phone.post_seq("grup", [
		["dito", "Nih screenshot chat Bima! Dapat dari Caca wkwk"],
		["naya", "Jadi Bima bilang aku sombong?? Aku sedih..."],
		["bima", "Itu bukan seperti yang kalian kira... itu chat pribadi. Tolong hapus."],
		["caca", "Aku teruskan ke grup lain ah, biar semua tahu!"],
	], 0.8)
	stage.set_mood("bima", "sedih")
	stage.set_mood("naya", "sedih")
	await await_chat("grup", "Buka Chat dan baca percakapan yang sedang bermasalah.")
	await say([["raka", "Semua saling menyalahkan! Aku harus menyelidiki dulu dari mana screenshot ini berasal."]])
	# ---- A. Screenshot Inspection: ketuk bagian screenshot, tiap petunjuk masuk daftar bukti
	await await_open("gallery", "Buka Gallery. Screenshot yang beredar akan terbuka untuk diperiksa.")
	phone.start_evidence(4)
	set_task("Ketuk bagian screenshot yang mencurigakan. Temukan 4 petunjuk.", "gallery")
	var ins: Dictionary = await phone.request_activity("inspect", "gallery", "", {
		"photo": "ss", "inspect_only": true, "hint": "Ketuk bagian screenshot yang mencurigakan. Ada 4 petunjuk, dan tidak semua bagian mencurigakan.",
		"done_text": "Semua petunjuk screenshot sudah ketemu!"
	}, PrivacyLogic.make_state())
	set_task("")
	phone.clear_evidence()
	event_notify("Screenshot masih beredar", "Screenshot itu sudah tersimpan di banyak HP. Jejak digital tidak mudah hilang.", "gallery")
	GameManager.add_note(6, "Screenshot terpotong dan tidak punya tanggal atau jam.", "Gallery")
	GameManager.add_note(6, "Nomor HP dan alamat Bima ikut terlihat di screenshot.", "Gallery")
	# ---- B. Browser: cari cara memeriksa, lalu pilih informasi yang relevan
	await await_open("browser", "Buka Browser dan cari tahu cara memeriksa screenshot yang mencurigakan.")
	set_task("Ketik kata kunci pencarianmu sendiri, lalu baca satu tips.", "browser")
	while true:
		var sr: Array = await phone.browser_searched
		if bool(sr[1]):
			break
	await phone.browser_viewed
	set_task("")
	var bsel: Dictionary = await ask_multi("Informasi yang relevan", "Dari tips yang kamu baca, pilih informasi yang berguna untuk kasus ini.", "Pilih SEMUA informasi yang relevan:", BROWSER_INFO.duplicate(true))
	# ---- Catatan penyelidikan
	await await_open("notes", "Buka Notes dan baca catatan penyelidikanmu sejauh ini.")
	await say([["raka", "Catatanku sudah banyak. Sekarang aku susun buktinya seperti detektif digital."]])
	# ---- C-D. Evidence Board (pilih 4 dari 6 kartu), Timeline (seret kartu), analisis
	var cs: Dictionary = await run_minigame("res://scenes/minigames/crime_scene.tscn")
	GameManager.add_note(6, "Screenshot berasal dari Caca, diteruskan Dito, lalu menyebar ke grup lain.", "Digital Crime Scene")
	# ---- E. Connect the Evidence: hubungkan jalur penyebaran
	var link: Dictionary = await run_minigame("res://scenes/minigames/link_evidence.tscn", {"data": "res://data/minigames/link_evidence_l6.json"})
	await perspective("Bima", "pesan pribadinya tersebar, dan ia takut teman-temannya kini menilainya.")
	# ---- F. Stop the Viral Spread: hubungi Caca dan Dito (pesan disusun, boleh diedit)
	await say([["raka", "Sekarang hentikan penyebarannya. Aku hubungi Caca dan Dito satu per satu."]])
	await await_open("contacts", "Buka Contacts, pilih Caca, lalu ketuk Kirim Pesan.")
	await await_chat("dm_caca", "Ketuk \"Kirim Pesan\" pada profil Caca.", false)
	var rc: Dictionary = await type_loop("dm_caca", "Susun pesan untuk Caca: minta ia menghapus screenshot dan berhenti menyebarkannya, lalu jelaskan alasannya.", _spread_rule("Caca, tolong hapus screenshot chat Bima dan jangan disebarkan lagi. Itu percakapan pribadi dan Bima jadi sedih."), {
		"log": "Meminta Caca menghapus dan berhenti menyebarkan screenshot",
		"rel": {"caca": 5},
		"reaction": [["caca", "Maaf, aku nggak mikir sampai situ. Aku hapus sekarang."]],
		"reaction_bad": [["caca", "Hmm, memangnya kenapa?"]]
	}, {"compose": _spread_compose()})
	await await_open("contacts", "Buka Contacts, pilih Dito, lalu ketuk Kirim Pesan.")
	await await_chat("dm_dito", "Ketuk \"Kirim Pesan\" pada profil Dito.", false)
	var rd: Dictionary = await type_loop("dm_dito", "Susun pesan untuk Dito: minta ia menghapus screenshot dan tidak meneruskannya lagi.", _spread_rule("Dito, tolong hapus screenshot itu dan jangan diteruskan lagi ya. Itu chat pribadi Bima, dan ia jadi malu."), {
		"log": "Meminta Dito menghapus dan berhenti meneruskan screenshot",
		"rel": {"dito": 5},
		"reaction": [["dito", "Oke, aku hapus. Maaf ya, tadi aku ikut-ikutan."]],
		"reaction_bad": [["dito", "Tapi kan lucu..."]]
	}, {"compose": _spread_compose()})
	var caca_ok: bool = int(rc.get("score", 0)) >= 60
	var dito_ok: bool = int(rd.get("score", 0)) >= 60
	phone.notify("Status tindakan", "Caca: %s. Dito: %s." % ["screenshot dihapus" if caca_ok else "belum menghapus", "screenshot dihapus" if dito_ok else "belum menghapus"], "chat")
	await say([["narator", "Status tindakan: Caca %s. Dito %s." % ["sudah menghapus screenshot" if caca_ok else "belum menghapus screenshot", "sudah menghapus screenshot" if dito_ok else "belum menghapus screenshot"]]])
	stage.set_mood("naya", "normal")
	# ---- G. Report Center: laporan bertahap
	await await_open("report", "Buka REPORT dan laporkan konten screenshot yang melanggar privasi.")
	set_task("Buat laporan lewat 4 langkah di Pusat Laporan.", "report")
	var rep: Dictionary = await phone.request_activity("report", "report", "", REPORT_CFG, ReportApp.make_report_state())
	set_task("")
	DigitalFootprintManager.record(6, "Melaporkan konten", "Melaporkan screenshot yang melanggar privasi.", 0)
	GameManager.award_points(3)
	if phone.report_done.has("lapor_akun"):
		GameManager.complete_side("sq_lapor_penyebar", 80, 6, "Melaporkan akun penyebar di grup lain.")
	# ---- H. Account Security: sakelar keamanan dengan indikator sebelum/sesudah
	await say([["raka", "Akun Bima juga harus diamankan."]])
	await await_open("settings", "Buka Settings dan bantu Bima mengamankan akunnya dengan sakelar yang tepat.")
	set_task("Nyalakan langkah keamanan yang tepat. Jangan nyalakan yang berbahaya.", "settings")
	var sec: Dictionary = await phone.request_activity("security", "settings", "", {}, SettingsApp.make_security_state())
	set_task("")
	var secured: bool = int(sec.get("mistakes", 0)) <= 1
	DigitalFootprintManager.record(6, "Keamanan akun", "Membantu Bima mengaktifkan akun privat dan mengganti kata sandi.", 0)
	# ---- I. Support Bima: pesan disusun, boleh diedit
	await await_open("contacts", "Buka Contacts, pilih Bima, lalu ketuk Kirim Pesan.")
	await await_chat("dm_bima", "Ketuk \"Kirim Pesan\" pada profil Bima.", false)
	var rb: Dictionary = await type_loop("dm_bima", "Susun pesan dukungan untuk Bima: tegaskan itu bukan salahnya dan ceritakan yang sudah kamu lakukan.", _support_rule(), {
		"log": "Mengirim pesan dukungan kepada Bima",
		"flag": "supported_friend",
		"reaction": [["bima", "Terima kasih, Raka. Aku merasa lebih baik."]],
		"reaction_bad": [["bima", "Aku masih takut ke sekolah..."]]
	}, {"compose": _support_compose()})
	# ---- J. Decision Finale
	var help: Dictionary = await ask_choice("Perlu bantuan orang dewasa?", "Screenshot masih ada di beberapa HP. Apa langkah terbaik berikutnya?", [
		{"text": "Ceritakan semuanya kepada Bu Rani dan serahkan bukti.", "good": true, "why": "Tepat! Masalah sebesar ini perlu orang dewasa tepercaya, dan bukti membantu Bu Rani."},
		{"text": "Balas penyebar dengan marah di grup.", "good": false, "why": "Membalas dengan marah membuat konflik makin besar."},
		{"text": "Diam dan tunggu saja sampai semua lupa.", "good": false, "why": "Jejak digital tidak hilang sendiri. Perlu tindakan."},
	], false)
	var asked: bool = bool(help["good"])
	var fl: Dictionary = {
		"asked_teacher_for_help": asked,
		"protected_privacy": secured,
		"supported_friend": int(rb.get("score", 0)) >= 60,
		"resolved_conflict": caca_ok and dito_ok,
	}
	for k in fl:
		if bool(fl[k]):
			GameManager.set_flag(String(k), true)
	_apply_final_relationships(fl)
	log_choice("Menghentikan penyebaran screenshot", bool(fl["resolved_conflict"]))
	log_choice("Mengamankan akun Bima", secured)
	log_choice("Keputusan meminta bantuan Bu Rani", asked)
	set_task("")
	set_side("")
	if asked:
		stage.clear()
		stage.show_char("bu_rani", "left")
		stage.show_char("raka", "center")
		await say([
			["bu_rani", "Terima kasih sudah bercerita dengan jujur, Raka. Ibu akan membantu menghentikan penyebaran screenshot itu."],
			["bu_rani", "Kalian semua, ayo kita bicara baik-baik. Menyebarkan percakapan pribadi itu tidak benar."],
		])
		await phone.post_seq("grup", [["caca", "Maaf, Bima. Aku sudah hapus screenshotnya."], ["dito", "Aku juga minta maaf."], ["bima", "Terima kasih, teman-teman."]])
	else:
		await phone.post_seq("grup", [["dito", "Hmm... tapi screenshotnya masih ada di banyak HP."], ["naya", "Mungkin kita perlu bantuan orang dewasa."]])
		await say([["narator", "Masalah sebesar ini sebaiknya dibantu orang dewasa tepercaya seperti Bu Rani."]])
	await offer_side_quest("sq_jangan_kirim")
	# Skor: periksa screenshot 8, info relevan 4, Evidence Board/Timeline 20, jalur 5, hentikan penyebaran 15,
	# laporan 8, keamanan akun 10, dukungan 10, minta bantuan 20.
	var spread: int = int(round((float(rc.get("score", 0)) + float(rd.get("score", 0))) / 2.0))
	var score: int = int(round(float(ins.get("score", 0)) * 0.08)) + int(round(float(bsel.get("score", 0)) * 0.04)) + int(round(float(cs.get("score", 0)) * 0.20)) + int(round(float(link.get("score", 0)) * 0.05)) + int(round(float(spread) * 0.15)) + int(round(float(rep.get("score", 0)) * 0.08)) + int(round(float(sec.get("score", 0)) * 0.10)) + int(round(float(rb.get("score", 0)) * 0.10)) + (20 if asked else 0)
	score = mini(100, score)
	var lines := [
		"Periksa dulu: screenshot yang terpotong dan tanpa tanggal belum tentu benar.",
		"Telusuri jalur penyebaran: siapa menyimpan, siapa meneruskan, dan ke mana.",
		"Lindungi data pribadi, hentikan penyebaran, laporkan lewat langkah yang jelas, lalu dukung teman yang terdampak.",
	]
	var message := "Kamu menyelesaikan misi terakhir dengan menggabungkan semua pelajaran!"
	if asked:
		lines.append("Minta bantuan orang dewasa tepercaya saat masalah sudah terlalu besar.")
	else:
		lines.append("Masalah besar perlu bantuan orang dewasa tepercaya; langkah ini masih perlu kamu lakukan.")
		message = "Kamu sudah melakukan beberapa langkah baik, tetapi masalah ini belum sepenuhnya aman tanpa bantuan Bu Rani."
	if not secured or not bool(fl["supported_friend"]):
		message = "Misi selesai, tetapi beberapa langkah melindungi dan mendukung teman masih perlu diperbaiki."
	finish(score, lines, message)


## Hubungan berubah sesuai tindakan nyata di misi akhir.
func _apply_final_relationships(fl: Dictionary) -> void:
	if bool(fl.get("supported_friend", false)):
		RelationshipManager.change("bima", 10)
	else:
		RelationshipManager.change("bima", -5)
	if bool(fl.get("protected_privacy", false)):
		RelationshipManager.apply({"bima": 4, "naya": 2})
	if bool(fl.get("resolved_conflict", false)):
		RelationshipManager.apply({"naya": 4, "caca": 3, "dito": 3})
	if bool(fl.get("asked_teacher_for_help", false)):
		RelationshipManager.apply({"caca": 4, "dito": 3, "naya": 2, "bu_rani": 6})
	else:
		RelationshipManager.apply({"caca": -2, "dito": -2, "bu_rani": -2})
