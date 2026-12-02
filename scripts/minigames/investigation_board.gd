class_name InvestigationBoard
extends MiniGameBase
## Papan Investigasi (Level 6): pilih bukti yang kuat, lalu tentukan langkah pertama yang tepat.
## Dua tahap memakai helper MiniGameBase (multi_select dan single_choice). Data dari JSON.

var cfg: Dictionary = {}


func build() -> void:
	cfg = UIKit.read_json("res://data/minigames/investigation_board.json")
	set_header(String(cfg.get("title", "Papan Investigasi")), String(cfg.get("instruction", "")))
	_run()


func _run() -> void:
	var s1: Dictionary = cfg.get("stage1", {})
	var r1: Dictionary = await multi_select(String(s1.get("prompt", "")), s1.get("items", []), "Periksa bukti")
	var score1: int = int(r1.get("score", 0))
	await wait_continue()

	var s2: Dictionary = cfg.get("stage2", {})
	var r2: Dictionary = await single_choice(String(s2.get("prompt", "")), s2.get("options", []), true)
	var score2: int = 100 if int(r2.get("tries", 1)) == 1 else 70
	await wait_continue()

	complete({"score": int(round((score1 + score2) / 2.0)), "stage1": score1, "stage2": score2})
