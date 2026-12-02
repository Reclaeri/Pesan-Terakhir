# Tambahan untuk Prompt "Pesan Terakhir" — Koreksi Asset

Asset sudah disusun dan DINAMAI ULANG (snake_case, tanpa spasi) sesuai struktur res://assets/. Gunakan path ini, jangan cari nama file lama. Jangan ekstrak ulang ZIP lama.

## Path asset
- characters/: raka, naya, dito, bima, caca, bu_rani (.png, 1024x1536, transparan)
- backgrounds/: bg_menu_utama, bg_sekolah, bg_ruang_kelas, bg_kamar_raka (1672x941)
- branding/: logo_pesan_terakhir.png
- illustrations/: ilustrasi_berita_palsu, ilustrasi_cyberbullying, ilustrasi_privasi, ilustrasi_konflik_chat, ilustrasi_pengucilan, ilustrasi_ending
- smartphone/: frame_smartphone.png (941x1672), wallpaper_smartphone.png

## Frame smartphone
Area layar transparan: x=108, y=87, lebar 725, tinggi 1491 (piksel asli). Buat container layar di rect itu dengan clip_contents=true, letakkan di BAWAH frame (frame di atas, mouse_filter=Ignore). Semua UI HP (home, chat, gallery, dll.) ada di dalam container tersebut.

## Ikon aplikasi (sudah dipotong, tidak perlu AtlasTexture)
smartphone/ikon/: ikon_chat, ikon_gallery, ikon_browser, ikon_contacts, ikon_settings, ikon_reports.
Sheet asli (smartphone/ikon_aplikasi_sheet.png) = grid 3x2, sel 512x512, tidak terpotong.

## Emoji / stiker (PENTING)
emoji.png BUKAN grid 4x3 yang rapi: pemotongan rata akan memotong stiker. Gunakan file yang sudah dipotong di assets/emoji/:
01 senang, 02 sedih, 03 marah, 04 kaget, 05 bingung, 06 tertawa_menunjuk, 07 menangis, 08 jempol, 09 cinta, 10 minta_maaf, 11 melambai, 12 semangat.
Nama file: emoji_NN_nama.png. Semuanya ekspresi karakter Raka (stiker dengan outline putih), bukan emoji generik. Pakai sebagai stiker chat; misalnya Dito memakai "tertawa_menunjuk" (Level 2) dan Raka memakai "marah" (Level 4). Jangan memakai emoji_sheet.png di game (hanya arsip).

## Audio
Belum ada file audio. Buat AudioManager dengan slot kosong yang aman tanpa error (folder assets/audio/{music,sfx,voice}/ sudah ada).

## Catatan lain
- Background dan ilustrasi tidak transparan (RGB): pakai TextureRect, expand_mode=ignore_size, stretch_mode=keep_aspect_covered.
- Aktifkan filter Linear + mipmaps pada karakter/emoji agar halus saat diperkecil.
