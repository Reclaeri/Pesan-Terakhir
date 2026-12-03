# Alur Gameplay (kondisi saat ini)
Main Menu -> New Game / Continue -> Prolog -> Level Select -> Level 1..6 -> Result Screen -> (level berikutnya) -> Ending -> Evaluasi Akhir -> Menu.
Pause menu tersedia di level. Side mission ditawarkan lewat popup di akhir bagian level (Level 1-6, 13 misi di `data/side_missions/side_missions.json`).
Ending (good/neutral/bad) dihitung dari rata-rata skor, rata-rata hubungan karakter, jumlah flag keputusan, dan flag resolved_conflict + asked_teacher_for_help (`GameManager.ending_kind`).
Alur kini diawali Splash Screen dan Level dimuat lewat Loading Screen. Kredit dibuka dari Main Menu. Belum ada layar Final Decision terpisah (keputusan akhir ada di dalam Level 6).
