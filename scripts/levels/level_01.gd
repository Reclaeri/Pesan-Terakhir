class_name level_01
extends LevelBase
## Level 1 - Berita yang Belum Tentu Benar (Detektif Fakta)
## Satu rangkaian investigasi: Chat (baca kabar) -> Browser (cari, periksa, bandingkan sumber) ->
## Chat (ketuk kejanggalan pesan) -> Papan Bukti -> Chat (klarifikasi). Penghitung "Bukti n/7" ada di layar HP.

const TOTAL_EVIDENCE := 7

const BROWSER := {
	"typed": true,
	"task": "Ketik sendiri kata kunci untuk memeriksa kabar libur sekolah dari Caca.",
	"hint": "Tulis kata inti kabarnya, misalnya apa yang ingin kamu pastikan dan dari mana sumbernya.",
	"search_hint": "gunakan kata seperti libur, sekolah, atau pengumuman resmi.",
	"keywords": [["libur", "liburan"], ["sekolah", "sd", "smp", "pengumuman"], ["resmi", "benar", "hoax", "hoaks", "kepala"]],
	"need": 2,
	"allow_pick": true,
	"compare_need": 2,
	"results": [
		{"id": "r1", "short": "Situs resmi sekolah", "title": "Pengumuman: Kegiatan Belajar Tetap Berjalan Normal", "url": "sdceria.sch.id/pengumuman", "domain_ok": true,
			"source": "Situs Resmi SD Ceria", "author": "Kepala Sekolah SD Ceria", "date": "Kemarin",
			"snippet": "Seluruh kegiatan belajar minggu ini berlangsung seperti biasa.",
			"body": "Diumumkan oleh Kepala Sekolah SD Ceria: seluruh kegiatan belajar mengajar minggu ini tetap berjalan normal. Tidak ada libur tambahan. Informasi perubahan jadwal hanya disampaikan melalui situs ini dan wali kelas.",
			"content_note": "Menyebut jadwal belajar tetap dan jalur informasi resmi.",
			"evidence": "Situs resmi SD Ceria: sekolah tetap masuk",
			"checks": {"source": true, "author": true, "date": true, "url": true, "content": true},
			"why": {"source": "Situs milik sekolah sendiri.", "author": "Nama pejabat sekolah tertulis jelas.", "date": "Terbit kemarin, masih baru.", "url": "Alamat sdceria.sch.id milik sekolah.", "content": "Isinya jelas dan menyebut jalur resmi."}},
		{"id": "r2", "short": "Pesan viral", "title": "SEKOLAH LIBUR 5 HARI!!! BACA SAMPAI HABIS", "url": "info-viral123.example", "domain_ok": false,
			"source": "Tidak diketahui", "author": "Tidak tertulis", "date": "Tidak tertulis",
			"snippet": "Katanya semua sekolah libur! Sebarkan ke 10 temanmu atau sial!",
			"body": "Sekolah akan libur 5 hari!! Sebarkan ke 10 teman kalian sekarang juga! (Tidak ada nama penulis, tidak ada tanggal, tidak ada sumber resmi.)",
			"content_note": "Menyuruh menyebarkan ke 10 teman, tanpa bukti.",
			"evidence": "Pesan viral: tanpa penulis, tanggal, dan sumber",
			"checks": {"source": false, "author": false, "date": false, "url": false, "content": false},
			"why": {"source": "Tidak ada nama sumber.", "author": "Tidak ada nama penulis.", "date": "Tidak ada tanggal terbit.", "url": "Alamat info-viral123.example tidak dikenal.", "content": "Menakut-nakuti dan menyuruh menyebarkan."}},
		{"id": "r3", "short": "Arsip sekolah lama", "title": "Pengumuman Libur Akhir Tahun Ajaran", "url": "sdceria.sch.id/arsip/libur", "domain_ok": true,
			"source": "Arsip Situs SD Ceria", "author": "Tim situs SD Ceria", "date": "14 bulan yang lalu",
			"snippet": "Siswa libur selama 5 hari pada akhir tahun ajaran.",
			"body": "Pengumuman lama dari arsip: libur akhir tahun ajaran selama 5 hari. Berlaku untuk tahun ajaran sebelumnya.",
			"content_note": "Libur akhir tahun ajaran sebelumnya.",
			"evidence": "Arsip sekolah: kabar libur 14 bulan lalu (kedaluwarsa)",
			"checks": {"source": true, "author": true, "date": false, "url": true, "content": false},
			"why": {"source": "Arsip dari situs resmi sekolah.", "author": "Penerbitnya jelas, yaitu pihak sekolah.", "date": "Sudah 14 bulan lalu, bukan kabar terbaru.", "url": "Alamat sdceria.sch.id milik sekolah.", "content": "Isinya untuk tahun ajaran yang sudah lewat."}},
		{"id": "r4", "short": "Forum orang tua", "title": "Forum Orang Tua: katanya besok libur?", "url": "forum-ortu.example/t/881", "domain_ok": false,
			"source": "Komentar pengguna forum", "author": "Tidak tertulis (pengguna forum)", "date": "Hari ini",
			"snippet": "Anak tetangga bilang besok katanya libur, ada yang tahu?",
			"body": "Seorang pengguna bertanya apakah besok libur karena mendengar dari anak tetangga. Belum ada jawaban dari pihak sekolah.",
			"content_note": "Hanya cerita dari anak tetangga.",
			"evidence": "Forum orang tua: hanya kata orang, belum diverifikasi",
			"checks": {"source": false, "author": false, "date": true, "url": false, "content": false},
			"why": {"source": "Komentar pengguna biasa, bukan sekolah.", "author": "Penulisnya tidak jelas.", "date": "Baru ditulis hari ini.", "url": "Alamat forum-ortu.example bukan situs sekolah.", "content": "Hanya kata orang, belum dicek ke sekolah."}},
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
	phone.start_evidence(TOTAL_EVIDENCE)
	stage.show_char("raka", "left")
	stage.show_char("naya", "center")
	await say([
		["narator", "Pagi hari di ruang kelas. Semua teman sibuk dengan smartphone masing-masing."],
		["naya", "Raka, kamu sudah baca pesan Caca di grup?"],
	])
	await phone.post_seq("grup", [
		["naya", "Selamat pagi semuanya!"],
		["caca", "BERITA PENTING!! Sekolah LIBUR 5 hari mulai besok!!! Sebarkan ya!!", "", {"rid": "caca_libur"}],
		["dito", "Yeay libur!! Aku sudah kasih tahu semua temanku wkwk"],
	], 0.8)
	# ---- A. Membaca berita
	await await_chat("grup", "Buka Chat dan baca pesan dari Caca.")
	await say([
		["raka", "Libur lima hari? Tidak ada guru yang bilang apa-apa."],
		["naya", "Caca memang temanmu, tetapi kabar dari teman belum tentu benar. Ayo selidiki dulu seperti detektif!"],
	])
	# ---- B. Browser: cari, periksa, bandingkan
	await await_open("browser", "Buka Browser dan ketik sendiri kata kunci untuk memeriksa kabar libur.")
	set_task("Ketik kata kunci pencarianmu sendiri di Browser, lalu tekan Cari.", "browser")
	while true:
		var sr: Array = await phone.browser_searched
		if bool(sr[1]):
			break
	set_side("Periksa pesan hadiah gratis dari orang asing.")
	set_task("Buka tiap hasil dan periksa minimal 3 hal: nama sumber, penulis, tanggal, alamat situs, isi.")
	while phone.browser_examined_ids.size() < BROWSER["results"].size():
		await phone.browser_examined
	await say([[ "raka", "Semua sumber sudah kuperiksa. Sekarang aku bandingkan, mana yang paling bisa dipercaya?" ]])
	set_task("Ketuk \"Bandingkan sumber\" di hasil pencarian. Pilih dua sumber, lalu tentukan yang lebih tepercaya (2 kali).")
	while phone.browser_compare_ok.size() < int(BROWSER["compare_need"]):
		await phone.browser_compared
	set_task("Tandai sumber yang PALING tepercaya.")
	var pick_wrong := 0
	while true:
		var picked: String = await phone.browser_picked
		if picked == "r1":
			log_choice("Memilih situs resmi sekolah sebagai sumber tepercaya", true)
			GameManager.add_note(1, "Situs resmi SD Ceria: tidak ada libur tambahan.", "Browser")
			GameManager.set_flag("checked_fake_news", true)
			# Hasil misi Browser otomatis dipakai Papan Bukti (tanpa dipindah manual oleh pemain).
			GameManager.set_mission_result(1, "browser", {"examined": phone.browser_examined_ids.duplicate(), "picked": picked, "wrong_picks": pick_wrong})
			AudioManager.play_sfx("correct")
			break
		pick_wrong += 1
		log_choice("Memilih sumber yang kurang tepercaya", false)
		GameManager.add_note(1, String(NOTE_WRONG.get(picked, "Sumber ini belum tepercaya.")), "Browser")
		AudioManager.play_sfx("wrong")
		var why := "Sumber ini kurang tepercaya. Lihat lagi tabel perbandingan: pilih yang paling banyak lolos pemeriksaan."
		if picked == "r2":
			why = "Pesan berantai tanpa nama penulis dan tanggal tidak bisa dipercaya."
		elif picked == "r3":
			why = "Lihat tanggalnya: ini kabar lama, sudah kedaluwarsa."
		elif picked == "r4":
			why = "Ini hanya kata orang di forum. Belum dicek ke sekolah."
		phone.notify("Belum tepat", why, "browser")
		await say([["naya", why + " Coba sumber lain, Raka!"]])
	await say([[ "raka", "Situs resmi sekolah bilang tidak ada libur. Kabar Caca belum benar. Sekarang kembali ke pesannya: apa yang janggal?" ]])
	# ---- C. Kejanggalan pesan: ketuk bagian pesan Caca langsung di Chat
	var clue_cfg: Dictionary = UIKit.read_json("res://data/minigames/chat_clue_l1.json")
	await await_chat("grup", "Buka Chat. Ketuk bagian pesan Caca yang mencurigakan.")
	set_task("Ketuk bagian pesan Caca yang mencurigakan. Temukan 3 kejanggalan.", "chat")
	var clue: Dictionary = await phone.request_activity("clue", "chat", "grup", clue_cfg, ChatClue.make_state())
	set_task("")
	await say([["raka", "Semua bukti sudah terkumpul. Aku susun di papan bukti supaya jelas mana yang resmi."]])
	# ---- D. Papan bukti (seret kartu ke kategori)
	var mg: Dictionary = await run_minigame("res://scenes/minigames/fact_checking.tscn")
	set_task("")
	# ---- E. Klarifikasi ke grup
	await await_chat("grup", "Buka Chat dan kirim klarifikasi yang tepat ke grup.")
	var rr: Dictionary = await type_loop("grup", "Ketik klarifikasimu untuk grup: jelaskan kabar itu belum benar, ajak teman memeriksa sumber resmi, dan minta jangan disebarkan dulu.", {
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
	# Skor: papan bukti 40, kejanggalan 10, pemeriksaan + perbandingan sumber 20, klarifikasi 30.
	var reply_q: int = int(round(float(rr.get("score", 0)) * 0.3))
	var src_pts: int = clampi(20 - 3 * phone.browser_compare_wrong - 4 * pick_wrong, 8, 20)
	var score: int = int(round(float(mg.get("score", 0)) * 0.4)) + int(round(float(clue.get("score", 0)) * 0.1)) + src_pts + reply_q
	var message := "Kamu berhasil membuktikan bahwa kabar libur belum benar!"
	if reply_q >= 20:
		await say([["naya", "Hebat, Raka! Kamu detektif fakta sejati. Kasusnya terpecahkan!"]])
	else:
		await say([["naya", "Kita sudah tahu sumber yang benar. Lain kali, sampaikan klarifikasi dengan lebih jelas ya."]])
		message = "Kamu sudah memeriksa kabar, tetapi cara menyampaikan klarifikasimu masih bisa diperbaiki."
	phone.clear_evidence()
	finish(score, [
		"Periksa sumber, tanggal, dan penulis sebelum percaya.",
		"Bandingkan lebih dari satu sumber: yang paling banyak lolos pemeriksaan paling bisa dipercaya.",
		"Pesan berantai tanpa nama pengirim belum tentu benar, walau dikirim teman sendiri.",
		"Jangan bagikan kabar yang belum kamu pastikan.",
	], message)
