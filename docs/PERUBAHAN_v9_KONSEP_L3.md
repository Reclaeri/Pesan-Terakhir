# Perubahan v9 - Penyesuaian konsep baru: Level 3 (Privasi Bukan untuk Semua Orang)

Belum diuji di Godot. Pemeriksaan hanya statis (tab, kurung, JSON).

## Koreksi soal judul level
Judul yang tampil di game (`level_manager.gd` dan `data/levels/level_0X.json`) untuk Level 3, 5, dan 6 SUDAH sama dengan konsep; yang lama hanya komentar di kepala file script. Yang benar-benar berbeda adalah Level 1 dan 2, jadi diganti:
- Level 1: "Waspada Berita dan Penipuan Digital" -> **"Berita yang Belum Tentu Benar"**
- Level 2: "Hentikan Perundungan Digital" -> **"Candaan yang Menyakitkan"**

## Alur Level 3 (urutan ideal konsep: Gallery -> Photo Inspection -> Privacy Editor -> hasil foto -> Chat)
Chat (baca) -> Gallery (foto Bima terbuka otomatis) -> **periksa foto** -> **Privacy Editor** -> **sebelum/sesudah** -> 3 keputusan privasi -> Chat (susun pesan, minta hapus) -> Settings (Hanya saya).
Tidak ada lagi langkah paksa kembali ke Home; REPORT menjadi opsional lewat misi sampingan di kartu misi.

## Fitur baru
- **Foto interaktif** (`PhotoCanvas`): wajah Bima, papan nama sekolah, papan alamat, dan label lokasi digambar di foto; tidak ada lagi daftar teks "Informasi dalam foto" untuk foto ini.
- **Photo Inspection**: pemain mengetuk bagian foto; tiap bagian menampilkan penjelasan singkat, bingkai hijau, dan indikator "Belum ketemu / Ditemukan / Terlindungi" (nama bagian disembunyikan "???" sampai ketemu). Mengetuk pohon (bukan info pribadi) dihitung salah dan dijelaskan.
- **Privacy Editor drag and drop** (`ToolChip`): 4 alat (Blur, Pixelate, Sensor, Hapus info) diseret ke bagian foto; alternatif: pilih alat lalu ketuk bagian foto. Foto langsung berubah (efek digambar di atas foto). Alat yang kurang aman (mis. Blur pada tulisan kecil) tetap terlihat tetapi bagian belum terlindungi dan diberi penjelasan. Menyamarkan bagian aman dihitung salah.
- **Before and After**: tombol Sebelum/Sesudah pada foto yang sama, plus ringkasan alat yang dipakai per bagian.
- **Privacy Decision**: 3 pertanyaan berurutan (izin foto, alamat rumah, siapa boleh melihat album), 5 poin per soal bila benar pada percobaan pertama.
- **Pesan grup disusun** dalam 3 langkah (alasan, minta hapus, minta tidak disebarkan) lalu boleh diedit; pemeriksa teks strict.
- Bima memakai efek suasana hati (sedih setelah foto disebar, senang bila pesan bagus).

## Skor Level 3 (maks. 100)
Privacy Editor 45 + keputusan 15 + pesan grup 25 + Settings 10 + laporan REPORT 5.

## File
Baru: `scripts/apps/gallery/photo_canvas.gd`, `tool_chip.gd`, `privacy_logic.gd`.
Diubah: `scripts/apps/gallery/gallery_controller.gd` (foto dengan `regions` memakai layout baru; foto tanpa `regions`, misalnya Level 6, tidak berubah), `scripts/levels/level_03.gd`, `scripts/managers/level_manager.gd`, `data/levels/level_01.json`, `level_02.json`.
`privacy_editor.gd` (minigame lama) tetap dipakai misi sampingan `sq_foto_lokasi` dan `sq_foto_lama`.

## Yang perlu dicek di Godot
- Seret alat dari panel ke bagian foto benar-benar menjatuhkan efek (drag and drop di dalam layar HP).
- Tulisan papan nama/alamat cukup besar di foto 685 x 385 px.
- Indikator 4 kotak di atas umpan balik muat tanpa terpotong.
- Foto kelas (tanpa `regions`) masih tampil seperti sebelumnya.

## Catatan
Settings masih memakai 3 pilihan (Hanya saya / Teman dekat / Semua orang). Toggle geser dengan perubahan visual (konsep Prolog bagian D) akan dikerjakan bersama Prolog.

## Berikutnya
Level 6 -> Level 5 -> Level 4 -> Prolog -> perbaikan global.
