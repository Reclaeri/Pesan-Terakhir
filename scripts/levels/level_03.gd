class_name Level03
extends LevelBase
## Level 3 - Foto Tanpa Izin (Penjaga Privasi)

const GALLERY := {"photos": [
	{"id": "foto_bima", "title": "Foto kegiatan (diunggah Caca)", "image": "res://assets/backgrounds/bg_sekolah.png", "date": "Kemarin, 16:20",
		"permission": false, "permission_text": "Izin teman di foto: belum pernah diminta. Bima merasa tidak nyaman.",
		"info": [
			{"label": "Wajah", "region": "wajah", "text": "Wajah Bima terlihat jelas di foto.", "sensitive": true},
			{"label": "Nama sekolah", "region": "plang", "text": "Papan nama sekolah terlihat jelas.", "sensitive": true},
			{"label": "Alamat", "region": "alamat", "text": "Papan alamat rumah terlihat di sudut foto.", "sensitive": true},
			{"label": "Lokasi", "region": "lokasi", "text": "Foto menyimpan keterangan lokasi.", "sensitive": true},
			{"label": "Suasana", "region": "pohon", "text": "Kegiatan bersama teman-teman.", "sensitive": false}]},
	{"id": "foto_kelas", "title": "Foto kelas (sudah izin)", "image": "res://assets/backgrounds/bg_ruang_kelas.png", "date": "Bulan lalu",
		"permission": true, "permission_text": "Semua yang ada di foto sudah setuju.", "info": []},
]}


## Gabungkan aturan alat penyamar dari data/minigames/privacy_editor_l3.json (sumber data yang sama dengan
## Privacy Editor lama) ke data foto Gallery: alat yang benar (ok), umpan balik (good/weak), dan bagian yang aman.
func _gallery_data(pe: Dictionary) -> Dictionary:
	var regs: Dictionary = {}
	for r in pe.get("regions", []):
		regs[String(r["id"])] = r
	var g: Dictionary = GALLERY.duplicate(true)
	for ph in g["photos"]:
		for it in ph.get("info", []):
			var reg: Dictionary = regs.get(String(it.get("region", "")), {})
			if reg.is_empty():
				continue
			if bool(it.get("sensitive", false)):
				it["ok"] = reg.get("ok", ["sensor"])
				it["good"] = reg.get("good", "")
				it["weak"] = reg.get("weak", "")
			else:
				it["not_needed"] = reg.get("not_needed", "Bagian ini tidak perlu disamarkan.")
	return g


func _censored_count() -> int:
	var c := 0
	for k in phone.censored:
		if String(k).begins_with("foto_bima|"):
			c += 1
	return c


