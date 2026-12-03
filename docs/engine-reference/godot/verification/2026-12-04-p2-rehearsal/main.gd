extends Node2D
## Throwaway P2 rehearsal (not game code, not P2 evidence). Recreates ADR-0009 S2's draw load
## (15 keeps, 30 ropes, 600 pawns in one MultiMesh, ADR-0006 layers) with a toy 60 Hz step and
## logs ADR-0009-style numbers to logcat. Emulator numbers are functional only, never budgets.

const KEEPS := 15
const ROPES := 30
const PAWNS := 600
const STEP_US := 16667
const CELL := 32
const PAWN_PX := 24.0
const SEG := 8
const REPORT_EVERY_S := 5.0
const RUN_S := 60.0

var keeps: PackedVector2Array = PackedVector2Array()
var rope_a: PackedInt32Array = PackedInt32Array()
var rope_b: PackedInt32Array = PackedInt32Array()
var pawn_rope: PackedInt32Array = PackedInt32Array()
var pawn_t: PackedFloat64Array = PackedFloat64Array()
var pawn_speed: PackedFloat64Array = PackedFloat64Array()
var buf: PackedFloat32Array = PackedFloat32Array()
var mm: MultiMesh
var rope_layer: Node2D
var atlas: ImageTexture
var acc_us := 0
var last_us := 0
var steps := 0
var t0_us := 0
var next_report_s := REPORT_EVERY_S
var done := false
# per-window samples
var frame_iv: Array[int] = []
var step_cost: Array[int] = []
var fill_cost: Array[int] = []
var draw_max := 0
var prim_max := 0
# whole-run samples
var all_iv: Array[int] = []
var all_step: Array[int] = []
var all_fill: Array[int] = []
var all_draw_max := 0


func _ready() -> void:
	_make_atlas()
	_make_table()
	_make_pawns()
	var vp := get_viewport()
	var ft := vp.get_final_transform()
	var tags := []
	for t in ["debug", "release", "template", "editor", "mobile", "android", "perf_probe"]:
		tags.append("%s=%s" % [t, OS.has_feature(t)])
	_log("START os=%s model=%s renderer=%s/%s visible=%s screen=%s scale=(%.6f,%.6f) origin=%s safe_area_px=%s max_fps=%d %s is_debug_build=%s" % [
		OS.get_name(), OS.get_model_name(),
		ProjectSettings.get_setting("rendering/renderer/rendering_method.mobile"),
		RenderingServer.get_current_rendering_driver_name(),
		vp.get_visible_rect().size, DisplayServer.screen_get_size(),
		ft.x.x, ft.y.y, ft.origin, DisplayServer.get_display_safe_area(),
		Engine.max_fps, " ".join(tags), OS.is_debug_build()])
	_log("MONITORS_AT_START time_process=%s memory_static=%s objects=%s video_mem=%s" % [
		Performance.get_monitor(Performance.TIME_PROCESS),
		Performance.get_monitor(Performance.MEMORY_STATIC),
		Performance.get_monitor(Performance.OBJECT_COUNT),
		Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED)])
	t0_us = Time.get_ticks_usec()
	last_us = t0_us


func _log(s: String) -> void:
	print("P2R ", s)


## Two 32 px cells. Cell 0 = pawn: red top half, white bottom half, black dot top-left
## (a pawn drawn upside down shows white on top). Cell 1 = keep.
func _make_atlas() -> void:
	var img := Image.create(CELL * 2, CELL, false, Image.FORMAT_RGBA8)
	for y in CELL:
		for x in CELL:
			img.set_pixel(x, y, Color(0.9, 0.1, 0.1) if y < CELL / 2 else Color(1, 1, 1))
			img.set_pixel(CELL + x, y, Color(0.45, 0.35, 0.25))
	for y in range(3, 9):
		for x in range(3, 9):
			img.set_pixel(x, y, Color(0, 0, 0))
	atlas = ImageTexture.create_from_image(img)


