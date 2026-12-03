extends SceneTree
class Drawer extends Node2D:
	var mode := 0
	func _draw() -> void:
		for i in 20:
			var y := 10.0 + i * 12.0
			match mode:
				0: pass
				1: draw_line(Vector2(10, y), Vector2(300, y), Color.WHITE)
				2: draw_line(Vector2(10, y), Vector2(300, y), Color.WHITE, 4.0)
				3: draw_polyline(PackedVector2Array([Vector2(10, y), Vector2(150, y + 5), Vector2(300, y)]), Color.WHITE, 4.0)
				4: draw_polyline(PackedVector2Array([Vector2(10, y), Vector2(150, y + 5), Vector2(300, y)]), Color.WHITE)
				5: draw_multiline(PackedVector2Array([Vector2(10, y), Vector2(50, y), Vector2(60, y), Vector2(100, y)]), Color.WHITE, 4.0)
				6: draw_multiline(PackedVector2Array([Vector2(10, y), Vector2(50, y), Vector2(60, y), Vector2(100, y)]), Color.WHITE)
				7: draw_rect(Rect2(10, y, 100, 8), Color.WHITE)
				8: draw_rect(Rect2(10, y, 100, 8), Color.WHITE, false, 2.0)
				9: draw_line(Vector2(10, y), Vector2(300, y), Color.WHITE, 4.0, true)
var d: Drawer
var f := 0
const NAMES := ["none", "line thin", "line w4", "polyline w4", "polyline thin", "multiline w4 (2 dashes)", "multiline thin", "rect filled", "rect outline w2", "line w4 antialiased"]
func _initialize() -> void:
	d = Drawer.new(); root.add_child(d)
func _process(_x: float) -> bool:
	f += 1
	var m := f / 6
	if f % 6 == 5:
		print("%-26s draw_calls=%d prims=%d" % [NAMES[m], Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME), Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME)])
	if f % 6 == 0:
		d.mode = m
		d.queue_redraw()
	return m >= NAMES.size()
