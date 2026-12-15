class_name FinalMission
extends MiniGameBase
## MISI AKHIR: enam tahap yang menggabungkan semua pelajaran.

var cfg: Dictionary = {}
var _stage_scores: Array = []
var _mistakes: Array = []


func build() -> void:
	cfg = UIKit.read_json("res://data/minigames/final_mission.json")
	_run()


func _head(n: int, title: String, instr: String) -> void:
	set_header("MISI AKHIR - Tahap %d dari 6: %s" % [n, title], instr)


func _tries_score(tries: int) -> int:
	return maxi(25, 100 - 25 * (tries - 1))


func _run() -> void:
	# Tahap 1: periksa bukti
	var s1: Dictionary = cfg["s1"]
	_head(1, String(s1["title"]), String(s1["instruction"]))
	var r1: Dictionary = await multi_select(String(s1["prompt"]), s1["items"])
	_stage_scores.append(int(r1["score"]))
	_mistakes.append(int(r1["mistakes"]))
	await wait_continue()
	# Tahap 2: pesan yang menyakiti
	var s2: Dictionary = cfg["s2"]
	_head(2, String(s2["title"]), String(s2["instruction"]))
	var r2: Dictionary = await multi_select(String(s2["prompt"]), s2["items"])
	_stage_scores.append(int(r2["score"]))
	_mistakes.append(int(r2["mistakes"]))
	await wait_continue()
	# Tahap 3: lindungi informasi
	var s3: Dictionary = cfg["s3"]
	_head(3, String(s3["title"]), String(s3["instruction"]))
	var r3: Dictionary = await multi_select(String(s3["prompt"]), s3["items"], "Sensor yang dipilih")
	_stage_scores.append(int(r3["score"]))
	_mistakes.append(int(r3["mistakes"]))
	await wait_continue()
	# Tahap 4: susun pesan klarifikasi (3 bagian)
	var s4: Dictionary = cfg["s4"]
	_head(4, String(s4["title"]), String(s4["instruction"]))
	var parts: Array = []
	var extra_tries := 0
	for part in s4["parts"]:
		var r: Dictionary = await single_choice(String(part["prompt"]), part["options"])
		extra_tries += int(r["tries"]) - 1
		parts.append(String(r["option"]["text"]))
		await wait_continue()
	var clar: String = " ".join(parts)
	_stage_scores.append(_tries_score(1 + extra_tries))
	_mistakes.append(extra_tries)
	# Tahap 5: bantu teman yang terdampak
	var s5: Dictionary = cfg["s5"]
	_head(5, String(s5["title"]), String(s5["instruction"]))
	var r5a: Dictionary = await single_choice(String(s5["who_prompt"]), s5["who"])
	await wait_continue()
	var r5b: Dictionary = await single_choice(String(s5["msg_prompt"]), s5["messages"])
	var dm_text: String = String(r5b["option"]["text"])
	var sup_tries: int = int(r5a["tries"]) + int(r5b["tries"]) - 2
	_stage_scores.append(_tries_score(1 + sup_tries))
	_mistakes.append(sup_tries)
	await wait_continue()
	# Tahap 6: minta bantuan Bu Rani
	var s6: Dictionary = cfg["s6"]
	_head(6, String(s6["title"]), String(s6["instruction"]))
	var r6: Dictionary = await single_choice(String(s6["prompt"]), s6["options"], false)
	var asked: bool = bool(r6["option"].get("asks_teacher", false))
	_stage_scores.append(int(r6["option"].get("quality", 50)))
	await wait_continue("Selesai")
	var sum := 0
	for s in _stage_scores:
		sum += int(s)
	var score: int = int(round(float(sum) / float(_stage_scores.size())))
	complete({
		"score": score,
		"stage_scores": _stage_scores,
		"clarification": clar,
		"dm": dm_text,
		"flags": {
			"checked_fake_news": int(_mistakes[0]) <= 1,
			"resolved_conflict": int(_mistakes[1]) <= 1 and int(_mistakes[3]) <= 1,
			"protected_privacy": int(_mistakes[2]) <= 1,
			"supported_friend": int(_mistakes[4]) <= 1,
			"asked_teacher_for_help": asked,
		},
	})
