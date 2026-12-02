# PESAN TERAKHIR — Gambaran Gameplay (selaras dengan MASTER PROMPT)

Master prompt ("MASTER PROMPT — PEMBUATAN GAME PESAN TERAKHIR SAMPAI SIAP DIMAINKAN") adalah acuan utama. Dokumen ini hanya merinci apa yang dilakukan pemain di tiap bagian, dan mengisi hal yang tidak diatur prompt (skor, ambang ending, contoh konten). Jika bertentangan, master prompt menang.

## 1. Alur global
Main Menu → (MULAI) Prolog "Pesan Pertama" (kamar Raka) → Level Selection (Level 1 terbuka setelah prolog selesai) → Level → Result Screen → level berikutnya terbuka → Level 6 → Ending → Result.
Pause menu tersedia saat bermain (Lanjutkan, Pengaturan, Ulangi level, Menu utama + konfirmasi).
LANJUTKAN nonaktif jika belum ada save.

Pola tiap level: Intro cerita + tujuan belajar → notifikasi masuk di smartphone → Chat → aplikasi relevan → minigame → kirim pesan di Chat → Result Screen.

Aturan umum:
- Tidak ada game over. Salah = penjelasan edukatif dan boleh coba lagi (skor berkurang sedikit).
- Skor level 0–100. Bintang: 1 = selesai, 2 = skor ≥ 60, 3 = skor ≥ 85.
- Pesan NPC muncul bertahap (typing indicator → bubble → notifikasi). Penilaian hanya soal keterampilan digital, bukan baik/buruk anak.
- Smartphone: aplikasi Chat, Gallery, Browser, Contacts, Settings, Report (nama aplikasi di UI: REPORT).

## 2. Prolog — Pesan Pertama (kamar Raka)
Latar bg_kamar_raka, Raka (dan Bu Rani bila perlu di narasi). Tutorial wajib interaktif: 1) lihat smartphone di meja, ketuk untuk membuka 2) buka Chat 3) baca pesan dari teman-teman (scroll) 4) buka Contacts 5) pelajari notifikasi dan cara membaca pesan (tutup app, notif baru muncul) 6) masalah pertama muncul (pesan Caca tentang libur sekolah) → Level 1 terbuka.

## 3. Level 1 — Berita yang Belum Tentu Benar (Detektif Fakta)
Latar ruang kelas. Flag: checked_fake_news.
1. Terima pesan Caca ("Sekolah libur beberapa hari!"). 2. Buka Browser: halaman pencarian → hasil pencarian (beberapa sumber) → buka tiap sumber, lihat nama sumber, tanggal terbit, isi. 3. Minigame: kartu informasi (±8) diseret/dipilih ke 4 kategori: Informasi resmi · Sumber tidak jelas · Kedaluwarsa · Belum terverifikasi. Salah = penjelasan. 4. Pilih sumber paling tepercaya (situs/papan pengumuman resmi sekolah). 5. Kembali ke Chat, kirim klarifikasi dari opsi/potongan kalimat yang tepat.
Skor: kartu benar 60 + sumber tepercaya 15 + klarifikasi 25. Badge Detektif Fakta.

## 4. Level 2 — Candaan yang Menyakitkan (Kenali Perasaan dan Pesan)
Flag: helped_bima.
1. Baca percakapan grup, perhatikan respons Bima. 2. Kartu pesan (±8–10) diseret ke: Pesan positif · Candaan wajar · Candaan menyakiti · Hinaan, feedback tiap kartu. 3. Bantu Bima: kirim pesan dukungan (chat pribadi via Contacts). 4. Ingatkan Dito dengan sopan di grup. Opsi buruk (ikut tertawa/abaikan) memberi penjelasan dampaknya.
Badge Sahabat Digital.

