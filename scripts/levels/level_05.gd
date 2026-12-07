class_name Level05
extends LevelBase
## Level 5 - Semua Teman Punya Peran (Misi Kelompok)
## Urutan (sesuai konsep): Chat (baca) -> Dokumen: undang Bima (seret kontak), atur akses, bagi 5 tugas (seret),
## lihat status kerja -> Contacts -> Chat (susun pesan untuk Bima).


## Pesan ke Bima disusun dari 4 bagian: minta maaf, info undangan, penjelasan tugas, ajakan.
func _bima_compose(bima_task: String) -> Dictionary:
	return {"step": 0, "picked": [], "mistakes": 0, "parts": [
		{"label": "Minta maaf karena Bima terlewat", "options": [
			{"text": "Bima, maaf ya tadi kamu terlewat saat kami membuat dokumen.", "good": true},
			{"text": "Bima, maaf kami lupa mengundangmu tadi.", "good": true},
			{"text": "Bima, kamu sih nggak bilang kalau mau ikut.", "good": false, "why": "Itu menyalahkan Bima padahal ia memang tidak diundang. Minta maaf dulu."},
		]},
		{"label": "Beri tahu Bima sudah diundang", "options": [
			{"text": "Sekarang kamu sudah kuundang ke dokumen kelompok dan bisa ikut mengedit.", "good": true},
			{"text": "Kamu sudah diundang ke dokumen dan akses edit-mu sudah aktif.", "good": true},
			{"text": "Kamu bisa lihat dokumennya kalau mau.", "good": false, "why": "Terlalu setengah hati. Pastikan Bima tahu ia sudah diundang dan bisa ikut mengedit."},
		]},
		{"label": "Jelaskan tugasnya", "options": [
			{"text": "Kamu kebagian tugas %s karena kamu teliti dan rapi." % bima_task, "good": true},
			{"text": "Bagianmu adalah %s, cocok sekali dengan kelebihanmu." % bima_task, "good": true},
			{"text": "Kamu kebagian sisanya saja, tugas yang belum ada yang mau.", "good": false, "why": "Itu membuat Bima merasa hanya sisa. Jelaskan tugasnya sesuai kelebihannya."},
		]},
		{"label": "Ajak Bima bergabung", "options": [
			{"text": "Kami butuh kamu, yuk gabung bersama kami!", "good": true},
			{"text": "Ayo bergabung ya, kami senang kalau kamu ikut.", "good": true},
			{"text": "Terserah kamu mau gabung atau tidak.", "good": false, "why": "Kalimat itu dingin. Ajakan yang hangat membuat Bima merasa dibutuhkan."},
		]},
	]}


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
	stage.set_mood("bima", "sedih")
	stage.set_mood("dito", "bingung")
	await await_chat("grup", "Buka Chat dan baca percakapan kelompok. Perhatikan Bima.")
	await say([
		["raka", "Bima bukan malas. Ia tidak tahu ada tugas karena tidak diundang ke dokumen!"],
		["naya", "Aduh, kita lupa mengundang Bima. Ayo perbaiki bersama."],
	])
	stage.set_mood("dito", "normal")
	# ---- A-D. Dokumen: papan kerja digital (tab Anggota -> Tugas -> Hasil), semuanya di satu aplikasi
	var ws_cfg: Dictionary = UIKit.read_json("res://data/minigames/workspace.json")
	await await_open("docs", String(ws_cfg.get("instruction", "Buka Dokumen, undang Bima, atur akses, dan bagi semua tugas.")))
	set_task("Undang Bima, atur akses, lalu seret 5 tugas ke anggota yang cocok.", "docs")
	var mg: Dictionary = await phone.request_activity("workspace", "docs", "", ws_cfg, DocsWorkspace.make_state(ws_cfg))
	set_task("")
	var fair: bool = bool(mg.get("bima_included", false)) and int(mg.get("score", 0)) >= 60
	GameManager.award_points(3)
	GameManager.add_note(5, "Semua anggota harus diundang dan diberi akses sebelum diberi tugas.", "Dokumen kelompok")
	GameManager.add_note(5, "Bagi tugas sesuai kelebihan teman, dan jangan beri akses ke akun yang tidak dikenal.", "Dokumen kelompok")
	set_side("")
	var bima_task: String = String(mg.get("bima_task", "tugas kelompok"))
	log_choice("Membagi tugas kelompok secara adil" if fair else "Pembagian tugas belum merata", fair)
	await perspective("Bima", "ia merasa tidak dianggap saat tidak ada yang membalas pesannya.")
	if fair:
		RelationshipManager.apply({"bima": 4, "naya": 2})
		stage.set_mood("bima", "normal")
		event_notify("Dokumen diperbarui", "Bima mulai mengerjakan %s." % bima_task, "docs")
		await say([["raka", "Bima mendapat peran %s. Perannya penting untuk hasil kelompok kita." % bima_task]])
	else:
		RelationshipManager.change("bima", -3)
	await say([["raka", "Sekarang aku harus mengajak Bima. Aku kirim pesan pribadi supaya ia tahu ia dibutuhkan."]])
	# ---- E. Pesan untuk Bima: Contacts -> Chat
	await await_open("contacts", "Buka Contacts, pilih Bima, lalu ketuk Kirim Pesan.")
	await await_chat("dm_bima", "Ketuk \"Kirim Pesan\" pada profil Bima.", false)
	var inv: Dictionary = await type_loop("dm_bima", "Susun pesan untuk Bima: minta maaf, beri tahu ia sudah diundang, jelaskan tugasnya, lalu ajak bergabung.", {
		"min_len": 15,
		"groups": [
			{"words": ["maaf", "terlewat", "lupa", "kelewat"], "hint": "meminta maaf karena Bima terlewat"},
			{"words": ["undang", "diundang", "dokumen", "akses", "edit"], "hint": "bahwa ia sudah diundang ke dokumen"},
			{"words": ["tugas", "bagian", "peran", "kebagian", "pegang"], "hint": "menjelaskan tugasnya"},
			{"words": ["butuh", "dibutuhkan", "ayo", "yuk", "gabung", "bergabung", "ditunggu", "senang"], "hint": "mengajaknya bergabung dengan hangat"}
		],
		"forbidden": ["penuh", "malas", "tidak berguna", "nggak berguna", "repot", "merepotkan", "terserah"],
		"example": "Bima, maaf ya tadi kamu terlewat. Kamu sudah kuundang ke dokumen dan kebagian tugas. Kami butuh kamu, yuk gabung!"
	}, {
		"log": "Mengajak Bima bergabung dan memberi akses dokumen",
		"flag": "supported_friend", "rel": {"bima": 10, "naya": 3, "dito": 2, "caca": 2},
		"reaction": [["bima", "Beneran? Makasih, Raka! Aku sudah bisa buka dokumennya."]],
		"reaction_bad": [["bima", "Oh... mungkin lain kali saja."]]
	}, {"compose": _bima_compose(bima_task.to_lower())})
	if RelationshipManager.value_of("bima") < 45:
		await say([["narator", "Bima sempat ragu karena sebelumnya merasa kurang dihargai, tetapi ia tetap mau mencoba bergabung."]])
	await offer_side_quest("sq_komentar")
	await offer_side_quest("sq_sandi")
	var invited: bool = int(inv.get("score", 0)) >= 60
	if invited:
		stage.set_mood("bima", "senang")
		await phone.post_seq("grup", [["bima", "Aku gabung kelompok Raka ya! Aku pegang %s." % bima_task], ["naya", "Selamat datang, Bima!"], ["dito", "Asyik, tim lengkap!"]])
	else:
		await phone.post_seq("grup", [["naya", "Bima masih belum merasa diterima. Kita perlu mengajaknya dengan lebih hangat."], ["bima", "Aku butuh waktu dulu, ya."]])
	var invite_quality: int = int(inv.get("score", 0))
	var score: int = int(round(float(mg.get("score", 0)) * 0.7)) + int(round(float(invite_quality) * 0.3))
	var lines := [
		"Tidak ada anggota yang boleh ditinggalkan: semua harus diundang dan kebagian peran.",
		"Cocokkan tugas dengan kelebihan teman, dan jangan beri akses ke akun yang tidak dikenal.",
	]
	var message := "Bima kini punya kelompok dan tahu kontribusinya dibutuhkan!"
	if invited:
		lines.append("Mengajak teman dengan hangat membuatnya merasa dibutuhkan.")
	else:
		lines.append("Ajakan yang setengah hati atau penolakan bisa membuat teman makin merasa sendirian.")
		message = "Pembagian tugas sudah rapi, tetapi Bima belum merasa diterima. Coba perbaiki pesan ajakanmu."
	finish(score, lines, message)
