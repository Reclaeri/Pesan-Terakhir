class_name level_01
extends LevelBase
## Level 1 - Berita yang Belum Tentu Benar (Detektif Fakta)

const BROWSER := {
	"typed": true,
	"task": "Ketik sendiri kata kunci untuk memeriksa kabar libur sekolah dari Caca.",
	"hint": "Tulis kata inti kabarnya, misalnya apa yang ingin kamu pastikan dan dari mana sumbernya.",
	"search_hint": "gunakan kata seperti libur, sekolah, atau pengumuman resmi.",
	"keywords": [["libur", "liburan"], ["sekolah", "sd", "pengumuman"], ["resmi", "benar", "hoax", "hoaks", "kepala"]],
	"need": 2,
	"allow_pick": true,
	"results": [
		{"id": "r1", "title": "Pengumuman: Kegiatan Belajar Tetap Berjalan Normal", "url": "sdceria.sch.id/pengumuman", "domain_ok": true, "source": "Situs Resmi SD Ceria (Kepala Sekolah)", "date": "Kemarin", "snippet": "Seluruh kegiatan belajar minggu ini berlangsung seperti biasa.", "body": "Diumumkan oleh Kepala Sekolah SD Ceria: seluruh kegiatan belajar mengajar minggu ini tetap berjalan normal. Tidak ada libur tambahan. Informasi perubahan jadwal hanya disampaikan melalui situs ini dan wali kelas."},
		{"id": "r2", "title": "SEKOLAH LIBUR 5 HARI!!! BACA SAMPAI HABIS", "url": "info-viral123.example", "domain_ok": false, "source": "Tidak diketahui (tanpa nama penulis)", "date": "Tidak tertulis", "snippet": "Katanya semua sekolah libur! Sebarkan ke 10 temanmu atau sial!", "body": "Sekolah akan libur 5 hari!! Sebarkan ke 10 teman kalian sekarang juga! (Tidak ada nama penulis, tidak ada tanggal, tidak ada sumber resmi.)"},
		{"id": "r3", "title": "Pengumuman Libur Akhir Tahun Ajaran", "url": "sdceria.sch.id/arsip/libur", "domain_ok": true, "source": "Arsip Situs SD Ceria", "date": "14 bulan yang lalu", "snippet": "Siswa libur selama 5 hari pada akhir tahun ajaran.", "body": "Pengumuman lama dari arsip: libur akhir tahun ajaran selama 5 hari. Berlaku untuk tahun ajaran sebelumnya."},
		{"id": "r4", "title": "Forum Orang Tua: katanya besok libur?", "url": "forum-ortu.example/t/881", "domain_ok": false, "source": "Komentar pengguna forum", "date": "Hari ini", "snippet": "Anak tetangga bilang besok katanya libur, ada yang tahu?", "body": "Seorang pengguna bertanya apakah besok libur karena mendengar dari anak tetangga. Belum ada jawaban dari pihak sekolah."},
	],
}


## Catatan investigasi untuk sumber yang salah dipilih.
const NOTE_WRONG := {
	"r2": "Pesan berantai: tanpa nama penulis dan tanggal.",
	"r3": "Pengumuman libur itu arsip lama, sudah 14 bulan lalu.",
	"r4": "Forum: hanya kata orang, belum dicek ke sekolah.",
}


