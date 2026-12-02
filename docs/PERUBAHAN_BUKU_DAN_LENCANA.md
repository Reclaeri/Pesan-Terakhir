# Perubahan: Buku Pembelajaran Digital dan nama lencana

STATUS PENGUJIAN: belum dijalankan di Godot. Hanya diperiksa statis (kurung seimbang, indentasi tab, JSON valid).

## Baru
- `scripts/ui/digital_book.gd` (`DigitalBook`): overlay Buku Pembelajaran Digital.
  - Tiga indikator: Literasi Digital (Level 1), Empati Digital (Level 2, 5), Tanggung Jawab Digital (Level 3, 4, 6).
    Nilai = rata-rata skor level yang sudah selesai dan termasuk indikator itu.
  - Rangkuman tiap level yang selesai: masalah, pelajaran, Sudut Pandang Teman, Jejak Digital, pertanyaan.
  - Deretan lencana; lencana yang belum didapat tampil "???".
- Tombol "Buku Digital" di layar Pilih Level.
- `data/reflections.json`: field `perspective` dan `digital_trace` untuk Level 1-6.

## Diubah
- Nama tampilan lencana sesuai master prompt. ID tetap sama agar save lama tetap terbaca:
  - Komunikator Hebat -> Pengendali Emosi
  - Teman Peduli -> Teman Inklusif
  - Warga Digital Bijak -> Pahlawan Digital

## Belum dikerjakan dari master prompt v2
- Aplikasi Notes dan papan investigasi bukti.
- Side quest, notifikasi dinamis, dan chat lanjutan (draft, edit, hapus, reaksi).
- Mini-game baru: Cari Kejanggalan, Hubungkan Bukti, Tahan Sebelum Kirim, Misi Kerja Sama.
- Level 6 sebagai kasus investigasi bertahap.
- Sudut Pandang Teman di dalam alur level (saat ini hanya di Buku).
- Perbandingan foto sebelum dan sesudah sensor di Level 3.
