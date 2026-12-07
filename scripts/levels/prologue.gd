class_name Prologue
extends LevelBase
## PROLOG - Mengenal Dunia Digital: tutorial smartphone, tiap fitur dikenalkan lewat aktivitas singkat:
## Chat (pilih respons lalu ketik sendiri) -> Notification Rush (seret ke 3 kategori) -> Contacts (cari kontak) -> Settings (geser sakelar privasi).

const REPLY_RULE := {
	"min_len": 8,
	"groups": [
		{"words": ["terima kasih", "makasih", "terimakasih", "trims"], "hint": "ucapan terima kasih"},
		{"words": ["halo", "hai", "hi", "selamat", "salam", "siang", "pagi", "sore"], "hint": "sapaan yang ramah"}
	],
	"forbidden": ["bodoh", "goblok", "tolol", "bego", "dasar"],
	"example": "Hai Naya, terima kasih sudah menyambutku di grup!"
}


func get_level_id() -> int:
	return 0


func run() -> void:
	phone.reset_chat()
	phone.add_thread("grup", "KELAS 7 CERIA", "naya", true)
	GameManager.photo_privacy = "semua"  # awalnya Publik; pemain mengubahnya di Settings
	stage.show_char("raka", "left")
	set_side("Cari tahu cara mengatur privasi akun.")
	await say([
		["narator", "Sore hari di kamar Raka. Raka baru pindah ke kelas 7 dan menunggu kabar dari teman-teman barunya."],
		["raka", "Katanya aku akan dimasukkan ke grup chat kelas. Semoga teman-temannya baik."],
		["raka", "Eh, smartphone-ku berbunyi! Ayo kita lihat."],
	])
	set_task("Smartphone-mu berbunyi! Ketuk notifikasi atau ikon Chat.", "chat")
	phone.highlight_app("chat")
	await phone.post_seq("grup", [
		["sistem", "Raka bergabung ke grup KELAS 7 CERIA"],
		["naya", "Hai Raka! Selamat datang di grup Kelas 7 Ceria!"],
		["dito", "Haiii anak baru! Aku Dito, tukang bercanda kelas ini."],
	], 0.8)
	await await_chat("grup", "Ketuk percakapan KELAS 7 CERIA di dalam Chat.")
	await say([[ "raka", "Pesan masuk muncul di sebelah kiri. Pesanku nanti muncul di sebelah kanan." ]])
	await phone.post_seq("grup", [
		["caca", "Aku Caca! Kalau ada kabar penting, aku langsung kabari ya."],
		["bima", "Halo, aku Bima."],
		["naya", "Raka, balas sapaan kami dong!"],
	], 0.9)
	# ---- A1. Pilih respons dulu supaya pemain paham cara berkomunikasi di Chat
	await reply_loop("grup", [
		{"text": "Siapa sih kalian?", "quality": 20, "retry": true, "rel": {"naya": -2},
			"log": "Membalas sapaan dengan ketus",
			"reaction": [["naya", "Kami teman sekelasmu, Raka. Yuk kenalan dulu!"]]},
		{"text": "Hai semuanya! Terima kasih sudah menyambutku.", "quality": 100, "final": true, "rel": {"naya": 3},
			"log": "Memilih balasan ramah di grup",
			"reaction": [["naya", "Yeay, Raka membalas!"]]},
		{"text": "Oke.", "quality": 40, "retry": true,
			"log": "Membalas dengan singkat",
			"reaction": [["dito", "Singkat banget wkwk. Sapa yang ramah dong!"]]},
	], "Pilih balasan untuk sapaan teman-teman:")
	# ---- A2. Setelah paham, pemain mengetik pesan sendiri
	await phone.post_seq("grup", [["naya", "Sekarang coba ketik sendiri dengan kata-katamu ya!"]], 0.7)
	await type_loop("grup", "Tugas Utama: balas Naya dengan mengetik sendiri. Gunakan sapaan dan ucapan terima kasih.", REPLY_RULE, {
		"log": "Membalas sapaan di grup dengan mengetik sendiri",
		"rel": {"naya": 5},
		"reaction": [["naya", "Sama-sama, Raka!"], ["dito", "Asyik, kelas makin ramai!"]],
	})
	await say([["narator", "Bagus! Pesan yang kamu ketik sendiri akan dibaca semua teman. Pikirkan dulu sebelum menekan Kirim."]])
	await await_home("Tutup Chat dengan tombol Kembali atau garis kecil di bawah layar HP.")
	await say([["narator", "Tiba-tiba notifikasi masuk bertubi-tubi! Seret tiap notifikasi ke kategori yang tepat: Penting, Bisa nanti, atau Mencurigakan."]])
	var nr: Dictionary = await run_minigame("res://scenes/minigames/notification_rush.tscn")
	GameManager.add_note(0, "Notifikasi penting dibaca dulu; pesan orang asing diabaikan.", "Notification Rush")
	log_choice("Memilah notifikasi dengan tepat", int(nr.get("score", 0)) >= 60)
	await await_open("contacts", "Buka Contacts. Ketik \"Naya\" di kolom pencarian.")
	set_task("Ketik Naya di kolom pencarian, lalu ketuk kontaknya.", "contacts")
	while true:
		var who: String = await phone.contact_opened
		if who == "naya":
			break
		phone.notify("Bukan itu", "Cari kontak bernama Naya.", "contacts")
	await say([["raka", "Di Contacts ada nama semua temanku dan Bu Rani, wali kelas kami. Dari sini aku bisa mengirim pesan pribadi."]])
	await await_home("Kembali ke layar utama smartphone.")
	await await_open("settings", "Buka Settings. Foto kamu masih Publik. Geser sakelar \"Hanya saya\".")
	set_task("Geser sakelar \"Hanya saya\" pada privasi foto.", "settings")
	while true:
		var args: Array = await phone.setting_changed
		if String(args[0]) == "photo_privacy" and String(args[1]) == "saya":
			break
		phone.notify("Belum aman", "Foto yang bisa dilihat banyak orang berisiko. Geser sakelar Hanya saya.", "settings")
	AudioManager.play_sfx("correct")
	DigitalFootprintManager.record(0, "Privasi", "Mengatur privasi foto agar tidak dilihat semua orang.", 0)
	GameManager.award_points(5)
	set_side("")
	await say([["raka", "Fotoku kini hanya bisa dilihat olehku. Privasi dasar sudah aman. Sekarang aku siap!"]])
	await await_home("Kembali ke layar utama smartphone.")
	set_task("Tunggu sebentar...")
	await wait(1.0)
	await phone.post_seq("grup", [["caca", "BERITA PENTING!! Katanya sekolah LIBUR 5 hari mulai besok!! Sebarkan ya!!"]], 0.6)
	await await_chat("grup", "Ada notifikasi baru! Buka Chat dan baca pesan Caca.")
	await say([
		["raka", "Libur lima hari? Benarkah? Aku belum lihat pengumuman dari sekolah."],
		["narator", "Masalah pertama muncul! Level 1 terbuka."],
	])
	set_task("")
	log_choice("Menyelesaikan tutorial smartphone", true)
	GameManager.finish_prologue()
