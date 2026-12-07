# Level 4 - Jangan Terburu-buru Membalas (disesuaikan dengan konsep)

Ekstrak zip ini di root project (folder `scripts/` dan `data/` akan menimpa file lama), lalu buka project di editor Godot sekali agar class baru `ChatCalm` terdaftar.

## Alur baru (semua di dalam smartphone)
1. **A. Chat Reaction** - ketuk pesan di Chat, pilih "Lihat dampak pesan ini". Penjelasan dampak muncul; ekspresi Dito berubah (senang, bingung, kesal).
2. **B. Emotional Meter** - draf marah ada di kolom pesan (belum terkirim). Bar emosi Raka (Sangat marah / Mulai kesal / Tenang) turun lewat 3 langkah singkat: tarik napas, tunggu, baca ulang.
3. **C. Rewrite the Message** - pemain menulis ulang draf. Penilaian memakai seluruh isi pesan: tiga unsur (maaf, maksud, ajakan), tanpa kata kasar/sindiran, tanda seru maks. 1, dan tidak boleh hanya menempelkan kata "maaf" pada draf lama. Setelah terkirim, pesan awal dan pesan baru tampil berdampingan dengan daftar kriteria SUDAH/BELUM. Reaksi Dito mengikuti kualitas pesan.
4. **D. Hold Send Challenge (misi tambahan)** - pilih draf yang ditahan/diperbaiki, lalu pilih Kirim sekarang / Simpan sebagai draf / Edit kembali untuk tiap draf.

## File
Baru: `scripts/apps/chat/chat_calm.gd`, `data/minigames/{recognize_l4,calm_l4,hold_send_l4}.json`
Diubah: `levels/level_04.gd`, `apps/chat/chat_controller.gd`, `apps/chat/chat_rescue.gd`, `managers/text_check.gd`, `smartphone/smartphone_controller.gd`, `ui/stage.gd` (mood "marah" dan "tenang"), `data/minigames/rewrite_l4.json`, `data/side_missions/side_missions.json`, `data/levels/level_04.json`

Perubahan pada `chat_rescue.gd`, `text_check.gd`, dan `smartphone_controller.gd` bersifat opsional lewat kunci data baru (`target_kind`, `max_exclaim`, `max_similarity`, dst.), jadi Level 2 dan level lain berperilaku seperti sebelumnya.
Scene lama `hold_send.tscn`, `rewrite_message.tscn` tidak dihapus.

## Belum diuji di Godot
Kode ditulis tanpa menjalankan engine. Yang diperiksa: JSON valid, indentasi tab, dan aturan teks Rewrite disimulasikan di Python. Uji manual: alur A-D, tutup-buka Chat saat langkah menenangkan diri, dan Level 2 (tombol "Ini perundungan").
