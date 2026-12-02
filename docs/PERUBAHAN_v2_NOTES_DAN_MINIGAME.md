# Perubahan v2: Notes, minigame baru, perbandingan sensor

STATUS PENGUJIAN: belum dijalankan di Godot. Hanya diperiksa statis (kurung seimbang, tanpa indentasi spasi,
JSON valid, fungsi yang dipanggil sudah terdefinisi). Wajib diuji di Godot 4.7: panel Output/Debugger,
home screen dengan 7 ikon, Level 1 dan Level 6, dan Notes.

## Baru
- Aplikasi Notes (`scripts/smartphone/notes_app.gd`, `scenes/smartphone/notes_app.tscn`).
  Catatan terisi otomatis dari temuan penting. Disimpan di `GameManager.notes` dan ikut save/load.
- `GameManager.add_note(level, text, source)`: mencegah catatan duplikat.
- Minigame "Cari Kejanggalan" (`spot_clue.gd`), dipakai di Level 1. Data: `data/minigames/spot_clue_l1.json`.
- Minigame "Hubungkan Bukti" (`link_evidence.gd`), dipakai di Level 6. Data: `data/minigames/link_evidence_l6.json`.
- Perbandingan sebelum dan sesudah sensor di Gallery (Level 3): tombol "Bandingkan sebelum & sesudah sensor".
- Ikon cadangan untuk aplikasi tanpa file ikon (Notes belum punya file PNG, jadi tampil kotak kuning berhuruf "N").

## Diubah
- Home: 7 aplikasi (grid 3 kolom, 3 baris). Kartu jam dipindah ke y=1120 agar tidak bertabrakan.
- Level 1: Cari Kejanggalan sebelum Detektif Fakta; catatan untuk sumber yang salah dipilih.
  Skor: 50% Detektif Fakta + 15% Cari Kejanggalan + 15 (tanpa salah) + 20 (tepat sekali). Maks 100.
- Level 3: catatan investigasi setelah sensor.
- Level 6: Hubungkan Bukti sebelum misi akhir; skor misi akhir = 85% misi akhir + 15% hubungkan bukti.
- Nama lencana (sebelumnya): ID tetap, hanya nama tampilan.

## Belum dikerjakan dari master prompt v2
- Side quest (mengenali tautan mencurigakan, memilih emoji, pesan penipuan, dll).
- Notifikasi dinamis yang memicu kejadian baru.
- Chat lanjutan: draft, edit, hapus pesan dengan konsekuensi, reaksi emoji, indikator sudah dibaca.
- Mini-game "Tahan Sebelum Kirim", "Cocokkan Ekspresi dan Pesan", dan upgrade "Misi Kerja Sama".
- Level 6 sebagai papan investigasi penuh (saat ini tetap alur lama dengan satu tahap tambahan).
- Sudut Pandang Teman dan Jejak Digital di dalam alur level (saat ini hanya di Buku Digital).
- Desain ulang gameplay Level 2, 4, dan 5.
- Pengaturan nilai dan keseimbangan skor setelah playtest.
