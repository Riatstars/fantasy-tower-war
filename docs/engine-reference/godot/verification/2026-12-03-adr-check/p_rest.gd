extends SceneTree
const H = preload("res://h.gd")
var ev: Array = []
var tw_node: Node
var tw: Tween
var frames: int = 0
class Sink extends Node:
	var l: Array
	func _unhandled_input(e: InputEvent) -> void:
		l.append(e.get_class() + (" pressed=" + str(e.pressed) if "pressed" in e else ""))
func bad_step(d: Dictionary) -> Dictionary:
	var n: Variant = null
	n.foo()                 # runtime error
	d["after_error"] = true
	return d
func _initialize() -> void:
	print("R4 get_as_text: ", FileAccess.open("res://data/levels/a.json", FileAccess.READ).get_as_text())
	print("R4 ", H.sig(&"FileAccess", &"get_as_text"))
	print("R4 get_files_at(res://data/levels) = ", DirAccess.get_files_at("res://data/levels"))
	print("R4 ", H.sig(&"DirAccess", &"get_files_at"))
	print("R4 ", H.sig(&"ResourceLoader", &"list_directory"))
	print("R4 list_directory(res://data/levels) = ", ResourceLoader.list_directory("res://data/levels"))
	var j := JSON.new(); var e := j.parse('{"id": 3, "big": 9007199254740993}')
	var d: Dictionary = j.get_data()
	print("R4 parse err=", e, " id type=", type_string(typeof(d.id)), " is int=", d.id is int)
	print("R4 is_debug_build=", OS.is_debug_build())
	DirAccess.make_dir_recursive_absolute("user://probe_saves")
	for n in ["p.json", "p.corrupt.1", "p.corrupt.2"]:
		var f := FileAccess.open("user://probe_saves/" + n, FileAccess.WRITE); f.store_string("x"); f.close()
	print("R5 get_files_at(user://probe_saves) = ", DirAccess.get_files_at("user://probe_saves"))
	print("R5 get_files_at(missing dir) = ", DirAccess.get_files_at("user://no_dir"))
	print("R5 ", H.sig(&"Time", &"get_unix_time_from_system"), " value=", Time.get_unix_time_from_system())
	print("R5 ", H.sig(&"JSON", &"stringify"))
	var src := {"a": {"b": [1]}}
	var cp: Dictionary = src.duplicate(true); cp.a.b.append(2)
	print("R5 duplicate(true) deep: src=", src, " copy=", cp)
	var c := Callable(self, "bad_step")
	var r = c.call({"x": 1})
	print("R5 Callable with runtime error returned: ", r, " (type ", type_string(typeof(r)), ") — caller continued")
	# ADR-0003 tween
	print("R3 ", H.sig(&"Tween", &"custom_step"), " | ", H.sig(&"Tween", &"pause"), " | ", H.sig(&"Tween", &"play"))
	tw_node = Node2D.new(); root.add_child(tw_node)
	tw = tw_node.create_tween()
	tw.tween_property(tw_node, "position:x", 100.0, 1.0)
	tw.pause()
	tw.custom_step(0.5)
	print("R3 paused tween after custom_step(0.5): x=", tw_node.position.x, " is_running=", tw.is_running())
	print("R3 ", H.const_(&"Node", &"NOTIFICATION_APPLICATION_FOCUS_OUT"), " ", H.prop(&"CanvasLayer", &"layer"))
	# ADR-0007
	print("R7 ", H.const_(&"@GlobalScope", &"MOUSE_BUTTON_RIGHT"), " ", H.prop(&"InputEventKey", &"echo"), " ", H.prop(&"InputEventMouseMotion", &"relative"), " ", H.prop(&"InputEventMouseMotion", &"button_mask"))
	for s in ["input_devices/pointing/emulate_mouse_from_touch", "input_devices/pointing/emulate_touch_from_mouse", "input_devices/pointing/android/enable_long_press_as_right_click", "input_devices/pointing/android/enable_pan_and_scale_gestures"]:
		print("R7 ", H.setting(s))
	var sink := Sink.new(); sink.l = ev; root.add_child(sink)
	var btn := Button.new(); btn.position = Vector2(0, 0); btn.size = Vector2(100, 100); btn.mouse_filter = Control.MOUSE_FILTER_STOP
	root.add_child(btn)
func push(e: InputEvent, label: String) -> void:
	ev.clear(); root.push_input(e); print("R7 ", label, " -> _unhandled_input saw: ", ev)
func _process(_d: float) -> bool:
	frames += 1
	if frames == 2:
		print("R3 paused tween after 1 frame: x=", tw_node.position.x)
		var t := InputEventScreenTouch.new(); t.index = 0; t.position = Vector2(50, 50); t.pressed = true
		push(t, "ScreenTouch press ON STOP button")
		var dr := InputEventScreenDrag.new(); dr.index = 0; dr.position = Vector2(300, 300)
		push(dr, "ScreenDrag of that finger (moved off button)")
		var tu := InputEventScreenTouch.new(); tu.index = 0; tu.position = Vector2(300, 300); tu.pressed = false
		push(tu, "ScreenTouch release of that finger")
		var t2 := InputEventScreenTouch.new(); t2.index = 1; t2.position = Vector2(500, 500); t2.pressed = true
		push(t2, "ScreenTouch press in WORLD")
		var d2 := InputEventScreenDrag.new(); d2.index = 1; d2.position = Vector2(50, 50)
		push(d2, "ScreenDrag of world finger OVER button")
		var mb := InputEventMouseButton.new(); mb.button_index = MOUSE_BUTTON_LEFT; mb.position = Vector2(50, 50); mb.pressed = true
		push(mb, "MouseButton press ON button")
		var mbu := InputEventMouseButton.new(); mbu.button_index = MOUSE_BUTTON_LEFT; mbu.position = Vector2(50, 50); mbu.pressed = false
		push(mbu, "MouseButton release ON button")
		var mw := InputEventMouseButton.new(); mw.button_index = MOUSE_BUTTON_LEFT; mw.position = Vector2(500, 500); mw.pressed = true
		push(mw, "MouseButton press in WORLD")
		var mm := InputEventMouseMotion.new(); mm.position = Vector2(50, 50); mm.button_mask = MOUSE_BUTTON_MASK_LEFT
		push(mm, "MouseMotion of world drag OVER button")
		var mwu := InputEventMouseButton.new(); mwu.button_index = MOUSE_BUTTON_LEFT; mwu.position = Vector2(50, 50); mwu.pressed = false
		push(mwu, "MouseButton release of world drag OVER button")
		return true
	return false
