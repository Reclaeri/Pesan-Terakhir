class_name Level06
extends LevelBase
## Level 6 - Pesan Terakhir (misi akhir)

const GALLERY := {"photos": [
	{"id": "ss", "title": "Screenshot yang beredar", "image": "res://assets/illustrations/ilustrasi_konflik_chat.png", "date": "Tanpa tanggal",
		"permission": false, "permission_text": "Izin pemilik percakapan: tidak ada.",
		"info": [
			{"label": "Isi", "text": "Percakapan pribadi Bima yang terpotong, bagian awalnya hilang."},
			{"label": "Waktu", "text": "Tidak ada jam dan tanggal pesan."},
			{"label": "Pengirim awal", "text": "Disebarkan oleh akun yang tidak dikenal."},
			{"label": "Data pribadi", "text": "Terlihat nomor HP dan alamat Bima."}]},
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

func _rule(groups: Array, example: String, forbidden: Array = ["bodoh", "goblok", "tolol", "bego", "dasar", "jahat", "benci"]) -> Dictionary:
	return {"min_len": 15, "groups": groups, "forbidden": forbidden, "example": example}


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
	await await_chat("grup", "Buka Chat dan baca percakapan yang sedang bermasalah.")
	await say([["raka", "Semua saling menyalahkan! Aku harus menyelidiki dulu dari mana screenshot ini berasal."]])
	await await_open("gallery", "Buka Gallery dan lihat detail screenshot yang beredar.")
	set_task("Ketuk screenshot dan baca informasinya.")
	while true:
		var pid: String = await phone.photo_opened
		if pid == "ss":
			break
	event_notify("Screenshot masih beredar", "Screenshot itu sudah tersimpan di banyak HP. Jejak digital tidak mudah hilang.", "gallery")
	GameManager.add_note(6, "Screenshot terpotong dan tidak punya tanggal atau jam.", "Gallery")
	GameManager.add_note(6, "Nomor HP dan alamat Bima ikut terlihat di screenshot.", "Gallery")
	await await_open("browser", "Buka Browser dan cari tahu cara memeriksa screenshot yang mencurigakan.")
	set_task("Ketik kata kunci pencarianmu sendiri, lalu baca satu tips.", "browser")
	while true:
		var sr: Array = await phone.browser_searched
		if bool(sr[1]):
			break
	await phone.browser_viewed
	await await_open("notes", "Buka Notes dan baca catatan penyelidikanmu sejauh ini.")
	await say([["raka", "Catatanku sudah banyak. Sekarang aku selidiki seperti detektif digital."]])
	await await_home("Kembali ke layar utama untuk memulai penyelidikan.")
	await await_open("docs", "Buka Dokumen dan lihat izin akses dokumen kelompok. Pastikan tidak ada akun asing yang bisa mengedit.")
	DigitalFootprintManager.record(6, "Dokumen", "Memeriksa izin akses dokumen kelompok.", 0)
	await say([["raka", "Dokumen kelompok hanya boleh diedit anggota kelas. Akses ini harus tetap aman."]])
	await await_home("Kembali ke layar utama.")
	await await_open("book", "Buka Buku dan baca lagi pelajaran dari level sebelumnya sebelum mengambil keputusan.")
	await say([["raka", "Pelajaran dari semua level akan membantuku memilih langkah yang tepat."]])
	await await_home("Kembali ke layar utama untuk memulai penyelidikan.")
	var cs: Dictionary = await run_minigame("res://scenes/minigames/crime_scene.tscn")
	GameManager.add_note(6, "Screenshot berasal dari Caca, diteruskan Dito, lalu menyebar ke grup lain.", "Digital Crime Scene")
	await perspective("Bima", "pesan pribadinya tersebar, dan ia takut teman-temannya kini menilainya.")
	# ---- Stop the Viral Spread
	await say([["raka", "Sekarang misi Stop the Viral Spread: hubungi yang masih menyimpan screenshot, laporkan, dan bantu Bima."]])
	await await_open("contacts", "Buka Contacts, pilih Caca, lalu ketuk Kirim Pesan.")
	await await_chat("dm_caca", "Ketuk \"Kirim Pesan\" pada profil Caca.", false)
	var rc: Dictionary = await type_loop("dm_caca", "Ketik pesan untuk Caca: minta ia menghapus screenshot dan berhenti menyebarkannya, jelaskan alasannya.", _rule([
		{"words": ["hapus", "dihapus", "menghapus"], "hint": "meminta screenshot dihapus"},
		{"words": ["berhenti", "jangan sebar", "jangan disebarkan", "jangan dibagikan", "jangan diteruskan", "jangan teruskan", "stop"], "hint": "meminta berhenti menyebarkan"},
		{"words": ["izin", "pribadi", "privasi", "bima", "sedih", "malu"], "hint": "alasan: pribadi atau Bima sedih"}
	], "Caca, tolong hapus screenshot chat Bima dan jangan disebarkan lagi. Itu percakapan pribadi dan Bima jadi sedih."), {
		"log": "Meminta Caca menghapus dan berhenti menyebarkan screenshot",
		"rel": {"caca": 5},
		"reaction": [["caca", "Maaf, aku nggak mikir sampai situ. Aku hapus sekarang."]],
		"reaction_bad": [["caca", "Hmm, memangnya kenapa?"]]
	})
	await await_open("contacts", "Buka Contacts, pilih Dito, lalu ketuk Kirim Pesan.")
	await await_chat("dm_dito", "Ketuk \"Kirim Pesan\" pada profil Dito.", false)
	var rd: Dictionary = await type_loop("dm_dito", "Ketik pesan untuk Dito: minta ia menghapus screenshot dan tidak meneruskannya lagi.", _rule([
		{"words": ["hapus", "dihapus", "menghapus"], "hint": "meminta screenshot dihapus"},
		{"words": ["berhenti", "jangan sebar", "jangan disebarkan", "jangan dibagikan", "jangan diteruskan", "jangan teruskan", "stop"], "hint": "meminta berhenti meneruskan"},
		{"words": ["izin", "pribadi", "privasi", "bima", "sedih", "malu", "menyakiti"], "hint": "alasan: pribadi atau menyakiti Bima"}
	], "Dito, tolong hapus screenshot itu dan jangan diteruskan lagi ya. Itu chat pribadi Bima, dan ia jadi malu."), {
		"log": "Meminta Dito menghapus dan berhenti meneruskan screenshot",
		"rel": {"dito": 5},
		"reaction": [["dito", "Oke, aku hapus. Maaf ya, tadi aku ikut-ikutan."]],
		"reaction_bad": [["dito", "Tapi kan lucu..."]]
	})
	await await_home("Kembali ke layar utama untuk melaporkan konten.")
	await await_open("report", "Buka REPORT dan laporkan konten screenshot yang melanggar privasi.")
	set_task("Tekan tombol laporan pertama di tab Bantuan (REPORT).", "report")
	while not phone.report_done.has("lapor_ss"):
		await phone.report_sent
	DigitalFootprintManager.record(6, "Melaporkan konten", "Melaporkan screenshot yang melanggar privasi.", 0)
	GameManager.award_points(3)
	if phone.report_done.has("lapor_akun"):
		GameManager.complete_side("sq_lapor_penyebar", 80, 6, "Melaporkan akun penyebar di grup lain.")
	await await_home("Kembali ke layar utama.")
	var sec: Dictionary = await ask_multi("Bantu Bima mengamankan akun", "Pilih SEMUA langkah yang tepat untuk melindungi akun dan data pribadi Bima.", "Langkah apa yang tepat untuk Bima?", [
		{"text": "Aktifkan akun privat", "good": true, "why": "Akun privat membatasi siapa yang bisa melihat profilnya.", "all_good": "Akun Bima menjadi lebih aman."},
		{"text": "Ganti kata sandi", "good": true, "why": "Kata sandi baru melindungi akun."},
		{"text": "Hapus nomor HP dari profil publik", "good": true, "why": "Nomor HP tidak boleh terlihat semua orang."},
		{"text": "Bagikan kata sandi ke teman dekat supaya dibantu", "good": false, "why": "Kata sandi tidak boleh dibagikan, bahkan ke teman dekat."},
		{"text": "Biarkan saja, nanti hilang sendiri", "good": false, "why": "Informasi yang tersebar tidak hilang sendiri. Perlu tindakan."},
	])
	var secured: bool = int(sec.get("mistakes", 0)) <= 1
	DigitalFootprintManager.record(6, "Keamanan akun", "Membantu Bima mengaktifkan akun privat dan mengganti kata sandi.", 0)
	await await_open("contacts", "Buka Contacts, pilih Bima, lalu ketuk Kirim Pesan.")
	await await_chat("dm_bima", "Ketuk \"Kirim Pesan\" pada profil Bima.", false)
	var rb: Dictionary = await type_loop("dm_bima", "Ketik pesan dukungan untuk Bima. Tegaskan itu bukan salahnya dan ceritakan yang sudah kamu lakukan.", _rule([
		{"words": ["bukan salahmu", "bukan salah kamu", "tidak salah", "nggak salah", "maaf"], "hint": "menegaskan itu bukan salah Bima"},
		{"words": ["sudah", "kami", "bantu", "hapus", "lapor", "laporkan", "amankan"], "hint": "menyebut tindakan yang sudah dilakukan"},
		{"words": ["di sini", "teman", "ada untuk", "temani", "dukung", "peduli", "di pihakmu"], "hint": "menunjukkan dukungan"}
	], "Bima, itu bukan salahmu. Aku sudah minta screenshotnya dihapus dan melapor. Aku di sini sebagai temanmu."), {
		"log": "Mengirim pesan dukungan kepada Bima",
		"flag": "supported_friend",
		"reaction": [["bima", "Terima kasih, Raka. Aku merasa lebih baik."]],
		"reaction_bad": [["bima", "Aku masih takut ke sekolah..."]]
	})
	var help: Dictionary = await ask_choice("Perlu bantuan orang dewasa?", "Screenshot masih ada di beberapa HP. Apa langkah terbaik berikutnya?", [
		{"text": "Ceritakan semuanya kepada Bu Rani dan serahkan bukti.", "good": true, "why": "Tepat! Masalah sebesar ini perlu orang dewasa tepercaya, dan bukti membantu Bu Rani."},
		{"text": "Balas penyebar dengan marah di grup.", "good": false, "why": "Membalas dengan marah membuat konflik makin besar."},
		{"text": "Tunggu saja sampai semua lupa.", "good": false, "why": "Jejak digital tidak hilang sendiri. Perlu tindakan."},
	], false)
	var asked: bool = bool(help["good"])
	var fl: Dictionary = {
		"asked_teacher_for_help": asked,
		"protected_privacy": secured,
		"supported_friend": int(rb.get("score", 0)) >= 60,
		"resolved_conflict": int(rc.get("score", 0)) >= 60 and int(rd.get("score", 0)) >= 60,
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
	var spread: int = int(round((float(rc.get("score", 0)) + float(rd.get("score", 0))) / 2.0))
	var score: int = int(round(float(cs.get("score", 0)) * 0.3 + float(spread) * 0.2 + float(sec.get("score", 0)) * 0.15 + float(rb.get("score", 0)) * 0.15)) + (15 if asked else 0) + (5 if phone.report_done.has("lapor_ss") else 0)
	score = mini(100, score)
	var lines := [
		"Periksa dulu: screenshot yang terpotong dan tanpa tanggal belum tentu benar.",
		"Lindungi data pribadi, hentikan penyebaran, lalu dukung teman yang terdampak.",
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
