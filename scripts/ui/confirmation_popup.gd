class_name ConfirmPopup
extends Control
## Popup konfirmasi Ya / Batal.

signal answered(ok: bool)

var message: String = ""
var yes_text: String = "Ya"
var no_text: String = "Batal"


## Contoh: var ok = await ConfirmPopup.ask(self, "Yakin?")
static func ask(host: Node, msg: String, yes: String = "Ya", no: String = "Batal") -> bool:
	var p: ConfirmPopup = load("res://scenes/ui/popups/confirmation_popup.tscn").instantiate()
	p.message = msg
	p.yes_text = yes
	p.no_text = no
	host.add_child(p)
	var ok: bool = await p.answered
	p.queue_free()
	return ok


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	z_index = 200
	mouse_filter = Control.MOUSE_FILTER_STOP
	var dim := ColorRect.new()
	dim.color = Color(0.08, 0.15, 0.3, 0.6)
	UIKit.full_rect(dim)
	add_child(dim)
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", UIKit.skin_box("card", Color.WHITE, true))
	panel.custom_minimum_size = Vector2(900, 0)
	add_child(panel)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 34)
	panel.add_child(v)
	var l := UIKit.label(message, 40, UIKit.INK, HORIZONTAL_ALIGNMENT_CENTER, true)
	v.add_child(l)
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 30)
	h.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_child(h)
	var no := UIKit.button(no_text, "soft", 36, Vector2(300, 84))
	var yes := UIKit.button(yes_text, "yellow", 36, Vector2(300, 84))
	h.add_child(no)
	h.add_child(yes)
	no.pressed.connect(func(): answered.emit(false))
	yes.pressed.connect(func(): answered.emit(true))
	panel.modulate.a = 0.0
	await get_tree().process_frame
	panel.position = (Vector2(1920, 1080) - panel.size) / 2.0
	UIKit.pop_in(panel)
