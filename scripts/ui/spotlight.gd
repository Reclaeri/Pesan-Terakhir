class_name Spotlight
extends ColorRect
## Sorotan: latar dan karakter digelapkan, kecuali area smartphone yang tetap terang.

const SHADER := """
shader_type canvas_item;
uniform vec2 res = vec2(1920.0, 1080.0);
uniform vec2 center = vec2(960.0, 540.0);
uniform vec2 half_size = vec2(300.0, 500.0);
uniform float corner = 56.0;
uniform float feather = 140.0;
uniform float strength = 0.0;
uniform vec4 shade : source_color = vec4(0.05, 0.1, 0.22, 1.0);

void fragment() {
	vec2 p = UV * res;
	vec2 q = abs(p - center) - (half_size - vec2(corner));
	float d = length(max(q, vec2(0.0))) + min(max(q.x, q.y), 0.0) - corner;
	float a = smoothstep(0.0, feather, d) * strength;
	COLOR = vec4(shade.rgb, a);
}
"""

var target: Smartphone = null
var max_strength: float = 0.55
var _mat: ShaderMaterial
var _cur: float = 0.0


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	UIKit.full_rect(self)
	var sh := Shader.new()
	sh.code = SHADER
	_mat = ShaderMaterial.new()
	_mat.shader = sh
	material = _mat
	color = Color.WHITE


func _process(delta: float) -> void:
	var goal := 0.0
	if target != null and target.is_visible_in_tree():
		goal = max_strength + (0.15 if target.current_app_id != "" else 0.0)
		var r := target.get_global_rect()
		_mat.set_shader_parameter("center", r.get_center())
		_mat.set_shader_parameter("half_size", r.size * 0.5 + Vector2(24, 24))
	_cur = move_toward(_cur, goal, delta * 1.6)
	_mat.set_shader_parameter("res", get_viewport_rect().size)
	_mat.set_shader_parameter("strength", _cur)