func _make_table() -> void:
	var bg := ColorRect.new()
	bg.color = Color(0.25, 0.4, 0.2)
	bg.size = Vector2(720, 1280)
	add_child(bg)
	for row in 5:
		for col in 3:
			keeps.append(Vector2(120 + col * 240, 160 + row * 240))
	for row in 5:
		for col in 2:
			_rope(row * 3 + col, row * 3 + col + 1)
	for row in 4:
		for col in 3:
			_rope(row * 3 + col, (row + 1) * 3 + col)
	for row in 4:
		for col in 2:
			_rope(row * 3 + col, (row + 1) * 3 + col + 1)
	assert(rope_a.size() == ROPES)
	rope_layer = Node2D.new()
	rope_layer.draw.connect(_draw_ropes)
	add_child(rope_layer)


func _rope(a: int, b: int) -> void:
	rope_a.append(a)
	rope_b.append(b)


func _rope_point(r: int, t: float) -> Vector2:
	var a := keeps[rope_a[r]]
	var b := keeps[rope_b[r]]
	var sag := 18.0 * 4.0 * t * (1.0 - t)
	return a.lerp(b, t) + Vector2(0, sag)


func _draw_ropes() -> void:
	var body := PackedVector2Array()
	var dash := PackedVector2Array()
	for r in ROPES:
		for s in SEG:
			body.append(_rope_point(r, float(s) / SEG))
			body.append(_rope_point(r, float(s + 1) / SEG))
			if s % 2 == 0:
				dash.append(_rope_point(r, (s + 0.25) / SEG) + Vector2(0, -6))
				dash.append(_rope_point(r, (s + 0.75) / SEG) + Vector2(0, -6))
	rope_layer.draw_multiline(body, Color(0.55, 0.4, 0.2), 4.0)
	rope_layer.draw_multiline(dash, Color(0.9, 0.2, 0.2), 2.0)


func _make_pawns() -> void:
	# keeps drawn above pawns (ADR-0006 fixed layers): pawns first, keeps after
	var mesh := ArrayMesh.new()
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	var h := PAWN_PX / 2.0
	arrays[Mesh.ARRAY_VERTEX] = PackedVector2Array([Vector2(-h, -h), Vector2(h, -h), Vector2(h, h), Vector2(-h, h)])
	arrays[Mesh.ARRAY_TEX_UV] = PackedVector2Array([Vector2(0, 0), Vector2(1, 0), Vector2(1, 1), Vector2(0, 1)])
	arrays[Mesh.ARRAY_INDEX] = PackedInt32Array([0, 1, 2, 0, 2, 3])
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	mm = MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_2D
	mm.use_colors = true
	mm.use_custom_data = true
	mm.mesh = mesh
	mm.instance_count = PAWNS
	var mmi := MultiMeshInstance2D.new()
	mmi.multimesh = mm
	mmi.texture = atlas
	mmi.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	var sh := Shader.new()
	sh.code = """shader_type canvas_item;
void vertex() {
	UV.x = UV.x * 0.5 + INSTANCE_CUSTOM.x * 0.5;
	VERTEX.y += sin(INSTANCE_CUSTOM.y) * 2.0;
}
"""
	var mat := ShaderMaterial.new()
	mat.shader = sh
	mmi.material = mat
	add_child(mmi)
	for i in KEEPS:
		var sp := Sprite2D.new()
		sp.texture = atlas
		sp.region_enabled = true
		sp.region_rect = Rect2(CELL, 0, CELL, CELL)
		sp.scale = Vector2(2.5, 2.5)
		sp.position = keeps[i]
		sp.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		add_child(sp)
	buf.resize(PAWNS * 16)
	for i in PAWNS:
		pawn_rope.append(i % ROPES)
		pawn_t.append(float(i / ROPES) / float(PAWNS / ROPES))
		pawn_speed.append(0.002 + 0.0005 * (i % 7))


## Toy step: scalar math only (core-platform.md § Vector2 precision), no allocation.
func _step() -> void:
	for i in PAWNS:
		var t := pawn_t[i] + pawn_speed[i]
		if t >= 1.0:
			t -= 1.0
		pawn_t[i] = t


