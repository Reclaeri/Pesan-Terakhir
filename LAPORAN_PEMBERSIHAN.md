# Laporan pembersihan project

## Bug ikon speaker
Gambar bubble lama (`panel_subtitle.png`) masih memuat megafon di dalamnya, jadi tampil dua megafon
bertumpuk + serpihan oranye di tepi atas. Sekarang bubble narator memakai `panel_subtitle_bersih.png`
(tanpa megafon, tanpa serpihan) dan megafon digambar terpisah. Panah "lanjut" juga tidak lagi kusam
(warnanya dulu dikalikan dua kali).

## Dihapus (116 file termasuk .import/.uid) - lihat DAFTAR_HAPUS.txt
- 9 scene minigame lama + 9 script + 7 data JSON yang tidak dipanggil dari mana pun
  (chat_puzzle, final_mission, group_mission, group_rescue, investigation_board,
  message_classification, privacy_challenge, rewrite_message, workspace).
- 4 script salinan lama di scripts/ui/ (contacts_app, password_check, rewrite_message, type_reply);
  versi yang dipakai ada di scripts/apps/contacts dan scripts/minigames.
- data/banned_words.json (daftar kata kasar sudah ada di profanity_filter.gd).
- Sprite sheet yang sudah dipotong (emoji_sheet, ikon_aplikasi_sheet), 7 ikon lama ikon_*,
  gembok_level.png, 10 aset kit, 2 aset result, 3 avatar bubble, 3 hint, 8 tombol HUD v2 yang tidak dimuat.
- Kode mati: 12 fungsi/konstanta tanpa pemanggil (clear_avoid, phone_card, notif_icon, is_app_unlocked,
  badge_name, count_for_level, risky_count, stop_music, make_privacy_state, clear_effect, konstanta SCREEN,
  LAVENDER, SCENE_SPLASH).

## Sengaja dipertahankan
- assets/branding/logo_pesan_terakhir.png dan assets/ui/logo_pesan_terakhir.png: mungkin dipakai
  project.godot (ikon/splash), file itu tidak ikut diunggah.
- vo_25..vo_33.ogg (voice-over yang menurut docs/VOICE_OVER.md "belum dipasang").
- 6 stiker emoji (03,05,07,10,11,12) yang belum masuk daftar reaksi chat.
- scenes/menu/credits.tscn + SceneManager.go_credits(): layar Kredit ada tapi belum ada tombol yang membukanya.
- tests/logic_smoke.gd, docs/, web/.
