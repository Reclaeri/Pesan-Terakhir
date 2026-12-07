class_name Level03
extends LevelBase
## Level 3 - Privasi Bukan untuk Semua Orang (Penjaga Privasi)
## Urutan (sesuai konsep, minim pindah aplikasi): Chat (baca) -> Gallery: periksa foto (ketuk bagian foto) ->
## Privacy Editor (seret alat ke foto) -> sebelum/sesudah -> keputusan privasi -> Chat (minta hapus, susun pesan) -> Settings (Hanya saya).

## Penjelasan singkat saat bagian foto diketuk pada fase periksa.
const EXPLAIN := {
	"wajah": "Wajah Bima terlihat jelas. Wajah membuat orang mengenali siapa dia, jadi perlu izin sebelum dibagikan.",
	"plang": "Nama sekolah menunjukkan di mana Bima belajar. Orang asing bisa menebak ke mana ia pergi setiap hari.",
	"alamat": "Alamat rumah sangat sensitif. Orang asing bisa tahu di mana Bima tinggal.",
	"lokasi": "Info lokasi menyimpan tempat foto diambil. Jangan dibagikan sembarangan.",
}

## Ukuran bagian foto yang disesuaikan untuk layar HP (tulisan lebih besar).
const RECT_OVERRIDE := {
	"plang": [0.30, 0.43, 0.40, 0.11],
	"alamat": [0.62, 0.67, 0.36, 0.12],
	"lokasi": [0.02, 0.87, 0.58, 0.10],
}

const GROUP_RULE := {
	"min_len": 20, "strict": true,
	"groups": [
		{"words": ["izin", "tanpa izin", "persetujuan", "pribadi", "privasi", "alamat", "data"], "hint": "alasan: tanpa izin atau data pribadi"},
		{"words": ["hapus", "dihapus", "menghapus", "turunkan", "tarik"], "hint": "meminta foto dihapus"},
		{"words": ["jangan disebar", "jangan disebarkan", "jangan dibagikan", "jangan diteruskan", "tidak disebar", "jangan sebar", "jangan kirim"], "hint": "meminta agar tidak disebarkan"}
	],
	"forbidden": ["bodoh", "goblok", "tolol", "bego", "dasar", "jahat"],
	"example": "Teman-teman, foto itu diambil tanpa izin dan ada alamat Bima. Tolong dihapus dan jangan disebarkan ya."
}

const DECISIONS := [
	{"q": "Apakah foto teman boleh dibagikan tanpa izin?", "options": [
		{"text": "Boleh, kan cuma foto.", "good": false, "why": "Foto orang lain tetap milik orangnya. Minta izin dulu sebelum membagikan."},
		{"text": "Tidak, harus minta izin dulu.", "good": true, "why": "Tepat! Izin adalah dasar menghormati privasi."},
		{"text": "Boleh kalau fotonya lucu.", "good": false, "why": "Lucu bagi kita belum tentu nyaman bagi orang di foto."}]},
	{"q": "Apakah alamat rumah boleh terlihat di foto yang dibagikan?", "options": [
		{"text": "Boleh, semua orang sudah tahu.", "good": false, "why": "Tidak semua orang perlu tahu. Orang asing bisa menyalahgunakannya."},
		{"text": "Tidak, alamat termasuk informasi pribadi.", "good": true, "why": "Tepat! Alamat harus dirahasiakan dari orang yang tidak dikenal."},
		{"text": "Boleh kalau dikirim ke grup kelas.", "good": false, "why": "Grup bisa meneruskannya ke orang lain. Lebih aman disamarkan."}]},
	{"q": "Siapa yang boleh melihat album foto pribadi?", "options": [
		{"text": "Semua orang di internet.", "good": false, "why": "Album publik bisa dilihat dan disalin siapa saja."},
		{"text": "Hanya orang yang kita izinkan.", "good": true, "why": "Tepat! Atur privasi supaya hanya orang tepercaya yang bisa melihat."},
		{"text": "Siapa saja yang menemukan HP kita.", "good": false, "why": "Pakai kunci layar dan atur privasi album agar tetap aman."}]},
]


