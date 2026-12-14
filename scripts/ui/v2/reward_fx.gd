class_name RewardFX
extends RefCounted
## Efek hadiah yang ringan: konfeti, ledakan bintang, badge muncul (pop-up).
## Semua efek berjalan sendiri lalu menghapus dirinya; tidak pernah menangkap klik.

const COLORS := [Color("#FFC93C"), Color("#4B7BE5"), Color("#3DBE7A"), Color("#E5534B"), Color("#7A6BF0"), Color("#FF8FB1")]


## Hujan konfeti dari tepi atas layar. host: Node apa pun yang CanvasItem (mis. Control level/result).
static func confetti(host: CanvasItem, duration: float = 2.4, width: float = 1920.0) -> void:
	for col in COLORS:
		var p := CPUParticles2D.new()
		p.top_level = true
		p.z_index = 70
		p.position = Vector2(width * 0.5, -30.0)
		p.amount = 22
		p.lifetime = duration
		p.one_shot = true
		p.explosiveness = 0.55
		p.randomness = 0.6
		p.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
		p.emission_rect_extents = Vector2(width * 0.5, 10.0)
		p.direction = Vector2(0, 1)
		p.spread = 35.0
		p.gravity = Vector2(0, 520)
		p.initial_velocity_min = 120.0
		p.initial_velocity_max = 380.0
		p.angular_velocity_min = -360.0
		p.angular_velocity_max = 360.0
		p.scale_amount_min = 7.0
		p.scale_amount_max = 13.0
		p.color = col
		host.add_child(p)
		p.emitting = true
		var timer := host.get_tree().create_timer(duration + 0.8)
		timer.timeout.connect(func():
			if is_instance_valid(p):
				p.queue_free()
		)


## Bintang-bintang kecil memancar dari satu titik (koordinat kanvas).
static func star_burst(host: CanvasItem, center: Vector2, count: int = 7, radius: float = 130.0) -> void:
	for i in count:
		var s := AssetLib.rect("rewards/star", Vector2(46, 46))
		s.top_level = true
		s.z_index = 75
		s.position = center - Vector2(23, 23)
		host.add_child(s)
		s.pivot_offset = Vector2(23, 23)
		var ang: float = TAU * float(i) / float(count) + randf_range(-0.2, 0.2)
		var dest: Vector2 = center - Vector2(23, 23) + Vector2(cos(ang), sin(ang)) * radius * randf_range(0.75, 1.15)
		var tw := s.create_tween().set_parallel(true)
		tw.tween_property(s, "position", dest, 0.55).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		tw.tween_property(s, "rotation", randf_range(-1.2, 1.2), 0.55)
		tw.tween_property(s, "scale", Vector2(0.4, 0.4), 0.55).from(Vector2(1.1, 1.1))
		tw.chain().tween_callback(s.queue_free)
		tw.tween_property(s, "modulate:a", 0.0, 0.2).set_delay(0.4)


## Badge/ikon muncul dengan efek pop-up (membesar melewati 1.0 lalu mengendap).
static func pop_in(node: Control, delay: float = 0.0, overshoot: float = 1.18) -> void:
	node.pivot_offset = node.size / 2.0
	node.scale = Vector2.ZERO
	node.modulate.a = 0.0
	var tw := node.create_tween()
	tw.tween_interval(delay)
	tw.tween_property(node, "modulate:a", 1.0, 0.05)
	tw.parallel().tween_property(node, "scale", Vector2(overshoot, overshoot), 0.22).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.tween_property(node, "scale", Vector2.ONE, 0.16).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


## Denyut halus berulang (mis. piala pada 3 bintang).
static func pulse(node: Control, amount: float = 0.06, dur: float = 0.9) -> void:
	node.pivot_offset = node.size / 2.0
	var tw := node.create_tween().set_loops()
	tw.tween_property(node, "scale", Vector2(1.0 + amount, 1.0 + amount), dur).set_trans(Tween.TRANS_SINE)
	tw.tween_property(node, "scale", Vector2.ONE, dur).set_trans(Tween.TRANS_SINE)
