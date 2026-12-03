# Struktur Project (setelah restructure tahap 1)

Backup: commit `d92e314` (cabang `main`). Hasil restructure ada di cabang `restructure`.

## scenes/
- `menu/` main_menu, level_select (dulu level_selection), settings_menu
- `smartphone/` smartphone.tscn (dulu smartphone_home)
- `apps/<app>/` chat, browser, gallery, contacts, settings, reports, notes, digital_footprint, documents, digital_book
- `levels/prologue/`, `levels/level_01..06/` (satu folder per level), `levels/level_result.tscn` (dulu results/result_screen)
- `core/` splash_screen, loading_screen
- `endings/` good_ending, neutral_ending, bad_ending (dasar: scripts/endings/ending_screen.gd), final_evaluation
- `menu/` juga berisi credits
- `ui/popups/` confirmation_popup, pause_menu; `ui/dialogue/` dialogue_box
- `minigames/` komponen interaktif yang dipakai level dan side mission (tidak ada di target awal, dipertahankan karena dipakai banyak level)

## scripts/
- `managers/` 14 autoload (lihat docs/IMPLEMENTATION_STATUS.md)
- `core/` splash, loading, character_data (Resource)
- `smartphone/` smartphone_controller, phone_app (kelas dasar)
- `apps/<app>/` script tiap aplikasi
- `levels/` level_base, prologue, level_01..06
- `core/` splash_screen, loading_screen
- `endings/` good_ending, neutral_ending, bad_ending (dasar: scripts/endings/ending_screen.gd), final_evaluation
- `menu/` juga berisi credits
- `ui/`, `minigames/`

## resources/
- `characters/*.tres` data karakter (CharacterData), dimuat DialogueManager

## data/
- `levels/` level_0N.json + reflections.json + glossary.json
- `side_missions/side_missions.json` (dulu side_quests.json)
- `endings/final_evaluation.json`
- `minigames/` data tiap minigame

## Pemetaan lama -> baru
Dihasilkan otomatis oleh skrip migrasi; semua string `res://` ikut ditulis ulang (26 file). Lihat `git diff -M d92e314 restructure --stat`.