func _gallery_data(pe: Dictionary) -> Dictionary:
	var regions: Array = []
	for r in pe.get("regions", []):
		var rr: Dictionary = (r as Dictionary).duplicate(true)
		var rid: String = String(rr["id"])
		if EXPLAIN.has(rid):
			rr["explain"] = EXPLAIN[rid]
		if RECT_OVERRIDE.has(rid):
			rr["rect"] = RECT_OVERRIDE[rid]
		regions.append(rr)
	return {"photos": [
		{"id": "foto_bima", "title": "Foto kegiatan (diunggah Caca)", "image": String(pe.get("photo", "res://assets/backgrounds/bg_sekolah.png")),
			"date": "Kemarin, 16:20", "regions": regions},
		{"id": "foto_kelas", "title": "Foto kelas (sudah izin)", "image": "res://assets/backgrounds/bg_ruang_kelas.png", "date": "Bulan lalu",
			"permission": true, "permission_text": "Semua yang ada di foto sudah setuju.", "info": []},
	]}


## Keputusan privasi: tiga pertanyaan sederhana berurutan. Mengembalikan jumlah yang benar pada percobaan pertama.
func _privacy_decisions() -> int:
	var mg := _make_mg()
	mg.set_header("Keputusan Privasi", "")
	var first_try: int = 0
	for q in DECISIONS:
		var r: Dictionary = await mg.single_choice(String(q["q"]), (q["options"] as Array).duplicate(true), true)
		if bool(r.get("good", false)) and int(r.get("tries", 1)) == 1:
			first_try += 1
		await mg.wait_continue()
	mg.queue_free()
	return first_try


func _group_compose() -> Dictionary:
	return {"step": 0, "picked": [], "mistakes": 0, "parts": [
		{"label": "Jelaskan alasannya", "options": [
			{"text": "Teman-teman, foto itu diunggah tanpa izin dan memuat alamat Bima.", "good": true},
			{"text": "Foto itu diambil tanpa izin dan ada data pribadi Bima.", "good": true},
			{"text": "Fotonya kan lucu, jadi tidak apa-apa.", "good": false, "why": "Lucu bukan alasan. Foto tanpa izin bisa membuat orang di foto tidak nyaman."},
		]},
		{"label": "Minta foto dihapus", "options": [
			{"text": "Tolong foto itu dihapus ya.", "good": true},
			{"text": "Mohon hapus foto itu dari grup dan galeri kalian.", "good": true},
			{"text": "Terserah kalian mau dihapus atau tidak.", "good": false, "why": "Kamu perlu meminta dengan jelas supaya foto benar-benar dihapus."},
		]},
		{"label": "Minta agar tidak disebarkan", "options": [
			{"text": "Jangan disebarkan ke grup lain ya.", "good": true},
			{"text": "Tolong jangan dibagikan lagi kepada siapa pun.", "good": true},
			{"text": "Kirim saja ke grup lain biar semua tahu.", "good": false, "why": "Meneruskan foto membuatnya makin luas tersebar."},
		]},
	]}


