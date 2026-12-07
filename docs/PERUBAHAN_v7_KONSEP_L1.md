# Perubahan v7 - Penyesuaian konsep baru: Level 1 (Detektif Fakta)

Belum diuji di Godot (Godot tidak tersedia saat pengerjaan). Pemeriksaan yang dilakukan hanya statis: indentasi tab, keseimbangan kurung, JSON valid.

## Alur Level 1 sekarang
Chat (baca pesan Caca) -> Browser (cari kata kunci, periksa tiap sumber, bandingkan, tandai yang paling tepercaya) -> Chat (ketuk bagian pesan Caca yang janggal) -> Papan Bukti (seret kartu ke 4 kategori) -> Chat (ketik klarifikasi).
Tidak ada lagi kembali ke Home di antara langkah investigasi (Browser -> Chat langsung).

## Fitur baru
- **Penghitung bukti** di layar HP ("Bukti n/7") dengan animasi "+1 Bukti: ...". Dipakai juga nanti di Level 6. API: `Smartphone.start_evidence(total)`, `add_evidence(id, label)`, `clear_evidence()`.
- **Pemeriksaan sumber** di Browser: tiap sumber punya 5 baris (nama sumber, penulis/penerbit, tanggal, alamat situs, isi). Ketuk baris untuk memeriksa; sumber dihitung "sudah diperiksa" setelah 3 baris dibuka dan menambah 1 bukti. Aktif hanya bila data hasil punya `checks` (Level 6 tetap memakai tampilan lama).
- **Bandingkan sumber**: setelah 4 sumber diperiksa, pemain memilih 2 sumber, melihat tabel Jelas/Meragukan berdampingan, lalu memilih yang lebih tepercaya. Jawaban benar = sumber dengan lebih banyak kriteria lolos (5, 3, 1, 0 pada Level 1, jadi tidak ambigu). Butuh 2 perbandingan benar (`compare_need`), baru boleh menandai sumber paling tepercaya.
- **Cari Kejanggalan langsung di pesan**: pesan Caca dirender dengan bagian yang bisa diketuk (RichTextLabel + `[url]`). 3 kejanggalan (kapital/tanda seru, ajakan menyebarkan, tidak ada sumber) + 1 pengecoh pada potongan pesan dan 1 pengecoh "Pengirim: Caca, teman sekelas". Setelah 2 kesalahan, petunjuk muncul. Kejanggalan yang ditemukan menjadi hijau.
- Papan Bukti: minigame `fact_checking` (seret kartu) diganti judul dan instruksinya agar terasa bagian dari penyelidikan.

## Skor Level 1 (maks. 100)
Papan Bukti 40 + kejanggalan 10 + pemeriksaan/perbandingan sumber 20 (dikurangi 3 per perbandingan salah, 4 per tanda sumber salah) + klarifikasi 30.

## File
Baru: `scripts/apps/chat/chat_clue.gd`, `data/minigames/chat_clue_l1.json`.
Diubah: `scripts/levels/level_01.gd`, `scripts/apps/browser/browser_controller.gd`, `scripts/apps/chat/chat_controller.gd`, `scripts/smartphone/smartphone_controller.gd`, `data/minigames/fact_checking.json`.
`spot_clue.gd` dan `spot_clue_l1.json` tidak dipakai Level 1 lagi tetapi dibiarkan.

## Yang perlu dicek saat dibuka di Godot
- Posisi lencana "Bukti n/7" di kanan header aplikasi (x=525, y=70) dan popup "+1 Bukti" tidak menutup tombol.
- Tabel perbandingan 3 kolom muat di lebar 725 px.
- RichTextLabel pada gelembung pesan: lebar, warna hijau `[bgcolor]`, dan ketukan `[url]`.
- Tidak ada error "hides a global script class" (class baru: `ChatClue`).

## Belum dikerjakan (urutan berikutnya sesuai prioritas)
Level 2, Level 6, Level 5, Level 3, Level 4, Prolog, lalu perbaikan global. Keputusan yang sudah disepakati: pilih/susun dulu lalu edit bebas sebelum kirim; penilaian pesan lokal yang lebih ketat (belum diterapkan di Level 1, akan dikerjakan bersama Level 2 dan 4); ekspresi Dito/Bima lewat efek visual.
