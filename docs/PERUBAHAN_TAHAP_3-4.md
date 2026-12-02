# Perubahan Tahap 3-4 (refleksi edukasi, sensor foto)

STATUS PENGUJIAN: belum dijalankan di Godot (Godot tidak tersedia di lingkungan pembuatan).
Hanya diperiksa secara statis: kurung seimbang, indentasi tab, fungsi yang dipanggil sudah terdefinisi,
dan `data/reflections.json` valid. Buka project di Godot 4.7, cek panel Output/Debugger, lalu uji manual.

## Baru
- `data/reflections.json`: konten refleksi untuk Level 1-6 (masalah, pertanyaan, tiga pelajaran).
- Refleksi edukasi 5 bagian di layar hasil level (tombol REFLEKSI):
  1. Masalahnya, 2. Yang kamu lakukan (dari riwayat keputusan level itu), 3. Dampaknya (skor dan hubungan),
  4. Pelajaran, 5. Pertanyaan untukmu.
- Fitur sensor di Gallery (Level 3): tombol "Sensor" di samping informasi sensitif (wajah, seragam, latar belakang).
  Informasi yang disensor tampil tersamar dan tetap tersensor saat kembali ke foto yang sama.
- Sinyal `Smartphone.photo_censored(key)` dan state `Smartphone.censored`.

## Diubah
- `scripts/ui/result_screen.gd`: tombol REFLEKSI, panel refleksi `_show_reflection`, tombol dibuat lebih ringkas agar muat.
- `scripts/smartphone/gallery_controller.gd`: baris informasi kini punya tombol Sensor bila `"sensitive": true`.
- `scripts/smartphone/smartphone_controller.gd`: sinyal `photo_censored`, variabel `censored` (direset saat galeri dikonfigurasi).
- `scripts/levels/level_03.gd`: langkah wajib menyensor minimal dua informasi sebelum minigame privasi,
  tugas dan petunjuk untuk langkah itu, dan bonus skor sensor. Total skor tetap maksimal 100.

## Belum dikerjakan (lanjutan Tahap 3-5)
- Gameplay Level 1, 2, 4, 5, 6 belum didesain ulang; mekanik yang ada dipertahankan.
- Ringkasan kemampuan per kategori (Detektif Fakta, dst.) belum tampil sebagai panel terpisah.
- Animasi bintang dan badge sudah ada sebelumnya; belum ditambah lapisan baru.
- Audio: belum ada file audio. Slot dan fallback sudah aman, tetapi musik belum disediakan.
- Pengujian Godot dan pengaturan nilai hubungan setelah playtest.