func run() -> void:
	phone.reset_chat()
	phone.add_thread("grup", "KELAS 5 CERIA", "naya", true)
	var pe: Dictionary = UIKit.read_json("res://data/minigames/privacy_editor_l3.json")
	phone.configure_gallery(_gallery_data(pe))
	phone.set_report_actions([{"id": "lapor_foto", "label": "Laporkan foto Bima ke Bu Rani"}])
	stage.show_char("raka", "left")
	stage.show_char("bima", "center")
	await say([["narator", "Malam hari di kamar Raka. Tiba-tiba smartphone-nya berbunyi beruntun."]])
	await phone.post_seq("grup", [
		["caca", "Lihat foto kegiatan kita nih! Aku unggah semuanya, ada Bima juga!"],
		["dito", "Wah, ada rumah Bima juga kelihatan, wkwk"],
		["bima", "Caca, tolong hapus. Aku nggak mau fotoku dan rumahku disebar..."],
		["caca", "Eh, aku nggak sempat minta izin ya? Santai aja, cuma foto kok."],
	], 0.8)
	stage.set_mood("bima", "sedih")
	await await_chat("grup", "Buka Chat dan baca percakapan tentang foto Bima.")
	await say([["raka", "Foto Bima disebar tanpa izin! Aku harus memeriksa foto itu dan melindungi informasi pribadinya."]])
	# ---- A-C. Gallery: periksa foto -> Privacy Editor -> sebelum/sesudah, semuanya di satu foto
	await await_open("gallery", "Buka Gallery. Foto Bima akan terbuka untuk diperiksa.")
	set_task("Temukan 4 informasi pribadi di foto: ketuk bagian foto yang mencurigakan.", "gallery")
	var mg: Dictionary = await phone.request_activity("privacy", "gallery", "", {
		"photo": "foto_bima", "tools": pe.get("tools", []), "instruction": String(pe.get("instruction", ""))
	}, PrivacyLogic.make_state())
	set_task("")
	log_choice("Menyamarkan informasi pribadi di foto", int(mg.get("score", 0)) >= 60)
	GameManager.award_points(3)
	GameManager.add_note(3, "Foto memuat wajah, nama sekolah, alamat, dan info lokasi.", "Privacy Editor")
	GameManager.add_note(3, "Informasi pribadi disamarkan sebelum foto dibagikan.", "Privacy Editor")
	stage.set_mood("bima", "normal")
	set_side("Laporkan foto ke Bu Rani lewat aplikasi REPORT (opsional).")
	# ---- D. Keputusan privasi
	await say([["raka", "Foto sudah aman. Sekarang aku pastikan paham aturan privasinya."]])
	var decisions_ok: int = await _privacy_decisions()
	GameManager.add_note(3, "Minta izin sebelum membagikan foto orang lain dan rahasiakan alamat rumah.", "Keputusan privasi")
	# ---- E. Menghentikan penyebaran: susun pesan untuk grup
	await await_chat("grup", "Buka Chat dan minta teman-teman menghapus foto Bima serta tidak menyebarkannya.")
	var msg: Dictionary = await type_loop("grup", "Susun pesan untuk grup: pilih kalimat di tiap langkah, lalu boleh kamu ubah sebelum dikirim.", GROUP_RULE, {
		"log": "Meminta grup menghapus foto Bima",
		"flag": "protected_privacy", "rel": {"bima": 10, "dito": 4, "caca": 3},
		"reaction": [["caca", "Maaf ya, aku belum minta izin. Aku hapus."], ["dito", "Oke, aku juga hapus."], ["bima", "Terima kasih, Raka..."]],
		"reaction_bad": [["bima", "Aku tetap nggak nyaman..."]]
	}, {"compose": _group_compose()})
	if int(msg.get("score", 0)) >= 60:
		stage.set_mood("bima", "senang")
	# ---- F. Pengaturan privasi: Hanya saya
	await say([["raka", "Aku juga bisa mengatur siapa yang boleh melihat fotoku sendiri."]])
	await await_open("settings", "Buka Settings dan pilih \"Hanya saya\" pada privasi foto.")
	set_task("Pilih \"Hanya saya\" pada pengaturan privasi foto.")
	while true:
		var args: Array = await phone.setting_changed
		if String(args[0]) == "photo_privacy" and String(args[1]) == "saya":
			break
	AudioManager.play_sfx("correct")
	set_task("")
	var reported: bool = phone.report_done.has("lapor_foto")
	if reported:
		RelationshipManager.change("bima", 3)
	set_side("Cari foto lain yang masih menampilkan lokasi.")
	event_notify("Foto lain masih punya info lokasi", "Ada foto lain di galeri yang masih menampilkan lokasi.", "gallery")
	await offer_side_quest("sq_foto_lokasi")
	await offer_side_quest("sq_foto_lama")
	# Skor: Privacy Editor 45, keputusan 15 (5 tiap soal), pesan grup 25, Settings 10, laporan 5.
	var message_quality: int = int(msg.get("score", 0))
	var score: int = int(round(float(mg.get("score", 0)) * 0.45)) + decisions_ok * 5 + int(round(float(message_quality) * 0.25)) + 10 + (5 if reported else 0)
	var ending_message := "Privasi Bima terlindungi. Kamu penjaga privasi yang hebat!"
	if message_quality < 60:
		ending_message = "Kamu sudah mengenali data pribadi, tetapi pesanmu belum cukup melindungi Bima. Coba perbaiki saat mengulang level."
	finish(score, [
		"Minta izin sebelum membagikan foto orang lain.",
		"Wajah, nama sekolah, alamat, dan lokasi adalah informasi pribadi.",
		"Samarkan dengan alat yang tepat: tulisan kecil perlu Pixelate atau Sensor, bukan sekadar Blur.",
		"Hentikan penyebaran foto dan atur privasi albummu.",
	], ending_message)
