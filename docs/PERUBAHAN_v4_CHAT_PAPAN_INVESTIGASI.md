# Perubahan v4: chat lanjutan, Papan Investigasi, Level 5-6

STATUS PENGUJIAN: belum dijalankan di Godot. Diperiksa statis saja (kurung seimbang, tanpa indentasi
spasi, JSON valid, fungsi yang dipanggil sudah ada). Uji di Godot 4.7 terutama:
- Chat: tahan/klik bubble pesan sendiri (Edit / Hapus) dan pesan teman (reaksi stiker).
- Chat: ketik draft di kolom bawah saat tidak ada pilihan balasan, lalu buka percakapan lain dan kembali.
- Level 5: misi sampingan Komentar yang Mengucilkan.
- Level 6: Papan Investigasi (dua tahap) setelah Hubungkan Bukti.

## Chat (scripts/smartphone/chat_controller.gd, smartphone_controller.gd)
- Status baca: pesan keluar menampilkan "Sudah dibaca" setelah ada balasan dari teman di percakapan itu.
- Reaksi: klik bubble pesan teman, pilih stiker (jempol, cinta, senang, sedih, kaget). Reaksi tampil di bubble.
- Edit pesan sendiri: klik bubble pesanmu, pilih "Edit pesan". Bubble menampilkan "(diedit)".
- Hapus pesan sendiri: teks berubah menjadi "Pesan ini dihapus". Konsekuensi: tercatat sebagai pemisah
  "Raka menghapus sebuah pesan." dan teman bereaksi ("Eh, kok dihapus? Ada apa, Raka?").
- Draft: kolom "Tulis draft (belum dikirim)" muncul saat tidak ada pilihan balasan. Draft disimpan per
  percakapan (`phone.drafts`), ditampilkan di daftar Chat, dan dibersihkan saat level baru dimulai.
  Draft tidak dikirim otomatis.

## Level 5
- Misi sampingan `side_komentar` (Komentar yang Mengucilkan), minigame Cari Kejanggalan.
- Sudut pandang Bima setelah pembagian tugas.

## Level 6
- Papan Investigasi (`investigation_board.gd`): tahap 1 memilih bukti yang kuat (multi-pilih);
  tahap 2 memilih langkah pertama yang tepat. Data: `data/minigames/investigation_board.json`.
- Sudut pandang Bima sebelum misi akhir.
- Notifikasi jejak digital: screenshot masih beredar.
- Skor akhir: 70% misi akhir + 15% Hubungkan Bukti + 15% Papan Investigasi (maks 100).

## Belum dikerjakan
- Misi Kerja Sama (Level 5, minigame kelompok): belum diubah. Indikator beban tugas sudah ada dari versi
  sebelumnya, tetapi visual anggota tanpa tugas belum ditambah.
- Desain ulang Level 2 dan Level 4 secara menyeluruh. Yang ditambahkan: sudut pandang, notifikasi, minigame
  baru, dan misi sampingan. Alur utama belum dirombak.
- Keseimbangan angka (hubungan, skor, durasi tahan, bobot skor Level 6) setelah playtest.
- Pengujian nyata di Godot.

## Pembaruan lanjutan: Misi Kerja Sama (group_mission.gd)
- Chip anggota berwarna merah saat belum punya tugas (label "Belum ada tugas"), hijau saat sudah punya tugas.
- Chip anggota memantul saat diberi tugas.
- Saat pembagian dinyatakan adil, semua tugas memantul sebagai umpan balik positif.
- Belum diuji di Godot. Tugas ini sebelumnya tercatat "belum dikerjakan" dan sekarang sudah selesai secara kode.

## Pemeriksaan statis lintas-file (v6)
- Semua pemanggilan `GameManager.*`, `LevelManager.*`, `SaveManager.*`, `ScoreManager.*`,
  `AchievementManager.*`, `RelationshipManager.*`, `AudioManager.*`, `DialogueManager.*`, `UIKit.*`,
  dan `ConfirmPopup.*` mengarah ke fungsi atau variabel yang ada.
- Semua pemanggilan `phone.*` dari level dan minigame mengarah ke anggota `Smartphone` yang ada.
- Tidak ada deklarasi level atas yang duplikat dan tidak ada `class_name` yang bentrok.
- Ini hanya pemeriksaan statis. Error runtime dan error parse tetap harus dicek di Godot.
