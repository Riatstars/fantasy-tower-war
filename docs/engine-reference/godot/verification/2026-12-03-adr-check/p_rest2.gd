extends SceneTree
var ev: Array = []
var n2: Node2D
var tw: Tween
var frames: int = 0
class Sink extends Node:
	var l: Array
	func _unhandled_input(e: InputEvent) -> void:
		l.append(e.get_class() + (" pressed=" + str(e.pressed) if "pressed" in e else ""))
func push(e: InputEvent, label: String) -> void:
	ev.clear(); root.push_input(e); print("R7b ", label, " -> _unhandled_input saw: ", ev)
func touch(i: int, p: Vector2, down: bool) -> InputEventScreenTouch:
	var t := InputEventScreenTouch.new(); t.index = i; t.position = p; t.pressed = down; return t
func drag(i: int, p: Vector2) -> InputEventScreenDrag:
	var d := InputEventScreenDrag.new(); d.index = i; d.position = p; return d
func _process(_d: float) -> bool:
	frames += 1
	if frames == 1:
		print("R7b MOUSE_BUTTON_LEFT=", MOUSE_BUTTON_LEFT, " MOUSE_BUTTON_RIGHT=", MOUSE_BUTTON_RIGHT)
		n2 = Node2D.new(); root.add_child(n2)
		tw = n2.create_tween(); tw.tween_property(n2, "position:x", 100.0, 1.0); tw.pause()
		var ok := tw.custom_step(0.5)
		print("R3b paused tween, custom_step(0.5) in tree -> x=", n2.position.x, " returned=", ok, " is_running=", tw.is_running())
		var sink := Sink.new(); sink.l = ev; root.add_child(sink)
		var btn := Button.new(); btn.position = Vector2(0, 0); btn.size = Vector2(100, 100); root.add_child(btn)
		var panel := PanelContainer.new(); panel.position = Vector2(200, 0); panel.size = Vector2(100, 100)
		panel.mouse_behavior_recursive = Control.MOUSE_BEHAVIOR_DISABLED; root.add_child(panel)
		var passc := Control.new(); passc.position = Vector2(400, 0); passc.size = Vector2(100, 100); passc.mouse_filter = Control.MOUSE_FILTER_PASS; root.add_child(passc)
	if frames == 2:
		print("R3b paused tween after a frame: x=", n2.position.x)
		push(touch(1, Vector2(600, 600), true), "world finger press")
		push(drag(1, Vector2(50, 50)), "world finger drag over STOP Button")
		push(touch(1, Vector2(50, 50), false), "world finger release over STOP Button")
		push(touch(2, Vector2(600, 600), true), "world finger2 press")
		push(drag(2, Vector2(250, 50)), "world finger2 drag over panel with MOUSE_BEHAVIOR_DISABLED")
		push(drag(2, Vector2(450, 50)), "world finger2 drag over PASS Control")
		push(touch(2, Vector2(450, 50), false), "world finger2 release over PASS Control")
		push(touch(3, Vector2(250, 50), true), "press on MOUSE_BEHAVIOR_DISABLED panel")
		return true
	return false
