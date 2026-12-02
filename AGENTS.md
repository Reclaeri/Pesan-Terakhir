# AGENTS.md — Pesan Terakhir (Godot 4.7, GL Compatibility)

Game edukasi etika komunikasi digital, anak 10–12 tahun, Bahasa Indonesia, PC, 1920x1080 (16:9).

## Baca (urut)
1. MASTER PROMPT dari pengguna ("MASTER PROMPT — PEMBUATAN GAME PESAN TERAKHIR SAMPAI SIAP DIMAINKAN"): acuan utama.
2. docs/GAMBARAN_GAMEPLAY.md: rincian alur, skor, ending (selaras dengan master prompt).
3. docs/CATATAN_ASSET_UNTUK_CODEX.md: path asset yang BENAR.

## Penyesuaian terhadap master prompt (PENTING)
- Asset SUDAH ada di res://assets/ dengan nama snake_case (mis. characters/raka.png, backgrounds/bg_kamar_raka.png, branding/logo_pesan_terakhir.png, smartphone/frame_smartphone.png). Path ini menggantikan nama file asli di Bagian 15 master prompt. Jangan ekstrak ZIP lama; jangan membuat ulang gambar.
- Emoji dan ikon aplikasi sudah dipotong: assets/emoji/emoji_NN_*.png (12, semua ekspresi Raka) dan assets/smartphone/ikon/ikon_{chat,gallery,browser,contacts,settings,reports}.png. emoji.png bukan grid 4x3 yang rapi, jangan dipotong rata. Sheet asli hanya arsip.
- Area layar frame smartphone (px asli 941x1672): x=108, y=87, w=725, h=1491. UI HP di container clip_contents di bawah frame.
- Folder scenes/, scripts/, data/ dan assets/audio/{music,sfx,voice} sudah disiapkan (.gitkeep boleh dihapus).
- project.godot sudah: viewport 1920x1080, stretch canvas_items, aspect keep. Daftarkan Autoload (GameManager, LevelManager, SaveManager, AudioManager, ScoreManager, AchievementManager, DialogueManager) dan main scene sendiri.
- Belum ada file audio: AudioManager harus aman tanpa file.

## Aturan kerja
- UI native Control/Theme/StyleBoxFlat. Konten level dalam JSON di res://data/.
- Jangan ubah konsep, jangan kurangi level, jangan jadi visual novel biasa.
- Setelah tiap tahap, validasi: godot --headless --quit (cek error GDScript / missing resource).
- Akhiri dengan README.md dan laporan sesuai Bagian 23 master prompt.
