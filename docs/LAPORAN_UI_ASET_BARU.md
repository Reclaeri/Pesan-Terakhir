# Laporan Implementasi UI (InvestaKidz: Pesan Terakhir)

Belum diuji di Godot (tidak tersedia saat pengerjaan). Buka project, tunggu import aset di `assets/ui/kit/`, lalu cek panel Output.

## Aset (dipotong dari 2 asset sheet, alpha channel asli, tanpa background)
Folder `assets/ui/kit/`: logo, trophy, medal, star, lock, check, cross, ic_home/pause/play/refresh/gear/sound/music/fullscreen,
slogan, awan, school_strip, level_1..6 (ilustrasi dari kartu level), ikon aplikasi HP (chat, gallery, browser, contacts, settings,
report, notes, jejak), panah, buku, trofi, dll.
Tidak ada aset tombol/panel polos di sheet, jadi dibuat `skin_*.png` (glossy 9-slice, gaya sama) agar teks tetap berupa Label Godot.
Karakter pada sheet TIDAK dipakai: karakter lama di game dipertahankan.

## File yang diubah
ui_kit.gd (skin_box, kit, kit_rect, icon_button, icon_text_button, header_pill), main_menu.gd, level_selection.gd, pause_menu.gd,
settings_menu.gd (HSlider berkonsep kuning + knob), level_base.gd (tombol Jeda berikon), confirmation_popup.gd, minigame_base.gd,
result_screen.gd, ending_screen.gd, digital_book.gd, smartphone_controller.gd (ikon aplikasi baru), mission_tracker.gd.

## Dipertahankan
Semua signal, navigasi, save/load, audio, dan alur level tidak diubah; hanya tampilan.

## Belum dipakai / catatan
Sheet: asset karakter, ransel, laptop, tanaman, megafon, awan, bar progres bawaan, panel bawaan bertulisan (Jeda/Pengaturan/Pilihan Level)
tidak dipakai karena teksnya sudah menyatu dengan gambar. Resolusi sheet rendah (logo 612 px), sehingga logo diperbesar ±1,5x.
