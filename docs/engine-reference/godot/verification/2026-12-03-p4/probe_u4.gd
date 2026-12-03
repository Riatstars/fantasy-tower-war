extends SceneTree
func _init() -> void:
	var a: int = 9223372036854775807
	var b: int = a + 1
	print("U4 max+1 = ", b)
	var c: int = -9223372036854775807 - 1
	print("U4 min = ", c, " min-1 = ", c - 1)
	print("U4 max*2 = ", a * 2)
	print("U4 is_debug_build=", OS.is_debug_build())
	print("U13 has debug=", OS.has_feature("debug"), " release=", OS.has_feature("release"), " editor=", OS.has_feature("editor"), " template=", OS.has_feature("template"), " editor_runtime=", OS.has_feature("editor_runtime"), " editor_hint=", OS.has_feature("editor_hint"))
	print("U4 typeof int=", typeof(a), " min/-1 test:")
	var d: int = c / -1
	print("U4 min/-1 = ", d)
	quit()
