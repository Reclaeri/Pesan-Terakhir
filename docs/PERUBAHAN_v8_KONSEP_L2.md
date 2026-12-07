# Perubahan v8 - Penyesuaian konsep baru: Level 2 (Candaan yang Menyakitkan)

Belum diuji di Godot. Pemeriksaan hanya statis (tab, kurung, JSON).

## Urutan cerita (sesuai konsep)
Candaan Dito -> Caca ikut tertawa -> Naya menegur -> **pemain menandai pesan perundungan** -> Bima keluar grup (SEBELUM ada permintaan maaf) ->
simpan bukti + laporkan -> dukung Bima lewat Contacts (pesan disusun 3 langkah, lalu boleh diedit) -> ingatkan Dito (pilih respons, boleh tambah penjelasan) ->
Dito dan Caca minta maaf -> Bima menerima tetapi masih butuh waktu -> **misi utama**: ajak Bima kembali tanpa memaksa.

## Fitur baru
- **Kenali perundungan** (mode `recognize` pada aktivitas rescue di Chat): ketuk pesan lalu pilih "Ini perundungan". Pesan yang benar menampilkan dampaknya pada Bima; pesan Naya/Bima/biasa dijelaskan kenapa bukan perundungan. Data: `data/minigames/recognize_l2.json`.
- **Ekspresi karakter tanpa gambar baru** (`Stage.set_mood`): gelembung emosi (Sedih, Malu, Kesal, Bingung, Senang, Tertawa), warna, getaran/turun sedikit. Bima berubah saat pesan m2/m3 ditandai; Dito tertawa lalu malu setelah minta maaf. Dipakai ulang di Level 4.
- **Simpan bukti** memakai penghitung "Bukti n/2" + animasi "+1 Bukti" dari Level 1.
- **Susun pesan dukungan** (`compose` pada `request_typed`): 3 langkah (akui perasaan, tunjukkan dukungan, tawarkan bantuan), tiap langkah ada pilihan benar dan yang kurang tepat (dengan penjelasan). Setelah tersusun, pesan masuk kolom dan boleh diedit sebelum Kirim. Kesalahan memilih mengurangi skor 10 per kesalahan.
- **Menegur Dito**: tiga pilihan respons (dua salah bisa diulang dengan reaksi karakter dan efek hubungan), lalu opsi menambah penjelasan sendiri (+5 skor bila bagus).
- **Pemeriksa teks strict** (`TextCheck`, aturan `"strict": true`): minimal `min_words` kata, tidak mengulang kata yang sama, tidak huruf besar semua, kata kunci yang disangkal ("tidak minta maaf") tidak dihitung, dan kata terlarang yang disangkal ("tidak harus") tidak dianggap pelanggaran. Kata kunci aturan kini juga dinormalkan (nggak = tidak, cek = periksa) sehingga lebih toleran. Aturan lama tanpa `strict` tetap bekerja seperti sebelumnya (kecuali normalisasi kata kunci tadi).
- `sq_bima_keluar` dihapus dari `side_missions.json` (kini 12 misi sampingan) karena menjadi misi utama Level 2.

## Skor Level 2 (maks. 100)
Mengenali 10 + bukti 25 + dukungan 20 + menegur Dito 25 + ajakan 20 (+5 bila memberi penjelasan sendiri, dibatasi 100).

## File
Baru: `data/minigames/recognize_l2.json`.
Diubah: `scripts/levels/level_02.gd`, `level_base.gd` (type_loop menerima `extra`), `scripts/apps/chat/chat_controller.gd`, `chat_rescue.gd`, `scripts/smartphone/smartphone_controller.gd`, `scripts/ui/stage.gd`, `scripts/managers/text_check.gd`, `data/side_missions/side_missions.json`.

## Yang perlu dicek di Godot
- Gelembung emosi di atas kepala Bima/Dito (posisi x = posisi karakter + 190, y = 205) tidak menutup wajah.
- Panel susun pesan di Chat muat di layar HP dan tombol Kirim aktif setelah 3 langkah.
- Setelah "Bima keluar dari grup", pesan lama tetap bisa diketuk untuk Simpan bukti/Laporkan.
- Level 1 memakai pemeriksa teks yang sama (belum strict), jadi perilakunya hampir tidak berubah.

## Berikutnya
Level 6 -> Level 5 -> Level 3 -> Level 4 -> Prolog -> perbaikan global.