func run() -> void:
	phone.reset_chat()
	phone.add_thread("grup", "KELAS 5 CERIA", "naya", true)
	var pe: Dictionary = UIKit.read_json("res://data/minigames/privacy_editor_l3.json")
	phone.configure_gallery(_gallery_data(pe))
	phone.set_report_actions([{"id": "lapor_foto", "label": "Laporkan foto Bima ke Bu Rani"}])
	set_side("Atur siapa yang boleh melihat album foto.")
	stage.show_char("raka", "left")
	stage.show_char("bima", "center")
	await say([["narator", "Malam hari di kamar Raka. Tiba-tiba smartphone-nya berbunyi beruntun."]])
	await phone.post_seq("grup", [
		["caca", "Lihat foto kegiatan kita nih! Aku unggah semuanya, ada Bima juga!"],
		["dito", "Wah, ada rumah Bima juga kelihatan, wkwk"],
		["bima", "Caca, tolong hapus. Aku nggak mau fotoku dan rumahku disebar..."],
		["caca", "Eh, aku nggak sempat minta izin ya? Santai aja, cuma foto kok."],
	], 0.8)
	await await_chat("grup", "Buka Chat dan baca percakapan tentang foto Bima.")
	await say([["raka", "Foto Bima disebar tanpa izin! Aku mau lihat foto itu dan informasi apa saja yang ada di dalamnya."]])
	await await_open("gallery", "Buka Gallery, lalu ketuk foto Bima untuk melihat detailnya.")
	set_task("Ketuk foto Bima dan baca semua informasi di dalamnya.")
	while true:
		var pid: String = await phone.photo_opened
		if pid == "foto_bima":
			break
	await say([["raka", "Di foto itu ada wajah Bima, nama sekolah, alamat, dan info lokasi. Aku harus menyamarkannya dengan Privacy Editor."]])
	# Privacy Editor kini ada di dalam Gallery: pilih alat, ketuk Samarkan pada tiap informasi, lalu simpan foto.
	await await_open("gallery", "Di Gallery, buka foto Bima. Pilih alat, ketuk Samarkan pada informasi pribadi, lalu tekan Simpan foto aman.")
	var mg: Dictionary = await phone.request_activity("privacy", "gallery", "", {
		"photo": "foto_bima", "tools": pe.get("tools", []), "instruction": String(pe.get("instruction", ""))
	}, GalleryApp.make_privacy_state())
	set_task("")
	log_choice("Menyamarkan informasi pribadi di foto", int(mg.get("score", 0)) >= 60)
	GameManager.award_points(3)
	GameManager.add_note(3, "Foto memuat wajah, nama sekolah, alamat, dan info lokasi.", "Privacy Editor")
	GameManager.add_note(3, "Informasi pribadi disamarkan sebelum foto dibagikan.", "Privacy Editor")
	set_side("Cari foto lain yang masih menampilkan lokasi.")
	event_notify("Foto lain masih punya info lokasi", "Ada foto lain di galeri yang masih menampilkan lokasi.", "gallery")
	await offer_side_quest("sq_foto_lokasi")
	await offer_side_quest("sq_foto_lama")
	var act: Dictionary = await ask_choice("Tindakan terbaik", "Apa tindakan yang paling tepat untuk melindungi privasi Bima?", [
		{"text": "Teruskan foto ke grup lain supaya semua tahu itu salah.", "good": false, "why": "Meneruskan foto justru menyebarkannya lebih luas."},
		{"text": "Minta foto dihapus dan tidak diteruskan, serta tanya Bima apa yang ia inginkan.", "good": true, "why": "Tepat! Hormati keinginan pemilik foto dan hentikan penyebarannya."},
		{"text": "Diam saja, nanti juga dilupakan.", "good": false, "why": "Foto yang sudah tersebar sulit dihentikan kalau kita diam."},
	])
	log_choice("Memilih tindakan melindungi privasi Bima", bool(act["good"]))
	await say([["raka", "Aku juga bisa mengatur siapa yang boleh melihat fotoku sendiri. Ayo atur di Settings."]])
	await await_open("settings", "Buka Settings dan pilih \"Hanya saya\" pada privasi foto.")
	set_task("Pilih \"Hanya saya\" pada pengaturan privasi foto.")
	while true:
		var args: Array = await phone.setting_changed
		if String(args[0]) == "photo_privacy" and String(args[1]) == "saya":
			break
	AudioManager.play_sfx("correct")
	await await_home("Kembali ke layar utama. (Bonus: kamu juga bisa melapor di aplikasi REPORT)")
	var reported := false
	if phone.report_done.has("lapor_foto"):
		reported = true
	await await_chat("grup", "Buka Chat dan kirim pesan ke grup agar foto tidak disebarkan.")
	var msg: Dictionary = await type_loop("grup", "Ketik pesan untuk grup: minta foto dihapus dan jangan disebarkan, serta jelaskan alasannya.", {
		"min_len": 15,
		"groups": [
			{"words": ["izin", "tanpa izin", "persetujuan", "pribadi", "privasi", "alamat", "data"], "hint": "alasan: tanpa izin atau data pribadi"},
			{"words": ["hapus", "dihapus", "menghapus", "turunkan", "tarik"], "hint": "meminta foto dihapus"},
			{"words": ["jangan disebar", "jangan disebarkan", "jangan dibagikan", "jangan diteruskan", "tidak disebar", "jangan sebar", "jangan kirim"], "hint": "meminta agar tidak disebarkan"}
		],
		"forbidden": ["bodoh", "goblok", "tolol", "bego", "dasar", "jahat"],
		"example": "Teman-teman, foto itu diambil tanpa izin dan ada alamat Bima. Tolong dihapus dan jangan disebarkan ya."
	}, {
		"log": "Meminta grup menghapus foto Bima",
		"flag": "protected_privacy", "rel": {"bima": 10, "dito": 4, "caca": 3},
		"reaction": [["caca", "Maaf ya, aku belum minta izin. Aku hapus."], ["dito", "Oke, aku juga hapus."], ["bima", "Terima kasih, Raka..."]],
		"reaction_bad": [["bima", "Aku tetap nggak nyaman..."]]
	})
	if reported:
		RelationshipManager.change("bima", 3)
	var message_quality: int = int(msg.get("score", 0))
	var score: int = int(round(float(mg.get("score", 0)) * 0.5)) + (15 if int(act["tries"]) == 1 else 8) + 4 + (5 if reported else 0) + int(round(float(message_quality) * 0.2))
	var ending_message := "Privasi Bima terlindungi. Kamu penjaga privasi yang hebat!"
	if message_quality < 60:
		ending_message = "Kamu sudah mengenali data pribadi, tetapi pesanmu belum cukup melindungi Bima. Coba perbaiki saat mengulang level."
	finish(score, [
		"Minta izin sebelum membagikan foto orang lain.",
		"Alamat, nomor HP, dan kata sandi adalah informasi sensitif.",
		"Hentikan penyebaran foto dan dukung temanmu.",
	], ending_message)
