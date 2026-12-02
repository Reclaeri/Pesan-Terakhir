# Perubahan Tahap 1 (flag, konsekuensi, hubungan karakter, ending)

STATUS PENGUJIAN: belum dijalankan di Godot. Kode ditulis dan diperiksa secara statis saja.
Buka project di Godot 4.7, lihat panel Output/Debugger, lalu uji manual.

## Baru
- `scripts/managers/relationship_manager.gd` (autoload `RelationshipManager`): hubungan Naya, Dito, Bima, Caca.
  Nilai awal 50, dihitung dari ledger per level sehingga mengulang level tidak menumpuk efek lama.
  Label: Sangat akrab / Akrab / Biasa / Agak jauh / Perlu didekati.

## Diubah
- `project.godot`: daftar autoload RelationshipManager.
- `game_manager.gd`: flag tambahan (EXTRA_FLAGS), `reset_level_flags`, `apply_effects`
  (opsi pilihan boleh membawa `"flag"` dan `"rel"`), baris hubungan di ringkasan level,
  `ending_kind()` kini memakai skor + hubungan + jumlah flag kunci.
- `save_manager.gd`: hubungan ikut Save/Load/Reset (save lama tetap bisa dimuat).
- `level_base.gd`: reset flag per level lewat `reset_level_flags`; `reply_loop` menerapkan efek pilihan.
- `level_01..06.gd`: flag tidak lagi aktif otomatis; aktif saat tindakan terjadi.
  - L1: `checked_fake_news` saat memilih sumber resmi; `shared_unverified` jika ikut menyebar.
  - L2: `helped_bima` saat menghibur Bima; `reminded_dito`, `laughed_at_bima`, `belittled_bima`, `insulted_dito`.
  - L3: `protected_privacy` saat meminta grup menghapus foto; `joked_about_photo`, `left_photo_saved`.
  - L4: `sent_angry_sticker`; `resolved_conflict` tetap bersyarat skor >= 60.
  - L5: `supported_friend` saat mengajak Bima; `half_hearted_invite`, `refused_bima`; narasi Bima berubah jika hubungan rendah.
  - L6: hubungan berubah sesuai hasil misi akhir.
- `ending_screen.gd`: baris penutup bergantung flag/hubungan, status hubungan di hasil akhir.

## Ending (aturan baru)
- Good: rata-rata skor >= 75, rata-rata hubungan >= 60, >= 5 dari 6 flag kunci, plus `resolved_conflict` dan `asked_teacher_for_help`.
- Bad: rata-rata skor < 45, atau rata-rata hubungan < 35, atau <= 2 flag kunci.
- Selain itu: Neutral.

## Belum dikerjakan (Tahap 2-5)
Smartphone (notifikasi, mission tracker, petunjuk), indikator hubungan di HUD, gameplay baru tiap level,
animasi, refleksi 5 bagian, reward, audio. Titik angka (+/- hubungan) perlu disetel setelah playtest.