func _fill() -> void:
	var anim := float(steps) * 0.2
	for i in PAWNS:
		var r := pawn_rope[i]
		var t := pawn_t[i]
		var a := keeps[rope_a[r]]
		var b := keeps[rope_b[r]]
		var x := a.x + (b.x - a.x) * t
		var y := a.y + (b.y - a.y) * t + 72.0 * t * (1.0 - t)
		var o := i * 16
		buf[o] = 1.0; buf[o + 1] = 0.0; buf[o + 2] = 0.0; buf[o + 3] = x
		buf[o + 4] = 0.0; buf[o + 5] = 1.0; buf[o + 6] = 0.0; buf[o + 7] = y
		var own := 1.0 if i % 2 == 0 else 0.6
		buf[o + 8] = own; buf[o + 9] = own; buf[o + 10] = 1.0; buf[o + 11] = 1.0
		buf[o + 12] = 0.0; buf[o + 13] = anim + float(i); buf[o + 14] = 0.0; buf[o + 15] = 0.0
	mm.buffer = buf


func _process(_delta: float) -> void:
	var now := Time.get_ticks_usec()
	var iv := now - last_us
	last_us = now
	frame_iv.append(iv)
	all_iv.append(iv)
	acc_us += mini(iv, 8 * STEP_US)
	var advanced := false
	while acc_us >= STEP_US:
		acc_us -= STEP_US
		var s0 := Time.get_ticks_usec()
		_step()
		var c := Time.get_ticks_usec() - s0
		step_cost.append(c)
		all_step.append(c)
		steps += 1
		advanced = true
	if advanced:
		var f0 := Time.get_ticks_usec()
		_fill()
		var fc := Time.get_ticks_usec() - f0
		fill_cost.append(fc)
		all_fill.append(fc)
		rope_layer.queue_redraw()
	# monitor value is the previous rendered frame's (core-platform.md § Timing and monitors)
	var dc := int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME))
	draw_max = maxi(draw_max, dc)
	all_draw_max = maxi(all_draw_max, dc)
	prim_max = maxi(prim_max, int(Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME)))
	var el := float(now - t0_us) / 1e6
	if el >= next_report_s:
		next_report_s += REPORT_EVERY_S
		_log("WIN t=%.0fs frames=%d fps=%.1f frame_p99_ms=%.2f frames_over_25ms=%d step_p99_us=%d fill_p99_us=%d draw_calls_max=%d prims_max=%d time_process_ms=%.2f mem_static=%d video_mem=%d objects=%d nodes=%d pipeline_canvas=%d steps=%d" % [
			el, frame_iv.size(), Engine.get_frames_per_second(), _p99(frame_iv) / 1000.0, _over(frame_iv, 25000),
			_p99(step_cost), _p99(fill_cost), draw_max, prim_max,
			Performance.get_monitor(Performance.TIME_PROCESS) * 1000.0,
			int(Performance.get_monitor(Performance.MEMORY_STATIC)),
			int(Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED)),
			int(Performance.get_monitor(Performance.OBJECT_COUNT)),
			int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT)),
			int(Performance.get_monitor(Performance.PIPELINE_COMPILATIONS_CANVAS)), steps])
		frame_iv.clear(); step_cost.clear(); fill_cost.clear(); draw_max = 0; prim_max = 0
	if not done and el >= RUN_S:
		done = true
		_log("DONE run_s=%.0f frames=%d frame_p99_ms=%.2f frames_over_25ms=%d step_p99_us=%d fill_p99_us=%d draw_calls_max=%d steps=%d (emulator: functional only, not budget evidence)" % [
			el, all_iv.size(), _p99(all_iv) / 1000.0, _over(all_iv, 25000), _p99(all_step), _p99(all_fill), all_draw_max, steps])


func _p99(a: Array[int]) -> int:
	if a.is_empty():
		return 0
	var s := a.duplicate()
	s.sort()
	return s[mini(s.size() - 1, int(ceil(s.size() * 0.99)) - 1)]


func _over(a: Array[int], lim: int) -> int:
	var n := 0
	for v in a:
		if v > lim:
			n += 1
	return n


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		_log("BACK")