## 5. Level 3 — Foto Tanpa Izin (Penjaga Privasi)
Latar kamar Raka. Flag: protected_privacy.
1. Terima kabar foto Bima di grup. 2. Buka Gallery, lihat foto + info (lokasi, waktu, seragam/nama sekolah, wajah, alamat latar, dll.). 3. Minigame: kartu informasi diseret ke: Boleh dibagikan dengan izin · Informasi pribadi · Informasi sensitif yang tidak boleh disebarkan sembarangan. 4. Pilih tindakan melindungi Bima (minta hapus, jangan teruskan, laporkan di Report); opsi toggle privasi di Settings (siapa boleh melihat). 5. Kirim pesan ke grup agar foto tidak disebar.
Badge Penjaga Privasi.

## 6. Level 4 — Jari yang Lebih Cepat dari Pikiran (Susun Pesan Bijak)
Latar kamar Raka. Flag: resolved_conflict.
Dito salah paham pesan Raka tentang tugas lalu menyalahkannya di grup. 1. Baca percakapan, lihat meter emosi Raka (opsi "tarik napas dulu" menurunkan meter, bonus). 2. Beberapa soal penyusunan kalimat (drag potongan kata), mis. potongan: Aku, rasa, kita, perlu, membicarakan, ini, baik-baik (+ pengecoh kasar/menyalahkan). Beberapa susunan diterima; nilai kesopanan + kejelasan. 3. Kirim; reaksi Dito berubah sesuai kualitas.
Badge Pengendali Emosi (dulu: Komunikator Hebat).

## 7. Level 5 — Tidak Ada yang Menjawab (Misi Kelompok)
Latar ruang kelas. Flag: supported_friend.
1. Baca percakapan kelompok, lihat Bima sendirian. 2. Drag nama anggota ke tugas. Validasi: semua anggota dapat peran, tidak ada yang sengaja ditinggalkan, pembagian masuk akal (kemampuan cocok = bonus). 3. Kirim pesan ajakan ke Bima.
Badge Teman Inklusif (dulu: Teman Peduli).

## 8. Level 6 — Pesan Terakhir (Final Mission)
Semua karakter, BGM tegang. Screenshot percakapan pribadi tersebar. Tahap interaktif berurutan di smartphone:
1) Periksa informasi/bukti (Browser/Gallery: pengirim, waktu, terpotong/diedit) 2) Tandai pesan menyakiti di grup 3) Lindungi informasi pribadi (sensor bagian sensitif, atur privasi) 4) Susun pesan klarifikasi 5) Bantu teman terdampak (pilih penerima di Contacts, kirim pesan) 6) Putuskan meminta bantuan Bu Rani (tepat jika sudah mencoba sendiri dan masalah belum selesai; terlalu dini/tidak sama sekali = nilai lebih rendah, bukan gagal).
Flag: asked_teacher_for_help, resolved_conflict, supported_friend, protected_privacy, checked_fake_news. Badge Pahlawan Digital (dulu: Warga Digital Bijak) (semua level selesai dengan ≥ 2 bintang).

## 9. Ending
Total = rata-rata skor 6 level + status flag.
- Good "Satu Grup, Satu Keluarga": total ≥ 75 dan resolved_conflict + asked_teacher_for_help aktif (ilustrasi_ending).
- Neutral "Pesan yang Terabaikan": total 45–74 atau sebagian flag.
- Bad "Grup yang Terpecah": total < 45. Beri refleksi + tombol ulangi level/perbaiki keputusan; nada suportif, bukan hukuman.

## 10. Result Screen (tiap level)
Judul, pesan keberhasilan, skor, bintang, badge baru, ringkasan pembelajaran, tombol ULANGI · LANJUTKAN · MENU LEVEL. Auto-save setelah level selesai.

## 11. Data
Konten level (kartu, pesan, item privasi, potongan kata, tugas) di res://data/levels/, res://data/minigames/, res://data/dialogue/ (JSON). Minigame membaca dari data.

## 12. Pengerjaan
Ikuti Tahap 1–10 di master prompt. Jangan berhenti sebelum alur lengkap Prolog → Level 1–6 → Ending dapat dimainkan.
