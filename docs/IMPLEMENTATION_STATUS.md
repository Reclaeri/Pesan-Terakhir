# Status Implementasi

Catatan jujur: seluruh perubahan di bawah ditulis tanpa bisa menjalankan Godot, jadi BELUM TERUJI. Pemeriksaan yang lolos hanya statis (path resource, bracket, indentasi, class_name ganda, JSON, referensi lama).

## Arsitektur (cabang `restructure`)
Autoload, urutan penting (yang dipakai GameManager._ready harus lebih dulu):
1. DigitalFootprintManager: jejak digital (dulu di GameManager)
2. ChoiceManager: riwayat keputusan + efek pilihan (dulu di GameManager)
3. SceneManager: transisi, layar loading, daftar scene, pemilihan scene ending (dulu di GameManager)
4. GameManager (state alur game), LevelManager, SaveManager, AudioManager, ScoreManager, AchievementManager, DialogueManager (kini memuat resources/characters/*.tres), RelationshipManager
5. AppManager: daftar aplikasi, ikon, aturan unlock
6. SmartphoneManager: ponsel aktif, jam, baterai, riwayat aplikasi
7. NotificationManager: semua notifikasi, riwayat, penanda belum dibaca

## Smartphone
Dipecah menjadi scene: smartphone.tscn (controller), home_screen, status_bar, navigation_bar, notification_panel. Fitur baru: ketuk status bar membuka panel notifikasi; tombol riwayat aplikasi di bilah bawah; animasi menutup aplikasi; baterai turun pelan.

## Alur
Splash -> Main Menu (+ Kredit) -> Prolog -> Level Select -> Loading -> Level 1..6 -> Result -> Ending (good/neutral/bad, tiga scene) -> Evaluasi -> Menu.
Level 6 kini memakai Dokumen dan Buku.

## Dari sesi sebelumnya
13 side mission, aplikasi Dokumen dan Buku, blokir/laporkan, ikon baru.

## Sengaja tidak dibuat
- Folder `scenes/side_missions/mission_01..07`: side mission berbasis data (`data/side_missions/`) memakai scene `scenes/minigames/`; folder kosong tidak dibuat.
- `scenes/core/main.tscn`: Splash adalah scene utama.
- `resources/dialogue|levels|apps|missions|audio|themes`: data tersebut tetap di JSON/kode dan belum dipindah ke Resource; hanya `resources/characters` yang dipakai.
- Pemindahan assets ke assets/icons dan assets/fonts: tidak dilakukan (file .import dan cache Godot ikut terpengaruh).
- Level_select tidak punya scene terpisah dari script `level_selection.gd` (hanya diganti nama scene).

## Risiko yang perlu dicek saat dibuka di Godot
- Peringatan UID setelah banyak file pindah.
- Ikon dan foto baru perlu diimpor.
- Tata letak 10 ikon di home screen dan posisi bilah navigasi.
- Posisi area sensor di misi Foto Lama.
- Layar loading: scene tujuan dimuat dua kali (cache), seharusnya cepat.
