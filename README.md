# PESAN TERAKHIR

*Satu pesan bisa mengubah segalanya.*

Game edukasi kewargaan digital untuk anak usia 10-12 tahun (Godot 4.x, GDScript, Bahasa Indonesia, PC/Laptop, 1920x1080).
Pemain menjadi **Raka**, siswa baru di grup chat **KELAS 5 CERIA**, dan memecahkan masalah digital dengan smartphone virtual.

## Cara membuka dan menjalankan
1. Buka Godot 4.x (project dibuat untuk 4.7, renderer GL Compatibility).
2. Import folder ini (`project.godot`) lalu tunggu proses import aset selesai.
3. Tekan F5. Scene utama: `res://scenes/main/main_menu.tscn`.

## Kontrol
- Mouse: klik tombol, kartu, ikon aplikasi, dan bubble pilihan balasan.
- Drag and drop: seret kartu/potongan kata/anggota. Alternatif: klik item lalu klik tujuannya.
- Notes: catatan investigasi terisi otomatis. Buka dari home (ikon kuning N).
- Jejak Digital: buka aplikasi **Jejak** untuk melihat keputusan, tindakan privasi, dan pesan yang dihapus selama permainan.
- Hubungan: panel Hubungan di layar level memperlihatkan perubahan kedekatan Raka dengan Naya, Dito, Bima, Caca, dan Bu Rani.
- Misi sampingan opsional ditawarkan lewat popup (Level 1, 3, dan 5). Misi Level 2 dan 4 memakai alur cerita inline yang sesuai tujuan; hasil semuanya dicatat di Notes.
- Tahan Sebelum Kirim (Level 4): tahan tombol TAHAN UNTUK TENANG sampai bar penuh.
- Chat: klik bubble pesan sendiri untuk Edit atau Hapus; klik bubble teman untuk memberi reaksi stiker. Kolom bawah menyimpan draft.
- Level 6: Papan Investigasi memilih bukti kuat lalu langkah pertama yang tepat.
- Dialog: klik kotak dialog, Spasi, atau Enter. ESC / tombol "Jeda": menu jeda.
- Home smartphone: tombol "Kembali" di aplikasi atau garis di bawah layar HP.

## Alur permainan
Main Menu -> Prolog (tutorial smartphone) -> Pilih Level -> Level 1-6 (intro, dialog, HP, minigame) -> Result Screen -> Ending (Good/Neutral/Bad) -> Hasil Akhir -> Evaluasi Akhir.

Setelah Ending, tombol **EVALUASI AKHIR** membuka enam skenario offline. Setiap skenario memberi feedback edukatif, lalu laporan menampilkan persentase pemahaman, materi yang sudah dikuasai, materi yang perlu dipelajari, dan rekomendasi perilaku digital. Hasil evaluasi tersimpan bersama save game dan dapat diulang dari Ending.

| Level | Tema | Minigame |
|---|---|---|
| Prolog | Pesan Pertama | Tutorial interaktif (Chat, Contacts, notifikasi) |
| 1 | Berita yang Belum Tentu Benar | Detektif Fakta (4 kategori) + Browser |
| 2 | Candaan yang Menyakitkan | Kenali Perasaan dan Pesan (4 kategori) |
| 3 | Foto Tanpa Izin | Penjaga Privasi (3 kategori) + Gallery (sensor info sensitif), Settings, Report |
| 4 | Jari yang Lebih Cepat dari Pikiran | Susun Pesan Bijak (potongan kata, banyak jawaban diterima) |
| 5 | Tidak Ada yang Menjawab | Misi Kelompok (bagi tugas adil) |
| 6 | Pesan Terakhir | Misi Akhir 6 tahap |

