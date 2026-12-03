class_name SplashScreen
extends Control
## Layar pembuka: logo game, lalu masuk ke Main Menu. Ketuk atau tekan tombol untuk melewati.

var _went := false


func _ready() -> void:
	GameManager.boot_once()
	UIKit.full_rect(self)
	var bg := ColorRect.new()
	bg.color = Color("#DCEBFA")
	UIKit.full_rect(bg)
	add_child(bg)
	var logo: TextureRect = UIKit.kit_rect("logo", Vector2(900, 485))
	logo.position = Vector2(510, 180)
	add_child(logo)
	UIKit.fade_in(logo, 0.9)
	var sub := UIKit.label("Game edukasi literasi digital untuk kelas 4-6 SD", 38, UIKit.BLUE_DARK, HORIZONTAL_ALIGNMENT_CENTER)
	sub.position = Vector2(260, 740)
	sub.size = Vector2(1400, 60)
	add_child(sub)
	UIKit.fade_in(sub, 1.4)
	var hint := UIKit.label("Ketuk layar untuk mulai", 28, Color("#6B7785"), HORIZONTAL_ALIGNMENT_CENTER)
	hint.position = Vector2(260, 960)
	hint.size = Vector2(1400, 44)
	add_child(hint)
	await get_tree().create_timer(2.6).timeout
	_go()


func _unhandled_input(event: InputEvent) -> void:
	if (event is InputEventMouseButton and event.pressed) or (event is InputEventKey and event.pressed):
		_go()


func _go() -> void:
	if _went:
		return
	_went = true
	SceneManager.go_menu()
