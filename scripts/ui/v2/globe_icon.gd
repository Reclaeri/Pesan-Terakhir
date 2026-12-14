class_name GlobeIcon
extends Control
## Ikon globe (Publik) digambar dengan kode karena belum ada aset gambar globe.
## Gaya mengikuti ikon lain: biru, tepi gelap, kilau putih. Ganti dengan PNG bila aset tersedia.

var fill: Color = Color("#4B9BFF")
var edge: Color = Color("#1F4FB0")


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	resized.connect(queue_redraw)


func _draw() -> void:
	var c: Vector2 = size / 2.0
	var r: float = minf(size.x, size.y) / 2.0 - 3.0
	draw_circle(c, r, fill)
	var land := Color("#5ED38A")
	# daratan sederhana
	draw_circle(c + Vector2(-r * 0.30, -r * 0.20), r * 0.30, land)
	draw_circle(c + Vector2(-r * 0.12, r * 0.05), r * 0.22, land)
	draw_circle(c + Vector2(r * 0.38, r * 0.25), r * 0.26, land)
	draw_circle(c + Vector2(r * 0.30, -r * 0.35), r * 0.16, land)
	# garis bujur/lintang
	var line := Color(1, 1, 1, 0.55)
	draw_arc(c, r * 0.55, -PI / 2.0, PI / 2.0, 24, line, 2.5, true)
	draw_arc(c, r * 0.55, PI / 2.0, PI * 1.5, 24, line, 2.5, true)
	draw_line(c + Vector2(-r, 0), c + Vector2(r, 0), line, 2.5, true)
	draw_circle(c + Vector2(-r * 0.4, -r * 0.5), r * 0.14, Color(1, 1, 1, 0.5))
	draw_arc(c, r, 0.0, TAU, 48, edge, 4.0, true)