Skor tiap level 0-100. Bintang: 1 = selesai, 2 = skor >= 60, 3 = skor >= 85. Badge level didapat dengan skor >= 60;
badge **Pahlawan Digital** (dulu: Warga Digital Bijak) jika semua level selesai dengan minimal 2 bintang.
Validasi pesan ketikan menerima variasi bahasa percakapan dan menilai unsur pesan secara bertahap. Petunjuk tersedia dalam tiga tingkat; penggunaannya dicatat dan hanya mengurangi skor secara ringan.
Ending: **Good** jika rata-rata skor >= 75 dan flag `resolved_conflict` + `asked_teacher_for_help` aktif; **Bad** jika rata-rata < 45; selain itu **Neutral**.
**Buku Digital** (tombol di Pilih Level) merangkum level yang sudah selesai: tiga indikator Literasi, Empati, dan Tanggung Jawab Digital; Sudut Pandang Teman; Jejak Digital; dan lencana.
Setiap level selesai punya **Refleksi** (tombol REFLEKSI di layar hasil): masalah, tindakanmu, dampak, pelajaran, dan satu pertanyaan.
Result Screen juga merangkum keputusanmu, dampak pada hubungan, dan kemampuan digital utama level tersebut.
Ending buruk bukan hukuman: ada refleksi dan tombol memperbaiki keputusan / mengulang level.

## Struktur folder
- `scripts/managers/`: autoload GameManager, LevelManager, SaveManager, AudioManager, ScoreManager, AchievementManager, DialogueManager.
- `scripts/ui/`: UIKit (gaya UI), menu, dialog, popup, jeda, pengaturan, result, ending, stage karakter.
- `scripts/smartphone/`: Smartphone (home + data chat + notifikasi) dan aplikasi Chat, Browser, Gallery, Contacts, Settings, Report.
- `scripts/smartphone/footprint_app.gd`: aplikasi Jejak Digital yang memakai riwayat tindakan nyata pemain.
- `scripts/levels/`: LevelBase, Prologue, Level01-06.
- `scripts/minigames/`: MiniGameBase, CardSort (+ FactChecking, MessageClassification, PrivacyChallenge), ChatPuzzle, GroupMission, FinalMission.
- `scenes/`: scene tiap halaman, aplikasi HP, level, minigame (semua UI dibangun lewat node Control di script).
- `data/levels/`, `data/minigames/`: konten level dan minigame dalam JSON (mudah diedit).
- `data/side_quests.json`: registry ID, trigger, referensi scene, reward, dan status misi sampingan.
- `data/final_evaluation.json`: enam skenario evaluasi akhir beserta skor, feedback, dan rekomendasi.
- `data/glossary.json`: tujuh istilah kewargaan digital dengan penjelasan sederhana.
- `scripts/ui/final_evaluation.gd` + `scenes/results/final_evaluation.tscn`: evaluasi akhir terintegrasi dengan Ending dan save game.
- `assets/`: aset visual (sudah ada), `assets/audio/{music,sfx,voice}` untuk audio.

## Sistem save
File JSON di `user://pesan_terakhir_save.json` (FileAccess + JSON). Menyimpan level terbuka/selesai, level terakhir, skor dan bintang, badge,
flag keputusan, riwayat keputusan, Jejak Digital, pengaturan privasi foto, dan volume. Save otomatis saat prolog dan tiap level selesai.
LANJUTKAN nonaktif jika belum ada save. Reset progres ada di Pengaturan (dengan konfirmasi); volume tetap dipertahankan.
Save tervalidasi dan berversi; salinan sebelumnya disimpan sebagai `user://pesan_terakhir_save.backup.json` sebelum progres ditulis ulang. Hasil evaluasi akhir dan status misi sampingan ikut disimpan.

## Audio
`AudioManager` memakai bus Music dan SFX, fade-in BGM, serta fallback aman saat resource tidak tersedia.
Empat BGM berada di `assets/audio/music/` (`menu`, `gameplay`, `tense`, `ending`) dan delapan SFX berada di `assets/audio/sfx/`.
Volume 0 menghentikan audio aktif; pengaturan volume disimpan.

## Catatan jujur
- Ending Good, Neutral, dan Bad kini memakai ilustrasi berbeda dari aset yang tersedia.
- Validasi headless Godot 4.7 dijalankan pada 2 Desember 2026: project, Level 1, scene evaluasi, registry misi, dan export HTML5 lolos tanpa error GDScript atau missing resource. Uji interaksi visual semua cabang tetap perlu dilakukan di editor.
