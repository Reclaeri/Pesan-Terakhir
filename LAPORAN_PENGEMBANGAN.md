# Laporan Pengembangan Pesan Terakhir

Tanggal: 1 Desember 2026

## Hasil

Project lama dipertahankan dan dikembangkan langsung. Alur Prolog → Level 1–6 → Result → Ending tetap menjadi alur utama.

Fitur yang dipertahankan mencakup smartphone virtual dengan Chat, Browser, Gallery, Contacts, Settings, REPORT, Notes,
notifikasi dinamis, draft dan reaksi chat, browser simulasi, sensor informasi sensitif, papan investigasi, misi sampingan,
save/load, skor, bintang, badge, refleksi, Buku Pembelajaran Digital, dan tiga ending.

## Perubahan yang berhasil dibuat

- AudioManager kini memakai bus `Music` dan `SFX`, looping BGM, fade-in perpindahan musik, volume tersimpan, serta fallback nada sintetis.
- Empat BGM ZIP dipasang sebagai `menu`, `gameplay`, `tense`, dan `ending`.
- Delapan SFX ZIP dipetakan ke seluruh pemanggilan gameplay yang sudah ada: klik, jawaban benar/salah, level selesai,
  buka aplikasi, reward, kirim pesan, dan notifikasi.
- Membuka aplikasi smartphone sekarang memutar SFX buka aplikasi; penyelesaian level memutar SFX level selesai.
- Feedback mini-game menampilkan badge centang/silang dari ZIP.
- Bintang progres memakai gambar golden star dari ZIP.
- Ikon gembok level terkunci dan panel privasi Settings memakai padlock dari ZIP.
- Memperbaiki hasil Level 4: konflik hanya dinyatakan selesai ketika skor puzzle memenuhi syarat; hasil rendah memberi dialog, pelajaran, dan pesan hasil yang jujur.
- Memperbaiki tahap Bu Rani pada Final Mission: minta bantuan = positif, menunda = peringatan, membiarkan = negatif; flag hanya aktif saat benar-benar meminta bantuan.
- Group Mission kini meneruskan tugas Bima ke cerita Level 5 dan percakapan tidak lagi menyatakan kelompok inklusif jika ajakan ke Bima gagal.
- Pilihan percakapan naratif kini dapat selesai dengan konsekuensi baik, netral, atau buruk; latihan mini-game tetap memakai retry.
- Menambahkan aplikasi Jejak Digital, ikon Notes dan Jejak, serta pencatatan keputusan, penyensoran foto, dan pesan yang dihapus.
- SaveManager kini memiliki versi save, migrasi dasar, validasi JSON, default aman, dan file backup.
- HUD hubungan diperluas untuk Naya, Dito, Bima, Caca, dan Bu Rani. Perubahan hubungan sekarang terlihat langsung selama level.
- Result Screen menampilkan keputusan pemain, dampak hubungan, saran saat pilihan masih perlu diperbaiki, dan kemampuan digital utama level.
- Progress bar mini-game Tahan Sebelum Kirim diperbaiki agar selalu bergerak saat tombol ditahan.
- Gambar feedback, bintang, dan gembok dari aset tambahan kembali dipakai pada UI yang relevan.

## Lokasi aset tambahan

| Aset | Lokasi project | Penggunaan |
|---|---|---|
| BGM | `assets/audio/music/*.mp3` | Menu, gameplay, Level 6 tegang, ending |
| SFX | `assets/audio/sfx/*.mp3` | Interaksi UI, mini-game, chat, reward, notifikasi |
| Check/cross | `assets/ui/feedback_badges.png` | Feedback mini-game |
| Golden star | `assets/ui/golden_star.png` | Skor, bintang, reward |
| Padlock | `assets/ui/padlock_security.png` | Level terkunci dan Settings privasi |

## File dibuat/diubah

- Diubah: `scripts/managers/audio_manager.gd`
- Diubah: `scripts/managers/game_manager.gd`
- Diubah: `scripts/ui/ui_kit.gd`
- Diubah: `scripts/minigames/minigame_base.gd`
- Diubah: `scripts/smartphone/settings_app.gd`
- Diubah: `scripts/smartphone/smartphone_controller.gd`
- Diubah: `README.md`
- Dibuat: `LAPORAN_PENGEMBANGAN.md`
- Ditambahkan: 4 BGM, 8 SFX, dan 3 gambar di folder `assets/`

## Bug/keterbatasan

- AudioManager sebelumnya mencari nama file generik sehingga aset ZIP tidak pernah diputar; sudah diperbaiki dengan pemetaan nama.
- UI sebelumnya menggambar bintang dan gembok secara manual; sekarang memakai aset ZIP dengan fallback gambar manual jika resource belum terimpor.
- Validasi `godot --headless --quit` belum dapat dijalankan karena executable Godot tidak tersedia di lingkungan ini. Project tetap perlu dibuka di Godot 4.7 untuk import resource dan pemeriksaan runtime.
- Validasi runtime Godot masih perlu dijalankan di Godot 4.7 karena executable `godot` tidak tersedia di PATH lingkungan kerja ini.
- Validasi headless memakai executable Godot 4.7 yang ditemukan di komputer selesai tanpa error GDScript atau missing resource project. Pesan tentang certificate store, editor settings, dan log `user://` berasal dari pembatasan lingkungan eksekusi, bukan dari resource game.

## Cara menjalankan dan menguji

