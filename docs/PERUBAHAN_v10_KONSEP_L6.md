# Perubahan v10 - Penyesuaian konsep baru: Level 6 (Pesan yang Menyebar)

Belum diuji di Godot. Pemeriksaan hanya statis (tab, kurung, JSON).

## Alur Level 6
Chat (baca) -> **Gallery: periksa screenshot** -> Browser (cari, pilih info relevan) -> Notes -> **Evidence Board + Timeline (seret kartu)** -> **hubungkan jalur penyebaran** -> hubungi Caca dan Dito (pesan disusun) -> **Pusat Laporan bertahap** -> **keamanan akun (sakelar)** -> dukungan untuk Bima (pesan disusun) -> keputusan akhir (Bu Rani).
Kunjungan ke aplikasi Dokumen dan Buku yang tidak ada di konsep dihapus, begitu juga langkah paksa kembali ke Home.

## Fitur baru
- **Screenshot Inspection**: screenshot digambar sebagai foto interaktif (pengirim awal, percakapan terpotong, waktu, data pribadi + 1 pengecoh). Tiap petunjuk yang ketemu menambah penghitung "Bukti n/4" dan memunculkan penjelasan. Memakai ulang `PhotoCanvas` dari Level 3 (aktivitas Gallery baru `inspect`, kind "bubble" dan latar warna ditambahkan).
- **Browser**: setelah membaca tips, pemain memilih informasi yang relevan dari 6 pernyataan (4 benar, 2 pengecoh).
- **Timeline drag and drop** (`DragRow`): kartu kejadian diseret ke posisi yang tepat (tombol Naik/Turun tetap ada).
- **Connect the Evidence**: data `link_evidence_l6.json` kini jalur penyebaran (Caca -> Dito -> grup kelas -> grup lain), bukan lagi daftar ciri screenshot.
- **Stop the Viral Spread**: pesan ke Caca dan Dito disusun 3 langkah (hapus, berhenti menyebarkan, alasan) lalu boleh diedit; setelah itu muncul status tindakan tiap orang (sudah/belum menghapus).
- **Pusat Laporan bertahap** (aktivitas `report` di REPORT): 1) pilih konten, 2) pilih alasan, 3) pilih bukti pendukung (multi-pilih), 4) tinjau dan kirim; status berubah Terkirim -> Sedang ditinjau -> Diproses.
- **Keamanan akun** (aktivitas `security` di Settings) dengan sakelar geser animasi (`ToggleSwitch`, bisa dipakai ulang di Prolog) dan indikator "Sebelum: Rendah" -> tingkat keamanan naik. Dua sakelar berbahaya (bagikan kata sandi, terima akun asing) kembali mati dengan penjelasan.
- **Pesan dukungan untuk Bima** disusun 3 langkah lalu boleh diedit; pemeriksa teks strict.

## Skor Level 6 (maks. 100)
Periksa screenshot 8 + info relevan 4 + Evidence Board/Timeline 20 + jalur penyebaran 5 + hentikan penyebaran 15 + laporan 8 + keamanan akun 10 + dukungan 10 + meminta bantuan Bu Rani 20.

## File
Baru: `scripts/ui/toggle_switch.gd`, `scripts/minigames/drag_row.gd`.
Diubah: `scripts/levels/level_06.gd`, `scripts/apps/gallery/gallery_controller.gd`, `photo_canvas.gd`, `privacy_logic.gd`, `scripts/apps/reports/report_app.gd`, `scripts/apps/settings/settings_app.gd`, `scripts/minigames/crime_scene.gd`, `data/minigames/link_evidence_l6.json`, komentar judul di `level_05.gd`.

## Yang perlu dicek di Godot
- Seret kartu timeline di minigame Crime Scene (lanskap) benar-benar menukar urutan.
- Layout Pusat Laporan (tombol pilihan panjang, status 3 kotak) muat di layar HP.
- Sakelar keamanan: animasi geser, bilah indikator, dan tombol Selesai muncul setelah 3 langkah benar.
- Screenshot di Gallery: teks gelembung terbaca dan 4 petunjuk bisa diketuk.
- `link_evidence.tscn` dipanggil dengan `{"data": ...}`; pastikan jalurnya terhubung sampai selesai.

## Berikutnya
Level 5 -> Level 4 -> Prolog (termasuk toggle Settings) -> perbaikan global.
