# Struktur Project (setelah restructure tahap 1)

Backup: commit `d92e314` (cabang `main`). Hasil restructure ada di cabang `restructure`.

## scenes/
- `menu/` main_menu, level_select (dulu level_selection), settings_menu
- `smartphone/` smartphone.tscn (dulu smartphone_home)
- `apps/<app>/` chat, browser, gallery, contacts, settings, reports, notes, digital_footprint, documents, digital_book
- `levels/prologue/`, `levels/level_01..06/` (satu folder per level), `levels/level_result.tscn` (dulu results/result_screen)
- `endings/` ending_screen, final_evaluation
- `ui/popups/` confirmation_popup, pause_menu; `ui/dialogue/` dialogue_box
- `minigames/` komponen interaktif yang dipakai level dan side mission (tidak ada di target awal, dipertahankan karena dipakai banyak level)

## scripts/
- `managers/` 8 autoload lama (tidak diubah)
- `smartphone/` smartphone_controller, phone_app (kelas dasar)
- `apps/<app>/` script tiap aplikasi
- `levels/` level_base, prologue, level_01..06
- `endings/` ending_screen, final_evaluation
- `ui/`, `minigames/`

## data/
- `levels/` level_0N.json + reflections.json + glossary.json
- `side_missions/side_missions.json` (dulu side_quests.json)
- `endings/final_evaluation.json`
- `minigames/` data tiap minigame

## Pemetaan lama -> baru
Dihasilkan otomatis oleh skrip migrasi; semua string `res://` ikut ditulis ulang (26 file). Lihat `git diff -M d92e314 restructure --stat`.