1. Buka folder project di Godot 4.7 dengan renderer GL Compatibility.
2. Tunggu import `.mp3` dan `.png` selesai.
3. Jalankan F6/F5 dari `scenes/main/main_menu.tscn`.
4. Uji Prolog, buka Chat/Contacts, lanjutkan Level 1, lalu periksa Browser, mini-game, feedback, Settings, dan volume.
5. Untuk memeriksa seluruh alur, selesaikan Level 1–6 dan pastikan Result, save, Buku Digital, dan Ending muncul.
6. Uji tiga hasil Level 4, tiga opsi Bu Rani di Level 6, pembagian peran Bima di Level 5, dan aplikasi Jejak Digital setelah memilih/menghapus pesan.

## Pembaruan Audit dan Perbaikan — 2 Desember 2026

### Perubahan yang berhasil dibuat

- Menambahkan registry `sq_tanda_bahaya` ke `data/side_quests.json` menggunakan `red_flag_tap.tscn` dan `red_flag_l1.json`.
- Menambahkan registry `sq_bima_keluar` dengan referensi `group_rescue.tscn` dalam mode `reference_only`; alur ketikan mengajak Bima kembali tetap dipakai dan scene Group Rescue tidak dijalankan ulang.
- Menambahkan registry `sq_hampir_terkirim` menggunakan `hold_send.tscn`.
- Menambahkan `side_config()` agar Level 2 dan Level 4 mengambil deskripsi, penawaran, scene, dan catatan penyelesaian dari registry JSON.
- Mencegah reward dan catatan misi sampingan diberikan dua kali saat level diulang. Skor misi boleh membaik saat replay tanpa menggandakan poin tanggung jawab.
- Memperbaiki potensi relationship Bima Level 6 yang dihitung dua kali dengan menghapus efek relasi duplikat dari pesan dukungan.
- Menambahkan enam skenario evaluasi akhir offline di `data/final_evaluation.json`, masing-masing dengan tiga pilihan, skor bertingkat, feedback edukatif, dan rekomendasi.
- Menambahkan `data/glossary.json` dan tombol GLOSARIUM di Buku Pembelajaran Digital dengan tujuh istilah ramah anak.
- Menambahkan scene dan script evaluasi akhir. Evaluasi dibuka dari Ending, menampilkan hasil penguasaan materi, materi yang perlu dipelajari, rekomendasi, tombol ulangi, dan tombol menu utama.
- Menyimpan hasil evaluasi akhir di `GameManager` melalui `SaveManager`.
- Memperluas normalisasi `TextCheck` untuk variasi bahasa percakapan dan tetap memberi penilaian parsial berbasis unsur kalimat.
- Menambahkan petunjuk bertahap pada `MissionTracker`; penggunaan 1, 2, atau 3+ petunjuk memberi pengurangan skor ringan, sedangkan jawaban setelah contoh memiliki plafon 80.

### File diubah

- `data/side_quests.json`
- `scripts/managers/game_manager.gd`
- `scripts/levels/level_base.gd`
- `scripts/levels/level_02.gd`
- `scripts/levels/level_04.gd`
- `scripts/levels/level_06.gd`
- `scripts/ui/ending_screen.gd`
- `README.md`
- `LAPORAN_PENGEMBANGAN.md`

### File baru

- `data/final_evaluation.json`
- `data/glossary.json`
- `scripts/ui/final_evaluation.gd`
- `scenes/results/final_evaluation.tscn`

### Hasil pengujian

- Registry side quest: semua ID yang ditawarkan memiliki scene/data yang tersedia.
- `sq_bima_keluar`: dipastikan tidak memanggil ulang `group_rescue.tscn`.
- Evaluasi akhir: 6 skenario, masing-masing 3 pilihan.
- Tidak ada deklarasi `class_name` duplikat.
- Validasi project headless Godot 4.7: exit code 0.
- Validasi scene evaluasi dan Level 1: exit code 0.
- Export HTML5 Web: berhasil, exit code 0.

Pesan tentang root certificate, editor settings, dan log `user://` berasal dari lingkungan headless, bukan error script atau resource project.

## Pembaruan 2 Desember 2026 (sesi master prompt v2)

Baru:
- 6 misi sampingan baru (Link Misterius, Teman yang Tidak Dikenal, Foto Lama yang Tersebar, Kode yang Tidak Boleh Dibagikan, Kata Sandi Rahasia, Jangan Asal Mengirim), terdaftar di `data/side_quests.json` dan ditawarkan di Level 2-6.
- Minigame `password_check` (indikator kekuatan kata sandi).
- Aplikasi smartphone Dokumen (`docs_app`) dan Buku (`book_app`), terbuka bertahap: Buku mulai Level 2, Dokumen mulai Level 5. Dokumen menampilkan hasil pembagian tugas Level 5 dan izin anggota yang bisa diubah.
- Blokir dan Laporkan di profil Contacts; status blokir tersimpan.
- `GameManager.doc_state` dan `blocked` ikut tersimpan di save.

Belum diuji di Godot 4.7 (executable tidak tersedia). Validasi statis: indentasi, kurung, class_name ganda, dan path resource scene: tanpa masalah.

Aset tambahan (2 Desember 2026): ikon aplikasi 3D baru `assets/smartphone/ikon/app_{chat,browser,gallery,contacts,settings,report,docs,book}.png` (256x256, menggantikan ikon lama ~75 px yang buram; file lama tetap ada) dan foto `assets/photos/foto_lama_kelompok.png` untuk misi Foto Lama yang Tersebar.

## Restructure tahap 2 (cabang restructure)
Manager baru: DigitalFootprintManager, ChoiceManager, SceneManager, AppManager, SmartphoneManager, NotificationManager. Smartphone dipecah (home_screen, status_bar, navigation_bar, notification_panel). Splash, Loading, Kredit. Tiga scene ending. Resource karakter. Level 6 memakai Dokumen dan Buku. Detail dan risiko: docs/IMPLEMENTATION_STATUS.md. Belum diuji di Godot.
