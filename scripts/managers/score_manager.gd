extends Node
## Skor (0-100) dan bintang (maks 3) tiap level.

var scores: Dictionary = {}  # int level -> int skor terbaik
var stars: Dictionary = {}   # int level -> int bintang terbaik


func reset() -> void:
	scores = {}
	stars = {}


func stars_for(score: int) -> int:
	if score >= 85:
		return 3
	if score >= 60:
		return 2
	return 1


func record(level: int, score: int) -> int:
	score = clampi(score, 0, 100)
	var s: int = stars_for(score)
	scores[level] = maxi(int(scores.get(level, 0)), score)
	stars[level] = maxi(int(stars.get(level, 0)), s)
	return s


func score_of(level: int) -> int:
	return int(scores.get(level, 0))


func stars_of(level: int) -> int:
	return int(stars.get(level, 0))


func total_score() -> int:
	var t := 0
	for k in scores:
		t += int(scores[k])
	return t


func total_stars() -> int:
	var t := 0
	for k in stars:
		t += int(stars[k])
	return t


func average_score() -> float:
	var n: int = LevelManager.LEVELS.size()
	return float(total_score()) / float(n)


func to_dict() -> Dictionary:
	var s := {}
	var st := {}
	for k in scores:
		s[str(k)] = scores[k]
	for k in stars:
		st[str(k)] = stars[k]
	return {"scores": s, "stars": st}


func from_dict(d: Dictionary) -> void:
	reset()
	var s: Dictionary = d.get("scores", {})
	var st: Dictionary = d.get("stars", {})
	for k in s:
		scores[int(k)] = int(s[k])
	for k in st:
		stars[int(k)] = int(st[k])
