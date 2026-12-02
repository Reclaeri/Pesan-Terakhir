# Perubahan v5 - Penerapan Konsep Game "Pesan Terakhir"

Belum dijalankan di Godot (tidak tersedia di lingkungan penulisan). Buka project di Godot 4.7, biarkan import selesai,
lalu cek panel Output untuk error GDScript sebelum bermain.

## Mekanik baru
- Ketik pesan sendiri di Chat: `Smartphone.request_typed()` + `TextCheck` (kata kunci, kata terlarang, contoh kalimat setelah 3x gagal). Helper level: `type_loop()`.
- Browser: pencarian kata kunci yang diketik pemain (`typed`, `keywords`, `need`), pemeriksaan alamat situs (`domain_ok`).
- Poin tanggung jawab digital (`GameManager.responsibility_points`), tersimpan di save, tampil di Jejak dan layar hasil.
- HUD: kartu "Tugas Utama" + "Side Mission" (`set_side()`), header pil, palet biru-ungu, tombol kuning.

## Mini-game baru (scripts/minigames/, data/minigames/)
Notification Rush (Prolog), Group Chat Rescue (L2), Privacy Editor (L3 + side), Rewrite the Message (L4),
Collaborative Workspace (L5), Digital Crime Scene (L6), ScamCheck (side L1).

## Alur level
Prolog: ketik balasan Naya, Notification Rush, cari kontak, privasi dasar.
L1: cari dengan kata kunci sendiri, periksa sumber, klarifikasi ketikan; side: hadiah gratis (periksa, blokir, laporkan).
L2: Group Chat Rescue, DM dukungan Bima, ingatkan Dito; side: Bima keluar grup (ajak tanpa memaksa).
L3: foto Caca, Privacy Editor, atur privasi, pesan ke grup; side: foto lain berlokasi.
L4: salah paham DM Dito, Rewrite the Message; side: tahan sebelum kirim.
L5: undang Bima, akses dokumen, bagi tugas, pesan ajakan; side: komentar mengucilkan.
L6: Gallery/Browser/Notes, Digital Crime Scene, hubungi Caca dan Dito, REPORT, amankan akun Bima, dukung Bima, Bu Rani.

## Catatan
- File web export (`Pesan Terakhir.pck/.wasm/.js/.html`) tidak ikut; ekspor ulang dari Godot.
- Folder duplikat `scripts/scripts` dan `scenes/scenes` dihapus karena menyebabkan error "hides a global script class".
- Mini-game lama (message_classification, group_mission, final_mission, dll.) dibiarkan, tidak lagi dipanggil.
