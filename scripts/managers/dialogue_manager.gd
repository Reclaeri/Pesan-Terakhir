extends Node
## Data karakter + pemutar dialog NPC.

## Data bawaan (cadangan) jika file resources/characters/<kunci>.tres tidak ada.
const DEFAULT_CHARS := {
	"raka": {"name": "Raka", "color": Color("#2F6DB5"), "cx": 490},
	"naya": {"name": "Naya", "color": Color("#E8638B"), "cx": 485},
	"dito": {"name": "Dito", "color": Color("#E08A00"), "cx": 460},
	"bima": {"name": "Bima", "color": Color("#6A55C7"), "cx": 474},
	"caca": {"name": "Caca", "color": Color("#2FA37A"), "cx": 527},
	"bu_rani": {"name": "Bu Rani", "color": Color("#3B6FB6"), "cx": 562},
	"narator": {"name": "", "color": Color("#23395B"), "cx": 0},
	"sistem": {"name": "", "color": Color("#23395B"), "cx": 0},
}
const PLAYER_KEYS := ["raka", "naya", "dito", "bima", "caca", "bu_rani"]

## Data aktif: dimuat dari resources/characters/*.tres, jatuh ke DEFAULT_CHARS bila file tidak ada.
var CHARS: Dictionary = {}


func _ready() -> void:
	CHARS = DEFAULT_CHARS.duplicate(true)
	for key in DEFAULT_CHARS:
		var path := "res://resources/characters/%s.tres" % String(key)
		if not ResourceLoader.exists(path):
			continue
		var cd := load(path) as CharacterData
		if cd == null:
			continue
		CHARS[key] = {"name": cd.display_name, "color": cd.color, "cx": cd.avatar_center_x, "role": cd.role}


func role_of(key: String) -> String:
	return String(CHARS[key].get("role", "")) if CHARS.has(key) else ""


func name_of(key: String) -> String:
	if key == "kamu":
		return "Raka"
	return String(CHARS[key]["name"]) if CHARS.has(key) else key


func color_of(key: String) -> Color:
	return CHARS[key]["color"] if CHARS.has(key) else Color("#23395B")


func tex_path(key: String) -> String:
	return "res://assets/characters/%s.png" % key


func avatar_texture(key: String) -> Texture2D:
	if not CHARS.has(key) or int(CHARS[key]["cx"]) == 0:
		return null
	var base: Texture2D = UIKit.load_tex(tex_path(key))
	if base == null:
		return null
	var a := AtlasTexture.new()
	a.atlas = base
	var cx: int = int(CHARS[key]["cx"])
	a.region = Rect2(cx - 230, 0, 460, 460)
	return a


## Memutar dialog di dalam `host` (Control). lines: [[who, text], ...] atau [{"who":..,"text":..}]
func play(host: Control, lines: Array, stage: Node = null) -> void:
	var scene: PackedScene = load("res://scenes/ui/dialogue/dialogue_box.tscn")
	var box: DialogueBox = scene.instantiate()
	host.add_child(box)
	if stage and stage.has_method("focus"):
		box.line_started.connect(func(who: String): stage.focus(who))
	await box.play(lines)
	box.queue_free()
