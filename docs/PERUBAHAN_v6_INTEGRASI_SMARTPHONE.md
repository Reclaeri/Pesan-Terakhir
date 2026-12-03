# Perubahan v6 — One Smartphone, One Experience

Branch: `integrasi-smartphone`. Aktivitas level 2–5 kini berjalan di dalam aplikasi smartphone, bukan scene minigame terpisah.

| Level | Sebelum | Sekarang |
|---|---|---|
| 1 | Browser Investigation | tidak diubah |
| 2 | scene `group_rescue` | **Chat**: ketuk pesan teman, pilih *Simpan bukti* / *Laporkan* |
| 3 | scene `privacy_editor` | **Gallery**: pilih alat, ketuk *Samarkan* per informasi, bandingkan sebelum/sesudah, *Simpan foto aman* |
| 4 | scene `rewrite_message` | **Chat**: draf emosional ada di kolom pesan, ada pratinjau, lalu *Kirim* |
| 5 | scene `workspace` | **Dokumen**: undang anggota, atur akses, bagi tugas, *Kirim info tugas* |
| 6 | Investigasi | tidak diubah |

## Mekanisme bersama (Smartphone)
- `pending_activity` + `request_activity(kind, app, thread, cfg, state)` / `finish_activity(result)` / `is_activity(kind)`. Pola sama dengan `request_reply` / `request_typed`.
- Status aktivitas ada di `pending_activity["state"]`, bukan di UI, sehingga aplikasi bisa ditutup dan dibuka berkali-kali tanpa kehilangan progres.
- `PhoneApp.refresh_activity()` (hook baru) dipanggil saat aktivitas mulai/selesai.
- `post()` / `post_seq()` menerima `meta` opsional (mis. `{"rid": "m2"}`); `request_typed()` menerima `extra` opsional (mode `rewrite`).

## File baru
- `scripts/apps/chat/chat_rescue.gd` — aturan Group Rescue (sama dengan minigame lama).
- `scripts/apps/documents/docs_workspace.gd` — aturan Workspace (sama dengan minigame lama).
- `tests/logic_smoke.gd` — smoke test logic murni (belum dijalankan; lihat catatan di file).

## Yang dipertahankan
- Semua scene/script minigame lama tetap ada. `privacy_editor.tscn` masih dipakai misi sampingan `sq_foto_lokasi` dan `sq_foto_lama` (Level 3). `group_rescue.tscn` masih dirujuk `sq_bima_keluar` (mode `reference_only`).
- Format hasil ke level (`score`, `mistakes`, `bima_included`, dst.) tidak berubah, jadi rumus skor, relationship, flag, ending, dan save/load di level tidak disentuh.
- `phone.censored` tetap satu-satunya sumber data sensor foto (nilainya kini id alat, mis. `"sensor"`; semua pemakaian lama memakai `.has(key)`).
- `GameManager.doc_state` tetap format lama dan ikut tersimpan.
- `phone.drafts` dipakai untuk draf Level 4.

## Perubahan perilaku yang disengaja
1. Level 2: pesan biasa "Selamat siang semuanya!" (Naya) dan "Jangan lupa tugas dikumpulkan hari Jumat ya" (Dito) kini ikut muncul di grup sebagai pengecoh, sama seperti pada Group Rescue lama.
2. Level 4: `rewrite_l4.json` — aturan `need: 2` dari 3 kriteria, daftar kata alternatif diperluas, kata terlarang `selalu`/`jelek` diganti frasa yang lebih spesifik (`kamu selalu`, `kamu jelek`, `gambarmu jelek`, `jelek banget`).
3. Level 4: entri jejak digital "Pesan klarifikasi" tetap dicatat sekali oleh level (tidak ada entri ganda).
4. Level 3: tombol *Bandingkan sebelum & sesudah* kini diisi ulang setiap dibuka.

## Belum diuji
Lingkungan kerja tidak memiliki Godot, jadi **tidak ada yang dijalankan**. Lihat `LAPORAN_PENGEMBANGAN.md` / jawaban akhir untuk daftar pengujian manual.
