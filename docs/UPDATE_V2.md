# Investakidz: Pesan Terakhir — Update V2 (UI/UX visual)

Dikerjakan di atas project yang ada; tidak ada scene, data JSON, aset lama, atau sistem level yang dihapus.
Catatan: `project.godot` dan `resources/characters/*.tres` TIDAK ada di upload, jadi tidak disertakan/diubah.

## File baru
- scripts/ui/v2/asset_lib.gd        : pintu tunggal aset UI v2 (aman bila file belum ada)
- scripts/ui/v2/tutorial_hint.gd    : outline bercahaya + tangan/panah + indikator langkah (1/3)
- scripts/ui/v2/reward_fx.gd        : konfeti, ledakan bintang, badge pop-up
- scripts/ui/v2/globe_icon.gd       : ikon globe (Publik) digambar kode — ganti PNG bila ada
- assets/ui/v2/**                   : 51 PNG hasil potongan sprite sheet (raka, hints, notif, rewards, bubbles, hud)
- docs/UPDATE_V2.md

## File diubah
- scripts/managers/audio_manager.gd  : mute global (bus Music+SFX) terpisah dari slider; play_voice()
- scripts/managers/save_manager.gd   : settings.muted disimpan/dimuat
- scripts/managers/game_manager.gd   : mission_results (set/get_mission_result), reset saat level mulai, ikut save
- scripts/ui/main_menu.gd            : tombol suara memakai AudioManager.toggle_muted()
- scripts/ui/settings_menu.gd        : baris "Bisukan Suara"
- scripts/ui/dialogue_box.gd         : dialog ringkas/adaptif, batas kanan 1030px, ekspresi Raka, mode, avoid()
- scripts/smartphone/home_screen.gd  : highlight_app memakai TutorialHint
- scripts/minigames/notification_rush.gd, data/minigames/notification_rush.json (field tambahan saja)
- scripts/minigames/fact_checking.gd, data/minigames/fact_checking.json (field "source", "instruction_short")
- scripts/levels/level_01.gd         : menyimpan hasil Browser ke GameManager
- scripts/apps/browser/browser_controller.gd : ikon situs + tangan pada kartu pertama yang belum diperiksa
- scripts/apps/settings/settings_app.gd : Publik(globe)/Teman(users)/Hanya saya(lock) + animasi
- scripts/ui/result_screen.gd        : layout baru, badge v2, ikon kemampuan, Raka, piala, konfeti

## Cara memakai fitur baru
- Ekspresi dialog: ["raka", "Yuk, kita bandingkan!", "senang"] atau {"who","text","emo","voice"}
  (ekspresi: senang, terkejut, bingung, jempol, sedih, marah, kaget, khawatir)
- Voice-over: taruh file di assets/audio/voice/<id>.ogg|mp3 lalu tambahkan elemen ke-4 / "voice": "<id>"
- Mode dialog: dlg.set_mode("tutorial"|"feedback"|"normal"); dlg.avoid([Rect2(...)])
- Petunjuk: TutorialHint.show_on(self, kontrol, {"style":"hand","step":1,"total":3})
- Hasil antar misi: GameManager.set_mission_result(level,"id",{...}) / get_mission_result(level,"id")

## Belum / keterbatasan
- Tidak ada voice-over (file belum ada). Subtitle tetap tampil.
- Globe dibuat dengan kode (belum ada PNG). Ikon "users" (ic_teman) membawa lencana "3" dari sprite sheet.
- Mode dialog tutorial/feedback tersedia tetapi belum dipasang di tiap level.
- Hasil misi hanya disambungkan Browser -> Papan Bukti (Level 1). Pasangan misi lain belum diaudit.
- Uji resolusi selain 1920x1080 belum dilakukan.
