# Perubahan v3: misi sampingan, notifikasi dinamis, minigame lanjutan

STATUS PENGUJIAN: belum dijalankan di Godot. Diperiksa statis saja (kurung seimbang, tanpa indentasi spasi,
JSON valid). Uji di Godot 4.7: popup misi sampingan, notifikasi, Tahan Sebelum Kirim (bar harus terisi saat
tombol ditahan), dan Cocokkan Ekspresi di Level 4.

## Baru
- Misi sampingan (opsional), data di `data/side_quests.json`:
  - `side_link` (Level 2): Tautan Hadiah Mencurigakan. Minigame Cari Kejanggalan.
  - `side_otp` (Level 3): Pesan dari Akun Tidak Dikenal. Minigame Cari Kejanggalan.
  - Ditawarkan lewat popup. Jika diterima, hasilnya tersimpan di `GameManager.side_done` dan catatannya masuk Notes.
  - Jumlah misi sampingan selesai tampil di judul Buku Digital.
- Helper di `LevelBase`:
  - `perspective(who, text)`: sudut pandang karakter lain dalam narasi.
  - `event_notify(title, body, app)`: notifikasi kejadian dinamis dari smartphone.
  - `offer_side_quest(id)`: tawaran misi sampingan.
- Minigame "Tahan Sebelum Kirim" (`hold_send.gd`, scene `hold_send.tscn`): tahan tombol 3 detik.
  Melepas tombol membuat bar turun perlahan, tanpa hukuman. Dipakai di Level 4.
- Minigame "Cocokkan Ekspresi dan Pesan": memakai mekanik hubungkan (LinkEvidence) dengan data
  `data/minigames/cocokkan_ekspresi_l4.json`. Dipakai di Level 4.
- Notifikasi kejadian: Level 2 (Naya tentang Bima), Level 3 (foto tersebar lagi, jejak digital).
- Sudut pandang karakter: Level 2 (Bima), Level 4 (Dito).

## Diubah
- `GameManager`: `side_done`, `complete_side()`, ikut di save/load dan reset.
- `level_02.gd`, `level_03.gd`, `level_04.gd`: hook di atas.
- `digital_book.gd`: judul menampilkan jumlah misi sampingan.

## Belum dikerjakan
- Chat lanjutan: draft, edit pesan, hapus pesan dengan konsekuensi, dan reaksi emoji. Chat masih memakai sistem
  balasan dan stiker yang sudah ada.
- Level 6 sebagai papan investigasi penuh. Level 6 masih alur lama dengan Hubungkan Bukti dan notes.
- Desain ulang Level 5 dan misi kelompok (Misi Kerja Sama). Level 5 belum berubah.
- Sudut pandang Teman dan Jejak Digital di Level 5 dan Level 6.
- Side quest kelima dan seterusnya dari daftar master prompt (mis. memperbaiki komentar negatif).
- Keseimbangan angka hubungan, skor, dan durasi tahan setelah playtest.