func run() -> void:
	phone.reset_chat()
	phone.add_thread("grup", "KELAS 5 CERIA", "naya", true)
	phone.configure_browser(BROWSER)
	stage.show_char("raka", "left")
	stage.show_char("naya", "center")
	await say([
		["narator", "Pagi hari di ruang kelas. Semua teman sibuk dengan smartphone masing-masing."],
		["naya", "Raka, kamu sudah baca pesan Caca di grup?"],
	])
	await phone.post_seq("grup", [
		["naya", "Selamat pagi semuanya!"],
		["caca", "BERITA PENTING!! Sekolah LIBUR 5 hari mulai besok!!! Sebarkan ya!!"],
		["dito", "Yeay libur!! Aku sudah kasih tahu semua temanku wkwk"],
	], 0.8)
	await await_chat("grup", "Buka Chat dan baca pesan dari Caca.")
	await say([["raka", "Libur lima hari? Tidak ada guru yang bilang apa-apa. Sebelum percaya atau menyebarkan, aku harus memeriksanya."]])
	await await_open("browser", "Buka Browser dan ketik sendiri kata kunci untuk memeriksa kabar libur.")
	set_task("Ketik kata kunci pencarianmu sendiri di Browser, lalu tekan Cari.", "browser")
	while true:
		var sr: Array = await phone.browser_searched
		if bool(sr[1]):
			break
	set_side("Periksa pesan hadiah gratis dari orang asing.")
	set_task("Buka semua hasil pencarian: lihat sumber, tanggal, alamat situs, dan isinya.")
	while phone.browser_viewed_ids.size() < BROWSER["results"].size():
		await phone.browser_viewed
	await say([["raka", "Sumbernya berbeda-beda. Aku harus memilih yang paling dapat dipercaya."]])
	set_task("Buka sumber yang paling tepercaya, lalu tekan \"Tandai sebagai sumber paling tepercaya\".")
	var pick_wrong := 0
	while true:
		var picked: String = await phone.browser_picked
		if picked == "r1":
			log_choice("Memilih situs resmi sekolah sebagai sumber tepercaya", true)
			GameManager.add_note(1, "Situs resmi SD Ceria: tidak ada libur tambahan.", "Browser")
			GameManager.set_flag("checked_fake_news", true)
			AudioManager.play_sfx("correct")
			break
		pick_wrong += 1
		log_choice("Memilih sumber yang kurang tepercaya", false)
		GameManager.add_note(1, String(NOTE_WRONG.get(picked, "Sumber ini belum tepercaya.")), "Browser")
		AudioManager.play_sfx("wrong")
		var why := "Sumber ini kurang tepercaya. Cari yang punya nama penulis resmi dan tanggal terbaru."
		if picked == "r2":
			why = "Pesan berantai tanpa nama penulis dan tanggal tidak bisa dipercaya."
		elif picked == "r3":
			why = "Lihat tanggalnya: ini kabar lama, sudah kedaluwarsa."
		elif picked == "r4":
			why = "Ini hanya kata orang di forum. Belum dicek ke sekolah."
		phone.notify("Belum tepat", why, "browser")
		await say([["naya", why + " Coba sumber lain, Raka!"]])
	await say([["raka", "Situs resmi sekolah bilang tidak ada libur. Kabar Caca belum benar. Tapi aku mau memastikan aku tidak salah menilai informasi lain."]])
	await await_home("Kembali ke layar utama untuk melanjutkan.")
	var clue: Dictionary = await run_minigame("res://scenes/minigames/spot_clue.tscn", {"data": "res://data/minigames/spot_clue_l1.json"})
	GameManager.add_note(1, "Kejanggalan di pesan Caca: huruf kapital, ajakan menyebarkan, dan tanpa sumber resmi.", "Chat")
	await say([["raka", "Ada beberapa kejanggalan di pesan Caca. Sekarang aku cek fakta-faktanya."]])
	set_task("")
	var mg: Dictionary = await run_minigame("res://scenes/minigames/fact_checking.tscn")
	set_task("")
	await await_chat("grup", "Buka Chat dan kirim klarifikasi yang tepat ke grup.")
	var rr: Dictionary = await type_loop("grup", "Ketik klarifikasimu untuk grup: jelaskan kabar itu belum benar dan ajak teman memeriksa sumber resmi.", {
		"min_len": 15,
		"groups": [
			{"words": ["belum benar", "tidak benar", "bukan benar", "hoax", "hoaks", "tidak ada libur", "belum tentu benar", "salah"], "hint": "bahwa kabar itu belum benar"},
			{"words": ["cek", "periksa", "memeriksa", "situs resmi", "sumber resmi", "pengumuman resmi", "pengumuman sekolah"], "hint": "ajakan memeriksa sumber resmi"},
			{"words": ["jangan", "stop", "tahan", "belum", "sebar", "disebar", "menyebarkan"], "hint": "ajakan agar tidak disebarkan dulu"}
		],
		"forbidden": ["bodoh", "goblok", "tolol", "bego", "dasar", "tukang bohong"],
		"example": "Teman-teman, aku cek situs resmi sekolah: kabar libur itu belum benar. Jangan disebarkan dulu ya."
	}, {
		"log": "Mengirim klarifikasi berdasarkan sumber resmi",
		"flag": "", "rel": {"caca": 8, "naya": 4, "dito": 3},
		"reaction": [["caca", "Oh, maaf ya, aku belum cek. Makasih sudah mengingatkan, Raka!"], ["dito", "Untung belum aku sebar ke grup lain."], ["naya", "Keren, Raka. Memeriksa dulu itu penting."]],
		"reaction_bad": [["caca", "Hmm, jadi libur atau tidak?"]]
	})
	await offer_side_quest("sq_hadiah")
	await offer_side_quest("sq_balas_caca")
	await offer_side_quest("sq_tanda_bahaya")
	var reply_q: int = int(round(float(rr.get("score", 0)) * 0.25))
	var score: int = int(round(float(mg.get("score", 0)) * 0.5)) + int(round(float(clue.get("score", 0)) * 0.15)) + (15 if pick_wrong == 0 else 8) + reply_q
	var message := "Kamu berhasil membuktikan bahwa kabar libur belum benar!"
	if reply_q >= 20:
		await say([["naya", "Hebat, Raka! Kamu detektif fakta sejati."]])
	else:
		await say([["naya", "Kita sudah tahu sumber yang benar. Lain kali, sampaikan klarifikasi dengan lebih jelas ya."]])
		message = "Kamu sudah memeriksa kabar, tetapi cara menyampaikan klarifikasimu masih bisa diperbaiki."
	finish(score, [
		"Periksa sumber, tanggal, dan penulis sebelum percaya.",
		"Pesan berantai tanpa nama pengirim belum tentu benar.",
		"Jangan bagikan kabar yang belum kamu pastikan.",
	], message)
