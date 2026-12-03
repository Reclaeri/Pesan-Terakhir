class_name Level05
extends LevelBase
## Level 5 - Tidak Ada yang Menjawab (Misi Kelompok)


func run() -> void:
	phone.reset_chat()
	phone.add_thread("grup", "KELAS 5 CERIA", "naya", true)
	stage.show_char("raka", "left")
	stage.show_char("naya", "center")
	stage.show_char("bima", "right")
	set_side("Pastikan semua anggota menerima info tugas.")
	await say([["narator", "Di ruang kelas, Bu Rani memberi tugas kelompok Festival Sekolah. Pembagian tugas dikerjakan lewat dokumen digital."]])
	await phone.post_seq("grup", [
		["naya", "Aku sudah buat dokumen kelompoknya. Aku, Dito, Caca, dan Raka sudah ada di sana!"],
		["dito", "Bima kok nggak ngerjain apa-apa? Dia nggak kontribusi nih."],
		["bima", "Aku nggak tahu ada tugas ini... Aku nggak dapat akses dokumennya."],
		["sistem", "Belum ada yang membalas pesan Bima"],
	], 0.8)
	await await_chat("grup", "Buka Chat dan baca percakapan kelompok. Perhatikan Bima.")
	await say([
		["raka", "Bima bukan malas. Ia tidak tahu ada tugas karena tidak diundang ke dokumen!"],
		["naya", "Aduh, kita lupa mengundang Bima. Ayo perbaiki bersama."],
	])
	# Workspace kini dikerjakan di aplikasi Dokumen: undang Bima, atur akses, bagi tugas, lalu kirim info tugas.
	var ws_cfg: Dictionary = UIKit.read_json("res://data/minigames/workspace.json")
	await await_open("docs", String(ws_cfg.get("instruction", "Buka Dokumen, undang Bima, atur akses, dan bagi semua tugas.")))
	var mg: Dictionary = await phone.request_activity("workspace", "docs", "", ws_cfg, DocsWorkspace.make_state(ws_cfg))
	set_task("")
	var fair: bool = bool(mg.get("bima_included", false)) and int(mg.get("score", 0)) >= 60
	GameManager.award_points(3)
	set_side("")
	var bima_task: String = String(mg.get("bima_task", "tugas kelompok"))
	log_choice("Membagi tugas kelompok secara adil" if fair else "Pembagian tugas belum merata", fair)
	await perspective("Bima", "ia merasa tidak dianggap saat tidak ada yang membalas pesannya.")
	if fair:
		RelationshipManager.apply({"bima": 4, "naya": 2})
		await say([["raka", "Bima mendapat peran %s. Perannya penting untuk hasil kelompok kita." % bima_task]])
	else:
		RelationshipManager.change("bima", -3)
	await say([["raka", "Sekarang aku harus mengajak Bima. Aku kirim pesan pribadi supaya ia tahu ia dibutuhkan."]])
	await await_open("contacts", "Buka Contacts, pilih Bima, lalu ketuk Kirim Pesan.")
	await await_chat("dm_bima", "Ketuk \"Kirim Pesan\" pada profil Bima.", false)
	var inv: Dictionary = await type_loop("dm_bima", "Ketik pesan untuk Bima: beri tahu ia sudah diundang ke dokumen, sebut tugasnya, dan bilang ia dibutuhkan.", {
		"min_len": 15,
		"groups": [
			{"words": ["undang", "diundang", "dokumen", "akses", "gabung", "bergabung", "kelompok"], "hint": "bahwa ia diundang ke dokumen atau kelompok"},
			{"words": ["tugas", "bagian", "peran", "kebagian", "pegang"], "hint": "menyebut tugasnya"},
			{"words": ["butuh", "dibutuhkan", "penting", "senang", "ayo", "yuk", "maaf", "ditunggu"], "hint": "menunjukkan ia dibutuhkan atau meminta maaf"}
		],
		"forbidden": ["penuh", "malas", "tidak berguna", "nggak berguna", "repot", "merepotkan"],
		"example": "Bima, maaf ya tadi kamu terlewat. Kamu sudah kuundang ke dokumen dan kebagian tugas. Kami butuh kamu, yuk gabung!"
	}, {
		"log": "Mengajak Bima bergabung dan memberi akses dokumen",
		"flag": "supported_friend", "rel": {"bima": 10, "naya": 3, "dito": 2, "caca": 2},
		"reaction": [["bima", "Beneran? Makasih, Raka! Aku sudah bisa buka dokumennya."]],
		"reaction_bad": [["bima", "Oh... mungkin lain kali saja."]]
	})
	if RelationshipManager.value_of("bima") < 45:
		await say([["narator", "Bima sempat ragu karena sebelumnya merasa kurang dihargai, tetapi ia tetap mau mencoba bergabung."]])
	await offer_side_quest("sq_komentar")
	await offer_side_quest("sq_sandi")
	var invited: bool = int(inv.get("score", 0)) >= 60
	if invited:
		await phone.post_seq("grup", [["bima", "Aku gabung kelompok Raka ya! Aku pegang %s." % bima_task], ["naya", "Selamat datang, Bima!"], ["dito", "Asyik, tim lengkap!"]])
	else:
		await phone.post_seq("grup", [["naya", "Bima masih belum merasa diterima. Kita perlu mengajaknya dengan lebih hangat."], ["bima", "Aku butuh waktu dulu, ya."]])
	var invite_quality: int = int(inv.get("score", 0))
	var score: int = int(round(float(mg.get("score", 0)) * 0.7)) + int(round(float(invite_quality) * 0.3))
	var lines := [
		"Tidak ada anggota yang boleh ditinggalkan: semua harus kebagian peran.",
		"Cocokkan tugas dengan kelebihan teman.",
	]
	var message := "Bima kini punya kelompok dan tahu kontribusinya dibutuhkan!"
	if invited:
		lines.append("Mengajak teman dengan hangat membuatnya merasa dibutuhkan.")
	else:
		lines.append("Ajakan yang setengah hati atau penolakan bisa membuat teman makin merasa sendirian.")
		message = "Pembagian tugas sudah rapi, tetapi Bima belum merasa diterima. Coba perbaiki pesan ajakanmu."
	finish(score, lines, message)
