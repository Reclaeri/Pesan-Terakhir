# Perubahan Tahap 2 (smartphone, mission tracker, notifikasi, chat)

STATUS PENGUJIAN: belum dijalankan di Godot. Diperiksa secara statis saja.

Sudah ada sebelumnya (dipertahankan): popup notifikasi + SFX + ketuk menuju aplikasi, lencana pesan belum dibaca
(ikon Chat dan daftar percakapan), avatar, bubble pemain vs NPC, timestamp, transisi geser antaraplikasi.

## Baru	
- `scripts/ui/mission_tracker.gd` (`MissionTracker`): panel misi di HUD level. Menampilkan langkah aktif,
  satu langkah yang baru selesai, dan nomor langkah. Status diperbarui otomatis setiap level memanggil `set_task()`.
  Tombol "Petunjuk" muncul hanya jika ada petunjuk; teks petunjuk baru tampil saat ditekan
  (tanpa hukuman skor). `hints_used` tercatat di `LevelBase.tracker` untuk pemakaian nanti.

## Diubah
- `level_base.gd`: panel misi lama diganti `MissionTracker`; `set_task(text, app_id, hint)`;
  `await_open`, `await_chat`, `await_home` mengisi aplikasi/petunjuk otomatis. Menekan Petunjuk menyalakan sorotan ikon aplikasi.
- `smartphone_controller.gd`: ikon aplikasi yang dibutuhkan kini melompat + penanda "!" kuning (selain cincin berkedip);
  layar utama memudar masuk saat kembali dari aplikasi.
- `chat_controller.gd`: indikator mengetik berupa bubble tiga titik beranimasi; bubble baru membesar dari sisi pengirim;
  pesan keluar berlabel "Terkirim"; pembatas "Pesan baru" saat membuka percakapan yang belum dibaca.

## Belum
- Notifikasi misi baru terpisah dari notifikasi chat, indikator hubungan di HUD, sistem petunjuk per langkah level
  (saat ini petunjuk umum: ikon aplikasi / cara kembali ke layar utama).
- Posisi panel misi (kiri atas, lebih tinggi dari panel lama) perlu dicek agar tidak menutupi karakter.
